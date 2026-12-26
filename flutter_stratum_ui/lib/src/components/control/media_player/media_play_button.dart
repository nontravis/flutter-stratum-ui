import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

/// How long a stall lasts before the spinner shows, so a short one does not
/// blink.
const Duration _kStallDelay = Duration(milliseconds: 300);

/// What the play button draws from a playback value.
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

/// The play button of a media player: it plays, pauses, or replays, and shows
/// a spinner in place of its icon while the clip loads or stalls.
///
/// It takes a press also under the spinner, which cancels a start, so it is
/// never `loading`; the spinner reads nothing to a screen reader.
///
/// Internal: no barrel exports this file.
@internal
class MediaPlayButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.words,
    required super.size,
    this.style = StratumButtonStyle.ghost,
    this.customStyle,
    this.focusNode,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final MediaPlayerWords words;

  /// The look of the fill and of the glyph on it.
  final StratumButtonStyle style;

  final StratumIconButtonCustomStyle? customStyle;

  /// The node the button takes, which the player shares with Retry.
  final FocusNode? focusNode;

  @override
  State<MediaPlayButton> createState() => _MediaPlayButtonState();
}

class _MediaPlayButtonState extends State<MediaPlayButton> {
  // MARK: - Build

  @override
  Widget build(BuildContext context) => MediaValuePart<_PlayState>(
    controller: widget.controller,
    select: _PlayState.new,
    builder: (context, state) => _SpinnerDelay(
      controller: widget.controller,
      isLoading: state.isLoading,
      isStalled: state.isBuffering && !state.isLoading,
      builder: (context, showsSpinner) =>
          _buildButton(context, state, showsSpinner: showsSpinner),
    ),
  );

  Widget _buildButton(
    BuildContext context,
    _PlayState state, {
    required bool showsSpinner,
  }) {
    final words = widget.words;
    return IconButtonFrame(
      host: widget,
      steps: IconButtonFrame.threeSteps,
      metricsOf: IconButtonFrame.threeStepMetricsOf,
      semanticLabel: state.isEnded
          ? words.replay
          : state.isPlaying
          ? words.pause
          : words.play,
      // The box keeps its drawn height, and the hit area still grows.
      tapTargetSize: TapTargetSize.hitOnly,
      look: buttonLookOf(
        widget.style,
        StratumTheme.of(context, themeMode: widget.themeMode),
      ),
      content: (context, foreground, glyphSide) => showsSpinner
          ? StratumSpinnerIndeterminate(
              customSize: glyphSide,
              customStyle: WidgetStyle(foregroundColor: foreground),
              themeMode: widget.themeMode,
            )
          : Icon(_glyphOf(state), size: glyphSide, color: foreground),
      customStyle: widget.customStyle,
      focusNode: widget.focusNode,
      onPressed: _toggle,
    );
  }

  // MARK: - Private Methods

  static IconData _glyphOf(_PlayState state) => state.isEnded
      ? PhosphorIconsFill.arrowCounterClockwise
      : state.isPlaying
      ? PhosphorIconsFill.pause
      : PhosphorIconsFill.play;

  void _toggle() => unawaited(
    widget.controller.value.isPlaying
        ? widget.controller.pause()
        : widget.controller.play(),
  );
}

/// Tells [builder] whether the spinner shows: at once while the clip loads,
/// and once a stall has lasted [_kStallDelay]. A stall that follows a load
/// keeps the spinner up.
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
