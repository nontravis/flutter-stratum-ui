import 'dart:math';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart'
    show RenderProxyBox, SemanticsConfiguration;
import 'package:flutter/semantics.dart'
    show ChildSemanticsConfigurationsResultBuilder;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/text_selection_color.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/box_row.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_bar_layer.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_caret.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart';
import 'package:flutter_stratum_ui/src/components/form/common/select_tooltip_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A single-line field for one free-form value, such as a name, an email, a
/// URL, or a search query.
///
/// The field fills the width of its parent unless `customWidth` sets one, and
/// `size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
/// box height, at least 24 px, and picks the largest step that fits it for the
/// parts inside.
/// The box sits in a [StratumFieldFrame], which draws the [label], the focus
/// ring, and one status message or the [helperText]. Enter sends the value to
/// [onSubmitted] and never adds a line.
///
/// The border paints 1 px outside the box, except a shaded box at rest or
/// disabled, so give a clipping parent, such as a list row or a table cell,
/// 1 px of room on each side.
///
/// ## Use when
///
/// - The answer is one open-ended line that needs no structure
///
/// ## Don't use when
///
/// - The value holds line breaks: use a text area
/// - The value is picked from a list or is a number with a range
///
/// ## Accessibility
///
/// - A screen reader reads a text field with its [label], its value, and the
///   status message or helper text as its hint; while its [shortcut] shows
///   the caps, the key names end the label after a comma
/// - Tab reaches the field and shows the focus ring; Enter submits
class StratumTextInput extends StratumStatefulWidget {
  const new({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.label,
    this.helperText,
    this.errorText,
    this.warningText,
    this.successText,
    this.isRequired = false,
    this.isClearable = false,
    this.leftItem,
    this.rightItem,
    this.shortcut,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.maxLines = 1,
    this.autofillHints,
    this.inputFormatters,
    this.autofocus = false,
    this.readOnly = false,
    this.selectionActionsBuilder,
    this.contextMenuBuilder,
    this.clearButtonLabel,
    this.loadingLabel,
    this.style = StratumFieldStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.loading,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
  }) : assert(maxLines >= 1, 'maxLines must be at least 1.'),
       assert(
         customHeight == null || customHeight >= minFieldHeight,
         'customHeight must be at least $minFieldHeight.',
       );

  /// The text the field holds; null makes the field keep its own.
  final TextEditingController? controller;

  /// The field's focus; null makes the field keep its own.
  final FocusNode? focusNode;

  /// A hint of the format, shown while the value is empty; never a label.
  final String? placeholder;

  /// The name shown above the box and read as the field's name; null shows
  /// none.
  final String? label;

  /// The hint shown below the box until a status message replaces it.
  final String? helperText;

  /// The error message; the most severe of the three messages is the one
  /// shown.
  final String? errorText;

  /// The warning message.
  final String? warningText;

  /// The success message.
  final String? successText;

  /// Whether the field asks for a value.
  final bool isRequired;

  /// Whether a clear button shows while the enabled field holds a value.
  final bool isClearable;

  /// The icon or prefix before the value, at the start side; null draws none.
  final StratumTextInputLeftItem? leftItem;

  /// The icon, suffix, or button after the value, at the end side; null draws
  /// none.
  final StratumTextInputRightItem? rightItem;

  /// The shortcut a scope above declares, its resolved keys drawn at the end
  /// of an empty field that has no focus; the field binds no key, and a tap
  /// focuses it and never runs the shortcut. A screen reader reads the key
  /// names after the field's name while the hint visibility shows the caps.
  /// Null shows none.
  final StratumKeyboardShortcut? shortcut;

  /// The on-screen keyboard; null takes the text keyboard.
  final TextInputType? keyboardType;

  /// The on-screen keyboard's action key; null takes done.
  final TextInputAction? textInputAction;

  /// Whether the value shows as dots, as a password does.
  final bool obscureText;

  /// How many lines the value shows; at 1 it scrolls sideways on its one
  /// line. Must be at least 1.
  final int maxLines;

  /// What the platform's autofill may offer, such as `AutofillHints.email`.
  final Iterable<String>? autofillHints;

  /// Rules applied to each edit before the field takes it.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the field takes focus when it first shows.
  final bool autofocus;

  /// Whether the value can be selected and copied but not edited.
  final bool readOnly;

  /// Rewrites the actions of the select tooltip after the app-wide callback;
  /// null opens them as they are.
  final SelectTooltipActionsBuilder? selectionActionsBuilder;

  /// Builds the whole toolbar over a selection; null opens the select
  /// tooltip.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// The clear button's name for a screen reader; null takes the built-in
  /// "Clear".
  final String? clearButtonLabel;

  /// What a screen reader reads while the field loads; null takes the
  /// built-in "Loading".
  final String? loadingLabel;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  /// Called with the whole value after each edit.
  final ValueChanged<String>? onChanged;

  /// Called with the value when the user presses Enter or the keyboard's
  /// action key.
  final ValueChanged<String>? onSubmitted;

  /// Called after the clear button empties the field.
  final VoidCallback? onCleared;

  @override
  WidgetSize resolveDefaultSize(BuildContext context) =>
      size ??
      FeedbackSlotScope.maybeOf(context)?.fieldSize ??
      super.resolveDefaultSize(context);

  @override
  State<StratumTextInput> createState() => _StratumTextInputState();
}

class _StratumTextInputState extends State<StratumTextInput>
    with TouchSelectionHandles<StratumTextInput> {
  static const _requiredMark = '\u2731';

  /// Runs before any formatter of the Developer, so typing and paste alike
  /// reach them with no line break.
  static final _lineBreaks = FilteringTextInputFormatter.deny(
    RegExp(r'[\r\n\u0085\u2028\u2029]'),
  );

  /// How many box heights of width, past the item gap, a dropdown item leaves
  /// the value, so a long picked label ellipsizes before the value runs out of
  /// room to type.
  static const _valueReserveHeights = 1;
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  /// The scroll of the value, which the bar of a multi-line field follows.
  final _scroll = ScrollController();

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  TextEditingController get selectionController => _controller;

  @override
  bool get isSelectionReadOnly => widget.readOnly;

  @override
  bool get isSelectionDisabled => _isDisabled;

  /// Whether the field or a component above it is disabled; the state's own
  /// context sits above the field's disabled scope.
  bool get _isDisabled => widget.disabled || StratumDisabledScope.of(context);

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  /// The controller and focus node [_onValueOrFocus] listens to.
  TextEditingController? _listenedController;
  FocusNode? _listenedFocusNode;

  /// Whether the value is empty, as the box last built it.
  bool _isEmpty = true;

  /// Whether the field has focus, as the box last saw it.
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _listenToValueAndFocus();
  }

  @override
  void didUpdateWidget(StratumTextInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final dropped = oldWidget.controller;
    if (dropped != null && widget.controller == null) {
      final own = _ownController;
      if (own == null) {
        _ownController = TextEditingController.fromValue(dropped.value);
      } else {
        own.value = dropped.value;
      }
    }
    if (_listenedController != _controller ||
        _listenedFocusNode != _focusNode) {
      _stopListening();
      _listenToValueAndFocus();
    }
  }

  @override
  void dispose() {
    _stopListening();
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _listenToValueAndFocus() {
    final controller = _listenedController = _controller;
    final focusNode = _listenedFocusNode = _focusNode;
    controller.addListener(_onValueOrFocus);
    focusNode.addListener(_onValueOrFocus);
    _isEmpty = controller.text.isEmpty;
    _hasFocus = focusNode.hasFocus;
  }

  void _stopListening() {
    _listenedController?.removeListener(_onValueOrFocus);
    _listenedFocusNode?.removeListener(_onValueOrFocus);
  }

  /// Whether the editable can show more than one line.
  bool get _isMultiLine => widget.maxLines > 1 && !widget.obscureText;

  /// Rebuilds the box only when the value empties or fills, or the focus
  /// moves while shortcut keys or the editor's scrolling hang on it: a
  /// keystroke or a caret move
  /// changes nothing the box draws outside the editor.
  void _onValueOrFocus() {
    final isEmpty = _controller.text.isEmpty;
    final hasFocus = _focusNode.hasFocus;
    final focusShows = widget.shortcut != null || _isMultiLine;
    final changed =
        isEmpty != _isEmpty || (focusShows && hasFocus != _hasFocus);
    if (!changed) {
      _hasFocus = hasFocus;
      return;
    }
    setState(() {
      _isEmpty = isEmpty;
      _hasFocus = hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumTextInputMetrics.of(step).height,
      steps: _steps,
    );
    final step = _drawnStep(fit.step);
    final metrics = StratumTextInputMetrics.of(step);
    final hint = ShortcutHint.of(
      context,
      widget.shortcut,
      componentDisabled: widget.disabled,
      ownAction: _focusField,
    );
    // A parent that forces its width on the field still lets a custom width
    // narrow it; a parent narrower than the custom width wins. With no custom
    // width the box row fills the parent, and reports a parent of unbounded
    // width.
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
          showsFocusLook: hint.isPressed && !widget.loading,
          style: widget.style,
          size: step,
          builder: (context, state) => _buildBox(
            context,
            state,
            step,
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

  /// Whether the keys show as caps: an empty field with no focus.
  bool get _showsKeys => _isEmpty && !_hasFocus;

  /// The field's screen-reader name: the label, then [keyPhrase] after a
  /// comma; [keyPhrase] alone for a field with no label.
  String? _nameEndingWith(String? keyPhrase) {
    final label = widget.label;
    if (keyPhrase == null) return label;
    return label == null ? keyPhrase : '$label, $keyPhrase';
  }

  void _focusField() => _focusNode.requestFocus();

  /// The drawn step nearest [size], as the metrics pick it, so every
  /// size-to-token choice agrees with the metrics.
  static WidgetSize _drawnStep(WidgetSize size) {
    if (size <= WidgetSize.small) return WidgetSize.small;
    if (size >= WidgetSize.large) return WidgetSize.large;
    return WidgetSize.medium;
  }

  Widget _buildBox(
    BuildContext context,
    StratumFieldFrameState state,
    WidgetSize step,
    StratumTextInputMetrics metrics,
    double height,
    ShortcutHint hint,
  ) {
    final padding = _verticalPadding(context, metrics, height);
    final leftItem = widget.leftItem;
    final valuePadding = EdgeInsetsDirectional.only(
      start: leftItem == null ? metrics.horizontalPadding : 0,
      end: metrics.itemGap,
      top: padding,
      bottom: padding,
    );
    final fast = state.animationStyle;
    final rightItem = widget.rightItem;
    final endParts = _endParts(context, hint);
    return FieldCursorRegion(
      child: FieldTargetHost(
        child: ContainerLayout(
          style: state.boxStyle.copyWith(
            minHeight: height,
            animationStyle: fast.copyWith(curve: Curves.easeInOutSine),
          ),
          // The row stretches each part to the box height, so a prefix or
          // suffix surface fills a custom or text-grown box; the intrinsic
          // height bounds the stretch.
          child: IntrinsicHeight(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: BoxRow(
                fieldName: 'StratumTextInput',
                borderInset: state.borderInset,
                valueReserve:
                    _valueReserveHeights * metrics.height + metrics.itemGap,
                children: [
                  if (leftItem != null)
                    RowSlot(
                      part: TextInputItem.rowPartOf(leftItem),
                      child: _selectableUnlessActs(
                        leftItem,
                        TextInputItem.left(
                          leftItem,
                          step: step,
                          metrics: metrics,
                          boxHeight: height,
                        ),
                      ),
                    ),
                  RowSlot(
                    part: RowPart.value,
                    child: _buildValue(context, metrics, valuePadding),
                  ),
                  RowSlot(
                    part: endParts.isSpace ? RowPart.space : RowPart.fixed,
                    child: _buildTrailing(
                      context,
                      endParts,
                      step,
                      metrics,
                      height,
                    ),
                  ),
                  if (rightItem != null)
                    RowSlot(
                      part: TextInputItem.rowPartOf(rightItem),
                      child: _selectableUnlessActs(
                        rightItem,
                        TextInputItem.right(
                          rightItem,
                          step: step,
                          metrics: metrics,
                          boxHeight: height,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// What the end slot shows now, read from the value, the focus, and the
  /// disabled scope above [context].
  _EndParts _endParts(BuildContext context, ShortcutHint hint) {
    final isEmpty = _isEmpty;
    final isLoading = widget.loading;
    return _EndParts(
      hint: hint,
      showsSpinner: isLoading,
      showsKeys: hint.capsKeys != null && _showsKeys,
      showsMark: widget.isRequired && isEmpty && !isLoading,
      showsClearButton:
          widget.isClearable &&
          !isEmpty &&
          !isLoading &&
          !widget.readOnly &&
          !StratumDisabledScope.of(context),
    );
  }

  /// [child] as a part that edits the value: a tap focuses the field and
  /// places the caret, a long press or a right click selects, and the mouse
  /// shows the text cursor. A part that acts on its own stays outside it, so
  /// its presses never reach the field.
  Widget _selectable(Widget child) => selectionGestures.buildGestureDetector(
    behavior: HitTestBehavior.translucent,
    child: MouseRegion(cursor: SystemMouseCursors.text, child: child),
  );

  /// The [item] part, selectable unless it runs an action of its own.
  Widget _selectableUnlessActs(Object item, Widget child) =>
      TextInputItem.acts(item) ? child : _selectable(child);

  /// [child] centered on the row's height at its own width.
  Widget _centered(Widget child) => Center(widthFactor: 1, child: child);

  /// The space above and below one unscaled line in a box [height] high, so
  /// the box grows with the scaled line instead of clipping it.
  double _verticalPadding(
    BuildContext context,
    StratumTextInputMetrics metrics,
    double height,
  ) {
    final line = metrics.textStyle
        .copyWith(textScalerOverride: TextScaler.noScaling)
        .colorPrimary
        .build(context);
    final room =
        (min(height, metrics.height) - line.fontSize! * line.height!) / 2;
    return max(0, room);
  }

  /// The selectable editor inside [padding]. Where the app's scroll behavior
  /// builds scrollbars, a multi-line value takes one Stratum bar at the end of
  /// this slot, as tall as its lines, in place of the editor's own bar, and
  /// keeps the lines clear of a macOS or Windows one. As that own bar does, it
  /// shows under a configuration that turns scrollbars off. A disabled field
  /// paints no bar.
  Widget _buildValue(
    BuildContext context,
    StratumTextInputMetrics metrics,
    EdgeInsetsDirectional padding,
  ) {
    final behavior = ScrollConfiguration.of(context);
    // EditableText turns scrollbars on for more than one line.
    final hasBar =
        _isMultiLine &&
        buildsScrollbar(context, behavior.copyWith(scrollbars: true));
    // An unfocused multi-line value leaves a drag to the page; its bar, the
    // wheel, and a trackpad still scroll it.
    final leavesDrag = _isMultiLine && !_hasFocus;
    final editorBehavior = behavior.copyWith(
      scrollbars: false,
      overscroll: false,
      dragDevices: leavesDrag ? const {PointerDeviceKind.trackpad} : null,
    );
    if (!hasBar) {
      return _selectable(
        Padding(
          padding: padding,
          child: _buildEditor(
            context,
            metrics,
            leavesDrag ? editorBehavior : null,
          ),
        ),
      );
    }
    final cleared = clearOfScrollbar(context, padding);
    // The one layer of selection gestures sits behind the bar, so a press on
    // the bar leaves the caret, and takes every other press on the slot.
    return StackLayout(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: _selectable(const SizedBox.expand())),
        Padding(
          padding: EdgeInsets.only(top: cleared.top, bottom: cleared.bottom),
          child: FieldBarLayer(
            // A mouse press outside the editor's tap region drops its focus.
            child: TextFieldTapRegion(
              child: StratumScrollbar(
                controller: _scroll,
                customStyle: StratumDisabledScope.of(context)
                    ? disabledScrollbarStyle
                    : null,
                child: FieldBarContent(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: cleared.start,
                      end: cleared.end,
                    ),
                    child: _buildEditor(context, metrics, editorBehavior),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditor(
    BuildContext context,
    StratumTextInputMetrics metrics,
    ScrollBehavior? scrollBehavior,
  ) {
    return StackLayout(
      alignment: AlignmentDirectional.centerStart,
      children: [
        if (widget.placeholder != null) _buildPlaceholder(context, metrics),
        Semantics(
          isRequired: widget.isRequired ? true : null,
          child: _SingleLineSemantics(
            child: _buildEditableText(context, metrics, scrollBehavior),
          ),
        ),
      ],
    );
  }

  /// The color of the value, the placeholder, and the required mark: the one
  /// of a filled or an empty field, disabled or not, since the disabled fade
  /// dims the whole field.
  Color _foreground(BuildContext context, {required bool filled}) {
    final colors = StratumTheme.of(context).color.text.defaults;
    return filled ? colors.primary : colors.secondary;
  }

  /// The end of the row, which follows the value, as [parts] says: the
  /// spinner, the shortcut keys, the required mark, or the clear button,
  /// else the space before the box edge.
  Widget _buildTrailing(
    BuildContext context,
    _EndParts parts,
    WidgetSize step,
    StratumTextInputMetrics metrics,
    double height,
  ) {
    if (parts.showsClearButton) {
      return _buildClearEnd(context, step, metrics, height);
    }
    const space = SizedBox.shrink();
    if (!parts.hasShortcut) {
      return _selectable(
        _centered(
          parts.showsSpinner
              ? _buildSpinner(metrics)
              : parts.showsMark
              ? _buildRequiredMark(context, metrics)
              : space,
        ),
      );
    }
    // One tree shape for every value and focus while loading, so the spinner
    // keeps its state through the first keystroke.
    return _selectable(
      _centered(
        RowLayout(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (parts.showsSpinner) _buildSpinner(metrics),
            if (parts.showsKeys) _buildShortcut(metrics, parts.hint),
            // The shortcut's own end padding stands in for the end space.
            if (parts.showsMark)
              _buildRequiredMark(context, metrics)
            else if (parts.isSpace)
              space,
          ],
        ),
      ),
    );
  }

  /// The clear button, which acts on its own. The space around it edits the
  /// value; it sits behind the button, so a press on the button never
  /// reaches the field.
  Widget _buildClearEnd(
    BuildContext context,
    WidgetSize step,
    StratumTextInputMetrics metrics,
    double height,
  ) {
    return StackLayout(
      children: [
        Positioned.fill(child: _selectable(const SizedBox.expand())),
        _centered(_buildClearButton(context, step, metrics, height)),
      ],
    );
  }

  /// The keys as the subtle shortcut group at its smallest step, 16 px high at
  /// every field step, in the disabled look while the shortcut or the field
  /// is disabled. A screen reader gets the key names from the field's name,
  /// so the group adds no node.
  Widget _buildShortcut(StratumTextInputMetrics metrics, ShortcutHint hint) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: metrics.shortcutEndPadding),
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

  Widget _buildClearButton(
    BuildContext context,
    WidgetSize step,
    StratumTextInputMetrics metrics,
    double height,
  ) {
    final label = widget.label;
    final clearLabel =
        widget.clearButtonLabel ?? builtInLabelsOf(context).clearLabel;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: metrics.clearInset),
      child: ClearButton(
        label: label == null || label.isEmpty
            ? clearLabel
            : '$clearLabel $label',
        size: step,
        side: metrics.clearSide,
        glyphSize: metrics.clearGlyphSize,
        boxHeight: height,
        onPressed: _clear,
      ),
    );
  }

  /// The spinner of a loading field. The field's node reads the busy words
  /// after its label, so the arc adds no node and nothing is announced when it
  /// comes or goes.
  Widget _buildSpinner(StratumTextInputMetrics metrics) {
    return Builder(
      builder: (context) {
        final busy =
            widget.loadingLabel ?? builtInLabelsOf(context).loadingLabel;
        return Semantics(
          label: busy,
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: metrics.spinnerEndPadding),
            child: StratumSpinnerIndeterminate(customSize: metrics.spinnerSize),
          ),
        );
      },
    );
  }

  /// Empties the field and keeps focus in it before the app hears of it, so
  /// a focus move in [StratumTextInput.onCleared] wins.
  void _clear() {
    _focusNode.requestFocus();
    _controller.clear();
    setState(hideSelectionHandles);
    widget.onChanged?.call('');
    widget.onCleared?.call();
  }

  /// The mark that asks for a value, shown while the value is empty.
  Widget _buildRequiredMark(
    BuildContext context,
    StratumTextInputMetrics metrics,
  ) {
    final color = _foreground(context, filled: false);
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          end: metrics.requiredMarkEndPadding,
        ),
        child: Text(
          _requiredMark,
          style: metrics.requiredMarkStyle.colorPrimary
              .build(context)
              .copyWith(color: color),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(
    BuildContext context,
    StratumTextInputMetrics metrics,
  ) {
    if (!_isEmpty) return const SizedBox.shrink();
    final color = _foreground(context, filled: false);
    return ExcludeSemantics(
      child: Text(
        widget.placeholder!,
        maxLines: _isMultiLine ? widget.maxLines : 1,
        overflow: TextOverflow.ellipsis,
        style: metrics.textStyle.colorPrimary
            .build(context)
            .copyWith(color: color),
      ),
    );
  }

  /// The keyboard when the Developer sets none. One line lets the editable
  /// text infer it from the autofill hints; more lines would infer a
  /// multi-line keyboard that offers a break, so they get plain text.
  TextInputType? get _fallbackKeyboardType =>
      widget.obscureText || widget.maxLines == 1 ? null : TextInputType.text;

  Widget _buildEditableText(
    BuildContext context,
    StratumTextInputMetrics metrics,
    ScrollBehavior? scrollBehavior,
  ) {
    final colors = StratumTheme.of(context).color;
    final style = metrics.textStyle.colorPrimary
        .build(context)
        .copyWith(color: _foreground(context, filled: true));
    return EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      scrollController: _scroll,
      scrollBehavior: scrollBehavior,
      style: style,
      cursorColor: colors.text.defaults.primary,
      cursorWidth: fieldCaretWidth,
      cursorHeight: fieldCaretHeight(context, style.fontSize!),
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
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: 1,
      keyboardType: widget.keyboardType ?? _fallbackKeyboardType,
      textInputAction: widget.textInputAction ?? TextInputAction.done,
      obscureText: widget.obscureText,
      autofillHints: widget.autofillHints,
      inputFormatters: [_lineBreaks, ...?widget.inputFormatters],
      autofocus: widget.autofocus,
      readOnly: widget.readOnly,
      // The box row clips the value at the border or the part beside it.
      clipBehavior: Clip.none,
      rendererIgnoresPointer: true,
      showSelectionHandles: showsSelectionHandles,
      onSelectionChanged: handleSelectionChanged,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
  }
}

/// What the end slot of a field's row shows; one source for its look and for
/// whether the value clips at it.
class _EndParts {
  const new({
    required this.hint,
    required this.showsSpinner,
    required this.showsKeys,
    required this.showsMark,
    required this.showsClearButton,
  });

  final ShortcutHint hint;

  /// Whether the hint has caps to draw, shown now or not.
  bool get hasShortcut => hint.capsKeys != null;

  final bool showsSpinner;
  final bool showsKeys;
  final bool showsMark;
  final bool showsClearButton;

  /// Whether the slot shows no part, only the space before the box edge.
  bool get isSpace =>
      !showsSpinner && !showsKeys && !showsMark && !showsClearButton;
}

/// Keeps the text field node of its [child] single-line however many lines the
/// value wraps over: Enter sends the value and no break enters it, so the
/// node must not ask assistive technology for a multi-line field.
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
