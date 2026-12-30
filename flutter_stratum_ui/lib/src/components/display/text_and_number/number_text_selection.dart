import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/text_selection_color.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_format.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip_builders.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Lets a person select the line of a number, [child], and copy it.
///
/// The line joins the selection area around it, or gets one of its own while
/// [isSelectable]. A line selected whole stays so as its text changes.
@internal
class NumberTextSelection extends StatefulWidget {
  const new({
    super.key,
    required this.isSelectable,
    required this.markCount,
    required this.child,
  });

  final bool isSelectable;

  /// How many marks that are not seen, [numberTextLeftToRightMark], the text
  /// of [child] holds.
  final int markCount;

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
    if (hasArea) {
      return _SelectableLine(markCount: widget.markCount, child: widget.child);
    }
    return SelectionArea(
      focusNode: _focusNode,
      contextMenuBuilder: selectTooltipForSelectableRegion,
      child: DefaultSelectionStyle.merge(
        selectionColor: textSelectionColorOf(StratumTheme.of(context).color),
        child: _SelectableLine(
          isOneWord: true,
          markCount: widget.markCount,
          child: widget.child,
        ),
      ),
    );
  }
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

/// Selects a line and copies the text a person sees in it.
class _LineSelection extends StaticSelectionContainerDelegate {
  /// How many marks the line holds; they are not seen, so a selection that
  /// leaves one out is still whole.
  int markCount = 0;

  bool get isWhole {
    final selected = getSelectedContent()?.plainText ?? '';
    return selected.isNotEmpty && selected.length == contentLength - markCount;
  }

  /// Leaves out the marks that keep right-to-left parts in place on screen.
  @override
  SelectedContent? getSelectedContent() {
    final selected = super.getSelectedContent();
    if (selected == null) return null;
    return SelectedContent(
      plainText: selected.plainText.replaceAll(numberTextLeftToRightMark, ''),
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
