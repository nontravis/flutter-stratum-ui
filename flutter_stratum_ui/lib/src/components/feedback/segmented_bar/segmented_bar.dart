/// @docImport 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
library;

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The number of segments the Figma bar draws.
const int _figmaSegmentCount = 6;

/// Shows progress through a fixed number of stages, as a row of segments
/// that fill one whole segment at a time, with an optional label, helper
/// text, and an error or success outcome.
///
/// Also called: Stepper Bar, Step Progress.
///
/// Draws [segmentCount] equal segments at the [StratumProgressBarMetrics]
/// thickness for its widget size, [completedCount] of them filled from the
/// start side in the fill color and the rest in the track color. A segment
/// changes color over the theme's motion on `Curves.easeInOutSine`, at once
/// while `context.reducesMotion` is true. Sends a screen reader one
/// announcement when it shows, the [label] or else the built-in loading
/// label, and none for a change of [completedCount]. The label shows on screen
/// only when [showLabel] is true.
///
/// A [feedbackState] of positive or negative shows a check or warning glyph
/// under the bar, with [successMessage] or [errorMessage] beside the glyph.
/// Success fills every segment in its color; error keeps the completed segments
/// and fills them in its color. It stays until the app sets [feedbackState]
/// back to null, and sends a screen reader one announcement each time it turns:
/// the message, else the built-in done or failed label. Null
/// draws the loading look; [FeedbackState.info] and [FeedbackState.warning]
/// are not supported. Going back to null announces the loading
/// start again.
///
/// ## Use when
///
/// - A task has countable stages, such as a five-stage pipeline, and users
///   care how many are done
///
/// ## Don't use when
///
/// - Progress is a smooth percent; use [StratumProgressBar] instead
/// - The task has no known end; use [StratumIndeterminateProgressBar] instead
/// - The bar shows media loaded ahead of playback; use [StratumBufferingBar]
///   instead
///
/// ## Accessibility
///
/// - Reads as a progress bar whose label is [label], else the built-in
///   loading label in English or Thai
/// - Reads the number of completed segments as its value, and the count
///   words, such as "2 of 6", with the label, on request and never announced
/// - Reads the outcome message, not the progress role or the count, once an
///   outcome shows
/// - Shows the check or warning glyph beside the outcome color, so the
///   outcome never rests on color alone
/// - Changes a segment at once while motion is reduced
///
/// A [completedCount] of null or below 0 fills no segment; one above
/// [segmentCount] fills every segment.
///
/// A [customWidth] sets the width of the label, the track, and the text rows in
/// px, so the track runs that long. A [customHeight] sets the track thickness
/// in px; the corner radius takes the largest thickness step that fits it.
/// [metrics] replaces the thickness of the step for this bar.
class StratumSegmentedBar extends StratumStatefulWidget {
  const new({
    super.key,
    this.segmentCount = _figmaSegmentCount,
    this.completedCount,
    this.label,
    this.showLabel = false,
    this.helperText,
    this.errorMessage,
    this.successMessage,
    this.showErrorText = true,
    this.showSuccessText = true,
    this.colored = false,
    this.progressCountLabel,
    super.feedbackState,
    super.size,
    super.customWidth,
    super.customHeight,
    super.themeMode,
    this.metrics,
  }) : assert(segmentCount > 0, 'A segmented bar needs at least 1 segment.'),
       assert(
         feedbackState != FeedbackState.info &&
             feedbackState != FeedbackState.warning,
         'feedbackState supports only negative and positive.',
       ),
       assert(
         label != '',
         'StratumSegmentedBar.label must not be empty; pass null for the '
         'built-in loading label.',
       ),
       assert(
         helperText != '',
         'StratumSegmentedBar.helperText must not be empty; pass null for no '
         'helper text.',
       ),
       assert(
         errorMessage != '',
         'StratumSegmentedBar.errorMessage must not be empty; pass null for '
         'the built-in failed label.',
       ),
       assert(
         successMessage != '',
         'StratumSegmentedBar.successMessage must not be empty; pass null for '
         'the built-in done label.',
       );

  /// The thickness this bar draws in place of its step's; null draws the
  /// step. A custom height still wins, and picks the step the corner radius
  /// follows.
  final StratumProgressBarMetrics? metrics;

  /// How many segments the bar draws, at least 1; the bar's width must hold
  /// the gaps between them, `(segmentCount - 1)` times the theme's `space.5xs`,
  /// or the row overflows.
  final int segmentCount;

  /// How many whole segments fill from the start side, clamped to 0 to
  /// [segmentCount]; null fills none.
  final int? completedCount;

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

  /// The words a screen reader reads for the count of completed segments out
  /// of the total, in place of the built-in "2 of 6" in English or Thai.
  ///
  /// The counts change as the work goes on, so the caller gets both numbers
  /// and keeps its own word order. The bar calls it only while no outcome
  /// shows; an empty result then stops a debug build when the bar builds.
  final String Function(int completed, int total)? progressCountLabel;

  @override
  State<StratumSegmentedBar> createState() => _StratumSegmentedBarState();
}

class _StratumSegmentedBarState extends State<StratumSegmentedBar> {
  /// The segments that fill, from the start side, while the work runs.
  int get _completed =>
      (widget.completedCount ?? 0).clamp(0, math.max(0, widget.segmentCount));

  /// The segments that show the fill color: all of them on success.
  int get _filled => widget.feedbackState == FeedbackState.positive
      ? widget.segmentCount
      : _completed;

  /// The theme's motion on the sine curve, none while motion is reduced.
  AnimationStyle? _motion(StratumTheme theme) {
    if (context.reducesMotion) return null;
    final motion = theme.animation.normal;
    return AnimationStyle(
      duration: motion.duration,
      curve: motion.curve ?? Curves.easeInOutSine,
    );
  }

  String _countText() {
    final custom = widget.progressCountLabel?.call(
      _completed,
      widget.segmentCount,
    );
    assert(
      custom != '',
      'StratumSegmentedBar.progressCountLabel must not return an empty text.',
    );
    return custom ??
        builtInLabelsOf(context)
            .progressCountLabel(_completed, widget.segmentCount);
  }

  Widget _bar(StratumTheme theme, StratumBoxSize fit) {
    final lengths = widget.metrics ?? StratumProgressBarMetrics.of(fit.step);
    final fill = barFillColor(
      theme,
      widget.feedbackState,
      colored: widget.colored,
    );
    final track = theme.color.background.control.progress;
    final style = WidgetStyle(
      height: fit.height ?? lengths.thickness,
      borderRadius: BorderRadius.circular(barRadius(theme, fit.step)),
      animationStyle: _motion(theme),
    );
    return RowLayout(
      gap: theme.space.xs5,
      children: [
        for (var index = 0; index < widget.segmentCount; index++)
          Expanded(
            child: ContainerLayout(
              style: style.copyWith(
                backgroundColor: index < _filled ? fill : track,
              ),
            ),
          ),
      ],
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
      semanticsValue: '$_completed',
      semanticsMax: '${widget.segmentCount}',
      semanticsValueText: widget.feedbackState == null ? _countText() : null,
    );
  }
}
