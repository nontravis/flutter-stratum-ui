import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/pin_input/stratum_pin_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/select_tooltip_input.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hover_builder.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/select_tooltip_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/browser_input/browser_input_none.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui/src/components/form/text_input/browser_input/browser_input_web.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_code.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_semantics.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const _minLength = 4;
const _maxLength = 8;
const _errorRowMinHeight = 24.0;

/// The pointers whose long press opens the menu; a mouse opens it by a right
/// click.
const Set<PointerDeviceKind> _longPressDevices = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.unknown,
};

/// A field for a code of a fixed [length], one digit per cell, such as a
/// one-time password or a PIN.
///
/// It takes typed, autofilled, and pasted digits into [controller], one tap
/// target over the whole row. A paste replaces the whole code; a long press or
/// a right click opens a menu that holds Paste. Undo and redo do nothing in it,
/// so a code the app cleared stays cleared. It never asks the platform to save
/// the code; inside an app's own [AutofillGroup] the platform may still offer
/// to, and `onDisposeAction: AutofillContextAction.cancel` on that group stops
/// it. An error text and a reference
/// line sit under the cells. The cells share the parent's width, so the parent
/// must bound it. A screen reader reads the field as one text field as large as
/// the row, its error as the hint, and hears a new error once. In an iOS or
/// iPadOS app, the hint of a [secure] field ends with its filled count.
///
/// While focused, one cell, the next to fill or the last of a full code, draws
/// the focus ring and a blinking caret; the caret stays steady and colors
/// change at once under reduced motion. A pointer over the row draws the hover
/// border and the text cursor. A disabled field, by [disabled] or a disabled
/// component above, fades, takes no focus or input, and shows the forbidden
/// cursor.
class StratumPinInput extends StratumStatefulWidget {
  /// A code field named [semanticLabel].
  const new({
    super.key,
    required this.semanticLabel,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.secure = true,
    this.errorText,
    this.reference,
    this.referenceLabel,
    this.codeLengthLabel,
    this.filledCountLabel,
    this.style = StratumFieldStyle.outline,
    super.disabled,
    this.onChanged,
    this.onCompleted,
    this.customStyle,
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

  /// Whether the field takes the focus when it first shows.
  final bool autofocus;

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

  /// Builds the part of the screen-reader name after [semanticLabel] from
  /// [length], in place of the built-in English or Thai text; it must not
  /// return empty text.
  final String Function(int length)? codeLengthLabel;

  /// Builds the filled count that ends the screen-reader hint of a [secure]
  /// field in an iOS or iPadOS app, in place of the built-in English or Thai
  /// text; it must not return empty text.
  final String Function(int filled, int length)? filledCountLabel;

  /// Gets the whole code after each edit of the user: typing, Backspace,
  /// autofill, or a paste. A write to [controller] makes no call.
  final ValueChanged<String>? onChanged;

  /// Gets the code once each time it goes from fewer digits than [length] to
  /// [length], by the user or by a write to [controller], and when an edit of
  /// the user turns a full code into a different one, such as a paste. A write
  /// of another full code to [controller] and a change of [length] make no
  /// call. It comes after [onChanged] with the same code, even when that one
  /// cleared or wrote the controller.
  final ValueChanged<String>? onCompleted;

  /// Colors of this field alone; null keeps every themed color. The focus
  /// ring keeps the theme's color.
  final StratumPinInputCustomStyle? customStyle;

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

  /// The node [_releaseSystemUndo] listens to.
  late FocusNode _listenedFocusNode;

  /// Reaches the hidden editor, to open its keyboard.
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  /// The controller [_onText] listens to.
  late TextEditingController _listened;

  /// The text the row last drew.
  late String _code;

  /// The code last seen filling every cell; null while a cell was empty.
  String? _fullCode;

  /// Whether the change the controller is about to report is the user's edit.
  bool _isUserEdit = false;

  /// Whether the edit in flight replaces the whole code, so no typing rule
  /// applies to it.
  bool _isReplacing = false;

  /// Hands the browser's paste and history back to the page; null without
  /// focus.
  VoidCallback? _stopBrowserGuard;

  bool _announcePending = false;

  /// Whether a disabled component above the field disables it.
  bool _isUnderDisabled = false;

  bool get _isDisabled => widget.disabled || _isUnderDisabled;

  @override
  void initState() {
    super.initState();
    _listen();
    _listenedFocusNode = _focusNode..addListener(_releaseSystemUndo);
    // A node handed over with the focus reports no change.
    _releaseSystemUndo();
    // A full code the app hands over in rule is not news to it.
    if (codeOf(_code, widget.length) == _code) _turnsFull(_code);
    _syncAfterFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isUnderDisabled = StratumDisabledScope.of(context);
  }

  @override
  void didUpdateWidget(StratumPinInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != null) {
      _ownFocusNode?.dispose();
      _ownFocusNode = null;
    }
    if (_listenedFocusNode != _focusNode) {
      _listenedFocusNode.removeListener(_releaseSystemUndo);
      _listenedFocusNode = _focusNode..addListener(_releaseSystemUndo);
      // A node detached while focused reports no focus loss.
      _stopBrowserGuard?.call();
      _stopBrowserGuard = null;
    }
    // The app's controller keeps its code when the field takes over.
    if (oldWidget.controller != null && widget.controller == null) {
      _ownController = TextEditingController.fromValue(_listened.value);
    }
    final isSwapped = _listened != _controller;
    final isResized = oldWidget.length != widget.length;
    if (isSwapped) {
      _listened.removeListener(_onText);
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _listen();
    }
    // A new length is no entry of the user, so it reports nothing.
    if (isResized && !isSwapped) _turnsFull(codeOf(_code, widget.length));
    if (isSwapped || isResized) _syncAfterFrame();
    if (widget.errorText != oldWidget.errorText) _announceWhenShown();
  }

  @override
  void dispose() {
    _stopBrowserGuard?.call();
    _listened.removeListener(_onText);
    _listenedFocusNode.removeListener(_releaseSystemUndo);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final errorText = widget.errorText;
    final reference = widget.reference;
    return OwnTextLines(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        gap: theme.space.sm,
        children: [
          _buildRow(context, isNegative: errorText != null && !_isDisabled),
          _errorRow(context, theme, errorText),
          if (reference != null) _referenceLine(context, reference),
        ],
      ),
    );
  }

  /// Announces the error once after the frame that shows a change to it, so a
  /// burst of changes in one frame speaks only the last; an error already set
  /// when the field first shows is not announced.
  void _announceWhenShown() {
    if (_announcePending || widget.errorText == null) return;
    _announcePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _announcePending = false;
      final text = widget.errorText;
      if (!mounted || text == null) return;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          text,
          Directionality.of(context),
        ),
      );
    });
  }

  void _listen() {
    _listened = _controller..addListener(_onText);
    _code = _listened.text;
  }

  void _onText() {
    // The write calls back here with the code in rule.
    if (_writeBack()) return;
    _keepCaretAtEnd();
    final isUserEdit = _isUserEdit;
    _isUserEdit = false;
    if (_listened.text == _code) return;
    setState(() => _code = _listened.text);
    // A user's edit reports from [_onUserEdit], after the change callback.
    if (!isUserEdit) _reportCompletion();
  }

  /// Puts the code back in the controller when its text breaks the digit or
  /// length rule, and returns whether it did.
  bool _writeBack() {
    final text = _listened.text;
    final code = codeOf(text, widget.length);
    if (text == code) return false;
    _listened.value = TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
    return true;
  }

  /// Brings the controller into rule after the frame: a write during the build
  /// would rebuild the app's own listeners inside it and throw.
  void _syncAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _writeBack();
      _keepCaretAtEnd();
      // A swapped controller may hold a code its listener never saw change.
      _reportCompletion();
    });
  }

  /// The one transition of [_fullCode]: records [code] and returns whether it
  /// is a full code to report, one that has just filled every cell or, by
  /// [isUserEdit], replaced a different full one.
  bool _turnsFull(String code, {bool isUserEdit = false}) {
    final before = _fullCode;
    final full = code.length == widget.length ? code : null;
    _fullCode = full;
    if (full == null) return false;
    return before == null || (isUserEdit && full != before);
  }

  void _reportCompletion() {
    final code = codeOf(_listened.text, widget.length);
    if (_turnsFull(code)) widget.onCompleted?.call(code);
  }

  /// Hands over the [code] captured at the edit, since the app may clear the
  /// controller inside the change callback.
  void _onUserEdit(String code) {
    final isReported = _turnsFull(code, isUserEdit: true);
    widget.onChanged?.call(code);
    if (isReported) widget.onCompleted?.call(code);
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

  /// Takes the iOS undo manager back from the editor, which claims it on every
  /// change of its focused node: an undo would bring back a cleared code.
  void _releaseSystemUndo() {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    // After the editor's claim, whose listener runs after this one.
    scheduleMicrotask(() {
      if (!mounted || !_focusNode.hasFocus) return;
      UndoManager.client = null;
      UndoManager.setUndoState();
    });
  }

  void _focusField() {
    _focusNode.requestFocus();
    // Reopens a keyboard the user closed while the field kept focus.
    editableTextKey.currentState?.requestKeyboard();
  }

  /// Makes [code], already in rule, the user's edit of the whole field.
  void _replaceCode(String code) {
    _isReplacing = true;
    editableTextKey.currentState?.userUpdateTextEditingValue(
      TextEditingValue(
        text: code,
        selection: TextSelection.collapsed(offset: code.length),
      ),
      // Any other cause makes the editor take the focus, which a late
      // clipboard read must not do.
      SelectionChangedCause.keyboard,
    );
    _isReplacing = false;
  }

  /// Replaces the code with the digits of [text]; a text without any digit
  /// keeps the code.
  void _pasteText(String text) {
    if (_isDisabled) return;
    final code = codeOf(text, widget.length);
    // An unchanged value makes the editor take the focus back, which a late
    // clipboard read must not do.
    if (code.isNotEmpty && code != _controller.text) _replaceCode(code);
  }

  Future<void> _pasteCode() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text;
      if (text != null && mounted) _pasteText(text);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'flutter_stratum_ui',
          context: ErrorDescription('while pasting a code'),
        ),
      );
    }
  }

  /// Makes the digits of [text] the code, and no text an empty code.
  void _setText(String text) {
    if (text.isNotEmpty) {
      _pasteText(text);
    } else if (_controller.text.isNotEmpty) {
      _replaceCode(text);
    }
  }

  /// The menu of the field: Paste, and whatever the app adds of its own.
  List<StratumSelectTooltipItem> _menuActions(
    BuildContext context,
    List<StratumSelectTooltipItem> actions,
  ) => [
    for (final item in actions)
      if (item.action == StratumSelectTooltipAction.paste)
        item.copyWith(onPressed: () => unawaited(_pasteCode()))
      else if (item.action == StratumSelectTooltipAction.custom)
        item,
  ];

  Future<void> _openPasteMenu() async {
    if (_isDisabled) return;
    _focusField();
    final editor = editableTextKey.currentState;
    if (editor == null) return;
    // Paste is the only action, so a status still unknown opens nothing.
    await editor.clipboardStatus.update();
    if (!mounted || !_focusNode.hasFocus) return;
    // Not showToolbar: a blur drops the editor's selection overlay, which only
    // the toggle creates again. The hide keeps the toggle from closing.
    editor
      ..hideToolbar(false)
      ..toggleToolbar(false);
  }

  void _onFocusChange(bool hasFocus) {
    _keepCaretAtEnd();
    _stopBrowserGuard?.call();
    _stopBrowserGuard = hasFocus
        ? guardBrowserInput(
            onPaste: _pasteText,
            currentText: () => _controller.text,
          )
        : null;
    // The caret cell follows the focus.
    setState(() {});
  }

  /// The cells over the hidden editor, as one tap target.
  Widget _buildRow(BuildContext context, {required bool isNegative}) {
    return SelectTooltipInputScope(
      onMenuKey: () => unawaited(_openPasteMenu()),
      child: TextFieldTapRegion(
        child: FieldCursorRegion(
          child: MouseRegion(
            cursor: SystemMouseCursors.text,
            child: GestureDetector(
              excludeFromSemantics: true,
              supportedDevices: _longPressDevices,
              onLongPress: () => unawaited(_openPasteMenu()),
              child: ClickSurface(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: _focusField,
                  onSecondaryTap: () => unawaited(_openPasteMenu()),
                  child: StackLayout(
                    children: [
                      // Painted, never hidden: the selection menu anchors to
                      // it.
                      Positioned.fill(child: _buildFieldNode(context)),
                      _buildCells(isNegative: isNegative),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCells({required bool isNegative}) {
    final code = codeOf(_code, widget.length);
    final caretIndex = !_isDisabled && _focusNode.hasFocus
        ? math.min(code.length, widget.length - 1)
        : null;
    return HoverBuilder(
      builder: (context, isHovered, _) => PinInputCells(
        code: code,
        length: widget.length,
        secure: widget.secure,
        style: widget.style,
        caretIndex: caretIndex,
        isHovered: isHovered,
        isNegative: isNegative,
        customStyle: widget.customStyle,
      ),
    );
  }

  /// The hidden editor as the one screen-reader node of the field, as large
  /// as the row.
  Widget _buildFieldNode(BuildContext context) {
    final disabled = _isDisabled;
    final lengthText =
        widget.codeLengthLabel?.call(widget.length) ??
        builtInLabelsOf(context).pinCodeLengthLabel(widget.length);
    assert(lengthText != '', 'codeLengthLabel must not return empty text.');
    return Semantics(
      container: true,
      label: '${widget.semanticLabel}, $lengthText',
      hint: _hintOf(context),
      enabled: !disabled,
      onTap: disabled ? null : _focusField,
      child: PinFieldSemantics(
        onPaste: disabled ? null : () => unawaited(_pasteCode()),
        onSetText: disabled ? null : _setText,
        child: Center(
          // A focus gain keeps a caret the app left inside the code, and the
          // controller says nothing.
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: _onFocusChange,
            child: _buildEditorKeys(_buildEditor(context)),
          ),
        ),
      ),
    );
  }

  /// The error text, then the filled count where the field states one.
  String? _hintOf(BuildContext context) {
    // VoiceOver on iOS states no count for a secure field. TalkBack does, so
    // one here would be read twice.
    final statesCount =
        widget.secure && !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    if (!statesCount) return widget.errorText;
    final filled = codeOf(_code, widget.length).length;
    final countText =
        widget.filledCountLabel?.call(filled, widget.length) ??
        builtInLabelsOf(context).pinFilledCountLabel(filled, widget.length);
    assert(countText != '', 'filledCountLabel must not return empty text.');
    return [?widget.errorText, countText].join(', ');
  }

  /// Takes the paste, undo, and redo keys from [editor]: its paste inserts at
  /// the caret, and its undo brings back a code the app cleared.
  Widget _buildEditorKeys(Widget editor) => Actions(
    actions: {
      PasteTextIntent: CallbackAction<PasteTextIntent>(
        onInvoke: (_) => unawaited(_pasteCode()),
      ),
      UndoTextIntent: DoNothingAction(),
      RedoTextIntent: DoNothingAction(),
    },
    child: editor,
  );

  Widget _buildEditor(BuildContext context) {
    const transparent = Colors.transparent;
    return AutofillGroup(
      // The app owns the code, so the platform must not offer to save it.
      onDisposeAction: AutofillContextAction.cancel,
      child: EditableText(
        key: editableTextKey,
        controller: _controller,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        onChanged: _onUserEdit,
        style: StratumTextStyle.header.s24.colorPrimary
            .build(context)
            .copyWith(color: transparent),
        cursorColor: transparent,
        backgroundCursorColor: transparent,
        showCursor: false,
        rendererIgnoresPointer: true,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        keyboardType: TextInputType.numberWithOptions(password: widget.secure),
        obscureText: widget.secure,
        autocorrect: false,
        enableSuggestions: false,
        // The SDK's autofill group leaves this out of the configuration it
        // attaches, so the platform gets it only with a later config update.
        enableIMEPersonalizedLearning: false,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [TextInputFormatter.withFunction(_formatEdit)],
        selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
        contextMenuBuilder: selectTooltipMenuOf(actionsBuilder: _menuActions),
      ),
    );
  }

  TextEditingValue _formatEdit(
    TextEditingValue before,
    TextEditingValue after,
  ) {
    final code = _isReplacing
        ? after.text
        : codeAfterEdit(before.text, after.text, widget.length);
    _isUserEdit = code != before.text;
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
                  .color(
                    widget.customStyle?.errorTextColor ??
                        theme.color.text.color.negative,
                  )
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
    // A node of its own: plain text would merge into the container above,
    // which a screen reader reads before the field.
    return Semantics(
      container: true,
      child: Text(
        line,
        textAlign: TextAlign.center,
        style: StratumTextStyle.body.s12.colorSecondary
            .build(context)
            .copyWith(color: widget.customStyle?.referenceTextColor),
      ),
    );
  }
}
