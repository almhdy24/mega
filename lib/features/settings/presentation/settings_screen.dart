import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/colors.dart';
import '../../../core/platform/live_monitor_channel.dart';
import '../../../core/prefs/settings_store.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/presentation/home_view_model.dart';
import '../../onboarding/presentation/onboarding_sheet.dart';
import '../../../core/format/bundle_input.dart';
import '../../../core/format/bytes.dart';
import 'about_screen.dart';
import 'live_notification_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _editValidity(SettingsStore settings, bool isArabic) async {
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(isArabic ? 'مدة صلاحية الباقة' : 'Bundle Validity Period'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 1),
            child: Text(isArabic ? 'يوم واحد (يومي)' : '1 Day (Daily)'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 7),
            child: Text(isArabic ? '7 أيام (أسبوعي)' : '7 Days (Weekly)'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 30),
            child: Text(AppLocalizations.of(context)!.bundleValidity30Days),
          ),
          SimpleDialogOption(
            onPressed: () async {
              Navigator.pop(ctx);
              final controller = TextEditingController(
                text: settings.bundleValidityDays.toString(),
              );
              final custom = await showDialog<int>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(isArabic ? 'مدة مخصصة بالأيام' : 'Custom Days'),
                  content: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'الأيام (1–365)' : 'Days (1–365)',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: Text(isArabic ? 'إلغاء' : 'Cancel'),
                    ),
                    FilledButton(
                      onPressed: () =>
                          Navigator.pop(c, int.tryParse(normalizeDigits(controller.text.trim()))),
                      child: Text(isArabic ? 'حفظ' : 'Save'),
                    ),
                  ],
                ),
              );
              if (custom != null && custom > 0 && custom <= 365 && mounted) {
                settings.bundleValidityDays = custom;
                context.read<HomeViewModel>().refresh();
              }
            },
            child: Text(isArabic ? 'مدة مخصصة...' : 'Custom Days...'),
          ),
        ],
      ),
    );

    if (selected != null && mounted) {
      settings.bundleValidityDays = selected;
      context.read<HomeViewModel>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final settings = context.watch<SettingsStore>();
    final homeVm = context.watch<HomeViewModel>();

    final bundleGb = settings.bundleBytes > 0
        ? ByteFormatter.format(settings.bundleBytes, isArabic: isArabic)
        : (isArabic ? 'لم يتم ضبط باقة' : 'Not configured');

    final startDateStr = settings.bundleStartMs > 0
        ? DateFormat(
            'd MMMM yyyy',
            isArabic ? 'ar' : 'en',
          ).format(DateTime.fromMillisecondsSinceEpoch(settings.bundleStartMs))
        : (isArabic ? 'غير محدد' : 'Not set');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
        children: [
          // -------------------------------------------------------------
          // Group 1: Bundle
          // -------------------------------------------------------------
          _buildSectionHeader(isArabic ? 'الباقة' : 'Bundle'),
          ListTile(
            leading: const Icon(Icons.pie_chart_outline, color: MegaColors.primary),
            title: Text(l10n.settingsBundleSize),
            subtitle: Text(
              [
                bundleGb,
                startDateStr,
                if (settings.reserveBytes > 0)
                  '${l10n.reserve} · ${ByteFormatter.format(settings.reserveBytes, isArabic: isArabic)}',
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => OnboardingSheet.show(context, setupOnly: true),
          ),
          ListTile(
            leading: const Icon(Icons.timelapse_outlined, color: MegaColors.primary),
            title: Text(isArabic ? 'مدة الصلاحية' : 'Validity Period'),
            subtitle: Text(
              isArabic
                  ? '${settings.bundleValidityDays} يوم'
                  : '${settings.bundleValidityDays} days',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editValidity(settings, isArabic),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.autorenew, color: MegaColors.primary),
            title: Text(l10n.bundleAutoRenewLabel),
            subtitle: Text(
              isArabic
                  ? 'بدء دورة جديدة وأرشفة السابقة عند انتهاء الصلاحية'
                  : 'Start a new cycle automatically when validity expires',
              style: const TextStyle(fontSize: 11),
            ),
            value: settings.bundleAutoRenew,
            activeThumbColor: MegaColors.primary,
            activeTrackColor: MegaColors.primaryContainerLight,
            onChanged: (val) {
              settings.bundleAutoRenew = val;
              homeVm.refresh();
            },
          ),
          const Divider(),

          // -------------------------------------------------------------
          // Group 2: Monitoring
          // -------------------------------------------------------------
          _buildSectionHeader(isArabic ? 'المراقبة والإشعارات' : 'Monitoring'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined, color: MegaColors.primary),
            title: Text(l10n.settingsAlerts),
            subtitle: Text(l10n.settingsAlertsDescription),
            value: settings.alertsEnabled,
            activeThumbColor: MegaColors.primary,
            activeTrackColor: MegaColors.primaryContainerLight,
            onChanged: (val) {
              settings.alertsEnabled = val;
              homeVm.refresh();
            },
          ),
          if (settings.alertsEnabled)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final threshold in [50, 75, 80, 90, 100])
                    FilterChip(
                      label: Text('$threshold%'),
                      selected: settings.alertThresholds.contains(threshold),
                      onSelected: (selected) {
                        final values = settings.alertThresholds.toSet();
                        selected ? values.add(threshold) : values.remove(threshold);
                        if (values.isNotEmpty) {
                          settings.alertThresholds = values.toList();
                        }
                      },
                    ),
                ],
              ),
            ),
          if (!homeVm.hasNotificationAccess)
            ListTile(
              title: Text(l10n.notificationMissing),
              trailing: const Icon(Icons.open_in_new),
              onTap: LiveMonitorChannel.openNotificationSettings,
            ),
          if (homeVm.monitoringError) ListTile(title: Text(l10n.monitorError)),
          SwitchListTile(
            secondary: const Icon(Icons.speed, color: MegaColors.primary),
            title: Text(l10n.liveNotificationTitle),
            subtitle: Text(l10n.liveNotificationDesc),
            value: settings.liveMonitorEnabled,
            activeThumbColor: MegaColors.primary,
            activeTrackColor: MegaColors.primaryContainerLight,
            onChanged: (val) async {
              settings.liveMonitorEnabled = val;
              if (val) {
                final hasNotif = await LiveMonitorChannel.hasNotificationPermission();
                if (hasNotif) {
                  await LiveMonitorChannel.start();
                } else {
                  await LiveMonitorChannel.openNotificationSettings();
                }
                homeVm.refresh();
              } else {
                await LiveMonitorChannel.stop();
              }
              if (mounted) setState(() {});
            },
          ),
          ListTile(
            leading: const Icon(Icons.tune, color: MegaColors.primary),
            title: Text(isArabic ? 'خيارات عرض العداد' : 'Notification Display Options'),
            subtitle: Text(
              isArabic
                  ? 'معدل التحديث، وحدة السرعة، استثناء الواي فاي'
                  : 'Update interval, speed unit, Wi-Fi filter',
              style: const TextStyle(fontSize: 11),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LiveNotificationSettingsScreen()),
              );
            },
          ),
          const Divider(),

          // -------------------------------------------------------------
          // Group 3: App
          // -------------------------------------------------------------
          _buildSectionHeader(isArabic ? 'التطبيق' : 'App'),
          ListTile(
            leading: const Icon(Icons.language_outlined, color: MegaColors.primary),
            title: Text(l10n.settingsLanguage),
            subtitle: Text(settings.locale?.languageCode == 'en' ? 'English' : 'العربية'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chooseLanguage(settings),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined, color: MegaColors.primary),
            title: Text(l10n.settingsTheme),
            subtitle: Text(_themeLabel(settings.themeMode, l10n)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chooseTheme(settings, l10n),
          ),
          ListTile(
            leading: Icon(
              homeVm.hasAccess ? Icons.check_circle_outline : Icons.warning_amber_rounded,
              color: homeVm.hasAccess ? MegaColors.success : MegaColors.warning,
            ),
            title: Text(l10n.settingsUsagePermission),
            subtitle: Text(
              homeVm.hasAccess ? l10n.usagePermissionGranted : l10n.usagePermissionMissing,
            ),
            trailing: OutlinedButton(
              onPressed: () async {
                try {
                  await homeVm.openSettings();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.settingsError)));
                  }
                }
              },
              child: Text(l10n.usageOpenSettings),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: MegaColors.primary),
            title: Text(l10n.settingsAbout),
            subtitle: Text(l10n.settingsAboutDesc, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Future<void> _chooseTheme(SettingsStore settings, AppLocalizations l10n) async {
    final mode = await showDialog<ThemeMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.settingsTheme),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, ThemeMode.system),
            child: Text(l10n.settingsThemeSystem),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, ThemeMode.light),
            child: Text(l10n.settingsThemeLight),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, ThemeMode.dark),
            child: Text(l10n.settingsThemeDark),
          ),
        ],
      ),
    );

    if (mode != null) {
      settings.themeMode = mode;
    }
  }

  Future<void> _chooseLanguage(SettingsStore settings) async {
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Language / اللغة'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'ar'),
            child: const Text('العربية (افتراضي)'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'en'),
            child: const Text('English'),
          ),
        ],
      ),
    );

    if (code != null) {
      settings.locale = Locale(code);
      await LiveMonitorChannel.apply();
    }
  }

  String _themeLabel(ThemeMode mode, AppLocalizations l10n) {
    switch (mode) {
      case ThemeMode.light:
        return l10n.settingsThemeLight;
      case ThemeMode.dark:
        return l10n.settingsThemeDark;
      case ThemeMode.system:
        return l10n.settingsThemeSystem;
    }
  }
}
