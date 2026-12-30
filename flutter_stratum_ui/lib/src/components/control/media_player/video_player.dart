import 'package:flutter/gestures.dart'
    show
        PointerDeviceKind,
        PointerDownEvent,
        PointerExitEvent,
        PointerMoveEvent,
        kTouchSlop;
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/backdrop_root.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_picture_press.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_focus.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_group.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_keys.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_sizing.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_caption_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_overlay.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_full_screen_route.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_picture.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Plays a video inside a box of its own: the picture whole on black, with the
/// faded bar, the floating bar, or no controls.
///
/// The app makes [controller] and disposes of it; the player does neither, and
/// starts playback only on a press. It fills the width its parent bounds, else
/// takes the width of its metrics, and its height follows [ratio].
/// [customWidth] sets the width, and [customHeight] the height of the box in
/// place of the ratio's. The faded style keeps its scrubber in the box from a
/// height of 50 px at the small size and 70 px at the large one, at the
/// default text size.
///
/// The full screen button opens the player over the whole app window, with the
/// same controller, so the clip plays on; the button, Escape, and the system's
/// back leave it. The web also asks the browser for full screen, and Android
/// and iOS hide the system bars and turn a wide video to landscape. Full screen
/// closes with its player, its controller, or a disabled state.
///
/// Before its first play the picture has one play button in its middle and no
/// bar; the button shows the spinner until the clip moves, and the bar comes
/// then. A clip that has moved past its start, or ended, has its bar at once,
/// and full screen has one from the start.
///
/// With the bar there, a tap by finger shows or hides it, and a click by mouse
/// plays or pauses. With no bar, both play or pause. Once the clip has played,
/// a double click opens or leaves full screen, and so does a double tap on the
/// middle third; one on the left third seeks 10 s back, and one on the right
/// third 10 s on. Neither changes whether the clip plays. With no controls a
/// double press is two single ones.
///
/// The settings button opens a menu of [speeds] and [captionTracks]; with no
/// track and one speed it is left out. The caption of the track the controller
/// has on shows above the controls, and moves down as they hide.
///
/// While the clip plays, the controls hide after 3 s with no pointer move,
/// tap, or key, or at once as the mouse leaves the player, and a move, a tap,
/// or a key brings them back. Once there, they stay while the clip does not
/// play, while the volume slider or the settings menu is open, while a control
/// has the focus that keys moved there, while a screen reader runs, and on a
/// disabled player. The scrubber takes the platform's minimum target above and
/// below its rail.
///
/// The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
/// above the player: a debug build stops on an assertion without one, and a
/// release build gets no grown touch area.
///
/// ## Use when
///
/// - A tutorial, demo, or featured clip is the main content
///
/// ## Don't use when
///
/// - The clip has no picture
/// - The picture area never plays; use `StratumVideo`
///
/// ## Accessibility
///
/// - The player is one group named [semanticLabel]; the load and a failure are
///   each announced once
/// - With no controls, and before the first play, the picture is one button
///   named by what the next press does, then the player's name; as the bar
///   comes, its play button takes the focus
/// - The play button reads what the next press does: Play, Pause, or Replay,
///   and the volume button Mute or Unmute
/// - Focus that Tab or an arrow key moved to a control, and a screen reader,
///   keep the controls shown, and hidden controls keep their place and their
///   actions for both; reduced motion shows and hides them at once
/// - With the focus inside, Space or K plays and pauses, M mutes, F enters or
///   leaves full screen, C turns captions on or off, Left and Right seek 5 s,
///   and Up and Down change the volume by 5%
/// - Tab goes to the play button, the track, the volume button, the settings
///   button, then the full screen button; a narrower player drops the volume
///   button first, then the settings button, then the duration, and one too
///   narrow even then shrinks its whole bar
/// - Leaving full screen gives the focus back to where it was; reduced motion
///   brings it and takes it at once
/// - A caption grows with the text size, and is not announced
/// - A failure shows as a message, with a Retry button where a retry can help
class StratumVideoPlayer extends StratumStatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.poster,
    this.thumbHash,
    this.ratio = StratumMediaRatio.r4x3,
    this.portrait = false,
    this.captionTracks = const [],
    this.speeds = StratumVideoPlayer.defaultSpeeds,
    this.labels,
    this.style = StratumVideoPlayerStyle.faded,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.themeMode,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumVideoPlayer.semanticLabel must not be empty.',
       );

  /// The speeds the settings menu offers when the app gives no list.
  static const List<double> defaultSpeeds = [0.5, 0.75, 1, 1.25, 1.5, 2];

  // MARK: - Properties

  /// Plays and reports the video; the app disposes of it. On the web, show one
  /// video player for a controller at a time: the clip's one element can stand
  /// in one place alone.
  final VideoPlaybackController controller;

  /// The name of this player, such as "Lesson 1", which tells the players of
  /// one page apart.
  final String semanticLabel;

  /// The picture that shows before the clip plays.
  final ImageProvider? poster;

  /// The base64 ThumbHash of the poster; its blurred preview shows while the
  /// poster loads.
  final String? thumbHash;

  /// The ratio of the box.
  final StratumMediaRatio ratio;

  /// True swaps the ratio's width and height.
  final bool portrait;

  /// The caption tracks the settings menu and the C key turn on. The
  /// controller holds which one is on, and it shows even when it is not here.
  final List<MediaCaptionTrack> captionTracks;

  /// The speeds the settings menu offers, where 1 reads Normal. A list of one
  /// offers no speed.
  final List<double> speeds;

  /// Words in place of the built-in ones.
  final MediaPlayerLabels? labels;

  final StratumVideoPlayerStyle style;

  /// This player's own look, over the theme's.
  final StratumVideoPlayerCustomStyle? customStyle;

  /// The lengths this player draws in place of its step's.
  final StratumVideoPlayerMetrics? metrics;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final fit = resolveBoxSize(
      context,
      // The box of a step at the default ratio.
      boxOf: (step) => StratumVideoPlayerMetrics.of(step).width * 3 / 4,
      steps: StratumVideoPlayerMetrics.steps,
    );
    final drawn = metrics ?? StratumVideoPlayerMetrics.of(fit.step);
    final aspect = ratio.aspectOf(portrait: portrait);
    final height = fit.height;
    final width = fit.width;
    return hostFullScreen(
      metrics: drawn,
      canOpen: style != StratumVideoPlayerStyle.noControl,
      builder: (context, isFullScreen, onOpen) => _buildGroup(
        context,
        onFullScreen: onOpen,
        child: MediaSizedForParent(
          width: width ?? drawn.width,
          child: MediaPlayerWidth(
            width: width,
            drawn: drawn.width,
            child: _buildBox(
              drawn,
              ratio: height == null ? aspect : null,
              height: height,
              showsView: !isFullScreen,
              onFullScreen: onOpen,
            ),
          ),
        ),
      ),
    );
  }

  /// Draws [builder] with what opens this player's full screen, where the
  /// player keeps the lengths of [metrics]; the media viewer draws its own page
  /// around the same full screen.
  @internal
  Widget hostFullScreen({
    required StratumVideoPlayerMetrics metrics,
    required bool canOpen,
    required VideoFullScreenBuilder builder,
  }) => VideoFullScreenHost(
    controller: controller,
    canOpen: canOpen,
    builder: builder,
    pageBuilder: (context, onLeave, holdsView) => _buildGroup(
      context,
      onFullScreen: onLeave,
      isFullScreen: true,
      // Keys work from the start, with no control's name in the way.
      child: FocusScope(
        autofocus: true,
        child: _buildBox(
          metrics,
          showsView: holdsView,
          onFullScreen: onLeave,
          isFullScreen: true,
        ),
      ),
    ),
  );

  /// Turns captions off, or on with the track that was on last while
  /// [captionTracks] holds it, else the one in the app's language, else the
  /// first.
  @internal
  void toggleCaptions(BuildContext context) {
    if (controller.value.captionTrack != null) {
      return controller.setCaption(null);
    }
    final last = controller.lastCaptionTrack;
    if (last != null && captionTracks.contains(last)) {
      return controller.setCaption(last);
    }
    final language = Localizations.localeOf(context).languageCode;
    controller.setCaption(
      captionTracks.firstWhere(
        (track) => track.language.languageCode == language,
        orElse: () => captionTracks.first,
      ),
    );
  }

  // MARK: - Private Methods

  /// The group and its keys, over [child]: on the page, or in full screen.
  Widget _buildGroup(
    BuildContext context, {
    required VoidCallback? onFullScreen,
    required Widget child,
    bool isFullScreen = false,
  }) => MediaPlayerGroup(
    controller: controller,
    semanticLabel: semanticLabel,
    labels: labels,
    isCopy: isFullScreen,
    child: MediaPlayerKeys(
      controller: controller,
      isEnabled: !disabled,
      onFullScreen: onFullScreen,
      onCaptions: captionTracks.isEmpty ? null : () => toggleCaptions(context),
      child: child,
    ),
  );

  /// The picture with what lies over it, at [ratio] or [height], or filling
  /// its parent with neither.
  Widget _buildBox(
    StratumVideoPlayerMetrics drawn, {
    required VoidCallback? onFullScreen,
    double? ratio,
    double? height,
    bool showsView = true,
    bool isFullScreen = false,
  }) => BackdropRoot(
    child: StackLayout(
      ratio: ratio,
      style: height == null ? null : WidgetStyle(height: height),
      fit: StackFit.expand,
      // The focus ring of the picture shows outside the box.
      clipBehavior: Clip.none,
      children: [
        MediaPlayFocus(
          controller: controller,
          builder: (context, playNode) => MediaValuePart<MediaPlaybackFailure?>(
            controller: controller,
            select: mediaFailureOf,
            builder: (context, failure) => _Player(
              player: this,
              metrics: drawn,
              failure: failure,
              playNode: playNode,
              showsView: showsView,
              onFullScreen: onFullScreen,
              isFullScreen: isFullScreen,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The picture with what lies over it: the bar, or the badge.
class _Player extends StatefulWidget {
  const new({
    required this.player,
    required this.metrics,
    required this.failure,
    required this.playNode,
    required this.showsView,
    required this.onFullScreen,
    required this.isFullScreen,
  });

  final StratumVideoPlayer player;
  final StratumVideoPlayerMetrics metrics;
  final MediaPlaybackFailure? failure;
  final FocusNode playNode;
  final bool showsView;
  final VoidCallback? onFullScreen;
  final bool isFullScreen;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  // MARK: - Properties

  /// What shows and hides the bar; null in the style with no bar.
  VideoControlsVisibility? _visibility;

  /// Whether the bar was drawn last.
  bool _hadBar = false;

  /// Whether the bar came to a player that had none.
  bool _barArrived = false;

  final _press = MediaPicturePress();

  /// The kind of the pointer of the last press on the picture.
  PointerDeviceKind _pointer = PointerDeviceKind.touch;

  /// Where the last press on the picture began, on the window.
  Offset _pressedAt = Offset.zero;

  /// How far across the picture it began, from 0 at the left to 1.
  double _pressedAcross = 0;

  StratumVideoPlayer get _player => widget.player;

  bool get _isBare => _player.style == StratumVideoPlayerStyle.noControl;

  /// The page has a bar once the clip has played, and to show a failure; full
  /// screen always has one, as its way out is there.
  bool get _showsBar =>
      !_isBare &&
      (widget.isFullScreen ||
          _player.controller.hasPlayed ||
          widget.failure != null);

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    _followStyle();
    _listenToClip();
    _hadBar = _showsBar;
  }

  @override
  void didUpdateWidget(_Player oldWidget) {
    super.didUpdateWidget(oldWidget);
    _followStyle();
    final old = oldWidget.player.controller;
    if (old != _player.controller) {
      old.removeListener(_followClip);
      _listenToClip();
      _press.reset();
    }
    _followBar();
  }

  @override
  void dispose() {
    _player.controller.removeListener(_followClip);
    _visibility?.dispose();
    _press.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: _player.themeMode);
    final custom = _player.customStyle;
    final isFullScreen = widget.isFullScreen;
    // The screen's own edges frame it in full screen.
    final radius = isFullScreen
        ? BorderRadius.zero
        : custom?.borderRadius?.resolve(Directionality.of(context)) ??
              BorderRadius.circular(theme.radius.md);
    final picture = VideoPlayerPicture(
      controller: _player.controller,
      poster: _player.poster,
      posterPreview: ThumbHashImage.tryParse(_player.thumbHash),
      // The play badge stands alone in the middle of an empty picture.
      // A failure says what is wrong by its own line.
      showsPlaceholder: _showsBar && widget.failure == null,
      themeMode: _player.themeMode,
      showsView: widget.showsView,
    );

    final overlay = _buildOverlay(context);
    final parts = StackLayout(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        Listener(
          onPointerDown: _handleDown,
          onPointerMove: _handleMove,
          child: _buildSurface(
            context,
            radius,
            ClipRRect(borderRadius: radius, child: picture),
          ),
        ),
        ClipRRect(
          borderRadius: radius,
          // Clear of a notch, which hidden bars leave.
          child: isFullScreen ? SafeArea(child: overlay) : overlay,
        ),
        if (!isFullScreen)
          IgnorePointer(
            child: ContainerLayout(
              style: WidgetStyle(
                borderRadius: radius,
                border: Border.all(
                  color: custom?.border ?? theme.color.border.defaults.normal,
                  width: theme.border.sm,
                ),
              ),
            ),
          ),
        if (isFullScreen && _showsBar) _HiddenCursor(visibility: _visibility!),
      ],
    );
    // A mouse that moves over the player brings the controls back; a pen that
    // hovers does not, as its tap would then hide them.
    return MouseRegion(
      onHover: (event) {
        if (event.kind == PointerDeviceKind.mouse) _visibility?.noteUse();
      },
      onExit: _handleExit,
      child: parts,
    );
  }

  /// The tap surface of the picture: with no bar, a button that a key and a
  /// screen reader reach.
  Widget _buildSurface(
    BuildContext context,
    BorderRadius radius,
    Widget picture,
  ) {
    final isButton = !_showsBar && widget.failure == null;
    final words = MediaPlayerWords.of(context, _player.labels);
    return MediaValuePart<String>(
      controller: _player.controller,
      select: (value) => _nameOf(value, words),
      builder: (context, name) => ContainerLayout(
        style: WidgetStyle(borderRadius: radius),
        interaction: Interaction(
          onTap: _handleTap,
          excludeFromSemantics: !isButton,
          canRequestFocus: isButton,
          focusNode: isButton ? widget.playNode : null,
          // The picture takes no hover or press overlay.
          disabledPressAnimation: true,
          tapTargetSize: TapTargetSize.shrinkWrap,
          themeMode: _player.themeMode,
        ),
        semantics: isButton
            ? SemanticsProperties(label: '$name, ${_player.semanticLabel}')
            : null,
        child: picture,
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final failure = widget.failure;
    final caption = VideoCaptionText(
      controller: _player.controller,
      customStyle: _player.customStyle,
    );
    if (!_showsBar) {
      return StackLayout(
        fit: StackFit.expand,
        children: [
          if (failure == null)
            VideoPlayBadge(
              controller: _player.controller,
              metrics: widget.metrics,
              foreground: _player.customStyle?.foreground,
              awaitsMove: !_isBare,
              // A video with a bar keeps its picture light.
              shades: _isBare,
            )
          else
            // The picture dims as before the first play.
            ColoredBox(
              color: StratumTheme.of(
                context,
                themeMode: ThemeMode.dark,
              ).transparent.black.p30,
              child: Center(child: _buildBareFailure(context, failure)),
            ),
          Align(alignment: Alignment.bottomCenter, child: caption),
        ],
      );
    }
    return VideoControlsOverlay(
      controller: _player.controller,
      visibility: _visibility!,
      caption: caption,
      arrives: _barArrived,
      child: VideoPlayerControls(
        controller: _player.controller,
        labels: _player.labels,
        style: _player.style,
        metrics: widget.metrics,
        playNode: widget.playNode,
        customStyle: _player.customStyle,
        visibility: _visibility,
        captionTracks: _player.captionTracks,
        speeds: _player.speeds,
        onFullScreen: widget.onFullScreen,
        isFullScreen: widget.isFullScreen,
        // Full screen has no scope of the player's mode above it.
        retryThemeMode: _player.themeMode,
      ),
    );
  }

  /// The failure on a panel of its own, on the dark theme as the bars are.
  Widget _buildBareFailure(BuildContext context, MediaPlaybackFailure failure) {
    final theme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    final custom = _player.customStyle;
    return ContainerLayout(
      style: WidgetStyle(
        // Beside Retry the message stands further in; the warning mark has
        // room of its own.
        padding: EdgeInsetsDirectional.fromSTEB(
          failure.canRetry ? theme.space.md : theme.space.xs2,
          theme.space.xs2,
          theme.space.xs2,
          theme.space.xs2,
        ),
        backgroundColor:
            custom?.controlsBackground ?? theme.transparent.black.p80,
        borderRadius: BorderRadius.circular(
          widget.metrics.step == WidgetSize.small
              ? theme.radius.md
              : theme.radius.lg,
        ),
      ),
      child: VideoBareFailure(
        controller: _player.controller,
        labels: _player.labels,
        foreground: _player.customStyle?.foreground,
        retryThemeMode:
            _player.themeMode ?? GivenThemeMode.maybeOf(this.context),
        metrics: widget.metrics,
        failure: failure,
        playNode: widget.playNode,
      ),
    );
  }

  // MARK: - Private Methods

  /// Only a bar hides, so a bar that comes back starts shown, with a rest of
  /// its own.
  void _followStyle() {
    if (_isBare) {
      _visibility?.dispose();
      _visibility = null;
    } else {
      _visibility ??= VideoControlsVisibility();
    }
  }

  /// A disposed controller takes no listener, and has nothing left to tell.
  void _listenToClip() {
    final controller = _player.controller;
    if (!controller.isDisposed) controller.addListener(_followClip);
  }

  /// The controller tells of each change, so the bar comes as the clip moves.
  void _followClip() {
    if (_hadBar != _showsBar) setState(_followBar);
  }

  /// A bar that comes starts shown, with a whole rest. The focus of play's
  /// place moves between the picture and the bar by the node they share.
  void _followBar() {
    if (_hadBar == _showsBar) return;
    _hadBar = _showsBar;
    _barArrived = _showsBar;
    if (!_showsBar) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _showsBar) _visibility!.noteUse();
    });
  }

  /// A mouse that leaves takes the bar with it, unless something keeps it; one
  /// that leaves with a button down is in a drag, which keeps it too.
  void _handleExit(PointerExitEvent event) {
    if (event.kind == PointerDeviceKind.mouse && event.buttons == 0) {
      _visibility?.leave();
    }
  }

  void _handleDown(PointerDownEvent event) {
    _pointer = event.kind;
    _pressedAt = event.position;
    _pressedAcross = event.localPosition.dx / context.size!.width;
    _press.down(event);
  }

  /// A pointer that moves while pressed is a use. A finger or a pen within the
  /// slop of a tap is not: its lift turns the controls, which a use would have
  /// shown first.
  void _handleMove(PointerMoveEvent event) {
    if (event.kind == PointerDeviceKind.mouse ||
        (event.position - _pressedAt).distance > kTouchSlop) {
      _visibility?.noteUse();
    }
  }

  static String _nameOf(MediaPlaybackValue value, MediaPlayerWords words) =>
      value.isEnded
      ? words.replay
      : value.isPlaying
      ? words.pause
      : words.play;

  void _handleTap() {
    // A failure keeps the bar, so a tap has nothing to hide or play.
    if (widget.failure != null) return;
    final controller = _player.controller;
    final isDisabled = StratumDisabledScope.of(context);
    final isDouble = _press.tap(
      canDouble: controller.hasPlayed && !isDisabled && !_isBare,
    );
    final isFinger =
        _pointer == PointerDeviceKind.touch ||
        _pointer == PointerDeviceKind.stylus;
    if (_showsBar && isFinger) {
      _visibility!.toggle();
    } else if (!isDisabled) {
      _press.toggle(controller, isDouble: isDouble);
    }
    if (isDouble) _handleDouble(isFinger: isFinger);
  }

  /// Time runs from the left in every language, as on the track.
  void _handleDouble({required bool isFinger}) {
    final isBack = _pressedAcross < 1 / 3;
    final isSide = isBack || _pressedAcross > 2 / 3;
    if (!isFinger || !isSide) return widget.onFullScreen?.call();
    final hasSought = seekMediaBy(
      _player.controller,
      isBack ? -kMediaDoubleTapSeekStep : kMediaDoubleTapSeekStep,
    );
    if (hasSought) _visibility!.noteUse();
  }
}

/// No mouse cursor over the picture while its controls are hidden. It takes
/// no press, and lets a move through to what brings them back.
class _HiddenCursor extends StatelessWidget {
  const new({required this.visibility});

  final VideoControlsVisibility visibility;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: visibility,
    builder: (context, _) => visibility.isShown
        ? const SizedBox.shrink()
        : const MouseRegion(
            opaque: false,
            hitTestBehavior: HitTestBehavior.translucent,
            cursor: SystemMouseCursors.none,
          ),
  );
}
