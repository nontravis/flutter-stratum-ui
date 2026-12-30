/// The measured parts of the floated audio player, which arrange its bar and
/// give its height.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_failure_line.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_sizing.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_timeline.dart';
import 'package:meta/meta.dart';

/// The least width of its own at which the player draws the desktop layout.
const double _kDesktopWidth = 840;

/// The width a long title keeps on the desktop layout while the times still
/// fit beside the scrubber.
const double _kLeastTitleWidth = 96;

/// The least width of a title that is drawn; a row too narrow for it gives up
/// its next part, and then draws no title.
const double _kDrawnTitleWidth = 48;

/// What a desktop row too narrow for every part still draws, and how it
/// shares its width between the title and the scrubber or the failure line.
@internal
@immutable
final class FloatedDesktopFit {
  const new({
    required this.titleWidth,
    required this.middleWidth,
    required this.isInline,
    required this.showsCover,
    required this.showsVolumeButton,
    required this.showsVolumeTrack,
    required this.isStacked,
  });

  /// The width of the title; 0 where it is not drawn.
  final double titleWidth;

  /// The width of the scrubber with its times, or of the failure line.
  final double middleWidth;

  /// Whether the times sit beside the scrubber.
  final bool isInline;

  final bool showsCover;
  final bool showsVolumeButton;
  final bool showsVolumeTrack;

  /// Whether the scrubber, or the failure line, takes a line of its own.
  final bool isStacked;
}

/// The failure line of a failed player, as far as its lengths go.
@internal
@immutable
final class FloatedFailureLengths {
  const new({
    required this.context,
    required this.message,
    required this.style,
    required this.retryLabel,
    required this.gap,
    required this.textScaler,
    required this.isBold,
    required this.textDirection,
  });

  /// The context of the player, which the text is measured in.
  final BuildContext context;

  final String message;
  final TextStyle style;

  /// Null where a new try can not help.
  final String? retryLabel;

  final double gap;
  final TextScaler textScaler;
  final bool isBold;
  final TextDirection textDirection;

  double heightFor(double width, StratumFloatedAudioPlayerMetrics drawn) =>
      MediaFailureLine.heightFor(
        context,
        width: width,
        message: message,
        messageStyle: style,
        retryLabel: retryLabel,
        size: drawn.playButtonSize,
        gap: gap,
      );

  /// The width under which the line has no room in a row.
  double leastWidth(StratumFloatedAudioPlayerMetrics drawn) =>
      MediaFailureLine.leastWidthFor(
        context,
        retryLabel: retryLabel,
        size: drawn.playButtonSize,
      );

  @override
  bool operator ==(Object other) =>
      other is FloatedFailureLengths &&
      other.message == message &&
      other.style == style &&
      other.retryLabel == retryLabel &&
      other.gap == gap &&
      other.textScaler == textScaler &&
      other.isBold == isBold &&
      other.textDirection == textDirection;

  @override
  int get hashCode => Object.hash(
    message,
    style,
    retryLabel,
    gap,
    textScaler,
    isBold,
    textDirection,
  );
}

/// The measured parts of the bar, which pick the layout's arrangement and give
/// its height at a width.
@internal
@immutable
final class FloatedAudioLengths implements MediaHeights {
  const new({
    required this.platform,
    required this.desktop,
    required this.mobile,
    required this.desktopSide,
    required this.mobileSide,
    required this.desktopPlay,
    required this.mobilePlay,
    required this.xs2,
    required this.sm,
    required this.md,
    required this.xl,
    required this.titleWidth,
    required this.titleHeight,
    required this.hasTitle,
    required this.desktopTimeline,
    required this.mobileTimeline,
    required this.hasCover,
    required this.hasSkips,
    required this.hasClose,
    required this.hasVolume,
    required this.canSetVolume,
    required this.failure,
  });

  /// The least height of the line that holds the scrubber.
  static const double timelineHeight = 24;

  final StratumFloatedAudioPlayerPlatform? platform;
  final StratumFloatedAudioPlayerMetrics desktop;
  final StratumFloatedAudioPlayerMetrics mobile;
  final double desktopSide;
  final double mobileSide;
  final double desktopPlay;
  final double mobilePlay;
  final double xs2;
  final double sm;
  final double md;
  final double xl;

  /// The width of the longer of the two title lines.
  final double titleWidth;
  final double titleHeight;
  final bool hasTitle;
  final MediaTimelineLengths desktopTimeline;
  final MediaTimelineLengths mobileTimeline;
  final bool hasCover;
  final bool hasSkips;
  final bool hasClose;
  final bool hasVolume;
  final bool canSetVolume;

  /// The failure line; null while not failed.
  final FloatedFailureLengths? failure;

  bool isDesktop(double width) => switch (platform) {
    StratumFloatedAudioPlayerPlatform.desktop => true,
    StratumFloatedAudioPlayerPlatform.mobile => false,
    null => width >= _kDesktopWidth,
  };

  StratumFloatedAudioPlayerMetrics metricsFor({required bool isDesktop}) =>
      isDesktop ? desktop : mobile;

  double navigationGap(StratumFloatedAudioPlayerMetrics drawn) =>
      drawn.navigationGap ?? xs2;

  double get sectionGap => desktop.descriptionGap ?? md;

  double get rowGap => mobile.descriptionGap ?? md;

  double get controlsGap => xl;

  double get volumeGap => xs2;

  EdgeInsetsDirectional get mobilePadding =>
      EdgeInsetsDirectional.fromSTEB(md, sm, sm, sm);

  /// The space over and under a desktop bar of two lines.
  double get stackedPadding => sm;

  double mobileContent(double width) => width - md - sm;

  bool fitsInLine(double width) => width >= mobileTimeline.inlineWidth;

  /// Keeps every part where the row has room. A narrower one gives up, in
  /// this order, the volume track, the title's least width, the cover, and the
  /// volume button; under that the scrubber takes a line of its own. A title
  /// gets 48 px or more, or all it takes where that is less; a row of two
  /// lines with less room draws none.
  FloatedDesktopFit desktopFit(double width) {
    final failure = this.failure;
    final natural = hasTitle
        ? math.min(titleWidth.ceilToDouble(), desktop.titleMaxWidth)
        : 0.0;
    final least = math.min(natural, _kLeastTitleWidth);
    final floor = math.min(natural, _kDrawnTitleWidth);
    final middleLeast =
        failure?.leastWidth(desktop) ?? desktopTimeline.stackedWidth;
    final middleWhole =
        failure?.leastWidth(desktop) ?? desktopTimeline.inlineWidth;
    final hasButton = hasVolume && failure == null;
    for (final (cover, button, track, titleLeast) in [
      (hasCover, hasButton, hasButton && canSetVolume, least),
      (hasCover, hasButton, false, least),
      (hasCover, hasButton, false, floor),
      (false, hasButton, false, floor),
      (false, false, false, floor),
    ]) {
      final room =
          width - _fixedWidth(cover: cover, button: button, track: track);
      if (room - titleLeast < middleLeast) continue;
      final title = math.min(
        math.min(natural, math.max(room - middleWhole, least)),
        room - middleLeast,
      );
      return FloatedDesktopFit(
        titleWidth: title,
        middleWidth: room - title,
        isInline: room - title >= middleWhole,
        showsCover: cover,
        showsVolumeButton: button,
        showsVolumeTrack: track,
        isStacked: false,
      );
    }
    // The middle leaves the row, and its gap with it.
    final rowRoom =
        width -
        _fixedWidth(cover: false, button: false, track: false) +
        (failure == null ? controlsGap : 0);
    final middle = math.max(0.0, width - 2 * controlsGap);
    return FloatedDesktopFit(
      titleWidth: rowRoom < floor ? 0 : math.min(natural, rowRoom),
      middleWidth: middle,
      isInline: middle >= middleWhole,
      showsCover: false,
      showsVolumeButton: false,
      showsVolumeTrack: false,
      isStacked: true,
    );
  }

  /// What the row takes apart from the title and the middle.
  double _fixedWidth({
    required bool cover,
    required bool button,
    required bool track,
  }) {
    final skips = hasSkips ? 2 * (desktopSide + navigationGap(desktop)) : 0.0;
    final volume = button
        ? controlsGap +
              desktopSide +
              (track ? volumeGap + desktop.volumeTrackWidth : 0)
        : 0.0;
    return (cover ? desktop.coverSide : 0) +
        (hasTitle ? desktop.titleInset : 0) +
        (cover || hasTitle ? sectionGap : controlsGap) +
        (failure == null ? desktopPlay + controlsGap : 0) +
        skips +
        volume +
        (hasClose ? sectionGap + desktopSide : 0) +
        controlsGap;
  }

  static double _timelineHeightFor(
    MediaTimelineLengths timeline,
    double width, {
    required bool isInline,
  }) => isInline
      ? timeline.inlineHeight
      : timeline.line + timeline.timesHeight(width);

  @override
  double heightFor(double width) =>
      isDesktop(width) ? _desktopHeight(width) : _mobileHeight(width);

  double _desktopHeight(double width) {
    final fit = desktopFit(width);
    final failure = this.failure;
    final middle = failure != null
        ? failure.heightFor(fit.middleWidth, desktop)
        : _timelineHeightFor(
            desktopTimeline,
            fit.middleWidth,
            isInline: fit.isInline,
          );
    final row = [
      if (fit.showsCover) desktop.coverSide,
      if (hasClose || hasSkips) desktopSide,
      if (failure == null) desktopPlay,
      if (fit.titleWidth > 0) titleHeight,
    ].fold<double>(0, math.max);
    return math.max(
      desktop.minHeight ?? 0,
      fit.isStacked
          ? 2 * stackedPadding + row + rowGap + middle
          : math.max(row, middle),
    );
  }

  double _mobileHeight(double width) {
    final isFailed = failure != null;
    final row = [
      if (hasTitle) titleHeight,
      if (hasSkips) mobileSide,
      if (hasClose) mobileSide,
      if (!isFailed) mobilePlay,
    ].fold<double>(0, math.max);
    final content = mobileContent(width);
    final below =
        failure?.heightFor(content, mobile) ??
        _timelineHeightFor(
          mobileTimeline,
          content,
          isInline: fitsInLine(content),
        );
    final hasRow = hasTitle || hasSkips || hasClose || !isFailed;
    return sm + (hasRow ? row + rowGap : 0) + below + sm;
  }

  @override
  bool operator ==(Object other) =>
      other is FloatedAudioLengths &&
      other.platform == platform &&
      other.desktop == desktop &&
      other.mobile == mobile &&
      other.desktopSide == desktopSide &&
      other.mobileSide == mobileSide &&
      other.desktopPlay == desktopPlay &&
      other.mobilePlay == mobilePlay &&
      other.xs2 == xs2 &&
      other.sm == sm &&
      other.md == md &&
      other.xl == xl &&
      other.titleWidth == titleWidth &&
      other.titleHeight == titleHeight &&
      other.hasTitle == hasTitle &&
      other.desktopTimeline == desktopTimeline &&
      other.mobileTimeline == mobileTimeline &&
      other.hasCover == hasCover &&
      other.hasSkips == hasSkips &&
      other.hasClose == hasClose &&
      other.hasVolume == hasVolume &&
      other.canSetVolume == canSetVolume &&
      other.failure == failure;

  @override
  int get hashCode => Object.hashAll([
    platform,
    desktop,
    mobile,
    desktopSide,
    mobileSide,
    desktopPlay,
    mobilePlay,
    xs2,
    sm,
    md,
    xl,
    titleWidth,
    titleHeight,
    hasTitle,
    desktopTimeline,
    mobileTimeline,
    hasCover,
    hasSkips,
    hasClose,
    hasVolume,
    canSetVolume,
    failure,
  ]);
}
