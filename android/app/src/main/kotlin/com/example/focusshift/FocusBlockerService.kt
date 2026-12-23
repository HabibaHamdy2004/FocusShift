package com.example.focusshift

import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat

object FocusBlockerState {
    @Volatile
    var isBlockingActive: Boolean = false

    @Volatile
    var muteNotifications: Boolean = false

    @Volatile
    var blockedApps: Set<String> = emptySet()

    @Volatile
    var endAtMs: Long = 0L

    @Volatile
    var ifThenPlan: String = ""
}

/**
 * FR 9.3: Foreground service monitoring active app via UsageStatsManager
 * and nudging the student gently back to FocusShift if a blocked app opens.
 */
class FocusBlockerService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val checkIntervalMs = 2000L

    private val checker = object : Runnable {
        override fun run() {
            if (!FocusBlockerState.isBlockingActive || System.currentTimeMillis() > FocusBlockerState.endAtMs) {
                stopSelf()
                return
            }
            checkForegroundApp()
            handler.postDelayed(this, checkIntervalMs)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        FocusNotificationReceiver.ensureChannel(this, "focusshift_focus")
        val notif = NotificationCompat.Builder(this, "focusshift_focus")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle("FocusShift active")
            .setContentText(
                FocusBlockerState.ifThenPlan.ifBlank { "Distraction shield is on during your focus session." }
            )
            .setOngoing(true)
            .build()
        startForeground(7701, notif)
        handler.removeCallbacks(checker)
        handler.post(checker)
        return START_NOT_STICKY
    }

    private fun checkForegroundApp() {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager ?: return
        val end = System.currentTimeMillis()
        val start = end - 5000L
        val events = usm.queryEvents(start, end)
        val event = UsageEvents.Event()
        var lastPkg: String? = null
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED) {
                lastPkg = event.packageName
            }
        }
        if (lastPkg != null && lastPkg != packageName && FocusBlockerState.blockedApps.contains(lastPkg)) {
            val bringBack = Intent(this, MainActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            }
            startActivity(bringBack)
        }
    }

    override fun onDestroy() {
        handler.removeCallbacks(checker)
        FocusBlockerState.isBlockingActive = false
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
