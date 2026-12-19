/// @docImport 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows that work is running when its end cannot be measured, as a bar whose
/// fill moves along the track, with an optional label, helper text, and an
/// error or success outcome.
///
/// Also called: Indeterminate Progress, Busy Bar.
///
/// Draws the Figma bar at the [StratumProgressBarMetrics] thickness for its
/// widget size, its two segments moving at constant speed, one cycle taking
/// [cycle], else the theme's `component.indeterminate-progress-bar.cycle`, and
/// holds a still band across the middle of the track while
/// `context.reducesMotion` is true or that cycle is zero, which moves on again
/// when motion returns.
/// Sends a screen reader one announcement when it shows, the [label] or else
/// the built-in loading label. The label shows on screen only when
/// [showLabel] is true.
///
/// A [feedbackState] of positive or negative fills the whole bar in its Figma
/// color and shows a check or warning glyph under it, with [successMessage] or
/// [errorMessage] beside the glyph. It stays until the app sets [feedbackState]
/// back to null, and sends a screen reader one announcement each time it turns:
/// the message, else the built-in done or failed label. Null draws the loading
/// look; [FeedbackState.info] and [FeedbackState.warning] are not supported.
/// Going back to null announces the loading start again.
///
/// ## Use when
///
/// - Server work, such as a scan or a report build, runs with no percent or
///   step count, and a track fits the layout
///
/// ## Don't use when
///
/// - Progress is measurable as a percent; use [StratumProgressBar] instead
/// - Progress moves in whole, countable steps; use [StratumSegmentedBar]
///   instead
/// - The bar shows media loaded ahead of playback; use [StratumBufferingBar]
///   instead
/// - The wait sits in one spot, such as beside a field; use [StratumSpinner]
///   instead
///
/// ## Accessibility
///
/// - Reads as a busy loading indicator whose label is [label], else the
///   built-in loading label in English or Thai, with no value
/// - Reads the outcome message, not the busy role, once an outcome shows
/// - Shows the check or warning glyph beside the outcome color, so the
///   outcome never rests on color alone
/// - Replaces the moving fill with a still band while motion is reduced
///
/// A [customWidth] sets the width of the label, the track, and the text rows in
/// px, so the track runs that long. A [customHeight] sets the track thickness
/// in px; the corner radius takes the largest thickness step that fits it.
/// [metrics] replaces the thickness of the step for this bar.
class StratumIndeterminateProgressBar extends StratumStatefulWidget {
  const new({
    super.key,
    this.cycle,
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
         'StratumIndeterminateProgressBar.label must not be empty; pass null '
         'for the built-in loading label.',
       ),
       assert(
         helperText != '',
         'StratumIndeterminateProgressBar.helperText must not be empty; pass '
         'null for no helper text.',
       ),
       assert(
         errorMessage != '',
         'StratumIndeterminateProgressBar.errorMessage must not be empty; pass '
         'null for the built-in failed label.',
       ),
       assert(
         successMessage != '',
         'StratumIndeterminateProgressBar.successMessage must not be empty; '
         'pass null for the built-in done label.',
       );

  /// The thickness this bar draws in place of its step's; null draws the
  /// step. A custom height still wins, and picks the step the corner radius
  /// follows.
  final StratumProgressBarMetrics? metrics;

  /// The length of one cycle of the segments; null takes the theme's
  /// `component.indeterminate-progress-bar.cycle`. Zero holds the still band.
  /// Must not be negative: a debug build asserts.
  final Duration? cycle;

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
  State<StratumIndeterminateProgressBar> createState() =>
      _StratumIndeterminateProgressBarState();
}

class _StratumIndeterminateProgressBarState
    extends State<StratumIndeterminateProgressBar>
    with SingleTickerProviderStateMixin {
  /// One cycle of the segments, from 0.0 to 1.0 at constant speed; a bar
  /// that never stops runs on `Curves.linear`.
  late final AnimationController _cycle = AnimationController(vsync: this);

  /// The length of one cycle: the bar's own, else the theme's.
  Duration _length(StratumTheme theme) =>
      widget.cycle ?? theme.component.indeterminateProgressBar.cycle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncCycle();
  }

  @override
  void didUpdateWidget(StratumIndeterminateProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncCycle();
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  /// Runs the segments while the work runs, motion is not reduced, and the
  /// cycle is longer than zero, else stops them.
  void _syncCycle() {
    final length = _length(
      StratumTheme.of(context, themeMode: widget.themeMode),
    );
    final runs =
        widget.feedbackState == null &&
        !context.reducesMotion &&
        length > Duration.zero;
    if (!runs) {
      _cycle.stop();
      return;
    }
    if (_cycle.duration != length) {
      _cycle
        ..stop()
        ..duration = length;
    }
    if (!_cycle.isAnimating) _cycle.repeat();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.cycle == null || widget.cycle! >= Duration.zero,
      'StratumIndeterminateProgressBar.cycle must not be negative.',
    );
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumProgressBarMetrics.of(step).thickness,
      steps: barThicknessSteps,
    );
    return BarFrame(
      width: fit.width,
      bar: linearBarFill(
        context: context,
        theme: theme,
        size: fit.step,
        metrics: widget.metrics,
        thickness: fit.height,
        color: barFillColor(
          theme,
          widget.feedbackState,
          colored: widget.colored,
        ),
        value: barFraction(widget.feedbackState, null),
        cycle: _cycle,
        holdStill: _length(theme) == Duration.zero,
      ),
      feedbackState: widget.feedbackState,
      themeMode: widget.themeMode,
      label: widget.label,
      showLabel: widget.showLabel,
      helperText: widget.helperText,
      errorMessage: widget.errorMessage,
      successMessage: widget.successMessage,
      showErrorText: widget.showErrorText,
      showSuccessText: widget.showSuccessText,
    );
  }
}
