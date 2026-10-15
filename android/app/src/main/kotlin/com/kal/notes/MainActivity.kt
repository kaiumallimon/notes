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

    private fun notifyColorsChanged() {
        mainHandler.post {
            try {
                val colors = extractDynamicColors()
                if (colors != null) {
                    eventSink?.success(colors)
                }
            } catch (e: Exception) {
                // Ignore failure during background state
            }
        }
    }

    private fun extractDynamicColors(): Map<String, Any>? {
        val result = mutableMapOf<String, Any>()

        // 1. Android 12+ (API 31+): Extract Monet system accent and tonal palette
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            try {
                val res = resources
                val currentTheme = theme

                // Core Monet accent colors
                val primaryAccent = res.getColor(android.R.color.system_accent1_500, currentTheme)
                val primaryContainer = res.getColor(android.R.color.system_accent1_100, currentTheme)
                val secondaryAccent = res.getColor(android.R.color.system_accent2_500, currentTheme)
                val secondaryContainer = res.getColor(android.R.color.system_accent2_100, currentTheme)
                val tertiaryAccent = res.getColor(android.R.color.system_accent3_500, currentTheme)
                val tertiaryContainer = res.getColor(android.R.color.system_accent3_100, currentTheme)

                // Neutral surfaces
                val neutralSurface = res.getColor(android.R.color.system_neutral1_900, currentTheme)
                val neutralVariant = res.getColor(android.R.color.system_neutral2_500, currentTheme)

                result["primary"] = primaryAccent
                result["primaryContainer"] = primaryContainer
                result["secondary"] = secondaryAccent
                result["secondaryContainer"] = secondaryContainer
                result["tertiary"] = tertiaryAccent
                result["tertiaryContainer"] = tertiaryContainer
                result["surface"] = neutralSurface
                result["outline"] = neutralVariant
                result["seedColor"] = primaryAccent
            } catch (e: Exception) {
                // Fall through to WallpaperManager
            }
        }

        // 2. Android 8.1+ (API 27+): Extract primary wallpaper seed from WallpaperManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            try {
                val wallpaperManager = getSystemService(Context.WALLPAPER_SERVICE) as? WallpaperManager
                val wpColors = wallpaperManager?.getWallpaperColors(WallpaperManager.FLAG_SYSTEM)
                val wpPrimary = wpColors?.primaryColor?.toArgb()
                if (wpPrimary != null) {
                    if (!result.containsKey("seedColor")) {
                        result["seedColor"] = wpPrimary
                    }
                    result["wallpaperColor"] = wpPrimary
                }
            } catch (e: Exception) {
                // Ignore WallpaperManager exceptions
            }
        }

        return if (result.isNotEmpty()) result else null
    }

    private fun registerWallpaperListener() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            try {
                val wallpaperManager = getSystemService(Context.WALLPAPER_SERVICE) as? WallpaperManager
                val listener = WallpaperManager.OnColorsChangedListener { _: WallpaperColors?, which: Int ->
                    if ((which and WallpaperManager.FLAG_SYSTEM) != 0) {
                        notifyColorsChanged()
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
