import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

/// What one drawn size gives whatever the style.
class _Step {
  const new(
    this.size,
    this.height,
    this.label,
    this.helperEnd,
    this.content,
    this.icon,
    this.pad,
    this.caretFrame,
    this.labelGap,
    this.spinner,
    this.panelSide,
  );

  final WidgetSize size;
  final double height;
  final FontSize label;
  final FontSize helperEnd;
  final FontSize content;
  final double icon;
  final double pad;
  final double caretFrame;
  final double labelGap;
  final double spinner;
  final double panelSide;
}

/// What one style gives at the large, medium, and small steps in turn.
class _Row {
  const new({
    required this.box,
    required this.open,
    required this.textOpen,
    required this.textPanel,
    required this.border,
  });

  final List<double> box;
  final List<double> open;
  final List<double> textOpen;
  final List<double> textPanel;
  final double border;
}

const List<_Step> _steps = [
  _Step(
    WidgetSize.large,
    66,
    FontSize.s16,
    FontSize.s14,
    FontSize.s14,
    24,
    12,
    24,
    2,
    24,
    16,
  ),
  _Step(
    WidgetSize.medium,
    52,
    FontSize.s14,
    FontSize.s14,
    FontSize.s14,
    24,
    6,
    24,
    0,
    24,
    12,
  ),
  _Step(
    WidgetSize.small,
    40,
    FontSize.s12,
    FontSize.s12,
    FontSize.s12,
    16,
    4,
    16,
    0,
    16,
    8,
  ),
];

const Map<StratumAccordionStyle, _Row> _rows = {
  StratumAccordionStyle.simple: _Row(
    box: [0, 0, 0],
    open: [16, 16, 8],
    textOpen: [16, 16, 8],
    textPanel: [0, 0, 0],
    border: 0,
  ),
  StratumAccordionStyle.outline: _Row(
    box: [0, 0, 0],
    open: [0, 0, 0],
    textOpen: [16, 12, 8],
    textPanel: [0, 0, 0],
    border: 1,
  ),
  StratumAccordionStyle.shaded: _Row(
    box: [8, 6, 4],
    open: [8, 6, 4],
    textOpen: [8, 6, 4],
    textPanel: [10, 8, 6],
    border: 1,
  ),
};

void main() {
  group('StratumAccordionMetrics', () {
    for (final MapEntry(key: style, value: row) in _rows.entries) {
      for (final (index, step) in _steps.indexed) {
        test('the ${style.name} ${step.size.name} step gives the drawn header, '
            'insets, border, and text sizes', () {
          final metrics = StratumAccordionMetrics.of(style, step.size);
          expect(metrics.headerHeight, step.height);
          expect(metrics.iconSide, step.icon);
          expect(metrics.caretBox, 16);
          expect(metrics.labelSize, step.label);
          expect(metrics.helperSize, FontSize.s12);
          expect(metrics.helperEndSize, step.helperEnd);
          expect(metrics.contentSize, step.content);
          expect(metrics.boxInset, row.box[index]);
          expect(metrics.expandedBottomInset, row.open[index]);
          expect(metrics.textExpandedBottomInset, row.textOpen[index]);
          expect(metrics.borderWidth, row.border);
          expect(metrics.headerPadding, step.pad);
          expect(
            metrics.headerInset,
            style == StratumAccordionStyle.outline
                ? const [8.0, 6.0, 4.0][index]
                : 0,
          );
          expect(metrics.caretFrame, step.caretFrame);
          expect(metrics.labelHelperGap, step.labelGap);
          expect(metrics.spinnerBox, step.spinner);
          expect(
            metrics.headerGap,
            step.size != WidgetSize.small
                ? 8
                : style == StratumAccordionStyle.simple
                ? 6
                : 4,
          );
          expect(
            metrics.textPanelSide,
            style == StratumAccordionStyle.shaded ? step.panelSide : 0,
          );
          expect(metrics.textBodyEnd, 16);
        });
      }
    }

    test('a size the design does not draw takes the nearest step', () {
      const nearest = {
        WidgetSize.extraTiny: WidgetSize.small,
        WidgetSize.tiny: WidgetSize.small,
        WidgetSize.small: WidgetSize.small,
        WidgetSize.medium: WidgetSize.medium,
        WidgetSize.large: WidgetSize.large,
        WidgetSize.huge: WidgetSize.large,
        WidgetSize.extraHuge: WidgetSize.large,
      };
      for (final MapEntry(key: size, value: step) in nearest.entries) {
        expect(StratumAccordionMetrics.stepOf(size), step);
        expect(
          StratumAccordionMetrics.of(StratumAccordionStyle.simple, size),
          StratumAccordionMetrics.of(StratumAccordionStyle.simple, step),
        );
      }
    });
  });
}
