import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_page_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The width of the tile in logical px.
const double fileMarkWidth = 32;

/// The height of the tile in logical px.
const double fileMarkHeight = 40;

/// The side of a kind glyph in logical px.
const double _glyphSize = 20;

/// The size of a format label's text in logical px.
const double _labelSize = 9;

/// The gap between the tile's bottom edge and a label drawn bare on the
/// page, in logical px.
const double _bareLabelInset = 2;

/// Where a kind glyph sits between the tile's top (-1) and bottom (1) edge:
/// a little under the middle, as the design draws it.
const double _glyphLift = 0.3;

/// The share of its color's opacity the plain file glyph keeps.
const double _plainOpacity = 0.5;

/// The mark of one file: a tile with its format's label, else its kind's
/// glyph, else the plain file glyph, drawn in [style]; with [glyphOnly], the
/// kind's glyph alone, with no tile.
///
/// The outline and accent tiles draw in the light theme's colors in either
/// theme, like a sheet of paper; the shaded tile and a bare glyph follow the
/// theme.
///
/// Not exported: the file widgets draw it. The tile keeps one width: a label
/// wider than it, such as at a large text scale, paints past its edges and
/// moves nothing beside it.
class FileMark extends StratumStatelessWidget {
  const new({
    super.key,
    this.format,
    this.kind,
    this.glyphOnly = false,
    this.blank = false,
    this.markWidth = fileMarkWidth,
    this.markHeight = fileMarkHeight,
    this.style = StratumFileStyle.outline,
    this.customStyle,
  });

  /// The format whose label the tile shows; null shows [kind]'s glyph.
  final FileFormat? format;

  /// The kind whose glyph the tile shows when [format] is null; null shows
  /// the plain file glyph.
  final StratumFileKind? kind;

  /// How the tile and its label are colored.
  final StratumFileStyle style;

  /// Whether the mark is the kind's glyph in its own ink, without a tile or
  /// a label; a format shows the glyph of its kind. [style] and
  /// [customStyle] then change nothing.
  final bool glyphOnly;

  /// Whether a tile with no [format] holds nothing, in place of the glyph of
  /// [kind].
  final bool blank;

  /// The tile's width, or the glyph's width when [glyphOnly].
  final double markWidth;

  /// The tile's height, or the glyph's height when [glyphOnly]; the glyph
  /// draws at the shorter of [markWidth] and [markHeight].
  final double markHeight;

  /// The tile's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final isOnPaper = !glyphOnly && style != StratumFileStyle.shaded;
    final theme = StratumTheme.of(
      context,
      themeMode: isOnPaper ? ThemeMode.light : null,
    );
    final format = this.format;
    if (glyphOnly) {
      final shown = format?.kind ?? kind;
      return ExcludeSemantics(
        child: Icon(
          _glyphOf(shown),
          size: math.min(markWidth, markHeight),
          color: _kindInk(theme, shown),
        ),
      );
    }
    final hue = format?.hue ?? _hueOf(kind);
    final isOutline = style == StratumFileStyle.outline;
    final hasPill = format != null && style == StratumFileStyle.shaded;
    final border = theme.color.border.defaults.normal;
    final radius = theme.radius.xs2;
    final cut = markHeight * filePageCutShare;
    final page = ClipPath(
      clipper: FilePageClipper(cut: cut, radius: radius),
      child: ContainerLayout(
        style: resolveStyle(
          context,
          WidgetStyle(
            width: markWidth,
            height: markHeight,
            backgroundColor: _tileColor(theme, hue),
            borderRadius: BorderRadius.circular(radius),
            border: isOutline ? Border.all(color: border) : null,
          ),
          customStyle,
        ),
        child: format == null ? _glyph(theme) : null,
      ),
    );
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            foregroundPainter: isOutline
                ? FileCutEdgePainter(cut: cut, color: border)
                : null,
            child: page,
          ),
          if (format != null)
            Positioned.fill(
              child: _labelLayer(context, theme, format, hasPill: hasPill),
            ),
        ],
      ),
    );
  }

  /// The kind's glyph, low on the page; null for a [blank] page.
  Widget? _glyph(StratumTheme theme) {
    if (blank) return null;
    return Align(
      alignment: const Alignment(0, _glyphLift),
      widthFactor: 1,
      child: Icon(
        _tileGlyphOf(kind),
        size: _glyphSize,
        color: _tileGlyphInk(theme),
      ),
    );
  }

  /// The format's label over the page, low on it, with the soft style's pill
  /// reaching past the start edge. It is not under the page's clip, so a label
  /// wider than the page paints whole.
  Widget _labelLayer(
    BuildContext context,
    StratumTheme theme,
    FileFormat format, {
    required bool hasPill,
  }) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final label = _label(context, theme, format);
    if (!hasPill) {
      return OverflowBox(
        minWidth: 0,
        maxWidth: double.infinity,
        child: Align(
          alignment: Alignment.bottomCenter,
          widthFactor: 1,
          child: Padding(
            padding: const EdgeInsets.only(bottom: _bareLabelInset),
            child: label,
          ),
        ),
      );
    }
    return OverflowBox(
      minWidth: 0,
      maxWidth: double.infinity,
      alignment: AlignmentDirectional.bottomStart,
      child: Align(
        alignment: AlignmentDirectional.bottomStart,
        widthFactor: 1,
        child: Padding(
          padding: const EdgeInsets.only(bottom: filePillInset),
          child: Transform.translate(
            offset: Offset(isRtl ? filePillOverhang : -filePillOverhang, 0),
            child: label,
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, StratumTheme theme, FileFormat format) {
    final text = Text(
      format.name.toUpperCase(),
      style: StratumTextStyle.body
          .size(_labelSize)
          .bold
          .color(_labelColor(theme, format.hue))
          .build(context),
    );
    if (style != StratumFileStyle.shaded) {
      return SizedBox(
        height: fileLabelHeight,
        child: Center(widthFactor: 1, child: text),
      );
    }
    return ContainerLayout(
      style: resolveStyle(
        context,
        WidgetStyle(
          height: fileLabelHeight,
          padding: EdgeInsets.symmetric(horizontal: theme.space.xs3),
          backgroundColor: _chipColor(theme, format),
          borderRadius: BorderRadius.circular(theme.radius.xs2),
        ),
        null,
      ),
      child: Center(widthFactor: 1, child: text),
    );
  }

  /// The tile's fill: the page color for outline, else the soft or strong
  /// shade of [hue].
  Color _tileColor(StratumTheme theme, ColorEnum hue) {
    final background = theme.color.background;
    return switch (style) {
      StratumFileStyle.outline => background.defaults.normal,
      StratumFileStyle.shaded => _mutedOf(theme, hue),
      StratumFileStyle.accent =>
        background.color[hue] ?? background.defaults.normal,
    };
  }

  /// The solid chip behind a shaded label: the label color of the outline
  /// style, except gray, which takes the inverse page color, and video, which
  /// takes the blue text color.
  Color _chipColor(StratumTheme theme, FileFormat format) {
    final text = theme.color.text.color;
    return switch (format.hue) {
      ColorEnum.gray => theme.color.background.defaults.normalInverse,
      ColorEnum.blue when format.kind == StratumFileKind.video => text.blue,
      final hue => _hueText(theme, hue),
    };
  }

  /// The label color: [hue] itself for outline, the inverse text on the chip
  /// for shaded, and text that reads on the tile for accent.
  Color _labelColor(StratumTheme theme, ColorEnum hue) {
    final text = theme.color.text.defaults;
    return switch (style) {
      StratumFileStyle.outline when hue == ColorEnum.gray => text.primary,
      StratumFileStyle.outline => _hueText(theme, hue),
      StratumFileStyle.shaded => text.primaryInverse,
      StratumFileStyle.accent when hue == ColorEnum.amber =>
        theme.transparent.black.p90,
      StratumFileStyle.accent => text.primaryOnColor,
    };
  }

  /// The ink of the kind glyph on the tile: the kind's own ink for outline
  /// and shaded, and the inverse icon color on the solid accent tile.
  Color _tileGlyphInk(StratumTheme theme) => switch (style) {
    StratumFileStyle.accent => theme.color.icon.defaults.primaryInverse,
    _ => _kindInk(theme, kind),
  };

  /// The ink of a bare kind glyph: the hue of its kind, and the soft
  /// secondary icon color for the plain file.
  static Color _kindInk(StratumTheme theme, StratumFileKind? kind) {
    final icon = theme.color.icon;
    return switch (kind) {
      StratumFileKind.bitmap || StratumFileKind.vector => icon.color.warning,
      StratumFileKind.video || StratumFileKind.docs => icon.color.brand,
      StratumFileKind.spreadsheet => icon.color.positive,
      StratumFileKind.music => icon.color.violet,
      StratumFileKind.code => icon.color.teal,
      StratumFileKind.other || null => _faded(icon.defaults.secondary),
    };
  }

  static Color _faded(Color color) =>
      color.withValues(alpha: color.a * _plainOpacity);

  /// The text color of [hue]; blue reads the brand text color.
  static Color _hueText(StratumTheme theme, ColorEnum hue) {
    final text = theme.color.text;
    if (hue == ColorEnum.blue) return text.color.brand;
    return text.color[hue] ?? text.defaults.primary;
  }

  static Color _mutedOf(StratumTheme theme, ColorEnum hue) {
    final muted = theme.color.background.muted;
    return switch (hue) {
      ColorEnum.blue => muted.blue,
      ColorEnum.violet => muted.violet,
      ColorEnum.teal => muted.teal,
      ColorEnum.red => muted.negative,
      ColorEnum.green => muted.positive,
      ColorEnum.amber => muted.warning,
      _ => muted.gray,
    };
  }

  /// The hue of a kind's glyph tile, matching the hue of its formats.
  static ColorEnum _hueOf(StratumFileKind? kind) => switch (kind) {
    StratumFileKind.bitmap || StratumFileKind.vector => ColorEnum.amber,
    StratumFileKind.video => ColorEnum.blue,
    StratumFileKind.docs => ColorEnum.blue,
    StratumFileKind.spreadsheet => ColorEnum.green,
    StratumFileKind.music => ColorEnum.violet,
    StratumFileKind.code => ColorEnum.teal,
    StratumFileKind.other || null => ColorEnum.gray,
  };

  /// The glyph on the large kind tile; a bare glyph and the small tile use
  /// [_glyphOf].
  static IconData _tileGlyphOf(StratumFileKind? kind) => switch (kind) {
    StratumFileKind.bitmap => PhosphorIconsRegular.imageSquare,
    StratumFileKind.vector => PhosphorIconsRegular.bezierCurve,
    StratumFileKind.video => PhosphorIconsRegular.filmStrip,
    StratumFileKind.docs => PhosphorIconsRegular.textAlignLeft,
    StratumFileKind.spreadsheet => PhosphorIconsRegular.table,
    StratumFileKind.music => PhosphorIconsRegular.musicNotes,
    StratumFileKind.code => PhosphorIconsRegular.code,
    StratumFileKind.other => PhosphorIconsRegular.gear,
    null => PhosphorIconsRegular.file,
  };

  static IconData _glyphOf(StratumFileKind? kind) => switch (kind) {
    StratumFileKind.bitmap => PhosphorIconsRegular.fileImage,
    StratumFileKind.vector => PhosphorIconsRegular.fileSvg,
    StratumFileKind.video => PhosphorIconsRegular.fileVideo,
    StratumFileKind.docs => PhosphorIconsRegular.fileText,
    StratumFileKind.spreadsheet => PhosphorIconsRegular.fileCsv,
    StratumFileKind.music => PhosphorIconsRegular.fileAudio,
    StratumFileKind.code => PhosphorIconsRegular.fileCode,
    StratumFileKind.other || null => PhosphorIconsRegular.file,
  };
}
