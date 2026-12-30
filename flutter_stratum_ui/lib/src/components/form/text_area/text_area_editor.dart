import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_area/stratum_text_area_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/text_selection_color.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_bar_layer.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_caret.dart';
import 'package:flutter_stratum_ui/src/components/form/common/select_tooltip_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The editing part of a multi-line text field, with no box of its own: the
/// text, its placeholder, the Stratum scrollbar, and the gestures that select.
///
/// Internal to the form: `StratumTextArea` wraps it in a field frame, and the
/// chat message input places it inside its own box. It is no public widget and
/// no barrel exports it.
class StratumTextAreaEditor extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.textStyle,
    this.placeholder,
    this.semanticLabel,
    this.minLines,
    this.maxLines,
    this.expands = false,
    this.readOnly = false,
    this.textPadding,
    this.contentAlignment = AlignmentDirectional.topStart,
    this.cursorWidth = fieldCaretWidth,
    this.cursorHeight,
    this.scrollbarHeight,
    this.corner,
    this.selectionActionsBuilder,
    this.contextMenuBuilder,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// The size and family of the text and of the placeholder.
  final StratumTextStyle textStyle;

  /// The description shown while the text is empty.
  final String? placeholder;

  /// The name a screen reader reads for the editor; null adds none.
  final String? semanticLabel;

  /// How many lines tall the editor starts when it grows with its text.
  final int? minLines;

  /// How many lines tall the editor grows before its text scrolls inside.
  final int? maxLines;

  /// Whether the editor fills the height its parent gives instead of growing.
  final bool expands;

  /// Whether the text is fixed: no edit and no caret.
  final bool readOnly;

  /// The space between the editor's edge and the text and placeholder, grown
  /// where a macOS or Windows scrollbar needs more; null takes the text area's
  /// own metrics.
  final EdgeInsetsDirectional? textPadding;

  /// Where the text sits when the editor is taller than its text.
  final AlignmentGeometry contentAlignment;

  /// The width of the caret.
  final double cursorWidth;

  /// The height of the caret; null takes the height of the text line.
  final double? cursorHeight;

  /// The height of the scrollbar's track; null takes the viewport's.
  final double? scrollbarHeight;

  /// A widget drawn over the editor, such as a resize corner.
  final Widget? corner;

  /// Rewrites the actions of the select tooltip after the app-wide callback;
  /// null opens them as they are.
  final SelectTooltipActionsBuilder? selectionActionsBuilder;

  /// Builds the whole toolbar over a selection; null opens the select
  /// tooltip.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Called with the whole text each time the user changes it.
  final ValueChanged<String>? onChanged;

  @override
  State<StratumTextAreaEditor> createState() => _StratumTextAreaEditorState();
}

/// The share of the text line the design draws the text area's caret above
/// the middle of the line: 2 of its 24 points, which puts the 18 point
/// caret's top 9 points below the box top. A proportion, so it grows with the
/// text scale; every platform centers a set-height caret the same way, so
/// one offset serves them all.
const double _caretLiftOfLine = -1 / 12;

class _StratumTextAreaEditorState extends State<StratumTextAreaEditor>
    with TouchSelectionHandles<StratumTextAreaEditor> {
  static const StratumTextAreaMetrics _metrics =
      StratumTextAreaMetrics.standard;

  final _scroll = ScrollController();

  @override
  TextEditingController get selectionController => widget.controller;

  @override
  bool get isSelectionReadOnly => widget.readOnly;

  /// Reads the scope the owning component builds from its own `disabled`
  /// prop and every disabled ancestor.
  @override
  bool get isSelectionDisabled => StratumDisabledScope.of(context);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The app-wide look decides the room, disabled or not, so turning the
    // field off never moves its text.
    final textPadding = clearOfScrollbar(
      context,
      widget.textPadding ??
          EdgeInsetsDirectional.symmetric(
            horizontal: _metrics.horizontalPadding,
            vertical: _metrics.verticalPadding,
          ),
      // An editable text of one line scrolls sideways.
      axis: widget.maxLines == 1 ? Axis.horizontal : Axis.vertical,
    );
    return SelectTooltipEditorScope(
      editableTextKey: editableTextKey,
      // A mouse press outside the editor's tap region drops its focus, so the
      // region holds the bar and the corner too.
      child: TextFieldTapRegion(
        child: StackLayout(
          alignment: widget.contentAlignment,
          fit: widget.expands ? StackFit.expand : StackFit.loose,
          children: [
            // The one layer of selection gestures sits behind the bar, so a
            // press on the bar leaves the caret.
            Positioned.fill(child: _selectable(const SizedBox.expand())),
            FieldBarLayer(
              child: StratumScrollbar(
                controller: _scroll,
                customHeight: widget.scrollbarHeight,
                // A disabled area takes no pointer input, so no bar part may
                // show.
                customStyle: isSelectionDisabled
                    ? disabledScrollbarStyle
                    : null,
                child: FieldBarContent(
                  // The text paints unclipped inside the padding and this clip
                  // cuts it at the editor's own edge, so the padding scrolls
                  // away with the text instead of leaving a fixed band.
                  child: ClipRect(
                    child: Padding(
                      padding: textPadding,
                      child: _buildEditor(context),
                    ),
                  ),
                ),
              ),
            ),
            _buildPlaceholder(context, textPadding),
            ?widget.corner,
          ],
        ),
      ),
    );
  }

  /// [child] as a part that edits the value: a tap focuses the field and
  /// places the caret, a long press or a right click selects, and the mouse
  /// shows the text cursor.
  Widget _selectable(Widget child) => selectionGestures.buildGestureDetector(
    behavior: HitTestBehavior.translucent,
    child: MouseRegion(cursor: SystemMouseCursors.text, child: child),
  );

  /// The height of one line of the text at the current text scale.
  double _lineHeightOf(BuildContext context) {
    final style = widget.textStyle.build(context);
    final size = style.fontSize!;
    return MediaQuery.textScalerOf(context).scale(size) * (style.height ?? 1);
  }

  Widget _buildEditor(BuildContext context) {
    final colors = StratumTheme.of(context).color;
    final editor = EditableText(
      key: editableTextKey,
      controller: widget.controller,
      focusNode: widget.focusNode,
      scrollController: _scroll,
      clipBehavior: Clip.none,
      // EditableText draws the ambient scrollbar on a multiline field whatever
      // an ancestor chose; the one Stratum bar above is the only one.
      scrollBehavior: ScrollConfiguration.of(context)
          .copyWith(scrollbars: false, overscroll: false),
      style: widget.textStyle.build(context),
      cursorColor: colors.text.defaults.primary,
      cursorWidth: widget.cursorWidth,
      cursorHeight: widget.cursorHeight,
      cursorOffset: widget.cursorHeight == null
          ? Offset.zero
          : Offset(0, _caretLiftOfLine * _lineHeightOf(context)),
      backgroundCursorColor: colors.text.defaults.tertiary,
      selectionColor: selectionColorWhenFocused(
        widget.focusNode,
        textSelectionColorOf(colors),
      ),
      selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
      contextMenuBuilder: selectTooltipMenuOf(
        custom: widget.contextMenuBuilder,
        actionsBuilder: widget.selectionActionsBuilder,
      ),
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      readOnly: widget.readOnly,
      showCursor: !widget.readOnly,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      expands: widget.expands,
      rendererIgnoresPointer: true,
      showSelectionHandles: showsSelectionHandles,
      onSelectionChanged: handleSelectionChanged,
      onChanged: widget.onChanged,
    );
    final name = widget.semanticLabel;
    return name == null ? editor : Semantics(label: name, child: editor);
  }

  Widget _buildPlaceholder(
    BuildContext context,
    EdgeInsetsGeometry textPadding,
  ) {
    final placeholder = widget.placeholder;
    if (placeholder == null) return const SizedBox.shrink();
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) {
        if (value.text.isNotEmpty) return const SizedBox.shrink();
        return IgnorePointer(
          child: Semantics(
            hint: placeholder,
            excludeSemantics: true,
            child: Padding(
              padding: textPadding,
              child: Text(
                placeholder,
                style: widget.textStyle.colorSecondary.build(context),
              ),
            ),
          ),
        );
      },
    );
  }
}
