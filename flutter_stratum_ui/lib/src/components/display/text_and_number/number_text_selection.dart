import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip_builders.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Lets a person select the line of a number, [child], and copy it.
///
/// The line joins the selection area around it, or gets one of its own while
/// [isSelectable]. A line selected whole stays so as its text changes.
@internal
class NumberTextSelection extends StatefulWidget {
  const new({super.key, required this.isSelectable, required this.child});

  final bool isSelectable;
  final Widget child;

  @override
  State<NumberTextSelection> createState() => _NumberTextSelectionState();
}

class _NumberTextSelectionState extends State<NumberTextSelection> {
  /// Holds the focus of a selection, which its copy shortcut needs, without
  /// adding a Tab stop.
  final _focusNode = FocusNode(skipTraversal: true);

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasArea = SelectionContainer.maybeOf(context) != null;
    if (!hasArea && !widget.isSelectable) return widget.child;
    final line = _SelectableLine(child: widget.child);
    if (hasArea) return line;
    return SelectionArea(
      focusNode: _focusNode,
      contextMenuBuilder: selectTooltipForSelectableRegion,
      child: line,
    );
  }
}

/// One line as one part of the selection area around it.
class _SelectableLine extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_SelectableLine> createState() => _SelectableLineState();
}

class _SelectableLineState extends State<_SelectableLine> {
  final _selection = StaticSelectionContainerDelegate();

  bool get _isWhole {
    final selected = _selection.getSelectedContent()?.plainText ?? '';
    return selected.isNotEmpty && selected.length == _selection.contentLength;
  }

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
    if (_isWhole) _inNextFrame(_selectWhole);
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  void _selectWhole() {
    if (!mounted || _isWhole || !_selection.value.hasSelection) return;
    _selection.dispatchSelectionEvent(const SelectAllSelectionEvent());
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

  @override
  Widget build(BuildContext context) =>
      SelectionContainer(delegate: _selection, child: widget.child);
}
