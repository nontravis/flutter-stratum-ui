import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:meta/meta.dart';

/// The caption of a video at its position, on the dark theme: nothing between
/// two cues, before the clip was first asked to play, after its end, or for a
/// failed clip. One taller than the room it gets shrinks until it fits whole.
/// It takes no pointer, and it is no live region, so a screen reader is not
/// told of each cue.
///
/// It listens to the text alone, so a position inside one cue rebuilds nothing.
///
/// Internal: no barrel exports this file.
@internal
class VideoCaptionText extends StratumStatelessWidget {
  const new({super.key, required this.controller, this.customStyle})
    : super(themeMode: ThemeMode.dark);

  // MARK: - Properties

  final MediaPlaybackController controller;
  final StratumVideoPlayerCustomStyle? customStyle;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: MediaValuePart<String?>(
      controller: controller,
      select: _textOf,
      builder: (context, text) =>
          text == null ? const SizedBox.shrink() : _buildFitted(context, text),
    ),
  );

  /// The box of [text] at the width it has, scaled down where it is taller
  /// than the room.
  Widget _buildFitted(BuildContext context, String text) => LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: constraints.maxWidth),
        child: _buildBox(context, text),
      ),
    ),
  );

  Widget _buildBox(BuildContext context, String text) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final style = StratumTextStyle.body.s14
        .build(context)
        .copyWith(color: theme.color.text.defaults.primaryOnColor)
        .merge(customStyle?.captionStyle);
    return ContainerLayout(
      style: WidgetStyle(padding: EdgeInsets.all(theme.space.xs2)),
      child: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsets.symmetric(
            horizontal: theme.space.xs2,
            vertical: theme.space.xs4,
          ),
          backgroundColor:
              customStyle?.captionBackground ?? theme.transparent.black.p80,
          borderRadius: BorderRadius.circular(theme.radius.xs),
        ),
        child: Text(text, style: style, textAlign: TextAlign.center),
      ),
    );
  }

  // MARK: - Private Methods

  String? _textOf(MediaPlaybackValue value) {
    final isHidden =
        !controller.wasPlayAsked ||
        value.isEnded ||
        value.phase == MediaPlaybackPhase.failed;
    final text = isHidden ? null : value.caption;
    return text == null || text.isEmpty ? null : text;
  }
}
