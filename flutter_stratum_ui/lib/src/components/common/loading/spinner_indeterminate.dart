/// @docImport 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_inset.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows a looping arc for work with no outcome to report; [StratumSpinner]
/// and the planned Button nest it as their waiting mark.
///
/// Also called: Activity Indicator, Loader.
///
/// Spins the Figma arc at the [StratumSpinnerMetrics] side and stroke for its
/// widget size, `medium` when none is passed, inset by the theme's `space.5xs`
/// at every size; [metrics] replaces them for this arc, [customSize] sets
/// another side in logical px, and [StratumSpinnerIndeterminate.fill] takes
/// the shorter side of its parent, square, and asks intrinsic queries for no
/// size. The stroke of both comes from the largest step that fits.
/// Holds a still quarter arc while `context.reducesMotion` is true, and stays
/// out of the semantics tree: the control that holds it reports the busy
/// state.
///
/// ## Use when
///
/// - Building a control that waits inside itself, as the planned Button
///   does while it submits
///
/// ## Don't use when
///
/// - Work needs a waiting mark on a screen, or can end in success or error;
///   use [StratumSpinner] instead
/// - A user action must lock the whole screen until it resolves; use the
///   planned FullLoadingModal instead
///
/// ## Accessibility
///
/// - Hides the arc from screen readers; expose the busy state on the
///   control that holds it, such as "Submitting"
/// - Honors reduced motion by stopping the arc on a still partial arc
///
/// The arc takes the `icon.default.tertiary` token, or `icon.color.brand`
/// when [colored] is true; its colors, stroke cap, and stroke alignment are
/// passed explicitly, so no Material `Theme` or `ProgressIndicatorTheme`
/// above it changes those three; a `ProgressIndicatorTheme.controller`
/// above still drives the spin.
// The fill constructor takes its parent's side, so it has no custom size.
// ignore: stratum_lint/stratum_custom_size_forwarding
class StratumSpinnerIndeterminate extends StratumStatelessWidget {
  const new({
    super.key,
    this.colored = false,
    super.size = WidgetSize.medium,
    this.customSize,
    super.themeMode,
    this.customStyle,
    this.metrics,
  }) : _fills = false,
       super(customWidth: customSize, customHeight: customSize);

  /// The arc that fills the shorter side of its parent, square.
  const new fill({
    super.key,
    this.colored = false,
    super.themeMode,
    this.customStyle,
    this.metrics,
  }) : customSize = null,
       _fills = true;

  /// The side in logical px of both axes; null draws the step.
  final double? customSize;

  /// The side, stroke, and inset this arc draws in place of its step's and
  /// the theme's `space.5xs`; a
  /// [customSize] still sets the box and picks the step, and a filling arc
  /// still takes its parent's side. Null draws the step.
  final StratumSpinnerMetrics? metrics;

  /// True: the arc takes the brand color of the Figma set's colored look.
  final bool colored;

  /// Its foreground color paints the arc in place of the token color.
  final WidgetStyle? customStyle;

  final bool _fills;

  /// The fraction of a full turn the arc shows while motion is reduced: a
  /// quarter turn, a clear partial arc.
  static const double _stillTurn = 0.25;

  /// The steps the spinner's own sizes draw, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.extraTiny,
    WidgetSize.tiny,
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
    WidgetSize.extraHuge,
  ];

  /// False: the arc is decorative and adds no node to the semantics tree.
  @override
  bool get contributesSemantics => false;

  @override
  Widget build(BuildContext context) {
    // The Align loosens a tight parent, which would otherwise stretch the arc
    // off square, and shrinks to the arc when the parent is loose.
    return ExcludeSemantics(
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: _fills
            ? _IntrinsicFreeBox(
                fallbackSide:
                    (metrics ??
                            StratumSpinnerMetrics.of(
                              resolveDefaultSize(context),
                            ))
                        .side,
                child: LayoutBuilder(builder: _fillingArc),
              )
            : _arc(context),
      ),
    );
  }

  /// The arc of [customSize] when set, on the stroke of the largest step
  /// that fits it, else of the widget size's step at that
  /// step's side; [metrics] replaces the step's lengths.
  Widget _arc(BuildContext context) {
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumSpinnerMetrics.of(step).side,
      steps: _steps,
      bounds: customStyle,
      square: true,
    );
    final lengths = metrics ?? StratumSpinnerMetrics.of(fit.step);
    return _arcOfSide(context, lengths, fit.height ?? lengths.side);
  }

  /// The arc at [side], on the stroke of the largest step that fits it.
  Widget _arcAtSide(BuildContext context, double side) {
    final step = _steps.lastWhere(
      (candidate) => StratumSpinnerMetrics.of(candidate).side <= side,
      orElse: () => _steps.first,
    );
    return _arcOfSide(context, metrics ?? StratumSpinnerMetrics.of(step), side);
  }

  /// The arc at the shorter bounded side of [constraints], or on the theme
  /// default step when no axis is bounded.
  Widget _fillingArc(BuildContext context, BoxConstraints constraints) {
    final bounded = [
      constraints.maxWidth,
      constraints.maxHeight,
    ].where((extent) => extent.isFinite);
    if (bounded.isEmpty) return _arc(context);
    return _arcAtSide(context, bounded.reduce(math.min));
  }

  Widget _arcOfSide(
    BuildContext context,
    StratumSpinnerMetrics lengths,
    double side,
  ) {
    final stroke = fittedSpinnerLine(lengths.stroke, side);
    final inset = fittedSpinnerInset(
      inset: lengths.inset,
      design: StratumTheme.of(context, themeMode: themeMode).space.xs5,
      side: side,
      line: stroke,
    );
    final icon = resolveTheme(context).color.icon;
    return SizedBox.square(
      dimension: side,
      child: CircularProgressIndicator(
        // A null value spins on Material's own ticker; a value draws a
        // still arc and runs none.
        value: context.reducesMotion ? _stillTurn : null,
        // ignore: deprecated_member_use, the 2024 look has no other switch until the flag's default flips
        year2023: false,
        // The padding sits outside the constraints: the box stays `side`.
        constraints: BoxConstraints.tightFor(
          width: side - 2 * inset,
          height: side - 2 * inset,
        ),
        padding: EdgeInsets.all(inset),
        strokeWidth: stroke,
        strokeCap: StrokeCap.round,
        strokeAlign: CircularProgressIndicator.strokeAlignInside,
        valueColor: AlwaysStoppedAnimation(
          customStyle?.resolvedIn(context).foregroundColor ??
              (colored ? icon.color.brand : icon.defaults.tertiary),
        ),
        backgroundColor: const Color(0x00000000),
      ),
    );
  }
}

/// Holds the arc that fills its parent: answers every intrinsic and dry
/// layout query itself, since the [LayoutBuilder] inside cannot, with no
/// preferred size and the side the arc would take under the constraints.
class _IntrinsicFreeBox extends SingleChildRenderObjectWidget {
  const new({required this.fallbackSide, super.child});

  /// The side when no axis is bounded.
  final double fallbackSide;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderIntrinsicFreeBox(fallbackSide);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIntrinsicFreeBox renderObject,
  ) => renderObject.fallbackSide = fallbackSide;
}

class _RenderIntrinsicFreeBox extends RenderProxyBox {
  new(this._fallbackSide);

  double _fallbackSide;

  set fallbackSide(double value) {
    if (value == _fallbackSide) return;
    _fallbackSide = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  double computeMinIntrinsicHeight(double width) => 0;

  @override
  double computeMaxIntrinsicHeight(double width) => 0;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final bounded = [
      constraints.maxWidth,
      constraints.maxHeight,
    ].where((extent) => extent.isFinite);
    final side = bounded.isEmpty ? _fallbackSide : bounded.reduce(math.min);
    return constraints.constrain(Size.square(side));
  }
}
