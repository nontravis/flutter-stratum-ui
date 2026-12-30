import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_glyph.dart';
import 'package:meta/meta.dart';

/// Reads the presses on the picture of a clip, each of which acts at once, and
/// tells the second press of a double one.
///
/// A recognizer of double taps would hold every single one back for 300 ms.
///
/// Internal: no barrel exports this file.
@internal
class MediaPicturePress {
  // MARK: - Properties

  /// The press that is down, or whose tap has not come yet.
  PointerDownEvent? _down;

  /// The tap a second one may follow, until [_window] ends.
  PointerDownEvent? _first;
  Timer? _window;

  /// Whether [_down] came soon after [_first], and near it.
  bool _isSecond = false;

  /// How the clip was before the last [toggle].
  bool _wasPlaying = false;
  bool _wasEnded = false;

  // MARK: - Public Methods

  /// Reads a pointer that comes down on the picture.
  void down(PointerDownEvent event) {
    final first = _first;
    _isSecond =
        first != null &&
        first.kind == event.kind &&
        (first.position - event.position).distance <= kDoubleTapSlop;
    _forget();
    _down = event;
  }

  /// Reads the tap of the last press, and tells whether it ends a double one.
  /// A tap with no press, as a key makes, does not, nor does one that no
  /// longer [canDouble].
  bool tap({required bool canDouble}) {
    final press = _down;
    final isDouble = _isSecond && canDouble;
    _down = null;
    _isSecond = false;
    if (press == null || isDouble || !canDouble) return isDouble;
    _first = press;
    _window = Timer(kDoubleTapTimeout, _forget);
    return false;
  }

  /// Plays or pauses the clip of [controller]; the second press of a double
  /// one leaves it as the first found it.
  void toggle(MediaPlaybackController controller, {required bool isDouble}) {
    final value = controller.value;
    if (!isDouble) {
      _wasPlaying = value.isPlaying;
      _wasEnded = value.isEnded;
      return toggleMediaPlayback(controller);
    }
    if (_wasEnded) return controller.returnToEnd();
    if (value.isPlaying != _wasPlaying) toggleMediaPlayback(controller);
  }

  /// Drops what was read, as for another clip.
  void reset() {
    _forget();
    _down = null;
    _isSecond = false;
  }

  void dispose() => _forget();

  // MARK: - Private Methods

  void _forget() {
    _window?.cancel();
    _window = null;
    _first = null;
  }
}
