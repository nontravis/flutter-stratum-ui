/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/right_radio.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_pick.dart'
    show RadioGroupAccess;
import 'package:flutter_stratum_ui/src/components/control/selection_disabled_opacity.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionRowScope;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person pick one option of a single-choice question, with no label
/// of its own, for table cells, tight inline rows, and custom option layouts.
///
/// Draws the Figma Radio: one of two [StratumFieldStyle]s at the three sizes
/// [StratumRadioMetrics] holds. A widget size the three lack takes the
/// nearest step. It holds no selection of its own: it reads the group value
/// and reports a pick through the [StratumRadioGroup] or the Flutter
/// [RadioGroup] of the same value type above it, which also gives the arrow
/// keys, the roving Tab stop, and the group semantics. A tap or Space calls
/// the group's `onChanged` through the tap surface of [StratumInkWell], which
/// brings the focus ring and a target grown to the platform minimum around the
/// drawn circle; the circle itself keeps its Figma size.
///
/// ## Use when
///
/// - A table cell, data grid, or tight inline row needs a radio and the row
///   itself names the option
/// - A custom option layout needs the circle alone
///
/// ## Don't use when
///
/// - The option needs a visible text label; use [StratumLeftRadio] or
///   [StratumRightRadio] instead
/// - Several options answer one question with labels, descriptions, or an
///   error line; use [StratumRadioGroup] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one node, with selected or not
///   in a mutually exclusive group, and enabled or not; give the option in
///   words, such as "Express shipping", since no text shows
/// - Tab enters the group on the selected radio, else the first enabled one;
///   the arrow keys move the selection to the next or previous enabled radio,
///   wrapping at the ends; Space selects the focused radio
/// - Reads as not enabled and takes no input and no Tab stop while [disabled]
///   is true
/// - Keeps its drawn size at any text scale, since it holds no text
/// - Honors reduced motion by showing the end look of a change at once
class StratumRadio<T> extends StratumStatefulWidget {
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
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != null && semanticLabel != '',
         'StratumRadio.semanticLabel must not be null or empty: a circle '
         'shows no text, so a screen reader reads this as its name.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The value this radio stands for: it is selected while the group value
  /// equals it, and a pick reports it.
  final T value;

  /// The option in words, read by a screen reader as the radio's name. Must
  /// not be null or empty: a debug build asserts.
  final String? semanticLabel;

  /// The Figma look of the fill and border.
  final StratumFieldStyle style;

  /// The diameter in logical px of both axes; null draws the step. The knob
  /// keeps the size of the largest step whose circle fits it.
  final double? customSize;

  /// This radio's own colors, over the theme's; null draws the themed look.
  /// A set color shows in every state.
  final StratumRadioCustomStyle? customStyle;

  /// This radio's own side and knob sizes, over the step's; null draws the
  /// step's. A [customSize] sets the side over it.
  final StratumRadioMetrics? metrics;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  State<StratumRadio<T>> createState() => _StratumRadioState<T>();
}

/// The look a circle draws; the first match of the state wins.
enum _Face { disabled, negative, pressed, hovered, normal }

class _StratumRadioState<T> extends State<StratumRadio<T>> with RadioClient<T> {
  /// The steps [StratumRadioMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The radio's own node, made when first read: a radio under a row takes the
  /// row's node and never makes one.
  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      _ownFocusNode ??= FocusNode(debugLabel: 'StratumRadio');

  bool _hovered = false;
  bool _pressed = false;

  /// Whether an ancestor disables this radio; read by the group's arrow keys
  /// outside a build.
  bool _disabledByAncestor = false;

  /// Whether the group takes no pick, which blocks this radio alone: a
  /// read-only group leaves the content side of a split row live.
  bool _groupReadOnly = false;

  /// The row above this radio, which owns its tap surface; null outside one.
  SelectionRowScope? _row;

  /// The group above this radio, which it reads and reports to. Only an
  /// enabled radio registers as the group's client: the group's Tab rule
  /// keeps the selected client and drops its siblings, so a disabled
  /// selected client would leave nothing to focus.
  RadioGroupRegistry<T>? _group;

  @override
  bool get tristate => false;

  @override
  T get radioValue => widget.value;

  @override
  bool get enabled =>
      !widget.disabled && !_disabledByAncestor && !_groupReadOnly;

  /// The focus node of the surface that takes this radio's keys: the row's
  /// under a row, else the radio's own.
  @override
  FocusNode get focusNode => _row?.focusNode ?? _focusNode;

  bool get _isOutline => widget.style == StratumFieldStyle.outline;

  bool get _isSelected => _group?.groupValue == widget.value;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disabledByAncestor = StratumDisabledScope.of(context);
    _groupReadOnly = RadioGroupAccess.readOnlyOf(context);
    _row = SelectionRowScope.maybeOf(context);
    _group = RadioGroup.maybeOf<T>(context);
    registry = enabled ? _group : null;
  }

  @override
  void didUpdateWidget(StratumRadio<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled && !oldWidget.disabled) {
      _hovered = false;
      _pressed = false;
    }
    registry = enabled ? _group : null;
  }

  @override
  void dispose() {
    registry = null;
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      _group != null,
      'StratumRadio<$T> needs a StratumRadioGroup<$T> or a RadioGroup<$T> '
      'above it: a radio reads the group value and reports a pick through its '
      'group, so wrap the radios of one question in one of them.',
    );
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumRadioMetrics.of(step).side,
      steps: _steps,
      square: true,
    );
    final metrics = widget.metrics ?? StratumRadioMetrics.of(fit.step);
    final side = fit.height ?? metrics.side;
    final face = _faceOf(context);
    final animation = context.reducesMotion
        ? AnimationStyle.noAnimation
        : theme.animation.micro;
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
          borderRadius: BorderRadius.circular(theme.radius.full),
          backgroundColor: _fill(theme.color, face, fit.step),
          border: _border(theme, face),
          opacity: face == _Face.disabled ? _disabledOpacity : null,
          animationStyle: animation,
        ),
        interaction: _row == null
            ? Interaction(
                onTap: _groupReadOnly ? null : _select,
                disabled: widget.disabled,
                disabledPressAnimation: true,
                mouseCursor: _groupReadOnly
                    ? SystemMouseCursors.forbidden
                    : null,
                focusNode: _focusNode,
                themeMode: widget.themeMode,
                onHover: (hovered) => _track(hovered: hovered),
                onHighlightChanged: (pressed) => _track(pressed: pressed),
              )
            : null,
        semantics: SemanticsProperties(
          label: widget.semanticLabel,
          checked: _isSelected,
          inMutuallyExclusiveGroup: true,
          enabled: _groupReadOnly ? false : null,
        ),
        child: ContainerLayout(
          style: WidgetStyle(
            width: metrics.knob,
            height: metrics.knob,
            borderRadius: BorderRadius.circular(metrics.knob / 2),
            backgroundColor:
                widget.customStyle?.knobColor ?? _knobColor(theme.color, face),
            opacity: _isSelected ? 1 : 0,
            animationStyle: animation,
          ),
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

  /// Reports this radio's value to the group; the selected radio reports
  /// nothing.
  void _select() {
    if (_isSelected) return;
    _group?.onChanged(widget.value);
  }

  /// The face to draw. A radio that cannot take input draws the disabled look
  /// unless an ancestor already fades it, which then shows the one disabled
  /// look over the normal one.
  _Face _faceOf(BuildContext context) {
    final blocked =
        widget.disabled || _groupReadOnly || StratumDisabledScope.of(context);
    if (blocked && !StratumDisabled.fadesOf(context)) return _Face.disabled;
    if (widget.feedbackState?.isNegative ?? false) return _Face.negative;
    if (_pressed ||
        (_row?.pressed ?? false) ||
        widget.state == FullWidgetState.pressed) {
      return _Face.pressed;
    }
    if (_hovered ||
        (_row?.hovered ?? false) ||
        widget.state == FullWidgetState.hovered) {
      return _Face.hovered;
    }
    return _Face.normal;
  }

  /// The opacity of a disabled radio, as Figma draws it.
  double get _disabledOpacity =>
      selectionDisabledOpacity(selected: _isSelected, style: widget.style);

  /// The fill of the circle in [face] at [step]; null draws none. A custom
  /// background replaces the fill of the disabled and negative looks and the
  /// base a hover or press tints.
  Color? _fill(StratumColorTokens color, _Face face, WidgetSize step) {
    final custom = widget.customStyle?.background;
    final base =
        custom ??
        switch ((_isSelected, _isOutline)) {
          (true, true) => color.button.primary.normal,
          (true, false) => color.button.filled.normal,
          (false, true) => color.background.control.input,
          (false, false) => color.background.defaults.surfaceStrong,
        };
    return switch (face) {
      _Face.disabled =>
        custom ??
            (_isSelected
                ? color.background.defaults.normalInverse
                : (_isOutline ? null : base)),
      _Face.negative =>
        custom ??
            (_isSelected
                ? color.icon.color.negative
                : (_isOutline
                      ? Color.alphaBlend(color.background.subtle.negative, base)
                      : base)),
      // Figma draws the large selected outline circle with no press overlay.
      _Face.pressed
          when _isSelected && _isOutline && step == WidgetSize.large =>
        base,
      _Face.pressed => Color.alphaBlend(_press(color.state), base),
      _Face.hovered => Color.alphaBlend(_hover(color.state), base),
      _Face.normal => base,
    };
  }

  /// The overlay a hovered circle lays over its fill.
  Color _hover(StratumColorStateTokens state) {
    if (!_isSelected) return state.hoverLight;
    return _isOutline ? state.hover : state.hoverReverse;
  }

  /// The overlay a pressed circle lays over its fill.
  Color _press(StratumColorStateTokens state) {
    if (!_isSelected) return state.pressLight;
    return _isOutline ? state.press : state.pressReverse;
  }

  /// The border of the circle in [face]; a custom border color draws one even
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

  /// The border of the circle in [face] from the theme; null draws none, as a
  /// selected circle does.
  Border? _themedBorder(StratumTheme theme, _Face face) {
    if (_isSelected) return null;
    final color = theme.color;
    if (face == _Face.negative) {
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

  /// The knob color: on-color over a brand or negative fill, inverse over a
  /// shaded or disabled one.
  Color _knobColor(StratumColorTokens color, _Face face) {
    final onColor =
        face != _Face.disabled && (_isOutline || face == _Face.negative);
    return onColor
        ? color.icon.defaults.primaryOnColor
        : color.icon.defaults.primaryInverse;
  }
}
