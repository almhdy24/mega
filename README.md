# MEGA | ميقا 🇸🇩

MEGA helps you stretch a prepaid mobile bundle until it expires. Enter its size, activation date and validity, then optionally keep some MB aside for essentials. Home shows what Android recorded, how much may remain, and a suggested limit for the rest of today. The app works offline in Arabic and English, without accounts or ads.

يساعدك ميقا على توزيع باقة الجوال حتى نهاية صلاحيتها. أدخل سعة الباقة وتاريخ البدء والمدة، واترك احتياطياً للضروريات إن أردت. تعرّف على الاستهلاك المسجّل في أندرويد والمتبقي التقديري وما يمكنك استخدامه لبقية اليوم. يعمل التطبيق دون إنترنت أو حسابات أو إعلانات.

## Using MEGA

- Grant Usage Access to read device network statistics. Notification access is optional.
- Enter the size in MB or GB. MEGA uses 1,024 bytes per KB and 1,024 MB per GB. Check your operator's unit conventions. Choose 1, 7 or 30 days or set a custom duration in Settings. Each day is 24 hours. The default start is the time you save. For an existing bundle, select the local activation date and time.
- If your bundle repeats, enable automatic tracking. Manual renewal closes the previous interval at the earlier of now or expiry. Neither action buys data. Changing the setup edits the current plan.
- The suggested allowance takes the balance at the start of today, sets aside your reserve, and divides the rest by the time until expiry. It allocates only the part of that time falling today, then subtracts today's in-bundle spending once. Unused allowance is redistributed tomorrow. The pace warning compares the share of spendable data used with the share of time elapsed.
- Example: with 600 MB left at midnight, 100 MB reserved and five full days left, today's plan starts at 100 MB. After using 40 MB, the suggestion drops to 60 MB. MEGA cannot block traffic or protect the reserve automatically.
- Check today's visible mobile apps, then open Android app details to review background data controls where supported. The list excludes unresolved and shared identities and can omit system, VPN and tethered traffic.
- Choose percentage alerts. Only the highest newly crossed threshold is delivered per check. Non-urgent alerts wait during 22:00–07:00. Optional live monitoring uses an ongoing notification. You can stop it from the notification and choose whether to start after reboot.

## What the readings mean

Android estimates can lag, especially near activation or expiry. All SIMs are combined. Carrier exemptions, rounding and retention limits can affect results. An Android reading of zero is distinct from unavailable counters, but Android cannot confirm that every recent byte has been accounted for. Verify the carrier balance before spending the last of a bundle.

| Source | Role |
| --- | --- |
| [NetworkStatsManager](https://developer.android.com/reference/android/app/usage/NetworkStatsManager) | Device RX + TX for mobile and Wi-Fi independently. Home, alerts and live usage use timestamp boundaries. Per-UID mobile summaries are queried on demand and never added to device totals. |
| [TrafficStats](https://developer.android.com/reference/android/net/TrafficStats) | Speed only, from two monotonic samples. A reset or unsupported counter invalidates the sample. Mobile mode never falls back to all networks. |
| [UsageStatsManager](https://developer.android.com/reference/android/app/usage/UsageStatsManager) | App activity is not a byte counter. MEGA checks the Usage Access app-op and reads network statistics. |
| SQLite and shared preferences | Local daily snapshots, archived intervals and plan settings. Daily readings retain the largest observed pair per transport. They are not added to live bundle readings. Six most recent bundles are shown. Missing or partial historical readings are labelled. |
| [WorkManager](https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work) | Periodic alerts with a 15-minute minimum interval. Android power management may delay checks. Screen-off speed polling is opt-in. |

Android 8 and 8.1 (API 26–27) can show Wi-Fi history and supported speed counters. Mobile history is unavailable without a reliable all-mobile query. [Android 9 AOSP](https://github.com/aosp-mirror/platform_frameworks_base/blob/android-9.0.0_r1/core/java/android/app/usage/NetworkStatsManager.java#L473) supports a null-subscriber wildcard. Android 10+ documents the all-mobile query. No SIM identifier or phone permission is requested.

There is no speed-test client. The standalone legacy speedtest.php can transfer significant data and is not used by MEGA. The main app manifest does not request Internet access. Debug and profile builds retain Flutter development permissions.

## Development

Flutter, Material 3, Provider, sqflite and Kotlin. Localized strings live in lib/l10n. Database migrations are sequential in lib/core/db/migrations.dart. Native channels, alerts and the foreground service are under android/app/src/main/kotlin/com/elmahdi/mega.

GitHub Actions checks branches matching verify/**, pull requests, main and version tags. Verification runs localization generation, message parity, analysis, Flutter tests and Android release unit tests. Verification branches and pull requests skip release signing. Release builds require KEYSTORE_BASE64, KEYSTORE_PASSWORD, KEY_ALIAS and KEY_PASSWORD.

Before release, compare Android Settings with MEGA on API 26–28 and modern phones, including dual-SIM devices. Exercise permission revocation, screen-off resume, notification Stop, reboot, midday renewal and prolonged offline use.

[MIT License](LICENSE) · Elmahdi Dev
