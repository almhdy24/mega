package com.elmahdi.mega

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import org.json.JSONArray
import androidx.core.app.NotificationManagerCompat
import java.util.Calendar

class UsageWorker(
    appContext: Context,
    workerParams: WorkerParameters
) : CoroutineWorker(appContext, workerParams) {

    override suspend fun doWork(): Result {
        val ctx = applicationContext

        // 1. Check usage access
        if (!UsageQuery.hasAccess(ctx) || !NotificationManagerCompat.from(ctx).areNotificationsEnabled()) {
            return Result.success()
        }

        // 2. Read preferences
        val prefs = Prefs.get(ctx)
        val alertsEnabled = prefs.getBoolean(Prefs.KEY_ALERTS_ENABLED, true)
        if (!alertsEnabled) {
            return Result.success()
        }

        val bundleBytes = Prefs.getLong(prefs, Prefs.KEY_BUNDLE_BYTES, 0L)
        val bundleStartMs = Prefs.getLong(prefs, Prefs.KEY_BUNDLE_START_MS, 0L)
        val validityDays = Prefs.getInt(prefs, Prefs.KEY_BUNDLE_VALIDITY_DAYS, 30)
        val autoRenew = prefs.getBoolean(Prefs.KEY_BUNDLE_AUTO_RENEW, true)

        val now = Calendar.getInstance()
        val nowMs = now.timeInMillis
        val currentHour = now.get(Calendar.HOUR_OF_DAY)

        // 3. Compute bundle period
        val bundleInfo = if (bundleBytes > 0 && bundleStartMs > 0) {
            val period = BundlePeriod.compute(bundleStartMs, validityDays, autoRenew, nowMs)
            if (period.isExpired || period.startMs >= nowMs) return Result.success()
            BundleEvalInfo(
                // Stable across Flutter archival and background-only rollover.
                id = period.startMs,
                totalBytes = bundleBytes,
                startMs = period.startMs,
                endMs = period.endMs,
                validityDays = validityDays
            )
        } else {
            null
        }

        if (bundleInfo == null) return Result.success()
        val periodMobile = UsageQuery.mobile(ctx, bundleInfo.startMs, nowMs) ?: return Result.success()
        val snapshot = UsageSnapshotData(periodMobileBytes = periodMobile)
        val rules = parseAlertRules(prefs.getString(Prefs.KEY_ALERT_THRESHOLDS, null))

        // 6. Read saved fired state
        val savedFiredState = parseAlertState(prefs)

        // 7. Evaluate
        val (alertsToFire, newState) = AlertEvaluator.evaluate(
            snapshot = snapshot,
            bundle = bundleInfo,
            rules = rules,
            nowMs = nowMs,
            state = savedFiredState,
            currentHour = currentHour,
            quietStartHour = 22,
            quietEndHour = 7,
            arabic = prefs.getString("flutter.locale", "ar") != "en"
        )

        // One relevant alert after a delayed run, even if several limits passed.
        val highest = alertsToFire.maxByOrNull { it.ruleId.removePrefix("pct_").toInt() }
        if (highest != null) {
            if (!NotificationHelper.showAlert(ctx, highest)) return Result.success()
            saveAlertState(prefs, newState)
        }
        return Result.success()
    }

    private fun parseAlertRules(raw: String?): List<AlertRule> {
        val percentages = try {
            val arr = JSONArray(raw ?: "[50,80,100]")
            (0 until arr.length()).map { arr.getInt(it) }.filter { it in 1..100 }.distinct()
        } catch (_: Exception) {
            listOf(50, 80, 100)
        }
        return percentages.map { AlertRule("pct_$it", "bundle_percent", threshold = it.toLong()) }
    }

    private fun parseAlertState(prefs: android.content.SharedPreferences): AlertState {
        val bundleId = Prefs.getLong(prefs, "flutter.notified_bundle_id", 0L)
        val rawFired = prefs.getString("flutter.notified_fired_rule_ids", "[]") ?: "[]"
        val firedSet = mutableSetOf<String>()
        try {
            val arr = JSONArray(rawFired)
            for (i in 0 until arr.length()) {
                firedSet.add(arr.getString(i))
            }
        } catch (_: Exception) {}

        val lastExh = Prefs.getLong(prefs, "flutter.last_exhausted_remind_ms", 0L)
        return AlertState(
            bundleId = bundleId,
            firedRuleIds = firedSet,
            lastExhaustedRemindMs = lastExh
        )
    }

    private fun saveAlertState(prefs: android.content.SharedPreferences, state: AlertState) {
        val arr = JSONArray()
        state.firedRuleIds.forEach { arr.put(it) }
        prefs.edit()
            .putLong("flutter.notified_bundle_id", state.bundleId)
            .putString("flutter.notified_fired_rule_ids", arr.toString())
            .putLong("flutter.last_exhausted_remind_ms", state.lastExhaustedRemindMs)
            .apply()
    }
}
