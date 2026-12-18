package com.elmahdi.mega

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.SharedPreferences
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.TrafficStats
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.PowerManager
import android.os.SystemClock
import androidx.core.app.NotificationManagerCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.graphics.drawable.IconCompat
import java.util.Calendar
import java.util.Locale

class LiveMonitorService : Service() {

    companion object {
        const val CHANNEL_ID = "live_speed"
        const val CHANNEL_NAME = "عداد السرعة الحي | Live Speed"
        const val NOTIFICATION_ID = 1001

        const val ACTION_START = "com.elmahdi.mega.START_MONITOR"
        const val ACTION_STOP = "com.elmahdi.mega.STOP_MONITOR"
        const val ACTION_APPLY = "com.elmahdi.mega.APPLY_SETTINGS"

        @Volatile
        var isRunning: Boolean = false
            private set

        fun start(context: Context) {
            val intent = Intent(context, LiveMonitorService::class.java).apply {
                action = ACTION_START
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, LiveMonitorService::class.java))
        }

        fun apply(context: Context) {
            if (!isRunning) return
            val intent = Intent(context, LiveMonitorService::class.java).apply {
                action = ACTION_APPLY
            }
            context.startService(intent)
        }
    }

    private var handlerThread: HandlerThread? = null
    private var handler: Handler? = null

    private var screenReceiver: BroadcastReceiver? = null
    private var isScreenOn = true

    private var previous: SpeedSample? = null
    private var lastUsageQueryMs: Long? = null
    private var cachedTodayMobileBytes: Long? = null
    private var cachedBundleRemainingBytes: Long? = null
    private var cachedDaysLeft: Int? = null
    private var arabic = true
    private var paused = false

    // Settings cached
    private var intervalMs = 2000L
    private var isBits = false
    private var isMobileOnly = true
    private var isDynamicIcon = true
    private var isScreenOffUpdate = false
    private var isHideOnWifi = false

    private val preferenceListener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
        if (key?.startsWith("flutter.bundle_") == true || key?.startsWith("flutter.live_monitor_") == true ||
            key == "flutter.locale") {
            handler?.post {
                loadSettings()
                resetSampling()
            }
        }
    }

    private val tickRunnable = object : Runnable {
        override fun run() {
            if (!isRunning) return
            if (!isScreenOn && !isScreenOffUpdate) return
            if (!NotificationManagerCompat.from(this@LiveMonitorService).areNotificationsEnabled()) {
                stopSelf()
                return
            }
            onTick()
            handler?.postDelayed(this, if (paused) 10000L else intervalMs)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        isRunning = true
        createNotificationChannel()
        loadSettings()

        val thread = HandlerThread("MegaLiveMonitorThread").apply { start() }
        handlerThread = thread
        handler = Handler(thread.looper)

        Prefs.get(this).registerOnSharedPreferenceChangeListener(preferenceListener)
        registerScreenReceiver()

        isScreenOn = getSystemService(PowerManager::class.java)?.isInteractive == true
        startForegroundServiceInternal(buildNotification(null))
        handler?.post(tickRunnable)
    }

    private fun resetSampling() {
        handler?.removeCallbacks(tickRunnable)
        previous = null
        lastUsageQueryMs = null
        cachedTodayMobileBytes = null
        cachedBundleRemainingBytes = null
        cachedDaysLeft = null
        handler?.post(tickRunnable)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!Prefs.get(this).getBoolean(Prefs.KEY_LIVE_MONITOR_ENABLED, false) ||
            !NotificationManagerCompat.from(this).areNotificationsEnabled()) {
            stopSelf()
            return START_NOT_STICKY
        }
        when (intent?.action) {
            ACTION_STOP -> {
                // User clicked "Stop" action from notification
                val prefs = Prefs.get(this)
                prefs.edit().putBoolean(Prefs.KEY_LIVE_MONITOR_ENABLED, false).apply()
                stopSelf()
                return START_NOT_STICKY
            }
            ACTION_APPLY -> handler?.post {
                loadSettings()
                resetSampling()
            }
        }
        return START_STICKY
    }

    private fun loadSettings() {
        val prefs = Prefs.get(this)
        arabic = prefs.getString("flutter.locale", "ar") != "en"
        val sec = Prefs.getInt(prefs, Prefs.KEY_LIVE_MONITOR_INTERVAL_SEC, 2).coerceIn(1, 10)
        intervalMs = sec * 1000L

        val unit = prefs.getString(Prefs.KEY_LIVE_MONITOR_UNIT, "bytes") ?: "bytes"
        isBits = unit == "bits"

        isMobileOnly = prefs.getBoolean(Prefs.KEY_LIVE_MONITOR_MOBILE_ONLY, true)
        val iconStyle = prefs.getString(Prefs.KEY_LIVE_MONITOR_ICON_STYLE, "dynamic") ?: "dynamic"
        isDynamicIcon = iconStyle == "dynamic"

        isScreenOffUpdate = prefs.getBoolean(Prefs.KEY_LIVE_MONITOR_SCREEN_OFF, false)
        isHideOnWifi = prefs.getBoolean(Prefs.KEY_LIVE_MONITOR_HIDE_ON_WIFI, false)
    }

    private fun registerScreenReceiver() {
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_SCREEN_OFF)
        }
        screenReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                handler?.post {
                    isScreenOn = intent?.action == Intent.ACTION_SCREEN_ON
                    resetSampling()
                }
            }
        }
        registerReceiver(screenReceiver, filter)
    }

    private fun onTick() {
        val elapsed = SystemClock.elapsedRealtime()
        val now = System.currentTimeMillis()
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val pause = isHideOnWifi && isConnectedToWifi()
        if (pause && paused && lastUsageQueryMs != null) return
        paused = pause
        val sample = if (pause) null else try {
            if (isMobileOnly) {
                SpeedSample(TrafficStats.getMobileRxBytes(), TrafficStats.getMobileTxBytes(), elapsed)
            } else {
                SpeedSample(TrafficStats.getTotalRxBytes(), TrafficStats.getTotalTxBytes(), elapsed)
            }
        } catch (_: Exception) { null }
        val speed = sample?.rateSince(previous)
        previous = sample
        if (!pause && (lastUsageQueryMs == null || elapsed - lastUsageQueryMs!! >= 60000L)) {
            refreshUsageStats(now)
            lastUsageQueryMs = elapsed
        }
        if (pause) lastUsageQueryMs = elapsed - 60000L
        if (isRunning) {
            try {
                manager.notify(NOTIFICATION_ID, buildNotification(speed))
            } catch (_: SecurityException) {
                stopSelf()
            }
        }
    }

    private fun isConnectedToWifi(): Boolean {
        return try {
            val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
            val net = cm?.activeNetwork ?: return false
            val caps = cm.getNetworkCapabilities(net) ?: return false
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
        } catch (_: Exception) {
            false
        }
    }

    private fun refreshUsageStats(now: Long) {
        cachedTodayMobileBytes = null
        cachedBundleRemainingBytes = null
        cachedDaysLeft = null
        if (!UsageQuery.hasAccess(this)) return
        val midnight = Calendar.getInstance().apply {
            timeInMillis = now
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        cachedTodayMobileBytes = UsageQuery.mobile(this, midnight, now)
        val prefs = Prefs.get(this)
        val size = Prefs.getLong(prefs, Prefs.KEY_BUNDLE_BYTES)
        val start = Prefs.getLong(prefs, Prefs.KEY_BUNDLE_START_MS)
        if (size <= 0 || start <= 0 || start > now) return
        val period = BundlePeriod.compute(start,
            Prefs.getInt(prefs, Prefs.KEY_BUNDLE_VALIDITY_DAYS, 30),
            prefs.getBoolean(Prefs.KEY_BUNDLE_AUTO_RENEW, true), now)
        if (period.isExpired) return
        val used = if (period.startMs == midnight) cachedTodayMobileBytes
            else UsageQuery.mobile(this, period.startMs, now)
        if (used != null && (period.startMs > midnight || cachedTodayMobileBytes?.let { it > used } != true)) {
            cachedBundleRemainingBytes = (size - used).coerceAtLeast(0L)
        }
        cachedDaysLeft = period.daysLeft(now)
    }

    private fun buildNotification(speed: Pair<Long, Long>?): Notification {
        val title = when {
            paused -> if (arabic) "العداد متوقف مؤقتاً على الواي فاي" else "Meter paused on Wi-Fi"
            speed != null -> formatSpeedTitle(speed.first, speed.second)
            else -> if (arabic) "بانتظار قراءة السرعة" else "Waiting for speed reading"
        }
        val text = if (paused) "MEGA" else formatUsageText()

        // Tap opens MainActivity
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openPending = PendingIntent.getActivity(
            this,
            1,
            openIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        // Stop Service Action
        val stopIntent = Intent(this, LiveMonitorService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPending = PendingIntent.getService(
            this,
            3,
            stopIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(text))
            .setContentIntent(openPending)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .addAction(0, if (arabic) "إيقاف" else "Stop", stopPending)

        // Set Dynamic Icon or Static Icon
        if (isDynamicIcon && speed != null) {
            val totalSpeed = speed.first + speed.second
            val iconText = formatCompactSpeed(totalSpeed)
            val bitmap = createSpeedBitmap(iconText)
            if (bitmap != null) {
                builder.setSmallIcon(IconCompat.createWithBitmap(bitmap))
            } else {
                builder.setSmallIcon(R.mipmap.ic_launcher)
            }
        } else {
            builder.setSmallIcon(R.mipmap.ic_launcher)
        }

        return builder.build()
    }

    private fun formatSpeedTitle(rxSpeed: Long, txSpeed: Long): String {
        return if (isBits) {
            val rxBits = rxSpeed * 8.0
            val txBits = txSpeed * 8.0
            "↓ ${formatBits(rxBits)}   ↑ ${formatBits(txBits)}"
        } else {
            "↓ ${formatBytes(rxSpeed)}/s   ↑ ${formatBytes(txSpeed)}/s"
        }
    }

    private fun formatUsageText(): String {
        val today = cachedTodayMobileBytes?.let { formatBytes(it) }
            ?: if (arabic) "غير متاح" else "Unavailable"
        val remaining = cachedBundleRemainingBytes?.let { formatBytes(it) }
            ?: if (arabic) "غير متاح" else "Unavailable"
        val days = cachedDaysLeft
        val usage = if (arabic) "الجوال اليوم ≈ $today" else "Mobile today ≈ $today"
        if (days == null) return usage
        return if (arabic) "$usage · المتبقي ≈ $remaining · الأيام $days"
            else "$usage · Left ≈ $remaining · Days $days"
    }

    private fun formatBytes(bytes: Long): String {
        if (bytes < 1024) return "$bytes B"
        val kb = bytes / 1024.0
        if (kb < 1024) return String.format(Locale.US, "%.1f KB", kb)
        val mb = kb / 1024.0
        if (mb < 1024) return String.format(Locale.US, "%.1f MB", mb)
        val gb = mb / 1024.0
        return String.format(Locale.US, "%.2f GB", gb)
    }

    private fun formatBits(bits: Double): String {
        if (bits < 1000) return "${bits.toInt()} bps"
        val kbps = bits / 1000.0
        if (kbps < 1000) return String.format(Locale.US, "%.0f Kbps", kbps)
        val mbps = kbps / 1000.0
        return String.format(Locale.US, "%.1f Mbps", mbps)
    }

    private fun formatCompactSpeed(bytesPerSec: Long): String {
        if (bytesPerSec <= 0) return "0K"
        val kb = if (isBits) bytesPerSec * 8 / 1000.0 else bytesPerSec / 1024.0
        if (kb < 1) return "<1K"
        return if (kb < 1000) {
            "${kb.toInt()}K"
        } else {
            val mb = kb / (if (isBits) 1000.0 else 1024.0)
            String.format(Locale.US, "%.1fM", mb)
        }
    }

    private fun createSpeedBitmap(text: String): Bitmap? {
        return try {
            val size = 64
            val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bitmap)
            canvas.drawColor(Color.TRANSPARENT)

            val paint = Paint().apply {
                isAntiAlias = true
                color = Color.WHITE
                textAlign = Paint.Align.CENTER
                typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
                textSize = if (text.length <= 2) 36f else (if (text.length == 3) 28f else 22f)
            }

            val yPos = (size / 2 - (paint.descent() + paint.ascent()) / 2)
            canvas.drawText(text, size / 2f, yPos, paint)
            bitmap
        } catch (_: Exception) {
            null
        }
    }

    private fun startForegroundServiceInternal(notification: Notification) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                ServiceCompat.startForeground(
                    this,
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (_: Exception) {
            stopSelf()
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = CHANNEL_NAME
                setShowBadge(false)
                enableLights(false)
                enableVibration(false)
                setSound(null, null)
            }
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            manager?.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        Prefs.get(this).unregisterOnSharedPreferenceChangeListener(preferenceListener)
        isRunning = false
        handler?.removeCallbacksAndMessages(null)
        handlerThread?.quitSafely()
        handlerThread = null
        handler = null

        screenReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: Exception) {}
            screenReceiver = null
        }

        super.onDestroy()
    }
}
