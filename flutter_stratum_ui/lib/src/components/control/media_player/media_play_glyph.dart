/// The glyph that says what a press on a media player does: play, pause,
/// replay, or the spinner of a load.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:meta/meta.dart';

/// How long a stall lasts before the spinner shows, so a short one does not
/// blink.
const Duration _kStallDelay = Duration(milliseconds: 300);

/// Pauses [controller] while it plays, else plays it: what a press on play
/// does.
@internal
void toggleMediaPlayback(MediaPlaybackController controller) => unawaited(
  controller.value.isPlaying ? controller.pause() : controller.play(),
);

/// What decides the glyph, read from a playback value.
@immutable
final class _PlayState {
  new(MediaPlaybackValue value)
    : isLoading = value.phase == MediaPlaybackPhase.loading,
      isBuffering = value.isBuffering,
      isPlaying = value.isPlaying,
      isEnded = value.isEnded;

  final bool isLoading;
  final bool isBuffering;
  final bool isPlaying;
  final bool isEnded;

  @override
  bool operator ==(Object other) =>
      other is _PlayState &&
      other.isLoading == isLoading &&
      other.isBuffering == isBuffering &&
      other.isPlaying == isPlaying &&
      other.isEnded == isEnded;

  @override
  int get hashCode => Object.hash(isLoading, isBuffering, isPlaying, isEnded);
}

/// What a play glyph draws.
///
/// Internal: no barrel exports this file.
@internal
@immutable
final class MediaPlayLook {
  const new({
    required this.isPlaying,
    required this.isEnded,
    required this.showsSpinner,
  });

  final bool isPlaying;
  final bool isEnded;
  final bool showsSpinner;
}

/// Builds with the [MediaPlayLook] of [controller], and builds again only as
/// that look changes. The spinner shows at once while the clip loads, and once
/// a stall has lasted 300 ms; a stall that follows a load keeps it up.
///
/// Internal: no barrel exports this file.
@internal
class MediaPlayLookBuilder extends StatelessWidget {
  const new({super.key, required this.controller, required this.builder});

  // MARK: - Properties

  final MediaPlaybackController controller;
  final Widget Function(BuildContext context, MediaPlayLook look) builder;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => MediaValuePart<_PlayState>(
    controller: controller,
    select: _PlayState.new,
    builder: (context, state) => _SpinnerDelay(
      controller: controller,
      isLoading: state.isLoading,
      isStalled: state.isBuffering && !state.isLoading,
      builder: (context, showsSpinner) => builder(
        context,
        MediaPlayLook(
          isPlaying: state.isPlaying,
          isEnded: state.isEnded,
          showsSpinner: showsSpinner,
        ),
      ),
    ),
  );
}

/// The glyph of [look], [size] square in [color]; the spinner reads nothing to
/// a screen reader.
///
/// Internal: no barrel exports this file.
@internal
class MediaPlayGlyph extends StatelessWidget {
  const new({
    super.key,
    required this.look,
    required this.color,
    required this.size,
    this.themeMode,
  });

  // MARK: - Properties

  final MediaPlayLook look;
  final double size;
  final Color color;
  final ThemeMode? themeMode;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => look.showsSpinner
      ? StratumSpinnerIndeterminate(
          customSize: size,
          customStyle: WidgetStyle(foregroundColor: color),
          themeMode: themeMode,
        )
      : Icon(
          look.isEnded
              ? PhosphorIconsFill.arrowCounterClockwise
              : look.isPlaying
              ? PhosphorIconsFill.pause
              : PhosphorIconsFill.play,
          size: size,
          color: color,
        );
}

/// Tells [builder] whether the spinner shows.
class _SpinnerDelay extends StatefulWidget {
  const new({
    required this.controller,
    required this.isLoading,
    required this.isStalled,
    required this.builder,
  });

  final MediaPlaybackController controller;
  final bool isLoading;
  final bool isStalled;
  final Widget Function(BuildContext context, bool showsSpinner) builder;

  @override
  State<_SpinnerDelay> createState() => _SpinnerDelayState();
}

class _SpinnerDelayState extends State<_SpinnerDelay> {
  Timer? _timer;
  bool _isOver = false;

  @override
  void initState() {
    super.initState();
    _follow(afterLoad: false);
  }

  @override
  void didUpdateWidget(_SpinnerDelay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isSameClip = oldWidget.controller == widget.controller;
    if (isSameClip && oldWidget.isStalled == widget.isStalled) return;
    _follow(afterLoad: isSameClip && oldWidget.isLoading);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    widget.isLoading || (widget.isStalled && _isOver),
  );

  void _follow({required bool afterLoad}) {
    _timer?.cancel();
    _isOver = afterLoad;
    if (!widget.isStalled || afterLoad) return;
    _timer = Timer(_kStallDelay, () => setState(() => _isOver = true));
  }
}
