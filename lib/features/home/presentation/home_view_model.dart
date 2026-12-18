import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/platform/live_monitor_channel.dart';
import '../../../core/platform/usage_channel.dart';
import '../../../core/prefs/settings_store.dart';
import '../../../core/time/bundle_period.dart';
import '../../../core/time/day_range.dart';
import '../../usage/data/usage_repository.dart';
import '../../usage/domain/daily_usage.dart';
import '../../usage/domain/past_bundle.dart';

class HomeViewModel extends ChangeNotifier {
  final UsageRepository usageRepository;
  final SettingsStore settings;
  UsageSource get source => usageRepository.usageSource;

  HomeViewModel({required this.usageRepository, required this.settings});

  Future<void>? _activeRefresh;
  bool _queued = false;
  bool _disposed = false;
  bool isLoading = false;
  bool hasAccess = false;
  bool hasNotificationAccess = false;
  bool monitoringError = false;
  UsageResultStatus? syncStatus;
  DateTime? checkedAt;
  int? usedMobileBytes;
  int? todayMobileBytes;
  int? todayWifiBytes;
  int historyDays = 7;
  List<DailyUsage> _history = const [];
  List<PastBundle> pastBundles = const [];
  bool historyDelayed = false;
  bool readingsDelayed = false;
  (DateTime, int)? _lastDay;
  (DateTime, int)? _lastCycle;
  bool _renewing = false;
  bool get renewing => _renewing;
  BundlePeriod? period;
  int get totalBundleBytes => settings.bundleBytes;
  bool get hasBundle => totalBundleBytes > 0;
  int? get remainingBytes => usedMobileBytes == null || period?.isExpired != false
      ? null
      : max(0, totalBundleBytes - usedMobileBytes!);
  DailyBudget? get budget => usedMobileBytes == null || checkedAt == null
      ? null
      : period?.budget(
          total: totalBundleBytes,
          reserve: settings.reserveBytes,
          used: usedMobileBytes!,
          today: todayMobileBytes,
          now: checkedAt!,
        );

  List<DailyUsage> get historyData {
    final now = checkedAt ?? DateTime.now();
    final first = DayRange.formatDay(DateTime(now.year, now.month, now.day - historyDays + 1));
    return _history.where((row) => row.day.compareTo(first) >= 0).toList();
  }

  void setHistoryDays(int days) {
    historyDays = days;
    notifyListeners();
  }

  Future<void> openSettings() => source.openAccessSettings();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> refresh() async {
    if (_activeRefresh != null) {
      _queued = true;
      return _activeRefresh!;
    }
    isLoading = true;
    notifyListeners();
    try {
      await (_activeRefresh = _refreshLoop());
    } finally {
      _activeRefresh = null;
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _refreshLoop() async {
    do {
      _queued = false;
      try {
        await _performRefresh();
      } catch (_) {
        syncStatus = UsageResultStatus.error;
        usedMobileBytes = todayMobileBytes = todayWifiBytes = null;
        checkedAt = null;
        historyDelayed = true;
      }
    } while (_queued && !_disposed);
  }

  Future<void> setLiveMonitor(bool enable) async {
    await settings.setLiveMonitorEnabled(enable);
    if (enable && !await LiveMonitorChannel.hasNotificationPermission()) {
      await LiveMonitorChannel.openNotificationSettings();
    } else if (!enable) {
      await LiveMonitorChannel.stop();
    }
    if (!_disposed) await refresh();
  }

  (bool, int)? _scheduled;
  Future<void> updateMonitoring() async {
    hasNotificationAccess = await LiveMonitorChannel.hasNotificationPermission();
    monitoringError = false;
    final schedule = (
      settings.alertsEnabled && hasBundle && hasNotificationAccess && hasAccess,
      settings.bundleBytes,
    );
    if (_scheduled != schedule) {
      try {
        if (schedule.$1) {
          await source.scheduleAlertWorker();
        } else {
          await source.cancelAlertWorker();
        }
        _scheduled = schedule;
      } catch (_) {
        monitoringError = true;
      }
    }
    if (settings.liveMonitorEnabled &&
        hasNotificationAccess &&
        !await LiveMonitorChannel.isRunning()) {
      if (!await LiveMonitorChannel.start()) monitoringError = true;
    }
  }

  Future<void> _performRefresh() async {
    hasAccess = await source.hasAccess();
    await updateMonitoring();
    final now = DateTime.now();
    if (hasBundle && settings.bundleStartMs <= 0) {
      settings.bundleStartMs = now.millisecondsSinceEpoch;
    }
    final startMs = settings.bundleStartMs;
    final days = settings.bundleValidityDays;
    final renew = settings.bundleAutoRenew;
    final size = totalBundleBytes;
    bool changed() =>
        settings.bundleStartMs != startMs ||
        settings.bundleValidityDays != days ||
        settings.bundleAutoRenew != renew ||
        totalBundleBytes != size;
    final current = hasBundle
        ? BundlePeriod.compute(startMs: startMs, validityDays: days, autoRenew: renew, now: now)
        : null;
    final midnight = DayRange.startOfDay(now);
    final today = hasAccess ? await source.queryRange(midnight, now) : const UsageResult.denied();
    UsageResult? cycle;
    if (current != null &&
        current.start.isBefore(now) &&
        today.status != UsageResultStatus.denied &&
        today.status != UsageResultStatus.unsupported) {
      cycle = current.start == midnight && !current.isExpired
          ? today
          : await source.queryRange(current.start, current.isExpired ? current.end : now);
    }
    if (changed()) {
      _queued = true;
      return;
    }
    final oldUsed = _lastCycle?.$1 == current?.start ? _lastCycle?.$2 : null;
    final oldToday = _lastDay?.$1 == midnight ? _lastDay?.$2 : null;
    period = current;
    checkedAt = now;
    syncStatus = today.status == UsageResultStatus.ok
        ? cycle?.status ?? today.status
        : today.status;
    hasAccess = syncStatus != UsageResultStatus.denied;
    todayMobileBytes = hasAccess ? today.totals.mobileTotal : null;
    todayWifiBytes = hasAccess ? today.totals.wifiTotal : null;
    usedMobileBytes = hasAccess ? cycle?.totals.mobileTotal : null;
    // Android buckets can lag or regress. Do not infer a full balance from
    // counters that contradict the same interval or a known subset of it.
    readingsDelayed = false;
    if (todayMobileBytes != null && oldToday != null && todayMobileBytes! < oldToday) {
      readingsDelayed = true;
      todayMobileBytes = null;
    }
    final used = usedMobileBytes;
    if (used != null &&
        current != null &&
        (readingsDelayed ||
            (oldUsed != null && used < oldUsed) ||
            (!current.isExpired &&
                !current.start.isAfter(midnight) &&
                todayMobileBytes != null &&
                used < todayMobileBytes!))) {
      readingsDelayed = true;
      usedMobileBytes = null;
    }
    if (todayMobileBytes != null) _lastDay = (midnight, todayMobileBytes!);
    if (usedMobileBytes != null && current != null) {
      _lastCycle = (current.start, usedMobileBytes!);
    }
    // Publish the current reading before backfilling the chart.
    if (!_disposed) notifyListeners();

    if (renew && current != null) {
      var start = DateTime.fromMillisecondsSinceEpoch(startMs);
      var id = settings.bundleId;
      while (start.isBefore(current.start)) {
        final end = start.add(Duration(days: days));
        await _archive(id++, start, end, size, now);
        if (changed()) {
          _queued = true;
          return;
        }
        start = end;
      }
      if (id != settings.bundleId) {
        settings.bundleStartMs = start.millisecondsSinceEpoch;
        settings.bundleId = id;
      }
    }
    pastBundles = await usageRepository.getPastBundles();
    historyDelayed = !hasAccess;
    if (hasAccess) {
      final status = await usageRepository.syncAdaptive(
        lastFullSyncMs: settings.lastFullSyncMs,
        onFullSyncSuccess: (ms) => settings.lastFullSyncMs = ms,
        referenceNow: now,
      );
      historyDelayed = status == UsageResultStatus.error || status == UsageResultStatus.denied;
      if (status == UsageResultStatus.denied) {
        syncStatus = status;
        hasAccess = false;
        usedMobileBytes = todayMobileBytes = todayWifiBytes = null;
      }
    }
    _history = await usageRepository.getDailyHistory(referenceNow: now);
  }

  Future<void> _archive(int id, DateTime start, DateTime end, int size, DateTime now) async {
    // A long offline gap can span hundreds of cycles. Do not ask Android
    // for ancient ranges where expired history may look like zero usage.
    final recent = now.difference(end).inDays < 35;
    final reading = hasAccess && recent
        ? (await source.queryRange(start, end)).totals.mobileTotal
        : null;
    final recorded = await usageRepository.recordedMobile(start, end);
    final partial =
        reading == null ||
        (recorded != null && recorded > reading) ||
        now.difference(start).inDays > 35;
    await usageRepository.savePastBundle(
      PastBundle(
        id: id,
        startMs: start.millisecondsSinceEpoch,
        endMs: end.millisecondsSinceEpoch,
        sizeBytes: size,
        usedBytes: recorded != null && (reading == null || recorded > reading) ? recorded : reading,
        partial: partial,
      ),
    );
  }

  Future<void> renewBundleNow({int? newBytes, int? newValidityDays}) async {
    if (_renewing) return;
    _renewing = true;
    try {
      await _activeRefresh;
      final now = DateTime.now();
      if (hasBundle && settings.bundleStartMs > 0) {
        final start = DateTime.fromMillisecondsSinceEpoch(settings.bundleStartMs);
        final end = start.add(Duration(days: settings.bundleValidityDays));
        if (now.isAfter(start)) {
          await _archive(
            settings.bundleId,
            start,
            now.isBefore(end) ? now : end,
            totalBundleBytes,
            now,
          );
        }
      }
      settings.renewBundleNow(
        startMs: now.millisecondsSinceEpoch,
        newBytes: newBytes,
        newValidityDays: newValidityDays,
      );
      usedMobileBytes = null;
      await refresh();
    } finally {
      _renewing = false;
      if (!_disposed) notifyListeners();
    }
  }
}
