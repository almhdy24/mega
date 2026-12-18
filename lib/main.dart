import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'l10n/app_localizations.dart';
import 'core/db/database.dart';
import 'core/platform/usage_channel.dart';
import 'core/prefs/settings_store.dart';
import 'features/home/presentation/home_view_model.dart';
import 'features/usage/data/usage_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );
  try {
    await initializeDateFormatting('ar', null);
    await initializeDateFormatting('en', null);

    final db = await AppDatabase.getInstance();
    final sharedPrefs = await SharedPreferences.getInstance();
    final settingsStore = SettingsStore(sharedPrefs);

    final usageSource = PlatformUsageSource();
    final usageRepository = UsageRepository(db: db, usageSource: usageSource);

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsStore>.value(value: settingsStore),
          Provider<UsageRepository>.value(value: usageRepository),
          ChangeNotifierProvider<HomeViewModel>(
            create: (_) => HomeViewModel(usageRepository: usageRepository, settings: settingsStore),
          ),
        ],
        child: const MegaApp(),
      ),
    );
  } catch (_) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) {
            final l = AppLocalizations.of(context)!;
            return Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l.startError),
                        FilledButton(onPressed: main, child: Text(l.retry)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
