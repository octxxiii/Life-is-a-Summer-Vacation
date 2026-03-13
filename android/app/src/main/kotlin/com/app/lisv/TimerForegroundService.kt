package com.app.lisv

import android.app.Service
import android.content.Intent
import android.os.IBinder

class TimerForegroundService : Service() {
    private var startedAtEpochMs: Long = 0L

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startedAtEpochMs = intent?.getLongExtra("startedAt", 0L) ?: 0L
        startForeground(
            NotificationHelper.NOTIFICATION_ID,
            NotificationHelper.createNotification(this, "집중 중", "25:00"),
        )
        return START_STICKY
    }

    fun handleFocusTimerComplete() {
        TimerMethodChannel.notifyTimerComplete()
        stopSelf()
    }
}
