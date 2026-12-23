import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/pie_fill_painter.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_inset.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// Shows that one piece of work runs beside the element it belongs to: a
/// spinning arc with an optional label.
///
/// Also called: Activity Indicator, Loader.
///
/// Spins the Figma arc at the [StratumSpinnerMetrics] side, stroke, and inset
/// for its widget size, with [label] centered below it when [showLabel] is
/// true, and stops the arc on a still frame while `context.reducesMotion` is
/// true. A [StratumSpinnerType.progress] or [StratumSpinnerType.pieFill]
/// spinner with a [value] fills a ring or a pie to it instead, moving over the
/// theme's motion and jumping while motion is reduced. Sends a screen reader
/// one announcement when it shows, the [label] or else the built-in loading
/// label, and none for a later change of label, size, type, or value.
///
/// A [feedbackState] of positive or negative replaces the arc or fill, at once,
/// by the Figma look: a green or red disc with a check or warning glyph from
/// the medium step up, the glyph alone in its icon color below it, whatever
/// the type. It stays
/// until the app sets [feedbackState] back to null, and sends a screen reader
/// one announcement each time it turns: [successMessage] or [errorMessage],
/// else the built-in done or failed label. Null
/// draws the loading look; [FeedbackState.info] and [FeedbackState.warning]
/// are not supported. Going back to null announces the loading
/// start again.
///
/// ## Use when
///
/// - An action such as an upload or save runs beside the element it belongs
///   to
///
/// ## Don't use when
///
/// - The wait sits inside a small control with no outcome to show; use
///   [StratumSpinnerIndeterminate] instead
/// - The whole screen must block taps; use the planned FullLoadingModal
///   instead
///
/// ## Accessibility
///
/// - Reads as a loading spinner whose label is [label], else the built-in
///   loading label in English or Thai; the label stays readable while
///   [showLabel] is false, its default
/// - Asserts in a debug build when [label], [successMessage], or
///   [errorMessage] is empty; pass null for the built-in text
/// - Reads the rounded percent of [value] as its value, on request and
///   never announced
/// - Reads the outcome message, not the loading role or the percent, once an
///   outcome shows; it returns to the loading node with [feedbackState] null
/// - Announces once when it shows, with the outcome message when it shows with
///   an outcome, and once each time its [feedbackState] turns, never per frame
/// - Shows the check or warning glyph with the outcome color, so the outcome
///   never rests on color alone
/// - Honors reduced motion by stopping the arc above its label
///
/// A progress or pie fill spinner with no [value] draws the indeterminate
/// look; the indeterminate type ignores [value].
///
/// A [customSize] sets the square box of the arc, ring, pie outline, and
/// outcome disc; stroke, inset, pie segment, glyph, label, and gap take the
/// largest step whose side fits it. [metrics] replaces the lengths of the step
/// for this spinner; a [customSize] still sets the box and picks the step.
class StratumSpinner extends StratumStatefulWidget {
  const new({
    super.key,
    this.value,
    this.label,
    this.showLabel = false,
    this.colored = false,
    super.feedbackState,
    this.successMessage,
    this.errorMessage,
    this.type = StratumSpinnerType.indeterminate,
    super.size,
    this.customSize,
    super.themeMode,
    this.customStyle,
    this.metrics,
  }) : assert(
         feedbackState != FeedbackState.info &&
             feedbackState != FeedbackState.warning,
         'feedbackState supports only negative and positive.',
       ),
       assert(
         label != '',
         'StratumSpinner.label must not be empty; pass null for the built-in '
         'loading label.',
       ),
       assert(
         successMessage != '',
         'StratumSpinner.successMessage must not be empty; pass null for the '
         'built-in done label.',
       ),
       assert(
         errorMessage != '',
         'StratumSpinner.errorMessage must not be empty; pass null for the '
         'built-in failed label.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The side in logical px of both axes; null draws the step.
  final double? customSize;

  /// The lengths this spinner draws in place of its step's; null draws the
  /// step. Its inset replaces the arc, ring, and pie inset, never the outcome
  /// disc's.
  final StratumSpinnerMetrics? metrics;

  /// Which look the spinner draws.
  final StratumSpinnerType type;

  /// The filled fraction from 0.0 to 1.0 of a progress or pie fill spinner,
  /// clamped to that range; null draws the indeterminate look.
  final double? value;

  /// What a screen reader reads and hears when the spinner shows, and the text
  /// below the arc when [showLabel] is true; null stands for the built-in
  /// loading label. Must not be empty: a debug build asserts.
  final String? label;

  /// True shows [label], or the built-in loading label when it is null, below
  /// the arc; false, the default, draws the arc alone. A screen reader reads
  /// the label either way.
  final bool showLabel;

  /// True: the arc takes the brand color of the Figma set's colored look.
  final bool colored;

  /// What a screen reader hears when [feedbackState] turns positive; null
  /// stands for the built-in done label. Must not be empty: a debug build
  /// asserts.
  final String? successMessage;

  /// What a screen reader hears when [feedbackState] turns negative; null
  /// stands for the built-in failed label. Must not be empty: a debug build
  /// asserts.
  final String? errorMessage;

  /// Its foreground color paints the arc, ring, or pie in place of the token
  /// color.
  final WidgetStyle? customStyle;

  @override
  State<StratumSpinner> createState() => _StratumSpinnerState();
}

class _StratumSpinnerState extends State<StratumSpinner> {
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _announceStart());
  }

  @override
  void didUpdateWidget(StratumSpinner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.feedbackState != oldWidget.feedbackState) {
      _announce(_nodeLabel(context));
    }
  }

  /// Tells what is busy, or how the work ended for a spinner that shows
  /// with an outcome already set.
  void _announceStart() {
    if (!mounted) return;
    _announce(_nodeLabel(context));
  }

  /// Tells the screen reader [message], once, in the text direction of the
  /// app; says nothing for a spinner whose subtree is offstage, whose tickers
  /// are off.
  void _announce(String message) {
    if (!TickerMode.getValuesNotifier(context).value.enabled) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ),
    );
  }

  /// The caller's message for the current outcome, else the built-in done or
  /// failed label.
  String _feedbackMessage(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final (message, builtIn) = widget.feedbackState == FeedbackState.positive
        ? (widget.successMessage, labels.doneLabel)
        : (widget.errorMessage, labels.failedLabel);
    return message ?? builtIn;
  }

  String _spokenLabel(BuildContext context) =>
      widget.label ?? builtInLabelsOf(context).loadingLabel;

  /// What the spinner's one node reads: the loading label while the work
  /// runs, the outcome message once it ended.
  String _nodeLabel(BuildContext context) => widget.feedbackState == null
      ? _spokenLabel(context)
      : _feedbackMessage(context);

  /// The clamped value of a determinate type, else null.
  double? get _fraction => widget.type == StratumSpinnerType.indeterminate
      ? null
      : loadingFraction(widget.value);

  /// The ring or pie of a determinate spinner, filled to [fraction] over the
  /// theme's motion, at once while motion is reduced; every px comes from
  /// [lengths], except the side, which a custom box replaces.
  Widget _fill(
    BuildContext context,
    double fraction,
    StratumBoxSize fit,
    StratumSpinnerMetrics lengths,
  ) {
    final theme = widget.resolveTheme(context);
    final side = fit.height ?? lengths.side;
    final isRing = widget.type == StratumSpinnerType.progress;
    final stroke = fittedSpinnerLine(
      isRing ? lengths.stroke : lengths.pieOutline,
      side,
    );
    final inset = fittedSpinnerInset(
      inset: lengths.inset,
      design: spinnerStepInset(
        StratumTheme.of(context, themeMode: widget.themeMode),
        fit.step,
      ),
      side: side,
      line: stroke,
    );
    final icon = theme.color.icon;
    final color =
        widget.customStyle?.resolvedIn(context).foregroundColor ??
        (widget.colored ? icon.color.brand : icon.defaults.secondary);
    // A level built with no duration or curve takes none and easeInOutSine.
    final motion = theme.animation.normal;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: fraction),
        duration: loadingFillDuration(context, theme.animation),
        curve: motion.curve ?? Curves.easeInOutSine,
        builder: (context, shown, _) => isRing
            ? CircularProgressIndicator(
                value: shown,
                // ignore: deprecated_member_use, the 2024 look has no other switch until the flag's default flips
                year2023: false,
                // Padding sits outside the constraints: the box stays `side`.
                constraints: BoxConstraints.tightFor(
                  width: side - 2 * inset,
                  height: side - 2 * inset,
                ),
                padding: EdgeInsets.all(inset),
                strokeWidth: stroke,
                strokeCap: StrokeCap.round,
                strokeAlign: CircularProgressIndicator.strokeAlignInside,
                trackGap: 0,
                valueColor: AlwaysStoppedAnimation(color),
                backgroundColor: theme.color.background.control.progress,
              )
            : CustomPaint(
                size: Size.square(side),
                painter: PieFillPainter(
                  shown,
                  color,
                  outerDiameter: side - 2 * inset,
                  outlineWidth: stroke,
                  segmentDiameter: lengths.pieSegment,
                ),
              ),
      ),
    );
  }

  /// The success or error look: a disc with its glyph from the medium step
  /// up, the glyph alone in its icon color below it; every px comes from
  /// [lengths], except the side, which a custom box replaces, and the disc
  /// inset, which is always the theme's `space.5xs`.
  Widget _feedbackLook(
    BuildContext context,
    StratumBoxSize fit,
    StratumSpinnerMetrics lengths,
  ) {
    final theme = widget.resolveTheme(context);
    final size = fit.step;
    final side = fit.height ?? lengths.side;
    final success = widget.feedbackState == FeedbackState.positive;
    final colors = theme.color;
    final hasDisc = size >= WidgetSize.medium;
    final disc =
        side -
        2 *
            fittedSpinnerDiscInset(
              theme: StratumTheme.of(context, themeMode: widget.themeMode),
              side: side,
            );
    final glyph = Icon(
      _glyphOf(success: success, size: size),
      size: lengths.glyph,
      color: hasDisc
          ? colors.icon.defaults.primaryOnColor
          : success
          ? colors.icon.color.positive
          : colors.icon.color.negative,
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: side,
        child: Center(
          child: hasDisc
              ? ContainerLayout(
                  style: WidgetStyle(
                    width: disc,
                    height: disc,
                    alignment: Alignment.center,
                    borderRadius: BorderRadius.circular(disc / 2),
                    backgroundColor: success
                        ? colors.background.color.positive
                        : colors.background.color.negative,
                  ),
                  child: glyph,
                )
              : glyph,
        ),
      ),
    );
  }

  /// The Figma glyph weight of each size: fill on the disc, light at small,
  /// regular below.
  IconData _glyphOf({required bool success, required WidgetSize size}) {
    if (size >= WidgetSize.medium) {
      return success ? PhosphorIconsRegular.check : PhosphorIconsFill.warning;
    }
    if (size.isSmall) {
      return success ? PhosphorIconsLight.check : PhosphorIconsLight.warning;
    }
    return success ? PhosphorIconsRegular.check : PhosphorIconsRegular.warning;
  }

  /// The arc of an indeterminate spinner, else the ring or pie of [fraction];
  /// the arc takes the inset of the step, not the standalone arc's `space.5xs`.
  Widget _wait(
    double? fraction,
    StratumBoxSize fit,
    StratumSpinnerMetrics lengths,
  ) => fraction == null
      ? StratumSpinnerIndeterminate(
          size: fit.step,
          customSize: fit.height,
          metrics: lengths.copyWith(
            inset:
                lengths.inset ??
                spinnerStepInset(
                  StratumTheme.of(context, themeMode: widget.themeMode),
                  fit.step,
                ),
          ),
          themeMode: widget.themeMode,
          colored: widget.colored,
          customStyle: widget.customStyle,
        )
      : _fill(context, fraction, fit, lengths);

  /// The label style of the spinner's widget size: 12 px at the extra-tiny
  /// step, 14 px above it, in the primary text color while the work runs and
  /// the positive or negative text color once an outcome shows, as the Figma
  /// set draws.
  StratumTextStyle _labelStyle(BuildContext context, WidgetSize size) {
    final body = size == WidgetSize.extraTiny
        ? StratumTextStyle.body.s12
        : StratumTextStyle.body.s14;
    final text = widget.resolveTheme(context).color.text.color;
    final style = switch (widget.feedbackState) {
      FeedbackState.positive => body.color(text.positive),
      FeedbackState.negative => body.color(text.negative),
      _ => body.colorPrimary,
    };
    final mode = widget.themeMode;
    return mode == null ? style : style.themeMode(mode);
  }

  /// Marks [child] as the one node that reads the spoken label when [speaks],
  /// else adds no node; while the work runs it reads as a loading spinner
  /// with its [percent], and once an outcome shows it is neither busy nor
  /// valued.
  Widget _node(
    BuildContext context,
    Widget child, {
    required bool speaks,
    String? percent,
  }) => Semantics(
    container: speaks,
    role: speaks && widget.feedbackState == null
        ? SemanticsRole.loadingSpinner
        : null,
    label: speaks ? _nodeLabel(context) : null,
    value: speaks && widget.feedbackState == null ? percent : null,
    excludeSemantics: speaks,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final shown = widget.showLabel ? _spokenLabel(context) : null;
    final fraction = _fraction;
    final percent = loadingPercent(fraction);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumSpinnerMetrics.of(step).side,
      steps: _steps,
      bounds: widget.customStyle,
      square: true,
    );
    final size = fit.step;
    final lengths = widget.metrics ?? StratumSpinnerMetrics.of(size);
    // The arc keeps child 0 of the column whatever the label does, so a label
    // that comes and goes never remounts it. The node sits over the text
    // when one shows, else over the arc, so a contrast check reads the text
    // alone.
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: lengths.labelGap,
      children: [
        _node(
          context,
          widget.feedbackState == null
              ? _wait(fraction, fit, lengths)
              : _feedbackLook(context, fit, lengths),
          speaks: shown == null,
          percent: percent,
        ),
        if (shown != null)
          _node(
            context,
            Text(
              shown,
              textAlign: TextAlign.center,
              style: _labelStyle(context, size).build(context),
            ),
            speaks: true,
            percent: percent,
          ),
      ],
    );
  }
}
