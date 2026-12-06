import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps_scope.dart';
import 'package:flutter_stratum_ui/src/src.dart';

/// One step of a [StratumSteps]: a mark that shows its [status], the connector
/// to the next step, and a [title].
///
/// A step reads its axis, size, and position from the [StratumSteps] above
/// it, so it only draws inside one.
///
/// The mark shows `loading` first, then a warning or negative `feedbackState`
/// with its own glyph, then the [status]; the connector follows the [status]
/// alone. `feedbackState` supports only warning and negative: a debug build
/// asserts on info and positive.
///
/// A change of [status], `loading`, or `feedbackState` crossfades the mark and
/// recolors the connector over the theme's `normal` duration, and shows at
/// once while `context.reducesMotion` is true.
class StratumStep extends StratumStatefulWidget {
  const new({
    super.key,
    required this.title,
    this.status = StratumStepStatus.incomplete,
    this.icon,
    this.subtitle,
    this.description,
    this.content,
    this.statusLabel,
    this.stateLabel,
    this.positionLabel,
    this.semanticsLabel,
    super.loading,
    super.feedbackState,
  }) : assert(
         feedbackState != FeedbackState.info &&
             feedbackState != FeedbackState.positive,
         'StratumStep.feedbackState supports only warning and negative.',
       ),
       assert(
         semanticsLabel != '',
         'StratumStep.semanticsLabel must not be empty; pass null for the '
         'built label.',
       );

  /// The step's name, shown beside or under its mark.
  final String title;

  /// Where the step stands; sets how its mark looks.
  final StratumStepStatus status;

  /// What the mark shows under the icon style; null shows a chat bubble. The
  /// number and dot styles show a check for a completed step.
  final Widget? icon;

  /// A short line above the [title]; null draws no row.
  final String? subtitle;

  /// Longer text under the [title]; null draws no row.
  final String? description;

  /// A widget shown under the text, as wide as the text column; null draws
  /// nothing.
  final Widget? content;

  /// The status word a screen reader reads, such as `current`; null reads the
  /// built-in word of [status].
  final String? statusLabel;

  /// The word a screen reader reads for `loading` or `feedbackState`; null
  /// reads the built-in word, and a step with neither reads none.
  final String? stateLabel;

  /// The position phrase a screen reader reads first, such as `Step 2 of 4`;
  /// null reads the built-in phrase.
  final String? positionLabel;

  /// What a screen reader reads for the whole step; null reads the position,
  /// [title], status word, state word, [description], and [subtitle] joined
  /// by commas.
  final String? semanticsLabel;

  @override
  State<StratumStep> createState() => _StratumStepState();
}

class _StratumStepState extends State<StratumStep> {
  @override
  Widget build(BuildContext context) {
    final scope = StepsScope.of(context);
    final theme = StratumTheme.of(context);
    final markSide = scope.markSide;
    final stepMetrics = StratumStepsMetrics.of(scope.size, scope.style);
    final metrics = markSide == null
        ? stepMetrics
        : stepMetrics.copyWith(markSide: markSide);
    final mark = ExcludeSemantics(child: _mark(context, theme, scope, metrics));
    final connector = scope.isLast
        ? null
        : _connector(context, theme, scope, metrics);
    final texts = _texts(context, metrics);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.listItem,
      label: _semanticsLabel(context, scope),
      child: _body(theme, scope, metrics, mark, connector, texts),
    );
  }

  Widget _body(
    StratumTheme theme,
    StepsScope scope,
    StratumStepsMetrics metrics,
    Widget mark,
    Widget? connector,
    Widget texts,
  ) {
    if (scope.axis == Axis.horizontal) {
      return ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: metrics.rowGap,
        children: [
          RowLayout(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              mark,
              if (connector != null)
                Expanded(
                  child: ContainerLayout(
                    style: WidgetStyle(
                      padding: SpaceDirectional.insetSymmetric(
                        horizontal: theme.space.xs5,
                      ),
                    ),
                    child: connector,
                  ),
                ),
            ],
          ),
          ContainerLayout(
            style: WidgetStyle(
              padding: SpaceDirectional.insetOnly(end: theme.space.lg),
            ),
            child: texts,
          ),
        ],
      );
    }
    final markColumn = ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: theme.space.xs5,
      style: WidgetStyle(
        padding: SpaceDirectional.insetOnly(bottom: theme.space.xs5),
      ),
      children: [
        mark,
        if (connector != null) Expanded(child: connector),
      ],
    );
    return StackLayout(
      clipBehavior: Clip.none,
      children: [
        ContainerLayout(
          style: WidgetStyle(
            minHeight: metrics.markSide + theme.space.xs5,
            padding: SpaceDirectional.insetOnly(
              start: metrics.markSide + metrics.markGap,
              top: metrics.textInset,
              bottom: scope.isLast ? 0 : theme.space.lg,
            ),
          ),
          child: texts,
        ),
        PositionedDirectional(
          top: 0,
          bottom: 0,
          start: 0,
          width: metrics.markSide,
          child: markColumn,
        ),
      ],
    );
  }

  String _semanticsLabel(BuildContext context, StepsScope scope) {
    final whole = widget.semanticsLabel;
    if (whole != null) return whole;
    final labels = builtInLabelsOf(context);
    return [
      widget.positionLabel ?? labels.stepPosition(scope.index + 1, scope.count),
      widget.title,
      widget.statusLabel ?? _statusWord(labels),
      ?(widget.stateLabel ??
          stepStateWord(
            labels,
            loading: widget.loading,
            feedback: widget.feedbackState,
          )),
      ?widget.description,
      ?widget.subtitle,
    ].where((part) => part.isNotEmpty).join(', ');
  }

  String _statusWord(StratumLabels labels) => switch (widget.status) {
    StratumStepStatus.incomplete => labels.stepStatusNotStarted,
    StratumStepStatus.current => labels.stepStatusCurrent,
    StratumStepStatus.completed => labels.stepStatusCompleted,
    StratumStepStatus.disabled => labels.stepStatusUnavailable,
  };

  Widget _texts(BuildContext context, StratumStepsMetrics metrics) {
    final subtitle = widget.subtitle;
    final description = widget.description;
    final content = widget.content;
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: metrics.textGap,
      children: [
        if (subtitle != null)
          ExcludeSemantics(
            child: Text(
              subtitle,
              style: StratumTextStyle.body.s12.regular.colorSecondary.build(
                context,
              ),
            ),
          ),
        ExcludeSemantics(
          child: Text(
            widget.title,
            style: StratumTextStyle.type(metrics.titleType)
                .copyWith(fontSize: metrics.titleSize)
                .semiBold
                .colorPrimary
                .build(context),
          ),
        ),
        if (description != null)
          ExcludeSemantics(
            child: Text(
              description,
              style: StratumTextStyle.type(metrics.descriptionType)
                  .copyWith(fontSize: metrics.descriptionSize)
                  .regular
                  .colorPrimary
                  .build(context),
            ),
          ),
        if (content != null)
          ContainerLayout(
            style: const WidgetStyle(width: double.infinity),
            child: content,
          ),
      ],
    );
  }

  Widget _mark(
    BuildContext context,
    StratumTheme theme,
    StepsScope scope,
    StratumStepsMetrics metrics,
  ) {
    final isFramed = metrics.markSide > _iconSide;
    final feedback = _feedback;
    final look = widget.loading
        ? _MarkLook.loading(
            theme,
            framed: isFramed && scope.style == StratumStepStyle.icon,
          )
        : feedback != null
        ? _MarkLook.feedback(theme, scope.size, feedback)
        : _MarkLook.of(
            theme,
            scope.style,
            widget.status,
            colored: scope.colored,
            isFramed: isFramed,
          );
    final side = metrics.markSide;
    final mark = ContainerLayout(
      key: const ValueKey('step-mark'),
      style: WidgetStyle(
        opacity: widget.status == StratumStepStatus.disabled
            ? _disabledOpacity
            : null,
        width: side,
        height: side,
        alignment: Alignment.center,
        backgroundColor: look.fill,
        border: look.stroke == null
            ? null
            : Border.all(color: look.stroke!, width: look.strokeWidth),
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      child: _markContent(context, scope, metrics, look),
    );
    return AnimatedSwitcher(
      duration: _motionDuration(context, theme),
      switchInCurve: Curves.easeInOutSine,
      switchOutCurve: Curves.easeInOutSine,
      child: KeyedSubtree(key: ValueKey(_markFace), child: mark),
    );
  }

  /// What the mark shows, as `loading`, a feedback state, or a status: a
  /// change of it swaps the mark.
  Object get _markFace =>
      widget.loading ? _loadingFace : _feedback ?? widget.status;

  /// The feedback the mark shows: only warning and negative, since a release
  /// build strips the constructor assert that keeps the others out.
  FeedbackState? get _feedback => shownStepFeedback(widget.feedbackState);

  /// The theme's `normal` duration, none while `context.reducesMotion` is
  /// true.
  Duration _motionDuration(BuildContext context, StratumTheme theme) =>
      context.reducesMotion
      ? Duration.zero
      : theme.animation.normal.duration ?? Duration.zero;

  Widget? _markContent(
    BuildContext context,
    StepsScope scope,
    StratumStepsMetrics metrics,
    _MarkLook look,
  ) {
    final style = scope.style;
    if (widget.loading) {
      return StratumSpinnerIndeterminate(
        customSize: math.min(metrics.markSide, _iconSide),
      );
    }
    final feedback = _feedback;
    if (feedback != null) {
      return ExcludeSemantics(
        child: _unclipped(
          context,
          feedback.isWarning ? _warningGlyph : _negativeGlyph,
          look.ink,
          fontSize: math.min(metrics.markSide, _glyphSize),
        ),
      );
    }
    final keepsIcon = style == StratumStepStyle.icon;
    if (widget.status == StratumStepStatus.completed && !keepsIcon) {
      return OverflowBox(
        maxWidth: _checkSize(style),
        maxHeight: _checkSize(style),
        child: ExcludeSemantics(
          child: Icon(
            StratumIcons.check,
            size: _checkSize(style),
            color: look.ink,
          ),
        ),
      );
    }
    return switch (style) {
      StratumStepStyle.dot => null,
      StratumStepStyle.number => _unclipped(
        context,
        '${scope.index + 1}',
        look.ink,
        fontSize: _glyphSize,
      ),
      StratumStepStyle.icon => ExcludeSemantics(
        child: IconTheme(
          data: IconThemeData(
            color: look.ink,
            size: math.min(metrics.markSide, _iconSide),
          ),
          child: widget.icon ?? const Icon(StratumIcons.chatCircleText),
        ),
      ),
    };
  }

  /// Draws [text] centered on the mark at a fixed [fontSize], whatever the
  /// mark's side or the text scale, so the glyph is never cut by the mark box.
  Widget _unclipped(
    BuildContext context,
    String text,
    Color ink, {
    required double fontSize,
  }) => OverflowBox(
    maxWidth: double.infinity,
    maxHeight: double.infinity,
    child: Text(
      text,
      softWrap: false,
      textScaler: TextScaler.noScaling,
      style: StratumTextStyle.body.s14.semiBold
          .build(context)
          .copyWith(color: ink, fontSize: fontSize, height: 1),
    ),
  );

  double _checkSize(StratumStepStyle style) =>
      style == StratumStepStyle.number ? _numberCheckSize : _dotCheckSize;

  Widget _connector(
    BuildContext context,
    StratumTheme theme,
    StepsScope scope,
    StratumStepsMetrics metrics,
  ) {
    final isHorizontal = scope.axis == Axis.horizontal;
    final color = widget.status == StratumStepStatus.completed
        ? _passedColor(theme, scope.colored)
        : theme.color.border.defaults.normal;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: color),
        duration: _motionDuration(context, theme),
        curve: Curves.easeInOutSine,
        builder: (context, shown, _) => ContainerLayout(
          key: const ValueKey('step-connector'),
          style: WidgetStyle(
            width: isHorizontal ? null : metrics.connectorThickness,
            height: isHorizontal ? metrics.connectorThickness : null,
            backgroundColor: shown,
          ),
        ),
      ),
    );
  }
}

Color _passedColor(StratumTheme theme, bool colored) => colored
    ? theme.color.icon.color.brand
    : theme.color.background.defaults.normalInverse;

const double _disabledOpacity = 0.5;

const Object _loadingFace = 'loading';

/// The width of every ring a mark draws; the theme's border tokens stop at
/// 1.5, and Figma draws these rings 2 px wide.
const double _ringWidth = 2;

/// The side of the icon a mark shows, at most.
const double _iconSide = 24;

/// The font size of a number or feedback glyph, at most.
const double _glyphSize = 14;

const String _warningGlyph = '!';

const String _negativeGlyph = '\u2717';

const double _numberCheckSize = 16;

const double _dotCheckSize = 14;

/// The colors one mark draws: its [fill], its ring [stroke] of [strokeWidth],
/// and the [ink] of its number, icon, or check.
class _MarkLook {
  const new({this.fill, this.stroke, this.strokeWidth = 0, required this.ink});

  /// The look of a mark of [style] and [status]; [isFramed] is true for the
  /// icon mark that sits in a filled disc.
  static _MarkLook of(
    StratumTheme theme,
    StratumStepStyle style,
    StratumStepStatus status, {
    required bool colored,
    required bool isFramed,
  }) => switch (style) {
    StratumStepStyle.number => _number(theme, status, colored),
    StratumStepStyle.icon =>
      isFramed
          ? _framedIcon(theme, status, colored)
          : _bareIcon(theme, status, colored),
    StratumStepStyle.dot => _dot(theme, status, colored),
  };

  /// The look of a loading mark: a surface disc when [framed], else bare.
  static _MarkLook loading(StratumTheme theme, {required bool framed}) =>
      _MarkLook(
        fill: framed ? theme.color.background.defaults.surface : null,
        ink: theme.color.icon.defaults.primary,
      );

  /// The look of a mark that shows a warning or negative [feedback]: the
  /// glyph in the feedback text color, or from the large size up on a disc of
  /// the feedback background color.
  static _MarkLook feedback(
    StratumTheme theme,
    WidgetSize size,
    FeedbackState feedback,
  ) {
    final color = theme.color;
    if (size >= WidgetSize.large) {
      return _MarkLook(
        fill: feedback.isWarning
            ? color.background.color.warning
            : color.background.color.negative,
        ink: color.text.defaults.primaryOnColor,
      );
    }
    return _MarkLook(
      ink: feedback.isWarning
          ? color.text.color.warning
          : color.text.color.negative,
    );
  }

  static _MarkLook _number(
    StratumTheme theme,
    StratumStepStatus status,
    bool colored,
  ) {
    final color = theme.color;
    final accent = colored
        ? color.text.color.brand
        : color.text.defaults.primary;
    return switch (status) {
      StratumStepStatus.current => _MarkLook(
        fill: color.background.control.input,
        stroke: accent,
        strokeWidth: _ringWidth,
        ink: accent,
      ),
      StratumStepStatus.completed => _MarkLook(
        fill: colored
            ? color.icon.color.brand
            : color.background.defaults.normalInverse,
        ink: colored
            ? color.icon.defaults.primaryOnColor
            : color.text.defaults.primaryInverse,
      ),
      StratumStepStatus.incomplete || StratumStepStatus.disabled => _MarkLook(
        fill: color.background.control.input,
        stroke: color.border.defaults.normal,
        strokeWidth: _ringWidth,
        ink: color.text.defaults.secondary,
      ),
    };
  }

  static _MarkLook _framedIcon(
    StratumTheme theme,
    StratumStepStatus status,
    bool colored,
  ) {
    final color = theme.color;
    return switch (status) {
      StratumStepStatus.current => _MarkLook(
        fill: colored
            ? color.background.subtle.blue
            : color.background.defaults.surface,
        ink: colored ? color.icon.color.brand : color.icon.defaults.primary,
      ),
      StratumStepStatus.completed => _MarkLook(
        fill: colored
            ? color.icon.color.brand
            : color.background.defaults.normalInverse,
        ink: colored
            ? color.icon.defaults.primaryOnColor
            : color.icon.defaults.primaryInverse,
      ),
      StratumStepStatus.incomplete || StratumStepStatus.disabled => _MarkLook(
        fill: color.background.defaults.surface,
        ink: color.icon.defaults.secondary,
      ),
    };
  }

  static _MarkLook _bareIcon(
    StratumTheme theme,
    StratumStepStatus status,
    bool colored,
  ) {
    final icon = theme.color.icon;
    return _MarkLook(
      ink: switch (status) {
        StratumStepStatus.incomplete => icon.defaults.tertiary,
        StratumStepStatus.current => icon.defaults.primary,
        StratumStepStatus.completed =>
          colored ? icon.color.brand : icon.defaults.primary,
        StratumStepStatus.disabled => icon.defaults.secondary,
      },
    );
  }

  static _MarkLook _dot(
    StratumTheme theme,
    StratumStepStatus status,
    bool colored,
  ) {
    final color = theme.color;
    final accent = colored
        ? color.text.color.brand
        : color.text.defaults.primary;
    return switch (status) {
      StratumStepStatus.current => _MarkLook(
        stroke: accent,
        strokeWidth: _ringWidth,
        ink: accent,
      ),
      StratumStepStatus.completed => _MarkLook(ink: accent),
      StratumStepStatus.incomplete || StratumStepStatus.disabled => _MarkLook(
        fill: color.border.defaults.normal,
        ink: accent,
      ),
    };
  }

  final Color? fill;
  final Color? stroke;
  final double strokeWidth;
  final Color ink;
}
