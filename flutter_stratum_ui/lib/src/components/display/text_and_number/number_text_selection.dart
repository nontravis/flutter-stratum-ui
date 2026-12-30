import 'dart:async';

import 'package:flutter/gestures.dart'
    show LongPressGestureRecognizer, PointerDeviceKind, PointerDownEvent;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_stratum_ui/src/components/common/utility/press_gate.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/text_selection_color.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_format.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip_builders.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Every device but a mouse, which selects by a drag and by clicks.
const Set<PointerDeviceKind> _longPressDevices = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
};

/// Lets a person select the line of a number, [child], and copy it.
///
/// The line joins the selection area around it, or gets one of its own while
/// [isSelectable], but never inside a surface that takes every press, nor where
/// the app lays no overlay or no Material localizations for its toolbar. In one
/// that takes a touch long press alone, a mouse still selects. A line selected
/// whole stays so as its text changes.
@internal
class NumberTextSelection extends StatefulWidget {
  const new({
    super.key,
    this.isSelectable = false,
    this.selectsOnLongPress = true,
    required this.text,
    required this.child,
  });

  final bool isSelectable;

  /// Whether a touch long press selects the line in an area of its own.
  final bool selectsOnLongPress;

  /// What [child] draws, its [numberTextMarks] included.
  final String text;

  final Widget child;

  @override
  State<NumberTextSelection> createState() => _NumberTextSelectionState();
}

class _NumberTextSelectionState extends State<NumberTextSelection> {
  /// Whether the line has an area of its own. It comes with the mouse or with a
  /// long press, as one per number would more than double the cost of a list.
  bool _hasOwnArea = false;

  final _area = GlobalKey<SelectionAreaState>();

  /// Holds the focus of a selection, which its copy shortcut needs, without
  /// adding a Tab stop.
  late final _focusNode = FocusNode(skipTraversal: true);

  /// Whether the last change of the selection left some text selected.
  bool _hasSelection = false;

  /// Hears a touch from the first one on.
  LongPressGestureRecognizer? _longPress;

  /// Whether the app lays what the area draws its handles and toolbar with.
  bool _hasRoomForToolbar = false;

  /// The presses that belong to what lies around the line.
  PressTake _taken = PressTake.none;

  bool get _selectsOnLongPress =>
      widget.selectsOnLongPress && _taken == PressTake.none;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _taken = PressSurface.takenAround(context);
    _hasRoomForToolbar =
        Overlay.maybeOf(context) != null &&
        Localizations.of<MaterialLocalizations>(
              context,
              MaterialLocalizations,
            ) !=
            null;
  }

  void _onPointerDown(PointerDownEvent event) {
    (_longPress ??= LongPressGestureRecognizer(
      debugOwner: this,
      supportedDevices: _longPressDevices,
    )..onLongPress = _selectByLongPress).addPointer(event);
  }

  void _addOwnArea() {
    if (!_hasOwnArea) setState(() => _hasOwnArea = true);
  }

  /// Leaves a touch to what lies around the line until there is a selection
  /// for it to change: the area would take a tap, and on Android a sideways
  /// drag, from a scroll view or a page.
  bool _isShut(PointerDownEvent press) =>
      press.kind != PointerDeviceKind.mouse &&
      !(_selectsOnLongPress && _hasSelection && _focusNode.hasFocus);

  void _selectByLongPress() {
    unawaited(HapticFeedback.selectionClick());
    if (_hasOwnArea) return _selectAll();
    _addOwnArea();
    // The area takes in the line in a microtask at the end of that frame.
    _inNextFrame(() => scheduleMicrotask(_selectAll));
  }

  void _selectAll() {
    final region = _area.currentState?.selectableRegion;
    if (region == null) return;
    _focusNode.requestFocus();
    // The cause that also shows the handles and the toolbar.
    region.selectAll(SelectionChangedCause.toolbar);
  }

  @override
  void dispose() {
    _longPress?.dispose();
    if (_hasOwnArea) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (SelectionContainer.maybeOf(context) != null) return _selectable();
    if (!widget.isSelectable ||
        !_hasRoomForToolbar ||
        _taken == PressTake.every) {
      return widget.child;
    }
    return Listener(
      onPointerDown: _selectsOnLongPress ? _onPointerDown : null,
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        onEnter: (_) => _addOwnArea(),
        child: _hasOwnArea ? _ownArea(context) : widget.child,
      ),
    );
  }

  Widget _selectable({bool isOneWord = false}) => _SelectableLine(
    isOneWord: isOneWord,
    markCount: numberTextMarks.allMatches(widget.text).length,
    child: widget.child,
  );

  Widget _ownArea(BuildContext context) => PressGate(
    isShut: _isShut,
    child: SelectionArea(
      key: _area,
      focusNode: _focusNode,
      contextMenuBuilder: selectTooltipForSelectableRegion,
      onSelectionChanged: (selected) =>
          _hasSelection = selected?.plainText.isNotEmpty ?? false,
      child: DefaultSelectionStyle.merge(
        selectionColor: textSelectionColorOf(StratumTheme.of(context).color),
        child: _selectable(isOneWord: true),
      ),
    ),
  );
}

/// Runs [action] at the end of the frame after this one, once the texts that
/// this frame changed have joined the selection.
void _inNextFrame(VoidCallback action) {
  final scheduler = SchedulerBinding.instance;
  scheduler.addPostFrameCallback((_) {
    scheduler
      ..addPostFrameCallback((_) => action())
      ..scheduleFrame();
  });
}

/// One line as one part of the selection area around it.
class _SelectableLine extends StatefulWidget {
  const new({
    this.isOneWord = false,
    required this.markCount,
    required this.child,
  });

  /// Whether a press that selects a word or a paragraph selects the whole line.
  final bool isOneWord;

  final int markCount;
  final Widget child;

  @override
  State<_SelectableLine> createState() => _SelectableLineState();
}

class _SelectableLineState extends State<_SelectableLine> {
  late final _LineSelection _selection =
      (widget.isOneWord ? _OneWordSelection() : _LineSelection())
        ..markCount = widget.markCount;

  @override
  void initState() {
    super.initState();
    // The area hears of a text inside a part of it one frame late.
    _inNextFrame(() {});
  }

  /// A selection finds a new text by where its ends were on screen, which
  /// would cut a number that grew wider.
  @override
  void didUpdateWidget(_SelectableLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selection.isWhole) _inNextFrame(_selectWhole);
    _selection.markCount = widget.markCount;
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  void _selectWhole() {
    if (!mounted || _selection.isWhole) return;
    if (!_selection.value.hasSelection) return;
    _selection.dispatchSelectionEvent(const SelectAllSelectionEvent());
  }

  @override
  Widget build(BuildContext context) =>
      SelectionContainer(delegate: _selection, child: widget.child);
}

/// Selects a line and copies the text a person sees in it.
class _LineSelection extends StaticSelectionContainerDelegate {
  /// How many marks the line holds; they are not seen, so a selection that
  /// leaves one out is still whole.
  int markCount = 0;

  bool get isWhole {
    final selected = getSelectedContent()?.plainText ?? '';
    return selected.isNotEmpty && selected.length == contentLength - markCount;
  }

  /// Leaves out the marks, which a person does not see.
  @override
  SelectedContent? getSelectedContent() {
    final selected = super.getSelectedContent();
    if (selected == null) return null;
    return SelectedContent(
      plainText: selected.plainText.replaceAll(numberTextMarks, ''),
    );
  }
}

/// Selects a line as if it were one word, so a copy never drops its sign or its
/// unit; only a drag by character selects a part.
class _OneWordSelection extends _LineSelection {
  SelectionResult _selectWhole() {
    handleSelectAll(const SelectAllSelectionEvent());
    return SelectionResult.end;
  }

  @override
  SelectionResult handleSelectWord(SelectWordSelectionEvent event) =>
      _selectWhole();

  @override
  SelectionResult handleSelectParagraph(SelectParagraphSelectionEvent event) =>
      _selectWhole();

  @override
  SelectionResult handleSelectionEdgeUpdate(SelectionEdgeUpdateEvent event) =>
      event.granularity == TextGranularity.character
      ? super.handleSelectionEdgeUpdate(event)
      : _selectWhole();
}
