/// @docImport 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
library;

import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_steps_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/premultiplied_color_tween.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps_scope.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// One step of a [StratumSteps]: a mark that shows its [status], the connector
/// to the next step, and a [title].
///
/// A step reads its axis, size, and position from the [StratumSteps] above
/// it, so it only draws inside one.
///
/// The mark shows `loading` first, then a warning or negative `feedbackState`,
/// then the [status]; the connector follows the [status] alone. A warning or
/// negative step shows its own [icon] in the feedback color under the icon
/// style and a filled warning-circle or x-circle icon under the number and
/// dot styles.
/// `feedbackState` supports only warning and negative: a debug build asserts
/// on info and positive.
///
/// A change of [status], `loading`, or `feedbackState` crossfades the mark and
/// recolors the connector over the theme's `normal` duration, and shows at
/// once while `context.reducesMotion` is true.
///
/// A step with [onPressed] reads as one button with the step's label, takes
/// focus in step order, and takes a tap, Enter, or Space; a step without it
/// adds no tab stop and reads as a list item only.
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
    super.feedbackState,
    super.loading,
    this.onPressed,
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
  ///
  /// Required under the icon style with a warning or negative `feedbackState`,
  /// to name the problem: a debug build asserts without it.
  final String? description;

  /// A widget shown under the text, as wide as the text column; null draws
  /// nothing. It sits outside the press target, so a control in it takes its
  /// own press.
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

  /// Called when the step is pressed; null makes a display-only step.
  ///
  /// The step takes a tap, focus, Enter, and Space only when this is set, and
  /// a disabled or loading step stays inert. The press covers the mark and
  /// text, not [content], and a screen reader reads the step as one button.
  final VoidCallback? onPressed;

  @override
  State<StratumStep> createState() => _StratumStepState();
}

class _StratumStepState extends State<StratumStep> {
  @override
  Widget build(BuildContext context) {
    final scope = StepsScope.of(context);
    assert(
      scope.style != StratumStepStyle.icon ||
          _feedback == null ||
          (widget.description?.trim().isNotEmpty ?? false),
      'StratumStep.description must name the problem of an icon-style step '
      'with a warning or negative feedbackState.',
    );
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
    final isPressable = widget.onPressed != null;
    final label = _semanticsLabel(context, scope);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.listItem,
      label: isPressable ? null : label,
      child: _body(
        theme,
        scope,
        metrics,
        mark,
        connector,
        texts,
        isPressable ? SemanticsProperties(label: label) : null,
      ),
    );
  }

  /// The press of the step's own parts; null while [StratumStep.onPressed]
  /// is null, so a display-only step builds no tap surface.
  Interaction? get _interaction => widget.onPressed == null
      ? null
      : Interaction(
          onTap: widget.onPressed,
          disabled:
              widget.status == StratumStepStatus.disabled || widget.loading,
        );

  Widget _body(
    StratumTheme theme,
    StepsScope scope,
    StratumStepsMetrics metrics,
    Widget mark,
    Widget? connector,
    Widget texts,
    SemanticsProperties? buttonSemantics,
  ) {
    final content = widget.content;
    // The surface styles never animate: their size and padding follow the
    // mark, which resizes at once.
    // The surface's own box meets the platform's tap target, so the tap
    // surface has no growth left to center the text and the mark with.
    final target = widget.onPressed == null
        ? null
        : TapTargetSize.currentMinimum.height;
    final contentBox = content == null
        ? null
        : ContainerLayout(
            style: const WidgetStyle(width: double.infinity),
            child: content,
          );
    if (scope.axis == Axis.horizontal) {
      return ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColumnLayout(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            gap: metrics.rowGap,
            style: WidgetStyle(
              minHeight: target,
              animationStyle: AnimationStyle.noAnimation,
            ),
            interaction: _interaction,
            semantics: buttonSemantics,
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
          ),
          if (contentBox != null)
            ContainerLayout(
              style: WidgetStyle(
                padding: SpaceDirectional.insetOnly(
                  top: metrics.textGap,
                  end: theme.space.lg,
                ),
              ),
              child: contentBox,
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
    final textStart = metrics.markSide + metrics.markGap;
    return StackLayout(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          top: 0,
          bottom: 0,
          start: 0,
          width: metrics.markSide,
          child: markColumn,
        ),
        ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          style: WidgetStyle(
            minHeight: metrics.markSide + theme.space.xs5,
            padding: SpaceDirectional.insetOnly(
              bottom: scope.isLast ? 0 : theme.space.lg,
            ),
          ),
          children: [
            ContainerLayout(
              style: WidgetStyle(
                minHeight: target == null
                    ? null
                    : math.max(metrics.markSide, target),
                padding: SpaceDirectional.insetOnly(
                  start: textStart,
                  top: metrics.textInset,
                ),
                animationStyle: AnimationStyle.noAnimation,
              ),
              interaction: _interaction,
              semantics: buttonSemantics,
              child: texts,
            ),
            if (contentBox != null)
              ContainerLayout(
                style: WidgetStyle(
                  padding: SpaceDirectional.insetOnly(
                    start: textStart,
                    top: metrics.textGap,
                  ),
                ),
                child: contentBox,
              ),
          ],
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
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: metrics.textGap,
      children: [
        if (subtitle != null)
          OwnTextLines(
            child: ExcludeSemantics(
              child: Text(
                subtitle,
                style: StratumTextStyle.body.s12.regular.colorSecondary.build(
                  context,
                ),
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
          OwnTextLines(
            child: ExcludeSemantics(
              child: Text(
                description,
                style: StratumTextStyle.type(metrics.descriptionType)
                    .copyWith(fontSize: metrics.descriptionSize)
                    .regular
                    .colorPrimary
                    .build(context),
              ),
            ),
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
        ? _MarkLook.feedback(theme, scope.size, scope.style, feedback)
        : _MarkLook.of(
            theme,
            scope.style,
            widget.status,
            colored: scope.colored,
            isFramed: isFramed,
          );
    final side = metrics.markSide;
    final hasSlot =
        scope.style == StratumStepStyle.dot &&
        scope.axis == Axis.horizontal &&
        _showsSign;
    final mark = ContainerLayout(
      key: const ValueKey('step-mark'),
      style: WidgetStyle(
        opacity: widget.status == StratumStepStatus.disabled
            ? _disabledOpacity
            : null,
        width: hasSlot ? math.max(side, _dotSignSize) : side,
        height: side,
        alignment: Alignment.center,
        backgroundColor: look.fill,
        border: look.stroke == null
            ? null
            : Border.all(color: look.stroke!, width: look.strokeWidth),
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      child: _markContent(context, theme, scope, metrics, look),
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
    StratumTheme theme,
    StepsScope scope,
    StratumStepsMetrics metrics,
    _MarkLook look,
  ) {
    final style = scope.style;
    if (widget.loading) {
      final side = style == StratumStepStyle.dot
          ? _dotSpinnerSize
          : math.min(metrics.markSide, _iconSide);
      return OverflowBox(
        maxWidth: side,
        maxHeight: side,
        child: StratumSpinnerIndeterminate(customSize: side),
      );
    }
    final feedback = _feedback;
    if (feedback != null) {
      return style == StratumStepStyle.icon
          ? _iconMark(metrics, look)
          : _sign(
              feedback.isWarning
                  ? PhosphorIconsFill.warningCircle
                  : PhosphorIconsFill.xCircle,
              look.ink,
              size: _signSize(style),
            );
    }
    final keepsIcon = style == StratumStepStyle.icon;
    if (widget.status == StratumStepStatus.completed && !keepsIcon) {
      return _sign(
        PhosphorIconsFill.checkCircle,
        look.ink,
        size: _signSize(style),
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
      StratumStepStyle.icon => _completedIconMark(theme, scope, metrics, look),
    };
  }

  /// The icon mark, with the completed badge on a completed step whose icon
  /// is not framed in a disc.
  Widget _completedIconMark(
    StratumTheme theme,
    StepsScope scope,
    StratumStepsMetrics metrics,
    _MarkLook look,
  ) {
    final icon = _iconMark(metrics, look);
    final isFramed = metrics.markSide > _iconSide;
    return widget.status == StratumStepStatus.completed && !isFramed
        ? _withBadge(icon, theme, scope)
        : icon;
  }

  /// Puts a check badge on the bottom-end corner of [icon]; its ring takes
  /// the background color, so it cuts the badge out of the icon.
  Widget _withBadge(Widget icon, StratumTheme theme, StepsScope scope) {
    final isMedium = scope.size >= WidgetSize.medium;
    final checkSize = isMedium ? _mediumBadgeCheck : _smallBadgeCheck;
    final ink = scope.colored
        ? theme.color.icon.color.positive
        : theme.color.text.defaults.primary;
    return StackLayout(
      clipBehavior: Clip.none,
      children: [
        icon,
        PositionedDirectional(
          end: 0,
          bottom: 0,
          child: ContainerLayout(
            key: const ValueKey('step-badge'),
            style: WidgetStyle(
              width: isMedium ? _mediumBadgeSide : _smallBadgeSide,
              height: isMedium ? _mediumBadgeSide : _smallBadgeSide,
              alignment: Alignment.center,
              backgroundColor: theme.color.background.defaults.normal,
              borderRadius: BorderRadius.circular(theme.radius.full),
            ),
            child: Icon(
              PhosphorIconsFill.checkCircle,
              size: checkSize,
              color: ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _iconMark(StratumStepsMetrics metrics, _MarkLook look) =>
      ExcludeSemantics(
        child: IconTheme(
          data: IconThemeData(
            color: look.ink,
            size: math.min(metrics.markSide, _iconSide),
          ),
          child: widget.icon ?? const Icon(PhosphorIconsRegular.chatCircleText),
        ),
      );

  /// Draws [sign] centered on the mark at [size], never clipped by the mark
  /// box; an icon, so the theme font cannot change it.
  Widget _sign(IconData sign, Color ink, {required double size}) => OverflowBox(
    maxWidth: size,
    maxHeight: size,
    child: ExcludeSemantics(
      child: Icon(sign, size: size, color: ink),
    ),
  );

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
      style: StratumTextStyle.body.s14.semiBold.colorPrimary
          .build(context)
          .copyWith(color: ink, fontSize: fontSize, height: 1),
    ),
  );

  double _signSize(StratumStepStyle style) =>
      style == StratumStepStyle.number ? _numberSignSize : _dotSignSize;

  /// Whether the mark draws a sign or the spinner rather than a plain dot,
  /// number, or icon.
  bool get _showsSign =>
      widget.loading ||
      _feedback != null ||
      widget.status == StratumStepStatus.completed;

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
        tween: PremultipliedColorTween(end: color),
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

/// The font size of a number, at most.
const double _glyphSize = 14;

/// The side of the completed badge's ring on a medium icon step, and of the
/// check inside it.
const double _mediumBadgeSide = 12;
const double _mediumBadgeCheck = 8;

/// The side of the completed badge's ring on a small icon step, and of the
/// check inside it.
const double _smallBadgeSide = 8;
const double _smallBadgeCheck = 6;

/// The side of a completed, warning, or negative sign on the number style.
const double _numberSignSize = 16;

/// The side of a sign on the dot style, and of the slot a horizontal dot step
/// with a sign or spinner takes.
const double _dotSignSize = 14;

/// The side of a dot step's spinner, drawn past the dot.
const double _dotSpinnerSize = 16;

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

  /// The look of a mark of [style] that shows a warning or negative
  /// [feedback]: from the large size up, on a disc of the feedback background
  /// color with the on-color ink; below it, bare in the feedback color of the
  /// icon under the icon style and of the text under the other styles.
  static _MarkLook feedback(
    StratumTheme theme,
    WidgetSize size,
    StratumStepStyle style,
    FeedbackState feedback,
  ) {
    final color = theme.color;
    final isIcon = style == StratumStepStyle.icon;
    if (size >= WidgetSize.large) {
      return _MarkLook(
        fill: feedback.isWarning
            ? color.background.color.warning
            : color.background.color.negative,
        ink: isIcon
            ? color.icon.defaults.primaryOnColor
            : color.text.defaults.primaryOnColor,
      );
    }
    return _MarkLook(
      ink: switch ((isIcon, feedback.isWarning)) {
        (true, true) => color.icon.color.warning,
        (true, false) => color.icon.color.negative,
        (false, true) => color.text.color.warning,
        (false, false) => color.text.color.negative,
      },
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
