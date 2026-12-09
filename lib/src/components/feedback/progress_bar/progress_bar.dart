/// @docImport 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows how far work got, as a bar that fills to a value from the start
/// side, with an optional label, helper text, and an error or success
/// outcome.
///
/// Also called: Progress Indicator, Linear Progress.
///
/// Fills the Figma bar at the [StratumProgressBarMetrics] thickness for its
/// widget size, to [value] over the theme's motion on `Curves.easeInOutSine`,
/// jumping while `context.reducesMotion` is true. The fill grows from the
/// right in right-to-left text. Sends a screen reader one announcement when
/// it shows, the [label] or else the built-in loading label, and none for a
/// change of [value]. The label shows on screen only when [showLabel] is true.
///
/// A [feedbackState] of positive fills the whole bar in its Figma color;
/// negative keeps the fill at [value] in its Figma color, so a failed upload
/// at 40% reads 40%, and fills the whole bar when there is no value. Either
/// shows a check or warning glyph under the bar, with [successMessage] or
/// [errorMessage] beside the glyph, each message or else the built-in done or
/// failed label. It stays until the app sets [feedbackState]
/// back to null, and sends a screen reader one announcement each time it turns:
/// the message, else the built-in done or failed label. Null draws the loading
/// look; [FeedbackState.info] and [FeedbackState.warning] are not supported.
/// Going back to null announces the loading start again.
///
/// ## Use when
///
/// - An upload, download, or export reports a percent, and the bar has room
///   in a form, drawer, or card
///
/// ## Don't use when
///
/// - No percent is known; use [StratumIndeterminateProgressBar]
///   instead
/// - Progress moves in whole, countable steps; use [StratumSegmentedBar]
///   instead
/// - The bar shows media loaded ahead of playback; use [StratumBufferingBar]
///   instead
///
/// ## Accessibility
///
/// - Reads as a progress bar whose label is [label], else the built-in
///   loading label in English or Thai
/// - Reads the rounded percent of [value] as its value, on request and never
///   announced
/// - Reads the outcome message, not the progress role or the percent, once an
///   outcome shows
/// - Shows the check or warning glyph beside the outcome color, so the
///   outcome never rests on color alone
/// - Jumps to a new value while motion is reduced
///
/// A bar with no [value], or a NaN one, draws the indeterminate look, a still
/// band while motion is reduced.
///
/// A [customWidth] sets the width of the label, the track, and the text rows in
/// px, so the track runs that long. A [customHeight] sets the track thickness
/// in px; the corner radius takes the largest thickness step that fits it.
/// [metrics] replaces the thickness of the step for this bar.
class StratumProgressBar extends StratumStatefulWidget {
  const new({
    super.key,
    this.value,
    this.label,
    this.showLabel = false,
    this.helperText,
    this.errorMessage,
    this.successMessage,
    this.showErrorText = true,
    this.showSuccessText = true,
    this.colored = false,
    super.feedbackState,
    super.size,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.metrics,
  }) : assert(
         feedbackState != FeedbackState.info &&
             feedbackState != FeedbackState.warning,
         'feedbackState supports only negative and positive.',
       ),
       assert(
         label != '',
         'StratumProgressBar.label must not be empty; pass null for the '
         'built-in loading label.',
       ),
       assert(
         helperText != '',
         'StratumProgressBar.helperText must not be empty; pass null for no '
         'helper text.',
       ),
       assert(
         errorMessage != '',
         'StratumProgressBar.errorMessage must not be empty; pass null for the '
         'built-in failed label.',
       ),
       assert(
         successMessage != '',
         'StratumProgressBar.successMessage must not be empty; pass null for '
         'the built-in done label.',
       );

  /// The thickness this bar draws in place of its step's; null draws the
  /// step. A custom height still wins, and picks the step the corner radius
  /// follows.
  final StratumProgressBarMetrics? metrics;

  /// The filled fraction from 0.0 to 1.0, clamped to that range; null or NaN
  /// draws the indeterminate look.
  final double? value;

  /// The text above the bar when [showLabel] is true, and what a screen reader
  /// reads and hears when the bar shows; null stands for the built-in loading
  /// label. Must not be empty: a debug build asserts.
  final String? label;

  /// True shows the label text above the bar; false, the default, hides it on
  /// screen only, and a screen reader reads the label either way.
  final bool showLabel;

  /// The text under the bar; null shows none. Must not be empty: a debug build
  /// asserts.
  final String? helperText;

  /// What shows under the bar while [feedbackState] is negative and
  /// [showErrorText] is true, and what a screen reader hears when it turns to
  /// error; null stands for the built-in failed label. Must not be empty: a
  /// debug build asserts.
  final String? errorMessage;

  /// What shows under the bar while [feedbackState] is positive and
  /// [showSuccessText] is true, and what a screen reader hears when it turns to
  /// success; null stands for the built-in done label. Must not be empty: a
  /// debug build asserts.
  final String? successMessage;

  /// False hides the error text on screen; the warning glyph stays and a
  /// screen reader still hears it.
  final bool showErrorText;

  /// False hides the success text on screen; the check glyph stays and a
  /// screen reader still hears it.
  final bool showSuccessText;

  /// True: the fill takes the Figma blue of the colored look.
  final bool colored;

  @override
  State<StratumProgressBar> createState() => _StratumProgressBarState();
}

class _StratumProgressBarState extends State<StratumProgressBar> {
  /// The rounded percent a screen reader reads, while the work runs.
  String? get _percent => loadingPercent(loadingFraction(widget.value));

  /// The fill at [value] in the color of the outcome.
  Widget _fill(StratumTheme theme, StratumBoxSize fit, double? value) {
    return linearBarFill(
      context: context,
      theme: theme,
      size: fit.step,
      metrics: widget.metrics,
      thickness: fit.height,
      color: barFillColor(theme, widget.feedbackState, colored: widget.colored),
      value: value,
    );
  }

  /// The bar, its fill moving over the theme's motion, at once while motion
  /// is reduced.
  Widget _bar(StratumTheme theme, StratumBoxSize fit) {
    final target = barFraction(widget.feedbackState, widget.value);
    if (target == null) return _fill(theme, fit, null);
    // A level built with no duration or curve takes none and easeInOutSine.
    final motion = theme.animation.normal;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: loadingFillDuration(context, theme.animation),
      curve: motion.curve ?? Curves.easeInOutSine,
      builder: (context, shown, _) => _fill(theme, fit, shown),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumProgressBarMetrics.of(step).thickness,
      steps: barThicknessSteps,
    );
    return BarFrame(
      bar: _bar(theme, fit),
      width: fit.width,
      feedbackState: widget.feedbackState,
      themeMode: widget.themeMode,
      label: widget.label,
      showLabel: widget.showLabel,
      helperText: widget.helperText,
      errorMessage: widget.errorMessage,
      successMessage: widget.successMessage,
      showErrorText: widget.showErrorText,
      showSuccessText: widget.showSuccessText,
      semanticsValue: _percent,
    );
  }
}
