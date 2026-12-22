import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_code.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const _minLength = 4;
const _maxLength = 8;
const _errorRowMinHeight = 24.0;

/// A field for a code of a fixed [length], one digit per cell, such as a
/// one-time password or a PIN.
///
/// It takes typed and autofilled digits into [controller], one tap target over
/// the whole row. An error text and a reference line sit under the cells. The
/// cells share the parent's width, so the parent must bound it.
class StratumPinInput extends StratumStatefulWidget {
  /// A code field named [semanticLabel].
  const new({
    super.key,
    required this.semanticLabel,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.secure = true,
    this.errorText,
    this.reference,
    this.referenceLabel,
    this.style = StratumFieldStyle.outline,
    super.disabled,
  }) : assert(semanticLabel != '', 'semanticLabel must not be empty.'),
       assert(
         length >= _minLength && length <= _maxLength,
         'length must be between 4 and 8.',
       ),
       assert(errorText != '', 'errorText must not be empty.'),
       assert(reference != '', 'reference must not be empty.');

  /// The name of the field; it must not be empty.
  final String semanticLabel;

  /// The number of cells, 4 to 8.
  final int length;

  /// Holds the code; null makes the field keep its own.
  final TextEditingController? controller;

  /// Moves and reports the field's focus; null makes the field keep its own.
  final FocusNode? focusNode;

  /// Whether a filled cell shows a dot in place of its digit, and the
  /// platform treats the code as a password.
  final bool secure;

  /// How the cells are filled and bordered.
  final StratumFieldStyle style;

  /// Shows under the cells and turns them negative; it must not be empty.
  final String? errorText;

  /// The code to match against the message that carried the digits; null
  /// draws no line, and it must not be empty.
  final String? reference;

  /// Builds the whole reference line from [reference], in place of the
  /// built-in English or Thai text; it must not return empty text.
  final String Function(String reference)? referenceLabel;

  @override
  State<StratumPinInput> createState() => _StratumPinInputState();
}

class _StratumPinInputState extends State<StratumPinInput> {
  TextEditingController? _ownController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  /// Reaches the hidden editor, to open its keyboard.
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  /// The controller [_onText] listens to.
  late TextEditingController _listened;

  /// The text the row last drew.
  late String _code;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(StratumPinInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != null) {
      _ownFocusNode?.dispose();
      _ownFocusNode = null;
    }
    if (_listened != _controller) {
      _listened.removeListener(_onText);
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _listen();
    }
  }

  @override
  void dispose() {
    _listened.removeListener(_onText);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final errorText = widget.errorText;
    final reference = widget.reference;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      gap: theme.space.sm,
      children: [
        _buildRow(context, isNegative: errorText != null),
        _errorRow(context, theme, errorText),
        if (reference != null) _referenceLine(context, reference),
      ],
    );
  }

  void _listen() {
    _listened = _controller..addListener(_onText);
    _code = _listened.text;
  }

  void _onText() {
    _keepCaretAtEnd();
    if (_listened.text == _code) return;
    setState(() => _code = _listened.text);
  }

  /// Undoes every move of the caret, by a key, a focus gain, assistive
  /// technology, or the app: the field edits the end of the code alone.
  void _keepCaretAtEnd() {
    final selection = _listened.selection;
    final end = _listened.text.length;
    // Not an equality check: the platform may report either affinity.
    if (selection.isCollapsed && selection.extentOffset == end) return;
    _listened.selection = TextSelection.collapsed(offset: end);
  }

  void _focusField() {
    _focusNode.requestFocus();
    // Reopens a keyboard the user closed while the field kept focus.
    editableTextKey.currentState?.requestKeyboard();
  }

  /// The cells over the hidden editor, as one tap target.
  Widget _buildRow(BuildContext context, {required bool isNegative}) {
    return TextFieldTapRegion(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _focusField,
        child: StackLayout(
          children: [
            // Painted, never hidden: the selection menu anchors to it.
            Positioned.fill(
              child: Center(
                // A focus gain keeps a caret the app left inside the code,
                // and the controller says nothing.
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  includeSemantics: false,
                  onFocusChange: (_) => _keepCaretAtEnd(),
                  child: _buildEditor(context),
                ),
              ),
            ),
            PinInputCells(
              code: codeOf(_code, widget.length),
              length: widget.length,
              secure: widget.secure,
              style: widget.style,
              caretIndex: null,
              isHovered: false,
              isNegative: isNegative,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditor(BuildContext context) {
    const transparent = Colors.transparent;
    return AutofillGroup(
      // The app owns the code, so the platform must not offer to save it.
      onDisposeAction: AutofillContextAction.cancel,
      child: EditableText(
        key: editableTextKey,
        controller: _controller,
        focusNode: _focusNode,
        style: StratumTextStyle.header.s24
            .build(context)
            .copyWith(color: transparent),
        cursorColor: transparent,
        backgroundCursorColor: transparent,
        showCursor: false,
        rendererIgnoresPointer: true,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        keyboardType: TextInputType.number,
        obscureText: widget.secure,
        autocorrect: false,
        enableSuggestions: false,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [TextInputFormatter.withFunction(_formatEdit)],
        selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
      ),
    );
  }

  TextEditingValue _formatEdit(
    TextEditingValue before,
    TextEditingValue after,
  ) {
    final code = codeAfterEdit(before.text, after.text, widget.length);
    return TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
  }

  /// Holds one scaled line even with no error, so a one-line error moves
  /// nothing.
  Widget _errorRow(
    BuildContext context,
    StratumTheme theme,
    String? errorText,
  ) {
    return RowLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      style: const WidgetStyle(minHeight: _errorRowMinHeight),
      children: [
        Flexible(
          child: ExcludeSemantics(
            child: Text(
              errorText ?? '',
              textAlign: TextAlign.center,
              style: StratumTextStyle.paragraph.s14
                  .color(theme.color.text.color.negative)
                  .build(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _referenceLine(BuildContext context, String reference) {
    final line =
        widget.referenceLabel?.call(reference) ??
        builtInLabelsOf(context).pinReferenceLabel(reference);
    assert(line != '', 'referenceLabel must not return empty text.');
    return Text(
      line,
      textAlign: TextAlign.center,
      style: StratumTextStyle.body.s12.colorSecondary.build(context),
    );
  }
}
