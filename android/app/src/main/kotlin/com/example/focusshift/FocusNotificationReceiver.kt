package com.example.focusshift

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat

class FocusNotificationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("id", (System.currentTimeMillis() and 0x7FFFFFFF).toInt())
        val title = intent.getStringExtra("title") ?: "FocusShift"
        val body = intent.getStringExtra("body") ?: ""
        val channelId = intent.getStringExtra("channelId") ?: "focusshift_reminders"
        val isPrivate = intent.getBooleanExtra("isPrivate", false)

        showLocalNotification(context, id, title, body, channelId, isPrivate)
    }

    companion object {
        fun ensureChannel(context: Context, channelId: String) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                if (nm.getNotificationChannel(channelId) == null) {
                    val channel = NotificationChannel(
                        channelId,
                        if (channelId == "focusshift_focus") "Focus Sessions" else "FocusShift Reminders",
                        NotificationManager.IMPORTANCE_DEFAULT
                    )
                    nm.createNotificationChannel(channel)
                }
            }
        }

        fun showLocalNotification(
            context: Context,
            id: Int,
            title: String,
            body: String,
            channelId: String,
            isPrivate: Boolean
        ) {
            ensureChannel(context, channelId)
            val safeBody = if (isPrivate) "New private message in FocusShift." else body
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val notification = NotificationCompat.Builder(context, channelId)
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle(title)
                .setContentText(safeBody)
                .setAutoCancel(true)
                .setVisibility(
                    if (isPrivate) NotificationCompat.VISIBILITY_PRIVATE
                    else NotificationCompat.VISIBILITY_PUBLIC
                )
                .build()
            nm.notify(id, notification)
        }
    }
}
