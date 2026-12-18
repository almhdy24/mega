import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mega/app/theme/theme.dart';
import 'package:mega/core/platform/usage_channel.dart';
import 'package:mega/core/prefs/settings_store.dart';
import 'package:mega/features/home/presentation/home_screen.dart';
import 'package:mega/features/home/presentation/home_view_model.dart';
import 'package:mega/features/usage/data/usage_repository.dart';
import 'package:mega/features/usage/domain/daily_usage.dart';
import 'package:mega/features/usage/domain/past_bundle.dart';
import 'package:mega/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class _TestSource implements UsageSource {
  bool allowed = true;

  @override
  Future<bool> hasAccess() async => allowed;
  @override
  Future<UsageResult> queryRange(DateTime startLocal, DateTime endLocal) async =>
      const UsageResult.ok(UsageTotals(mobileRx: 1048576, mobileTx: 0, wifiRx: 0, wifiTx: 0));
  @override
  Future<void> cancelAlertWorker() async {}
  @override
  Future<void> scheduleAlertWorker() async {}
  @override
  Future<void> openAccessSettings() async {}
  @override
  Future<List<AppUsageItem>> queryTopApps({
    required DateTime startLocal,
    required DateTime endLocal,
    int limit = 10,
  }) async => [];
}

class _NoDatabase extends Fake implements Database {}

class _TestRepository extends UsageRepository {
  _TestRepository(UsageSource source) : super(db: _NoDatabase(), usageSource: source);

  @override
  Future<UsageResultStatus> syncAdaptive({
    required int lastFullSyncMs,
    void Function(int)? onFullSyncSuccess,
    DateTime? referenceNow,
  }) async => UsageResultStatus.ok;

  @override
  Future<List<DailyUsage>> getDailyHistory({int days = 30, DateTime? referenceNow}) async => [];

  @override
  Future<List<PastBundle>> getPastBundles({int limit = 6}) async => [];
}

void main() {
  setUpAll(() => initializeDateFormatting());
  for (final lang in ['ar', 'en']) {
    testWidgets('Compact home shows budget and hides it on revocation ($lang)', (tester) async {
      const live = MethodChannel('com.elmahdi.mega/live_monitor');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(live, (_) async => false);
      addTearDown(() => messenger.setMockMethodCallHandler(live, null));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 680);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({
        SettingsStore.keyBundleBytes: 104857600,
        SettingsStore.keyBundleStartMs: DateTime.now()
            .subtract(const Duration(hours: 3))
            .millisecondsSinceEpoch,
        SettingsStore.keyBundleValidityDays: 7,
      });
      final settings = SettingsStore(await SharedPreferences.getInstance());
      final source = _TestSource();
      final vm = HomeViewModel(usageRepository: _TestRepository(source), settings: settings);
      final locale = Locale(lang);
      final l = lookupAppLocalizations(locale);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: vm,
          child: MaterialApp(
            locale: locale,
            theme: lang == 'ar' ? MegaTheme.darkTheme() : MegaTheme.lightTheme(),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(vm.isLoading, isFalse);
      expect(tester.takeException(), isNull);
      expect(find.text(l.todayLeft), findsOneWidget);
      expect(tester.getBottomLeft(find.text(l.todayLeft)).dy, lessThan(560));
      expect(vm.remainingBytes, 99 * 1048576);
      source.allowed = false;
      await vm.refresh();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(vm.isLoading, isFalse);
      expect(find.text(l.usageAccessRequired), findsOneWidget);
      expect(find.text(l.todayLeft), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      settings.dispose();
    });
  }
}
