package com.example.focusshift

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import java.util.concurrent.CopyOnWriteArrayList

/**
 * FR 9.5: Mutes distracting notifications during active focus sessions and
 * keeps them batched so FocusShift can deliver them together afterward.
 */
class FocusNotificationListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null) return
        if (!FocusBlockerState.isBlockingActive || !FocusBlockerState.muteNotifications) return
        if (sbn.packageName == packageName) return

        val extras = sbn.notification.extras
        val title = extras?.getCharSequence("android.title")?.toString() ?: ""
        val text = extras?.getCharSequence("android.text")?.toString() ?: ""
        batched.add(
            mapOf(
                "appName" to sbn.packageName,
                "title" to title,
                "text" to text,
                "timestampMs" to sbn.postTime
            )
        )
        try {
            cancelNotification(sbn.key)
        } catch (_: Exception) {
        }
    }

    companion object {
        private val batched = CopyOnWriteArrayList<Map<String, Any>>()

        fun consumeBatched(): List<Map<String, Any>> {
            val copy = batched.toList()
            batched.clear()
            return copy
        }
    }
}
