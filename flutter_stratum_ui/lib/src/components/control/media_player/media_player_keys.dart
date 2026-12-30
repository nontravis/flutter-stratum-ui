import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_volume.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_room.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_glyph.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_timeline.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:meta/meta.dart';

/// How far Left and Right seek.
const Duration _kSeekStep = Duration(seconds: 5);

/// How far a double tap on a side of a video seeks.
@internal
const Duration kMediaDoubleTapSeekStep = Duration(seconds: 10);

enum _MediaKey {
  space,
  playPause,
  mute,
  back,
  forward,
  louder,
  quieter,
  fullScreen,
  captions,
}

class _MediaKeyIntent extends Intent {
  const new(this.key);

  final _MediaKey key;
}

/// The keys of a media player while the focus sits inside it: Space or K
/// plays and pauses, M mutes, Left and Right seek 5 s, and Up and Down change
/// the volume by 5%. A key with a modifier held is left alone.
///
/// A control inside that has a use for a key takes it first: a button its
/// Space, and a slider its arrows. In an open menu no media key runs. Around
/// another player of the same controller, as in a viewer, these keys stand for
/// that player's own.
///
/// Internal: no barrel exports this file.
@internal
class MediaPlayerKeys extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    this.seeksOnArrows = true,
    this.isEnabled = true,
    required this.child,
    this.onFullScreen,
    this.onCaptions,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;

  /// Whether Left and Right seek; false where they page, as in a viewer.
  final bool seeksOnArrows;

  /// Runs on F; null leaves the key alone.
  final VoidCallback? onFullScreen;

  /// Runs on C; null leaves the key alone.
  final VoidCallback? onCaptions;

  final bool isEnabled;

  final Widget child;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => TapTargetRoom(
    // The focus node of the keys cuts no target that reaches past the box.
    child: Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.space, includeRepeats: false):
            _MediaKeyIntent(_MediaKey.space),
        SingleActivator(LogicalKeyboardKey.keyK, includeRepeats: false):
            _MediaKeyIntent(_MediaKey.playPause),
        SingleActivator(LogicalKeyboardKey.keyM, includeRepeats: false):
            _MediaKeyIntent(_MediaKey.mute),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _MediaKeyIntent(
          _MediaKey.back,
        ),
        SingleActivator(LogicalKeyboardKey.arrowRight): _MediaKeyIntent(
          _MediaKey.forward,
        ),
        SingleActivator(LogicalKeyboardKey.arrowUp): _MediaKeyIntent(
          _MediaKey.louder,
        ),
        SingleActivator(LogicalKeyboardKey.arrowDown): _MediaKeyIntent(
          _MediaKey.quieter,
        ),
        SingleActivator(LogicalKeyboardKey.keyF, includeRepeats: false):
            _MediaKeyIntent(_MediaKey.fullScreen),
        SingleActivator(LogicalKeyboardKey.keyC, includeRepeats: false):
            _MediaKeyIntent(_MediaKey.captions),
      },
      child: Actions(
        actions: {
          if (!_isInsideItsKeys(context))
            _MediaKeyIntent: _MediaKeyAction(this, context),
        },
        child: child,
      ),
    ),
  );

  // MARK: - Private Methods

  /// Whether keys of the same controller stand around these.
  bool _isInsideItsKeys(BuildContext context) =>
      context.findAncestorWidgetOfExactType<MediaPlayerKeys>()?.controller ==
      controller;
}

/// Seeks the clip of [controller] by [step], held to its ends, and tells
/// whether it did; one that failed or has no length seeks nothing.
@internal
bool seekMediaBy(MediaPlaybackController controller, Duration step) {
  final value = controller.value;
  final duration = value.duration;
  if (value.phase == MediaPlaybackPhase.failed ||
      duration == null ||
      duration <= Duration.zero) {
    return false;
  }
  // From what is drawn, which stops at the length.
  final to = mediaPastOf(value) + step;
  unawaited(
    controller.seek(
      to.isNegative
          ? Duration.zero
          : to > duration
          ? duration
          : to,
    ),
  );
  return true;
}

/// Whether the focus is in a menu that a control under [context] opened.
@internal
bool isFocusInMenuUnder(BuildContext context) {
  final menu = FocusManager.instance.primaryFocus?.context
      ?.findAncestorWidgetOfExactType<MenuList>();
  // What stands inside a menu of the app's keeps its keys.
  return menu != null &&
      menu != context.findAncestorWidgetOfExactType<MenuList>();
}

/// Runs a media key; disabled for a key with nothing to do, which then goes on
/// to whatever else wants it.
class _MediaKeyAction extends Action<_MediaKeyIntent> {
  new(this.keys, this.context);

  final MediaPlayerKeys keys;

  /// The context of the player, which a disabled scope above reaches.
  final BuildContext context;

  MediaPlaybackController get _controller => keys.controller;

  @override
  bool isEnabled(_MediaKeyIntent intent) {
    if (!keys.isEnabled ||
        StratumDisabledScope.of(context) ||
        isFocusInMenuUnder(context)) {
      return false;
    }
    return switch (intent.key) {
      _MediaKey.space => !_isOnButton,
      _MediaKey.playPause || _MediaKey.mute => true,
      // Taken also with nothing to seek, so the focus stays where it is.
      _MediaKey.back || _MediaKey.forward => keys.seeksOnArrows,
      _MediaKey.louder || _MediaKey.quieter => true,
      _MediaKey.fullScreen => keys.onFullScreen != null,
      _MediaKey.captions => keys.onCaptions != null,
    };
  }

  @override
  void invoke(_MediaKeyIntent intent) {
    switch (intent.key) {
      case _MediaKey.space || _MediaKey.playPause:
        toggleMediaPlayback(_controller);
      case _MediaKey.mute:
        unawaited(MediaVolume.toggleMute(_controller));
      case _MediaKey.back:
        seekMediaBy(_controller, -_kSeekStep);
      case _MediaKey.forward:
        seekMediaBy(_controller, _kSeekStep);
      case _MediaKey.louder:
        _turn(kMediaVolumeStep);
      case _MediaKey.quieter:
        _turn(-kMediaVolumeStep);
      case _MediaKey.fullScreen:
        keys.onFullScreen?.call();
      case _MediaKey.captions:
        keys.onCaptions?.call();
    }
  }

  /// Whether the focus is on a control of the player that Space presses; a
  /// press that the player's surroundings take does not count.
  bool get _isOnButton {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    final press = Actions.maybeFind<ActivateIntent>(focused);
    return press != null &&
        press != Actions.maybeFind<ActivateIntent>(context) &&
        press.isEnabled(const ActivateIntent());
  }

  void _turn(double step) {
    if (!_controller.canSetVolume) return;
    unawaited(
      MediaVolume.change(_controller, MediaVolume.audible(_controller) + step),
    );
    MediaVolume.settle(_controller);
  }
}
