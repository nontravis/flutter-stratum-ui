import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_addon.dart';
import 'package:flutter_stratum_ui/src/components/common/model/divider/stratum_divider_caption_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The thickness of the line in logical px.
const double _lineThickness = 1;

/// The extent of a caption's row, or column, across the line in logical px.
const double _captionExtent = 24;

/// Separates content with a thin line across its parent, on either axis.
///
/// Also called: Separator, Rule.
///
/// Draws a 1 px line in the theme's default border color across the full
/// width of its parent for [Axis.horizontal], or down the full height for
/// [Axis.vertical]. A horizontal divider needs a bounded width and a vertical
/// one a bounded height: put a vertical divider in a [Row] of a bounded
/// height, such as one inside an `IntrinsicHeight` or a box with a fixed
/// height.
///
/// A caption [addon] puts text on the line at its place, with the line on the
/// open sides. On a horizontal divider start is the leading side, so
/// right-to-left swaps start and end; on a vertical one start is the top and
/// end the bottom in every text direction.
///
/// A slot [addon] holds the caller's widget at the center between two lines.
/// The divider adds no size of its own, so a child wider than the parent
/// overflows it.
///
/// ## Use when
///
/// - Rows, fields, or groups need a quiet boundary between them
///
/// ## Don't use when
///
/// - The edge between a page's side pane and its content needs a resize
///   handle; use the page layout's side divider instead
///
/// ## Accessibility
///
/// - The line adds no node to the semantics tree, takes no focus, and runs no
///   motion; a caption stays a text node and a slot child keeps its own
///   semantics
class StratumDivider extends StratumStatelessWidget {
  const new({
    super.key,
    this.axis = Axis.horizontal,
    this.addon,
    this.customStyle,
  });

  /// The direction the line runs: horizontal spans the parent's width,
  /// vertical its height.
  final Axis axis;

  /// The caption on the line, or null for the bare line.
  final StratumDividerAddon? addon;

  /// The divider's own style over the theme's, field by field: its
  /// `backgroundColor` colors every line segment, and every other field, such
  /// as size or margin, styles the divider as a whole.
  final WidgetStyle? customStyle;

  /// False: the line is decoration and adds no node to the semantics tree.
  @override
  bool get contributesSemantics => false;

  @override
  Widget build(BuildContext context) {
    final body = _body(context);
    final outer = customStyle?.copyWith(backgroundColor: null);
    if (outer == null || outer == const WidgetStyle()) return body;
    return ContainerLayout(
      style: resolveStyle(context, const WidgetStyle(), outer),
      child: body,
    );
  }

  Widget _body(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final isHorizontal = axis == Axis.horizontal;
    final color = theme.color.border.defaults.normal;
    final addon = this.addon;
    if (addon == null) {
      return _line(
        context,
        color,
        width: isHorizontal ? double.infinity : _lineThickness,
        height: isHorizontal ? _lineThickness : double.infinity,
      );
    }
    return switch (addon) {
      StratumDividerCaption(:final text, :final place) => _captioned(
        context,
        theme,
        color,
        text,
        place,
      ),
      StratumDividerSlot(:final child) => _slotted(
        context,
        theme,
        color,
        child,
      ),
    };
  }

  /// One 1 px line segment, out of the semantics tree, sized by [width] and
  /// [height]: a number, `double.infinity` to fill the parent, or null to
  /// leave the axis to a flexible parent such as an [Expanded].
  Widget _line(
    BuildContext context,
    Color color, {
    double? width,
    double? height,
  }) => ExcludeSemantics(
    child: ContainerLayout(
      style: resolveStyle(
        context,
        WidgetStyle(width: width, height: height, backgroundColor: color),
        WidgetStyle(backgroundColor: customStyle?.backgroundColor),
      ),
    ),
  );

  /// A line segment that fills the open space beside the caption or slot.
  Widget _openLine(BuildContext context, Color color) {
    final isHorizontal = axis == Axis.horizontal;
    return Expanded(
      child: _line(
        context,
        color,
        width: isHorizontal ? null : _lineThickness,
        height: isHorizontal ? _lineThickness : null,
      ),
    );
  }

  /// The space between a line and the caption or slot: the smallest space on
  /// a vertical divider, the small space on a horizontal one.
  double _gapOf(StratumTheme theme) =>
      axis == Axis.vertical ? theme.space.xs4 : theme.space.sm;

  Widget _slotted(
    BuildContext context,
    StratumTheme theme,
    Color color,
    Widget child,
  ) {
    final children = [
      _openLine(context, color),
      child,
      _openLine(context, color),
    ];
    final gap = _gapOf(theme);
    if (axis == Axis.vertical) {
      return ColumnLayout(
        style: const WidgetStyle(height: double.infinity),
        gap: gap,
        children: children,
      );
    }
    return RowLayout(
      style: const WidgetStyle(width: double.infinity),
      gap: gap,
      children: children,
    );
  }

  Widget _captioned(
    BuildContext context,
    StratumTheme theme,
    Color color,
    String text,
    StratumDividerCaptionPlace place,
  ) {
    final label = Text(
      text,
      style: StratumTextStyle.body.s14.colorSecondary.build(context),
    );
    final gap = _gapOf(theme);
    if (axis == Axis.vertical) {
      return ColumnLayout(
        style: const WidgetStyle(height: double.infinity),
        gap: gap,
        children: [
          if (place != StratumDividerCaptionPlace.start)
            _openLine(context, color),
          label,
          if (place != StratumDividerCaptionPlace.end)
            _openLine(context, color),
        ],
      );
    }
    // A table sizes the label column to its text and hands the rest to the
    // lines, so a long label wraps without a LayoutBuilder, which would break
    // intrinsic sizing.
    final hasStartLine = place != StratumDividerCaptionPlace.start;
    final hasEndLine = place != StratumDividerCaptionPlace.end;
    Widget line() =>
        _line(context, color, width: double.infinity, height: _lineThickness);
    final table = Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: {
        if (hasStartLine) 0: const FlexColumnWidth(),
        if (hasStartLine) 1: const _CaptionColumnWidth(),
        if (!hasStartLine) 0: const _CaptionColumnWidth(),
        if (hasEndLine) (hasStartLine ? 2 : 1): const FlexColumnWidth(),
      },
      children: [
        TableRow(
          children: [
            if (hasStartLine) line(),
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: hasStartLine ? gap : 0,
                end: hasEndLine ? gap : 0,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _captionExtent),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  child: label,
                ),
              ),
            ),
            if (hasEndLine) line(),
          ],
        ),
      ],
    );

    // A table announces a table, row, and cell around the caption; read the
    // caption as one text node instead.
    return Semantics(
      label: text,
      textDirection: Directionality.of(context),
      child: ExcludeSemantics(child: table),
    );
  }
}

/// A column as wide as its widest cell wants, shrinkable to nothing, so a
/// caption with a long word wraps by character in a narrow parent instead of
/// overflowing it.
class _CaptionColumnWidth extends IntrinsicColumnWidth {
  const new();

  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      0;
}
