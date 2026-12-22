/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
library;

import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_disabled_opacity.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionRowScope;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person turn one setting on or off at once, with no label of its
/// own, for table columns of flags and custom setting layouts.
///
/// Also called: Switch.
///
/// Draws the Figma Toggle: one of two [StratumFieldStyle]s at the three sizes
/// [StratumToggleMetrics] holds. A widget size the three lack takes the
/// nearest step. A tap, Enter, or Space calls [onChanged] through the tap
/// surface of [StratumInkWell], which brings the focus ring and a target
/// grown to the platform minimum around the drawn track; the track itself
/// keeps its Figma size. A horizontal drag from anywhere on the toggle moves
/// the knob with the pointer, and on release calls [onChanged] with the side
/// the knob rests past half the track, only when that side differs from
/// [value]. While [loading] it draws the spinner arc in place of the knob and
/// refuses activation, keeping [value] for when loading ends.
///
/// ## Use when
///
/// - A section heading or table column already names the setting, such as a
///   column of feature flags
///
/// ## Don't use when
///
/// - The setting needs its own label, description, or error message; use
///   [StratumLeftToggle] or [StratumRightToggle] instead
/// - Several related settings share one heading; use a group of toggles
///   instead
/// - The choice applies only after the user submits a form; use
///   [StratumCheckbox] instead
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one node, as a switch that is
///   on or off, and enabled or not; give the setting in words, such as "Dark
///   mode", since no text shows
/// - Reads [loadingLabel] as its value while [loading], else [mixedLabel] as
///   its value while [value] is null; each takes the built-in "Saving" or
///   "Partly on" in English or Thai when null
/// - Reads as not enabled and takes no input and no Tab stop while
///   [onChanged] is null or [disabled] is true; a loading toggle keeps its Tab
///   stop and ignores Enter and Space
/// - Keeps its drawn size at any text scale, since it holds no text
/// - Offers a tap, Enter, or Space as the alternative to the knob drag
/// - Honors reduced motion by showing the end look of a change at once, on
///   release of a drag too, and holding the spinner arc still
class StratumToggle extends StratumStatefulWidget {
  const new({
    super.key,
    required this.value,
    this.semanticLabel,
    this.mixedLabel,
    this.loadingLabel,
    super.feedbackState,
    this.style = StratumFieldStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.state,
    super.disabled,
    super.loading,
    super.themeMode,
    required this.onChanged,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != null && semanticLabel != '',
         'StratumToggle.semanticLabel must not be null or empty: a switch '
         'shows no text, so a screen reader reads this as its name.',
       ),
       assert(
         mixedLabel != '',
         'StratumToggle.mixedLabel must not be empty; pass null for the '
         'built-in partly on label.',
       ),
       assert(
         loadingLabel != '',
         'StratumToggle.loadingLabel must not be empty; pass null for the '
         'built-in saving label.',
       );

  /// Whether the toggle is on: true moves the knob to the end, false to the
  /// start, and null draws the mixed dash. Only the caller sets null.
  final bool? value;

  /// The setting in words, read by a screen reader as the switch's name. Must
  /// not be null or empty: a debug build asserts.
  final String? semanticLabel;

  /// What a screen reader reads as the value while [value] is null; null
  /// stands for the built-in partly on label. Must not be empty: a debug build
  /// asserts.
  final String? mixedLabel;

  /// What a screen reader reads as the value while [loading] is true; null
  /// stands for the built-in saving label. Must not be empty: a debug build
  /// asserts.
  final String? loadingLabel;

  /// The Figma look of the fill, border, and marks.
  final StratumFieldStyle style;

  /// Called with the new value on a tap, Enter, or Space: true from false or
  /// null, false from true; and on the release of a knob drag, once, with the
  /// side the knob rests past half the track when it differs from [value];
  /// never while [loading]. Null leaves the toggle read-only: it draws the
  /// disabled look, takes no input, and reads as not enabled.
  final ValueChanged<bool?>? onChanged;

  /// This toggle's own colors, over the theme's; null draws the themed look.
  /// A set color shows in every state.
  final StratumToggleCustomStyle? customStyle;

  /// This toggle's own track, knob, and spinner sizes, over the step's; null
  /// draws the step's. A [customWidth] and [customHeight] set the track over
  /// it.
  final StratumToggleMetrics? metrics;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  State<StratumToggle> createState() => _StratumToggleState();
}

/// The look a track draws; the first match of the state wins.
enum _Face { disabled, negative, pressed, hovered, normal }

class _StratumToggleState extends State<StratumToggle> {
  /// The steps [StratumToggleMetrics] draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The thickness of the mixed dash, the same at every step.
  static const double _dashThickness = 2;

  /// The opacity Figma draws an off outline knob at while at rest or
  /// disabled.
  static const double _restKnobOpacity = 0.5;

  bool _hovered = false;
  bool _pressed = false;

  /// Where a knob drag has taken the knob, from 0 at the start of the track to
  /// 1 at the end, beyond both while the pointer runs past them; null while no
  /// drag runs.
  double? _drag;

  bool get _isOutline => widget.style == StratumFieldStyle.outline;

  /// Whether the track draws its on look: a loading toggle draws the loading
  /// look whatever its value.
  bool get _looksOn => widget.value == true && !widget.loading;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dropBlockedDrag();
  }

  @override
  void didUpdateWidget(StratumToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _dropBlockedDrag();
  }

  /// Ends a drag the toggle no longer takes: its detector is gone, so no end
  /// or cancel would come.
  void _dropBlockedDrag() {
    if (_drag != null && !_draggableIn(context)) _drag = null;
  }

  /// Whether the toggle takes no input, from its own state or an ancestor's.
  bool _blockedIn(BuildContext context) =>
      widget.disabled ||
      widget.onChanged == null ||
      StratumDisabledScope.of(context);

  /// Whether a knob drag may start: not a mixed, loading, or blocked toggle.
  bool _draggableIn(BuildContext context) =>
      widget.value != null && !widget.loading && !_blockedIn(context);

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumToggleMetrics.of(step).height,
      steps: _steps,
    );
    final metrics = widget.metrics ?? StratumToggleMetrics.of(fit.step);
    final height = math.max(fit.height ?? metrics.height, metrics.knob);
    final width = math.max(fit.width ?? metrics.width, height);
    final face = _faceOf(context);
    final animation = context.reducesMotion
        ? AnimationStyle.noAnimation
        : theme.animation.fast;
    final value = widget.value;
    final selected = _looksOn;
    final travel = width - height;
    final draggable = travel > 0 && _draggableIn(context);
    final ownsSurface = SelectionRowScope.maybeOf(context) == null;
    final track = ContainerLayout(
      style: WidgetStyle(
        width: width,
        height: height,
        borderRadius: BorderRadius.circular(theme.radius.full),
        backgroundColor: _fill(theme.color, face),
        border: _border(theme, face),
        opacity: face == _Face.disabled
            ? selectionDisabledOpacity(selected: selected, style: widget.style)
            : null,
        animationStyle: animation,
      ),
      interaction: ownsSurface
          ? Interaction(
              onTap: widget.onChanged == null ? null : _toggle,
              disabled: widget.disabled,
              disabledPressAnimation: true,
              mouseCursor: widget.onChanged == null || widget.loading
                  ? SystemMouseCursors.forbidden
                  : null,
              themeMode: widget.themeMode,
              onHover: (hovered) => _track(hovered: hovered),
              onHighlightChanged: (pressed) => _track(pressed: pressed),
            )
          : null,
      semantics: SemanticsProperties(
        label: widget.semanticLabel,
        toggled: value == true,
        value: _spokenValue(context),
        enabled: widget.onChanged == null ? false : null,
      ),
      child: StackLayout(
        alignment: Alignment.center,
        children: [
          _knob(
            theme,
            face,
            metrics,
            animation,
            width: width,
            height: height,
            position: draggable ? _drag?.clamp(0.0, 1.0) : null,
          ),
          ContainerLayout(
            style: WidgetStyle(
              width: metrics.mixedLength,
              height: _dashThickness,
              borderRadius: BorderRadius.circular(_dashThickness / 2),
              backgroundColor:
                  widget.customStyle?.markColor ??
                  _dashColor(theme.color, face, fit.step),
              opacity: value == null && !widget.loading ? 1 : 0,
              animationStyle: animation,
            ),
          ),
          if (widget.loading)
            StratumSpinnerIndeterminate(
              metrics: StratumSpinnerMetrics.of(WidgetSize.tiny).copyWith(
                side: metrics.spinnerSide,
                stroke: metrics.spinnerStroke,
              ),
              customStyle: WidgetStyle(
                foregroundColor:
                    widget.customStyle?.markColor ??
                    _arcColor(theme.color, face),
              ),
              themeMode: widget.themeMode,
            ),
        ],
      ),
    );
    final direction = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    // The Align loosens a tight parent, which would stretch the box off its
    // side, and shrinks to the box when the parent is loose.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: GestureDetector(
        excludeFromSemantics: true,
        onHorizontalDragStart: draggable ? (_) => _dragStart() : null,
        onHorizontalDragUpdate: draggable
            ? (details) => _dragUpdate(direction * details.delta.dx / travel)
            : null,
        onHorizontalDragEnd: draggable ? (_) => _dragEnd() : null,
        onHorizontalDragCancel: draggable ? _dragCancel : null,
        child: track,
      ),
    );
  }

  /// The knob in a lane as large as the track, resting at its start or its
  /// end, hidden while the track shows the dash or the spinner arc. A
  /// [position] from 0 to 1 puts it along the track with no animation.
  Widget _knob(
    StratumTheme theme,
    _Face face,
    StratumToggleMetrics metrics,
    AnimationStyle animation, {
    required double width,
    required double height,
    double? position,
  }) => ContainerLayout(
    style: WidgetStyle(
      width: width,
      height: height,
      padding: EdgeInsets.all((height - metrics.knob) / 2),
      alignment: AlignmentDirectional(
        (position ?? (widget.value == true ? 1 : 0)) * 2 - 1,
        0,
      ),
      opacity: widget.value == null || widget.loading ? 0 : 1,
      animationStyle: position == null ? animation : AnimationStyle.noAnimation,
    ),
    child: ContainerLayout(
      style: WidgetStyle(
        width: metrics.knob,
        height: metrics.knob,
        borderRadius: BorderRadius.circular(metrics.knob / 2),
        backgroundColor:
            widget.customStyle?.knobColor ?? _knobColor(theme.color, face),
        opacity: _knobOpacity(metrics, face),
        animationStyle: animation,
      ),
    ),
  );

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

  /// Reports the opposite of the value; a loading toggle reports nothing.
  void _toggle() {
    if (widget.loading) return;
    widget.onChanged?.call(widget.value != true);
  }

  void _dragStart() => setState(() => _drag = widget.value == true ? 1 : 0);

  /// Moves the knob by [fraction] of the track.
  void _dragUpdate(double fraction) {
    final from = _drag;
    if (from == null) return;
    setState(() => _drag = from + fraction);
  }

  /// Reports the side the knob rests past half the track, when it is not the
  /// value, and lets the knob settle on the side the value then holds.
  void _dragEnd() {
    final at = _drag?.clamp(0.0, 1.0);
    setState(() => _drag = null);
    if (at == null || at == 0.5) return;
    final next = at > 0.5;
    if (next != (widget.value == true)) widget.onChanged?.call(next);
  }

  void _dragCancel() => setState(() => _drag = null);

  /// What the node reads as its value: the loading label while loading, else
  /// the mixed label while the value is null, else nothing.
  String? _spokenValue(BuildContext context) {
    if (widget.loading) {
      return widget.loadingLabel ?? builtInLabelsOf(context).savingLabel;
    }
    if (widget.value == null) {
      return widget.mixedLabel ?? builtInLabelsOf(context).partlyOnLabel;
    }
    return null;
  }

  /// The face to draw. A toggle that cannot take input draws the disabled
  /// look unless an ancestor already fades it, which then shows the one
  /// disabled look over the normal one.
  _Face _faceOf(BuildContext context) {
    if (_blockedIn(context) && !StratumDisabled.fadesOf(context)) {
      return _Face.disabled;
    }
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

  /// The fill of the track in [face]. A custom background replaces the fill of
  /// the disabled and negative looks and the base a hover or press tints.
  Color _fill(StratumColorTokens color, _Face face) {
    final custom = widget.customStyle?.background;
    final base =
        custom ??
        switch ((_looksOn, _isOutline)) {
          (true, true) => color.button.primary.normal,
          (true, false) => color.button.filled.normal,
          (false, true) => color.background.control.input,
          (false, false) => color.background.muted.gray,
        };
    return switch (face) {
      _Face.disabled =>
        custom ??
            (_looksOn && _isOutline
                ? color.background.defaults.normalInverse
                : base),
      _Face.negative =>
        custom ??
            (_looksOn
                ? color.icon.color.negative
                : (_isOutline ? base : color.background.subtle.negative)),
      _Face.pressed => _tinted(base, _press(color.state)),
      _Face.hovered => _tinted(base, _hover(color.state)),
      _Face.normal => base,
    };
  }

  /// [base] under [tint], except where Figma lays none: an outline track that
  /// is not on, and a shaded one while loading.
  Color _tinted(Color base, Color tint) {
    final tints = _looksOn || (!_isOutline && !widget.loading);
    return tints ? Color.alphaBlend(tint, base) : base;
  }

  /// The overlay a hovered track lays over its fill.
  Color _hover(StratumColorStateTokens state) {
    if (!_looksOn) return state.hoverLight;
    return _isOutline ? state.hover : state.hoverReverse;
  }

  /// The overlay a pressed track lays over its fill.
  Color _press(StratumColorStateTokens state) {
    if (!_looksOn) return state.pressLight;
    return _isOutline ? state.press : state.pressReverse;
  }

  /// The border of the track in [face]; a custom border color draws one even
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

  /// The border of the track in [face] from the theme; null draws none, as on
  /// a track that is on. The negative border is thicker, so it shows without
  /// its color.
  Border? _themedBorder(StratumTheme theme, _Face face) {
    if (_looksOn) return null;
    final color = theme.color;
    final negative = face == _Face.negative;
    final stroke = _isOutline
        ? switch (face) {
            _Face.negative => color.border.color.negative,
            _Face.hovered => color.border.defaults.hover,
            _Face.pressed => color.border.defaults.active,
            _Face.disabled || _Face.normal => color.border.defaults.contrast,
          }
        : (negative
              ? color.border.subtle.negative
              : color.border.control.shaded);
    return Border.all(
      color: stroke,
      width: negative ? theme.border.lg : theme.border.md,
    );
  }

  /// The knob color: on-color over a brand or negative fill, inverse over a
  /// shaded or disabled one, the negative icon color on an off negative track.
  Color _knobColor(StratumColorTokens color, _Face face) {
    final icon = color.icon;
    final on = widget.value == true;
    if (!on) {
      if (face == _Face.negative) return icon.color.negative;
      return _isOutline ? icon.defaults.primary : icon.defaults.primaryOnColor;
    }
    if (_isOutline) {
      return face == _Face.disabled
          ? icon.defaults.primaryInverse
          : icon.defaults.primaryOnColor;
    }
    return face == _Face.negative
        ? icon.defaults.primaryOnColor
        : icon.defaults.primaryInverse;
  }

  /// The knob opacity: only an off outline knob is softened, at rest and
  /// disabled by [_restKnobOpacity], while hovered by the step's own.
  double _knobOpacity(StratumToggleMetrics metrics, _Face face) {
    if (widget.value == true || !_isOutline) return 1;
    return switch (face) {
      _Face.normal || _Face.disabled => _restKnobOpacity,
      _Face.hovered => metrics.hoverKnobOpacity,
      _Face.pressed || _Face.negative => 1,
    };
  }

  /// The mixed dash color. Figma draws an outline dash on a negative track
  /// red at the large step only.
  Color _dashColor(StratumColorTokens color, _Face face, WidgetSize step) {
    final icon = color.icon;
    if (!_isOutline) {
      return face == _Face.negative
          ? icon.color.negative
          : icon.defaults.primaryOnColor;
    }
    if (face == _Face.disabled) return icon.defaults.tertiary;
    if (face == _Face.negative && step >= WidgetSize.large) {
      return icon.color.negative;
    }
    return icon.defaults.primary;
  }

  /// The spinner arc color: the negative icon color on a negative track, else
  /// on-color over a shaded track and the tertiary icon color over an outline
  /// one.
  Color _arcColor(StratumColorTokens color, _Face face) {
    final icon = color.icon;
    if (face == _Face.negative) return icon.color.negative;
    return _isOutline ? icon.defaults.tertiary : icon.defaults.primaryOnColor;
  }
}
