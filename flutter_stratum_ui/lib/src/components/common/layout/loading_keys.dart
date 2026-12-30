import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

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

/// The keys a notice needs: to move among its controls, press one, and close.
final Set<LogicalKeyboardKey> _noticeKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.escape,
  LogicalKeyboardKey.gameButtonA,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.shiftLeft,
  LogicalKeyboardKey.shiftRight,
  LogicalKeyboardKey.space,
  LogicalKeyboardKey.tab,
};

/// Whether a notice reached from over a loading layer lets [event] go on; any
/// other key, or one with Ctrl, Alt, or Meta held, would run a shortcut of the
/// app under the layer.
bool passesFromNoticeWhileLoading(KeyEvent event) {
  final keyboard = HardwareKeyboard.instance;
  return _deviceKeys.contains(event.logicalKey) ||
      _noticeKeys.contains(event.logicalKey) &&
          !keyboard.isControlPressed &&
          !keyboard.isAltPressed &&
          !keyboard.isMetaPressed;
}

/// The notice host's keyboard way into its notices, which stay usable over a
/// layer that takes every key while it loads.
@internal
class NoticeShortcutScope extends InheritedWidget {
  const new({super.key, required this.reach, required super.child});

  /// Focuses the newest notice when the event is the host's notice shortcut;
  /// `isLoading` says whether the layer it came from still loads.
  final void Function(KeyEvent event, ValueGetter<bool> isLoading) reach;

  @override
  bool updateShouldNotify(NoticeShortcutScope oldWidget) => false;
}

/// Takes [event] while something loads, so it reaches no control or shortcut,
/// unless it is a key of the device. The notice shortcut above [context]
/// still reaches its notice.
KeyEventResult handleKeyWhileLoading(
  BuildContext context,
  KeyEvent event, {
  required ValueGetter<bool> isLoading,
}) {
  if (_deviceKeys.contains(event.logicalKey)) return KeyEventResult.ignored;
  context.getInheritedWidgetOfExactType<NoticeShortcutScope>()?.reach(
    event,
    isLoading,
  );
  return KeyEventResult.handled;
}
