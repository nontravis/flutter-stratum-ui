import 'dart:math';

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ClipRectLayer,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        DebugOverflowIndicatorMixin,
        LayerHandle,
        RenderBoxContainerDefaultsMixin,
        RenderProxyBox,
        SemanticsConfiguration;
import 'package:flutter/semantics.dart'
    show ChildSemanticsConfigurationsResultBuilder;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

part 'text_input_row.dart';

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
///   status message or helper text as its hint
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

  /// The keys of the shortcut hint, drawn at the end of an empty field that
  /// has no focus; the field binds none, so the app binds them. Null or empty
  /// shows none.
  final List<StratumKey>? shortcut;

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
  bool get dimsWhenDisabled => false;

  @override
  State<StratumTextInput> createState() => _StratumTextInputState();
}

class _StratumTextInputState extends State<StratumTextInput>
    with TouchSelectionHandles<StratumTextInput> {
  static const _requiredMark = '\u2731';
  static const _disabledOpacity = 0.5;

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

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  TextEditingController get selectionController => _controller;

  @override
  bool get isSelectionReadOnly => widget.readOnly;

  @override
  bool get isSelectionDisabled =>
      widget.disabled || StratumDisabledScope.of(context);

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
    final focusShows = (widget.shortcut?.isNotEmpty ?? false) || _isMultiLine;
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
    // A parent that forces its width on the field still lets a custom width
    // narrow it; a parent narrower than the custom width wins. With no custom
    // width the box row fills the parent, and reports a parent of unbounded
    // width.
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: SizedBox(
        width: fit.width,
        child: StratumFieldFrame(
          label: widget.label,
          helperText: widget.helperText,
          errorText: widget.errorText,
          warningText: widget.warningText,
          successText: widget.successText,
          style: widget.style,
          size: step,
          builder: (context, state) => _buildBox(
            context,
            state,
            step,
            metrics,
            fieldBoxHeight(fit.height, metrics.height),
          ),
        ),
      ),
    );
  }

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
  ) {
    final padding = _verticalPadding(context, metrics, height);
    final fast = state.animationStyle;
    final leftItem = widget.leftItem;
    final rightItem = widget.rightItem;
    final endParts = _endParts(context);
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
              child: _BoxRow(
                borderInset: state.borderColor == null ? 0 : state.borderWidth,
                valueReserve:
                    _valueReserveHeights * metrics.height + metrics.itemGap,
                children: [
                  if (leftItem != null)
                    _RowSlot(
                      part: switch (leftItem) {
                        StratumTextInputLeftPrefix() => _RowPart.shrinkable,
                        StratumTextInputLeftDropdown() => _RowPart.bounded,
                        _ => _RowPart.fixed,
                      },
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
                  _RowSlot(
                    part: _RowPart.value,
                    child: _selectable(
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: leftItem == null
                              ? metrics.horizontalPadding
                              : 0,
                          end: metrics.itemGap,
                          top: padding,
                          bottom: padding,
                        ),
                        child: _buildEditor(context, metrics),
                      ),
                    ),
                  ),
                  _RowSlot(
                    part: endParts.isSpace ? _RowPart.space : _RowPart.fixed,
                    child: _buildTrailing(
                      context,
                      endParts,
                      step,
                      metrics,
                      height,
                    ),
                  ),
                  if (rightItem != null)
                    _RowSlot(
                      part: switch (rightItem) {
                        StratumTextInputRightSuffix() => _RowPart.shrinkable,
                        StratumTextInputRightDropdown() => _RowPart.bounded,
                        _ => _RowPart.fixed,
                      },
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
  _EndParts _endParts(BuildContext context) {
    final isEmpty = _isEmpty;
    final hasShortcut = widget.shortcut?.isNotEmpty ?? false;
    final isLoading = widget.loading;
    return _EndParts(
      hasShortcut: hasShortcut,
      showsSpinner: isLoading,
      showsKeys: hasShortcut && isEmpty && !_hasFocus,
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
  Widget _selectableUnlessActs(Object item, Widget child) {
    final acts = switch (item) {
      StratumTextInputLeftIcon(:final onPressed) => onPressed != null,
      StratumTextInputLeftDropdown(:final dropdown) ||
      StratumTextInputRightDropdown(
        :final dropdown,
      ) => _isEnabledDropdown(dropdown),
      StratumTextInputRightIcon(:final onPressed) => onPressed != null,
      StratumTextInputRightButton(:final onPressed) => onPressed != null,
      _ => false,
    };
    return acts ? child : _selectable(child);
  }

  static bool _isEnabledDropdown(Widget dropdown) =>
      dropdown is StratumTextDropdown && !dropdown.disabled;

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
        .build(context);
    final room =
        (min(height, metrics.height) - line.fontSize! * line.height!) / 2;
    return max(0, room);
  }

  Widget _buildEditor(BuildContext context, StratumTextInputMetrics metrics) {
    return StackLayout(
      alignment: AlignmentDirectional.centerStart,
      children: [
        if (widget.placeholder != null) _buildPlaceholder(context, metrics),
        Semantics(
          isRequired: widget.isRequired ? true : null,
          hint: _shortcutHint(context),
          child: _SingleLineSemantics(
            child: _buildEditableText(context, metrics),
          ),
        ),
      ],
    );
  }

  /// The key names a screen reader reads as the field's shortcut, shown or
  /// not; null with no keys.
  String? _shortcutHint(BuildContext context) {
    final keys = widget.shortcut;
    if (keys == null || keys.isEmpty) return null;
    final labels = builtInLabelsOf(context);
    return keys.map((key) => key.spokenName(labels)).join(' ');
  }

  /// The color of the value, the placeholder, and the required mark: the
  /// disabled look, else the one of a filled or an empty field. Under a
  /// disabled ancestor that already fades the field, the ancestor's fade is
  /// the only disabled look.
  Color _foreground(BuildContext context, {required bool filled}) {
    final colors = StratumTheme.of(context).color.text.defaults;
    if (StratumDisabledScope.of(context) && !StratumDisabled.fadesOf(context)) {
      return colors.tertiary;
    }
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
            if (parts.showsKeys) _buildShortcut(context, metrics),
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
  /// every field step. A screen reader gets the keys from the field's hint, so
  /// the group adds no node.
  Widget _buildShortcut(BuildContext context, StratumTextInputMetrics metrics) {
    return _fadeWhenDisabled(
      context,
      Padding(
        padding: EdgeInsetsDirectional.only(end: metrics.shortcutEndPadding),
        child: ExcludeSemantics(
          child: StratumShortcutGroup(
            keys: widget.shortcut!,
            style: StratumShortcutStyle.subtle,
            size: WidgetSize.small,
          ),
        ),
      ),
    );
  }

  /// [child] at the disabled opacity of a part the field draws itself, unless
  /// an ancestor already fades the whole field.
  Widget _fadeWhenDisabled(BuildContext context, Widget child) {
    final fades =
        StratumDisabledScope.of(context) && !StratumDisabled.fadesOf(context);
    return fades ? Opacity(opacity: _disabledOpacity, child: child) : child;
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
        final arc = Padding(
          padding: EdgeInsetsDirectional.only(end: metrics.spinnerEndPadding),
          child: StratumSpinnerIndeterminate(customSize: metrics.spinnerSize),
        );
        return Semantics(label: busy, child: _fadeWhenDisabled(context, arc));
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
          style: metrics.requiredMarkStyle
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
        style: metrics.textStyle.build(context).copyWith(color: color),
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
  ) {
    final colors = StratumTheme.of(context).color;
    return EditableText(
      key: editableTextKey,
      controller: _controller,
      focusNode: _focusNode,
      style: metrics.textStyle
          .build(context)
          .copyWith(color: _foreground(context, filled: true)),
      cursorColor: colors.text.defaults.primary,
      backgroundCursorColor: colors.text.defaults.tertiary,
      selectionColor: selectionColorWhenFocused(
        _focusNode,
        colors.border.color.brand.withValues(alpha: 0.3),
      ),
      selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
      contextMenuBuilder: (context, editableTextState) =>
          AdaptiveTextSelectionToolbar.editableText(
            editableTextState: editableTextState,
          ),
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      // An unfocused multi-line value leaves a vertical drag to the page.
      scrollPhysics: _isMultiLine && !_hasFocus
          ? const NeverScrollableScrollPhysics()
          : null,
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
    required this.hasShortcut,
    required this.showsSpinner,
    required this.showsKeys,
    required this.showsMark,
    required this.showsClearButton,
  });

  /// Whether the field has shortcut keys, shown or not.
  final bool hasShortcut;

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
