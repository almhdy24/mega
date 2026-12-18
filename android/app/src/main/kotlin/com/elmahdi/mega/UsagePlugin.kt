package com.elmahdi.mega

import android.app.AppOpsManager
import android.app.usage.NetworkStats
import android.app.usage.NetworkStatsManager
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.Settings
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

class UsagePlugin(private val ctx: Context) : MethodChannel.MethodCallHandler {
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    companion object {
        const val CHANNEL_NAME = "com.elmahdi.mega/usage"
        const val WORK_NAME = "mega_usage_alerts"

        fun registerWith(messenger: BinaryMessenger, context: Context) {
            val channel = MethodChannel(messenger, CHANNEL_NAME)
            val plugin = UsagePlugin(context.applicationContext)
            channel.setMethodCallHandler(plugin)
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "hasUsageAccess" -> result.success(UsageQuery.hasAccess(ctx))
            "openAppSettings" -> {
                val pkg = call.argument<String>("packageName")
                try {
                    require(!pkg.isNullOrBlank())
                    ctx.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", pkg, null)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(true)
                } catch (_: Exception) {
                    result.success(false)
                }
            }
            "openUsageAccessSettings" -> {
                try {
                    ctx.startActivity(
                        Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    )
                    result.success(null)
                } catch (t: Throwable) {
                    result.error("INTENT_FAILED", t.message, null)
                }
            }
            "queryRange" -> {
                val startMs = (call.argument<Number>("startMs"))?.toLong() ?: 0L
                val endMs = (call.argument<Number>("endMs"))?.toLong() ?: 0L
                io.execute {
                    try {
                        val r = UsageQuery.range(ctx, startMs, endMs)
                        main.post { result.success(r) }
                    } catch (t: Throwable) {
                        main.post { result.error("QUERY_FAILED", t.message, null) }
                    }
                }
            }
            "queryTopApps" -> {
                val startMs = (call.argument<Number>("startMs"))?.toLong() ?: 0L
                val endMs = (call.argument<Number>("endMs"))?.toLong() ?: 0L
                val limit = (call.argument<Number>("limit"))?.toInt() ?: 10
                io.execute {
                    try {
                        val list = UsageQuery.topApps(ctx, startMs, endMs, limit)
                        main.post { result.success(list) }
                    } catch (t: Throwable) {
                        main.post { result.error("QUERY_FAILED", t.message, null) }
                    }
                }
            }
            "scheduleAlertWorker" -> {
                try {
                    val workRequest = PeriodicWorkRequestBuilder<UsageWorker>(
                        15, TimeUnit.MINUTES
                    ).build()
                    WorkManager.getInstance(ctx).enqueueUniquePeriodicWork(
                        WORK_NAME,
                        ExistingPeriodicWorkPolicy.UPDATE,
                        workRequest
                    )
                    result.success(true)
                } catch (t: Throwable) {
                    result.error("WORK_FAILED", t.message, null)
                }
            }
            "cancelAlertWorker" -> {
                try {
                    WorkManager.getInstance(ctx).cancelUniqueWork(WORK_NAME)
                    result.success(true)
                } catch (t: Throwable) {
                    result.error("CANCEL_FAILED", t.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }
}

object UsageQuery {
    fun hasAccess(ctx: Context): Boolean {
        val ops = ctx.getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager ?: return false
        val mode = if (Build.VERSION.SDK_INT >= 29) {
            ops.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                ctx.packageName
            )
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                ctx.packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    // Android 9 introduced the null-subscriber mobile wildcard. Older builds
    // may match no SIM at all and still return a successful zero.
    private val supportsMobile get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P

    fun range(ctx: Context, startMs: Long, endMs: Long, includeWifi: Boolean = true): Map<String, Any> {
        val result = mutableMapOf<String, Any>("mobileSupported" to supportsMobile)
        if (startMs >= endMs || !hasAccess(ctx)) return result
        val manager = ctx.getSystemService(NetworkStatsManager::class.java) ?: return result
        fun read(type: Int, prefix: String) {
            val bucket = try {
                manager.querySummaryForDevice(type, null, startMs, endMs)
            } catch (_: Exception) {
                null
            } ?: return
            if (bucket.rxBytes < 0 || bucket.txBytes < 0) return
            result["${prefix}Rx"] = bucket.rxBytes
            result["${prefix}Tx"] = bucket.txBytes
        }
        if (supportsMobile) read(ConnectivityManager.TYPE_MOBILE, "mobile")
        if (includeWifi) read(ConnectivityManager.TYPE_WIFI, "wifi")
        return result
    }

    private fun bytes(range: Map<String, Any>?, prefix: String): Long? {
        if (range == null) return null
        val rx = (range.get("${prefix}Rx") as? Number)?.toLong() ?: return null
        val tx = (range["${prefix}Tx"] as? Number)?.toLong() ?: return null
        return if (rx < 0 || tx < 0 || Long.MAX_VALUE - rx < tx) null else rx + tx
    }

    fun parseMobileBytes(rangeResult: Map<String, Any>?): Long? =
        if (rangeResult?.get("mobileSupported") == true) bytes(rangeResult, "mobile") else null

    fun parseWifiBytes(rangeResult: Map<String, Any>?): Long? = bytes(rangeResult, "wifi")

    fun mobile(ctx: Context, startMs: Long, endMs: Long) =
        parseMobileBytes(range(ctx, startMs, endMs, includeWifi = false))

    fun topApps(ctx: Context, startMs: Long, endMs: Long, limit: Int): List<Map<String, Any>> {
        check(supportsMobile && hasAccess(ctx) && endMs > startMs)
        val manager = checkNotNull(ctx.getSystemService(NetworkStatsManager::class.java))
        val totals = mutableMapOf<Int, Long>()
        val stats = checkNotNull(manager.querySummary(ConnectivityManager.TYPE_MOBILE, null, startMs, endMs))
        try {
            val bucket = NetworkStats.Bucket()
            while (stats.hasNextBucket()) {
                check(stats.getNextBucket(bucket))
                if (bucket.uid < 0 || bucket.rxBytes < 0 || bucket.txBytes < 0) continue
                val bytes = bucket.rxBytes + bucket.txBytes
                if (bytes > 0) totals[bucket.uid] = (totals[bucket.uid] ?: 0L) + bytes
            }
        } finally {
            stats.close()
        }

        // Never assign a shared UID to the first package, or add UID totals
        // to device totals. Package visibility can make this list incomplete.
        val pm = ctx.packageManager
        return totals.entries.sortedByDescending { it.value }.mapNotNull { (uid, bytes) ->
            try {
                val pkg = pm.getPackagesForUid(uid)?.singleOrNull() ?: return@mapNotNull null
                val info = pm.getApplicationInfo(pkg, 0)
                if (info.uid != uid || pm.getPackageInfo(pkg, 0).sharedUserId != null) return@mapNotNull null
                mapOf("packageName" to pkg, "appName" to pm.getApplicationLabel(info).toString(),
                    "mobileBytes" to bytes)
            } catch (_: Exception) {
                null
            }
        }.take(limit.coerceIn(1, 20))
    }
}
