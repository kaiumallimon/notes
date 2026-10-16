package com.kal.notes

import android.app.WallpaperColors
import android.app.WallpaperManager
import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val METHOD_CHANNEL = "com.kal.notes/dynamic_theme"
    private val EVENT_CHANNEL = "com.kal.notes/dynamic_theme_events"

    private var eventSink: EventChannel.EventSink? = null
    private var wallpaperListener: Any? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // MethodChannel for synchronous / on-demand color requests
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getDynamicColors" -> {
                        val colors = extractDynamicColors()
                        result.success(colors)
                    }
                    else -> result.notImplemented()
                }
            }

        // EventChannel for real-time live wallpaper and configuration changes
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    registerWallpaperListener()
                    // Send initial colors immediately upon listening
                    notifyColorsChanged()
                }

                override fun onCancel(arguments: Any?) {
                    unregisterWallpaperListener()
                    eventSink = null
                }
            })
    }

    override fun onResume() {
        super.onResume()
        // When returning to app after changing wallpaper in Settings/Launcher
        notifyColorsChanged()
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        // When system UI mode or theme configuration updates
        notifyColorsChanged()
    }

    private fun notifyColorsChanged(overrideColors: WallpaperColors? = null) {
        mainHandler.post {
            try {
                val colors = extractDynamicColors(overrideColors)
                if (colors != null) {
                    eventSink?.success(colors)
                }
            } catch (e: Exception) {
                // Ignore failure during background state
            }
        }
    }

    private fun extractDynamicColors(overrideColors: WallpaperColors? = null): Map<String, Any>? {
        val result = mutableMapOf<String, Any>()

        // 1. Direct Wallpaper extraction from WallpaperManager (Android 8.1+ / API 27+)
        // This directly captures the user's active home screen wallpaper colors
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            try {
                val wallpaperManager = getSystemService(Context.WALLPAPER_SERVICE) as? WallpaperManager
                val wpColors = overrideColors ?: wallpaperManager?.getWallpaperColors(WallpaperManager.FLAG_SYSTEM)
                val wpPrimary = wpColors?.primaryColor?.toArgb()
                if (wpPrimary != null) {
                    val primaryLong = (wpPrimary.toLong() and 0xFFFFFFFFL) or 0xFF000000L
                    result["seedColor"] = primaryLong
                    result["wallpaperColor"] = primaryLong
                    result["primary"] = primaryLong
                }
                val wpSecondary = wpColors?.secondaryColor?.toArgb()
                if (wpSecondary != null) {
                    result["secondary"] = (wpSecondary.toLong() and 0xFFFFFFFFL) or 0xFF000000L
                }
                val wpTertiary = wpColors?.tertiaryColor?.toArgb()
                if (wpTertiary != null) {
                    result["tertiary"] = (wpTertiary.toLong() and 0xFFFFFFFFL) or 0xFF000000L
                }
            } catch (e: Exception) {
                // Ignore WallpaperManager exceptions
            }
        }

        // 2. Fallback to Android 12+ (API 31+) Monet system accents if wallpaper colors unavailable
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !result.containsKey("seedColor")) {
            try {
                val res = resources
                val currentTheme = theme

                val primaryAccent = res.getColor(android.R.color.system_accent1_500, currentTheme)
                val primaryLong = (primaryAccent.toLong() and 0xFFFFFFFFL) or 0xFF000000L
                result["seedColor"] = primaryLong
                result["primary"] = primaryLong
            } catch (e: Exception) {
                // Fall through
            }
        }

        return if (result.isNotEmpty()) result else null
    }

    private fun registerWallpaperListener() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            try {
                val wallpaperManager = getSystemService(Context.WALLPAPER_SERVICE) as? WallpaperManager
                val listener = WallpaperManager.OnColorsChangedListener { colors: WallpaperColors?, which: Int ->
                    if ((which and WallpaperManager.FLAG_SYSTEM) != 0) {
                        notifyColorsChanged(colors)
                    }
                }
                wallpaperListener = listener
                wallpaperManager?.addOnColorsChangedListener(listener, mainHandler)
            } catch (e: Exception) {
                // Ignore listener registration errors
            }
        }
    }

    private fun unregisterWallpaperListener() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1 && wallpaperListener != null) {
            try {
                val wallpaperManager = getSystemService(Context.WALLPAPER_SERVICE) as? WallpaperManager
                val listener = wallpaperListener as? WallpaperManager.OnColorsChangedListener
                if (listener != null) {
                    wallpaperManager?.removeOnColorsChangedListener(listener)
                }
            } catch (e: Exception) {
                // Ignore unregistration errors
            } finally {
                wallpaperListener = null
            }
        }
    }
}
