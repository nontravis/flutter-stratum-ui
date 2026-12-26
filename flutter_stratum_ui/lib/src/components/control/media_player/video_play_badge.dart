import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_glyph.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The mark in the middle of a video with no controls: the play glyph while it
/// does not play, the spinner of a load, or the replay glyph at the end. It
/// fills its box, shades the whole of it at 30% black while the mark shows so
/// the mark stands out, takes no pointer, and reads nothing to a screen
/// reader.
///
/// Internal: no barrel exports this file.
@internal
class VideoPlayBadge extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    this.foreground,
    required this.metrics,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final StratumVideoPlayerMetrics metrics;

  /// The color of the glyph in place of the theme's.
  final Color? foreground;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: MediaPlayLookBuilder(
          controller: controller,
          builder: (context, look) => look.isPlaying && !look.showsSpinner
              ? const SizedBox.shrink()
              : ColoredBox(
                  color: theme.transparent.black.p30,
                  child: Center(
                    child: ContainerLayout(
                      style: WidgetStyle(
                        width: metrics.badgeSide,
                        height: metrics.badgeSide,
                        alignment: Alignment.center,
                        backgroundColor: theme.transparent.black.p40,
                        borderRadius: BorderRadius.circular(
                          metrics.badgeRadius,
                        ),
                      ),
                      child: MediaPlayGlyph(
                        look: look,
                        size: metrics.badgeGlyphSide,
                        color:
                            foreground ??
                            theme.color.icon.defaults.primaryOnColor,
                        themeMode: ThemeMode.dark,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
