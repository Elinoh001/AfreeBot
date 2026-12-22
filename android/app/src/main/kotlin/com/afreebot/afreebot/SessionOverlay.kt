package com.afreebot.afreebot

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.text.format.DateUtils
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import kotlin.math.abs

class SessionOverlay(private val context: Context) {
    private val windowManager = context.getSystemService(WindowManager::class.java)
    private val handler = Handler(Looper.getMainLooper())
    private val slop = ViewConfiguration.get(context).scaledTouchSlop
    private var root: LinearLayout? = null
    private var header: TextView? = null
    private var body: LinearLayout? = null
    private var status: TextView? = null
    private var pause: Button? = null
    private var expanded = false
    private var startX = 0
    private var startY = 0
    private var touchX = 0f
    private var touchY = 0f
    private var moved = false

    private val params = WindowManager.LayoutParams(
        WindowManager.LayoutParams.WRAP_CONTENT,
        WindowManager.LayoutParams.WRAP_CONTENT,
        overlayType(),
        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
        PixelFormat.TRANSLUCENT
    ).apply {
        gravity = Gravity.TOP or Gravity.START
        x = dp(12)
        y = dp(120)
    }

    private val ticker = object : Runnable {
        override fun run() {
            refresh()
            if (root != null) handler.postDelayed(this, 1000)
        }
    }

    @Suppress("DEPRECATION")
    private fun overlayType() =
        if (Build.VERSION.SDK_INT >= 26) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        else WindowManager.LayoutParams.TYPE_PHONE

    private fun dp(value: Int) = (value * context.resources.displayMetrics.density).toInt()

    fun show() {
        android.util.Log.i("AfreeBotOverlay", "show() appele, autorisee=${Settings.canDrawOverlays(context)}")
        if (root != null) return
        if (!Settings.canDrawOverlays(context)) {
            handler.post {
                SessionService.update(SessionService.status, "Superposition non autorisee dans les reglages Android")
            }
            return
        }
        val view = build()
        try {
            windowManager.addView(view, params)
            root = view
            handler.removeCallbacks(ticker)
            handler.post(ticker)
        } catch (e: Exception) {
            android.util.Log.e("AfreeBotOverlay", "addView a echoue", e)
            handler.post {
                SessionService.update(SessionService.status, "Superposition impossible : ${e.message}")
            }
            root = null
        }
    }

    fun hide() {
        handler.removeCallbacks(ticker)
        root?.let { try { windowManager.removeView(it) } catch (_: Exception) {} }
        root = null
    }

    fun refresh() {
        val state = SessionService.status
        val time = DateUtils.formatElapsedTime(SessionService.elapsed() / 1000)
        val label = when (state) {
            "RUNNING" -> "En cours"
            "PAUSED" -> "En pause"
            else -> state
        }
        header?.text = if (expanded) "AfreeBot" else time
        status?.text = "$label\n$time"
        pause?.text = if (state == "PAUSED") "REPRENDRE" else "PAUSE"
        keepOnScreen()
    }

    private fun keepOnScreen() {
        val view = root ?: return
        if (view.width == 0) return
        val metrics = context.resources.displayMetrics
        val x = params.x.coerceIn(0, maxOf(0, metrics.widthPixels - view.width))
        val y = params.y.coerceIn(0, maxOf(0, metrics.heightPixels - view.height))
        if (x != params.x || y != params.y) {
            params.x = x
            params.y = y
            windowManager.updateViewLayout(view, params)
        }
    }

    private fun command(action: String) {
        context.startService(Intent(context, SessionService::class.java).setAction(action))
    }

    private fun toggle() {
        expanded = !expanded
        body?.visibility = if (expanded) View.VISIBLE else View.GONE
        refresh()
        root?.let { windowManager.updateViewLayout(it, params) }
    }

    private val drag = View.OnTouchListener { _, event ->
        when (event.action) {
            MotionEvent.ACTION_DOWN -> {
                startX = params.x
                startY = params.y
                touchX = event.rawX
                touchY = event.rawY
                moved = false
            }
            MotionEvent.ACTION_MOVE -> {
                val dx = (event.rawX - touchX).toInt()
                val dy = (event.rawY - touchY).toInt()
                if (abs(dx) > slop || abs(dy) > slop) moved = true
                if (moved) {
                    params.x = startX + dx
                    params.y = startY + dy
                    root?.let { windowManager.updateViewLayout(it, params) }
                }
            }
            MotionEvent.ACTION_UP -> if (!moved) toggle()
        }
        true
    }

    private fun build(): LinearLayout {
        val shape = GradientDrawable().apply {
            setColor(0xEE00796B.toInt())
            cornerRadius = dp(24).toFloat()
        }
        val title = TextView(context).apply {
            setTextColor(Color.WHITE)
            textSize = 16f
            setPadding(dp(8), dp(8), dp(8), dp(8))
            setOnTouchListener(drag)
        }
        val info = TextView(context).apply {
            setTextColor(Color.WHITE)
            textSize = 14f
        }
        val pauseButton = Button(context).apply {
            textSize = 12f
            setOnClickListener {
                command(if (SessionService.status == "PAUSED") SessionService.RESUME else SessionService.PAUSE)
            }
        }
        val stopButton = Button(context).apply {
            text = "ARRÊTER"
            textSize = 12f
            setOnClickListener { command(SessionService.STOP) }
        }
        val content = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            visibility = View.GONE
            addView(info)
            addView(pauseButton)
            addView(stopButton)
        }
        header = title
        status = info
        pause = pauseButton
        body = content
        expanded = false
        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            background = shape
            setPadding(dp(8), dp(4), dp(8), dp(8))
            addView(title)
            addView(content)
        }
    }
}

