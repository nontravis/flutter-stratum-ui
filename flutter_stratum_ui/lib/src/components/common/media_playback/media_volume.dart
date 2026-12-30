import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:meta/meta.dart';

/// The keys that move a volume, in a player and on its slider.
final Set<LogicalKeyboardKey> _volumeKeys = {
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.pageUp,
  LogicalKeyboardKey.pageDown,
  LogicalKeyboardKey.home,
  LogicalKeyboardKey.end,
};

/// The volume of a controller as its players work it: what sounds, the mute
/// toggle, and the volume that unmuting brings back.
///
/// A drag or a held key is one run of changes, whose passing volumes are not
/// the one to come back to: a run that ends silent keeps the volume from
/// before it.
///
/// Internal: no barrel exports this file.
@internal
abstract final class MediaVolume {
  static final _memories = Expando<_Memory>('MediaVolume');

  static _Memory _of(MediaPlaybackController controller) =>
      _memories[controller] ??= _Memory(controller);

  /// The volume that sounds: zero while muted.
  static double audible(MediaPlaybackController controller) {
    final value = controller.value;
    return value.isMuted ? 0 : value.volume;
  }

  /// Takes note of the volume of [controller]; its every change calls this.
  static void note(MediaPlaybackController controller) =>
      _of(controller).note();

  /// Mutes a clip that sounds; else brings the last volume that sounded back,
  /// or the full one where none has.
  static Future<void> toggleMute(MediaPlaybackController controller) async {
    final memory = _of(controller)..endRun();
    if (audible(controller) > 0) return controller.setMuted(true);
    await Future.wait([
      if (controller.value.volume == 0) controller.setVolume(memory.sounded),
      controller.setMuted(false),
    ]);
  }

  /// Sets the volume to [volume] as part of a run, held in 0 to 1 and to whole
  /// percents; a volume above zero also unmutes. Call [settle] once the change
  /// is done.
  static Future<void> change(
    MediaPlaybackController controller,
    double volume,
  ) async {
    _of(controller).startRun();
    final next = (volume.clamp(0, 1) * 100).round() / 100;
    await Future.wait([
      controller.setVolume(next),
      if (next > 0 && controller.value.isMuted) controller.setMuted(false),
    ]);
  }

  /// Ends the run at the lift of a drag, or, while a key of the run is still
  /// down, once it goes up.
  static void settle(MediaPlaybackController controller) =>
      _of(controller).settle();
}

class _Memory {
  new(this._controller);

  final MediaPlaybackController _controller;

  /// The last volume that sounded outside a run, or at the end of one.
  double sounded = 1;

  bool _isRunning = false;
  bool _awaitsKeyUp = false;

  void note() {
    final volume = _controller.value.volume;
    if (!_isRunning && volume > 0) sounded = volume;
  }

  void startRun() => _isRunning = true;

  void settle() {
    if (!_isRunning) return;
    if (!_isKeyDown) return endRun();
    if (_awaitsKeyUp) return;
    _awaitsKeyUp = true;
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  void endRun() {
    if (_awaitsKeyUp) {
      _awaitsKeyUp = false;
      HardwareKeyboard.instance.removeHandler(_onKey);
    }
    if (!_isRunning) return;
    _isRunning = false;
    note();
  }

  static bool get _isKeyDown =>
      HardwareKeyboard.instance.logicalKeysPressed.any(_volumeKeys.contains);

  /// Never takes the key, which goes on to the focus.
  bool _onKey(KeyEvent event) {
    if (event is KeyUpEvent && !_isKeyDown) endRun();
    return false;
  }
}
