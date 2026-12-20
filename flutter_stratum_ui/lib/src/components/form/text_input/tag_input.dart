import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart'
    show
        BoxConstraints,
        ChildSemanticsConfigurationsResultBuilder,
        ClipRectLayer,
        LayerHandle,
        PaintingContext,
        RenderObject,
        RenderProxyBox,
        SemanticsConfiguration;
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart'
    show StratumFocusBorder;
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart'
    show CloseReachBox;
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/box_row.dart'
    show BandCenter, BoxRow, RowPart, RowSlot;
import 'package:flutter_stratum_ui/src/components/form/common/field_caret.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTargetHost, fieldBoxHeight, minFieldHeight;
import 'package:flutter_stratum_ui/src/components/form/common/select_tooltip_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_entry.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input_look.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_rows.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The mark of a required field.
const String _requiredMark = '\u2731';

/// The width of a tag's remove button's tap area, which runs as tall as the
/// tag.
const double _minimumRemoveWidth = 24;

/// The zero-width character the input keeps before the caret while it holds
/// no typed text, so a soft keyboard has a character to delete: no soft
/// keyboard sends a key event for Backspace in an empty input.
const String _sentinel = '\u200B';

/// The input's value while it holds no typed text: the sentinel, the caret
/// after it.
const TextEditingValue _emptyValue = TextEditingValue(
  text: _sentinel,
  selection: TextSelection.collapsed(offset: 1),
);

/// The causes of a selection change that a pointer makes.
const Set<SelectionChangedCause> _pointerCauses = {
  SelectionChangedCause.tap,
  SelectionChangedCause.doubleTap,
  SelectionChangedCause.longPress,
  SelectionChangedCause.forcePress,
  SelectionChangedCause.drag,
};

/// The keys that change no text and never clear a selected tag.
final Set<LogicalKeyboardKey> _modifierKeys = {
  LogicalKeyboardKey.shiftLeft,
  LogicalKeyboardKey.shiftRight,
  LogicalKeyboardKey.controlLeft,
  LogicalKeyboardKey.controlRight,
  LogicalKeyboardKey.altLeft,
  LogicalKeyboardKey.altRight,
  LogicalKeyboardKey.metaLeft,
  LogicalKeyboardKey.metaRight,
  LogicalKeyboardKey.capsLock,
  LogicalKeyboardKey.fn,
};

/// A form field that turns each typed value into a removable tag, for several
/// free-form values such as emails, labels, or keywords, with a label, helper
/// text, and a status message.
///
/// The field fills the width of its parent unless `customWidth` sets one, and
/// `size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
/// one-row box height, at least 24 px, and picks the largest step that fits it
/// for the tags inside. The box sits in a [StratumFieldFrame], which draws the
/// [label], the focus ring, and one status message or the [helperText]. One
/// tag draws for each entry of [value], in order, then the typed text, on one
/// wrapping row. The [placeholder] shows while the field holds no tag and no
/// typed text, as do the ✱ mark of a required field and the keys of [shortcut],
/// which the latter hides on focus. While [loading], a spinner shows at the
/// end of the box in place of the mark and the field keeps taking typing,
/// commits, and removals; the app ends the loading, since the field holds no
/// timer.
///
/// The border paints 1 px outside the box, except a shaded box at rest or
/// disabled, so give a clipping parent, such as a list row or a table cell,
/// 1 px of room on each side.
///
/// ## Use when
///
/// - The user enters several emails, labels, or keywords, each removable on
///   its own
///
/// ## Don't use when
///
/// - Only one value is needed: use a text input
/// - The values come from a fixed list: use a tag dropdown
///
/// ## Accessibility
///
/// - The field needs a [label] or a [semanticLabel]; a placeholder never
///   stands in for it
/// - A tag shows its value as text, and a status message adds a glyph beside
///   its color
/// - A screen reader reads the label, each tag with its remove button, then
///   one text field; a remove button reads "Remove" plus its tag's value, or
///   [removeLabel] and the value
/// - Each commit, skipped duplicate, removal, and selected tag sends one
///   announcement in the app's language, or the text of [addedLabel],
///   [duplicateLabel], or [selectedTagLabel]
/// - A remove button takes no Tab stop; Backspace, the arrow keys, Delete, and
///   Escape reach each tag from the input, which keeps focus
/// - Tab runs an acting [leftItem], the input, then an acting [rightItem]; a
///   decorative icon, a prefix, and a suffix take no Tab stop
/// - While [loading], the text field's node reads the label, then
///   [loadingLabel] or the built-in "Loading"; the spinner adds no node and
///   nothing is announced when loading starts or ends
/// - A required field reads as required whatever it holds; the ✱ mark adds no
///   node
/// - While the keys of [shortcut] show, the field's name ends with their names
/// - A [readOnly] field keeps its one Tab stop and reads as read only
/// - A disabled field takes no focus, tap, or key and reads as disabled; its
///   remove buttons stay drawn and take no press
class StratumTagInput extends StratumStatefulWidget {
  const new({
    super.key,
    this.value = const [],
    this.focusNode,
    this.placeholder,
    this.label,
    this.semanticLabel,
    this.helperText,
    this.errorText,
    this.warningText,
    this.successText,
    this.isRequired = false,
    this.leftItem,
    this.rightItem,
    this.shortcut,
    this.keyboardType,
    this.autofocus = false,
    this.readOnly = false,
    this.selectionActionsBuilder,
    this.contextMenuBuilder,
    this.loadingLabel,
    this.removeLabel,
    this.addedLabel,
    this.duplicateLabel,
    this.selectedTagLabel,
    this.maxLines = 3,
    this.style = StratumFieldStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.loading,
    this.onChanged,
  }) : assert(
         (label != null && label != '') ||
             (semanticLabel != null && semanticLabel != ''),
         'A StratumTagInput needs a label or a semanticLabel.',
       ),
       assert(removeLabel != '', 'removeLabel must not be empty.'),
       assert(loadingLabel != '', 'loadingLabel must not be empty.'),
       assert(maxLines >= 1, 'maxLines must be at least 1.'),
       assert(
         customHeight == null || customHeight >= minFieldHeight,
         'customHeight must be at least $minFieldHeight.',
       );

  /// The values of the tags, one tag per entry in order, duplicates included;
  /// no entry is empty.
  final List<String> value;

  /// The field's focus; null makes the field keep its own.
  final FocusNode? focusNode;

  /// A prompt shown while the field holds no tag and no typed text, such as
  /// "Add emails"; never the field's name.
  final String? placeholder;

  /// The name shown above the box and read as the field's name; null shows
  /// none, and the field then needs a [semanticLabel].
  final String? label;

  /// The name a screen reader reads when the field shows no [label]; the field
  /// needs a [label] or this, else it does not build.
  final String? semanticLabel;

  /// The hint shown below the box until a status message replaces it.
  final String? helperText;

  /// The error message; the most severe of the three messages is the one
  /// shown.
  final String? errorText;

  /// The warning message.
  final String? warningText;

  /// The success message.
  final String? successText;

  /// Whether the field asks for a value: a ✱ mark shows while it holds no tag,
  /// no typed text, and no loading, and a screen reader reads the field as
  /// required whatever it holds.
  final bool isRequired;

  /// The item before the tags, one of the kinds a text field takes, drawn at
  /// the field's size step; an item that acts takes its own Tab stop before
  /// the input. Null draws none.
  final StratumTextInputLeftItem? leftItem;

  /// The item after the tags, one of the kinds a text field takes, drawn at
  /// the field's size step; an item that acts takes its own Tab stop after
  /// the input. Null draws none.
  final StratumTextInputRightItem? rightItem;

  /// The shortcut a scope above declares, its resolved keys drawn at the end
  /// of the box while the field holds no tag and no typed text and has no
  /// focus; null shows none.
  ///
  /// The field only shows the keys: the scope binds them, a tap on them
  /// focuses the input and never runs the shortcut, and a printing key typed
  /// into the field runs none. While the hint visibility shows the keys, a
  /// screen reader reads their names after the field's name. A shortcut no
  /// scope above declares fails an assert.
  final StratumKeyboardShortcut? shortcut;

  /// The keyboard the typed text asks for; null takes the platform's text
  /// keyboard.
  final TextInputType? keyboardType;

  /// Whether the field takes focus when it first shows.
  final bool autofocus;

  /// Whether the field shows its tags and takes no change: the tags draw with
  /// no remove button, typing, paste, commits, and removal keys do nothing,
  /// and the field keeps its one Tab stop.
  final bool readOnly;

  /// Rewrites the actions of the select tooltip after the app-wide callback;
  /// null opens them as they are.
  final SelectTooltipActionsBuilder? selectionActionsBuilder;

  /// Builds the whole toolbar over a selection; null opens the select
  /// tooltip.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// The word a screen reader reads after the label while the field is
  /// [loading]; null reads the built-in "Loading".
  final String? loadingLabel;

  /// The word a screen reader reads before a tag's value on its remove button;
  /// null reads the built-in "Remove". Never empty.
  final String? removeLabel;

  /// The announcement of a newly added value, given the value; null announces
  /// the built-in text in the app's language.
  final String Function(String value)? addedLabel;

  /// The announcement of a value the field skips as a duplicate, given the
  /// value; null announces the built-in text in the app's language.
  final String Function(String value)? duplicateLabel;

  /// The announcement of a tag that becomes selected, given the tag's value;
  /// null announces the built-in text in the app's language.
  final String Function(String value)? selectedTagLabel;

  /// The most rows the box grows to before it keeps its height and scrolls
  /// the rest; at least 1.
  ///
  /// A drag scrolls the rows only while the field has focus, the wheel and a
  /// trackpad at any time.
  final int maxLines;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  /// Called with the whole new list after each commit or removal, always a new
  /// list and never the one in [value].
  ///
  /// A removal leaves at once: focus stays in the input, and the field offers
  /// no undo. With no [onChanged], the field shows its tags with no remove
  /// button and removes none.
  ///
  /// The field keeps a committed piece in its input until the next [value]
  /// holds it, so an app that refuses a piece leaves it in the input; Enter,
  /// the action key, or moving focus out in a later frame commits it again.
  final ValueChanged<List<String>>? onChanged;

  @override
  bool get dimsWhenDisabled => false;

  @override
  State<StratumTagInput> createState() => _StratumTagInputState();
}

class _StratumTagInputState extends State<StratumTagInput>
    with TouchSelectionHandles<StratumTagInput> {
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];
  static const _leftOrder = NumericFocusOrder(0);
  static const _inputOrder = NumericFocusOrder(1);
  static const _rightOrder = NumericFocusOrder(2);

  final TextEditingController _controller = _TagTextController();
  final ScrollController _rowsController = ScrollController();
  final GlobalKey _rowsKey = GlobalKey();
  final GlobalKey _inputKey = GlobalKey();
  FocusNode? _ownFocusNode;

  /// The index of the selected tag, whose ring shows while the input keeps
  /// focus; null when no tag is selected. Change it through [_select].
  int? _selectedIndex;

  /// A copy of the list the field last built or sent for a removal, so a list
  /// the app changes in place still reads as changed and an app that takes the
  /// field's own list reads as unchanged.
  List<String> _seen = const [];

  /// The list the field last sent for a removal, until the app's next build or
  /// the end of the frame, so a second key in the same frame acts on the list
  /// the first one left. Null otherwise.
  List<String>? _sent;

  /// For each tag of [_sent], its index in the list the field drew, so a
  /// remove button finds its own tag after an earlier removal. Null with
  /// [_sent].
  List<int>? _sentFrom;

  /// Whether a scroll of the caret or the selected tag into view waits for the
  /// next frame.
  bool _isRevealScheduled = false;

  /// The typed text as the listener last saw it.
  String _lastTyped = '';

  /// Whether a Backspace key event just acted, so the same press arriving as
  /// a deleted sentinel counts once.
  bool _isKeyBackspaceHandled = false;

  /// Whether the last Tab committed the typed text and no edit has come since,
  /// so the next Tab leaves the field instead of committing a piece the app
  /// left in the input.
  bool _isTabCommitted = false;

  /// Whether the typed text is empty, as the box last built it.
  bool _isTextEmpty = true;

  /// Whether the input has focus, as the listener last saw it.
  bool _hasFocus = false;

  /// The focus node [_onFocusChanged] listens to.
  FocusNode? _listenedNode;

  /// The pieces the last commit added, awaiting the app's next list.
  List<String> _pending = const [];

  /// The count of commits made, so a late frame callback knows its commit.
  int _commitId = 0;

  /// Each piece's outcome of the last commit, in order.
  List<TagOutcome> _outcomes = const [];

  /// The input text the last commit left for [_pending].
  String _pendingText = '';

  /// Whether the frame of the last commit has not ended, so a second commit
  /// key or a blur on its pending text in that frame is the same press.
  bool _isCommitFrameOpen = false;

  late final TextInputFormatter _formatter = TextInputFormatter.withFunction(
    _formatEdit,
  );

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  TextEditingController get selectionController => _controller;

  @override
  bool get isSelectionReadOnly => widget.readOnly;

  @override
  bool get isSelectionDisabled => _isDisabled;

  /// Whether the field is disabled: its own `disabled`, or a disabled
  /// component above it.
  bool get _isDisabled => widget.disabled || StratumDisabledScope.of(context);

  /// Whether the field holds a tag or typed text; the one reading of "empty"
  /// the placeholder, the required mark, and the shortcut keys share.
  bool get _isFilled => widget.value.isNotEmpty || !_isTextEmpty;

  /// Whether the required mark shows: the field is required, holds nothing,
  /// and is not loading.
  bool get _showsMark => widget.isRequired && !_isFilled && !widget.loading;

  /// The typed text, never the sentinel.
  String get _typed => _controller.text.replaceAll(_sentinel, '');

  /// Whether tags can be removed: the field takes changes and has an
  /// [StratumTagInput.onChanged] to send them to.
  bool get _canRemove => !widget.readOnly && widget.onChanged != null;

  /// The list the key paths act on: the one a removal just sent, else the
  /// app's.
  List<String> get _tags => _sent ?? widget.value;

  @override
  void initState() {
    super.initState();
    _seen = [...widget.value];
    _controller
      ..value = _emptyValue
      ..addListener(_onTextChanged);
    _syncFocusListener();
  }

  @override
  void didUpdateWidget(StratumTagInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncFocusListener();
    if ((widget.readOnly && !oldWidget.readOnly) ||
        (widget.disabled && !oldWidget.disabled)) {
      _select(null);
    }
    _clearSent();
    if (!listEquals(_seen, widget.value)) {
      _select(null);
      _scheduleReveal();
    }
    _seen = [...widget.value];
    if (_pending.any(widget.value.contains)) _settle();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isDisabled) _select(null);
  }

  @override
  void dispose() {
    _listenedNode?.removeListener(_onFocusChanged);
    _controller.dispose();
    _rowsController.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      !widget.value.contains(''),
      'A StratumTagInput value must not hold an empty string.',
    );
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumTextInputMetrics.of(step).height,
      steps: _steps,
    );
    final metrics = StratumTextInputMetrics.of(fit.step);
    final hint = ShortcutHint.of(
      context,
      widget.shortcut,
      componentDisabled: _isDisabled,
      ownAction: _focusInput,
    );
    final field = Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: SizedBox(
        width: fit.width,
        child: StratumFieldFrame(
          label: widget.label,
          semanticLabel: _nameEndingWith(hint.keyPhrase),
          helperText: widget.helperText,
          errorText: widget.errorText,
          warningText: widget.warningText,
          successText: widget.successText,
          style: widget.style,
          size: fit.step,
          builder: (context, state) => _buildBox(
            context,
            state,
            fit.step,
            metrics,
            fieldBoxHeight(fit.height, metrics.height),
            hint,
          ),
        ),
      ),
    );
    // The field names no key phrase for a tap surface inside it to keep.
    return SelectTooltipEditorScope(
      editableTextKey: editableTextKey,
      child: ShownShortcutReporter(
        id: hint.shownId,
        keyPhrase: null,
        child: field,
      ),
    );
  }

  void _focusInput() => _focusNode.requestFocus();

  /// The field's screen-reader name: the label, else the semantic label, then
  /// [keyPhrase] after a comma while the hint visibility shows the keys.
  String? _nameEndingWith(String? keyPhrase) {
    final name = _hasLabel ? widget.label : widget.semanticLabel;
    if (keyPhrase == null) return name;
    return name == null ? keyPhrase : '$name, $keyPhrase';
  }

  /// Rebuilds the box only when the typed text empties or fills: a keystroke
  /// changes nothing the box draws outside the editor.
  void _onTextChanged() {
    final typed = _typed;
    if (_pending.isNotEmpty && typed != _pendingText) _pending = const [];
    if (typed != _lastTyped) {
      _lastTyped = typed;
      _select(null);
      _scheduleReveal();
    }
    final isEmpty = typed.isEmpty;
    if (isEmpty == _isTextEmpty) return;
    setState(() => _isTextEmpty = isEmpty);
  }

  /// Selects the tag at [index], or none for null: the one place a selection
  /// changes. A tag that becomes selected is announced once, since it takes no
  /// focus of its own.
  void _select(int? index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    if (index == null) return;
    _scheduleReveal();
    final tags = _tags;
    if (index < tags.length) _announceSelected(tags[index]);
  }

  /// Scrolls the selected tag, else the typed text, into view once the frame
  /// has laid the rows out.
  void _scheduleReveal() {
    if (_isRevealScheduled) return;
    _isRevealScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _isRevealScheduled = false;
        if (mounted) _reveal();
      })
      ..ensureVisualUpdate();
  }

  void _reveal() {
    if (!_focusNode.hasFocus) return;
    final selected = _selectedIndex;
    final rows = _rowsKey.currentContext?.findRenderObject();
    final target = selected == null || rows == null
        ? _inputKey.currentContext?.findRenderObject()
        : tagRowChildAt(rows, selected);
    if (target == null) return;
    final motion = _motionOf(context);
    target.showOnScreen(
      rect: _withRowsPadding(target.paintBounds),
      duration: motion.duration ?? Duration.zero,
      curve: motion.curve ?? Curves.easeInOutSine,
    );
  }

  /// [bounds] grown by the rows' vertical padding, so a row scrolled to an end
  /// of the rows brings that end's padding into view with it.
  Rect _withRowsPadding(Rect bounds) {
    final rows = _rowsKey.currentWidget;
    if (rows is! TagRows) return bounds;
    final padding = rows.padding.resolve(Directionality.of(context));
    return Rect.fromLTRB(
      bounds.left,
      bounds.top - padding.top,
      bounds.right,
      bounds.bottom + padding.bottom,
    );
  }

  /// The scroll to the caret or the selected tag: the theme's `fast` level, a
  /// jump under reduced motion.
  AnimationStyle _motionOf(BuildContext context) => context.reducesMotion
      ? AnimationStyle.noAnimation
      : context.theme.animation.fast;

  void _announceSelected(String value) {
    final label =
        widget.selectedTagLabel ?? builtInLabelsOf(context).selectedTagLabel;
    _announce([label(value)]);
  }

  /// Moves the focus listener to the node the field now uses.
  void _syncFocusListener() {
    final node = _focusNode;
    if (identical(node, _listenedNode)) return;
    _listenedNode?.removeListener(_onFocusChanged);
    node.addListener(_onFocusChanged);
    _listenedNode = node;
    _hasFocus = node.hasFocus;
  }

  /// Commits the typed text once focus has left the input for a whole frame,
  /// so a press that takes no focus never counts as a loss.
  void _onFocusChanged() {
    final hasFocus = _focusNode.hasFocus;
    final changed = hasFocus != _hasFocus;
    _hasFocus = hasFocus;
    if (changed) _isTabCommitted = false;
    if (changed && widget.shortcut != null) setState(() {});
    if (hasFocus) return;
    final isCommitSameFrame = _isCommitFrameOpen;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || _focusNode.hasFocus) return;
        _select(null);
        if (isCommitSameFrame && _isPendingTyped) return;
        _commitTyped();
      })
      ..ensureVisualUpdate();
  }

  /// Keeps the sentinel while no text is typed and drops it once text is; a
  /// deleted sentinel is a Backspace in an empty input. Commits an edit that
  /// adds a comma or a line break, else passes it on.
  TextEditingValue _formatEdit(
    TextEditingValue oldValue,
    TextEditingValue next,
  ) {
    if (widget.readOnly) return oldValue;
    _isTabCommitted = false;
    final value = _withoutSentinel(next);
    if (value.text.isEmpty) {
      if (_isBackspaceOnEmpty(oldValue, next)) _onSentinelDeleted();
      return _emptyValue;
    }
    final isComposing = value.composing.isValid && !value.composing.isCollapsed;
    final previous = oldValue.text.replaceAll(_sentinel, '');
    if (isComposing || !hasTagSeparator(insertedText(previous, value.text))) {
      return value;
    }
    return _valueOf(_commit(value.text));
  }

  /// Whether [next] deletes the sentinel [oldValue] holds alone with the caret
  /// right after it, which a Backspace does and a cut of a selection does not.
  bool _isBackspaceOnEmpty(TextEditingValue oldValue, TextEditingValue next) =>
      next.text.isEmpty &&
      oldValue.text == _sentinel &&
      oldValue.selection.isCollapsed &&
      oldValue.selection.baseOffset == _sentinel.length;

  /// [value] without the sentinel, its selection and composing range moved
  /// to match.
  TextEditingValue _withoutSentinel(TextEditingValue value) {
    final text = value.text;
    if (!text.contains(_sentinel)) return value;
    int moved(int offset) => offset < 0
        ? offset
        : offset - _sentinel.allMatches(text.substring(0, offset)).length;
    final selection = value.selection;
    final composing = value.composing;
    return TextEditingValue(
      text: text.replaceAll(_sentinel, ''),
      selection: selection.isValid
          ? selection.copyWith(
              baseOffset: moved(selection.baseOffset),
              extentOffset: moved(selection.extentOffset),
            )
          : selection,
      composing: composing.isValid
          ? TextRange(start: moved(composing.start), end: moved(composing.end))
          : composing,
    );
  }

  /// The input's value for [typed]: the text with the caret after it, or the
  /// sentinel alone when nothing is typed.
  TextEditingValue _valueOf(String typed) => typed.isEmpty
      ? _emptyValue
      : TextEditingValue(
          text: typed,
          selection: TextSelection.collapsed(offset: typed.length),
        );

  /// Commits the typed text on the action key unless an input method is
  /// still composing it.
  void _onSubmitted(String text) {
    if (_isComposing) return;
    _commitTyped();
  }

  /// Whether an input method is composing the typed text.
  bool get _isComposing {
    final composing = _controller.value.composing;
    return composing.isValid && !composing.isCollapsed;
  }

  void _commitTyped() {
    if (widget.readOnly || _isDisabled) return;
    final typed = _typed;
    if (_isCommitFrameOpen && _isPendingTyped) return;
    final shown = _commit(typed);
    if (shown == typed) return;
    _controller.value = _valueOf(shown);
  }

  /// Whether the input still holds the text a commit left for the app to take.
  bool get _isPendingTyped => _pending.isNotEmpty && _typed == _pendingText;

  /// Commits the pieces of [text] and returns the text the input then holds:
  /// the added pieces until the app takes them, else nothing.
  String _commit(String text) {
    final result = commitPieces(splitPaste(text), _tags);
    final added = [
      for (final outcome in result.outcomes)
        if (outcome is TagAdded) outcome.value,
    ];
    if (added.isEmpty) {
      _pending = const [];
      _outcomes = const [];
      _announceOutcomes(result.outcomes, const []);
      return '';
    }
    _pending = added;
    _outcomes = result.outcomes;
    _pendingText = added.join(', ');
    final commitId = ++_commitId;
    _isCommitFrameOpen = true;
    widget.onChanged?.call(result.next);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _announceUnsettled(commitId))
      ..ensureVisualUpdate();
    return _pendingText;
  }

  /// Announces the duplicates of a commit the app's list did not settle in the
  /// frame it was made, then leaves only its added pieces to the later list.
  void _announceUnsettled(int commitId) {
    if (!mounted || commitId != _commitId) return;
    _isCommitFrameOpen = false;
    final outcomes = _outcomes;
    _outcomes = [
      for (final outcome in outcomes)
        if (outcome is TagAdded) outcome,
    ];
    _announceOutcomes([
      for (final outcome in outcomes)
        if (outcome is TagDuplicate) outcome,
    ], const []);
  }

  /// Hands the pieces the app's new list leaves out back to the input and
  /// announces the commit once.
  void _settle() {
    final settled = settlePending(_pending, widget.value);
    final outcomes = _outcomes;
    _pending = const [];
    _outcomes = const [];
    if (_typed == _pendingText) _controller.value = _valueOf(settled.text);
    _announceOutcomes(outcomes, settled.accepted);
  }

  /// Announces each of [outcomes] in order: a duplicate, and an added piece
  /// that [accepted] holds.
  void _announceOutcomes(List<TagOutcome> outcomes, List<String> accepted) {
    final labels = builtInLabelsOf(context);
    final added = widget.addedLabel ?? labels.tagAddedLabel;
    final duplicate = widget.duplicateLabel ?? labels.tagDuplicateLabel;
    _announce(
      [
        for (final outcome in outcomes)
          switch (outcome) {
            TagAdded(:final value) when accepted.contains(value) => added(
              value,
            ),
            TagAdded() => null,
            TagDuplicate(:final value) => duplicate(value),
          },
      ].nonNulls.toList(),
    );
  }

  /// Sends one announcement that joins the non-empty [all] in order.
  void _announce(List<String> all) {
    final messages = all.where((message) => message.isNotEmpty).toList();
    if (messages.isEmpty) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        messages.join(', '),
        Directionality.of(context),
      ),
    );
  }

  /// Removes the tag at [index] and clears the selection; the tag's own
  /// button has already announced it.
  void _removeAt(int index) {
    final tags = _tags;
    if (index >= tags.length) return;
    _select(null);
    final next = [...tags]..removeAt(index);
    _sentFrom = [for (var i = 0; i < tags.length; i++) _sentFrom?[i] ?? i]
      ..removeAt(index);
    _sent = next;
    _seen = [...next];
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _clearSent())
      ..ensureVisualUpdate();
    widget.onChanged?.call(next);
  }

  /// Removes the tag a remove button was drawn for, at [drawn] in the list
  /// the field built; nothing when an earlier removal already took it.
  void _removeDrawn(int drawn) {
    final index = _sentFrom?.indexOf(drawn) ?? drawn;
    if (index >= 0) _removeAt(index);
  }

  void _clearSent() {
    _sent = null;
    _sentFrom = null;
  }

  /// Removes the tag at [index], the selected or last one, and announces it
  /// once.
  void _removeByKey(int index) {
    final tags = _tags;
    if (index >= tags.length) {
      _select(null);
      return;
    }
    _announce([builtInLabelsOf(context).removedItemLabel(tags[index])]);
    _removeAt(index);
  }

  /// Backspace removes the selected tag, else the last one, at once.
  void _backspace() {
    if (!_canRemove) return;
    final tags = _tags;
    final index = _selectedIndex ?? tags.length - 1;
    if (index >= 0) _removeByKey(index);
  }

  /// Takes a soft keyboard's deleted sentinel as a Backspace, unless the
  /// key event of the same press already acted.
  void _onSentinelDeleted() {
    if (!_isKeyBackspaceHandled) _backspace();
  }

  void _markKeyBackspaceHandled() {
    _isKeyBackspaceHandled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _isKeyBackspaceHandled = false)
      ..ensureVisualUpdate();
  }

  /// Whether the caret sits before every typed character, and no text is
  /// selected.
  bool get _isCaretAtStart {
    final selection = _controller.selection;
    final start = _controller.text.startsWith(_sentinel) ? _sentinel.length : 0;
    return selection.isValid &&
        selection.isCollapsed &&
        selection.baseOffset <= start;
  }

  /// Runs the field's keys: Tab commits the typed text, Backspace and Delete
  /// remove, the arrows move the selection, Escape clears it; any other key
  /// clears it and types on.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (!_canRemove ||
        event is KeyUpEvent ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final selected = _selectedIndex;
    final isDown = event is KeyDownEvent;
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    final back = isLtr
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final forward = isLtr
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final tagCount = _tags.length;
    if (key == LogicalKeyboardKey.tab && _commitsOnTab(event)) {
      _isTabCommitted = true;
      _commitTyped();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      if (selected == null && (_typed.isNotEmpty || tagCount == 0)) {
        return KeyEventResult.ignored;
      }
      // A repeat of a held key removes no tag, and no text field deletes the
      // sentinel under it, so a fresh press is what removes the last tag.
      if (isDown) {
        _markKeyBackspaceHandled();
        _backspace();
      }
      return KeyEventResult.handled;
    }
    if (selected == null) {
      if (key != back || keyboard.isShiftPressed) return KeyEventResult.ignored;
      if (tagCount == 0 || !_isCaretAtStart) return KeyEventResult.ignored;
      _select(tagCount - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.delete) {
      if (isDown) _removeByKey(selected);
    } else if (key == LogicalKeyboardKey.escape) {
      _select(null);
    } else if (key == back) {
      _select(max(0, selected - 1));
    } else if (key == forward) {
      _select(selected + 1 < tagCount ? selected + 1 : null);
    } else {
      if (!_modifierKeys.contains(key)) _select(null);
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// Whether this Tab press commits the typed text and keeps the caret: the
  /// text holds more than blanks, no input method composes it, and the last
  /// Tab did not already commit with no edit since, so Tab always leaves in
  /// the end. Shift+Tab and a repeat only move focus.
  bool _commitsOnTab(KeyEvent event) =>
      event is KeyDownEvent &&
      !HardwareKeyboard.instance.isShiftPressed &&
      _typed.trim().isNotEmpty &&
      !_isComposing &&
      !_isTabCommitted;

  /// Clears the selection when a pointer places the caret, and keeps the caret
  /// after the sentinel while no text is typed.
  void _onSelectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    handleSelectionChanged(selection, cause);
    if (_controller.text == _sentinel &&
        selection.isCollapsed &&
        selection.baseOffset < _sentinel.length) {
      _controller.selection = _emptyValue.selection;
    }
    if (_pointerCauses.contains(cause)) _select(null);
  }

  /// The hint the text field node reads: the status message the frame shows,
  /// else the helper text.
  String? _hintOf(StratumFieldFrameState state) => switch (state.status) {
    StratumFieldStatus.error => widget.errorText,
    StratumFieldStatus.warning => widget.warningText,
    StratumFieldStatus.success => widget.successText,
    null => widget.helperText,
  };

  bool get _hasLabel => widget.label != null && widget.label != '';

  /// The look state of the frame's status message, else focused, else
  /// hovered, else at rest.
  TagInputLookState _lookState(StratumFieldFrameState state) {
    if (state.isDisabled) return TagInputLookState.disabled;
    return switch (state.status) {
      StratumFieldStatus.error => TagInputLookState.negative,
      StratumFieldStatus.warning => TagInputLookState.warning,
      StratumFieldStatus.success => TagInputLookState.positive,
      null when state.isFocused => TagInputLookState.focused,
      null when state.isHovered => TagInputLookState.hovered,
      null => TagInputLookState.normal,
    };
  }

  /// [child], a part the field draws with no disabled look of its own, at the
  /// look's part opacity while the field is disabled, unless a disabled
  /// component above already fades the whole field, so a part fades once. It
  /// keeps one place in the tree whether or not it fades.
  Widget _fadePart(BuildContext context, TagInputLook look, Widget child) {
    final opacity = StratumDisabled.fadesOf(context) ? 1.0 : look.partOpacity;
    return Opacity(opacity: opacity, child: child);
  }

  Widget _buildBox(
    BuildContext context,
    StratumFieldFrameState state,
    WidgetSize step,
    StratumTextInputMetrics metrics,
    double height,
    ShortcutHint hint,
  ) {
    final look = TagInputLook.resolve(
      context,
      style: widget.style,
      size: step,
      state: _lookState(state),
      isFilled: _isFilled,
    );
    final tagHeight = StratumTagMetrics.of(look.tagSize).height;
    final room = min(height, metrics.height) - tagHeight;
    final inset = min(look.inputPadding.top, max(0.0, room / 2));
    final left = widget.leftItem;
    final right = widget.rightItem;
    final itemMetrics = StratumTextInputMetrics.of(look.itemSize);
    final valuePadding = look.inputPadding.copyWith(
      start: left == null ? metrics.horizontalPadding : 0,
      top: inset,
      bottom: inset,
    );
    // An inside border takes room from the rows: they clip at its inner
    // edge, so the padding they scroll with is what the border leaves of the
    // box's own. An outside border takes none.
    final border = state.borderInset;
    // With no part after the rows, the box's end edge is the border's inner
    // side: the rows stop there, so the bar meets it, and the padding they
    // hold gives up the same width, so no tag moves.
    final endInset = right == null && !_drawsEnd(hint)
        ? min(border, valuePadding.end)
        : 0.0;
    final rowsPadding = valuePadding.copyWith(
      top: max(0.0, inset - border),
      bottom: max(0.0, inset - border),
      end: valuePadding.end - endInset,
    );
    return FieldCursorRegion(
      child: FieldTargetHost(
        child: ContainerLayout(
          style: WidgetStyle(
            backgroundColor: look.fill,
            border: Border.fromBorderSide(
              look.border.copyWith(strokeAlign: state.borderAlign),
            ),
            borderRadius: look.radius,
            minHeight: height,
            animationStyle: state.animationStyle.copyWith(
              curve: Curves.easeInOutSine,
            ),
          ),
          // The parts beside the tags span every row, and their content keeps
          // the place it has in a box of one row: the band of the row's first
          // run, at least the one-row box height.
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: BoxRow(
              fieldName: 'StratumTagInput',
              borderInset: border,
              valueReserve: valuePadding.horizontal + look.minInputWidth,
              bandMinHeight: height,
              children: [
                if (left != null)
                  RowSlot(
                    part: TextInputItem.rowPartOf(left),
                    child: FocusTraversalOrder(
                      order: _leftOrder,
                      child: _selectableUnlessActs(
                        left,
                        TextInputItem.left(
                          left,
                          step: look.itemSize,
                          boxHeight: height,
                          isBanded: true,
                          metrics: itemMetrics,
                        ),
                      ),
                    ),
                  ),
                RowSlot(
                  part: RowPart.value,
                  child: FocusTraversalOrder(
                    order: _inputOrder,
                    child: _selectable(
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            top: border,
                            end: endInset,
                            bottom: border,
                          ),
                          child: TagRows(
                            key: _rowsKey,
                            maxLines: widget.maxLines,
                            controller: _rowsController,
                            isDragEnabled: state.isFocused,
                            padding: rowsPadding,
                            child: _buildRow(
                              context,
                              look,
                              tagHeight,
                              _hintOf(state),
                              state,
                              hint.keyPhrase,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Always present, so a part after it keeps its place in the row
                // and its focus when the end draws or stops drawing.
                RowSlot(
                  part: _drawsEnd(hint) ? RowPart.fixed : RowPart.space,
                  child: _selectable(
                    BandCenter(
                      child: _buildEnd(context, look, itemMetrics, hint),
                    ),
                  ),
                ),
                if (right != null)
                  RowSlot(
                    part: TextInputItem.rowPartOf(right),
                    child: FocusTraversalOrder(
                      order: _rightOrder,
                      child: _selectableUnlessActs(
                        right,
                        TextInputItem.right(
                          right,
                          step: look.itemSize,
                          boxHeight: height,
                          isBanded: true,
                          metrics: itemMetrics,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Whether the keys draw: [hint] has caps, the field holds nothing, and it
  /// has no focus.
  bool _showsKeys(ShortcutHint hint) =>
      hint.capsKeys != null && !_isFilled && !_hasFocus;

  /// Whether the end of the box draws the spinner, the keys, or the mark.
  bool _drawsEnd(ShortcutHint hint) =>
      widget.loading || _showsMark || _showsKeys(hint);

  /// The end of the box, as a text field draws it: the spinner while loading,
  /// then the shortcut keys, then the required mark. The first part keeps one
  /// place in the tree for every state, so the spinner keeps its state through
  /// a keystroke.
  Widget _buildEnd(
    BuildContext context,
    TagInputLook look,
    StratumTextInputMetrics metrics,
    ShortcutHint hint,
  ) {
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.loading)
          _buildSpinner(context, look)
        else
          const SizedBox.shrink(),
        if (_showsKeys(hint)) _buildShortcut(look, hint),
        if (_showsMark) _buildRequiredMark(context, look, metrics),
      ],
    );
  }

  /// The ✱ mark that asks for a value, in the placeholder's color. A screen
  /// reader gets the required state from the text field's node, so the mark
  /// adds no node.
  Widget _buildRequiredMark(
    BuildContext context,
    TagInputLook look,
    StratumTextInputMetrics metrics,
  ) {
    return Padding(
      padding: look.requiredMarkPadding,
      child: ExcludeSemantics(
        child: Text(
          _requiredMark,
          style: metrics.requiredMarkStyle
              .build(context)
              .copyWith(color: look.placeholderStyle.color),
        ),
      ),
    );
  }

  /// The keys as the subtle shortcut group at its smallest step, in the
  /// disabled look while the shortcut or the field is disabled. A screen reader
  /// gets the key names from the field's name, so the group adds no node.
  Widget _buildShortcut(TagInputLook look, ShortcutHint hint) {
    return Padding(
      padding: look.shortcutPadding,
      child: ExcludeSemantics(
        child: StratumDisabled(
          disabled: hint.capsDimmed,
          child: StratumShortcutGroup(
            keys: hint.capsKeys!,
            style: StratumShortcutStyle.subtle,
            size: WidgetSize.small,
          ),
        ),
      ),
    );
  }

  /// The spinner of a loading field, at the box's end. The text
  /// field's node reads the busy words, so the arc adds no node.
  Widget _buildSpinner(BuildContext context, TagInputLook look) {
    return _fadePart(
      context,
      look,
      Padding(
        padding: look.spinnerPadding,
        child: ExcludeSemantics(
          child: StratumSpinnerIndeterminate(customSize: look.spinnerSize),
        ),
      ),
    );
  }

  /// [child] as a part that edits the typed text: a tap focuses the field and
  /// places the caret, and the mouse shows the text cursor.
  Widget _selectable(Widget child) => selectionGestures.buildGestureDetector(
    behavior: HitTestBehavior.translucent,
    child: MouseRegion(cursor: SystemMouseCursors.text, child: child),
  );

  /// The [item] part, selectable unless it runs an action of its own, whose
  /// presses never reach the field.
  Widget _selectableUnlessActs(Object item, Widget child) =>
      TextInputItem.acts(item) ? child : _selectable(child);

  /// The tags in order, then the typed text, wrapped onto rows.
  Widget _buildRow(
    BuildContext context,
    TagInputLook look,
    double tagHeight,
    String? hint,
    StratumFieldFrameState state,
    String? keyPhrase,
  ) {
    return WrapLayout(
      gap: look.tagGap,
      runGap: look.rowGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (index, value) in widget.value.indexed)
          _ClipBelow(
            key: ValueKey((index, value)),
            leastWidth: tagHeight + _minimumRemoveWidth,
            child: CloseReachBox(
              maxReach: 0,
              child: ExcludeFocus(
                child: StratumFocusBorder(
                  state: index == _selectedIndex
                      ? FullWidgetState.focused
                      : FullWidgetState.normal,
                  borderRadius: BorderRadius.circular(
                    StratumTheme.of(context).radius.full,
                  ),
                  child: Semantics(
                    explicitChildNodes: true,
                    child: _fadePart(
                      context,
                      look,
                      StratumTag(
                        label: value,
                        size: look.tagSize,
                        maxLines: 1,
                        removeLabel: _removeLabelOf(value),
                        closeTrimmedTargetWidth: _minimumRemoveWidth,
                        onRemove: _canRemove ? () => _removeDrawn(index) : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        _buildInput(context, look, tagHeight, hint, state, keyPhrase),
      ],
    );
  }

  /// Whether the typing input keeps its least width: while the field holds
  /// focus, or has no tag to stand beside. An unfocused field with tags gives
  /// the room to the tags, as the design draws the cursor input only focused.
  bool _holdsSlot(StratumFieldFrameState state) =>
      state.isFocused || _tags.isEmpty;

  /// The typed text at the end of the last row, as wide as its text and its
  /// placeholder need and no narrower than the look's least width.
  Widget _buildInput(
    BuildContext context,
    TagInputLook look,
    double tagHeight,
    String? hint,
    StratumFieldFrameState state,
    String? keyPhrase,
  ) {
    final placeholder = widget.placeholder;
    final name = _nameEndingWith(keyPhrase);
    final busy = widget.loadingLabel ?? builtInLabelsOf(context).loadingLabel;
    return ConstrainedBox(
      key: _inputKey,
      constraints: BoxConstraints(
        minWidth: _holdsSlot(state) ? look.minInputWidth : 0,
        minHeight: tagHeight,
      ),
      child: IntrinsicWidth(
        child: StackLayout(
          alignment: AlignmentDirectional.centerStart,
          children: [
            if (!_isFilled && placeholder != null)
              ExcludeSemantics(
                child: Text(
                  placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: look.placeholderStyle,
                ),
              ),
            Semantics(
              container: true,
              isRequired: widget.isRequired ? true : null,
              label: widget.loading ? [?name, busy].join('\n') : name,
              hint: hint,
              enabled: !state.isDisabled,
              child: _SingleLineSemantics(
                child: _buildEditableText(context, look),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The name of the remove button of the tag holding [value]: the Developer's
  /// word before the value, else null for the built-in name.
  String? _removeLabelOf(String value) {
    final word = widget.removeLabel;
    return word == null ? null : '$word $value';
  }

  Widget _buildEditableText(BuildContext context, TagInputLook look) {
    final colors = StratumTheme.of(context).color;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKeyEvent,
      child: EditableText(
        key: editableTextKey,
        controller: _controller,
        focusNode: _focusNode,
        style: look.textStyle,
        cursorColor: colors.text.defaults.primary,
        cursorWidth: fieldCaretWidth,
        cursorHeight: fieldCaretHeight(context, look.textStyle.fontSize!),
        backgroundCursorColor: colors.text.defaults.tertiary,
        selectionColor: selectionColorWhenFocused(
          _focusNode,
          colors.border.color.brand.withValues(alpha: 0.3),
        ),
        selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
        contextMenuBuilder: selectTooltipMenuOf(
          custom: widget.contextMenuBuilder,
          actionsBuilder: widget.selectionActionsBuilder,
        ),
        maxLines: null,
        keyboardType: widget.keyboardType ?? TextInputType.text,
        textInputAction: TextInputAction.done,
        inputFormatters: [_formatter],
        onSubmitted: _onSubmitted,
        onEditingComplete: () {},
        autofocus: widget.autofocus,
        readOnly: widget.readOnly,
        clipBehavior: Clip.none,
        rendererIgnoresPointer: true,
        showSelectionHandles: showsSelectionHandles,
        onSelectionChanged: _onSelectionChanged,
      ),
    );
  }
}

/// Lays [child] out at no less than [leastWidth], so a tag has the room its
/// own row needs, and clips what passes the width it is given.
class _ClipBelow extends SingleChildRenderObjectWidget {
  const new({super.key, required this.leastWidth, required super.child});

  final double leastWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderClipBelow(leastWidth);

  @override
  void updateRenderObject(BuildContext context, _RenderClipBelow renderObject) {
    renderObject.leastWidth = leastWidth;
  }
}

class _RenderClipBelow extends RenderProxyBox {
  new(this._leastWidth);

  final _clipLayer = LayerHandle<ClipRectLayer>();
  double _leastWidth;
  bool _isClipped = false;

  set leastWidth(double value) {
    if (_leastWidth == value) return;
    _leastWidth = value;
    markNeedsLayout();
  }

  BoxConstraints _roomed(BoxConstraints constraints) => constraints.copyWith(
    maxWidth: max(constraints.maxWidth, _leastWidth),
    minWidth: min(constraints.minWidth, max(constraints.maxWidth, _leastWidth)),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(_roomed(constraints)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_roomed(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    _isClipped = child.size.width > size.width;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_isClipped) {
      super.paint(context, offset);
      return;
    }
    _clipLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clipLayer.layer,
    );
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }
}

/// Reads its child's text field as one line: the field takes Enter to commit,
/// so no line break enters its value.
class _SingleLineSemantics extends SingleChildRenderObjectWidget {
  const new({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSingleLineSemantics();
}

class _RenderSingleLineSemantics extends RenderProxyBox {
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.childConfigurationsDelegate = (configs) {
      final result = ChildSemanticsConfigurationsResultBuilder();
      for (final child in configs) {
        child.isMultiline = false;
        result.markAsMergeUp(child);
      }
      return result.build();
    };
  }
}

/// The input's controller, which reads the sentinel to a screen reader as
/// nothing.
class _TagTextController extends TextEditingController {
  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) => _read(
    super.buildTextSpan(
      context: context,
      style: style,
      withComposing: withComposing,
    ),
  );

  TextSpan _read(TextSpan span) => TextSpan(
    text: span.text,
    style: span.style,
    semanticsLabel: span.text?.replaceAll(_sentinel, ''),
    children: [
      for (final child in span.children ?? const <InlineSpan>[])
        if (child is TextSpan) _read(child) else child,
    ],
  );
}
