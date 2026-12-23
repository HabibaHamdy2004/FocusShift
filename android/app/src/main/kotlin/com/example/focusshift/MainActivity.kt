package com.example.focusshift

import android.app.AlarmManager
import android.app.AppOpsManager
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Process
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.focusshift/native"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getPermissionStatus" -> {
                        result.success(
                            mapOf(
                                "notifications" to NotificationManagerCompat.from(this).areNotificationsEnabled(),
                                "usageStats" to hasUsageStatsPermission(),
                                "overlay" to Settings.canDrawOverlays(this),
                                "notificationListener" to hasNotificationListenerPermission()
                            )
                        )
                    }

                    "openPermissionSettings" -> {
                        val type = call.argument<String>("type") ?: "notifications"
                        openSettingsFor(type)
                        result.success(true)
                    }

                    "showNotification" -> {
                        val id = call.argument<Int>("id") ?: 1001
                        val title = call.argument<String>("title") ?: "FocusShift"
                        val body = call.argument<String>("body") ?: ""
                        val channelId = call.argument<String>("channelId") ?: "focusshift_general"
                        val isPrivate = call.argument<Boolean>("isPrivate") ?: false
                        FocusNotificationReceiver.showLocalNotification(
                            this, id, title, body, channelId, isPrivate
                        )
                        result.success(true)
                    }

                    "scheduleNotification" -> {
                        val id = call.argument<Int>("id") ?: 1002
                        val title = call.argument<String>("title") ?: "FocusShift"
                        val body = call.argument<String>("body") ?: ""
                        val triggerAtMs = call.argument<Long>("triggerAtMs") ?: 0L
                        val channelId = call.argument<String>("channelId") ?: "focusshift_reminders"
                        val isPrivate = call.argument<Boolean>("isPrivate") ?: false
                        scheduleAlarm(id, title, body, triggerAtMs, channelId, isPrivate)
                        result.success(true)
                    }

                    "cancelNotification" -> {
                        val id = call.argument<Int>("id") ?: 0
                        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        val intent = Intent(this, FocusNotificationReceiver::class.java)
                        val pi = PendingIntent.getBroadcast(
                            this, id, intent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        am.cancel(pi)
                        result.success(true)
                    }

                    "startFocusBlocking" -> {
                        val apps = call.argument<List<String>>("blockedApps") ?: emptyList()
                        val mute = call.argument<Boolean>("muteNotifications") ?: false
                        val endAtMs = call.argument<Long>("endAtMs") ?: 0L
                        val ifThen = call.argument<String>("ifThenPlan") ?: ""
                        FocusBlockerState.blockedApps = apps.toSet()
                        FocusBlockerState.muteNotifications = mute
                        FocusBlockerState.endAtMs = endAtMs
                        FocusBlockerState.ifThenPlan = ifThen
                        FocusBlockerState.isBlockingActive = true
                        if (hasUsageStatsPermission()) {
                            val svc = Intent(this, FocusBlockerService::class.java)
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                startForegroundService(svc)
                            } else {
                                startService(svc)
                            }
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }

                    "stopFocusBlocking" -> {
                        FocusBlockerState.isBlockingActive = false
                        FocusBlockerState.muteNotifications = false
                        stopService(Intent(this, FocusBlockerService::class.java))
                        result.success(true)
                    }

                    "consumeBatchedNotifications" -> {
                        result.success(FocusNotificationListener.consumeBatched())
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun scheduleAlarm(
        id: Int,
        title: String,
        body: String,
        triggerAtMs: Long,
        channelId: String,
        isPrivate: Boolean
    ) {
        if (triggerAtMs <= System.currentTimeMillis()) return
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, FocusNotificationReceiver::class.java).apply {
            putExtra("id", id)
            putExtra("title", title)
            putExtra("body", body)
            putExtra("channelId", channelId)
            putExtra("isPrivate", isPrivate)
        }
        val pi = PendingIntent.getBroadcast(
            this, id, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun hasNotificationListenerPermission(): Boolean {
        val cn = ComponentName(this, FocusNotificationListener::class.java)
        val flat = Settings.Secure.getString(contentResolver, "enabled_notification_listeners")
        return flat != null && flat.contains(cn.flattenToString())
    }

    private fun openSettingsFor(type: String) {
        val intent = when (type) {
            "usageStats" -> Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
            "overlay" -> Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)
            "notificationListener" -> Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            else -> Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            }
        }
        try {
            startActivity(intent)
        } catch (_: Exception) {
        }
    }
}
