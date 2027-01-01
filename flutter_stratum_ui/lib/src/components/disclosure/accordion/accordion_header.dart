/// @docImport 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf, reverseDurationOf;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/bent_radius.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The turn of the closed caret, a quarter turn from pointing down toward the
/// end of the text.
const double _closedTurns = 0.25;

/// The header row of a [StratumAccordion]: the caret, the optional icon, the
/// label with its helper text, and the helper text at the end.
///
/// Draws the row from lengths and colors the accordion resolves; it reads no
/// style or size of its own. It is the section's one tap surface, and it
/// turns the caret on the theme's default motion level.
class AccordionHeader extends StatefulWidget {
  const new({
    super.key,
    required this.label,
    required this.expanded,
    required this.caretSide,
    required this.minHeight,
    required this.inset,
    required this.labelColor,
    required this.iconColor,
    required this.helperColor,
    required this.radius,
    this.hoverColor,
    this.pressColor,
    this.forcedState = FullWidgetState.normal,
    this.expandedLabel,
    this.collapsedLabel,
    this.loadingLabel,
    this.helperText,
    this.helperEndText,
    this.icon,
    this.loading = false,
    this.themeMode,
    required this.onToggle,
    required this.metrics,
  });

  final String label;
  final String? helperText;
  final String? helperEndText;
  final Widget? icon;
  final StratumAccordionMetrics metrics;
  final bool expanded;
  final StratumAccordionCaretSide caretSide;

  /// The least height of the row.
  final double minHeight;

  /// The space before the first and after the last part.
  final double inset;

  final Color labelColor;
  final Color iconColor;
  final Color helperColor;

  /// Runs on a tap, a click, Enter, or Space.
  final VoidCallback onToggle;

  /// The corner radius of the hover overlay and the focus ring.
  final double radius;

  /// The overlay while the pointer rests on the header; null draws none.
  final Color? hoverColor;

  /// The overlay while the header is pressed; null draws none.
  final Color? pressColor;

  /// Whether the spinner shows at the header end.
  final bool loading;

  /// The hover or press the header draws without a pointer: a look only.
  final FullWidgetState forcedState;

  /// The theme mode of the spinner's arc; null follows the app's.
  final ThemeMode? themeMode;

  /// The screen reader's name for the open state; null reads the built-in.
  final String? expandedLabel;

  /// The screen reader's name for the closed state; null reads the built-in.
  final String? collapsedLabel;

  /// The screen reader's name for the busy state; null reads the built-in.
  final String? loadingLabel;

  @override
  State<AccordionHeader> createState() => _AccordionHeaderState();
}

class _AccordionHeaderState extends State<AccordionHeader>
    with SingleTickerProviderStateMixin {
  /// 0 closed, 1 open; forward over the show duration, reverse over the hide
  /// duration of the theme's default level, as the body's `Show` runs.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  );

  /// The theme's default curve, kept current by [didChangeDependencies].
  late final CurveTween _curve = CurveTween(curve: curveOf(_defaultStyle));
  late final Animation<double> _progress = _controller.drive(_curve);

  late final _states = WidgetStatesController(_forcedStates);

  /// The states the `state` prop forces: the overlay shows them until the
  /// pointer's own value of one changes.
  Set<WidgetState> get _forcedStates => {
    if (widget.forcedState == FullWidgetState.hovered) WidgetState.hovered,
    if (widget.forcedState == FullWidgetState.pressed) WidgetState.pressed,
  };

  late AnimationStyle _fast;

  bool _reduced = false;

  AnimationStyle get _defaultStyle =>
      (StratumThemeApplication.maybeOf(context)?.animation ??
              StratumAnimation.packageDefault)
          .defaultStyle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final style = _defaultStyle;
    _controller
      ..duration = durationOf(style)
      ..reverseDuration = reverseDurationOf(style);
    _curve.curve = curveOf(style);
    _fast =
        (StratumThemeApplication.maybeOf(context)?.animation ??
                StratumAnimation.packageDefault)
            .fast;
    _reduced = context.reducesMotion;
    if (_reduced && _controller.isAnimating) _jump();
  }

  @override
  void didUpdateWidget(AccordionHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final (forced, state) in [
      (FullWidgetState.hovered, WidgetState.hovered),
      (FullWidgetState.pressed, WidgetState.pressed),
    ]) {
      final was = oldWidget.forcedState == forced;
      final now = widget.forcedState == forced;
      if (was != now) _states.update(state, now);
    }
    if (widget.expanded == oldWidget.expanded) return;
    if (_reduced) {
      _jump();
    } else if (widget.expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _jump() => _controller.value = widget.expanded ? 1 : 0;

  @override
  void dispose() {
    _states.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final state = widget.expanded
        ? widget.expandedLabel ?? labels.expanded
        : widget.collapsedLabel ?? labels.collapsed;
    final hint = [widget.helperText, widget.helperEndText].nonNulls.join('\n');
    final leading = widget.caretSide == StratumAccordionCaretSide.start;
    final caret = _caret(context);
    final busy = widget.loadingLabel ?? labels.loadingLabel;
    final disabled = StratumDisabledScope.of(context);
    final shape = BorderRadius.vertical(
      top: Radius.circular(widget.radius),
      bottom: Radius.circular(widget.expanded ? 0 : widget.radius),
    );
    final modalShape = ModalShapeScope.maybeOf(context);
    return StratumInkWell(
      onTap: widget.onToggle,
      borderRadius: shape,
      statesController: _states,
      disabledPressAnimation: true,
      semantics: SemanticsProperties(
        label: widget.label,
        hint: hint.isEmpty ? null : hint,
        value: state,
        expanded: widget.expanded,
      ),
      child: ListenableBuilder(
        listenable: _states,
        builder: (context, child) => TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: _overlay(_states.value, disabled)),
          duration: durationOf(_fast),
          curve: curveOf(_fast),
          builder: (context, color, child) {
            final decoration = BoxDecoration(color: color, borderRadius: shape);
            if (modalShape == null) {
              return DecoratedBox(decoration: decoration, child: child);
            }
            // Inside a modal layout the fill measures its own box, so it
            // bends as the accordion box around it does.
            return BentRadius(
              scope: modalShape,
              child: BentDecoratedBox(decoration: decoration, child: child),
            );
          },
          child: child,
        ),
        child: RowLayout(
          style: WidgetStyle(
            minHeight: widget.minHeight,
            padding: SpaceDirectional.insetOnly(
              start: widget.inset,
              end: widget.inset,
              top: widget.metrics.headerPadding,
              bottom: widget.metrics.headerPadding,
            ),
          ),
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: widget.metrics.headerGap,
          children: [
            if (leading) caret,
            if (widget.icon != null) _icon(),
            Expanded(child: ExcludeSemantics(child: _texts(context))),
            if (widget.loading) _spinner(busy),
            if (!leading) caret,
          ],
        ),
      ),
    );
  }

  /// The overlay the header draws in [states]: none while disabled.
  Color _overlay(Set<WidgetState> states, bool disabled) {
    const none = Color(0x00000000);
    if (disabled) return none;
    if (states.contains(WidgetState.pressed)) return widget.pressColor ?? none;
    if (states.contains(WidgetState.hovered)) return widget.hoverColor ?? none;
    return none;
  }

  /// A caret that always points down, turned a quarter toward the end of the
  /// text while closed; it mirrors with the text direction.
  Widget _caret(BuildContext context) {
    final closed = Directionality.of(context) == TextDirection.ltr
        ? -_closedTurns
        : _closedTurns;
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.metrics.caretBox,
        height: widget.metrics.caretFrame,
        child: Center(
          child: RotationTransition(
            turns: _progress.drive(Tween<double>(begin: closed, end: 0)),
            child: StratumCaret(
              customSize: widget.metrics.caretBox,
              customColor: widget.iconColor,
            ),
          ),
        ),
      ),
    );
  }

  /// The busy mark and the live region that announces it; the arc adds no
  /// node of its own.
  Widget _spinner(String busyLabel) => Semantics(
    container: true,
    liveRegion: true,
    label: busyLabel,
    child: StratumSpinnerIndeterminate(
      customSize: widget.metrics.spinnerBox,
      themeMode: widget.themeMode,
    ),
  );

  Widget _icon() => ExcludeSemantics(
    child: SizedBox.square(
      dimension: widget.metrics.iconSide,
      child: IconTheme.merge(
        data: IconThemeData(
          color: widget.iconColor,
          size: widget.metrics.iconSide,
        ),
        child: widget.icon!,
      ),
    ),
  );

  /// The label with its helper text, and the helper text at the end: the
  /// end text sits at the far end of the row's width and moves under the
  /// texts, wrapping inside the width, when the two do not fit side by side.
  Widget _texts(BuildContext context) {
    final end = widget.helperEndText;
    return WrapLayout(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.start,
      gap: widget.metrics.headerGap,
      children: [_labels(context), if (end != null) _helperEnd(context)],
    );
  }

  Widget _labels(BuildContext context) {
    final labelStyle = StratumTextStyle.body
        .copyWith(fontSize: widget.metrics.labelSize)
        .semiBold
        .color(widget.labelColor);
    final helperStyle = StratumTextStyle.body
        .copyWith(fontSize: widget.metrics.helperSize)
        .regular
        .color(widget.helperColor);
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: widget.metrics.labelHelperGap,
      children: [
        Text(widget.label, style: labelStyle.build(context)),
        if (widget.helperText != null)
          OwnTextLines(
            child: Text(widget.helperText!, style: helperStyle.build(context)),
          ),
      ],
    );
  }

  Widget _helperEnd(BuildContext context) {
    final style = StratumTextStyle.table
        .copyWith(fontSize: widget.metrics.helperEndSize)
        .regular
        .color(widget.helperColor);
    return OwnTextLines(
      child: Text(widget.helperEndText!, style: style.build(context)),
    );
  }
}
