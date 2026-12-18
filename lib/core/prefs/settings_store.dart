import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../time/billing_cycle.dart';

class SettingsStore extends ChangeNotifier {
  final SharedPreferences _prefs;

  SettingsStore(this._prefs) {
    _migrateLegacyCycleStartDay();
  }

  int get reserveBytes => _prefs.getInt('reserve_bytes') ?? 0;
  set reserveBytes(int value) {
    _prefs.setInt('reserve_bytes', value);
    notifyListeners();
  }

  // The notification Stop action also writes this preference natively.
  Future<void> reloadNativeSettings() async {
    final previous = liveMonitorEnabled;
    await _prefs.reload();
    if (previous != liveMonitorEnabled) notifyListeners();
  }

  static const String keyBundleBytes = 'bundle_bytes';
  static const String keyBundleStartMs = 'bundle_start_ms';
  static const String keyBundleValidityDays = 'bundle_validity_days';
  static const String keyBundleAutoRenew = 'bundle_auto_renew';
  static const String keyBundleId = 'bundle_id';
  static const String keyCycleStartDay = 'cycle_start_day';
  static const String keyAlertThresholds = 'alert_thresholds';
  static const String keyAlertsEnabled = 'alerts_enabled';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLocale = 'locale';
  static const String keyLastFullSyncMs = 'last_full_sync_ms';

  // Live Monitor Keys
  static const String keyLiveMonitorEnabled = 'live_monitor_enabled';
  static const String keyLiveMonitorIntervalSec = 'live_monitor_interval_sec';
  static const String keyLiveMonitorUnit = 'live_monitor_unit';
  static const String keyLiveMonitorIconStyle = 'live_monitor_icon_style';
  static const String keyLiveMonitorMobileOnly = 'live_monitor_mobile_only';
  static const String keyLiveMonitorHideOnWifi = 'live_monitor_hide_on_wifi';
  static const String keyLiveMonitorScreenOff = 'live_monitor_screen_off';
  static const String keyLiveMonitorStartBoot = 'live_monitor_start_boot';
  static const String keyHasSeenOnboarding = 'has_seen_onboarding';

  void _migrateLegacyCycleStartDay() {
    if (_prefs.containsKey(keyCycleStartDay) && !_prefs.containsKey(keyBundleStartMs)) {
      final oldDay = _prefs.getInt(keyCycleStartDay) ?? 1;
      final cycle = billingCycle(DateTime.now(), oldDay);
      _prefs.setInt(keyBundleStartMs, cycle.start.millisecondsSinceEpoch);
      _prefs.setInt(keyBundleValidityDays, 30);
      _prefs.setBool(keyBundleAutoRenew, true);
      _prefs.setInt(keyBundleId, 1);
      _prefs.remove(keyCycleStartDay);
    }
  }

  int get bundleBytes => _prefs.getInt(keyBundleBytes) ?? 0;
  set bundleBytes(int value) {
    _prefs.setInt(keyBundleBytes, value);
    notifyListeners();
  }

  int get bundleStartMs => _prefs.getInt(keyBundleStartMs) ?? 0;
  set bundleStartMs(int value) {
    _prefs.setInt(keyBundleStartMs, value);
    notifyListeners();
  }

  int get bundleValidityDays => _prefs.getInt(keyBundleValidityDays) ?? 30;
  set bundleValidityDays(int value) {
    _prefs.setInt(keyBundleValidityDays, max(1, value));
    notifyListeners();
  }

  bool get bundleAutoRenew => _prefs.getBool(keyBundleAutoRenew) ?? true;
  set bundleAutoRenew(bool value) {
    _prefs.setBool(keyBundleAutoRenew, value);
    notifyListeners();
  }

  int get bundleId => _prefs.getInt(keyBundleId) ?? 1;
  set bundleId(int value) {
    _prefs.setInt(keyBundleId, value);
    notifyListeners();
  }

  void renewBundleNow({required int startMs, int? newBytes, int? newValidityDays}) {
    final nextId = bundleId + 1;
    _prefs.setInt(keyBundleId, nextId);
    _prefs.setInt(keyBundleStartMs, startMs);
    if (newBytes != null) _prefs.setInt(keyBundleBytes, newBytes);
    if (newValidityDays != null) _prefs.setInt(keyBundleValidityDays, max(1, newValidityDays));
    notifyListeners();
  }

  List<int> get alertThresholds {
    final raw = _prefs.getString(keyAlertThresholds);
    if (raw == null || raw.isEmpty) return const [50, 80, 100];
    try {
      final list = (jsonDecode(raw) as List).map((e) => e as int).toList();
      return list..sort();
    } catch (_) {
      return const [50, 80, 100];
    }
  }

  set alertThresholds(List<int> values) {
    _prefs.setString(keyAlertThresholds, jsonEncode(values.toSet().toList()..sort()));
    notifyListeners();
  }

  bool get alertsEnabled => _prefs.getBool(keyAlertsEnabled) ?? true;
  set alertsEnabled(bool value) {
    _prefs.setBool(keyAlertsEnabled, value);
    notifyListeners();
  }

  ThemeMode get themeMode {
    final raw = _prefs.getString(keyThemeMode);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  set themeMode(ThemeMode mode) {
    String val = 'system';
    if (mode == ThemeMode.light) val = 'light';
    if (mode == ThemeMode.dark) val = 'dark';
    _prefs.setString(keyThemeMode, val);
    notifyListeners();
  }

  Locale? get locale {
    final raw = _prefs.getString(keyLocale);
    if (raw == 'en') return const Locale('en');
    if (raw == 'ar') return const Locale('ar');
    return const Locale('ar'); // Arabic is default
  }

  set locale(Locale? loc) {
    if (loc == null) {
      _prefs.remove(keyLocale);
    } else {
      _prefs.setString(keyLocale, loc.languageCode);
    }
    notifyListeners();
  }

  bool get hasSeenOnboarding => _prefs.getBool(keyHasSeenOnboarding) ?? false;
  set hasSeenOnboarding(bool val) {
    _prefs.setBool(keyHasSeenOnboarding, val);
    notifyListeners();
  }

  // Live Monitor Getters / Setters
  bool get liveMonitorEnabled => _prefs.getBool(keyLiveMonitorEnabled) ?? false;
  Future<void> setLiveMonitorEnabled(bool value) async {
    await _prefs.setBool(keyLiveMonitorEnabled, value);
    notifyListeners();
  }

  int get liveMonitorIntervalSec => _prefs.getInt(keyLiveMonitorIntervalSec) ?? 2;
  set liveMonitorIntervalSec(int value) {
    _prefs.setInt(keyLiveMonitorIntervalSec, value);
    notifyListeners();
  }

  String get liveMonitorUnit =>
      _prefs.getString(keyLiveMonitorUnit) ?? 'bytes'; // 'bytes' or 'bits'
  set liveMonitorUnit(String value) {
    _prefs.setString(keyLiveMonitorUnit, value);
    notifyListeners();
  }

  String get liveMonitorIconStyle =>
      _prefs.getString(keyLiveMonitorIconStyle) ?? 'dynamic'; // 'dynamic' or 'static'
  set liveMonitorIconStyle(String value) {
    _prefs.setString(keyLiveMonitorIconStyle, value);
    notifyListeners();
  }

  bool get liveMonitorMobileOnly => _prefs.getBool(keyLiveMonitorMobileOnly) ?? true;
  set liveMonitorMobileOnly(bool value) {
    _prefs.setBool(keyLiveMonitorMobileOnly, value);
    notifyListeners();
  }

  bool get liveMonitorHideOnWifi => _prefs.getBool(keyLiveMonitorHideOnWifi) ?? false;
  set liveMonitorHideOnWifi(bool value) {
    _prefs.setBool(keyLiveMonitorHideOnWifi, value);
    notifyListeners();
  }

  bool get liveMonitorScreenOff => _prefs.getBool(keyLiveMonitorScreenOff) ?? false;
  set liveMonitorScreenOff(bool value) {
    _prefs.setBool(keyLiveMonitorScreenOff, value);
    notifyListeners();
  }

  bool get liveMonitorStartBoot => _prefs.getBool(keyLiveMonitorStartBoot) ?? false;
  set liveMonitorStartBoot(bool value) {
    _prefs.setBool(keyLiveMonitorStartBoot, value);
    notifyListeners();
  }

  int get lastFullSyncMs => _prefs.getInt(keyLastFullSyncMs) ?? 0;
  set lastFullSyncMs(int value) {
    _prefs.setInt(keyLastFullSyncMs, value);
    notifyListeners();
  }
}
