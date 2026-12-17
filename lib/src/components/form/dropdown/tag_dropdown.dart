import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/rendering.dart'
    show BoxConstraints, PaintingContext, RenderProxyBox;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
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
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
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
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_list.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_trigger_semantics.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown_look.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A form field for picking several values from a fixed list, each shown as a
/// removable tag in the field, with a label, helper text, and a status
/// message.
///
/// The field fills the width of its parent unless `customWidth` sets one, and
/// `size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
/// box height and picks the largest step that fits it. The box sits in a
/// [StratumFieldFrame], which draws the [label], the focus ring, and one
/// status message or the [helperText]. A tap, Enter, Space, or Down Arrow
/// opens the options as a list of checkbox rows that stays open while the user
/// ticks them. The tags follow the order of [value].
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
    this.loadingLabel,
    this.pickedCountLabel,
    this.removeLabel,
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

  /// The keys of a shortcut hint, drawn before the caret while no tag shows
  /// and the field is not loading; display only, bound to no key. Null draws
  /// none.
  final List<StratumKey>? shortcut;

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
          size: fit.step,
          builder: (context, state) => _buildField(
            context,
            state,
            fit.step,
            metrics,
            fit.height ?? metrics.height,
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
      sheetTitle: widget.label,
      child: DropdownTriggerSemantics(
        label: _extraLabel(context),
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
                  border: Border.fromBorderSide(look.border),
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
    // The Tab order runs the left item, the field, then the right item,
    // whatever the order of their rectangles.
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: StackLayout(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: FocusTraversalOrder(order: _fieldOrder, child: popup),
          ),
          _buildContent(context, look, step, metrics, height),
        ],
      ),
    );
  }

  bool get _hasLabel => widget.label != null && widget.label != '';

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

  bool _isDisabled(BuildContext context) => StratumDisabledScope.of(context);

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

  Widget _buildContent(
    BuildContext context,
    TagDropdownLook look,
    WidgetSize step,
    StratumDropdownMetrics metrics,
    double height,
  ) {
    final left = widget.leftItem;
    final right = widget.rightItem;
    // A prefix or a suffix fills the box's height, so the row stretches its
    // parts to the tallest one.
    final stretches =
        left is StratumTextInputLeftPrefix ||
        right is StratumTextInputRightSuffix;
    final align = stretches
        ? CrossAxisAlignment.stretch
        : CrossAxisAlignment.center;
    final itemMetrics = StratumTextInputMetrics.of(look.itemSize);
    final row = RowLayout(
      crossAxisAlignment: align,
      children: [
        if (left != null)
          FocusTraversalOrder(
            order: _leftOrder,
            child: TextInputItem.left(
              left,
              step: look.itemSize,
              metrics: itemMetrics,
            ),
          ),
        Expanded(
          child: _buildValueRow(
            context,
            look,
            step,
            metrics,
            height,
            align,
            hasLeftItem: left != null,
          ),
        ),
        if (right != null)
          FocusTraversalOrder(
            order: _rightOrder,
            child: TextInputItem.right(
              right,
              step: look.itemSize,
              metrics: itemMetrics,
            ),
          ),
      ],
    );
    return HitThrough(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: _ClipToWidth(
          child: stretches ? IntrinsicHeight(child: row) : row,
        ),
      ),
    );
  }

  /// The tags or the placeholder, the spinner or the required mark, and the
  /// caret, with the box's padding at the sides that hold no item.
  Widget _buildValueRow(
    BuildContext context,
    TagDropdownLook look,
    WidgetSize step,
    StratumDropdownMetrics metrics,
    double height,
    CrossAxisAlignment align, {
    required bool hasLeftItem,
  }) {
    final theme = StratumTheme.of(context);
    final picked = _picked;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: hasLeftItem ? 0 : metrics.horizontalPadding,
        end: metrics.horizontalPadding,
      ),
      child: RowLayout(
        crossAxisAlignment: align,
        children: [
          Expanded(
            child: picked.isEmpty
                ? _buildPlaceholder(context, look, metrics, height)
                : _buildTags(context, look, picked, metrics, height),
          ),
          if (widget.loading)
            _centered(_buildSpinner(context, look, metrics))
          else if (widget.isRequired && picked.isEmpty)
            _centered(_buildRequiredMark(context, look)),
          if (_showsShortcut(picked))
            _centered(_buildShortcut(context, look, metrics)),
          // The last part the field reads, so the count follows the tags.
          _centered(
            Semantics(
              label: picked.isEmpty ? null : _countLabel(context),
              child: _fadeWhenDisabled(
                context,
                look,
                StratumCaret(
                  customSize: metrics.iconSize,
                  customColor: theme.color.icon.defaults.secondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [child] at its own size, centered on the row's height.
  Widget _centered(Widget child) =>
      Center(widthFactor: 1, heightFactor: 1, child: child);

  bool _showsShortcut(List<StratumDropdownOption<T>> picked) =>
      (widget.shortcut?.isNotEmpty ?? false) &&
      picked.isEmpty &&
      !widget.loading;

  /// The keys as the subtle shortcut group at its smallest step; display
  /// only, so a screen reader skips it.
  Widget _buildShortcut(
    BuildContext context,
    TagDropdownLook look,
    StratumDropdownMetrics metrics,
  ) {
    final keys = Padding(
      padding: EdgeInsetsDirectional.only(end: metrics.shortcutEndPadding),
      child: ExcludeSemantics(
        child: StratumShortcutGroup(
          keys: widget.shortcut!,
          style: StratumShortcutStyle.subtle,
          size: WidgetSize.small,
        ),
      ),
    );
    return _fadeWhenDisabled(context, look, keys);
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

  /// The tags on one line, each as tall as the box so its remove button's tap
  /// area reaches the box's top and bottom edges, and taller with the tag when
  /// scaled text grows it.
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
    final target = TapTargetSize.currentMinimum.width;
    final gap = look.tagGap;
    final removeWord = widget.removeLabel;
    final tags = WrapLayout(
      maxRuns: 1,
      gap: gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      overflowBuilder: (context, hiddenCount) => _asTall(
        height,
        inset,
        gap,
        Semantics(
          label: labels.moreItemsPhrase(hiddenCount),
          excludeSemantics: true,
          child: StratumTag(
            label: '+$hiddenCount',
            size: look.tagSize,
            maxLines: 1,
          ),
        ),
      ),
      children: [
        for (final option in picked)
          _asTall(
            height,
            inset,
            gap,
            ExcludeFocus(
              child: StratumTag(
                label: option.label,
                size: look.tagSize,
                maxLines: 1,
                removeLabel: removeWord == null
                    ? null
                    : '$removeWord ${option.label}',
                closeMinimumTarget: target,
                onRemove: () => _setTicked(option.value, isTicked: false),
              ),
            ),
            key: ValueKey(option.value),
          ),
      ],
    );
    final shown = Listener(onPointerDown: _focusOnPress, child: tags);
    return _fadeWhenDisabled(context, look, shown);
  }

  /// [child] centered in a box at least [height] high, with [inset] above
  /// and below it, whose button's tap area may reach [gap] past its end into
  /// the space between tags.
  Widget _asTall(
    double height,
    double inset,
    double gap,
    Widget child, {
    Key? key,
  }) => CloseReachBox(
    key: key,
    maxReach: gap,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Center(
        widthFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: inset),
          child: child,
        ),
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
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: look.placeholderStyle,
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

/// Lays [child] out at least as wide as its narrowest width and clips it to
/// the width it is given, so a field too narrow for its parts cuts them at the
/// edge, as a text field does, instead of overflowing.
class _ClipToWidth extends SingleChildRenderObjectWidget {
  const new({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderClipToWidth();
}

class _RenderClipToWidth extends RenderProxyBox {
  BoxConstraints _childConstraints(BoxConstraints constraints) {
    if (!constraints.hasBoundedWidth) return constraints;
    final narrowest = child!.getMinIntrinsicWidth(double.infinity);
    final width = max(constraints.maxWidth, narrowest);
    return constraints.copyWith(minWidth: width, maxWidth: width);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    child!.getDryLayout(_childConstraints(constraints)),
  );

  @override
  void performLayout() {
    child!.layout(_childConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
    );
  }
}
