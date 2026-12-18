// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ميقا';

  @override
  String get appTagline => 'متابعة دقيقة لاستهلاك باقة الإنترنت';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get homeRemaining => 'المتبقي التقديري';

  @override
  String homeOfBundle(String total) {
    return 'من أصل $total';
  }

  @override
  String homeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متبقي $count يوم',
      many: 'متبقي $count يوماً',
      few: 'متبقي $count أيام',
      two: 'متبقي يومان',
      one: 'متبقي يوم واحد',
      zero: 'اليوم الأخير',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyAverage => 'المعدل اليومي الحالي';

  @override
  String get homeDailyTarget => 'المعدل المتاح للاستمرار';

  @override
  String get homeNoBundle => 'لم يتم ضبط باقة';

  @override
  String get homeSetBundle =>
      'أدخل سعة باقتك ومدتها لتعرف كم يمكنك استخدامه اليوم.';

  @override
  String get usageToday => 'اليوم';

  @override
  String get usageCycle => 'الدورة الحالية';

  @override
  String get usageMonth => 'هذا الشهر';

  @override
  String get usageMobile => 'بيانات الجوال';

  @override
  String get usageMobileUnsupported =>
      'يتطلب سجل الجوال في ميقا أندرويد 9 أو أحدث. قد تتوفر قراءات الواي فاي.';

  @override
  String get usageWifi => 'واي فاي';

  @override
  String get usageTotal => 'الإجمالي';

  @override
  String get usageHistory30Days => 'استهلاك آخر 30 يوماً';

  @override
  String get usageAccessRequired => 'إذن إحصائيات الاستخدام مطلوب';

  @override
  String get usagePermissionRationale =>
      'يحتاج ميقا إذن إحصائيات الاستخدام لقراءة استهلاك باقتك محلياً من النظام. لا تغادر أي بيانات هاتفك.';

  @override
  String get usageOpenSettings => 'فتح الإعدادات';

  @override
  String get usagePermissionGranted => 'تم التفعيل';

  @override
  String get usagePermissionMissing => 'يحتاج تفعيل';

  @override
  String get settingsBundleSize => 'سعة الباقة';

  @override
  String get settingsCycleStart => 'يوم بداية الباقة';

  @override
  String settingsCycleDay(int day) {
    return 'يوم $day من الشهر';
  }

  @override
  String get settingsAlerts => 'تنبيهات الاستهلاك';

  @override
  String get settingsAlertsDescription =>
      'اختر التنبيهات أدناه. قد يتأخر وصولها. تؤجّل التنبيهات غير العاجلة من ٢٢:٠٠ إلى ٧:٠٠.';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsThemeSystem => 'تلقائي حسب النظام';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsUsagePermission => 'إذن إحصائيات الاستخدام';

  @override
  String get settingsAbout => 'عن تطبيق ميقا';

  @override
  String get settingsAboutDesc =>
      'تطبيق محلي لمراقبة استهلاك باقات الجوال مع عداد سرعة حي في شريط الحالة.';

  @override
  String get settingsLicense => 'ترخيص MIT · تطوير Elmahdi Dev';

  @override
  String get commonMb => 'ميجابايت';

  @override
  String get commonGb => 'جيجابايت';

  @override
  String get commonKb => 'كيلوبايت';

  @override
  String get commonB => 'بايت';

  @override
  String get commonMbps => 'ميجابت/ث';

  @override
  String get commonMs => 'ملي ثانية';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String homeSafeDailyAllowance(String amount) {
    return 'المعدل اليومي المقترح: $amount';
  }

  @override
  String get homeRenewBundle => 'تجديد الباقة';

  @override
  String get homeRenewBundleNow => 'تجديد الباقة الآن';

  @override
  String get homeBundleExpired => 'انتهت الباقة';

  @override
  String homeTodayUsage(String mobile, String wifi) {
    return 'اليوم: $mobile بيانات · $wifi واي فاي';
  }

  @override
  String get bundleSetupTitle => 'ضبط الباقة';

  @override
  String get bundleValidityDays => 'مدة صلاحية الباقة';

  @override
  String get bundleValidity1Day => 'يوم واحد (يومي)';

  @override
  String get bundleValidity7Days => '7 أيام (أسبوعي)';

  @override
  String get bundleValidity30Days => '٣٠ يوماً';

  @override
  String get bundleAutoRenewLabel => 'كرّر فترة المتابعة تلقائياً';

  @override
  String get onboardingWhyTitle => 'خطّط لباقتك حتى آخر يوم';

  @override
  String get onboardingWhyDesc =>
      'خطط لاستهلاكك اليومي واترك احتياطياً للضروريات. يعمل ميقا دون إنترنت أو إعلانات أو حسابات.';

  @override
  String get onboardingGrantButton => 'منح إذن الوصول للاستهلاك';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingStartUsing => 'ابدأ استخدام ميقا';

  @override
  String get liveNotificationTitle => 'الإشعار الحي وعداد السرعة';

  @override
  String get liveNotificationDesc =>
      'عرض سرعة التحميل والرفع في شريط الحالة وإشعار مستمر';

  @override
  String get liveNotificationSettings => 'إعدادات الإشعار الحي';

  @override
  String get liveNotificationBatteryHelp => 'إذا اختفى الإشعار الحي';

  @override
  String get onboardingPermissionsTitle => 'أذونات تشغيل ميقا';

  @override
  String get onboardingPermissionsDesc =>
      'يعتمد ميقا على قراءة إحصائيات النظام مباشرة دون الحاجة لأي خوادم خارجية:';

  @override
  String get onboardingUsagePermTitle => 'إذن إحصائيات الاستخدام (أساسي)';

  @override
  String get onboardingUsagePermDesc =>
      'لقراءة تقديرات أندرويد لاستهلاك بيانات الجوال والواي فاي.';

  @override
  String get onboardingNotifPermTitle => 'إذن الإشعارات (اختياري)';

  @override
  String get onboardingNotifPermDesc =>
      'لعرض عداد السرعة في شريط الحالة وتنبيهك قبل نفاد باقتك.';

  @override
  String get onboardingPermGranted => 'مفعّل';

  @override
  String get onboardingPermGrantAction => 'تفعيل الإذن';

  @override
  String get onboardingAutoStartLiveNotice =>
      'عداد السرعة اختياري. يمكنك تشغيله من الإعدادات.';

  @override
  String get startError => 'تعذر فتح مساحة تخزين ميقا.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get refresh => 'تحديث';

  @override
  String get unavailable => 'غير متاح';

  @override
  String get noReading => 'بانتظار قراءة أندرويد';

  @override
  String get delayNote =>
      'تقديرات أندرويد لكل الشرائح. قد تتأخر وتختلف عن حساب المشغّل.';

  @override
  String get checked => 'آخر تحقق';

  @override
  String get used => 'المستهلك';

  @override
  String get readError =>
      'تعذرت قراءة استهلاك الجوال. حدّث الصفحة للمحاولة مجدداً.';

  @override
  String get settingsError => 'تعذّر فتح إعدادات أندرويد.';

  @override
  String get history => 'القراءات اليومية المحفوظة';

  @override
  String get partial => 'غير مكتمل';

  @override
  String get historyDelayed => 'قد تكون القراءات المحفوظة قديمة.';

  @override
  String get noHistory => 'لا توجد قراءات محفوظة بعد.';

  @override
  String get sevenDays => '٧ أيام';

  @override
  String get thirtyDays => '٣٠ يوماً';

  @override
  String get past => 'الباقات السابقة';

  @override
  String get todayLeft => 'المقترح لبقية اليوم';

  @override
  String get paceFast =>
      'استهلاكك أسرع من الخطة. أجّل التنزيلات الكبيرة للواي فاي.';

  @override
  String get paceGood => 'استهلاكك ضمن الخطة.';

  @override
  String get paceZero => 'لم يسجّل أندرويد استهلاكاً بعد.';

  @override
  String get atReserve =>
      'وصلت إلى الاحتياطي. استخدم بيانات الجوال للضروريات فقط.';

  @override
  String get exhausted => 'بلغت الحد. تحقق من رصيدك لدى المشغّل قبل المتابعة.';

  @override
  String get reserve => 'احتياطي للضروريات';

  @override
  String get reserveHelp =>
      'اختياري. يُستثنى من الحساب اليومي. لا يمنع ميقا استهلاك البيانات.';

  @override
  String get bundleError =>
      'تحقق من السعة والاحتياطي وعدد الأيام (1–365). يجب أن يكون الاحتياطي أقل من سعة الباقة.';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get ends => 'تنتهي في';

  @override
  String get renewConfirm =>
      'هل تبدأ متابعة باقة جديدة الآن وتحفظ الفترة السابقة؟ لن يتم شراء بيانات.';

  @override
  String get apps => 'استهلاك التطبيقات للجوال اليوم';

  @override
  String get appsHint =>
      'اضغط على تطبيق لمراجعة بيانات الجوال وتقييد الاستخدام في الخلفية إن أمكن. قد يُخفي أندرويد بعض التطبيقات أو التطبيقات ذات المعرّف المشترك.';

  @override
  String get appsEmpty =>
      'لم ينسب أندرويد استهلاك الجوال لأي تطبيق ظاهر اليوم.';

  @override
  String get notificationMissing => 'فعّل الإشعارات في إعدادات أندرويد';

  @override
  String get monitorError =>
      'تعذر تشغيل المراقبة. تحقق من الأذونات ثم حاول مجدداً.';

  @override
  String get customDays => 'عدد الأيام (1–365)';

  @override
  String validityLabel(int count) {
    return 'مدة الباقة بالأيام $count';
  }

  @override
  String get startNow => 'عند الحفظ';

  @override
  String get futureStart => 'اختر وقتاً لا يتجاوز الوقت الحالي.';

  @override
  String get readingDelayed => 'تأخرت قراءات أندرويد. أعد التحقق بعد قليل.';
}
