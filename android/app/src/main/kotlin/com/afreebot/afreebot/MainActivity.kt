package com.afreebot.afreebot

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val prefs by lazy { getSharedPreferences("session", MODE_PRIVATE) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "afreebot/session").setMethodCallHandler { call, result ->
            when (call.method) {
                "apps" -> result.success(apps())
                "selected" -> result.success(prefs.getString("label", null))
                "select" -> {
                    prefs.edit()
                        .putString("package", call.argument<String>("package"))
                        .putString("label", call.argument<String>("label"))
                        .apply()
                    result.success(null)
                }
                "start" -> { activate(); result.success(null) }
                "pause", "resume", "stop" -> {
                    val status = SessionService.status
                    if (status == "RUNNING" || status == "PAUSED") {
                        startService(Intent(this, SessionService::class.java).setAction(call.method))
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "afreebot/session/events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    SessionService.listener = { events.success(SessionService.snapshot()) }
                    events.success(SessionService.snapshot())
                }

                override fun onCancel(arguments: Any?) {
                    SessionService.listener = null
                }
            }
        )
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) handle(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handle(intent)
    }

    private fun handle(intent: Intent) {
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (intent.action == SessionService.ACTIVATE && !fromHistory) {
            intent.action = null
            activate()
        }
    }

    private fun apps(): List<Map<String, String>> {
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return packageManager.queryIntentActivities(launcher, 0)
            .map {
                mapOf(
                    "package" to it.activityInfo.packageName,
                    "label" to it.loadLabel(packageManager).toString()
                )
            }
            .distinctBy { it["package"] }
            .sortedBy { it["label"]?.lowercase() }
    }

    private fun activate() {
        if (SessionService.status in listOf("STARTING", "RUNNING", "PAUSED")) return
        if (!Settings.canDrawOverlays(this)) {
            startActivity(
                Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))
            )
            return SessionService.update("ERROR", "Autorisez l'affichage par-dessus les applications, puis touchez ACTIVER")
        }
        val target = prefs.getString("package", null)
            ?: return SessionService.update("ERROR", "Choisissez d'abord l'application Afree")
        val launch = packageManager.getLaunchIntentForPackage(target)
            ?: return SessionService.update("ERROR", "Application introuvable : est-elle installée ?")

        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
            return
        }

        SessionService.update("STARTING")
        try {
            startActivity(launch)
            val service = Intent(this, SessionService::class.java).setAction(SessionService.START)
            if (Build.VERSION.SDK_INT >= 26) startForegroundService(service) else startService(service)
        } catch (e: Exception) {
            SessionService.update("ERROR", "Ouverture impossible : ${e.message}")
        }
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code != 1) return
        if (results.firstOrNull() == PackageManager.PERMISSION_GRANTED) activate()
        else SessionService.update("ERROR", "Autorisez les notifications dans les réglages Android")
    }
}

