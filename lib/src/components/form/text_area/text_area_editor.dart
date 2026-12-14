import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_area/stratum_text_area_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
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
    this.scrollbarHeight,
    this.corner,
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

  /// The space between the editor's edge and the text and placeholder; null
  /// takes the text area's own metrics.
  final EdgeInsetsGeometry? textPadding;

  /// The height of the scrollbar's track; null takes the viewport's.
  final double? scrollbarHeight;

  /// A widget drawn over the editor, such as a resize corner.
  final Widget? corner;

  /// Called with the whole text each time the user changes it.
  final ValueChanged<String>? onChanged;

  @override
  State<StratumTextAreaEditor> createState() => _StratumTextAreaEditorState();
}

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
    final textPadding =
        widget.textPadding ??
        EdgeInsetsDirectional.symmetric(
          horizontal: _metrics.horizontalPadding,
          vertical: _metrics.verticalPadding,
        );
    return selectionGestures.buildGestureDetector(
      behavior: HitTestBehavior.translucent,
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        child: StackLayout(
          fit: widget.expands ? StackFit.expand : StackFit.loose,
          children: [
            StratumScrollbar(
              controller: _scroll,
              customHeight: widget.scrollbarHeight,
              // The text paints unclipped inside the padding and this clip
              // cuts it at the editor's own edge, so the padding scrolls away
              // with the text instead of leaving a fixed band.
              child: ClipRect(
                child: Padding(
                  padding: textPadding,
                  child: _buildEditor(context),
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
      backgroundCursorColor: colors.text.defaults.tertiary,
      selectionColor: colors.border.color.brand.withValues(alpha: 0.3),
      selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
      contextMenuBuilder: (context, editableTextState) =>
          AdaptiveTextSelectionToolbar.editableText(
            editableTextState: editableTextState,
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

  /// The placeholder's ink: secondary, and primary under high contrast, where
  /// the secondary ink falls short of the text-contrast threshold.
  StratumTextStyle _placeholderStyle(BuildContext context) =>
      StratumThemeApplication.isHighContrast(context)
      ? widget.textStyle.colorPrimary
      : widget.textStyle.colorSecondary;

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
                style: _placeholderStyle(context).build(context),
              ),
            ),
          ),
        );
      },
    );
  }
}
