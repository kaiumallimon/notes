import 'dart:async';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Real-time service for capturing dynamic wallpaper colors from Android (Monet),
/// desktop accent colors, and live OS wallpaper updates.
class DynamicColorService extends ChangeNotifier with WidgetsBindingObserver {
  static const MethodChannel _methodChannel = MethodChannel('com.kal.notes/dynamic_theme');
  static const EventChannel _eventChannel = EventChannel('com.kal.notes/dynamic_theme_events');

  StreamSubscription? _eventSubscription;
  ColorScheme? _lightDynamic;
  ColorScheme? _darkDynamic;
  Color? _detectedSeedColor;
  bool _isListening = false;

  ColorScheme? get lightDynamic => _lightDynamic;
  ColorScheme? get darkDynamic => _darkDynamic;
  Color? get detectedSeedColor => _detectedSeedColor;

  DynamicColorService() {
    WidgetsBinding.instance.addObserver(this);
    init();
  }

  Future<void> init() async {
    // 1. Initial color acquisition
    await refresh();

    // 2. Start live EventChannel listener for real-time wallpaper changes
    _startListeningToLiveChanges();
  }

  void _startListeningToLiveChanges() {
    if (_isListening) return;
    try {
      _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
        (data) {
          if (data is Map) {
            _processColorData(Map<String, dynamic>.from(data));
          }
        },
        onError: (error) {
          if (kDebugMode) {
            debugPrint('DynamicColorService live events error: $error');
          }
        },
      );
      _isListening = true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('DynamicColorService could not subscribe to EventChannel: $e');
      }
    }
  }

  /// Refreshes the dynamic colors from Android Monet or DynamicColorPlugin
  Future<void> refresh() async {
    bool foundNative = false;

    // A. Attempt native Android Monet / Wallpaper extraction via custom channel
    try {
      final result = await _methodChannel.invokeMethod<Map>('getDynamicColors');
      if (result != null) {
        _processColorData(Map<String, dynamic>.from(result));
        foundNative = true;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Native dynamic color channel fallback to plugin: $e');
      }
    }

    if (foundNative) return;

    // B. Fallback to DynamicColorPlugin (CorePalette / AccentColor for all platforms)
    try {
      final corePalette = await DynamicColorPlugin.getCorePalette();
      if (corePalette != null) {
        final light = corePalette.toColorScheme();
        final dark = corePalette.toColorScheme(brightness: Brightness.dark);
        _updateSchemes(light, dark, Color(corePalette.primary.get(40)));
        return;
      }
    } catch (_) {}

    try {
      final accentColor = await DynamicColorPlugin.getAccentColor();
      if (accentColor != null) {
        final light = ColorScheme.fromSeed(seedColor: accentColor, brightness: Brightness.light);
        final dark = ColorScheme.fromSeed(seedColor: accentColor, brightness: Brightness.dark);
        _updateSchemes(light, dark, accentColor);
      }
    } catch (_) {}
  }

  void _processColorData(Map<String, dynamic> data) {
    try {
      final seedInt = data['wallpaperColor'] as int? ??
          data['seedColor'] as int? ??
          data['primary'] as int?;
      if (seedInt != null) {
        final seedColor = Color(seedInt);
        final light = ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.light);
        final dark = ColorScheme.fromSeed(seedColor: seedColor, brightness: Brightness.dark);

        _updateSchemes(light, dark, seedColor);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error processing color data: $e');
      }
    }
  }

  void _updateSchemes(ColorScheme light, ColorScheme dark, Color seed) {
    final hasChanged = _detectedSeedColor != seed;
    if (hasChanged || _lightDynamic == null) {
      _detectedSeedColor = seed;
      _lightDynamic = light;
      _darkDynamic = dark;
      notifyListeners();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When returning to app after changing wallpaper in Settings or Launcher
    if (state == AppLifecycleState.resumed) {
      refresh();
    }
  }

  @override
  void didChangePlatformBrightness() {
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _eventSubscription?.cancel();
    super.dispose();
  }
}
