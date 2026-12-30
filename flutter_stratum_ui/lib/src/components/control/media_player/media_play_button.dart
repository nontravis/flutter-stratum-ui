import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_room.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_glyph.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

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
    this.focusNode,
    this.style = StratumButtonStyle.ghost,
    required super.size,
    super.themeMode,
    this.customStyle,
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
  Widget build(BuildContext context) => MediaPlayLookBuilder(
    controller: widget.controller,
    builder: _buildButton,
  );

  Widget _buildButton(BuildContext context, MediaPlayLook playLook) {
    final words = widget.words;
    return TapTargetRoom(
      child: IconButtonFrame(
        host: widget,
        steps: IconButtonFrame.threeSteps,
        metricsOf: IconButtonFrame.threeStepMetricsOf,
        semanticLabel: playLook.isEnded
            ? words.replay
            : playLook.isPlaying
            ? words.pause
            : words.play,
        // The box keeps its drawn height, and the hit area still grows.
        tapTargetSize: TapTargetSize.hitOnly,
        look: buttonLookOf(
          widget.style,
          StratumTheme.of(context, themeMode: widget.themeMode),
        ),
        isShaded: widget.style == StratumButtonStyle.shaded,
        content: (context, foreground, glyphSide) => MediaPlayGlyph(
          look: playLook,
          size: glyphSide,
          color: foreground,
          themeMode: widget.themeMode,
        ),
        customStyle: widget.customStyle,
        focusNode: widget.focusNode,
        onPressed: () => toggleMediaPlayback(widget.controller),
      ),
    );
  }
}
