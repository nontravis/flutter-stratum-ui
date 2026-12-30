import 'dart:math' as math;

import 'package:flutter/rendering.dart' show OrdinalSortKey;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button_focus_node.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player_desktop.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player_mobile.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_focus.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_group.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_keys.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_sizing.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_timeline.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_slider.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Plays one long track in a bar that the app places over its pages: the
/// title, back and next, play, a seek track with the time, the volume, and
/// close.
///
/// The app decides where the bar sits; the player takes the box its parent
/// gives and opens no overlay of its own. At its own width of 840 px or more
/// it draws the desktop layout, one row with the [cover] and the volume, else
/// the mobile layout, which draws neither; [platform] forces one. A desktop
/// layout in a narrow box gives up the volume track, the title's least width,
/// the cover, and the volume button, in that order, and then puts the scrubber
/// on a line of its own; a title with less than 48 px there is not drawn. The
/// keys still work the volume. The app
/// makes [controller] and disposes of it; the player does neither, and starts
/// playback only on a press. It fills the width its parent bounds, else takes
/// the width of its metrics (320 px, or 1366 px where [platform] forces the
/// desktop layout), and [customWidth] sets it. Its height is a least height,
/// which grows with its text.
///
/// The app needs a `StratumApplication`, or a `HitOnlyRegion` of its own,
/// above the player: a debug build stops on an assertion without one, and a
/// release build gets no grown touch area.
///
/// ## Use when
///
/// - A podcast episode or a long talk must keep playing while the user moves
///   between pages
///
/// ## Don't use when
///
/// - The audio belongs to one article or post: use
///   `StratumInlineAudioPlayer`
/// - A bar over the screen would cover content the user must reach on a phone
///
/// ## Accessibility
///
/// - The player is one group named [semanticLabel]; the load and a failure are
///   each announced once, as is a new [track], not the first one
/// - A long title stays on one line, and a screen reader reads it whole, also
///   where a narrow desktop layout has no room to draw it
/// - With the focus inside, Space or K plays and pauses, M mutes, Left and
///   Right seek 5 s, and Up and Down change the volume by 5%
/// - Tab follows the drawn order, and Retry takes the place of play
/// - Both tracks stay left to right under right-to-left text, while the bar
///   mirrors
class StratumFloatedAudioPlayer extends StratumStatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.track,
    this.artist,
    this.cover,
    this.thumbHash,
    this.showVolume = true,
    this.platform,
    this.labels,
    super.customWidth,
    super.disabled,
    super.themeMode,
    this.onBack,
    this.onNext,
    this.onClose,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumFloatedAudioPlayer.semanticLabel must not be empty.',
       );

  // MARK: - Properties

  /// Plays and reports the audio; the app disposes of it.
  final MediaPlaybackController controller;

  /// The name of this player, such as "Podcast player".
  final String semanticLabel;

  /// The title of the track; a new one is announced once.
  final String? track;

  /// The publication or channel.
  final String? artist;

  /// The picture of the track, which the desktop layout alone draws: the
  /// mobile layout draws nothing for it.
  final ImageProvider? cover;

  /// The base64 ThumbHash of the cover; its blurred preview shows while the
  /// cover loads. Draws nothing with no [cover].
  final String? thumbHash;

  /// Whether the desktop layout draws the volume button and track; the mobile
  /// layout draws no volume. Where the volume can not be set, the track goes
  /// and the button stays.
  final bool showVolume;

  /// The layout in place of the one the player's width picks.
  final StratumFloatedAudioPlayerPlatform? platform;

  /// Words in place of the built-in ones.
  final MediaPlayerLabels? labels;

  /// Runs on the back button. With [onNext] alone the button is disabled, and
  /// with neither both buttons are gone.
  final VoidCallback? onBack;

  /// Runs on the next button; see [onBack].
  final VoidCallback? onNext;

  /// Runs on the close button; null shows none.
  final VoidCallback? onClose;

  /// This player's own look, over the theme's.
  final StratumFloatedAudioPlayerCustomStyle? customStyle;

  /// The lengths this player draws in place of its layout's. One value stands
  /// for both layouts, so pass [platform] with it: without it, lengths tuned
  /// for a desktop draw on a phone too.
  final StratumFloatedAudioPlayerMetrics? metrics;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final custom = customStyle;
    final radius =
        custom?.borderRadius ?? BorderRadius.circular(theme.radius.md);
    final drawnWidth =
        (metrics ??
                StratumFloatedAudioPlayerMetrics.of(
                  platform ?? StratumFloatedAudioPlayerPlatform.mobile,
                ))
            .width;
    final box = ContainerLayout(
      style: WidgetStyle(
        backgroundColor:
            custom?.background ?? theme.color.background.control.popover,
        borderRadius: radius,
        // Outside the box, so the drawn lengths are the content's.
        border: Border.all(
          color: custom?.border ?? theme.color.border.defaults.normal,
          width: theme.border.sm,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        dropShadow: theme.shadow.level6,
      ),
      child: _Bar(player: this, drawnWidth: drawnWidth, radius: radius),
    );
    final width = customWidth;
    return MediaPlayerGroup(
      controller: controller,
      isAudioPlayer: true,
      semanticLabel: semanticLabel,
      labels: labels,
      child: MediaPlayerKeys(
        controller: controller,
        isEnabled: !disabled,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            // Under the player, so a touch reader still reaches its controls.
            Positioned.fill(child: _TitleAnnouncer(title: track)),
            MediaPlayerWidth(width: width, drawn: drawnWidth, child: box),
          ],
        ),
      ),
    );
  }
}

/// Tells a screen reader each new title once: not the first one, and not the
/// same one again.
class _TitleAnnouncer extends StatefulWidget {
  const new({required this.title});

  final String? title;

  @override
  State<_TitleAnnouncer> createState() => _TitleAnnouncerState();
}

class _TitleAnnouncerState extends State<_TitleAnnouncer> {
  String? _last;
  String? _told;

  @override
  void initState() {
    super.initState();
    _last = widget.title;
  }

  @override
  void didUpdateWidget(_TitleAnnouncer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final title = widget.title;
    if (title == null || title.isEmpty || title == _last) return;
    _told = title;
    _last = title;
  }

  @override
  Widget build(BuildContext context) {
    final told = _told;
    if (told == null) return const SizedBox.shrink();
    return MessageAnnouncer(
      key: ValueKey(told),
      message: told,
      kind: FeedbackState.info,
      announce: true,
      builder: (context, {required liveRegion}) => liveRegion
          ? Semantics(
              container: true,
              sortKey: const OrdinalSortKey(9),
              liveRegion: true,
              label: told,
              child: const SizedBox.expand(),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// What the bar draws from its controller, apart from the parts that follow
/// the value themselves.
@immutable
final class _BarValue {
  new(MediaPlaybackController controller)
    : forms = MediaTimeForms(controller.value),
      failure = mediaFailureOf(controller.value),
      canSetVolume = controller.canSetVolume;

  final MediaTimeForms forms;
  final MediaPlaybackFailure? failure;
  final bool canSetVolume;

  @override
  bool operator ==(Object other) =>
      other is _BarValue &&
      other.forms == forms &&
      other.failure == failure &&
      other.canSetVolume == canSetVolume;

  @override
  int get hashCode => Object.hash(forms, failure, canSetVolume);
}

/// The side of the box that a screen reader finds a title in, where the bar
/// has no room to draw it.
const double _kUndrawnTitleSide = 20;

/// The parts of the player, laid out by the layout its width picks.
class _Bar extends StatefulWidget {
  const new({
    required this.player,
    required this.drawnWidth,
    required this.radius,
  });

  final StratumFloatedAudioPlayer player;

  /// The width a parent that asks for an intrinsic width gets.
  final double drawnWidth;

  final BorderRadiusGeometry radius;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  // MARK: - Properties

  /// Keep the focus, the stall timer, and a drag as the layout changes.
  final GlobalKey _coverKey = GlobalKey();
  final GlobalKey _titleKey = GlobalKey();
  final GlobalKey _backKey = GlobalKey();
  final GlobalKey _playKey = GlobalKey();
  final GlobalKey _nextKey = GlobalKey();
  final GlobalKey _scrubberKey = GlobalKey();
  final GlobalKey _volumeKey = GlobalKey();
  final GlobalKey _volumeTrackKey = GlobalKey();
  final GlobalKey _closeKey = GlobalKey();

  StratumFloatedAudioPlayer get _player => widget.player;

  // MARK: - Build

  @override
  Widget build(BuildContext context) => MediaPlayFocus(
    controller: _player.controller,
    // A font that loads late changes the measured heights of the box.
    builder: (context, playNode) => ListenableBuilder(
      listenable: PaintingBinding.instance.systemFonts,
      builder: (context, _) => MediaValuePart<_BarValue>(
        controller: _player.controller,
        select: (_) => _BarValue(_player.controller),
        builder: (context, state) => _buildBar(context, state, playNode),
      ),
    ),
  );

  Widget _buildBar(BuildContext context, _BarValue state, FocusNode playNode) {
    final theme = StratumTheme.of(context, themeMode: _player.themeMode);
    final words = MediaPlayerWords.of(context, _player.labels);
    final foreground =
        _player.customStyle?.foreground ?? theme.color.text.defaults.primary;
    final trackStyle = StratumTextStyle.body.s14.semiBold
        .build(context)
        .copyWith(color: foreground);
    final artistStyle = StratumTextStyle.paragraph.s14.regular
        .build(context)
        .copyWith(color: foreground);
    final timeStyle = StratumTextStyle.table.s14.regular
        .build(context)
        .copyWith(color: foreground, fontFeatures: mediaTimeFeatures);
    final lengths = _lengthsOf(
      context,
      state,
      theme,
      words,
      trackStyle: trackStyle,
      artistStyle: artistStyle,
      timeStyle: timeStyle,
    );
    return MediaSizedForParent(
      width: widget.drawnWidth,
      heights: lengths,
      child: LayoutBuilder(
        builder: (context, constraints) => _buildLayout(
          context,
          state,
          theme,
          words,
          playNode,
          lengths,
          constraints.maxWidth,
          trackStyle: trackStyle,
          artistStyle: artistStyle,
          timeStyle: timeStyle,
        ),
      ),
    );
  }

  Widget _buildLayout(
    BuildContext context,
    _BarValue state,
    StratumTheme theme,
    MediaPlayerWords words,
    FocusNode playNode,
    FloatedAudioLengths lengths,
    double width, {
    required TextStyle trackStyle,
    required TextStyle artistStyle,
    required TextStyle timeStyle,
  }) {
    final isDesktop = lengths.isDesktop(width);
    final drawn = lengths.metricsFor(isDesktop: isDesktop);
    final custom = _player.customStyle;
    final base = custom?.button ?? const StratumIconButtonCustomStyle();
    final button = base.copyWith(
      foreground: base.foreground ?? custom?.foreground,
    );
    final failure = state.failure;
    final hasSkips = _player.onBack != null || _player.onNext != null;

    Widget skip(
      GlobalKey key,
      IconData icon,
      String label,
      VoidCallback? onPressed,
    ) {
      final skipButton = StratumIconButton(
        icon: icon,
        semanticLabel: label,
        style: StratumButtonStyle.ghost,
        size: drawn.sideButtonSize,
        disabled: onPressed == null,
        onPressed: onPressed,
        customStyle: button,
        themeMode: _player.themeMode,
      );
      return ButtonBarScope(
        key: key,
        // The box keeps its drawn size, and the hit area still grows.
        tapTargetSize: TapTargetSize.hitOnly,
        // A disabled button reads as one node: a button, with its name.
        child: onPressed == null
            ? MergeSemantics(child: Semantics(button: true, child: skipButton))
            : skipButton,
      );
    }

    final title = _player.track == null && _player.artist == null
        ? null
        // A node of its own, so a failure does not read as part of the title.
        : Semantics(
            key: _titleKey,
            container: true,
            sortKey: const OrdinalSortKey(0),
            child: ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_player.track case final track?) _line(track, trackStyle),
                if (_player.artist case final artist?)
                  _line(artist, artistStyle),
              ],
            ),
          );
    final back = hasSkips
        ? skip(
            _backKey,
            custom?.backIcon ?? PhosphorIconsRegular.skipBack,
            words.previous,
            _player.onBack,
          )
        : null;
    final next = hasSkips
        ? skip(
            _nextKey,
            custom?.nextIcon ?? PhosphorIconsRegular.skipForward,
            words.next,
            _player.onNext,
          )
        : null;
    final close = _player.onClose == null
        ? null
        : skip(_closeKey, PhosphorIconsRegular.x, words.close, _player.onClose);
    final play = failure != null
        ? null
        : MediaPlayButton(
            key: _playKey,
            controller: _player.controller,
            words: words,
            size: drawn.playButtonSize,
            style: StratumButtonStyle.filled,
            customStyle: base.copyWith(
              borderRadius:
                  base.borderRadius ?? BorderRadius.circular(theme.radius.full),
            ),
            focusNode: playNode,
          );
    final failureLine = failure == null
        ? null
        // Retry takes the play button's node, so the focus stays on it.
        : ButtonFocusNode(
            focusNode: playNode,
            child: MediaFailureLine(
              message: words.audioUnavailable,
              messageStyle: artistStyle,
              retryLabel: words.retry,
              onRetry: failure.canRetry ? _player.controller.load : null,
              size: drawn.playButtonSize,
              gap: theme.space.xs2,
            ),
          );

    if (!isDesktop) {
      return FloatedAudioPlayerMobile(
        padding: lengths.mobilePadding,
        rowGap: lengths.rowGap,
        navigationGap: lengths.navigationGap(drawn),
        title: title,
        back: back,
        play: play,
        next: next,
        timeline: failure != null
            ? null
            : _buildTimeline(
                state,
                words,
                drawn,
                timeStyle,
                isInline: lengths.fitsInLine(lengths.mobileContent(width)),
                gap: drawn.timelineGap ?? theme.space.sm,
              ),
        close: close,
        failure: failureLine,
      );
    }
    final fit = lengths.desktopFit(width);
    final isTitleDrawn = fit.titleWidth > 0;
    final corners = widget.radius.resolve(Directionality.of(context));
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    final startTop = isLtr ? corners.topLeft : corners.topRight;
    final startBottom = isLtr ? corners.bottomLeft : corners.bottomRight;
    return FloatedAudioPlayerDesktop(
      minHeight: drawn.minHeight ?? 0,
      titleInset: drawn.titleInset,
      titleWidth: fit.titleWidth,
      sectionGap: lengths.sectionGap,
      controlsGap: lengths.controlsGap,
      navigationGap: lengths.navigationGap(drawn),
      volumeGap: lengths.volumeGap,
      endPadding: lengths.controlsGap,
      isStacked: fit.isStacked,
      stackedPadding: lengths.stackedPadding,
      stackedGap: lengths.rowGap,
      coverSide: drawn.coverSide,
      cover: switch (fit.showsCover ? _player.cover : null) {
        final cover? => KeyedSubtree(
          key: _coverKey,
          child: StratumImage.decorative(
            image: cover,
            thumbHash: _player.thumbHash,
            themeMode: _player.themeMode,
            customStyle: StratumMediaStyle(
              borderRadius: BorderRadiusDirectional.only(
                topStart: startTop,
                bottomStart: startBottom,
              ),
            ),
          ),
        ),
        null => null,
      },
      title: title == null || isTitleDrawn
          ? title
          : Semantics(
              key: _titleKey,
              container: true,
              sortKey: const OrdinalSortKey(0),
              label: [?_player.track, ?_player.artist].join('\n'),
              child: const SizedBox.square(dimension: _kUndrawnTitleSide),
            ),
      back: back,
      play: play,
      next: next,
      timeline: failure != null
          ? null
          : _buildTimeline(
              state,
              words,
              drawn,
              timeStyle,
              isInline: fit.isInline,
              gap: drawn.timelineGap ?? theme.space.sm,
            ),
      volumeButton: fit.showsVolumeButton
          ? MediaVolumeButton(
              key: _volumeKey,
              controller: _player.controller,
              labels: _player.labels,
              opensSlider: false,
              size: drawn.sideButtonSize,
              icon: PhosphorIconsRegular.speakerHigh,
              customStyle: button,
              themeMode: _player.themeMode,
            )
          : null,
      volumeTrack: fit.showsVolumeTrack
          ? MediaVolumeSlider(
              key: _volumeTrackKey,
              controller: _player.controller,
              words: words,
              axis: Axis.horizontal,
              length: drawn.volumeTrackWidth,
              size: drawn.trackSize,
              customStyle: custom?.track,
              themeMode: _player.themeMode,
            )
          : null,
      close: close,
      failure: failureLine,
    );
  }

  /// The past time, the scrubber, and the length: in one row, or with the
  /// times on a line under the scrubber where enlarged text leaves it no room.
  Widget _buildTimeline(
    _BarValue state,
    MediaPlayerWords words,
    StratumFloatedAudioPlayerMetrics drawn,
    TextStyle timeStyle, {
    required bool isInline,
    required double gap,
  }) {
    return MediaTimeline(
      controller: _player.controller,
      duration: state.forms.duration,
      isLive: state.forms.isLive,
      style: timeStyle,
      scrubber: MediaScrubber(
        key: _scrubberKey,
        controller: _player.controller,
        words: words,
        size: drawn.trackSize,
        showsHandleAtRest: true,
        customStyle: _player.customStyle?.track,
      ),
      gap: gap,
      lineHeight: FloatedAudioLengths.timelineHeight,
      isInline: isInline,
    );
  }

  // MARK: - Private Methods

  static Widget _line(String text, TextStyle style) => Text(
    text,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    style: style,
  );

  FloatedAudioLengths _lengthsOf(
    BuildContext context,
    _BarValue state,
    StratumTheme theme,
    MediaPlayerWords words, {
    required TextStyle trackStyle,
    required TextStyle artistStyle,
    required TextStyle timeStyle,
  }) {
    final lines = [
      if (_player.track case final track?)
        measureMediaText(context, track, trackStyle),
      if (_player.artist case final artist?)
        measureMediaText(context, artist, artistStyle),
    ];
    final failure = state.failure;
    final button = _player.customStyle?.button;
    double side(StratumFloatedAudioPlayerMetrics drawn) =>
        IconButtonFrame.boxSide(
          IconButtonFrame.threeStepMetricsOf(drawn.sideButtonSize),
          button,
          null,
        );
    StratumFloatedAudioPlayerMetrics of(
      StratumFloatedAudioPlayerPlatform platform,
    ) => _player.metrics ?? StratumFloatedAudioPlayerMetrics.of(platform);
    final desktop = of(StratumFloatedAudioPlayerPlatform.desktop);
    final mobile = of(StratumFloatedAudioPlayerPlatform.mobile);
    double playSide(StratumFloatedAudioPlayerMetrics drawn) =>
        IconButtonFrame.boxSide(
          IconButtonFrame.threeStepMetricsOf(drawn.playButtonSize),
          button,
          null,
        );
    MediaTimelineLengths timeline(StratumFloatedAudioPlayerMetrics drawn) =>
        MediaTimelineLengths.of(
          context,
          state.forms,
          style: timeStyle,
          gap: drawn.timelineGap ?? theme.space.sm,
          lineHeight: FloatedAudioLengths.timelineHeight,
          trackSize: drawn.trackSize,
        );
    return FloatedAudioLengths(
      platform: _player.platform,
      desktop: desktop,
      mobile: mobile,
      desktopSide: side(desktop),
      mobileSide: side(mobile),
      desktopPlay: playSide(desktop),
      mobilePlay: playSide(mobile),
      xs2: theme.space.xs2,
      sm: theme.space.sm,
      md: theme.space.md,
      xl: theme.space.xl,
      titleWidth: lines.fold(0, (width, line) => math.max(width, line.width)),
      titleHeight: lines.fold(0, (height, line) => height + line.height),
      hasTitle: lines.isNotEmpty,
      desktopTimeline: timeline(desktop),
      mobileTimeline: timeline(mobile),
      hasCover: _player.cover != null,
      hasSkips: _player.onBack != null || _player.onNext != null,
      hasClose: _player.onClose != null,
      hasVolume: _player.showVolume,
      canSetVolume: state.canSetVolume,
      failure: failure == null
          ? null
          : FloatedFailureLengths(
              context: context,
              message: words.audioUnavailable,
              style: artistStyle,
              retryLabel: failure.canRetry ? words.retry : null,
              gap: theme.space.xs2,
              textScaler: MediaQuery.textScalerOf(context),
              isBold: MediaQuery.boldTextOf(context),
              textDirection: Directionality.of(context),
            ),
    );
  }
}
