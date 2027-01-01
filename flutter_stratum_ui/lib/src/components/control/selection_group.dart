import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionHelperGap, SelectionRowDefaults;
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The layout every group of selection rows shares: a label, helper, and
/// error block over a column of [children], where a run of tiles lies side by
/// side and wraps to the next line when a line is full.
///
/// It hands [style] and [size] to each child row that leaves its own unset,
/// and names the whole group for a screen reader by [groupLabel]. Whether the
/// rows are disabled is the caller's: a disabled ancestor reaches every row
/// with no per-row code.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class SelectionGroup extends StatelessWidget {
  const new({
    super.key,
    required this.groupLabel,
    this.groupHelperText,
    this.groupErrorText,
    this.helperGap = SelectionHelperGap.none,
    required this.children,
    required this.isTile,
    this.ownsNode = true,
    this.style,
    this.size,
  });

  /// The question or field name the rows answer, read as the group's name.
  final String groupLabel;

  /// The hint under [groupLabel]; null shows no line.
  final String? groupHelperText;

  /// The error of the group as a whole, under the hint and above the rows;
  /// null shows no line. The rows keep their own look.
  final String? groupErrorText;

  /// The space between [groupLabel] and the helper.
  final SelectionHelperGap helperGap;

  /// The look a row that sets none takes; null leaves each row at the outline
  /// look. It reaches the rows only: the group's own texts draw the same in
  /// both looks.
  final StratumFieldStyle? style;

  /// The size of the group's texts and of a row that sets none; null takes the
  /// theme's default size.
  final WidgetSize? size;

  /// Whether the name and hint sit on a semantics node of their own; false
  /// puts them on the nearest node above, such as the role node of a radio
  /// group.
  final bool ownsNode;

  /// The rows, top to bottom.
  final List<Widget> children;

  /// Whether a child is a tile of this group's family. A run of consecutive
  /// tiles shares one wrapping line set, and every other child keeps the
  /// column; a tile inside another widget is not found and takes a line of its
  /// own.
  final bool Function(Widget child) isTile;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final size = this.size ?? theme.defaultWidgetSize;
    return Semantics(
      container: ownsNode,
      label: groupLabel,
      hint: _hint,
      child: SelectionRowDefaults(
        style: style ?? StratumFieldStyle.outline,
        size: size,
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: _gapOf(theme, size),
          children: [
            _header(context, theme, size),
            ..._laidOut(_gapOf(theme, size)),
          ],
        ),
      ),
    );
  }

  /// [children] in order, each run of consecutive tiles in one wrapping layout
  /// with [gap] between tiles and between lines.
  List<Widget> _laidOut(double gap) {
    final laidOut = <Widget>[];
    var run = <Widget>[];
    void endRun() {
      if (run.isEmpty) return;
      laidOut.add(WrapLayout(gap: gap, runGap: gap, children: run));
      run = [];
    }

    for (final child in children) {
      if (isTile(child)) {
        run.add(child);
      } else {
        endRun();
        laidOut.add(child);
      }
    }
    endRun();
    return laidOut;
  }

  /// The helper then the error, as the hint a screen reader reads after the
  /// group's name; null with neither.
  String? get _hint {
    final lines = [groupHelperText, groupErrorText].nonNulls;
    return lines.isEmpty ? null : lines.join('\n');
  }

  /// The space between the rows, and between the header and the first row.
  double _gapOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.sm,
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => theme.space.xs2,
  };

  /// The group label's text recipe at [size], semi-bold.
  StratumTextStyle _labelRecipe(WidgetSize size) => (switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => StratumTextStyle.body.s12,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => StratumTextStyle.body.s14,
  }).weight(FontWeight.w600).colorPrimary;

  /// The label, helper, and error, out of the semantics tree: the group's node
  /// reads the label as its name and the helper and error as its hint.
  Widget _header(BuildContext context, StratumTheme theme, WidgetSize size) {
    final helper = groupHelperText;
    final error = groupErrorText;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: theme.space.xs5,
      children: [
        ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: helperGap.of(theme, size),
          children: [
            ExcludeSemantics(
              child: Text(groupLabel, style: _labelRecipe(size).build(context)),
            ),
            if (helper != null)
              OwnTextLines(
                child: ExcludeSemantics(
                  child: Text(
                    helper,
                    style: StratumTextStyle.body.s12.colorSecondary.build(
                      context,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (error != null) OwnTextLines(child: _error(context, theme, error)),
      ],
    );
  }

  /// The error line: a warning glyph beside the text, never color alone.
  Widget _error(BuildContext context, StratumTheme theme, String error) {
    final style = StratumTextStyle.body.s12
        .color(theme.color.text.color.negative)
        .build(context);
    return ExcludeSemantics(
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: theme.space.xs4,
        children: [
          Text('⚠', style: style),
          Flexible(child: Text(error, style: style)),
        ],
      ),
    );
  }
}
