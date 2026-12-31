import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/text_selection_color.dart';
import 'package:flutter_stratum_ui/src/components/form/common/app_activity.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_caret.dart';
import 'package:flutter_stratum_ui/src/components/form/common/select_tooltip_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/step_value.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How many steps Page Up and Page Down move.
const int _pageSteps = 10;

/// The typed number of a number field: the text the user edits in place, the
/// keys that step it, and the screen-reader node that reads it.
///
/// The parent holds the number, as with a slider: the editor shows [value]
/// and [onChanged] hears each change. While the typed text is empty or out of
/// range it stays until Enter or a leave commits it, clamped to [min]..[max];
/// Enter keeps the focus. Up and Down step, Page Up and Page Down step ten
/// times, and Home and End jump to a set bound.
///
/// Internal: no barrel exports this file.
class NumberEditor extends StatefulWidget {
  const new({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.textAlign,
    required this.semanticsLabel,
    required this.builder,
    this.unit,
    this.forceLine = true,
    this.customSemanticsActions,
    this.selectionActionsBuilder,
    this.contextMenuBuilder,
    required this.style,
    required this.onChanged,
    this.onDeleteWhenEmpty,
  });

  /// The number the parent holds; a number outside [min]..[max] shows the
  /// nearest bound.
  final num value;

  /// Called with each new number inside the range; null makes the text read
  /// only and the keys and screen-reader actions do nothing.
  final ValueChanged<num>? onChanged;

  final num? min;
  final num? max;

  /// How much one key press or one screen-reader action changes the number.
  final num step;

  final TextStyle style;
  final TextAlign textAlign;

  /// The name the screen reader reads on the number node; null leaves the
  /// name to an enclosing node.
  final String? semanticsLabel;

  /// Wraps the text in the surface that shows the text cursor and takes the
  /// press that places the caret, such as the padded box around it.
  final Widget Function(BuildContext context, Widget editable) builder;

  /// What the number counts; non-null, the screen reader reads it after the
  /// number in the value and in the value a step gives.
  final String? unit;

  /// Whether the text takes the whole width it gets; false sizes it to the
  /// number, for a parent that gives it unbounded width.
  final bool forceLine;

  /// Called on Delete or Backspace while the text is empty; with a non-empty
  /// text the keys edit it.
  final VoidCallback? onDeleteWhenEmpty;

  final Map<CustomSemanticsAction, VoidCallback>? customSemanticsActions;

  /// Rewrites the actions of the select tooltip after the app-wide callback;
  /// null opens them as they are.
  final SelectTooltipActionsBuilder? selectionActionsBuilder;

  /// Builds the whole toolbar over a selection; null opens the select
  /// tooltip.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  @override
  State<NumberEditor> createState() => NumberEditorState();
}

/// The state a parent's step buttons reach through a [GlobalKey].
class NumberEditorState extends State<NumberEditor>
    with TouchSelectionHandles<NumberEditor> {
  late final _NumberTextController _controller = _NumberTextController(
    text: formatNumber(_shown),
  )..unit = widget.unit;
  final FocusNode _focusNode = FocusNode(debugLabel: 'NumberEditor');

  /// Whether the text holds a number the editor cannot report yet, because
  /// it is empty or outside the range: that text stays through a rebuild
  /// until the user leaves the field.
  bool _isEditing = false;

  /// The number last reported and not yet confirmed by a frame, so two
  /// changes before a frame never report one number twice.
  num? _pending;

  bool _isSyncScheduled = false;

  num get _shown => clampToBounds(widget.value, widget.min, widget.max);

  bool get _isReadOnly => widget.onChanged == null;

  @override
  TextEditingController get selectionController => _controller;

  @override
  bool get isSelectionReadOnly => _isReadOnly;

  @override
  bool get isSelectionDisabled => StratumDisabledScope.of(context);

  bool get _canIncrease =>
      !_isReadOnly && (widget.max == null || _shown < widget.max!);

  bool get _canDecrease =>
      !_isReadOnly && (widget.min == null || _shown > widget.min!);

  bool get _hasNegatives => widget.min == null || widget.min! < 0;

  bool get _isDecimalField =>
      isDecimalField(step: widget.step, min: widget.min, max: widget.max);

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_commitOnLeave);
  }

  @override
  void didUpdateWidget(NumberEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.unit = widget.unit;
    _pending = null;
    if (!_isEditing) _syncText();
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_commitOnLeave)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectTooltipEditorScope(
      editableTextKey: editableTextKey,
      child: selectionGestures.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: MouseRegion(
          cursor: SystemMouseCursors.text,
          child: widget.builder(context, _buildKeys(context)),
        ),
      ),
    );
  }

  Widget _buildKeys(BuildContext context) {
    return Shortcuts(
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): const _StepIntent(1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): const _StepIntent(
          -1,
        ),
        const SingleActivator(LogicalKeyboardKey.pageUp): const _StepIntent(
          _pageSteps,
        ),
        const SingleActivator(LogicalKeyboardKey.pageDown): const _StepIntent(
          -_pageSteps,
        ),
        if (widget.min != null)
          const SingleActivator(LogicalKeyboardKey.home): const _JumpIntent(
            toMax: false,
          ),
        if (widget.max != null)
          const SingleActivator(LogicalKeyboardKey.end): const _JumpIntent(
            toMax: true,
          ),
        if (widget.onDeleteWhenEmpty != null) ...{
          const SingleActivator(LogicalKeyboardKey.delete):
              const _DeleteWhenEmptyIntent(),
          const SingleActivator(LogicalKeyboardKey.backspace):
              const _DeleteWhenEmptyIntent(),
        },
      },
      child: Actions(
        actions: {
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) => step(intent.count),
          ),
          _JumpIntent: CallbackAction<_JumpIntent>(
            onInvoke: (intent) => _jump(toMax: intent.toMax),
          ),
          _DeleteWhenEmptyIntent: _DeleteWhenEmptyAction(this),
        },
        child: _buildSemantics(context),
      ),
    );
  }

  /// The number node: the typed text's value with the label, the values a
  /// step gives, and the step actions. While the text is empty the step
  /// values read empty too, as a node with a step action must keep its value
  /// and its step values both empty or both set.
  Widget _buildSemantics(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      child: _buildEditable(context),
      builder: (context, typed, editable) {
        final hasText = typed.text.isNotEmpty;
        final increased = hasText ? _describeStep(1) : '';
        final decreased = hasText ? _describeStep(-1) : '';
        return Semantics(
          label: widget.semanticsLabel,
          increasedValue: increased,
          decreasedValue: decreased,
          onIncrease: _canIncrease && (increased.isNotEmpty || !hasText)
              ? () => step(1)
              : null,
          onDecrease: _canDecrease && (decreased.isNotEmpty || !hasText)
              ? () => step(-1)
              : null,
          customSemanticsActions: widget.customSemanticsActions,
          child: editable,
        );
      },
    );
  }

  /// The value [count] steps from the shown number gives, with the unit; an
  /// empty text for a number that is not finite.
  String _describeStep(int count) {
    final number = formatNumber(
      stepBy(_shown, widget.step, count, widget.min, widget.max),
    );
    final unit = widget.unit;
    return unit == null || number.isEmpty ? number : '$number $unit';
  }

  Widget _buildEditable(BuildContext context) {
    final colors = StratumTheme.of(context).color;
    return EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      style: widget.style,
      cursorColor: colors.text.defaults.primary,
      cursorWidth: fieldCaretWidth,
      cursorHeight: fieldCaretHeight(context, widget.style.fontSize!),
      backgroundCursorColor: colors.text.defaults.tertiary,
      selectionColor: selectionColorWhenFocused(
        _focusNode,
        textSelectionColorOf(colors),
      ),
      selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
      contextMenuBuilder: selectTooltipMenuOf(
        custom: widget.contextMenuBuilder,
        actionsBuilder: widget.selectionActionsBuilder,
      ),
      keyboardType: TextInputType.numberWithOptions(
        decimal: _isDecimalField,
        signed: _hasNegatives,
      ),
      textInputAction: TextInputAction.done,
      onEditingComplete: _submit,
      inputFormatters: numberInputFormatters(
        takesDecimalPoint: (text) =>
            _isDecimalField || isFractional(widget.value) || text.contains('.'),
        takesMinus: () => _hasNegatives,
      ),
      textDirection: TextDirection.ltr,
      textAlign: widget.textAlign,
      forceLine: widget.forceLine,
      readOnly: _isReadOnly,
      rendererIgnoresPointer: true,
      showSelectionHandles: showsSelectionHandles,
      onSelectionChanged: handleSelectionChanged,
      onChanged: _typed,
    );
  }

  /// Moves the number by [count] steps from the typed number, else from the
  /// number last reported or shown.
  void step(int count) {
    if (_isReadOnly) return;
    final typed = _isEditing ? parseNumber(_controller.text) : null;
    final from = typed ?? _pending ?? _shown;
    _apply(stepBy(from, widget.step, count, widget.min, widget.max));
  }

  /// Moves the focus to the text and opens its keyboard.
  void requestFocus() => _focusNode.requestFocus();

  bool get _isTextEmpty => _controller.text.isEmpty;

  void _jump({required bool toMax}) {
    final bound = toMax ? widget.max : widget.min;
    if (bound == null || _isReadOnly) return;
    _apply(bound);
  }

  void _setText(num value) {
    final text = formatNumber(value);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Shows the number the parent holds, unless the text already reads it.
  void _syncText() {
    if (parseNumber(_controller.text) != _shown) _setText(_shown);
  }

  /// Shows the number the parent holds once a frame has built its answer to
  /// the change just reported: a parent that refused it puts the old number
  /// back, one that took it changes nothing.
  void _syncAfterFrame() {
    if (_isSyncScheduled) return;
    _isSyncScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _isSyncScheduled = false;
        if (!mounted) return;
        _pending = null;
        if (!_isEditing) _syncText();
      })
      ..ensureVisualUpdate();
  }

  void _report(num next) {
    if (next.isNaN || next == (_pending ?? _shown)) return;
    _pending = next;
    widget.onChanged?.call(next);
  }

  /// Reports [next] and keeps showing the number the parent holds, which a
  /// parent that took the change shows as [next] in its next build and one
  /// that refused it never changes, so a refused number is never painted.
  void _apply(num next) {
    setState(hideSelectionHandles);
    _isEditing = false;
    _report(next);
    _syncText();
    _syncAfterFrame();
  }

  void _typed(String text) {
    final number = parseNumber(text);
    _isEditing =
        number == null ||
        number != clampToBounds(number, widget.min, widget.max);
    if (!_isEditing) _report(number!);
  }

  void _commitOnLeave() {
    if (_focusNode.hasFocus || isAppInactive) return;
    _commit();
  }

  /// Commits the typed text, clamped to the bounds; an empty or unreadable
  /// text puts the number the editor held back.
  void _commit() {
    final number = parseNumber(_controller.text);
    if (number == null) {
      setState(hideSelectionHandles);
      _isEditing = false;
      _syncText();
      return;
    }
    _apply(clampToBounds(number, widget.min, widget.max));
  }

  /// Enter commits like leaving does and keeps focus, as an HTML input does.
  void _submit() {
    _controller.clearComposing();
    _commit();
  }
}

/// [value] as the editor shows it: a whole number with no point, an infinite
/// or NaN number as no text.
///
/// Internal: no barrel exports this file.
String formatNumber(num value) {
  if (!value.isFinite) return '';
  return value == value.truncate()
      ? value.truncate().toString()
      : value.toString();
}

/// The finite number [text] reads, else null.
///
/// Internal: no barrel exports this file.
num? parseNumber(String text) {
  final number = num.tryParse(text);
  return number != null && number.isFinite ? number : null;
}

/// Whether [number] is set and has a fractional part.
///
/// Internal: no barrel exports this file.
bool isFractional(num? number) =>
    number != null && number.isFinite && number % 1 != 0;

/// Whether a field with this [step], [min], and [max] is set up for
/// decimals, which picks its keyboard; fixed by the configuration, so the
/// keyboard never changes during an edit.
///
/// Internal: no barrel exports this file.
bool isDecimalField({required num step, num? min, num? max}) =>
    isFractional(step) || isFractional(min) || isFractional(max);

/// The formatters of a typed number: a comma reads as the decimal point only
/// when the text has no point and as a grouping mark otherwise, every
/// character a number lacks drops, then the longest start of the rest that
/// is one number stays: one minus sign first, one separator.
///
/// [takesDecimalPoint] gets the text before each edit and [takesMinus] is
/// asked at each edit, so both read the field as passed now.
///
/// Internal: no barrel exports this file.
List<TextInputFormatter> numberInputFormatters({
  required bool Function(String text) takesDecimalPoint,
  required bool Function() takesMinus,
}) => [
  FilteringTextInputFormatter.deny(RegExp(r',(?=.*\.)|(?<=\..*),')),
  FilteringTextInputFormatter.deny(',', replacementString: '.'),
  TextInputFormatter.withFunction((oldValue, newValue) {
    final point = takesDecimalPoint(oldValue.text) ? '.' : '';
    final minus = takesMinus() ? '-' : '';
    return FilteringTextInputFormatter.allow(RegExp('[0-9$point$minus]'))
        .formatEditUpdate(oldValue, newValue);
  }),
  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*')),
];

/// Moves the number by [count] steps.
class _StepIntent extends Intent {
  const new(this.count);

  final int count;
}

/// Jumps the number to its maximum or its minimum.
class _JumpIntent extends Intent {
  const new({required this.toMax});

  final bool toMax;
}

/// Delete or Backspace pressed in the editor.
class _DeleteWhenEmptyIntent extends Intent {
  const new();
}

/// Calls the editor's empty-text delete callback; disabled while the text
/// holds a character, so the key falls through to the text editing keys.
class _DeleteWhenEmptyAction extends Action<_DeleteWhenEmptyIntent> {
  new(this._editor);

  final NumberEditorState _editor;

  @override
  bool isEnabled(_DeleteWhenEmptyIntent intent) =>
      _editor._isTextEmpty && !_editor._isReadOnly;

  @override
  void invoke(_DeleteWhenEmptyIntent intent) =>
      _editor.widget.onDeleteWhenEmpty?.call();
}

/// The text of a number editor, whose screen-reader value reads the [unit]
/// after the typed number while the shown text stays the number alone.
class _NumberTextController extends TextEditingController {
  /// Starts with the caret at the end of [text], so a focus gain places no
  /// new selection.
  new({String text = ''})
    : super.fromValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );

  /// What the number counts; null reads the number alone.
  String? unit;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final unit = this.unit;
    final isComposing = withComposing && value.isComposingRangeValid;
    if (unit == null || text.isEmpty || isComposing) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return TextSpan(style: style, text: text, semanticsLabel: '$text $unit');
  }
}
