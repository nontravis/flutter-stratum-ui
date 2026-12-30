import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The keys the device itself acts on, which loading lets through.
final Set<LogicalKeyboardKey> _deviceKeys = {
  LogicalKeyboardKey.audioVolumeDown,
  LogicalKeyboardKey.audioVolumeMute,
  LogicalKeyboardKey.audioVolumeUp,
  LogicalKeyboardKey.brightnessDown,
  LogicalKeyboardKey.brightnessUp,
  LogicalKeyboardKey.headsetHook,
  LogicalKeyboardKey.mediaApps,
  LogicalKeyboardKey.mediaAudioTrack,
  LogicalKeyboardKey.mediaClose,
  LogicalKeyboardKey.mediaFastForward,
  LogicalKeyboardKey.mediaLast,
  LogicalKeyboardKey.mediaPause,
  LogicalKeyboardKey.mediaPlay,
  LogicalKeyboardKey.mediaPlayPause,
  LogicalKeyboardKey.mediaRecord,
  LogicalKeyboardKey.mediaRewind,
  LogicalKeyboardKey.mediaSkip,
  LogicalKeyboardKey.mediaSkipBackward,
  LogicalKeyboardKey.mediaSkipForward,
  LogicalKeyboardKey.mediaStepBackward,
  LogicalKeyboardKey.mediaStepForward,
  LogicalKeyboardKey.mediaStop,
  LogicalKeyboardKey.mediaTopMenu,
  LogicalKeyboardKey.mediaTrackNext,
  LogicalKeyboardKey.mediaTrackPrevious,
  LogicalKeyboardKey.microphoneVolumeDown,
  LogicalKeyboardKey.microphoneVolumeMute,
  LogicalKeyboardKey.microphoneVolumeUp,
  LogicalKeyboardKey.power,
  LogicalKeyboardKey.powerOff,
};

/// Takes [event] while something loads, so it reaches no control or shortcut,
/// unless it is a key of the device.
KeyEventResult handleKeyWhileLoading(KeyEvent event) =>
    _deviceKeys.contains(event.logicalKey)
    ? KeyEventResult.ignored
    : KeyEventResult.handled;
