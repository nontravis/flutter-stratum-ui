import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/rendering.dart'
    show
        BoxConstraints,
        BoxHitTestResult,
        MatrixUtils,
        PaintingContext,
        RenderBox,
        RenderObjectVisitor,
        RenderOffstage,
        RenderProxyBox;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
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
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag/stratum_tag_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart'
    show CloseReachBox, HitThrough;
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/box_row.dart'
    show BandCenter, BoxRow, FirstRowReporter, RowPart, RowSlot;
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTargetHost, fieldBoxHeight, minFieldHeight;
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_caret.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_list.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_trigger_semantics.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown_look.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_rows.dart'
    show ClipBelow;
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The width of a tag's remove button's tap area, which runs as tall as the
/// tag.
const _minimumRemoveWidth = 24.0;

/// A form field for picking several values from a fixed list, each shown as a
/// removable tag in the field, with a label, helper text, and a status
/// message.
///
/// The field fills the width of its parent unless `customWidth` sets one, and
/// `size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
/// box height, at least 24 px, and picks the largest step that fits it. The box
/// sits in a [StratumFieldFrame], which draws the [label], the focus ring, and
/// one status message or the [helperText]. A tap, Enter, Space, or Down Arrow
/// opens the options as a list of checkbox rows that stays open while the user
/// ticks them. The tags follow the order of [value] and wrap onto up to
/// [maxLines] rows.
///
/// The border paints 1 px outside the box, except a shaded box at rest or
/// disabled, so give a clipping parent, such as a list row or a table cell,
/// 1 px of room on each side.
///
/// ## Use when
///
/// - A form asks for several options out of a fixed list, such as skills or
///   assignees
///
/// ## Don't use when
///
/// - Only one option is ever picked: use a dropdown
/// - The user types to filter the list or adds values not on it: use a
///   combobox
///
/// ## Accessibility
///
/// - Tab reaches the field and shows the focus ring on any focus; a tag's
///   remove button takes no Tab stop, and Backspace in the field removes the
///   last tag
/// - A screen reader reads one menu button with the field's name, its tags,
///   and the picked count, and whether the list is open; the field needs a
///   [label] or a [semanticLabel]
/// - While the caps of [shortcut] show, the key names follow the field's name;
///   the field binds no key, and the scope that declares it runs it
/// - A disabled field takes no focus and no tap and does not open
class StratumTagDropdown<T extends Object> extends StratumStatefulWidget {
  const new({
    super.key,
    required this.options,
    this.value = const {},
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
    this.autofocus = false,
    this.emptyLabel,
    this.menuStyle,
    this.useRootNavigator = true,
    this.loadingLabel,
    this.pickedCountLabel,
    this.removeLabel,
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
         'A StratumTagDropdown needs a label or a semanticLabel.',
       ),
       assert(maxLines >= 1, 'maxLines must be at least 1.'),
       assert(
         customHeight == null || customHeight >= minFieldHeight,
         'customHeight must be at least $minFieldHeight.',
       );

  /// The options the list offers, top to bottom.
  final List<StratumDropdownOption<T>> options;

  /// The values of the picked options. A value no option holds draws no tag
  /// and stays in the set the app receives.
  final Set<T> value;

  /// The field's focus; null makes the field keep its own.
  final FocusNode? focusNode;

  /// A prompt shown while no option is picked, such as "Select skills";
  /// never a real option.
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

  /// Whether the field asks for a value.
  final bool isRequired;

  /// The item before the tags, the kinds a text field takes, drawn at the
  /// field's size step; an item that acts takes its own Tab stop before the
  /// field. Null draws none.
  final StratumTextInputLeftItem? leftItem;

  /// The item after the caret, the kinds a text field takes, drawn at the
  /// field's size step; an item that acts takes its own Tab stop after the
  /// field. Null draws none.
  final StratumTextInputRightItem? rightItem;

  /// The shortcut whose resolved keys draw before the caret while no tag
  /// shows and the field is not loading, and whose key names end the field's
  /// name while the caps show; null shows none.
  ///
  /// A tap opens the list and never runs it, and the field binds no key.
  final StratumKeyboardShortcut? shortcut;

  /// Whether the field takes focus when it first shows.
  final bool autofocus;

  /// The text of the one row an empty list shows; null takes the built-in "No
  /// options".
  final String? emptyLabel;

  /// How the list sits in a modal layout below the tablet window size: null
  /// takes the modal layout's default, a bottom sheet on a phone;
  /// [StratumMenuStyle.floating] sits 8 px in from the screen edges, at
  /// most 400 wide with those margins, centred. A tablet or wider window
  /// ignores it.
  final StratumMenuStyle? menuStyle;

  /// Whether the sheet opens on the root navigator, the default, or on the
  /// nearest one when false.
  final bool useRootNavigator;

  /// What a screen reader reads after the field's name while it loads; null
  /// takes the built-in "Loading".
  final String? loadingLabel;

  /// What a screen reader hears after each change to the picked set and reads
  /// after the tags; null takes the built-in "{count} selected" in English or
  /// Thai. Set it again whenever the count changes.
  final String? pickedCountLabel;

  /// The word a screen reader reads before a tag's label to name its remove
  /// button, such as "Delete"; null takes the built-in "Remove".
  final String? removeLabel;

  /// The most rows the tags wrap onto before the ones that do not fit
  /// collapse into a "+N" count ending the last row; at least 1. At 1 the tags
  /// keep one line, each as tall as the box.
  final int maxLines;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  /// Called with the whole new set after each tick, untick, or tag removal,
  /// always a new set and never the one in [value].
  final ValueChanged<Set<T>>? onChanged;

  @override
  bool get dimsWhenDisabled => false;

  @override
  State<StratumTagDropdown<T>> createState() => _StratumTagDropdownState<T>();
}

class _StratumTagDropdownState<T extends Object>
    extends State<StratumTagDropdown<T>> {
  static const _requiredMark = '✱';
  static const _leftOrder = NumericFocusOrder(0);
  static const _fieldOrder = NumericFocusOrder(1);
  static const _rightOrder = NumericFocusOrder(2);

  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  FocusNode? _ownFocusNode;
  final StratumOverlayController _listController = StratumOverlayController();
  bool _isCountAnnouncePending = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void dispose() {
    _ownFocusNode?.dispose();
    _listController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(StratumTagDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!setEquals(oldWidget.value, widget.value)) _announceCountAfterFrame();
  }

  /// Speaks the picked count once after the frame that shows a change to the
  /// set, so a burst of changes in one frame speaks only the last.
  void _announceCountAfterFrame() {
    if (_isCountAnnouncePending) return;
    _isCountAnnouncePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isCountAnnouncePending = false;
      if (!mounted) return;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          _countLabel(context),
          Directionality.of(context),
        ),
      );
    });
  }

  /// The picked count as a screen reader hears and reads it.
  String _countLabel(BuildContext context) =>
      widget.pickedCountLabel ??
      builtInLabelsOf(context).pickedCountPhrase(_picked.length);

  /// The options that draw a tag, in the order of [StratumTagDropdown.value].
  List<StratumDropdownOption<T>> get _picked {
    final byValue = <T, StratumDropdownOption<T>>{};
    for (final option in widget.options) {
      byValue.putIfAbsent(option.value, () => option);
    }
    return [for (final value in widget.value) ?byValue[value]];
  }

  void _setTicked(T value, {required bool isTicked}) {
    if (widget.value.contains(value) == isTicked) return;
    final next = {...widget.value};
    isTicked ? next.add(value) : next.remove(value);
    widget.onChanged?.call(next);
  }

  void _focusOnPress(PointerDownEvent event) => _focusNode.requestFocus();

  /// Removes the last tag on Backspace and swallows any typed character, so a
  /// parent's key handler never reads a pick as typing.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      final picked = _picked;
      if (picked.isEmpty) return KeyEventResult.handled;
      _setTicked(picked.last.value, isTicked: false);
      return KeyEventResult.handled;
    }
    final typed = event.character;
    final isTyping = typed != null && typed.trim().isNotEmpty;
    return isTyping ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumDropdownMetrics.of(step).height,
      steps: _steps,
    );
    final metrics = StratumDropdownMetrics.of(fit.step);
    final hint = ShortcutHint.of(
      context,
      widget.shortcut,
      componentDisabled: _isDisabled(context),
      ownAction: _listController.open,
    );
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: SizedBox(
        width: fit.width,
        child: StratumFieldFrame(
          label: widget.label,
          semanticLabel: _frameNameOf(hint),
          helperText: widget.helperText,
          errorText: widget.errorText,
          warningText: widget.warningText,
          successText: widget.successText,
          style: widget.style,
          size: fit.step,
          builder: (context, state) => _buildField(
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
  }

  /// The list's trigger under the field's content. The content shares each
  /// press with the trigger and the control that claims it keeps it, so a
  /// press on a remove button never opens the list and every other press does;
  /// the content gives the box its size and reads as its own nodes.
  Widget _buildField(
    BuildContext context,
    StratumFieldFrameState state,
    WidgetSize step,
    StratumDropdownMetrics metrics,
    double height,
    ShortcutHint hint,
  ) {
    final labels = builtInLabelsOf(context);
    final look = TagDropdownLook.resolve(
      context,
      style: widget.style,
      size: step,
      state: _lookState(state),
    );
    final popup = StratumPopupMenu(
      triggerLabel: _name,
      busyLabel: widget.loadingLabel ?? labels.loadingLabel,
      items: dropdownCheckboxItems(
        options: widget.options,
        picked: widget.value,
        onToggle: (value, isTicked) => _setTicked(value, isTicked: isTicked),
        emptyLabel: widget.emptyLabel ?? labels.noOptionsLabel,
        loading: widget.loading,
      ),
      size: step,
      controller: _listController,
      initialFocusIndex: dropdownInitialFocusIndexOfSet(
        options: widget.options,
        picked: widget.value,
        loading: widget.loading,
      ),
      matchesTriggerWidth: true,
      menuStyle: widget.menuStyle,
      useRootNavigator: widget.useRootNavigator,
      sheetTitle: widget.label,
      child: DropdownTriggerSemantics(
        label: _extraLabel(context),
        keyPhrase: _hasLabel ? null : hint.keyPhrase,
        isRequired: widget.isRequired,
        child: Focus(
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          onKeyEvent: _onKeyEvent,
          child: Listener(
            onPointerDown: _focusOnPress,
            child: MouseRegion(
              cursor: StratumDisabledScope.of(context)
                  ? SystemMouseCursors.forbidden
                  : WidgetStateMouseCursor.adaptiveClickable.resolve(
                      const <WidgetState>{},
                    ),
              child: ContainerLayout(
                style: WidgetStyle(
                  backgroundColor: look.fill,
                  border: Border.fromBorderSide(
                    look.border.copyWith(strokeAlign: state.borderAlign),
                  ),
                  borderRadius: look.radius,
                  animationStyle: state.animationStyle.copyWith(
                    curve: Curves.easeInOutSine,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final trigger = ShownShortcutReporter(
      id: hint.shownId,
      keyPhrase: hint.keyPhrase,
      child: popup,
    );
    // The Tab order runs the left item, the field, then the right item,
    // whatever the order of their rectangles.
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: FieldTargetHost(
        child: StackLayout(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: FocusTraversalOrder(order: _fieldOrder, child: trigger),
            ),
            _buildContent(
              context,
              look,
              metrics,
              height,
              state.borderInset,
              hint,
            ),
          ],
        ),
      ),
    );
  }

  bool get _hasLabel => widget.label != null && widget.label != '';

  /// The frame's screen-reader name: the label, a comma, then the key
  /// phrase; null reads the label alone, or leaves a field with no label to
  /// the trigger's name.
  String? _frameNameOf(ShortcutHint hint) {
    final phrase = hint.keyPhrase;
    return _hasLabel && phrase != null ? '${widget.label}, $phrase' : null;
  }

  /// The field's name: its label, else its screen-reader name.
  String get _name => _hasLabel ? widget.label! : widget.semanticLabel ?? '';

  /// What the trigger's node reads before the tags the frame reads: the
  /// screen-reader name of a field with no label, then the busy words while it
  /// loads. The arc adds no node, so nothing is announced when it comes or
  /// goes.
  String? _extraLabel(BuildContext context) {
    final busy = widget.loadingLabel ?? builtInLabelsOf(context).loadingLabel;
    final parts = [
      if (!_hasLabel) widget.semanticLabel ?? '',
      if (widget.loading) busy,
    ];
    return parts.isEmpty ? null : parts.join('\n');
  }

  /// Whether the field is disabled: its own `disabled`, or a disabled
  /// component above it; the build reads it above the base's own scope.
  bool _isDisabled(BuildContext context) =>
      widget.disabled || StratumDisabledScope.of(context);

  /// Whether the field's own disabled look draws: the ancestor that disables
  /// it does not already fade it.
  bool _fadesItself(BuildContext context) =>
      _isDisabled(context) && !StratumDisabled.fadesOf(context);

  /// The look state of the frame's: disabled, else the status message, else
  /// focused (the open list included), else hovered.
  TagDropdownLookState _lookState(StratumFieldFrameState state) {
    if (state.isDisabled) return TagDropdownLookState.disabled;
    return switch (state.status) {
      StratumFieldStatus.error => TagDropdownLookState.negative,
      StratumFieldStatus.warning => TagDropdownLookState.warning,
      StratumFieldStatus.success => TagDropdownLookState.positive,
      null when state.isFocused => TagDropdownLookState.focused,
      null when state.isHovered => TagDropdownLookState.hovered,
      null => TagDropdownLookState.normal,
    };
  }

  /// [child] at the look's disabled opacity while the field's own disabled
  /// look draws.
  Widget _fadeWhenDisabled(
    BuildContext context,
    TagDropdownLook look,
    Widget child,
  ) => _fadesItself(context)
      ? Opacity(opacity: look.partOpacity, child: child)
      : child;

  /// The field's row: the tags or the placeholder, then the spinner or the
  /// required mark, the caps, and the caret, with an item at either end. The
  /// parts beside the tags span every tag row, and their content keeps the
  /// place it has in a box of one row: the band of the first tag row.
  Widget _buildContent(
    BuildContext context,
    TagDropdownLook look,
    StratumDropdownMetrics metrics,
    double height,
    double borderInset,
    ShortcutHint hint,
  ) {
    final left = widget.leftItem;
    final right = widget.rightItem;
    final itemMetrics = StratumTextInputMetrics.of(look.itemSize);
    final valueStart = left == null ? metrics.horizontalPadding : 0.0;
    final leftItem = left == null
        ? null
        : TextInputItem.left(
            left,
            step: look.itemSize,
            boxHeight: height,
            isBanded: true,
            isNarrowable: true,
            metrics: itemMetrics,
          );
    final rightItem = right == null
        ? null
        : TextInputItem.right(
            right,
            step: look.itemSize,
            boxHeight: height,
            isBanded: true,
            isNarrowable: true,
            metrics: itemMetrics,
          );
    return HitThrough(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: BoxRow(
          fieldName: 'StratumTagDropdown',
          borderInset: borderInset,
          valueReserve: valueStart + metrics.itemGap + _leastTagWidth(look),
          bandMinHeight: height,
          children: [
            if (leftItem != null)
              RowSlot(
                part: leftItem.rowPart,
                child: FocusTraversalOrder(order: _leftOrder, child: leftItem),
              ),
            RowSlot(
              part: RowPart.value,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: valueStart,
                      end: metrics.itemGap,
                    ),
                    child: _picked.isEmpty
                        ? _buildPlaceholder(context, look, metrics, height)
                        : _buildTags(context, look, _picked, metrics, height),
                  ),
                ),
              ),
            ),
            RowSlot(
              part: RowPart.fixed,
              child: BandCenter(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(end: look.endPadding),
                  child: _buildEnd(context, look, metrics, hint),
                ),
              ),
            ),
            if (rightItem != null)
              RowSlot(
                part: rightItem.rowPart,
                child: FocusTraversalOrder(
                  order: _rightOrder,
                  child: rightItem,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The spinner or the required mark, the caps, and the caret.
  Widget _buildEnd(
    BuildContext context,
    TagDropdownLook look,
    StratumDropdownMetrics metrics,
    ShortcutHint hint,
  ) {
    final theme = StratumTheme.of(context);
    final picked = _picked;
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.loading)
          _buildSpinner(context, look, metrics)
        else if (widget.isRequired && picked.isEmpty)
          _buildRequiredMark(context, look),
        if (_showsShortcut(hint)) _buildShortcut(hint, metrics),
        // The last part the field reads, so the count follows the tags.
        Semantics(
          label: picked.isEmpty ? null : _countLabel(context),
          child: _fadeWhenDisabled(
            context,
            look,
            StratumCaret(
              customSize: dropdownCaretBox,
              customColor: theme.color.icon.defaults.secondary,
            ),
          ),
        ),
      ],
    );
  }

  /// Whether the box leaves room for the caps: no tag shows and the field
  /// is not loading.
  bool get _leavesRoomForCaps => _picked.isEmpty && !widget.loading;

  bool _showsShortcut(ShortcutHint hint) =>
      _leavesRoomForCaps && hint.capsKeys != null;

  /// The caps as the subtle shortcut group at its smallest step, in the
  /// disabled look while the shortcut or the field is disabled; display only,
  /// so a screen reader skips it.
  Widget _buildShortcut(ShortcutHint hint, StratumDropdownMetrics metrics) {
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

  Widget _buildSpinner(
    BuildContext context,
    TagDropdownLook look,
    StratumDropdownMetrics metrics,
  ) {
    final arc = Padding(
      padding: EdgeInsetsDirectional.only(end: look.spinnerEndPadding),
      child: StratumSpinnerIndeterminate(customSize: look.spinnerSize),
    );
    return _fadeWhenDisabled(context, look, arc);
  }

  /// The tags wrapped onto up to [StratumTagDropdown.maxLines] rows. On one
  /// row each cell is as tall as the box; on more, each row is as tall as a
  /// tag. A remove button's tap area is as tall as its tag and stays inside it.
  Widget _buildTags(
    BuildContext context,
    TagDropdownLook look,
    List<StratumDropdownOption<T>> picked,
    StratumDropdownMetrics metrics,
    double height,
  ) {
    final room =
        min(height, metrics.height) - StratumTagMetrics.of(look.tagSize).height;
    final inset = min(look.contentPadding.top, max(0.0, room / 2));
    final labels = builtInLabelsOf(context);
    final gap = look.tagGap;
    final removeWord = widget.removeLabel;
    final isOneLine = widget.maxLines == 1;
    Widget countTag(int hidden) => Semantics(
      label: labels.moreItemsPhrase(hidden),
      excludeSemantics: true,
      child: StratumTag(label: '+$hidden', size: look.tagSize, maxLines: 1),
    );
    Widget cell(Widget tag) =>
        isOneLine ? _asTall(height, inset, tag) : _insideTag(tag);
    final tags = WrapLayout(
      maxRuns: widget.maxLines,
      gap: gap,
      runGap: look.wrapGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      overflowBuilder: (context, hiddenCount) => cell(countTag(hiddenCount)),
      children: [
        for (final (index, option) in picked.indexed)
          _FirstRowMark(
            key: ValueKey(option.value),
            child: cell(
              _ReserveEnd(
                gap: gap,
                probeCount: picked.length - 1,
                probe: isOneLine && index == 0 && picked.length > 1
                    ? Offstage(
                        child: ExcludeFocus(child: countTag(picked.length - 1)),
                      )
                    : null,
                child: ExcludeFocus(
                  child: ClipBelow(
                    leastWidth: _leastTagWidth(look),
                    child: StratumTag(
                      label: option.label,
                      size: look.tagSize,
                      maxLines: 1,
                      removeLabel: removeWord == null
                          ? null
                          : '$removeWord ${option.label}',
                      closeTrimmedTargetWidth: _minimumRemoveWidth,
                      onRemove: () => _setTicked(option.value, isTicked: false),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    final rows = isOneLine
        ? tags
        : Padding(
            padding: EdgeInsets.symmetric(vertical: inset),
            child: tags,
          );
    final shown = Listener(onPointerDown: _focusOnPress, child: rows);
    return _fadeWhenDisabled(context, look, shown);
  }

  /// The least width a tag shows at: its height plus its remove button, so
  /// the value's reserve keeps the first tag and its remove button whole.
  double _leastTagWidth(TagDropdownLook look) =>
      StratumTagMetrics.of(look.tagSize).height + _minimumRemoveWidth;

  /// [tag] with its remove button's tap area cut to the tag's own box, so it
  /// never reaches the next tag or the row below.
  Widget _insideTag(Widget tag) => CloseReachBox(maxReach: 0, child: tag);

  /// [child] centered in a box at least [height] high, with [inset] above
  /// and below it; the remove button's tap area stays inside [child].
  Widget _asTall(double height, double inset, Widget child) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: Center(
      widthFactor: 1,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: inset),
        child: _insideTag(child),
      ),
    ),
  );

  Widget _buildPlaceholder(
    BuildContext context,
    TagDropdownLook look,
    StratumDropdownMetrics metrics,
    double height,
  ) {
    final text = widget.placeholder;
    if (text == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: _verticalPadding(context, metrics, height),
        ),
        child: MinWidthFloor(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: look.placeholderStyle,
          ),
        ),
      ),
    );
  }

  /// The space above and below one unscaled line in a box [height] high, so
  /// the box grows with the scaled line instead of clipping it.
  double _verticalPadding(
    BuildContext context,
    StratumDropdownMetrics metrics,
    double height,
  ) {
    final line = metrics.textStyle
        .copyWith(textScalerOverride: TextScaler.noScaling)
        .build(context);
    final room =
        (min(height, metrics.height) - line.fontSize! * line.height!) / 2;
    return max(0, room);
  }

  Widget _buildRequiredMark(BuildContext context, TagDropdownLook look) {
    final metrics = StratumDropdownMetrics.of(look.itemSize);
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: look.requiredMarkEndPadding),
        child: Text(
          _requiredMark,
          style: metrics.requiredMarkStyle
              .build(context)
              .copyWith(color: look.placeholderStyle.color),
        ),
      ),
    );
  }
}

enum _ReserveSlot { child, probe }

/// Lays [child] out narrower than the width it is given by [gap] plus the
/// width of [probe], the widest "+N" count the field can show, so the count
/// still fits beside it; the probe is the same widget the field builds for the
/// count, held offstage so it is measured by a dry layout and never painted,
/// hit, read, or found by a finder. Reports no
/// narrowest width, since a tag's label ends in an ellipsis instead of
/// widening the field. With no [probe] it lays [child] out unchanged.
class _ReserveEnd
    extends SlottedMultiChildRenderObjectWidget<_ReserveSlot, RenderBox> {
  const new({
    required this.gap,
    required this.probeCount,
    required this.child,
    this.probe,
  });

  final double gap;

  /// The count [probe] shows. The offstage probe lays out on its own, so a
  /// change here is what tells the field to measure it again.
  final int probeCount;
  final Widget child;
  final Widget? probe;

  @override
  Iterable<_ReserveSlot> get slots => _ReserveSlot.values;

  @override
  Widget? childForSlot(_ReserveSlot slot) => switch (slot) {
    _ReserveSlot.child => child,
    _ReserveSlot.probe => probe,
  };

  @override
  _RenderReserveEnd createRenderObject(BuildContext context) =>
      _RenderReserveEnd(gap, probeCount);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReserveEnd renderObject,
  ) {
    renderObject
      ..gap = gap
      ..probeCount = probeCount;
  }
}

class _RenderReserveEnd extends RenderBox
    with SlottedContainerRenderObjectMixin<_ReserveSlot, RenderBox> {
  new(this._gap, this._probeCount);

  double _gap;
  int _probeCount;

  set probeCount(int value) {
    if (_probeCount == value) return;
    _probeCount = value;
    markNeedsLayout();
  }

  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  RenderBox get _child => childForSlot(_ReserveSlot.child)!;

  /// The offstage box that holds the probe, whose child is the measured one.
  RenderOffstage? get _probe =>
      childForSlot(_ReserveSlot.probe) as RenderOffstage?;

  BoxConstraints _childConstraints(BoxConstraints constraints, Size? probe) {
    if (!constraints.hasBoundedWidth || probe == null) return constraints;
    final width = max(
      constraints.minWidth,
      constraints.maxWidth - _gap - probe.width,
    );
    return constraints.copyWith(maxWidth: width);
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _child.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _child.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _child.getMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final probe = _probe?.child!.getDryLayout(constraints.loosen());
    return constraints.constrain(
      _child.getDryLayout(_childConstraints(constraints, probe)),
    );
  }

  @override
  void performLayout() {
    _child.layout(
      _childConstraints(
        constraints,
        _probe?.child!.getDryLayout(constraints.loosen()),
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(_child.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.paintChild(_child, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _child.hitTest(result, position: position);

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      visitor(_child);
}

/// Reports its [child]'s rect as the first row of the value above it. Every
/// tag cell wears one, so a tag keeps its state when it becomes the first;
/// the box row reads the first mark in child order, the first tag's.
class _FirstRowMark extends SingleChildRenderObjectWidget {
  const new({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFirstRowMark();
}

class _RenderFirstRowMark extends RenderProxyBox implements FirstRowReporter {
  /// The child's size at the last layout; the row reads it during its own
  /// layout, when this box's size is not open to it.
  Size _childSize = Size.zero;

  @override
  void performLayout() {
    super.performLayout();
    _childSize = size;
  }

  @override
  Rect firstRowIn(RenderBox ancestor) => MatrixUtils.transformRect(
    getTransformTo(ancestor),
    Offset.zero & _childSize,
  );
}
