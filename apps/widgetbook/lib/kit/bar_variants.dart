import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'variants_grid.dart';

/// The width of one bar of a Variants story, in px.
const _barWidth = 280.0;

/// The sizes of the thickness steps a bar's Variants story draws; the Figma
/// steps have no `tiny`, `huge`, or `extraHuge`, so those sizes show their
/// nearest step.
const _barSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// One look of a bar: plain or colored, with an outcome or none.
final class _BarLook {
  const _BarLook(this.name, {required this.colored, this.outcome});

  final String name;
  final bool colored;
  final FeedbackState? outcome;
}

const _barLooks = [
  _BarLook('Plain', colored: false),
  _BarLook('Colored', colored: true),
  _BarLook('Error', colored: false, outcome: FeedbackState.negative),
  _BarLook('Success', colored: false, outcome: FeedbackState.positive),
  _BarLook('Colored error', colored: true, outcome: FeedbackState.negative),
  _BarLook('Colored success', colored: true, outcome: FeedbackState.positive),
];

/// The Variants sections of a bar page: every thickness step, plain then
/// colored, then the error and success outcomes.
///
/// [bar] builds the page's bar at [size], with [colored] and [outcome] set.
List<VariantSection> barVariantSections({
  required Widget Function(
    WidgetSize size,
    bool colored,
    FeedbackState? outcome,
  )
  bar,
}) => [
  for (final look in _barLooks)
    VariantSection(
      title: look.name,
      cells: [
        for (final size in _barSizes)
          VariantCell(
            caption: size.name,
            child: SizedBox(
              width: _barWidth,
              child: bar(size, look.colored, look.outcome),
            ),
          ),
      ],
    ),
];
