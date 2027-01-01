import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/indeterminate_bar_painter.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The fraction a loading bar fills to: [value] clamped to 0.0 to 1.0 while
/// the work runs or has failed, so a failed upload at 40% still reads 40%,
/// and the whole bar on success; null draws the indeterminate look while the
/// work runs, and fills the whole bar once it has failed with no value.
double? barFraction(FeedbackState? feedbackState, double? value) =>
    switch (feedbackState) {
      null => loadingFraction(value),
      FeedbackState.negative => loadingFraction(value) ?? 1.0,
      _ => 1.0,
    };

/// The fill color of a loading bar: the outcome's background color, else the
/// Figma blue when [colored], else the inverse background.
Color barFillColor(
  StratumTheme theme,
  FeedbackState? feedbackState, {
  required bool colored,
}) {
  final colors = theme.color.background;
  if (feedbackState == FeedbackState.positive) return colors.color.positive;
  if (feedbackState == FeedbackState.negative) return colors.color.negative;
  return colored ? colors.color.blue : colors.defaults.normalInverse;
}

/// The steps the bars draw, ascending.
const List<WidgetSize> barThicknessSteps = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
];

/// The corner radius of a bar track at [size]: none at the small step, the
/// theme's `radius.xs` at the medium step, its `radius.sm` from the large
/// step up.
double barRadius(StratumTheme theme, WidgetSize size) => switch (size) {
  WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => 0,
  WidgetSize.medium => theme.radius.xs,
  WidgetSize.large ||
  WidgetSize.huge ||
  WidgetSize.extraHuge => theme.radius.sm,
};

/// The share of the track the still look of a bar with no value covers,
/// centered: the Figma indeterminate bar's 304 px of its 560 px track.
const double _stillBandShare = 304 / 560;

/// The Figma track and fill every loading bar draws: Material's linear
/// indicator at the thickness of [metrics], else of the step of [size], or
/// [thickness] px when set, which wins over both, on the `progress` track, in
/// [color], clipped to the track's corner radius; a
/// null [value] draws the indicator's own indeterminate look, or a still band
/// across the middle of the track while `context.reducesMotion` is true or
/// [holdStill] is true, with no ticker. A null [value] with a [cycle] draws
/// the package's own indeterminate segments instead, moved by [cycle] from 0.0
/// to 1.0, so the caller sets the length of one cycle. A [trackColor] replaces
/// the `progress` track. The corner radius always follows [size].
///
/// The radius, stop dot, and track gap are passed explicitly, so no Material
/// `Theme` or `ProgressIndicatorTheme` above it changes the look, and the
/// indicator adds no semantics node: [BarFrame] owns the bar's one node. An
/// [overlay] paints over the fill inside the same corner clip, and adds no
/// semantics either.
Widget linearBarFill({
  required BuildContext context,
  required StratumTheme theme,
  required WidgetSize size,
  required Color color,
  StratumProgressBarMetrics? metrics,
  double? thickness,
  Color? trackColor,
  double? value,
  Widget? overlay,
  Animation<double>? cycle,
  bool holdStill = false,
}) {
  final still = value == null && (context.reducesMotion || holdStill);
  final trackThickness =
      thickness ?? (metrics ?? StratumProgressBarMetrics.of(size)).thickness;
  final track = trackColor ?? theme.color.background.control.progress;
  final indicator = ExcludeSemantics(
    child: value == null && cycle != null && !still
        ? SizedBox(
            width: double.infinity,
            height: trackThickness,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: IndeterminateBarPainter(
                  cycle: cycle,
                  trackColor: track,
                  fillColor: color,
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
          )
        : LinearProgressIndicator(
            value: still ? 0 : value,
            minHeight: trackThickness,
            color: color,
            backgroundColor: track,
            borderRadius: BorderRadius.zero,
            stopIndicatorRadius: 0,
            trackGap: 0,
            // ignore: deprecated_member_use, the 2024 look has no other switch until the flag's default flips
            year2023: false,
          ),
  );
  return ContainerLayout(
    style: WidgetStyle(
      borderRadius: BorderRadius.circular(barRadius(theme, size)),
      clipBehavior: Clip.antiAlias,
    ),
    child: still || overlay != null
        ? Stack(
            children: [
              indicator,
              if (still)
                Positioned.fill(
                  child: FractionallySizedBox(
                    widthFactor: _stillBandShare,
                    child: ColoredBox(color: color),
                  ),
                ),
              if (overlay != null) Positioned.fill(child: overlay),
            ],
          )
        : indicator,
  );
}

/// What the loading bars share around their bar: the label above it, the
/// helper text and the outcome message with its glyph below it, the one
/// semantics node, and the announcements.
///
/// The label shows above the bar only when [showLabel] is true, as the
/// label, else the built-in loading label; the node reads it either way. The
/// node reads as a progress bar with the label, else the built-in loading
/// label, and [semanticsValue] while the work runs, as a loading spinner when
/// there is no value; once an outcome shows it reads the outcome message
/// instead, with no role or value. One announcement tells a screen reader what
/// is busy when the frame shows, and one more each time the feedbackState
/// changes: the outcome message once it turns positive or negative, the busy
/// announcement again once it returns to null; a frame that shows with an
/// outcome already set announces that message.
///
/// Private to the bars, imported by path, never through the barrel.
class BarFrame extends StatefulWidget {
  const new({
    super.key,
    required this.bar,
    required this.feedbackState,
    required this.showLabel,
    this.width,
    this.label,
    this.helperText,
    this.errorMessage,
    this.successMessage,
    this.showErrorText = true,
    this.showSuccessText = true,
    this.semanticsValue,
    this.semanticsMin = '0',
    this.semanticsMax = '100',
    this.semanticsValueText,
    this.themeMode,
  });

  /// The drawn bar, which adds no semantics node of its own.
  final Widget bar;

  /// How the work ended; null shows the bar's progress,
  /// [FeedbackState.positive] and [FeedbackState.negative] show their look.
  /// Other states are not supported.
  final FeedbackState? feedbackState;

  /// The width of the label, the bar, and the text rows together, in px; null
  /// keeps the width the parent gives.
  final double? width;

  /// The theme mode the text and glyph colors read, or null for the app's.
  final ThemeMode? themeMode;

  /// The text above the bar when [showLabel] is true, and what a screen reader
  /// reads; null stands for the built-in loading label.
  final String? label;

  /// True shows the label text above the bar; false hides it on screen only,
  /// and a screen reader reads the label either way.
  final bool showLabel;

  /// The text under the bar, read as the node's hint; null shows none.
  final String? helperText;

  /// What shows under the bar while the feedbackState is negative, and what a
  /// screen reader hears when it turns to error; null stands for the built-in
  /// failed label.
  final String? errorMessage;

  /// What shows under the bar while the feedbackState is positive, and what a
  /// screen reader hears when it turns to success; null stands for the
  /// built-in done label.
  final String? successMessage;

  /// False hides the error text on screen; the glyph stays and a screen
  /// reader still hears it.
  final bool showErrorText;

  /// False hides the success text on screen; the glyph stays and a screen
  /// reader still hears it.
  final bool showSuccessText;

  /// What the node reads as its value while the work runs, a percent such as
  /// `30%` from 0% to 100%, or a number from [semanticsMin] to
  /// [semanticsMax]; null reads none and the node reads as a loading
  /// spinner, since a progress bar needs a value.
  final String? semanticsValue;

  /// The number [semanticsValue] counts up from, as the progress role needs
  /// it.
  final String semanticsMin;

  /// The number [semanticsValue] counts up to, as the progress role needs
  /// it.
  final String semanticsMax;

  /// What a screen reader reads after the label while the work runs, for a
  /// value the progress role cannot hold as a number, such as `2 of 6`; null
  /// reads none.
  final String? semanticsValueText;

  @override
  State<BarFrame> createState() => _BarFrameState();
}

class _BarFrameState extends State<BarFrame> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _announceStart());
  }

  @override
  void didUpdateWidget(BarFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.feedbackState != oldWidget.feedbackState) {
      _announce(_nodeLabel(context));
    }
  }

  /// Tells what is busy, or how the work ended for a bar that shows with an
  /// outcome already set.
  void _announceStart() {
    if (!mounted) return;
    _announce(_nodeLabel(context));
  }

  /// Tells the screen reader [message], once, in the text direction of the
  /// app; says nothing for a bar whose subtree is offstage, whose tickers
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
    return widget.feedbackState == FeedbackState.positive
        ? widget.successMessage ?? labels.doneLabel
        : widget.errorMessage ?? labels.failedLabel;
  }

  /// What the bar's one node reads: the loading label while the work runs,
  /// the outcome message once it ended.
  String _nodeLabel(BuildContext context) => widget.feedbackState == null
      ? widget.label ?? builtInLabelsOf(context).loadingLabel
      : _feedbackMessage(context);

  /// [_nodeLabel] and, while a valued bar runs, [BarFrame.semanticsValueText]
  /// on the next line, as Flutter joins the labels it merges.
  String _semanticsLabel(BuildContext context, {required bool valued}) {
    final label = _nodeLabel(context);
    final text = valued ? widget.semanticsValueText : null;
    return text == null ? label : '$label\n$text';
  }

  StratumTextStyle _inThemeMode(StratumTextStyle style) {
    final mode = widget.themeMode;
    return mode == null ? style : style.themeMode(mode);
  }

  /// The glyph and message of the outcome, the glyph alone when the caller
  /// hides the text.
  Widget _feedbackRow(BuildContext context, StratumTheme theme) {
    final success = widget.feedbackState == FeedbackState.positive;
    final text = theme.color.text.color;
    final color = success ? text.positive : text.negative;
    final shown = success ? widget.showSuccessText : widget.showErrorText;
    final message = shown ? _feedbackMessage(context) : null;
    final style = StratumTextStyle.body.s12.color(color).build(context);
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: theme.space.xs4,
      children: [
        Icon(
          success ? PhosphorIconsRegular.check : PhosphorIconsFill.warning,
          size: style.fontSize,
          applyTextScaling: true,
          color: color,
        ),
        if (message != null) Flexible(child: Text(message, style: style)),
      ],
    );
  }

  /// The outcome row, then the helper text, under the bar; null when
  /// neither shows.
  Widget? _bottom(BuildContext context, StratumTheme theme) {
    final helper = widget.helperText;
    final rows = [
      if (widget.feedbackState != null)
        OwnTextLines(child: _feedbackRow(context, theme)),
      if (helper != null)
        OwnTextLines(
          child: Text(
            helper,
            style: _inThemeMode(StratumTextStyle.body.s12.colorSecondary)
                .build(context),
          ),
        ),
    ];
    if (rows.isEmpty) return null;
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: theme.space.xs5,
      children: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final label = widget.showLabel
        ? widget.label ?? builtInLabelsOf(context).loadingLabel
        : null;
    final running = widget.feedbackState == null;
    final valued = running && widget.semanticsValue != null;
    return Semantics(
      container: true,
      role: running
          ? valued
                ? SemanticsRole.progressBar
                : SemanticsRole.loadingSpinner
          : null,
      label: _semanticsLabel(context, valued: valued),
      value: valued ? widget.semanticsValue : null,
      minValue: valued ? widget.semanticsMin : null,
      maxValue: valued ? widget.semanticsMax : null,
      hint: widget.helperText,
      excludeSemantics: true,
      child: ColumnLayout(
        style: WidgetStyle(width: widget.width),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: theme.space.xs4,
        children: [
          if (label != null)
            Text(
              label,
              style: _inThemeMode(StratumTextStyle.body.s14.colorPrimary)
                  .build(context),
            ),
          widget.bar,
          ?_bottom(context, theme),
        ],
      ),
    );
  }
}
