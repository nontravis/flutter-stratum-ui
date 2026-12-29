import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The picture of a video player on black: the clip once it has one, else the
/// poster, each whole inside the box, and the caption slot over it. It knows
/// nothing of the controls, takes no press on the clip, and reads nothing to a
/// screen reader.
///
/// A clip that has loaded and not yet played keeps its poster.
///
/// Internal: no barrel exports this file.
@internal
class VideoPlayerPicture extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    this.poster,
    this.posterPreview,
    this.showsPlaceholder = true,
    this.hasGround = true,
    this.caption,
    this.showsView = true,
    this.themeMode,
  });

  // MARK: - Properties

  final VideoPlaybackController controller;
  final ImageProvider? poster;

  /// What shows while [poster] loads.
  final ImageProvider? posterPreview;

  /// Whether a box with no poster and no clip draws the placeholder icon.
  final bool showsPlaceholder;

  /// Whether the box is black beside the picture; false over a ground of its
  /// owner's.
  final bool hasGround;

  final Widget? caption;

  /// False where the clip's view is mounted elsewhere; the box is then black
  /// where the clip would be.
  final bool showsView;

  final ThemeMode? themeMode;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    return ExcludeSemantics(
      child: ColoredBox(
        color: hasGround ? theme.transparent.black.p100 : Colors.transparent,
        child: StackLayout(
          fit: StackFit.expand,
          children: [
            _Clip(
              key: ObjectKey(controller),
              controller: controller,
              hasPoster: poster != null,
              showsView: showsView,
              still: _still(context, theme),
            ),
            if (caption case final caption?)
              Align(alignment: Alignment.bottomCenter, child: caption),
          ],
        ),
      ),
    );
  }

  // MARK: - Private Methods

  /// What the box shows with no clip on it.
  Widget _still(BuildContext context, StratumTheme theme) {
    final provider = poster;
    if (provider == null) {
      return showsPlaceholder
          ? MediaPlaceholder(
              icon: PhosphorIconsFill.filmStrip,
              showIcon: true,
              customStyle: StratumMediaStyle(
                iconColor: StratumTheme.of(
                  context,
                  themeMode: ThemeMode.dark,
                ).color.icon.defaults.primaryOnColor,
              ),
              themeMode: themeMode,
            )
          : const SizedBox.shrink();
    }
    final preview = posterPreview;
    return CoverPicture(
      image: provider,
      fit: BoxFit.contain,
      fadeDuration: loadingFillDuration(context, theme.animation),
      fadeCurve: theme.animation.normal.curve ?? Curves.easeInOutSine,
      placeholderBuilder: preview == null
          ? null
          : (_) => Image(
              image: preview,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
    );
  }
}

/// The clip over [still], once it is loaded and, with a poster, has played.
class _Clip extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.hasPoster,
    required this.showsView,
    required this.still,
  });

  final VideoPlaybackController controller;
  final bool hasPoster;
  final bool showsView;
  final Widget still;

  @override
  State<_Clip> createState() => _ClipState();
}

class _ClipState extends State<_Clip> {
  /// Keeps the frame on screen through a pause at the start.
  bool _hasPlayed = false;

  @override
  Widget build(BuildContext context) => MediaValuePart<bool>(
    controller: widget.controller,
    select: _showsClip,
    builder: (context, showsClip) =>
        showsClip ? _buildClip(context) : widget.still,
  );

  /// Reads every change, so a play that pauses again before the next frame
  /// still counts.
  bool _showsClip(MediaPlaybackValue value) {
    if (value.phase != MediaPlaybackPhase.ready ||
        widget.controller.isDisposed) {
      return _hasPlayed = false;
    }
    // The controller's own fact stands for a player that came after the play.
    _hasPlayed =
        _hasPlayed ||
        widget.controller.hasPlayed ||
        value.isPlaying ||
        value.isEnded ||
        value.position > Duration.zero;
    return _hasPlayed || !widget.hasPoster;
  }

  Widget _buildClip(BuildContext context) {
    if (!widget.showsView) return const SizedBox.shrink();
    final size = widget.controller.pictureSize;
    // A browser's video is an element of the page, whose view takes each press
    // from what lies around it and gives it to nobody.
    final view = IgnorePointer(child: widget.controller.buildView(context));
    if (size == null || size.isEmpty) return view;
    return Center(
      child: AspectRatio(aspectRatio: size.aspectRatio, child: view),
    );
  }
}
