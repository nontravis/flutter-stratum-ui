/// @docImport 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/form/common/app_activity.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/select_tooltip_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How far the look layer sits out from the text on each side of a line, in
/// logical px, as Figma draws it; the box reserves that room.
const double _bleedAcross = 8;

/// How far the look layer sits out from the text above and below.
const double _bleedAlong = 1;

/// The least height of the box at rest: 28 px of text row and the room the
/// look layer sits in.
const double _minHeight = 30;

/// A single line of text that reads as plain text and turns into a text field
/// when the user activates it, such as a board name or a record title renamed
/// where it is read.
///
/// The Developer holds the text: the field shows [text], and [onSubmitted]
/// hears the text the user commits, which is the new [text] to show next. A
/// parent that refuses the change keeps showing its own text. A null
/// [onSubmitted] makes the text read only: a tap starts no edit and Tab
/// skips it. While the text is empty the [placeholder] shows in a lighter
/// look.
///
/// A tap, or Enter on the focused text, starts editing in one line. Enter or
/// moving focus away commits the edit, and Esc cancels it and restores the
/// text from before. A commit that leaves the text empty, or changes
/// nothing, reports nothing and keeps the text from before. Until editing
/// starts the field builds no text controller or editor, so a long list of
/// names costs almost nothing.
///
/// The fill, border, and ring sit 8 px out from each side of the text and 1 px
/// above and below, inside the box, so the text sits 8 px in from the box
/// edge and nothing the field paints falls outside its box. Offset the field
/// to line the text up with its neighbours.
///
/// The field draws no label or helper text; [semanticLabel] names it for a
/// screen reader. A status message shows in the field frame's status row
/// under the text.
///
/// ## Use when
///
/// - One visible value, such as a record title or a board name, can be
///   renamed where it is read
///
/// ## Don't use when
///
/// - The value is one field among others in a form: use a text input
/// - The value needs several lines to edit: use [StratumTextArea]
/// - The edit needs explicit save and cancel buttons
///
/// ## Accessibility
///
/// - A screen reader reads the [semanticLabel], the text, and a hint that
///   the text can be edited; give a label that names what the text edits,
///   such as "Board name"
/// - Tab reaches the text and Enter starts editing; the focus ring shows on
///   any focus, from a click or from Tab, and a disabled value or one in a
///   feedback state draws it only while focused
/// - Esc cancels the edit and stops at the field, so an enclosing dialog or
///   sheet stays open
/// - The box is 30 px tall at rest, which meets 24 x 24 px but not the 44 and
///   48 px mobile minimum; Tab with Enter starts the same edit
/// - The box grows with the text scale and the text wraps, so nothing clips
/// - Ring, fill, and status color changes jump when motion is reduced
class StratumInlineEditableText extends StratumStatefulWidget {
  const new({
    super.key,
    required this.text,
    this.placeholder,
    required this.semanticLabel,
    this.errorText,
    this.warningText,
    this.successText,
    this.selectionActionsBuilder,
    this.contextMenuBuilder,
    this.style = StratumFieldStyle.outline,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onSubmitted,
  }) : assert(semanticLabel != '', 'semanticLabel must not be empty.');

  /// The text shown; a text the user commits becomes it only when the parent
  /// passes it back.
  final String text;

  /// Called with the text the user commits when it is not empty and differs
  /// from [text]; null makes the text read only.
  final ValueChanged<String>? onSubmitted;

  /// A description of the expected text, such as "Team name", shown while
  /// [text] is empty.
  final String? placeholder;

  /// The name a screen reader reads for the text, such as "Board name".
  final String semanticLabel;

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

  /// How the look layer is filled and bordered.
  final StratumFieldStyle style;

  @override
  State<StratumInlineEditableText> createState() =>
      _StratumInlineEditableTextState();
}

/// Runs [onInvoke] unless [controller] holds composing text, when the key
/// goes to the input method instead.
class _ActionUnlessComposing<I extends Intent> extends Action<I> {
  new({required this.controller, required this.onInvoke});

  final TextEditingController controller;
  final VoidCallback onInvoke;

  @override
  bool isEnabled(I intent) => !controller.value.composing.isValid;

  @override
  Object? invoke(I intent) {
    onInvoke();
    return null;
  }
}

/// The intent of Enter while editing.
class _CommitIntent extends Intent {
  const new();
}

/// Gives [child] the width of its text when the parent sets no width limit, so
/// a single-line editor never asks for an infinite width.
class _FitWidth extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.hasBoundedWidth ? child : IntrinsicWidth(child: child),
  );
}

class _StratumInlineEditableTextState extends State<StratumInlineEditableText>
    with TouchSelectionHandles<StratumInlineEditableText> {
  /// Made when editing first starts and kept until dispose.
  TextEditingController? _controller;
  FocusNode? _focusNode;

  bool _isEditing = false;

  /// Whether the editor has held focus since it mounted, so a focus change
  /// before it first takes focus is no loss.
  bool _hasHadFocus = false;

  /// Whether the next view takes focus when it mounts, after a commit or a
  /// cancel by key.
  bool _refocusView = false;

  /// The view's focus, which its node reports to a screen reader.
  final FocusNode _viewNode = FocusNode(
    debugLabel: 'StratumInlineEditableText view',
  );

  bool get _isReadOnly => widget.onSubmitted == null;

  @override
  TextEditingController get selectionController => _controller!;

  @override
  bool get isSelectionReadOnly => _isReadOnly;

  @override
  bool get isSelectionDisabled =>
      widget.disabled || StratumDisabledScope.of(context);

  @override
  void initState() {
    super.initState();
    _viewNode.addListener(_handleViewFocusChange);
  }

  @override
  void didUpdateWidget(StratumInlineEditableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isReadOnly && _isEditing) {
      hideSelectionHandles();
      _isEditing = false;
    }
  }

  @override
  void dispose() {
    _viewNode
      ..removeListener(_handleViewFocusChange)
      ..dispose();
    _focusNode?.removeListener(_handleFocusChange);
    _focusNode?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frame = StratumFieldFrame(
      errorText: widget.errorText,
      warningText: widget.warningText,
      successText: widget.successText,
      style: widget.style,
      drawsFocusRing: false,
      builder: _buildBox,
    );
    final width = widget.customWidth;
    return width == null ? frame : SizedBox(width: width, child: frame);
  }

  void _startEditing() {
    final text = widget.text;
    (_controller ??= TextEditingController()).value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focusNode ??= FocusNode(debugLabel: 'StratumInlineEditableText')
      ..addListener(_handleFocusChange);
    setState(() {
      hideSelectionHandles();
      _isEditing = true;
      _hasHadFocus = false;
      _refocusView = false;
    });
    // A request, not autofocus: autofocus yields while another field holds
    // the focus, which left a tapped field editing with no focus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isEditing) _focusNode?.requestFocus();
    });
  }

  void _handleViewFocusChange() {
    if (mounted) setState(() {});
  }

  void _handleFocusChange() {
    final node = _focusNode;
    if (node == null || !_isEditing) return;
    if (node.hasFocus) {
      _hasHadFocus = true;
    } else if (_hasHadFocus && !isAppInactive) {
      _finish(isCommit: true, refocusView: false);
    }
  }

  /// Ends the edit; a commit reports the draft when it is not empty and
  /// differs from the text shown. A second call while not editing does
  /// nothing, so Enter and the keyboard's done action never report twice.
  void _finish({required bool isCommit, required bool refocusView}) {
    if (!_isEditing) return;
    final draft = _controller!.text;
    setState(() {
      hideSelectionHandles();
      _isEditing = false;
      _refocusView = refocusView;
    });
    if (isCommit && draft.trim().isNotEmpty && draft != widget.text) {
      widget.onSubmitted?.call(draft);
    }
  }

  Widget _buildBox(BuildContext context, StratumFieldFrameState state) {
    final theme = StratumTheme.of(context);
    final radius = BorderRadius.circular(theme.radius.sm);
    final hasStatus = state.status != null;
    Widget cell(Widget child) => ContainerLayout(
      style: WidgetStyle(
        // A transparent fill makes the whole cell take a pointer, so a click
        // on its padding counts as a click inside the field.
        backgroundColor: Colors.transparent,
        minHeight: widget.customHeight ?? _minHeight,
        minWidth: widget.customHeight ?? _minHeight,
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: _bleedAcross,
          vertical: theme.space.xs5 + _bleedAlong,
        ),
        alignment: AlignmentDirectional.centerStart,
      ),
      child: child,
    );
    return FieldCursorRegion(
      child: StackLayout(
        children: [
          PositionedDirectional(
            start: 0,
            end: 0,
            top: 0,
            bottom: 0,
            child: IgnorePointer(
              child: StratumFocusBorder(
                state: state.isFocused
                    ? FullWidgetState.focused
                    : state.isDisabled || hasStatus
                    ? FullWidgetState.normal
                    : state.ringState,
                borderRadius: radius,
                customStyle: state.ringStyle,
                child: ContainerLayout(style: _lookStyle(theme, state, radius)),
              ),
            ),
          ),
          if (_isEditing)
            _buildEditor(context, cell)
          else
            _buildView(context, cell),
        ],
      ),
    );
  }

  /// The fill and border behind the text: the status colors, the shaded fill
  /// on hover, editing, and status, and the active border while editing.
  WidgetStyle _lookStyle(
    StratumTheme theme,
    StratumFieldFrameState state,
    BorderRadius radius,
  ) {
    final colors = theme.color;
    final status = state.status;
    final isShaded = widget.style == StratumFieldStyle.shaded;
    // The focused view takes the ring alone, so only the open editor reads as
    // the focused look of the fill and the border.
    final isOpen = _isEditing && state.isFocused;
    const none = Colors.transparent;
    final fill = state.isDisabled
        ? none
        : isShaded
        ? (state.isHovered || isOpen || status != null
              ? colors.background.control.inputShaded
              : none)
        : switch (status) {
            StratumFieldStatus.error => colors.background.subtle.negative,
            StratumFieldStatus.warning => colors.background.subtle.warning,
            StratumFieldStatus.success => colors.background.subtle.positive,
            null => none,
          };
    final border = state.isDisabled
        ? none
        : switch (status) {
            StratumFieldStatus.error => colors.border.color.negative,
            StratumFieldStatus.warning => colors.border.color.warning,
            StratumFieldStatus.success => colors.border.color.positive,
            null when isOpen => colors.border.defaults.active,
            null when state.isHovered && !isShaded =>
              colors.border.defaults.normal,
            null => none,
          };
    return WidgetStyle(
      backgroundColor: fill,
      border: Border.all(color: border, width: theme.border.md),
      borderRadius: radius,
      animationStyle: state.animationStyle,
    );
  }

  Widget _buildView(BuildContext context, Widget Function(Widget) cell) {
    final isEmpty = widget.text.isEmpty;
    final placeholder = widget.placeholder;
    final isDisabled = StratumDisabledScope.of(context);
    final shown = isEmpty ? (placeholder ?? '') : widget.text;
    final base = StratumTextStyle.paragraph.s14;
    final text = ExcludeSemantics(
      child: Text(
        shown,
        style: (isEmpty ? base.colorSecondary : base).build(context),
      ),
    );
    // No surface node (excludeFromSemantics): the caller's properties are the
    // field's one node, so the frame's status hint and enabled state join it.
    return StratumInkWell(
      onTap: _isReadOnly || isDisabled ? null : _startEditing,
      autofocus: _refocusView,
      focusNode: _viewNode,
      focusType: FocusType.invisible,
      disabledPressAnimation: true,
      tapTargetSize: TapTargetSize.shrinkWrap,
      mouseCursor: SystemMouseCursors.text,
      enableFeedback: false,
      excludeFromSemantics: true,
      semantics: SemanticsProperties(
        textField: true,
        readOnly: _isReadOnly,
        focused: _isReadOnly ? null : _viewNode.hasFocus,
        label: widget.semanticLabel,
        value: widget.text,
        hint: _isReadOnly ? null : builtInLabelsOf(context).editHint,
        onTap: _isReadOnly ? null : _startEditing,
        onFocus: _isReadOnly || StratumDisabledScope.of(context)
            ? null
            : _viewNode.requestFocus,
      ),
      child: cell(
        isEmpty && placeholder != null
            ? Semantics(hint: placeholder, child: text)
            : text,
      ),
    );
  }

  Widget _buildEditor(BuildContext context, Widget Function(Widget) cell) {
    final controller = _controller!;
    final focusNode = _focusNode!;
    final colors = StratumTheme.of(context).color;
    final style = StratumTextStyle.paragraph.s14;
    final placeholder = widget.placeholder;
    final editor = Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): _CommitIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter): _CommitIntent(),
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: {
          _CommitIntent: _ActionUnlessComposing<_CommitIntent>(
            controller: controller,
            onInvoke: () => _finish(isCommit: true, refocusView: true),
          ),
          DismissIntent: _ActionUnlessComposing<DismissIntent>(
            controller: controller,
            onInvoke: () => _finish(isCommit: false, refocusView: true),
          ),
        },
        child: TextFieldTapRegion(
          child: selectionGestures.buildGestureDetector(
            behavior: HitTestBehavior.translucent,
            child: MouseRegion(
              cursor: SystemMouseCursors.text,
              child: cell(
                Semantics(
                  label: widget.semanticLabel,
                  child: _FitWidth(
                    child: StackLayout(
                      children: [
                        EditableText(
                          key: editableTextKey,
                          controller: controller,
                          focusNode: focusNode,
                          style: style.build(context),
                          cursorColor: colors.text.defaults.primary,
                          backgroundCursorColor: colors.text.defaults.tertiary,
                          selectionColor: selectionColorWhenFocused(
                            focusNode,
                            colors.border.color.brand.withValues(alpha: 0.3),
                          ),
                          selectionControls: textSelectionHandlesOf(
                            Theme.of(context).platform,
                          ),
                          contextMenuBuilder: selectTooltipMenuOf(
                            custom: widget.contextMenuBuilder,
                            actionsBuilder: widget.selectionActionsBuilder,
                          ),
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.done,
                          maxLines: 1,
                          rendererIgnoresPointer: true,
                          showSelectionHandles: showsSelectionHandles,
                          onSelectionChanged: handleSelectionChanged,
                          onEditingComplete: () =>
                              _finish(isCommit: true, refocusView: true),
                        ),
                        if (placeholder != null)
                          _buildPlaceholder(context, controller, placeholder),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return SelectTooltipEditorScope(
      editableTextKey: editableTextKey,
      child: editor,
    );
  }

  Widget _buildPlaceholder(
    BuildContext context,
    TextEditingController controller,
    String placeholder,
  ) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (value.text.isNotEmpty) return const SizedBox.shrink();
        return IgnorePointer(
          child: ExcludeSemantics(
            child: Text(
              placeholder,
              style: StratumTextStyle.paragraph.s14.colorSecondary.build(
                context,
              ),
            ),
          ),
        );
      },
    );
  }
}
