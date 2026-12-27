import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui_media/src/engine_support.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

/// Keeps the screen on while any video plays, on Android and the web; the
/// engines of the other platforms do it themselves.
@internal
abstract final class VideoWakelock {
  static final Set<Object> _playing = {};
  static bool _isOn = false;

  @visibleForTesting
  static void reset() {
    _playing.clear();
    _isOn = false;
  }

  static void hold(
    Object player, {
    required bool isPlaying,
    required bool isWeb,
  }) {
    if (!isWeb && defaultTargetPlatform != TargetPlatform.android) return;
    isPlaying ? _playing.add(player) : _playing.remove(player);
    // Later, so that a turn that passes to another player leaves no gap.
    scheduleMicrotask(_switch);
  }

  static Future<void> _switch() async {
    final isOn = _playing.isNotEmpty;
    if (isOn == _isOn) return;
    _isOn = isOn;
    try {
      await WakelockPlusPlatformInterface.instance.toggle(enable: isOn);
    } on Object catch (error, stack) {
      reportEngineError(error, stack, 'while holding the screen on');
    }
  }
}
