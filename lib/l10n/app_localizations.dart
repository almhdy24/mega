import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'MEGA'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Every byte counts'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Estimated remaining'**
  String get homeRemaining;

  /// No description provided for @homeOfBundle.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String homeOfBundle(String total);

  /// No description provided for @homeDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String homeDaysLeft(int count);

  /// No description provided for @homeDailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get homeDailyAverage;

  /// No description provided for @homeDailyTarget.
  ///
  /// In en, this message translates to:
  /// **'Target daily pace'**
  String get homeDailyTarget;

  /// No description provided for @homeNoBundle.
  ///
  /// In en, this message translates to:
  /// **'No bundle configured'**
  String get homeNoBundle;

  /// No description provided for @homeSetBundle.
  ///
  /// In en, this message translates to:
  /// **'Enter your limit and validity to plan what you can use today.'**
  String get homeSetBundle;

  /// No description provided for @usageToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get usageToday;

  /// No description provided for @usageCycle.
  ///
  /// In en, this message translates to:
  /// **'This Cycle'**
  String get usageCycle;

  /// No description provided for @usageMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get usageMonth;

  /// No description provided for @usageMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get usageMobile;

  /// No description provided for @usageMobileUnsupported.
  ///
  /// In en, this message translates to:
  /// **'MEGA needs Android 9 or later for mobile history. Wi-Fi readings may still be available.'**
  String get usageMobileUnsupported;

  /// No description provided for @usageWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get usageWifi;

  /// No description provided for @usageTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get usageTotal;

  /// No description provided for @usageHistory30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 Days Usage'**
  String get usageHistory30Days;

  /// No description provided for @usageAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Usage Access Required'**
  String get usageAccessRequired;

  /// No description provided for @usagePermissionRationale.
  ///
  /// In en, this message translates to:
  /// **'MEGA needs Usage Access permission to read data consumption directly from your device. No data is ever transmitted off your phone.'**
  String get usagePermissionRationale;

  /// No description provided for @usageOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get usageOpenSettings;

  /// No description provided for @usagePermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Access granted'**
  String get usagePermissionGranted;

  /// No description provided for @usagePermissionMissing.
  ///
  /// In en, this message translates to:
  /// **'Access needed'**
  String get usagePermissionMissing;

  /// No description provided for @settingsBundleSize.
  ///
  /// In en, this message translates to:
  /// **'Bundle size'**
  String get settingsBundleSize;

  /// No description provided for @settingsCycleStart.
  ///
  /// In en, this message translates to:
  /// **'Cycle Start Day'**
  String get settingsCycleStart;

  /// No description provided for @settingsCycleDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of month'**
  String settingsCycleDay(int day);

  /// No description provided for @settingsAlerts.
  ///
  /// In en, this message translates to:
  /// **'Data Alerts'**
  String get settingsAlerts;

  /// No description provided for @settingsAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose alerts below. Android may delay delivery. Non-urgent alerts wait from 22:00 to 07:00.'**
  String get settingsAlertsDescription;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsUsagePermission.
  ///
  /// In en, this message translates to:
  /// **'Usage Stats Permission'**
  String get settingsUsagePermission;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About MEGA'**
  String get settingsAbout;

  /// No description provided for @settingsAboutDesc.
  ///
  /// In en, this message translates to:
  /// **'Offline mobile data monitor with live status bar speed meter.'**
  String get settingsAboutDesc;

  /// No description provided for @settingsLicense.
  ///
  /// In en, this message translates to:
  /// **'MIT License · Developed by Elmahdi Dev'**
  String get settingsLicense;

  /// No description provided for @commonMb.
  ///
  /// In en, this message translates to:
  /// **'MB'**
  String get commonMb;

  /// No description provided for @commonGb.
  ///
  /// In en, this message translates to:
  /// **'GB'**
  String get commonGb;

  /// No description provided for @commonKb.
  ///
  /// In en, this message translates to:
  /// **'KB'**
  String get commonKb;

  /// No description provided for @commonB.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get commonB;

  /// No description provided for @commonMbps.
  ///
  /// In en, this message translates to:
  /// **'Mbps'**
  String get commonMbps;

  /// No description provided for @commonMs.
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get commonMs;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @homeSafeDailyAllowance.
  ///
  /// In en, this message translates to:
  /// **'Safe daily allowance: {amount}'**
  String homeSafeDailyAllowance(String amount);

  /// No description provided for @homeRenewBundle.
  ///
  /// In en, this message translates to:
  /// **'Renew Bundle'**
  String get homeRenewBundle;

  /// No description provided for @homeRenewBundleNow.
  ///
  /// In en, this message translates to:
  /// **'Renew bundle now'**
  String get homeRenewBundleNow;

  /// No description provided for @homeBundleExpired.
  ///
  /// In en, this message translates to:
  /// **'Bundle Expired'**
  String get homeBundleExpired;

  /// No description provided for @homeTodayUsage.
  ///
  /// In en, this message translates to:
  /// **'Today: {mobile} Mobile · {wifi} Wi-Fi'**
  String homeTodayUsage(String mobile, String wifi);

  /// No description provided for @bundleSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Bundle'**
  String get bundleSetupTitle;

  /// No description provided for @bundleValidityDays.
  ///
  /// In en, this message translates to:
  /// **'Bundle Validity'**
  String get bundleValidityDays;

  /// No description provided for @bundleValidity1Day.
  ///
  /// In en, this message translates to:
  /// **'1 Day (Daily)'**
  String get bundleValidity1Day;

  /// No description provided for @bundleValidity7Days.
  ///
  /// In en, this message translates to:
  /// **'7 Days (Weekly)'**
  String get bundleValidity7Days;

  /// No description provided for @bundleValidity30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get bundleValidity30Days;

  /// No description provided for @bundleAutoRenewLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat this tracking period automatically'**
  String get bundleAutoRenewLabel;

  /// No description provided for @onboardingWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Make your bundle last'**
  String get onboardingWhyTitle;

  /// No description provided for @onboardingWhyDesc.
  ///
  /// In en, this message translates to:
  /// **'Set a daily plan and keep some data for essentials. MEGA works offline, without ads or accounts.'**
  String get onboardingWhyDesc;

  /// No description provided for @onboardingGrantButton.
  ///
  /// In en, this message translates to:
  /// **'Grant Usage Access'**
  String get onboardingGrantButton;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingStartUsing.
  ///
  /// In en, this message translates to:
  /// **'Start Using MEGA'**
  String get onboardingStartUsing;

  /// No description provided for @liveNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Speed & Notification'**
  String get liveNotificationTitle;

  /// No description provided for @liveNotificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Show live speed in status bar and ongoing notification'**
  String get liveNotificationDesc;

  /// No description provided for @liveNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Live Notification Settings'**
  String get liveNotificationSettings;

  /// No description provided for @liveNotificationBatteryHelp.
  ///
  /// In en, this message translates to:
  /// **'If Live Notification Disappears'**
  String get liveNotificationBatteryHelp;

  /// No description provided for @onboardingPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'App Permissions'**
  String get onboardingPermissionsTitle;

  /// No description provided for @onboardingPermissionsDesc.
  ///
  /// In en, this message translates to:
  /// **'MEGA reads device system statistics locally without connecting to external servers:'**
  String get onboardingPermissionsDesc;

  /// No description provided for @onboardingUsagePermTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage Access (Required)'**
  String get onboardingUsagePermTitle;

  /// No description provided for @onboardingUsagePermDesc.
  ///
  /// In en, this message translates to:
  /// **'Read Android estimates of mobile and Wi-Fi usage.'**
  String get onboardingUsagePermDesc;

  /// No description provided for @onboardingNotifPermTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications (Optional)'**
  String get onboardingNotifPermTitle;

  /// No description provided for @onboardingNotifPermDesc.
  ///
  /// In en, this message translates to:
  /// **'To show the status bar speed meter and warn you before your bundle runs out.'**
  String get onboardingNotifPermDesc;

  /// No description provided for @onboardingPermGranted.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get onboardingPermGranted;

  /// No description provided for @onboardingPermGrantAction.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get onboardingPermGrantAction;

  /// No description provided for @onboardingAutoStartLiveNotice.
  ///
  /// In en, this message translates to:
  /// **'The live speed meter is optional. Turn it on in Settings.'**
  String get onboardingAutoStartLiveNotice;

  /// No description provided for @startError.
  ///
  /// In en, this message translates to:
  /// **'Could not open MEGA storage.'**
  String get startError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @noReading.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an Android reading'**
  String get noReading;

  /// No description provided for @delayNote.
  ///
  /// In en, this message translates to:
  /// **'Android estimates across all SIMs. Readings can lag and differ from your carrier.'**
  String get delayNote;

  /// No description provided for @checked.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get checked;

  /// No description provided for @used.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get used;

  /// No description provided for @readError.
  ///
  /// In en, this message translates to:
  /// **'Could not read mobile usage. Refresh to retry.'**
  String get readError;

  /// No description provided for @settingsError.
  ///
  /// In en, this message translates to:
  /// **'Could not open Android settings.'**
  String get settingsError;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'Saved daily readings'**
  String get history;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get partial;

  /// No description provided for @historyDelayed.
  ///
  /// In en, this message translates to:
  /// **'Saved readings may be out of date.'**
  String get historyDelayed;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No saved readings yet.'**
  String get noHistory;

  /// No description provided for @sevenDays.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get sevenDays;

  /// No description provided for @thirtyDays.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get thirtyDays;

  /// No description provided for @past.
  ///
  /// In en, this message translates to:
  /// **'Recent bundles'**
  String get past;

  /// No description provided for @todayLeft.
  ///
  /// In en, this message translates to:
  /// **'Suggested limit for the rest of today'**
  String get todayLeft;

  /// No description provided for @paceFast.
  ///
  /// In en, this message translates to:
  /// **'Above pace. Save large downloads for Wi-Fi.'**
  String get paceFast;

  /// No description provided for @paceGood.
  ///
  /// In en, this message translates to:
  /// **'On track for this bundle.'**
  String get paceGood;

  /// No description provided for @paceZero.
  ///
  /// In en, this message translates to:
  /// **'Android has recorded no usage yet.'**
  String get paceZero;

  /// No description provided for @atReserve.
  ///
  /// In en, this message translates to:
  /// **'Only your reserve remains. Keep mobile data for essentials.'**
  String get atReserve;

  /// No description provided for @exhausted.
  ///
  /// In en, this message translates to:
  /// **'Limit reached. Check your carrier before using more.'**
  String get exhausted;

  /// No description provided for @reserve.
  ///
  /// In en, this message translates to:
  /// **'Reserve for essentials'**
  String get reserve;

  /// No description provided for @reserveHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. Excluded from daily suggestions. MEGA cannot block data use.'**
  String get reserveHelp;

  /// No description provided for @bundleError.
  ///
  /// In en, this message translates to:
  /// **'Check the size, reserve and number of days (1–365). The reserve must be smaller than the bundle.'**
  String get bundleError;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @renewConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start tracking a new bundle now and save the previous period? This does not buy data.'**
  String get renewConfirm;

  /// No description provided for @apps.
  ///
  /// In en, this message translates to:
  /// **'Mobile use by app today'**
  String get apps;

  /// No description provided for @appsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an app to check its mobile data settings and limit background use where available. Android can omit shared or hidden apps.'**
  String get appsHint;

  /// No description provided for @appsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Android has not attributed mobile traffic to any visible app today.'**
  String get appsEmpty;

  /// No description provided for @notificationMissing.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications in Android settings'**
  String get notificationMissing;

  /// No description provided for @monitorError.
  ///
  /// In en, this message translates to:
  /// **'Could not start monitoring. Check permissions and try again.'**
  String get monitorError;

  /// No description provided for @customDays.
  ///
  /// In en, this message translates to:
  /// **'Days (1–365)'**
  String get customDays;

  /// No description provided for @validityLabel.
  ///
  /// In en, this message translates to:
  /// **'Validity in days · {count}'**
  String validityLabel(int count);

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'When saved'**
  String get startNow;

  /// No description provided for @futureStart.
  ///
  /// In en, this message translates to:
  /// **'Choose a start time that has already passed.'**
  String get futureStart;

  /// No description provided for @readingDelayed.
  ///
  /// In en, this message translates to:
  /// **'Android readings are delayed. Check again shortly.'**
  String get readingDelayed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
