import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/animations/screen_transition.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_look.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_look.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side of the play and music glyphs in logical px.
const double _glyphSize = 32;

/// The space around a text file's first lines, from the top, left, and right.
const double _textInset = 6;

/// How far from the top the fade behind a name on a page starts.
const double _pageFadeTop = 48;

/// The name's space over a picture, whose fade starts above the text.
const EdgeInsets _overlayNamePadding = EdgeInsets.fromLTRB(6, 10, 6, 4);

/// The name's space over a file or text page, whose fade has its own height.
const EdgeInsets _pageNamePadding = EdgeInsets.fromLTRB(6, 0, 6, 4);

/// The drawn layers of one preview, from its surface to its name.
///
/// Not exported: the media preview draws it.
class MediaPreviewSurface extends StatelessWidget {
  const new({
    super.key,
    required this.look,
    required this.item,
    required this.tag,
    this.text,
    this.fileName,
    this.isHovered = false,
    this.isPressed = false,
  });

  /// Which layers to draw.
  final MediaPreviewLook look;

  /// The item whose picture or file the layers show.
  final MediaViewerItem item;

  /// The tag the viewer enlarges the drawn layers from.
  final Object tag;

  /// The first lines of a text file, for the text look.
  final String? text;

  /// The cleaned name to show at the bottom; null shows none.
  final String? fileName;

  /// Whether the pointer rests over the preview.
  final bool isHovered;

  /// Whether the pointer presses the preview.
  final bool isPressed;

  bool get _isOverPicture =>
      look == MediaPreviewLook.image || look == MediaPreviewLook.video;

  bool get _isOnPage =>
      look == MediaPreviewLook.file || look == MediaPreviewLook.text;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final tint = _tint(context, theme);
    final name = fileName;
    final radius = BorderRadius.circular(theme.radius.md);
    return StackLayout(
      style: WidgetStyle(
        backgroundColor: theme.color.background.defaults.surfaceLight,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
      ),
      fit: StackFit.expand,
      children: [
        if (!_isOverPicture) tint,
        _content(context, theme, radius),
        if (_isOverPicture) tint,
        if (name != null) _nameLayer(context, theme, name),
      ],
    );
  }

  /// The hover or press overlay, which eases in and out.
  Widget _tint(BuildContext context, StratumTheme theme) {
    final state = theme.color.state;
    final color = isPressed
        ? state.press
        : isHovered
        ? state.hover
        : state.hover.withValues(alpha: 0);
    final fast = theme.animation.fast;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: context.reducesMotion
          ? Duration.zero
          : fast.duration ?? Duration.zero,
      curve: curveOf(fast),
      builder: (_, color, _) => ColoredBox(color: color ?? Colors.transparent),
    );
  }

  /// The layers the viewer enlarges from. A mark or a glyph is wrapped at its
  /// own size, which keeps the scale of its flight true.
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
            _glyph(
              PhosphorIconsFill.play,
              theme.color.icon.defaults.primaryOnColor,
            ),
          ],
        ),
      ),
      MediaPreviewLook.audio => Center(
        child: enlarging(
          Icon(
            PhosphorIconsFill.musicNotesSimple,
            size: _glyphSize,
            color: theme.color.icon.defaults.tertiary,
          ),
          corners: BorderRadius.zero,
        ),
      ),
      // The viewer flies its own mark for a text file, at full opacity, so it
      // grows from a point. The lines stay, since a flight would crop them.
      // An empty source counts as off screen, so this one is 1 px.
      MediaPreviewLook.text => StackLayout(
        fit: StackFit.expand,
        children: [
          _textLines(context, text ?? ''),
          Center(
            child: enlarging(
              const SizedBox.square(dimension: 1),
              corners: BorderRadius.zero,
            ),
          ),
        ],
      ),
      MediaPreviewLook.file =>
        file == null
            ? const SizedBox.shrink()
            : Center(
                child: enlarging(
                  _fileMark(theme, file),
                  corners: BorderRadius.zero,
                ),
              ),
    };
  }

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
      placeholderBuilder: (_) => const SizedBox.shrink(),
      // A flight's crossfade into the picture is the only fade at the
      // hand-off, so the picture a flight carries shows at once.
      skipsFirstFade: SharedElementLook.isCarriedAt,
      pictureBuilder: (_, picture) => SharedElementLoadReport(
        load: SharedElementLoad.loaded,
        child: picture,
      ),
      errorBuilder: (_, _, _) => const SharedElementLoadReport(
        load: SharedElementLoad.failed,
        child: SizedBox.shrink(),
      ),
    );
  }

  Widget _glyph(IconData icon, Color color) => Center(
    child: Icon(icon, size: _glyphSize, color: color),
  );

  /// The mark's tile is white in every theme, so it takes the light theme's
  /// inks.
  Widget _fileMark(StratumTheme theme, MediaViewerFile file) => givenSubtree(
    windowSize: null,
    themeMode: ThemeMode.light,
    child: MediaQuery.withNoTextScaling(
      child: FileMark(
        format: fileFormatOf(file.name),
        kind: mediaViewerMarkKindOf(file),
        customStyle: WidgetStyle(backgroundColor: theme.transparent.white.p100),
      ),
    ),
  );

  /// As many whole lines of the text as the box holds, the first one bold.
  Widget _textLines(BuildContext context, String content) {
    final style = StratumTextStyle.body.s12.medium.colorPrimary.build(context);
    final firstEnd = content.indexOf('\n');
    final split = firstEnd < 0 ? content.length : firstEnd;
    final direction =
        MediaViewerTextPage.directionOf(content) ?? Directionality.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(_textInset, _textInset, _textInset, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final painter = TextPainter(
            text: TextSpan(text: ' ', style: style),
            textDirection: direction,
            textScaler: MediaQuery.textScalerOf(context),
          );
          final lineHeight = painter.preferredLineHeight;
          painter.dispose();
          final lines = constraints.maxHeight ~/ lineHeight;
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

  /// The name on its fade, at the bottom.
  Widget _nameLayer(BuildContext context, StratumTheme theme, String name) {
    final style = StratumTextStyle.body.s12.medium;
    final label = MiddleEllipsisText(
      name,
      style: (_isOnPage ? style.colorSecondary : style.colorPrimaryOnColor)
          .build(context),
    );
    if (!_isOnPage) {
      final black = theme.transparent.black;
      return Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: _fade(
          colors: [black.p0, black.p25, black.p50, black.p60],
          padding: _overlayNamePadding,
          child: label,
        ),
      );
    }
    final page = theme.color.transparent;
    return Positioned.fill(
      child: LayoutBuilder(
        // At least from the fade's top, and taller for a name that needs it.
        builder: (context, constraints) => Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, constraints.maxHeight - _pageFadeTop),
            ),
            child: _fade(
              colors: [page.p0, page.p100],
              padding: _pageNamePadding,
              child: label,
            ),
          ),
        ),
      ),
    );
  }

  Widget _fade({
    required List<Color> colors,
    required EdgeInsets padding,
    required Widget child,
  }) => ContainerLayout(
    style: WidgetStyle(
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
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
