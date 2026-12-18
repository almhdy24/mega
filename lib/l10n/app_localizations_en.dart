// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'MEGA';

  @override
  String get appTagline => 'Every byte counts';

  @override
  String get navHome => 'Home';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeRemaining => 'Estimated remaining';

  @override
  String homeOfBundle(String total) {
    return 'of $total';
  }

  @override
  String homeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyAverage => 'Daily average';

  @override
  String get homeDailyTarget => 'Target daily pace';

  @override
  String get homeNoBundle => 'No bundle configured';

  @override
  String get homeSetBundle =>
      'Enter your limit and validity to plan what you can use today.';

  @override
  String get usageToday => 'Today';

  @override
  String get usageCycle => 'This Cycle';

  @override
  String get usageMonth => 'This Month';

  @override
  String get usageMobile => 'Mobile';

  @override
  String get usageMobileUnsupported =>
      'MEGA needs Android 9 or later for mobile history. Wi-Fi readings may still be available.';

  @override
  String get usageWifi => 'Wi-Fi';

  @override
  String get usageTotal => 'Total';

  @override
  String get usageHistory30Days => 'Last 30 Days Usage';

  @override
  String get usageAccessRequired => 'Usage Access Required';

  @override
  String get usagePermissionRationale =>
      'MEGA needs Usage Access permission to read data consumption directly from your device. No data is ever transmitted off your phone.';

  @override
  String get usageOpenSettings => 'Open Settings';

  @override
  String get usagePermissionGranted => 'Access granted';

  @override
  String get usagePermissionMissing => 'Access needed';

  @override
  String get settingsBundleSize => 'Bundle size';

  @override
  String get settingsCycleStart => 'Cycle Start Day';

  @override
  String settingsCycleDay(int day) {
    return 'Day $day of month';
  }

  @override
  String get settingsAlerts => 'Data Alerts';

  @override
  String get settingsAlertsDescription =>
      'Choose alerts below. Android may delay delivery. Non-urgent alerts wait from 22:00 to 07:00.';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System Default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsUsagePermission => 'Usage Stats Permission';

  @override
  String get settingsAbout => 'About MEGA';

  @override
  String get settingsAboutDesc =>
      'Offline mobile data monitor with live status bar speed meter.';

  @override
  String get settingsLicense => 'MIT License · Developed by Elmahdi Dev';

  @override
  String get commonMb => 'MB';

  @override
  String get commonGb => 'GB';

  @override
  String get commonKb => 'KB';

  @override
  String get commonB => 'B';

  @override
  String get commonMbps => 'Mbps';

  @override
  String get commonMs => 'ms';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String homeSafeDailyAllowance(String amount) {
    return 'Safe daily allowance: $amount';
  }

  @override
  String get homeRenewBundle => 'Renew Bundle';

  @override
  String get homeRenewBundleNow => 'Renew bundle now';

  @override
  String get homeBundleExpired => 'Bundle Expired';

  @override
  String homeTodayUsage(String mobile, String wifi) {
    return 'Today: $mobile Mobile · $wifi Wi-Fi';
  }

  @override
  String get bundleSetupTitle => 'Set Up Bundle';

  @override
  String get bundleValidityDays => 'Bundle Validity';

  @override
  String get bundleValidity1Day => '1 Day (Daily)';

  @override
  String get bundleValidity7Days => '7 Days (Weekly)';

  @override
  String get bundleValidity30Days => '30 days';

  @override
  String get bundleAutoRenewLabel =>
      'Repeat this tracking period automatically';

  @override
  String get onboardingWhyTitle => 'Make your bundle last';

  @override
  String get onboardingWhyDesc =>
      'Set a daily plan and keep some data for essentials. MEGA works offline, without ads or accounts.';

  @override
  String get onboardingGrantButton => 'Grant Usage Access';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingStartUsing => 'Start Using MEGA';

  @override
  String get liveNotificationTitle => 'Live Speed & Notification';

  @override
  String get liveNotificationDesc =>
      'Show live speed in status bar and ongoing notification';

  @override
  String get liveNotificationSettings => 'Live Notification Settings';

  @override
  String get liveNotificationBatteryHelp => 'If Live Notification Disappears';

  @override
  String get onboardingPermissionsTitle => 'App Permissions';

  @override
  String get onboardingPermissionsDesc =>
      'MEGA reads device system statistics locally without connecting to external servers:';

  @override
  String get onboardingUsagePermTitle => 'Usage Access (Required)';

  @override
  String get onboardingUsagePermDesc =>
      'Read Android estimates of mobile and Wi-Fi usage.';

  @override
  String get onboardingNotifPermTitle => 'Notifications (Optional)';

  @override
  String get onboardingNotifPermDesc =>
      'To show the status bar speed meter and warn you before your bundle runs out.';

  @override
  String get onboardingPermGranted => 'Active';

  @override
  String get onboardingPermGrantAction => 'Enable';

  @override
  String get onboardingAutoStartLiveNotice =>
      'The live speed meter is optional. Turn it on in Settings.';

  @override
  String get startError => 'Could not open MEGA storage.';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get noReading => 'Waiting for an Android reading';

  @override
  String get delayNote =>
      'Android estimates across all SIMs. Readings can lag and differ from your carrier.';

  @override
  String get checked => 'Checked';

  @override
  String get used => 'Used';

  @override
  String get readError => 'Could not read mobile usage. Refresh to retry.';

  @override
  String get settingsError => 'Could not open Android settings.';

  @override
  String get history => 'Saved daily readings';

  @override
  String get partial => 'Incomplete';

  @override
  String get historyDelayed => 'Saved readings may be out of date.';

  @override
  String get noHistory => 'No saved readings yet.';

  @override
  String get sevenDays => '7 days';

  @override
  String get thirtyDays => '30 days';

  @override
  String get past => 'Recent bundles';

  @override
  String get todayLeft => 'Suggested limit for the rest of today';

  @override
  String get paceFast => 'Above pace. Save large downloads for Wi-Fi.';

  @override
  String get paceGood => 'On track for this bundle.';

  @override
  String get paceZero => 'Android has recorded no usage yet.';

  @override
  String get atReserve =>
      'Only your reserve remains. Keep mobile data for essentials.';

  @override
  String get exhausted =>
      'Limit reached. Check your carrier before using more.';

  @override
  String get reserve => 'Reserve for essentials';

  @override
  String get reserveHelp =>
      'Optional. Excluded from daily suggestions. MEGA cannot block data use.';

  @override
  String get bundleError =>
      'Check the size, reserve and number of days (1–365). The reserve must be smaller than the bundle.';

  @override
  String get startDate => 'Start date';

  @override
  String get ends => 'Ends';

  @override
  String get renewConfirm =>
      'Start tracking a new bundle now and save the previous period? This does not buy data.';

  @override
  String get apps => 'Mobile use by app today';

  @override
  String get appsHint =>
      'Tap an app to check its mobile data settings and limit background use where available. Android can omit shared or hidden apps.';

  @override
  String get appsEmpty =>
      'Android has not attributed mobile traffic to any visible app today.';

  @override
  String get notificationMissing => 'Enable notifications in Android settings';

  @override
  String get monitorError =>
      'Could not start monitoring. Check permissions and try again.';

  @override
  String get customDays => 'Days (1–365)';

  @override
  String validityLabel(int count) {
    return 'Validity in days · $count';
  }

  @override
  String get startNow => 'When saved';

  @override
  String get futureStart => 'Choose a start time that has already passed.';

  @override
  String get readingDelayed =>
      'Android readings are delayed. Check again shortly.';
}
