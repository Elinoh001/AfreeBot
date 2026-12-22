package com.afreebot.afreebot

import android.app.*
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.*

class SessionService : Service() {
    companion object {
        const val START = "start"
        const val PAUSE = "pause"
        const val RESUME = "resume"
        const val STOP = "stop"
        const val ACTIVATE = "com.afreebot.ACTIVATE"
        private const val CHANNEL = "session"

        var status = "IDLE"
            private set
        private var error: String? = null
        private var total = 0L
        private var since = 0L
        var listener: (() -> Unit)? = null

        fun elapsed() =
            total + if (status == "RUNNING") SystemClock.elapsedRealtime() - since else 0L

        fun snapshot() = mapOf("status" to status, "elapsed" to elapsed(), "error" to error)

        fun update(value: String, message: String? = null) {
            status = value
            error = message
            listener?.invoke()
        }
    }

    private val overlay by lazy { SessionOverlay(this) }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            START -> try {
                total = 0
                since = SystemClock.elapsedRealtime()
                val notification = build("RUNNING")
                if (Build.VERSION.SDK_INT >= 34) {
                    startForeground(1, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
                } else {
                    startForeground(1, notification)
                }
                manager().cancel(2); overlay.show()
                update("RUNNING")
            } catch (e: Exception) {
                update("ERROR", "Service impossible : ${e.message}")
                stopSelf()
            }
            PAUSE -> if (status == "RUNNING") {
                total = elapsed()
                update("PAUSED")
                manager().notify(1, build("PAUSED")); overlay.refresh()
            }
            RESUME -> if (status == "PAUSED") {
                since = SystemClock.elapsedRealtime()
                update("RUNNING")
                manager().notify(1, build("RUNNING")); overlay.refresh()
            }
            STOP -> if (status == "RUNNING" || status == "PAUSED") {
                total = elapsed()
                update("STOPPING")
                overlay.hide(); stopForeground(STOP_FOREGROUND_REMOVE)
                update("STOPPED")
                manager().notify(2, build("STOPPED"))
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        overlay.hide()
        if (status == "RUNNING" || status == "PAUSED") {
            total = elapsed()
            update("STOPPED")
        }
        super.onDestroy()
    }

    private fun manager() = getSystemService(NotificationManager::class.java)

    private fun action(name: String, label: String): Notification.Action {
        val pending = PendingIntent.getService(
            this, name.hashCode(),
            Intent(this, SessionService::class.java).setAction(name),
            PendingIntent.FLAG_IMMUTABLE
        )
        return Notification.Action.Builder(0, label, pending).build()
    }

    private fun open(name: String) = PendingIntent.getActivity(
        this, name.hashCode(),
        Intent(this, MainActivity::class.java).setAction(name),
        PendingIntent.FLAG_IMMUTABLE
    )

    private fun build(state: String): Notification {
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager().createNotificationChannel(
                NotificationChannel(CHANNEL, "Session", NotificationManager.IMPORTANCE_LOW)
            )
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val time = android.text.format.DateUtils.formatElapsedTime(elapsed() / 1000)
        builder.setSmallIcon(android.R.drawable.ic_media_play)
            .setContentIntent(open(Intent.ACTION_VIEW))
            .setOnlyAlertOnce(true)
        when (state) {
            "RUNNING" -> builder.setContentTitle("Session en cours")
                .setWhen(System.currentTimeMillis() - elapsed())
                .setUsesChronometer(true)
                .addAction(action(PAUSE, "PAUSE"))
                .addAction(action(STOP, "ARRÊTER"))
            "PAUSED" -> builder.setContentTitle("Session en pause")
                .setContentText("Durée : $time")
                .setShowWhen(false)
                .addAction(action(RESUME, "REPRENDRE"))
                .addAction(action(STOP, "ARRÊTER"))
            else -> builder.setContentTitle("Session arrêtée")
                .setContentText("Durée : $time")
                .addAction(Notification.Action.Builder(0, "ACTIVER", open(ACTIVATE)).build())
        }
        return builder.build()
    }
}

