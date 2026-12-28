/// @docImport 'package:flutter_stratum_ui/src/components/form/number_input/number_input.dart';
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/stepper/stratum_stepper_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/number_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/step_value.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// A minus, number, and plus control that raises or lowers a small count by
/// fixed steps, such as guests, nights, or the items of a cart row.
///
/// The Developer holds the number: the stepper shows [value] and [onChanged]
/// hears each change, whether the user typed it, pressed a button, held one,
/// used a key, or used a screen-reader action. A parent that refuses a change
/// keeps showing its own [value]. A click on the number places the caret, and
/// the typed number follows the rules of [StratumNumberInput]: an
/// out-of-range number waits until Enter or a leave, then clamps to the
/// nearest bound. A null [onChanged] makes the stepper read only. [min],
/// [max], and [step] set the range and the size of a step; at a bound the
/// button for that direction dims and does nothing. A non-null
/// [onRemovePressed] turns delete mode on: at [min] the minus button becomes
/// the trash, and pressing it calls [onRemovePressed] once, with no step.
///
/// The stepper draws no label or helper text; [label] names it for a screen
/// reader and [unit] names what it counts. A status message shows in the
/// field frame's status row under the box. The border paints 1 px outside
/// the box, except a shaded box at rest or disabled, so give a clipping
/// parent, such as a list row or a table cell, 1 px of room on each side.
///
/// ## Use when
///
/// - The user adjusts a small count within a narrow range, such as guests,
///   nights, or a cart quantity
///
/// ## Don't use when
///
/// - The range is wide or the number is mostly typed: use
///   [StratumNumberInput]
///
/// ## Accessibility
///
/// - A screen reader reads the number as a text field with the [label], the
///   number and [unit], such as "3 guests", and the number an increase or a
///   decrease would give; its increase and decrease actions step by one [step]
/// - The buttons read "Increase guests" and "Decrease guests" (the [label]
///   when set), and in delete mode the trash reads "Remove guests", never a
///   decrease. At a bound the matching button stays in the tree, dims, and
///   reads unavailable
/// - Tab reaches the stepper as one stop; the buttons take none. Up and Down
///   step by one [step], Left and Right move the caret, Home and End jump to
///   [min] and [max], and Page Up and Page Down step ten times. In delete
///   mode Delete and Backspace remove once the number text is empty
/// - Holding a button repeats its step, so no precise taps are needed
/// - Fill and ring changes jump when motion is reduced
class StratumStepper extends StratumStatefulWidget {
  const new({
    super.key,
    required this.value,
    this.min,
    this.max,
    this.step = 1,
    this.unit,
    this.label,
    this.errorText,
    this.warningText,
    this.successText,
    this.selectionActionsBuilder,
    this.contextMenuBuilder,
    this.style = StratumFieldStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onChanged,
    this.onRemovePressed,
  }) : assert(
         min == null || max == null || min <= max,
         'min must not be above max.',
       ),
       assert(step > 0, 'step must be above 0.');

  /// The number the stepper shows; a number outside [min]..[max] shows the
  /// nearest bound.
  final num value;

  /// Called with the new number each time the user changes it; null makes the
  /// stepper read only, with both buttons unavailable.
  final ValueChanged<num>? onChanged;

  /// The least number the stepper takes; null sets none.
  final num? min;

  /// The most number the stepper takes; null sets none.
  final num? max;

  /// How much one press, one arrow key, or one held tick changes the number;
  /// above 0.
  final num step;

  /// What the number counts, such as `guests`; it follows the number in the
  /// value a screen reader reads, and names both buttons when [label] is null.
  final String? unit;

  /// The name of what the stepper changes, such as `Adults`: it names the
  /// value node for a screen reader and fills the target of both button names.
  /// Null names the buttons by [unit]; with neither, a screen reader reads a
  /// generic built-in name, so pass one.
  final String? label;

  /// Called when the user presses the trash at [min]; a non-null value turns
  /// delete mode on.
  final VoidCallback? onRemovePressed;

  /// The error message; the most severe of the three messages is the one
  /// shown.
  final String? errorText;

  /// The warning message.
  final String? warningText;

  /// The success message.
  final String? successText;

  /// Rewrites the actions of the select tooltip after the app-wide callback;
  /// null opens them as they are.
  final SelectTooltipActionsBuilder? selectionActionsBuilder;

  /// Builds the whole toolbar over a selection; null opens the select
  /// tooltip.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  @override
  State<StratumStepper> createState() => _StratumStepperState();
}

class _StratumStepperState extends State<StratumStepper> {
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  final _editor = GlobalKey<NumberEditorState>();

  num get _shown => clampToBounds(widget.value, widget.min, widget.max);

  bool get _isReadOnly => widget.onChanged == null;

  bool get _hasLabel => widget.label?.trim().isNotEmpty ?? false;

  bool get _hasUnit => widget.unit?.trim().isNotEmpty ?? false;

  /// What the buttons name: the label, else the unit, else the built-in name.
  String _targetName(BuildContext context) => _hasLabel
      ? widget.label!
      : _hasUnit
      ? widget.unit!
      : builtInLabelsOf(context).numberValueLabel;

  bool get _canIncrease =>
      !_isReadOnly && (widget.max == null || _shown < widget.max!);

  bool get _canDecrease =>
      !_isReadOnly && (widget.min == null || _shown > widget.min!);

  bool get _isDeleteMode =>
      widget.onRemovePressed != null &&
      widget.min != null &&
      _shown <= widget.min!;

  @override
  void initState() {
    super.initState();
    _reportOutOfRange();
  }

  @override
  void didUpdateWidget(StratumStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed =
        !_same(widget.value, oldWidget.value) ||
        widget.min != oldWidget.min ||
        widget.max != oldWidget.max;
    if (changed) _reportOutOfRange();
  }

  @override
  Widget build(BuildContext context) {
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumStepperMetrics.of(step).height,
      steps: _steps,
    );
    final metrics = StratumStepperMetrics.of(fit.step);
    return StratumFieldFrame(
      errorText: widget.errorText,
      warningText: widget.warningText,
      successText: widget.successText,
      style: widget.style,
      size: fit.step,
      drawsFocusRing: widget.style == StratumFieldStyle.outline,
      builder: (context, state) => _buildBox(
        context,
        state,
        metrics,
        fit.step,
        height: fit.height ?? metrics.height,
        minWidth: fit.width ?? metrics.width,
      ),
    );
  }

  Widget _buildBox(
    BuildContext context,
    StratumFieldFrameState state,
    StratumStepperMetrics metrics,
    WidgetSize step, {
    required double height,
    required double minWidth,
  }) {
    final theme = StratumTheme.of(context);
    final outline = widget.style == StratumFieldStyle.outline;
    final labels = builtInLabelsOf(context);
    final target = _targetName(context);
    final looks = _ButtonLooks.of(theme, outline: outline);
    final isDelete = _isDeleteMode;
    Widget divider() => ContainerLayout(
      style: WidgetStyle(
        width: metrics.dividerThickness,
        height: height,
        backgroundColor: state.borderColor,
      ),
    );
    Widget button({
      required IconData glyph,
      required String label,
      required VoidCallback? onPressed,
      required bool repeats,
      Color? glyphColor,
    }) => _StepperButton(
      glyph: glyph,
      label: label.trim(),
      onPressed: onPressed,
      repeats: repeats,
      width: metrics.buttonWidth,
      height: height,
      glyphSize: metrics.glyphSize,
      looks: looks,
      border: outline
          ? null
          : Border.all(
              color: theme.color.border.control.shaded,
              width: metrics.dividerThickness,
            ),
      borderRadius: outline ? null : state.borderRadius,
      glyphColor: glyphColor ?? theme.color.icon.defaults.primary,
      dimmedOpacity: theme.data.opacity.disabled,
      isDisabled: StratumDisabledScope.of(context),
      isFaded: StratumDisabled.fadesOf(context),
      animationStyle: state.animationStyle,
      dimStyle: theme.animation.defaultStyle,
    );
    // A mouse press anywhere on the box, a button included, focuses the
    // number so the keys work at once; a touch on a button leaves the
    // on-screen keyboard closed. The tap region keeps a focused number
    // focused through a press on a button.
    return TextFieldTapRegion(
      child: Listener(
        onPointerDown: (event) {
          if (event.kind == PointerDeviceKind.mouse) {
            _editor.currentState?.requestFocus();
          }
        },
        child: FieldCursorRegion(
          child: RowLayout(
            style: outline
                ? state.boxStyle.copyWith(
                    height: height,
                    minWidth: minWidth,
                    clipBehavior: Clip.antiAlias,
                  )
                : WidgetStyle(height: height, minWidth: minWidth),
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            gap: outline ? 0 : metrics.shadedGap,
            children: [
              button(
                glyph: isDelete
                    ? PhosphorIconsRegular.trash
                    : PhosphorIconsRegular.minus,
                label: isDelete
                    ? labels.removeItemLabel(target)
                    : labels.decreaseLabel(target),
                onPressed: isDelete
                    ? (_isReadOnly ? null : widget.onRemovePressed)
                    : _canDecrease
                    ? () => _step(-1)
                    : null,
                repeats: !isDelete,
                glyphColor: isDelete ? theme.color.icon.color.negative : null,
              ),
              if (outline) divider(),
              _buildNumber(
                context,
                state,
                metrics,
                step,
                height,
                minWidth: minWidth,
                outline: outline,
              ),
              if (outline) divider(),
              button(
                glyph: PhosphorIconsRegular.plus,
                label: labels.increaseLabel(target),
                onPressed: _canIncrease ? () => _step(1) : null,
                repeats: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumber(
    BuildContext context,
    StratumFieldFrameState state,
    StratumStepperMetrics metrics,
    WidgetSize step,
    double height, {
    required double minWidth,
    required bool outline,
  }) {
    final style = switch (step) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => StratumTextStyle.body.s12.colorPrimary,
      WidgetSize.medium => StratumTextStyle.body.s14.colorPrimary,
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => StratumTextStyle.body.s18.colorPrimary,
    };
    final canRemove = _isDeleteMode && !_isReadOnly;
    final labels = builtInLabelsOf(context);
    final removeLabel = labels.removeItemLabel(_targetName(context)).trim();
    final cell = (outline ? const WidgetStyle() : state.boxStyle).copyWith(
      height: height,
      minWidth: metrics.numberMinWidth(minWidth, outline: outline),
      alignment: Alignment.center,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: metrics.numberPadding,
      ),
    );
    return _ringed(
      state,
      outline: outline,
      child: NumberEditor(
        key: _editor,
        value: widget.value,
        onChanged: widget.onChanged,
        min: widget.min,
        max: widget.max,
        step: widget.step,
        selectionActionsBuilder: widget.selectionActionsBuilder,
        contextMenuBuilder: widget.contextMenuBuilder,
        style: style.build(context),
        textAlign: TextAlign.center,
        forceLine: false,
        semanticsLabel: _hasLabel || _hasUnit
            ? widget.label
            : labels.numberValueLabel,
        unit: _hasUnit ? widget.unit : null,
        onDeleteWhenEmpty: canRemove ? widget.onRemovePressed : null,
        customSemanticsActions: canRemove
            ? {
                CustomSemanticsAction(label: removeLabel):
                    widget.onRemovePressed!,
              }
            : null,
        builder: (context, editable) =>
            ContainerLayout(style: cell, child: editable),
      ),
    );
  }

  /// [child] inside the focus ring in the shaded style, where the ring wraps
  /// the number cell alone; the outline style keeps the frame's ring around
  /// the whole box.
  Widget _ringed(
    StratumFieldFrameState state, {
    required bool outline,
    required Widget child,
  }) {
    if (outline) return child;
    return StratumFocusBorder(
      state: state.ringState,
      borderRadius: state.borderRadius,
      customStyle: state.ringStyle,
      child: child,
    );
  }

  void _reportOutOfRange() {
    assert(() {
      final value = widget.value;
      final message = value.isNaN
          ? 'StratumStepper value is NaN; the stepper shows no number.'
          : _shown != value
          ? 'StratumStepper value $value is outside '
                '${widget.min}..${widget.max}; the stepper shows $_shown.'
          : null;
      if (message != null) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: FlutterError(message),
            library: 'stratum_ui',
          ),
        );
      }
      return true;
    }(), 'The report never fails.');
  }

  static bool _same(num a, num b) => a == b || (a.isNaN && b.isNaN);

  void _step(int count) => _editor.currentState?.step(count);
}

/// The fills a stepper button takes: at rest, under the pointer, and pressed.
class _ButtonLooks {
  const new({required this.idle, required this.hovered, required this.pressed});

  /// The fills over the box's own: the style's button fill, with the hover
  /// and press tints laid on it.
  factory of(StratumTheme theme, {required bool outline}) {
    final colors = theme.color;
    final idle = outline
        ? colors.background.control.inputOutlined
        : colors.button.shaded.normal;
    return _ButtonLooks(
      idle: idle,
      hovered: Color.alphaBlend(colors.state.hoverLight, idle),
      pressed: Color.alphaBlend(colors.state.pressLight, idle),
    );
  }

  final Color idle;
  final Color hovered;
  final Color pressed;
}

/// One stepper button: a glyph on a tap surface that takes no Tab stop, keeps
/// its own screen-reader node, and repeats its step while a pointer holds it.
///
/// A null [onPressed] dims the button and reads it unavailable; it stays in
/// the tree.
class _StepperButton extends StatefulWidget {
  const new({
    required this.glyph,
    required this.label,
    required this.onPressed,
    required this.repeats,
    required this.width,
    required this.height,
    required this.glyphSize,
    required this.looks,
    required this.border,
    required this.borderRadius,
    required this.glyphColor,
    required this.dimmedOpacity,
    required this.isDisabled,
    required this.isFaded,
    required this.animationStyle,
    required this.dimStyle,
  });

  final IconData glyph;

  /// The screen-reader name: the action and what it changes.
  final String label;

  /// Called once per press, and once per tick of a hold when [repeats]; null
  /// when the value is at the bound this button steps toward.
  final VoidCallback? onPressed;

  /// Whether a held press repeats [onPressed]; false for a removal.
  final bool repeats;

  final double width;
  final double height;
  final double glyphSize;

  /// The button's fill at rest, under the pointer, and pressed.
  final _ButtonLooks looks;

  final Border? border;
  final BorderRadius? borderRadius;
  final Color glyphColor;

  /// The opacity of the button while [onPressed] is null.
  final double dimmedOpacity;

  /// Whether the button is disabled, by its field or above, which ends a press
  /// under way.
  final bool isDisabled;

  /// Whether a disabled fade covers the button, so a button with no action adds
  /// no dim of its own.
  final bool isFaded;

  /// How the fill changes: the theme's `fast` level, or none under reduced
  /// motion.
  final AnimationStyle animationStyle;

  /// How the dim changes: the timing of the disabled fade it crosses, the
  /// theme's default level, under reduced motion too.
  final AnimationStyle dimStyle;

  @override
  State<_StepperButton> createState() => _StepperButtonState();
}

class _StepperButtonState extends State<_StepperButton> {
  /// How long a press lasts before it starts repeating.
  static const Duration _holdDelay = Duration(milliseconds: 400);

  /// The time between two ticks of a hold.
  static const Duration _holdTick = Duration(milliseconds: 100);

  Timer? _timer;

  /// Whether the press under way already ticked, so its release adds none.
  bool _repeated = false;

  /// Where the press under way began; a pointer that moves past the touch
  /// slop is a drag, which scrolls and never repeats the step.
  Offset? _pressOrigin;

  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void didUpdateWidget(_StepperButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Disabling ends a press under way: the fill goes back to rest and no
    // tick follows, also once enabled again before the release.
    if (widget.isDisabled) _isPressed = false;
    if (widget.isDisabled || widget.onPressed == null || !widget.repeats) {
      _stop();
    }
  }

  @override
  void dispose() {
    // The release still reaches [_handleEnd] once this state is gone.
    _isPressed = false;
    _stop();
    super.dispose();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _handleDown(PointerDownEvent event) {
    if (widget.onPressed == null || event.buttons != kPrimaryButton) return;
    setState(() => _isPressed = true);
    if (!widget.repeats) return;
    _pressOrigin = event.position;
    _repeated = false;
    _stop();
    _timer = Timer(_holdDelay, () {
      _timer = Timer.periodic(_holdTick, (_) => _tick());
      _tick();
    });
  }

  void _handleMove(PointerMoveEvent event) {
    final origin = _pressOrigin;
    if (origin != null && (event.position - origin).distance > kTouchSlop) {
      _pressOrigin = null;
      _stop();
    }
  }

  void _tick() {
    final onPressed = widget.onPressed;
    if (onPressed == null) return _stop();
    _repeated = true;
    onPressed();
  }

  /// Ends the hold. The tap of the same release runs right after this, in
  /// the same event, so the flag clears only once that event is over.
  void _handleEnd(PointerEvent event) {
    if (_isPressed) setState(() => _isPressed = false);
    _pressOrigin = null;
    _stop();
    scheduleMicrotask(() => _repeated = false);
  }

  void _handleTap() {
    if (_repeated) return;
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final looks = widget.looks;
    final isEnabled = widget.onPressed != null;
    return Listener(
      onPointerDown: _handleDown,
      onPointerMove: _handleMove,
      onPointerUp: _handleEnd,
      onPointerCancel: _handleEnd,
      child: AnimatedOpacity(
        opacity: !isEnabled && !widget.isFaded ? widget.dimmedOpacity : 1,
        duration: durationOf(widget.dimStyle),
        curve: curveOf(widget.dimStyle),
        alwaysIncludeSemantics: true,
        child: ContainerLayout(
          style: WidgetStyle(
            width: widget.width,
            height: widget.height,
            alignment: Alignment.center,
            backgroundColor: isEnabled && _isPressed
                ? looks.pressed
                : isEnabled && _isHovered
                ? looks.hovered
                : looks.idle,
            border: widget.border,
            borderRadius: widget.borderRadius,
            animationStyle: widget.animationStyle,
          ),
          interaction: Interaction(
            onTap: _handleTap,
            onHover: (hovered) => setState(() => _isHovered = hovered),
            disabledPressAnimation: true,
            disabled: !isEnabled,
            canRequestFocus: false,
            tapTargetSize: TapTargetSize.shrinkWrap,
          ),
          semantics: SemanticsProperties(label: widget.label),
          child: Icon(
            widget.glyph,
            size: widget.glyphSize,
            color: widget.glyphColor,
          ),
        ),
      ),
    );
  }
}
