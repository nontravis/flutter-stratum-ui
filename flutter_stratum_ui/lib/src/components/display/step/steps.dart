import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_steps_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/step/step.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lays [StratumStep]s out along one axis, a mark for each and a connector
/// between neighboring marks.
///
/// Also called: Stepper, Progress steps.
///
/// [Axis.horizontal] puts the steps side by side in columns of equal width,
/// the mark of each above its title, and fills the width it is given; each
/// column needs at least the mark's side, and the connector takes the rest.
/// [Axis.vertical] stacks the steps with the connector running down the mark
/// column. Both axes need a bounded width, so neither can sit in a horizontal
/// scroll view or directly in a row child. A connector joins two marks only:
/// the last step has none after it.
///
/// A screen reader reads the steps as a list and each step as one item, such
/// as "Step 2 of 4, Shipping, current"; a step with `onPressed` reads as a
/// button with that label and takes focus, and one without adds no tab stop.
///
/// [customSize] sets the side of every mark; the title text, connector, and
/// gaps take the size step that side picks, as for any custom size, and a
/// bad value reads as unset. With a [style], only the size steps that draw it
/// compete, so the step is the largest of them whose mark fits [customSize],
/// else the smallest. It sets no width: an app-wide width still applies.
///
/// Switching [axis] changes nothing else: the same [steps] draw on either
/// axis.
///
/// ## Use when
///
/// - Showing where the user is in a short, ordered flow, such as a checkout
///
/// ## Don't use when
///
/// - The flow has no fixed order; use tabs or a list instead
class StratumSteps extends StratumStatelessWidget {
  const new({
    super.key,
    this.axis = Axis.horizontal,
    this.colored = true,
    required this.steps,
    this.style,
    super.size,
    this.customSize,
    this.customStyle,
  }) : super(customHeight: customSize);

  /// The direction the steps run.
  final Axis axis;

  /// The side in logical px of every mark; null draws the step's side.
  final double? customSize;

  /// What each mark shows; null draws the first style the size draws.
  ///
  /// Figma draws number or icon at the large size, icon or dot at the medium
  /// size, and dot or icon at the small size. Any other pair stops a debug
  /// build, and a release build draws the size's first style instead.
  final StratumStepStyle? style;

  /// Whether the marks and connectors take the brand look; false draws the
  /// neutral look, black marks, and keeps every status glyph.
  final bool colored;

  /// The steps, in order.
  final List<StratumStep> steps;

  /// The list's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  /// The size steps Figma draws, smallest first.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  @override
  Widget build(BuildContext context) {
    final given = style;
    final drawing = given == null
        ? _steps
        : [
            for (final step in _steps)
              if (StratumStepsMetrics.stylesOf(step).contains(given)) step,
          ];
    final fit = resolveBoxSize(
      context,
      boxOf: (step) =>
          StratumStepsMetrics.of(step, resolveStepStyle(step, style)).markSide,
      steps: drawing,
      square: true,
    );
    final size = fit.step;
    assert(
      style == null || StratumStepsMetrics.stylesOf(size).contains(style),
      'No $size step draws the $style style.',
    );
    final resolved = resolveStepStyle(size, style);
    final isHorizontal = axis == Axis.horizontal;
    final scoped = [
      for (var i = 0; i < steps.length; i++)
        StepsScope(
          axis: axis,
          size: size,
          style: resolved,
          markSide: fit.height,
          colored: colored,
          index: i,
          count: steps.length,
          child: steps[i],
        ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      child: isHorizontal
          ? RowLayout(
              style: resolveStyle(
                context,
                const WidgetStyle(width: double.infinity),
                customStyle,
              ),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final step in scoped) Expanded(child: step)],
            )
          : ColumnLayout(
              style: resolveStyle(context, const WidgetStyle(), customStyle),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: scoped,
            ),
    );
  }
}
