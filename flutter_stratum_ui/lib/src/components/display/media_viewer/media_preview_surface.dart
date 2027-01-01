import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_look.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/clipped_media_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/display/media/edge_mirrored_blur.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_look.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the play and music glyphs in logical px.
const double _glyphSize = 32;

/// The smallest side the broken-picture glyph shrinks to in logical px, unless
/// the box itself is smaller.
const double _minGlyphSize = 16;

/// The space around a text file's first lines, from the top, left, and right.
const double _textInset = 6;

/// The height of the fade behind a name on a text page, whose top part veils
/// the last lines above the name.
const double _textFadeHeight = 52;

/// The part of a text page that its fade leaves clear in a small box.
const double _textClearTop = 48;

/// The space above the name over a picture, whose fade starts above the text.
const double _overlayNameTop = 10;

/// The space around the loading bar, from the left, right, and bottom.
const double _barInset = 10;

/// The widths of the three rows that stand in for a loading text's lines.
const List<StratumTextSkeletonLength> _skeletonRows = [
  StratumTextSkeletonLength.twoFifths,
  StratumTextSkeletonLength.half,
  StratumTextSkeletonLength.oneFifth,
];

/// How far the picture of a preview has loaded.
enum MediaPreviewPhase { decoding, previewing, shown, failed }

/// The drawn layers of one preview, from its surface to its name.
///
/// Not exported: the media preview draws it.
class MediaPreviewSurface extends StatelessWidget {
  const new({
    super.key,
    required this.look,
    required this.item,
    required this.tag,
    required this.ground,
    this.text,
    this.fileName,
    this.pointer,
    this.forcedState = FullWidgetState.normal,
    this.showsTint = false,
    this.isLoading = false,
    this.isDecoding = false,
    this.isFailed = false,
    this.isOverDrawnPicture = false,
    this.fraction,
    this.cannotPreviewLabel = '',
    this.onPhase,
  });

  /// Which layers to draw.
  final MediaPreviewLook look;

  /// The item whose picture or file the layers show.
  final MediaViewerItem item;

  /// The tag the viewer enlarges the drawn layers from.
  final Object tag;

  /// What the control over the preview reads its picture through.
  final MediaGroundPictureLink ground;

  /// The first lines of a text file, for the text look.
  final String? text;

  /// The cleaned name to show at the bottom; null shows none.
  final String? fileName;

  /// The pointer's hover and press, which the tint follows; null follows none.
  final ValueListenable<Set<WidgetState>>? pointer;

  /// The hovered or pressed state the app forces.
  final FullWidgetState forcedState;

  /// Whether a hover or a press draws a tint.
  final bool showsTint;

  /// Whether the app works on the file: the bar shows.
  final bool isLoading;

  /// Whether the picture has not arrived yet.
  final bool isDecoding;

  /// Whether the picture cannot be shown and the app is not working on it.
  final bool isFailed;

  /// Whether a picture or its blurred preview is drawn below, so the bar takes
  /// its on-picture colors and the blur has something to blur.
  final bool isOverDrawnPicture;

  /// The share of the bar to fill; null moves it with no end.
  final double? fraction;

  /// The text of the failed look.
  final String cannotPreviewLabel;

  /// Takes each phase the picture reaches, after the frame that reached it.
  final ValueChanged<MediaPreviewPhase>? onPhase;

  bool get _isBusy => isLoading || isDecoding;

  bool get _isOverPicture =>
      look == MediaPreviewLook.image || look == MediaPreviewLook.video;

  bool get _isOnPage =>
      look == MediaPreviewLook.file || look == MediaPreviewLook.text;

  /// Whether an audio name takes a file name's colors and strip. No picture
  /// lies under it, so white on black reads poorly in a light theme under
  /// high contrast.
  bool _isLightAudio(BuildContext context, StratumTheme theme) =>
      look == MediaPreviewLook.audio &&
      theme.themeMode == ThemeMode.light &&
      StratumThemeApplication.isHighContrast(context);

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final tint = _tint(context, theme);
    final name = fileName;
    final radius = ClippedMediaScope.isOn(context)
        ? BorderRadius.zero
        : BorderRadius.circular(theme.radius.md);
    final surface = theme.color.background.defaults.surfaceLight;
    final showsName = name != null && !_isBusy && !isFailed;
    final content = _content(context, theme, radius);
    return StackLayout(
      style: WidgetStyle(
        // The picture part paints a see-through surface alone, or it adds up.
        backgroundColor: _isOverPicture && surface.a < 1 ? null : surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
      ),
      fit: StackFit.expand,
      children: [
        if (!_isOverPicture) tint,
        if (_isOverPicture)
          _picturePart(
            context,
            theme,
            surface: surface,
            name: showsName ? name : null,
            content: content,
          )
        else
          content,
        if (_isOverPicture) tint,
        if (isFailed) _failedLook(context, theme, name),
        if (showsName) _nameLayer(context, theme, name),
        if (isLoading && look == MediaPreviewLook.text) _skeletonLines(theme),
        if (isLoading)
          Positioned(
            left: _barInset,
            right: _barInset,
            bottom: _barInset,
            child: MediaPreviewBar(
              fraction: fraction,
              themeMode: isOverDrawnPicture ? ThemeMode.dark : null,
            ),
          ),
      ],
    );
  }

  /// What the remove button reads: [content] and the fade behind [name], which
  /// reaches the button in a small box. The tint stays out, or a hover would
  /// drop the reading.
  ///
  /// Around the shared element, whose flight builds its child a second time.
  Widget _picturePart(
    BuildContext context,
    StratumTheme theme, {
    required Color surface,
    required String? name,
    required Widget content,
  }) => MediaGroundPicture(
    link: ground,
    child: StackLayout(
      style: WidgetStyle(backgroundColor: surface),
      fit: StackFit.expand,
      children: [
        content,
        if (name != null) _pictureFade(context, theme, name),
        // The bar can reach the button too, and each step would drop a reading.
        if (isLoading) const MediaGroundHold(),
      ],
    ),
  );

  /// The hover or press overlay, which eases in and out.
  Widget _tint(BuildContext context, StratumTheme theme) {
    final fast = theme.animation.fast;
    final duration = context.reducesMotion
        ? Duration.zero
        : fast.duration ?? Duration.zero;
    return ListenableBuilder(
      listenable: Listenable.merge([pointer]),
      builder: (_, _) => TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: _tintColor(theme)),
        duration: duration,
        curve: curveOf(fast),
        builder: (_, color, _) =>
            ColoredBox(color: color ?? Colors.transparent),
      ),
    );
  }

  Color _tintColor(StratumTheme theme) {
    final state = theme.color.state;
    bool shows(FullWidgetState forced, WidgetState tracked) =>
        showsTint &&
        (forcedState == forced || (pointer?.value.contains(tracked) ?? false));
    if (shows(FullWidgetState.pressed, WidgetState.pressed)) return state.press;
    if (shows(FullWidgetState.hovered, WidgetState.hovered)) return state.hover;
    return state.hover.withValues(alpha: 0);
  }

  /// The layers of the item. The viewer enlarges from a picture or a file mark,
  /// which its page draws too; the mark is wrapped at its own size, which keeps
  /// the scale of its flight true.
  Widget _content(
    BuildContext context,
    StratumTheme theme,
    BorderRadius radius,
  ) {
    // A source smaller than the box has no rounded corner to start from.
    Widget enlarging(Widget child, {BorderRadius? corners}) => SharedElement(
      tag: tag,
      child: SharedElementLook(
        borderRadius: corners ?? radius,
        fit: BoxFit.cover,
        showsPicture: item.picture != null,
        child: child,
      ),
    );
    final file = item.file;
    return switch (look) {
      MediaPreviewLook.image => enlarging(_picture(context, theme)),
      MediaPreviewLook.video => enlarging(
        StackLayout(
          fit: StackFit.expand,
          children: [
            _picture(context, theme),
            if (!isFailed)
              // The glyph blurs with the picture under it.
              ImageFiltered(
                enabled: _isBusy && isOverDrawnPicture,
                imageFilter: theme.blur.level4
                    .copyWith(tileMode: TileMode.decal)
                    .blur,
                child: _glyph(
                  PhosphorIconsFill.play,
                  _isBusy
                      ? theme.color.icon.defaults.tertiary
                      : theme.color.icon.defaults.primaryOnColor,
                ),
              ),
          ],
        ),
      ),
      MediaPreviewLook.audio => _glyph(
        PhosphorIconsFill.musicNotesSimple,
        theme.color.icon.defaults.tertiary,
      ),
      MediaPreviewLook.text =>
        isLoading
            ? const SizedBox.shrink()
            : _textLines(context, theme, text ?? ''),
      MediaPreviewLook.file =>
        file == null
            ? const SizedBox.shrink()
            : Center(
                child: enlarging(_fileMark(file), corners: BorderRadius.zero),
              ),
    };
  }

  /// The item's picture, which blurs while busy.
  Widget _picture(BuildContext context, StratumTheme theme) {
    final picture = item.picture;
    if (picture == null) return const SizedBox.shrink();
    return CoverPicture(
      // A new item must not keep the picture of the one before.
      key: ValueKey<ImageProvider>(picture),
      image: mediaViewerGuardedImage(context, picture),
      fadeDuration: loadingFillDuration(context, theme.animation),
      fadeCurve: curveOf(theme.animation.normal),
      // A picture fades in, and is asked whether to, only over a placeholder.
      placeholderBuilder: (_) => MediaGroundHold(
        child: _reporting(
          MediaPreviewPhase.decoding,
          _decodingLook(context, theme),
        ),
      ),
      // A flight's crossfade into the picture is the only fade at the
      // hand-off, so the picture a flight carries shows at once.
      skipsFirstFade: SharedElementLook.isCarriedAt,
      pictureBuilder: (_, picture) => _reporting(
        MediaPreviewPhase.shown,
        SharedElementLoadReport(
          load: SharedElementLoad.loaded,
          child: EdgeMirroredBlur(
            filter: theme.blur.level4,
            enabled: isLoading,
            child: picture,
          ),
        ),
      ),
      errorBuilder: (_, _, _) => MediaGroundHold(
        child: _reporting(
          MediaPreviewPhase.failed,
          const SharedElementLoadReport(
            load: SharedElementLoad.failed,
            child: SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  Widget _reporting(MediaPreviewPhase phase, Widget child) =>
      _PhaseReport(phase: phase, onPhase: onPhase, child: child);

  /// The item's small preview picture, else the shimmer.
  Widget _decodingLook(BuildContext context, StratumTheme theme) {
    const shimmer = SkeletonShape(radius: 0);
    final preview = item.preview;
    if (preview == null) return shimmer;
    return CoverPicture(
      // A new preview must not keep the one before.
      key: ValueKey<ImageProvider>(preview),
      image: mediaViewerGuardedImage(context, preview),
      placeholderBuilder: (_) => shimmer,
      errorBuilder: (_, _, _) => shimmer,
      pictureBuilder: (_, picture) => _reporting(
        MediaPreviewPhase.previewing,
        EdgeMirroredBlur(filter: theme.blur.level4, child: picture),
      ),
    );
  }

  /// Three rows above the bar, their text scale held to what fits there.
  Widget _skeletonLines(StratumTheme theme) {
    final gap = theme.space.xs4;
    final barHeight = StratumProgressBarMetrics.of(WidgetSize.small).thickness;
    final rowHeight = StratumTextSkeletonMetrics.of(FontSize.s12).rowHeight;
    return Positioned(
      left: _textInset,
      top: _textInset,
      right: _textInset,
      bottom: _barInset + barHeight + gap,
      child: LayoutBuilder(
        builder: (context, constraints) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: math.max(
            0,
            (constraints.maxHeight - gap * (_skeletonRows.length - 1)) /
                (rowHeight * _skeletonRows.length),
          ),
          child: ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            gap: gap,
            children: [
              for (final length in _skeletonRows)
                StratumTextSkeleton(fontSize: FontSize.s12, length: length),
            ],
          ),
        ),
      ),
    );
  }

  /// The cannot-preview text, else the broken-picture glyph where the whole
  /// text has no room, and the name under it on a page's strip. A box too
  /// small for both draws the glyph alone.
  Widget _failedLook(BuildContext context, StratumTheme theme, String? name) {
    final labelStyle = StratumTextStyle.body.s14.medium.colorTertiary.build(
      context,
    );
    final nameStyle = StratumTextStyle.body.s12.medium.colorSecondary.build(
      context,
    );
    // Filled, so that the LayoutBuilder never answers an intrinsic size query.
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, box) => _failedLayers(
          context,
          theme,
          labelStyle,
          nameStyle,
          name != null &&
                  _leavesGlyphRoom(context, name, nameStyle, box.biggest)
              ? name
              : null,
        ),
      ),
    );
  }

  /// The space around the name. The fade over a text page has its own height,
  /// so the name needs none above it.
  EdgeInsets _namePadding(StratumTheme theme, {double top = 0}) {
    final side = theme.space.xs3;
    return EdgeInsets.fromLTRB(side, top, side, side);
  }

  /// The height the name takes at the bottom of a text page, 0 with no name.
  double _nameSpace(BuildContext context, StratumTheme theme) {
    final name = fileName;
    if (name == null) return 0;
    return chartTextHeight(
          context,
          text: name,
          style: _nameStyle(context, theme),
          maxWidth: double.infinity,
          maxLines: 1,
        ) +
        _namePadding(theme).vertical;
  }

  /// Whether [name] leaves the glyph its smallest side above it in [box].
  bool _leavesGlyphRoom(
    BuildContext context,
    String name,
    TextStyle style,
    Size box,
  ) {
    final nameHeight =
        chartTextHeight(
          context,
          text: name,
          style: style,
          maxWidth: double.infinity,
          maxLines: 1,
        ) +
        _namePadding(StratumTheme.of(context), top: _overlayNameTop).vertical;
    return box.height - nameHeight >= math.min(_minGlyphSize, box.shortestSide);
  }

  Widget _failedLayers(
    BuildContext context,
    StratumTheme theme,
    TextStyle labelStyle,
    TextStyle nameStyle,
    String? name,
  ) {
    return CustomMultiChildLayout(
      delegate: _FailedLookDelegate(),
      children: [
        LayoutId(
          id: _FailedPart.label,
          child: OwnTextLines(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (_fitsWhole(context, labelStyle, constraints.biggest)) {
                  return Text(
                    cannotPreviewLabel,
                    textAlign: TextAlign.center,
                    style: labelStyle,
                  );
                }
                return Icon(
                  PhosphorIconsFill.image,
                  size: math.min(_glyphSize, constraints.biggest.shortestSide),
                  color: theme.color.icon.defaults.tertiary,
                );
              },
            ),
          ),
        ),
        if (name != null)
          LayoutId(
            id: _FailedPart.name,
            child: _pageStrip(
              theme,
              child: MiddleEllipsisText(name, style: nameStyle),
            ),
          ),
      ],
    );
  }

  /// Whether [room] holds the cannot-preview text with no word broken.
  bool _fitsWhole(BuildContext context, TextStyle style, Size room) {
    // Read unwrapped: a layout narrower than a word reports its pieces.
    final painter = TextPainter(
      text: TextSpan(
        text: cannotPreviewLabel,
        style: chartDrawnStyle(context, style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final longestWord = painter.minIntrinsicWidth;
    painter.dispose();
    return longestWord <= room.width &&
        chartTextHeight(
              context,
              text: cannotPreviewLabel,
              style: style,
              maxWidth: room.width,
            ) <=
            room.height;
  }

  /// How many whole lines of [style] a box [height] tall holds.
  int _linesThatFit(
    BuildContext context,
    TextStyle style,
    TextDirection direction,
    double height,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: style),
      textDirection: direction,
      textScaler: MediaQuery.textScalerOf(context),
    );
    final lineHeight = painter.preferredLineHeight;
    painter.dispose();
    return height ~/ lineHeight;
  }

  Widget _glyph(IconData icon, Color color) => Center(
    child: Icon(icon, size: _glyphSize, color: color),
  );

  Widget _fileMark(MediaViewerFile file) => MediaQuery.withNoTextScaling(
    child: FileMark(
      format: fileFormatOf(file.name),
      kind: mediaViewerMarkKindOf(file),
    ),
  );

  /// As many whole lines of the text as fit above the name, the first one bold.
  Widget _textLines(BuildContext context, StratumTheme theme, String content) {
    final style = StratumTextStyle.body.s12.medium.colorPrimary.build(context);
    final firstEnd = content.indexOf('\n');
    final split = firstEnd < 0 ? content.length : firstEnd;
    final direction =
        MediaViewerTextPage.directionOf(content) ?? Directionality.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _textInset,
        _textInset,
        _textInset,
        _nameSpace(context, theme),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final lines = _linesThatFit(
            context,
            style,
            direction,
            constraints.maxHeight,
          );
          if (lines < 1) return const SizedBox.shrink();
          return Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: content.substring(0, split),
                  style: StratumTextStyle.body.s12.bold.colorPrimary.build(
                    context,
                  ),
                ),
                TextSpan(text: content.substring(split)),
              ],
            ),
            style: style,
            maxLines: lines,
            overflow: TextOverflow.clip,
            textDirection: direction,
          );
        },
      ),
    );
  }

  TextStyle _nameStyle(BuildContext context, StratumTheme theme) {
    final style = StratumTextStyle.body.s12.medium;
    final isDark = _isOnPage || _isLightAudio(context, theme);
    return (isDark ? style.colorSecondary : style.colorPrimaryOnColor).build(
      context,
    );
  }

  /// The fade behind [name] over a picture, as tall as the name on it.
  Widget _pictureFade(BuildContext context, StratumTheme theme, String name) =>
      _overlayFade(
        theme,
        child: SizedBox(
          height: chartTextHeight(
            context,
            text: name,
            style: _nameStyle(context, theme),
            maxWidth: double.infinity,
            maxLines: 1,
          ),
        ),
      );

  Widget _overlayFade(StratumTheme theme, {required Widget child}) {
    final black = theme.transparent.black;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: _fade(
        colors: [black.p0, black.p25, black.p50, black.p60],
        padding: _namePadding(theme, top: _overlayNameTop),
        child: child,
      ),
    );
  }

  /// The strip behind a name on the preview's own surface, which it reaches
  /// halfway down. [top] is the space above the name.
  Widget _pageStrip(
    StratumTheme theme, {
    required Widget child,
    double? top,
  }) => _fade(
    colors: [
      // Clear in the surface's own color, so no lighter or darker band shows.
      theme.color.background.defaults.surfaceLight.withValues(alpha: 0),
      theme.color.background.defaults.surfaceLight,
    ],
    stops: const [0, 0.5],
    padding: _namePadding(theme, top: top ?? theme.space.xs3),
    child: child,
  );

  /// The name at the bottom, on its fade where [_picturePart] draws none.
  Widget _nameLayer(BuildContext context, StratumTheme theme, String name) {
    final label = MiddleEllipsisText(name, style: _nameStyle(context, theme));
    if (_isOverPicture) {
      return Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: Padding(
          padding: _namePadding(theme, top: _overlayNameTop),
          child: Center(heightFactor: 1, child: label),
        ),
      );
    }
    if (look == MediaPreviewLook.file || _isLightAudio(context, theme)) {
      return Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: _pageStrip(theme, child: label),
      );
    }
    if (!_isOnPage) return _overlayFade(theme, child: label);
    return Positioned.fill(
      child: LayoutBuilder(
        // Taller for a name that needs it, and shorter in a small box.
        builder: (context, constraints) => Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - _textClearTop).clamp(
                0,
                _textFadeHeight,
              ),
            ),
            child: _pageStrip(theme, top: 0, child: label),
          ),
        ),
      ),
    );
  }

  Widget _fade({
    required List<Color> colors,
    required EdgeInsets padding,
    required Widget child,
    List<double>? stops,
  }) => ContainerLayout(
    style: WidgetStyle(
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ),
      padding: padding,
    ),
    child: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: child,
    ),
  );
}

enum _FailedPart { label, name }

/// Centers the label in the box, or ends it above the name row when the two
/// would meet.
class _FailedLookDelegate extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    var nameHeight = 0.0;
    if (hasChild(_FailedPart.name)) {
      final name = layoutChild(
        _FailedPart.name,
        BoxConstraints.tightFor(width: size.width),
      );
      nameHeight = name.height;
      positionChild(_FailedPart.name, Offset(0, size.height - nameHeight));
    }
    final room = math.max(0.0, size.height - nameHeight);
    final label = layoutChild(
      _FailedPart.label,
      BoxConstraints(maxWidth: size.width, maxHeight: room),
    );
    final centered = (size.height - label.height) / 2;
    positionChild(
      _FailedPart.label,
      Offset(
        (size.width - label.width) / 2,
        math.max(0, math.min(centered, room - label.height)),
      ),
    );
  }

  @override
  bool shouldRelayout(_FailedLookDelegate oldDelegate) => false;
}

/// Tells [onPhase] that the picture reached [phase], after the frame.
class _PhaseReport extends StatefulWidget {
  const new({required this.phase, required this.onPhase, required this.child});

  final MediaPreviewPhase phase;
  final ValueChanged<MediaPreviewPhase>? onPhase;
  final Widget child;

  @override
  State<_PhaseReport> createState() => _PhaseReportState();
}

class _PhaseReportState extends State<_PhaseReport> {
  @override
  void initState() {
    super.initState();
    _report();
  }

  @override
  void didUpdateWidget(_PhaseReport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phase != widget.phase) _report();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  void _report() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    // A flight builds these layers a second time outside the preview, and that
    // copy's load says nothing about the preview's own picture.
    if (context.findAncestorWidgetOfExactType<MediaPreviewSurface>() == null) {
      return;
    }
    widget.onPhase?.call(widget.phase);
  });
}
