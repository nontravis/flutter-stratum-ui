import 'package:flutter/gestures.dart' show PointerDeviceKind, PointerDownEvent;
import 'package:flutter/semantics.dart'
    show CustomSemanticsAction, SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_clip_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart'
    show mediaFailureOf;
import 'package:flutter_stratum_ui/src/components/control/media_player/media_picture_press.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_glyph.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_group.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_picture.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_audio_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip_keys.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_waiting_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The side of the play badge's press area, in logical px: the largest
/// platform's minimum, on every platform.
const double _badgeTarget = 48;

/// The page of a clip that plays: a video's picture with its play badge, or an
/// audio item's cover over its player. It is one group with the item's name
/// and screen-reader actions.
///
/// A page beside the item in view has no [session], and draws the same with
/// nothing to press. A clip whose file is over the limit shows the card.
@internal
class MediaViewerClipPage extends StatefulWidget {
  const new({
    super.key,
    required this.item,
    required this.name,
    required this.session,
    required this.files,
    required this.poster,
    required this.posterPreview,
    required this.pictureBuilder,
    required this.gesturesBuilder,
    required this.cardBuilder,
    required this.hasSideButtons,
    this.labels,
    this.zoom,
    this.customActions,
    this.customActionsChanged,
    this.onTap,
  });

  // MARK: - Properties

  final MediaViewerItem item;

  /// What a screen reader reads the clip as.
  final String name;

  /// The playback of the clip in view; null for a page beside it.
  final MediaViewerClipSession? session;

  final MediaViewerFileCache files;

  /// The picture a video keeps until its first frame, and what shows while it
  /// loads: the providers that [pictureBuilder] draws, so the decode the page
  /// holds is drawn on.
  final ImageProvider? poster;
  final ImageProvider? posterPreview;

  /// Draws the item's own picture, which a flight takes.
  final WidgetBuilder pictureBuilder;

  /// Puts the page's tap, paging, and zoom gestures around a child, which stays
  /// at 1x where it does not zoom.
  final Widget Function(
    Widget child, {
    required bool zooms,
    required VoidCallback? onTap,
  })
  gesturesBuilder;

  /// The page of a clip that is over the limit; `isNews` where the EndUser
  /// waited for the clip.
  final Widget Function(BuildContext context, {required bool isNews})
  cardBuilder;

  /// Replace words of the player.
  final MediaPlayerLabels? labels;

  /// Whether the viewer shows its previous and next buttons.
  final bool hasSideButtons;

  final MediaViewerZoomController? zoom;

  final ValueGetter<Map<CustomSemanticsAction, VoidCallback>>? customActions;

  final Listenable? customActionsChanged;

  /// Runs for a tap on the page, but for a click on a video, which plays or
  /// pauses it.
  final VoidCallback? onTap;

  @override
  State<MediaViewerClipPage> createState() => _MediaViewerClipPageState();
}

class _MediaViewerClipPageState extends State<MediaViewerClipPage> {
  // MARK: - Properties

  /// Stands for the clip while the page is not in view.
  late final MediaPlaybackController _idle = _isVideo
      ? MediaViewerWaitingController(source: widget.item.source)
      : MediaViewerWaitingAudioController(source: widget.item.source);

  final _press = MediaPicturePress();

  /// The kind of the pointer of the last press on the video.
  PointerDeviceKind _pointer = PointerDeviceKind.touch;

  bool get _isVideo => widget.item.clipKind == MediaClipKind.video;

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    widget.session?.addListener(_handleSession);
  }

  @override
  void didUpdateWidget(MediaViewerClipPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session == widget.session) return;
    oldWidget.session?.removeListener(_handleSession);
    widget.session?.addListener(_handleSession);
  }

  @override
  void dispose() {
    widget.session?.removeListener(_handleSession);
    _idle.dispose();
    _press.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    if (session?.isTooLarge ?? isClipTooLarge(widget.item, widget.files)) {
      return widget.cardBuilder(
        context,
        isNews: session?.controller.wasPlayAsked ?? false,
      );
    }
    final controller = session?.controller ?? _idle;
    return MediaPlayerGroup(
      controller: controller,
      clip: session,
      semanticLabel: widget.name,
      labels: widget.labels,
      customActions: widget.customActions,
      customActionsChanged: widget.customActionsChanged,
      child: MediaViewerItemFade(
        // With no cover nothing flies to the page.
        opacity: widget.item.picture == null
            ? MediaViewerRoute.fadeOf(context)
            : MediaViewerRoute.itemFadeOf(context),
        child: _isVideo
            ? Listener(
                onPointerDown: _handleDown,
                child: widget.gesturesBuilder(
                  _buildVideo(controller),
                  zooms: true,
                  onTap: _handleTap,
                ),
              )
            : widget.gesturesBuilder(
                MediaViewerAudioPage(
                  controller: controller,
                  name: widget.name,
                  labels: widget.labels,
                  cover: widget.pictureBuilder(context),
                  isInView: session != null,
                  hasSideButtons: widget.hasSideButtons,
                ),
                zooms: false,
                onTap: widget.onTap,
              ),
      ),
    );
  }

  Widget _buildVideo(MediaPlaybackController controller) =>
      ValueListenableBuilder<bool>(
        // The poster flies alone until then.
        valueListenable: MediaViewerRoute.isOpenedOf(context),
        builder: (context, isOpened, _) {
          final isFullScreen =
              MediaViewerFullScreen.maybeOf(context)?.isFullScreen ?? false;
          final session = widget.session;
          final video = isOpened && session != null && session.hasStarted
              ? controller
              : null;
          final showsVideo =
              video is VideoPlaybackController && !_isFlyingBack(session!);
          return StackLayout(
            fit: StackFit.expand,
            children: [
              // Kept under the clip, for the flight of a close.
              Opacity(
                opacity: showsVideo ? 0 : 1,
                child: ExcludeSemantics(child: widget.pictureBuilder(context)),
              ),
              if (showsVideo)
                VideoPlayerPicture(
                  controller: video,
                  showsView: !isFullScreen,
                  poster: widget.poster,
                  posterPreview: widget.posterPreview,
                  showsPlaceholder: false,
                  // The viewer's own ground fades as a drag closes it.
                  hasGround: false,
                  themeMode: ThemeMode.dark,
                ),
              if (!(session?.showsBar ?? false))
                _AtRest(
                  zoom: widget.zoom,
                  child: _buildBadge(controller, session),
                ),
            ],
          );
        },
      );

  /// The badge, with its press area over it on the page in view.
  Widget _buildBadge(
    MediaPlaybackController controller,
    MediaViewerClipSession? session,
  ) => StackLayout(
    fit: StackFit.expand,
    children: [
      VideoPlayBadge(
        controller: controller,
        metrics: StratumVideoPlayerMetrics.of(WidgetSize.large),
        awaitsMove: true,
      ),
      if (session != null)
        Center(
          child: MediaValuePart<bool>(
            controller: controller,
            select: (value) => value.isPlaying,
            builder: (context, isPlaying) =>
                _buildPress(controller, session, isPlaying: isPlaying),
          ),
        ),
    ],
  );

  Widget _buildPress(
    MediaPlaybackController controller,
    MediaViewerClipSession session, {
    required bool isPlaying,
  }) {
    final words = MediaPlayerWords.of(context, widget.labels);
    final action = isPlaying ? words.pause : words.play;
    return ContainerLayout(
      style: WidgetStyle(
        width: _badgeTarget,
        height: _badgeTarget,
        borderRadius: BorderRadius.circular(_badgeTarget / 2),
      ),
      interaction: Interaction(
        onTap: () => toggleMediaPlayback(controller),
        focusNode: session.playNode,
        // The badge takes no hover or press overlay.
        disabledPressAnimation: true,
        tapTargetSize: TapTargetSize.shrinkWrap,
        themeMode: ThemeMode.dark,
      ),
      semantics: SemanticsProperties(label: '$action, ${widget.name}'),
      child: const SizedBox.expand(),
    );
  }

  // MARK: - Private Methods

  void _handleDown(PointerDownEvent event) {
    _pointer = event.kind;
    _press.down(event);
  }

  /// A double click zooms, and its two clicks leave the clip as it was.
  void _handleTap() {
    if (_pointer != PointerDeviceKind.mouse) return widget.onTap?.call();
    context.findAncestorStateOfType<MediaViewerState>()?.showChrome();
    final controller = widget.session?.controller;
    if (controller == null || mediaFailureOf(controller.value) != null) return;
    _press.toggle(controller, isDouble: _press.tap(canDouble: true));
  }

  void _handleSession() {
    final session = widget.session!;
    // The card takes the place of the badge that holds the focus.
    if (session.isTooLarge && session.playNode.hasFocus) {
      context.findAncestorStateOfType<MediaViewerState>()?.keepFocusFromPage();
    }
    setState(() {});
  }

  /// Whether a close flies the poster back to the opener, in place of the clip.
  bool _isFlyingBack(MediaViewerClipSession session) {
    final tag = widget.item.tag;
    return session.isLeaving &&
        tag != null &&
        MediaViewerRoute.hasSourceOf(context, tag);
  }
}

/// Holds [child] at 1x over a picture that [zoom] scales, inside the gestures
/// of that picture, so a drag that starts on the child still pages.
class _AtRest extends StatelessWidget {
  const new({required this.zoom, required this.child});

  final MediaViewerZoomController? zoom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final zoom = this.zoom;
    if (zoom == null) {
      return Transform(transform: Matrix4.identity(), child: child);
    }
    return ValueListenableBuilder<Matrix4>(
      valueListenable: zoom.transformation,
      builder: (context, matrix, child) =>
          Transform(transform: Matrix4.inverted(matrix), child: child),
      child: child,
    );
  }
}
