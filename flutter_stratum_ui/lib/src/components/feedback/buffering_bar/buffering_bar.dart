/// @docImport 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/stripes_painter.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The opacity of the Figma stripes over a colored fill.
const double _stripeOpacity = 0.3;

/// Shows how much video or audio has loaded ahead of playback, as a bar that
/// fills to the buffered amount under moving diagonal stripes, with an
/// optional label, helper text, and an error or success outcome.
///
/// Also called: Buffer Bar, Loaded Range.
///
/// Fills the Figma bar at the [StratumProgressBarMetrics] thickness for its
/// widget size, to [value] over the theme's motion on `Curves.easeInOutSine`,
/// jumping while `context.reducesMotion` is true. The fill and its stripes
/// grow from the right in right-to-left text. The stripes move along the
/// fill at constant speed, one cycle taking [cycle], else the theme's
/// `component.buffering-bar.cycle`, and stop, still drawn, while motion is
/// reduced or that cycle is zero. A bar with no [value]
/// fills across and runs its stripes across the whole bar. Sends a screen
/// reader one announcement when it shows, the [label] or else the built-in
/// loading label, and none for a change of [value]. The label shows on screen
/// only when [showLabel] is true.
///
/// A [feedbackState] of positive fills the whole bar in its Figma color with no
/// stripes, and error keeps the fill at [value] in its Figma color with its
/// stripes still, each with a check or warning
/// glyph under the bar and [successMessage] or [errorMessage] beside the glyph.
/// It stays until the app sets [feedbackState] back to null, and sends a screen
/// reader one announcement each time it turns: the message, else the built-in
/// done or failed label. Null
/// draws the loading look; [FeedbackState.info] and [FeedbackState.warning]
/// are not supported. Going back to null announces the loading
/// start again.
///
/// ## Use when
///
/// - A video or audio player loads content before or during playback, beside
///   its seek bar
///
/// ## Don't use when
///
/// - The bar tracks an upload, download, or other task; use
///   [StratumProgressBar] instead
/// - No buffered amount is known and nothing plays; use
///   [StratumIndeterminateProgressBar] instead
/// - Progress moves in whole, countable steps; use [StratumSegmentedBar]
///   instead
///
/// ## Accessibility
///
/// - Reads as a progress bar whose label is [label], else the built-in
///   loading label in English or Thai
/// - Reads the rounded percent of [value] as its value, on request and never
///   announced; a stall that pauses playback is the player's to announce
/// - Reads the outcome message, not the progress role or the percent, once an
///   outcome shows
/// - Shows the check or warning glyph beside the outcome color, so the
///   outcome never rests on color alone
/// - Stops the stripes and jumps to a new value while motion is reduced
///
/// A [customWidth] sets the width of the label, the track, and the text rows in
/// px, so the track runs that long. A [customHeight] sets the track thickness
/// in px; the corner radius takes the largest thickness step that fits it.
/// [metrics] replaces the thickness of the step for this bar.
class StratumBufferingBar extends StratumStatefulWidget {
  const new({
    super.key,
    this.cycle,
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
         'StratumBufferingBar.label must not be empty; pass null for the '
         'built-in loading label.',
       ),
       assert(
         helperText != '',
         'StratumBufferingBar.helperText must not be empty; pass null for no '
         'helper text.',
       ),
       assert(
         errorMessage != '',
         'StratumBufferingBar.errorMessage must not be empty; pass null for '
         'the built-in failed label.',
       ),
       assert(
         successMessage != '',
         'StratumBufferingBar.successMessage must not be empty; pass null for '
         'the built-in done label.',
       );

  /// The thickness this bar draws in place of its step's; null draws the
  /// step. A custom height still wins, and picks the step the corner radius
  /// follows.
  final StratumProgressBarMetrics? metrics;

  /// The length of one cycle of the stripes; null takes the theme's
  /// `component.buffering-bar.cycle`. Zero holds the stripes still. Must not
  /// be negative: a debug build asserts.
  final Duration? cycle;

  /// The buffered fraction from 0.0 to 1.0, clamped to that range; null or
  /// NaN runs the stripes across the whole bar.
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
  State<StratumBufferingBar> createState() => _StratumBufferingBarState();
}

class _StratumBufferingBarState extends State<StratumBufferingBar>
    with SingleTickerProviderStateMixin {
  /// One cycle of the stripes, from 0.0 to 1.0 at constant speed, driving
  /// only their offset; stripes that never stop run on `Curves.linear`.
  late final AnimationController _cycle = AnimationController(vsync: this);

  /// The stripes' shader, kept across rebuilds so a moving fill value does
  /// not build it again each frame.
  final StripesShaderCache _stripesCache = StripesShaderCache();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncStripes();
  }

  @override
  void didUpdateWidget(StratumBufferingBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncStripes();
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  /// The length of one cycle: the bar's own, else the theme's.
  Duration _length(StratumTheme theme) =>
      widget.cycle ?? theme.component.bufferingBar.cycle;

  /// The fill's target length: the whole bar for no value.
  double get _target => barFraction(widget.feedbackState, widget.value) ?? 1.0;

  /// Runs the stripes while the work runs, the fill has a length, and motion
  /// is not reduced, else holds them where they are, so the fill's value
  /// stays intact.
  void _syncStripes() {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final length = _length(theme);
    final runs =
        widget.feedbackState == null &&
        _target > 0 &&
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

  /// The rounded percent a screen reader reads, while the work runs.
  String? get _percent => loadingPercent(loadingFraction(widget.value));

  /// The Figma fill: none on the plain bar, whose track is the Figma frame
  /// and whose filled length shows by its stripes, else the outcome or
  /// colored fill.
  Color _fillColor(StratumTheme theme) =>
      widget.feedbackState == null && !widget.colored
      ? Colors.transparent
      : barFillColor(theme, widget.feedbackState, colored: widget.colored);

  /// The Figma stripes: the progress token on the plain bar, else white at
  /// a share of its opacity; the success look has none.
  Color _stripeColor(StratumTheme theme) {
    if (widget.feedbackState == null && !widget.colored) {
      return theme.color.background.control.progress;
    }
    final white = theme.color.background.defaults.normal;
    return white.withValues(alpha: white.a * _stripeOpacity);
  }

  /// The fill at [fraction] of the bar, with the stripes over it.
  Widget _fill(StratumTheme theme, StratumBoxSize fit, double fraction) {
    return linearBarFill(
      context: context,
      theme: theme,
      size: fit.step,
      metrics: widget.metrics,
      thickness: fit.height,
      color: _fillColor(theme),
      value: fraction,
      overlay: widget.feedbackState == FeedbackState.positive
          ? null
          : RepaintBoundary(
              child: CustomPaint(
                painter: StripesPainter(
                  _cycle,
                  fraction,
                  _stripeColor(theme),
                  textDirection: Directionality.of(context),
                  cache: _stripesCache,
                ),
              ),
            ),
    );
  }

  /// The bar, its fill moving over the theme's motion, at once while motion
  /// is reduced; a bar with no value fills across.
  Widget _bar(StratumTheme theme, StratumBoxSize fit) {
    // A level built with no duration or curve takes none and easeInOutSine.
    final motion = theme.animation.normal;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _target),
      duration: loadingFillDuration(context, theme.animation),
      curve: motion.curve ?? Curves.easeInOutSine,
      builder: (context, shown, _) => _fill(theme, fit, shown),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.cycle == null || widget.cycle! >= Duration.zero,
      'StratumBufferingBar.cycle must not be negative.',
    );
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
