/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/right_checkbox.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_disabled_opacity.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionRowScope;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person tick one option on, off, or partly on, with no label of
/// its own, for table cells, data grids, and custom option layouts.
///
/// Draws the Figma Checkbox: one of two [StratumFieldStyle]s at the three
/// sizes [StratumCheckboxMetrics] holds. A widget size the three lack takes
/// the nearest step. A tap, Enter, or Space calls [onChanged] through the tap
/// surface of [StratumInkWell], which brings the focus ring and a target
/// grown to the platform minimum around the drawn box; the box itself keeps
/// its Figma size.
///
/// ## Use when
///
/// - A table cell, data grid, or toolbar row needs a tick box and the row
///   itself names the option
/// - A custom option layout needs the box alone
///
/// ## Don't use when
///
/// - The option needs a visible text label; use [StratumLeftCheckbox] or
///   [StratumRightCheckbox] instead
/// - Several options answer one question, or the setting applies at once; use
///   [StratumCheckboxGroup] or [StratumToggle] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one node, with checked,
///   unchecked, or mixed, and enabled or not; give the option in words, such
///   as "Select Invoice 42", since no text shows
/// - Reads as not enabled and takes no input and no Tab stop while
///   [onChanged] is null or [disabled] is true
/// - Keeps its drawn size at any text scale, since it holds no text
/// - Honors reduced motion by showing the end look of a change at once
class StratumCheckbox extends StratumStatefulWidget {
  const new({
    super.key,
    required this.value,
    this.semanticLabel,
    super.feedbackState,
    this.style = StratumFieldStyle.outline,
    super.size,
    this.customSize,
    super.state,
    super.disabled,
    super.themeMode,
    required this.onChanged,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != null && semanticLabel != '',
         'StratumCheckbox.semanticLabel must not be null or empty: a box '
         'shows no text, so a screen reader reads this as its name.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// Whether the box is checked: true draws the checkmark, false an empty
  /// box, and null the mixed dash. Only the caller sets null.
  final bool? value;

  /// The option in words, read by a screen reader as the box's name. Must
  /// not be null or empty: a debug build asserts.
  final String? semanticLabel;

  /// The Figma look of the fill, border, and marks.
  final StratumFieldStyle style;

  /// The side in logical px of both axes; null draws the step. The marks
  /// keep the size of the largest step whose box fits it.
  final double? customSize;

  /// Called with the new value on a tap, Enter, or Space: true from false or
  /// null, false from true. Null leaves the box read-only: it draws the
  /// disabled look, takes no input, and reads as not enabled.
  final ValueChanged<bool?>? onChanged;

  /// This box's own colors, over the theme's; null draws the themed look.
  /// A set color shows in every state.
  final StratumCheckboxCustomStyle? customStyle;

  /// This box's own side and mark sizes, over the step's; null draws the
  /// step's. A [customSize] sets the side over it.
  final StratumCheckboxMetrics? metrics;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  State<StratumCheckbox> createState() => _StratumCheckboxState();
}

/// The look a box draws; the first match of the state wins.
enum _Face { disabled, negative, pressed, hovered, normal }

class _StratumCheckboxState extends State<StratumCheckbox> {
  /// The steps [StratumCheckboxMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The thickness of the mixed dash, the same at every step.
  static const double _dashThickness = 2;

  bool _hovered = false;
  bool _pressed = false;

  bool get _isOutline => widget.style == StratumFieldStyle.outline;

  bool get _isChecked => widget.value == true;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumCheckboxMetrics.of(step).side,
      steps: _steps,
      square: true,
    );
    final metrics = widget.metrics ?? StratumCheckboxMetrics.of(fit.step);
    final side = fit.height ?? metrics.side;
    final face = _faceOf(context);
    final animation = context.reducesMotion
        ? AnimationStyle.noAnimation
        : theme.animation.micro;
    final value = widget.value;
    final markColor = widget.customStyle?.markColor;
    final ownsSurface = SelectionRowScope.maybeOf(context) == null;
    // The Align loosens a tight parent, which would stretch the box off its
    // side, and shrinks to the box when the parent is loose.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ContainerLayout(
        style: WidgetStyle(
          width: side,
          height: side,
          alignment: Alignment.center,
          borderRadius: BorderRadius.circular(_radiusOf(theme, fit.step)),
          backgroundColor: _fill(theme.color, face),
          border: _border(theme, face),
          opacity: face == _Face.disabled ? _disabledOpacity : null,
          animationStyle: animation,
        ),
        interaction: ownsSurface
            ? Interaction(
                onTap: widget.onChanged == null ? null : _toggle,
                disabled: widget.disabled,
                disabledPressAnimation: true,
                mouseCursor: widget.onChanged == null
                    ? SystemMouseCursors.forbidden
                    : null,
                themeMode: widget.themeMode,
                onHover: (hovered) => _track(hovered: hovered),
                onHighlightChanged: (pressed) => _track(pressed: pressed),
              )
            : null,
        semantics: SemanticsProperties(
          label: widget.semanticLabel,
          checked: value ?? false,
          mixed: value == null,
          enabled: widget.onChanged == null ? false : null,
        ),
        child: StackLayout(
          alignment: Alignment.center,
          children: [
            _fade(
              visible: value == true,
              animation: animation,
              child: CustomPaint(
                size: Size(metrics.markWidth, metrics.markHeight),
                painter: _CheckPainter(
                  color: markColor ?? _checkColor(theme.color, face),
                ),
              ),
            ),
            ContainerLayout(
              style: WidgetStyle(
                width: metrics.mixedLength,
                height: _dashThickness,
                borderRadius: BorderRadius.circular(_dashThickness / 2),
                backgroundColor:
                    markColor ??
                    (face == _Face.disabled
                        ? theme.color.icon.defaults.tertiary
                        : theme.color.icon.defaults.primary),
                opacity: value == null ? 1 : 0,
                animationStyle: animation,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Records the pointer's hover and press, and rebuilds only on a change.
  void _track({bool? hovered, bool? pressed}) {
    final nextHovered = hovered ?? _hovered;
    final nextPressed = pressed ?? _pressed;
    if (nextHovered == _hovered && nextPressed == _pressed) return;
    setState(() {
      _hovered = nextHovered;
      _pressed = nextPressed;
    });
  }

  void _toggle() => widget.onChanged?.call(widget.value != true);

  /// The face to draw. A box that cannot take input draws the disabled look
  /// unless an ancestor already fades it, which then shows the one disabled
  /// look over the normal one.
  _Face _faceOf(BuildContext context) {
    final blocked =
        widget.disabled ||
        widget.onChanged == null ||
        StratumDisabledScope.of(context);
    if (blocked && !StratumDisabled.fadesOf(context)) return _Face.disabled;
    if (widget.feedbackState?.isNegative ?? false) return _Face.negative;
    final row = SelectionRowScope.maybeOf(context);
    if (_pressed ||
        (row?.pressed ?? false) ||
        widget.state == FullWidgetState.pressed) {
      return _Face.pressed;
    }
    if (_hovered ||
        (row?.hovered ?? false) ||
        widget.state == FullWidgetState.hovered) {
      return _Face.hovered;
    }
    return _Face.normal;
  }

  /// [child] shown at full opacity while [visible], else hidden, faded
  /// through the style change.
  Widget _fade({
    required bool visible,
    required AnimationStyle animation,
    required Widget child,
  }) => ContainerLayout(
    style: WidgetStyle(opacity: visible ? 1 : 0, animationStyle: animation),
    child: child,
  );

  /// The corner radius of [step]: the theme's `radius.2xs` at the small
  /// step, its `radius.xs` at every larger one.
  double _radiusOf(StratumTheme theme, WidgetSize step) => switch (step) {
    WidgetSize.extraTiny => theme.radius.xs2,
    WidgetSize.tiny => theme.radius.xs2,
    WidgetSize.small => theme.radius.xs2,
    WidgetSize.medium => theme.radius.xs,
    WidgetSize.large => theme.radius.xs,
    WidgetSize.huge => theme.radius.xs,
    WidgetSize.extraHuge => theme.radius.xs,
  };

  /// The opacity of a disabled box, as Figma draws it.
  double get _disabledOpacity =>
      selectionDisabledOpacity(selected: _isChecked, style: widget.style);

  /// The fill of the box in [face]; null draws none. A custom background
  /// replaces the fill of the disabled and negative looks and the base a
  /// hover or press tints.
  Color? _fill(StratumColorTokens color, _Face face) {
    final custom = widget.customStyle?.background;
    final base =
        custom ??
        switch ((_isChecked, _isOutline)) {
          (true, true) => color.button.primary.normal,
          (true, false) => color.button.filled.normal,
          (false, true) => color.background.control.input,
          (false, false) => color.background.defaults.surfaceStrong,
        };
    return switch (face) {
      _Face.disabled =>
        custom ??
            (_isChecked
                ? color.background.defaults.normalInverse
                : (_isOutline ? null : base)),
      _Face.negative =>
        custom ??
            (_isChecked
                ? color.icon.color.negative
                : (_isOutline
                      ? Color.alphaBlend(color.background.subtle.negative, base)
                      : base)),
      _Face.pressed => Color.alphaBlend(_press(color.state), base),
      _Face.hovered => Color.alphaBlend(_hover(color.state), base),
      _Face.normal => base,
    };
  }

  /// The overlay a hovered box lays over its fill.
  Color _hover(StratumColorStateTokens state) {
    if (!_isChecked) return state.hoverLight;
    return _isOutline ? state.hover : state.hoverReverse;
  }

  /// The overlay a pressed box lays over its fill.
  Color _press(StratumColorStateTokens state) {
    if (!_isChecked) return state.pressLight;
    return _isOutline ? state.press : state.pressReverse;
  }

  /// The border of the box in [face]; a custom border color draws one even
  /// where the look draws none.
  Border? _border(StratumTheme theme, _Face face) {
    final border = _themedBorder(theme, face);
    final custom = widget.customStyle?.borderColor;
    if (custom == null) return border;
    return Border.all(
      color: custom,
      width: border?.top.width ?? theme.border.md,
    );
  }

  /// The border of the box in [face] from the theme; null draws none.
  Border? _themedBorder(StratumTheme theme, _Face face) {
    final color = theme.color;
    final negative = face == _Face.negative;
    if (_isChecked) {
      if (_isOutline || negative) return null;
      return Border.all(
        color: color.border.control.shaded,
        width: theme.border.md,
      );
    }
    if (negative) {
      return Border.all(
        color: color.border.color.negative,
        width: theme.border.lg,
      );
    }
    final stroke = _isOutline
        ? switch (face) {
            _Face.hovered => color.border.defaults.hover,
            _Face.pressed => color.border.defaults.active,
            _ => color.border.defaults.contrast,
          }
        : color.border.control.shaded;
    return Border.all(color: stroke, width: theme.border.md);
  }

  /// The checkmark color: on-color over a brand or negative fill, inverse
  /// over a shaded or disabled one.
  Color _checkColor(StratumColorTokens color, _Face face) {
    final onColor =
        face != _Face.disabled && (_isOutline || face == _Face.negative);
    return onColor
        ? color.icon.defaults.primaryOnColor
        : color.icon.defaults.primaryInverse;
  }
}

/// Strokes a checkmark with round ends across its whole box.
class _CheckPainter extends CustomPainter {
  const new({required this.color});

  final Color color;

  /// The stroke as a share of the mark's width.
  static const double _strokeShare = 1 / 6;

  /// Where the mark's valley sits along its width.
  static const double _valleyShare = 0.38;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * _strokeShare;
    final inset = stroke / 2;
    final path = Path()
      ..moveTo(inset, size.height * 0.52)
      ..lineTo(size.width * _valleyShare, size.height - inset)
      ..lineTo(size.width - inset, inset);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) => oldDelegate.color != color;
}
