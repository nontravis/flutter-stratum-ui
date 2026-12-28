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
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_input/stratum_number_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show fieldBoxHeight, minFieldHeight;
import 'package:flutter_stratum_ui/src/components/form/common/number_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/step_value.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// A field for a number the user types or steps up and down, such as seats or
/// an item count.
///
/// The Developer holds the number, as with a slider: the field shows [value]
/// and [onChanged] hears each change, whether the user typed it, pressed a
/// step chip, or used a key. A parent that refuses a change keeps showing its
/// own [value]; the field reads that value again after each change it
/// reports, and on every rebuild. While the user is typing, the typed text
/// stays until the user leaves the field. A null [onChanged] makes the field
/// read only. [min], [max], and [step] set the range and the size of
/// a step; [step] defaults to 1, and a fractional [step] such as 0.5 lets the
/// field take decimals. A typed number outside the range waits until the user
/// leaves the field, then clamps to the nearest bound with no message. The
/// field sits in a [StratumFieldFrame], which draws the [label], the focus
/// ring, and one status message or the [helperText]. [isLoading] shows a
/// spinner and leaves the field typeable and steppable.
///
/// The border paints 1 px outside the box, except a shaded box at rest or
/// disabled, so give a clipping parent, such as a list row or a table cell,
/// 1 px of room on each side.
///
/// ## Use when
///
/// - The user enters a quantity with a minimum, a maximum, or a step
///
/// ## Don't use when
///
/// - The number is free text with no range or step, such as a phone number
/// - The value only steps within a narrow fixed range and is never typed
///
/// ## Accessibility
///
/// - A screen reader reads an adjustable value with its [label], its number,
///   and the number an increase or a decrease would give, and its increase
///   and decrease actions step by one [step]
/// - Tab reaches the field as one stop; the step chips take none. Up and Down
///   step by one [step], Home and End jump to [min] and [max], and Page Up and
///   Page Down step ten times
/// - The step chips keep their drawn size, under 24 px, and shrink only to
///   share a custom box shorter than two of them; each press area is its
///   chip's height by the chip column's width; the typed field and the
///   keys reach the same action. At a bound the matching chip dims, stays
///   in the tree, and reads unavailable
/// - The mouse wheel never changes the value
/// - Ring, fill, and status color changes jump when motion is reduced
class StratumNumberInput extends StratumStatefulWidget {
  const new({
    super.key,
    required this.value,
    this.min,
    this.max,
    this.step = 1,
    this.isLoading = false,
    this.label,
    this.helperText,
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
  }) : assert(
         min == null || max == null || min <= max,
         'min must not be above max.',
       ),
       assert(step > 0, 'step must be above 0.'),
       assert(
         customHeight == null || customHeight >= minFieldHeight,
         'customHeight must be at least $minFieldHeight.',
       );

  /// The number the field shows; a number outside [min]..[max] shows the
  /// nearest bound.
  final num value;

  /// Called with the new number each time the user changes it to one inside
  /// the range; null makes the field read only, with its chips unavailable.
  final ValueChanged<num>? onChanged;

  /// The least number the field takes; null sets none.
  final num? min;

  /// The most number the field takes; null sets none.
  final num? max;

  /// How much one press, one arrow key, or one held tick changes the number;
  /// above 0. A fractional step lets the field take decimals.
  final num step;

  /// Whether a spinner shows; the field stays typeable and steppable.
  final bool isLoading;

  /// The name shown above the box and read as the field's name; null shows
  /// none and a screen reader reads a generic built-in name, so pass one.
  final String? label;

  /// The hint shown below the box until a status message replaces it.
  final String? helperText;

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
  State<StratumNumberInput> createState() => _StratumNumberInputState();
}

class _StratumNumberInputState extends State<StratumNumberInput> {
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  final _editor = GlobalKey<NumberEditorState>();

  num get _shown => clampToBounds(widget.value, widget.min, widget.max);

  bool get _hasLabel => widget.label?.trim().isNotEmpty ?? false;

  bool get _isReadOnly => widget.onChanged == null;

  bool get _canIncrease =>
      !_isReadOnly && (widget.max == null || _shown < widget.max!);

  bool get _canDecrease =>
      !_isReadOnly && (widget.min == null || _shown > widget.min!);

  @override
  void initState() {
    super.initState();
    _reportOutOfRange();
  }

  @override
  void didUpdateWidget(StratumNumberInput oldWidget) {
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
      boxOf: (step) => StratumNumberInputMetrics.of(step).height,
      steps: _steps,
    );
    final metrics = StratumNumberInputMetrics.of(fit.step);
    return SizedBox(
      width: fit.width ?? metrics.width,
      child: StratumFieldFrame(
        label: widget.label,
        helperText: widget.helperText,
        errorText: widget.errorText,
        warningText: widget.warningText,
        successText: widget.successText,
        style: widget.style,
        size: fit.step,
        builder: (context, state) => _buildBox(
          context,
          state,
          metrics,
          fieldBoxHeight(fit.height, metrics.height),
          fit.step,
        ),
      ),
    );
  }

  Widget _buildBox(
    BuildContext context,
    StratumFieldFrameState state,
    StratumNumberInputMetrics metrics,
    double height,
    WidgetSize step,
  ) {
    return SizedBox(
      height: height,
      child: FieldCursorRegion(
        child: StackLayout(
          fit: StackFit.expand,
          children: [
            ContainerLayout(style: state.boxStyle),
            _buildContent(context, state, metrics, height, step),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    StratumFieldFrameState state,
    StratumNumberInputMetrics metrics,
    double height,
    WidgetSize step,
  ) {
    final outline = widget.style == StratumFieldStyle.outline;
    return TextFieldTapRegion(
      child: RowLayout(
        children: [
          Expanded(child: _buildEditor(context, metrics, step)),
          if (widget.isLoading)
            SizedBox(
              width: height - 8,
              child: Center(
                child: Semantics(
                  label: builtInLabelsOf(context).loadingLabel,
                  child: StratumSpinnerIndeterminate(
                    customSize: metrics.spinnerSize,
                  ),
                ),
              ),
            ),
          if (outline)
            ContainerLayout(
              style: WidgetStyle(
                width: metrics.dividerThickness,
                height: height,
                backgroundColor: state.borderColor,
              ),
            ),
          _buildButtons(context, state, metrics, step, height),
        ],
      ),
    );
  }

  Widget _buildEditor(
    BuildContext context,
    StratumNumberInputMetrics metrics,
    WidgetSize step,
  ) {
    final style = switch (step) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => StratumTextStyle.body.s12.colorPrimary,
      WidgetSize.medium => StratumTextStyle.body.s14.colorPrimary,
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => StratumTextStyle.body.s16.colorPrimary,
    };
    return NumberEditor(
      key: _editor,
      value: widget.value,
      onChanged: widget.onChanged,
      min: widget.min,
      max: widget.max,
      step: widget.step,
      selectionActionsBuilder: widget.selectionActionsBuilder,
      contextMenuBuilder: widget.contextMenuBuilder,
      style: style.build(context),
      textAlign: Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.left,
      semanticsLabel: _hasLabel
          ? null
          : builtInLabelsOf(context).numberValueLabel,
      builder: (context, editable) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: metrics.startPadding,
          end: metrics.endPadding,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: editable,
        ),
      ),
    );
  }

  Widget _buildButtons(
    BuildContext context,
    StratumFieldFrameState state,
    StratumNumberInputMetrics metrics,
    WidgetSize step,
    double height,
  ) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final target = _hasLabel ? widget.label! : labels.numberValueLabel;
    final outline = widget.style == StratumFieldStyle.outline;
    final radius = outline
        ? null
        : BorderRadius.circular(
            step == WidgetSize.small ? theme.radius.xs : theme.radius.sm,
          );
    final chipWidth = outline
        ? metrics.chipWidth
        : metrics.chipWidth - metrics.shadedInset;
    final chipHeight = min(
      outline ? metrics.chipHeight : metrics.shadedChipHeight,
      (height -
              (outline
                  ? metrics.dividerThickness
                  : 2 * metrics.shadedInset + metrics.shadedGap)) /
          2,
    );
    Widget chip(bool isUp, String label, VoidCallback? onPressed) =>
        _NumberButton(
          isUp: isUp,
          label: label,
          onPressed: onPressed,
          looks: outline
              ? _ChipLooks(
                  idle: null,
                  hovered: theme.color.button.secondary.hover,
                  pressed: theme.color.button.secondary.active,
                )
              : _ChipLooks(
                  idle: theme.color.button.shaded.normal,
                  hovered: theme.color.button.shaded.hover,
                  pressed: theme.color.button.shaded.active,
                ),
          width: chipWidth,
          areaWidth: metrics.chipWidth,
          glyphSize: min(metrics.glyphSize, chipHeight),
          height: chipHeight,
          borderRadius: radius,
          glyphColor: theme.color.icon.defaults.secondary,
          dimmedOpacity: theme.data.opacity.disabled,
          isDisabled: StratumDisabledScope.of(context),
          isFaded: StratumDisabled.fadesOf(context),
          dimStyle: theme.animation.defaultStyle,
        );
    final column = ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      children: [
        chip(
          true,
          labels.increaseLabel(target).trim(),
          _canIncrease ? () => _step(1) : null,
        ),
        ContainerLayout(
          style: WidgetStyle(
            width: metrics.chipWidth,
            height: outline ? metrics.dividerThickness : metrics.shadedGap,
            backgroundColor: outline ? state.borderColor : null,
          ),
        ),
        chip(
          false,
          labels.decreaseLabel(target).trim(),
          _canDecrease ? () => _step(-1) : null,
        ),
      ],
    );
    if (outline) return column;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: metrics.shadedInset,
        bottom: metrics.shadedInset,
      ),
      child: column,
    );
  }

  void _reportOutOfRange() {
    assert(() {
      final value = widget.value;
      final message = value.isNaN
          ? 'StratumNumberInput value is NaN; the field shows no number.'
          : _shown != value
          ? 'StratumNumberInput value $value is outside '
                '${widget.min}..${widget.max}; the field shows $_shown.'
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

/// One step chip: a caret on a tap surface that takes no Tab stop, keeps its
/// own screen-reader node, and repeats its step while a pointer holds it.
///
/// A null [onPressed] dims the chip and reads it unavailable; it stays in the
/// tree.
class _NumberButton extends StatefulWidget {
  const new({
    required this.isUp,
    required this.label,
    required this.onPressed,
    required this.width,
    required this.areaWidth,
    required this.height,
    required this.glyphSize,
    required this.looks,
    required this.borderRadius,
    required this.glyphColor,
    required this.dimmedOpacity,
    required this.isDisabled,
    required this.isFaded,
    required this.dimStyle,
  });

  /// Whether the chip's caret points up.
  final bool isUp;

  /// The screen-reader name: the action and the field it steps.
  final String label;

  /// Called once per press and once per tick of a hold; null when the value
  /// is at the bound this chip steps toward.
  final VoidCallback? onPressed;

  /// The drawn size of the chip.
  final double width;
  final double height;

  /// The width of the tap area: the whole chip column, so the inset beside a
  /// shaded chip takes the press too. Its height is the drawn chip's.
  final double areaWidth;

  /// The side of the caret glyph.
  final double glyphSize;

  /// The chip's fill at rest, under the pointer, and pressed.
  final _ChipLooks looks;

  final BorderRadius? borderRadius;
  final Color glyphColor;

  /// The opacity of the chip while [onPressed] is null.
  final double dimmedOpacity;

  /// Whether the chip is disabled, by its field or above, which ends a press
  /// under way.
  final bool isDisabled;

  /// Whether a disabled fade covers the chip, so a chip with no action adds
  /// no dim of its own.
  final bool isFaded;

  /// How the dim changes: the timing of the disabled fade it crosses, the
  /// theme's default level, under reduced motion too.
  final AnimationStyle dimStyle;

  @override
  State<_NumberButton> createState() => _NumberButtonState();
}

class _NumberButtonState extends State<_NumberButton> {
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
  void didUpdateWidget(_NumberButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Disabling ends a press under way: the fill goes back to rest and no
    // tick follows, also once enabled again before the release.
    if (widget.isDisabled) _isPressed = false;
    if (widget.isDisabled || widget.onPressed == null) _stop();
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
    final isEnabled = widget.onPressed != null;
    return Listener(
      onPointerDown: _handleDown,
      onPointerMove: _handleMove,
      onPointerUp: _handleEnd,
      onPointerCancel: _handleEnd,
      child: ContainerLayout(
        style: WidgetStyle(
          width: widget.areaWidth,
          height: widget.height,
          alignment: AlignmentDirectional.centerStart,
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
                  ? widget.looks.pressed
                  : isEnabled && _isHovered
                  ? widget.looks.hovered
                  : widget.looks.idle,
              borderRadius: widget.borderRadius,
            ),
            child: StratumCaret(
              direction: widget.isUp
                  ? StratumCaretDirection.up
                  : StratumCaretDirection.down,
              customSize: widget.glyphSize,
              customColor: widget.glyphColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// The fills a step chip takes: at rest, under the pointer, and pressed.
class _ChipLooks {
  const new({required this.idle, required this.hovered, required this.pressed});

  final Color? idle;
  final Color hovered;
  final Color pressed;
}
