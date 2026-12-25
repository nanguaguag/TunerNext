import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Centralized runtime capability queries so mobile and desktop platforms share
/// one UI tree while gracefully degrading unsupported OS-specific features.
class PlatformCapabilities {
  PlatformCapabilities._();

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static bool get isMacOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  static bool get isWindows =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  static bool get isLinux =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

  static bool get isApple => isMacOS || isIOS;

  static bool get isDesktop => isMacOS || isWindows || isLinux;

  /// Only Android runs a dedicated foreground media playback service and
  /// notification transport for background metronome sessions.
  static bool get supportsMetronomeTransport => isAndroid;

  /// Only Android allows an Activity window to render over the lock screen.
  static bool get supportsDisplayOnLockScreen => isAndroid;

  /// Android (12+), macOS (NSColor.controlAccentColor), and Windows
  /// (DwmGetColorizationColor) expose a native system accent color.
  static bool get supportsSystemAccentColor =>
      isAndroid || isMacOS || isWindows;

  /// Desktop platforms do not have tactile vibration motors for metronome beats.
  static bool get supportsSoundVibration => !isDesktop;

  static String get defaultMetronomeAudioApi {
    if (kIsWeb) return 'WebAudio';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'AudioTrack',
      TargetPlatform.iOS || TargetPlatform.macOS => 'AVAudioEngine',
      TargetPlatform.windows => 'WASAPI',
      TargetPlatform.linux => 'PulseAudio',
      TargetPlatform.fuchsia => 'Audio',
    };
  }
}
