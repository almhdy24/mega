import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/format/bytes.dart';
import '../../../core/platform/usage_channel.dart';
import '../../../core/time/day_range.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_sheet.dart';
import '../../usage/presentation/usage_chart.dart';
import 'home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _resume();
    });
  }

  Future<void> _resume() async {
    final vm = context.read<HomeViewModel>();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!vm.isLoading &&
          !vm.renewing &&
          TickerMode.of(context) &&
          ModalRoute.of(context)?.isCurrent == true) {
        _resume();
      }
    });
    await vm.settings.reloadNativeSettings();
    if (mounted) await vm.refresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _timer?.cancel();
    if (state == AppLifecycleState.resumed) _resume();
  }

  Future<void> _renew(HomeViewModel vm, AppLocalizations l) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.homeRenewBundleNow),
        content: Text(l.renewConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.homeRenewBundle)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await vm.renewBundleNow();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.readError)));
    }
  }

  void _apps(HomeViewModel vm, AppLocalizations l) {
    final now = DateTime.now();
    final result = vm.source.queryTopApps(startLocal: DayRange.startOfDay(now), endLocal: now);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: .78,
        child: FutureBuilder<List<AppUsageItem>>(
          future: result,
          builder: (ctx, snapshot) => ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            children: [
              Text(l.apps, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(l.appsHint),
              const SizedBox(height: 16),
              if (snapshot.connectionState != ConnectionState.done)
                const LinearProgressIndicator()
              else if (snapshot.hasError)
                Text(l.readError)
              else if (snapshot.data!.isEmpty)
                Text(l.appsEmpty)
              else
                for (final item in snapshot.data!)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.appName),
                    subtitle: Text(
                      ByteFormatter.format(item.mobileBytes, isArabic: l.localeName == 'ar'),
                    ),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () async {
                      final opened = await PlatformUsageSource.openAppSettings(item.packageName);
                      if (!opened && ctx.mounted) {
                        Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(l.settingsError)));
                        }
                      }
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final vm = context.watch<HomeViewModel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final ar = l.localeName == 'ar';
    String bytes(int? value) =>
        value == null ? l.unavailable : ByteFormatter.format(value, isArabic: ar);
    final period = vm.period;
    final checked = vm.checkedAt;
    final budget = vm.budget;
    final remaining = vm.remainingBytes;
    final expired = period?.isExpired == true;
    final history = vm.historyData;
    final dates = DateFormat.MMMd(l.localeName);
    final times = DateFormat.Hm(l.localeName);
    final used = vm.usedMobileBytes;
    final alert = budget?.aheadOfPace == true || budget?.reserveReached == true;
    final status = vm.syncStatus;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (checked != null) Text('${l.checked} ${times.format(checked)}', style: text.bodySmall),
          IconButton(
            tooltip: l.refresh,
            onPressed: vm.isLoading ? null : vm.refresh,
            icon: vm.isLoading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            if (status == null)
              Text(l.noReading)
            else if (status == UsageResultStatus.denied) ...[
              Text(l.usageAccessRequired, style: text.titleLarge),
              const SizedBox(height: 8),
              Text(l.usagePermissionRationale),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  try {
                    await vm.openSettings();
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(l.settingsError)));
                    }
                  }
                },
                child: Text(l.usageOpenSettings),
              ),
            ] else if (status == UsageResultStatus.unsupported)
              Text(l.usageMobileUnsupported)
            else if (vm.readingsDelayed)
              Text(l.readingDelayed)
            else if (status == UsageResultStatus.error)
              Text(l.readError, style: TextStyle(color: colors.error)),

            if (!vm.hasBundle) ...[
              const SizedBox(height: 16),
              Text(l.homeNoBundle, style: text.headlineSmall),
              const SizedBox(height: 6),
              Text(l.homeSetBundle),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => OnboardingSheet.show(context, setupOnly: true),
                icon: const Icon(Icons.add),
                label: Text(l.bundleSetupTitle),
              ),
            ] else if (period != null && checked != null) ...[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Text(expired ? l.homeBundleExpired : l.homeRemaining, style: text.titleMedium),
                  if (!expired && !period.start.isAfter(checked))
                    Text(l.homeDaysLeft(period.daysLeft(checked)), style: text.titleMedium),
                ],
              ),
              if (!expired)
                Text(
                  bytes(remaining),
                  style: text.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: remaining == 0 ? colors.error : colors.primary,
                  ),
                ),
              const SizedBox(height: 8),
              if (used != null) ...[
                LinearProgressIndicator(
                  value: (used / vm.totalBundleBytes).clamp(0.0, 1.0),
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(5),
                  color: alert ? colors.error : colors.primary,
                  backgroundColor: colors.outline,
                ),
                const SizedBox(height: 8),
              ],
              Text('${l.used} ${bytes(used)} ${l.homeOfBundle(bytes(vm.totalBundleBytes))}'),
              Text(
                '${l.ends} ${dates.format(period.end)} · ${times.format(period.end)}',
                style: text.bodyMedium,
              ),
              if (budget != null) ...[
                const SizedBox(height: 16),
                Material(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.todayLeft, style: text.titleSmall),
                        Text(
                          bytes(budget.availableToday),
                          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          remaining == 0
                              ? l.exhausted
                              : budget.reserveReached
                              ? l.atReserve
                              : budget.aheadOfPace
                              ? l.paceFast
                              : used == 0
                              ? l.paceZero
                              : l.paceGood,
                          style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (vm.settings.reserveBytes > 0)
                          Text('${l.reserve} · ${bytes(vm.settings.reserveBytes)}'),
                      ],
                    ),
                  ),
                ),
              ] else if (!expired && status == UsageResultStatus.ok && !vm.readingsDelayed)
                Text(l.noReading),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: vm.renewing || vm.isLoading ? null : () => _renew(vm, l),
                  icon: const Icon(Icons.autorenew),
                  label: Text(l.homeRenewBundle),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(l.delayNote, style: text.bodySmall),
            const Divider(height: 32),
            Text(l.usageToday, style: text.titleMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 18,
              runSpacing: 4,
              children: [
                Text('${l.usageMobile} · ${bytes(vm.todayMobileBytes)}'),
                Text('${l.usageWifi} · ${bytes(vm.todayWifiBytes)}'),
              ],
            ),
            if (vm.todayMobileBytes != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.apps),
                leading: Icon(Icons.data_usage, color: colors.primary),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _apps(vm, l),
              ),
            const Divider(height: 28),
            Text(l.history, style: text.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 7, label: Text(l.sevenDays)),
                ButtonSegment(value: 30, label: Text(l.thirtyDays)),
              ],
              selected: {vm.historyDays},
              onSelectionChanged: (s) => vm.setHistoryDays(s.single),
            ),
            const SizedBox(height: 12),
            if (vm.historyDelayed) Text(l.historyDelayed),
            if (history.isEmpty)
              Text(vm.isLoading ? l.noReading : l.noHistory)
            else ...[
              for (final mobile in [true, false])
                Builder(
                  builder: (_) {
                    final values = history
                        .map((d) => mobile ? d.mobileTotal : d.wifiTotal)
                        .whereType<int>();
                    final total = values.isEmpty ? null : values.reduce((a, b) => a + b);
                    return Row(
                      children: [
                        Icon(
                          Icons.square_rounded,
                          size: 14,
                          color: mobile ? colors.primary : colors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${mobile ? l.usageMobile : l.usageWifi} · ${bytes(total)}'
                            '${values.length < vm.historyDays ? " · ${l.partial}" : ""}',
                          ),
                        ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 12),
              if (history.length == vm.historyDays &&
                  history.every((d) => d.mobileTotal != null && d.wifiTotal != null))
                if (history.any((d) => d.mobileTotal! > 0 || d.wifiTotal! > 0))
                  UsageBarChart(data: history, isArabic: ar),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(l.history),
                children: [
                  for (final row in history.reversed)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(dates.format(DayRange.parseDay(row.day))),
                      subtitle: Text(
                        '${l.usageMobile} · ${bytes(row.mobileTotal)}\n${l.usageWifi} · ${bytes(row.wifiTotal)}',
                      ),
                    ),
                ],
              ),
            ],
            if (vm.pastBundles.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(l.past),
                children: [
                  for (final b in vm.pastBundles)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${dates.format(DateTime.fromMillisecondsSinceEpoch(b.startMs))} – ${dates.format(DateTime.fromMillisecondsSinceEpoch(b.endMs))}',
                      ),
                      subtitle: Text(
                        '${bytes(b.usedBytes)} ${l.homeOfBundle(bytes(b.sizeBytes))}${b.partial ? " · ${l.partial}" : ""}',
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
