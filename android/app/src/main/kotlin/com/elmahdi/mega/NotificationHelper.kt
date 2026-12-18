package com.elmahdi.mega

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat

object NotificationHelper {
    const val CHANNEL_ALERTS = "alerts"
    const val CHANNEL_URGENT = "urgent"
    const val CHANNEL_SUMMARY = "summary"
    const val CHANNEL_LIVE = "live_speed"

    fun createChannels(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return

            // Alerts channel (DEFAULT)
            val alertsChannel = NotificationChannel(
                CHANNEL_ALERTS,
                "تنبيهات الباقة | Bundle Alerts",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "تنبيهات الاستهلاك | Usage alerts"
            }
            manager.createNotificationChannel(alertsChannel)

            // Urgent channel (HIGH)
            val urgentChannel = NotificationChannel(
                CHANNEL_URGENT,
                "تنبيهات عاجلة | Urgent Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "نفاد الباقة | Bundle exhausted"
                enableVibration(true)
            }
            manager.createNotificationChannel(urgentChannel)

        }
    }

    fun showAlert(context: Context, alert: AlertToFire): Boolean {
        createChannels(context)

        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            alert.ruleId.hashCode(),
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val channelId = when (alert.channel) {
            "urgent" -> CHANNEL_URGENT
            else -> CHANNEL_ALERTS
        }

        val priority = if (alert.isUrgent) {
            NotificationCompat.PRIORITY_HIGH
        } else {
            NotificationCompat.PRIORITY_DEFAULT
        }

        val notification = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(android.R.drawable.stat_sys_warning)
            .setContentTitle(alert.title)
            .setContentText(alert.body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(alert.body))
            .setPriority(priority)
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .build()

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        if (manager == null || !manager.areNotificationsEnabled() ||
            manager.getNotificationChannel(channelId)?.importance == NotificationManager.IMPORTANCE_NONE) return false
        return try {
            manager.notify(alert.ruleId.hashCode(), notification)
            true
        } catch (_: SecurityException) {
            false
        }
    }
}
