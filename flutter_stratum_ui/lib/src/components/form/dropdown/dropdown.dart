import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart'
    show HitThrough;
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_lead.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTargetHost, fieldBoxHeight, minFieldHeight;
import 'package:flutter_stratum_ui/src/components/form/common/lead_clip.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_caret.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_list.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_look.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_trigger_semantics.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A form field for picking one value from a fixed list, with a label, helper
/// text, and a status message.
///
/// The field fills the width of its parent unless `customWidth` sets one, and
/// `size` picks the Figma step: 48, 40, or 32 px high. `customHeight` sets the
/// box height, at least 24 px, and picks the largest step that fits it. The box
/// sits in a [StratumFieldFrame], which draws the [label], the focus ring,
/// and one status message or the [helperText]. A tap, Enter, Space, or Down
/// Arrow opens the options as a list of radio rows, and the field keeps its
/// focused look while the list is open.
///
/// The border paints 1 px outside the box, except a shaded box at rest or
/// disabled, so give a clipping parent, such as a list row or a table cell,
/// 1 px of room on each side.
///
/// ## Use when
///
/// - A form asks for one option out of a fixed list, such as a country
///
/// ## Don't use when
///
/// - The user types to filter the list: use a combobox
/// - The items run actions rather than set a value: use a popup menu
///
/// ## Accessibility
///
/// - Tab reaches the field and shows the focus ring on any focus
/// - A screen reader reads one menu button with the field's name, the picked
///   label as its value, and whether the list is open; the field needs a
///   [label] or a [semanticLabel]
/// - While the caps of [shortcut] show, the field's name ends with their key
///   names; the field binds no key, and the scope that declares it runs it
/// - A disabled field takes no focus and no tap and does not open
class StratumDropdown<T extends Object> extends StratumStatefulWidget {
  const new({
    super.key,
    required this.options,
    this.value,
    this.focusNode,
    this.placeholder,
    this.label,
    this.semanticLabel,
    this.helperText,
    this.errorText,
    this.warningText,
    this.successText,
    this.isRequired = false,
    this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    this.shortcut,
    this.autofocus = false,
    this.emptyLabel,
    this.menuStyle,
    this.useRootNavigator = true,
    this.loadingLabel,
    this.clearButtonLabel,
    this.isClearable = false,
    this.style = StratumFieldStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    super.loading,
    this.onChanged,
    this.onCleared,
  }) : assert(
         (label != null && label != '') ||
             (semanticLabel != null && semanticLabel != ''),
         'A StratumDropdown needs a label or a semanticLabel.',
       ),
       assert(
         customHeight == null || customHeight >= minFieldHeight,
         'customHeight must be at least $minFieldHeight.',
       );

  /// The options the list offers, top to bottom.
  final List<StratumDropdownOption<T>> options;

  /// The value of the picked option; null or a value no option holds shows the
  /// [placeholder].
  final T? value;

  /// The field's focus; null makes the field keep its own.
  final FocusNode? focusNode;

  /// A prompt shown while no option is picked, such as "Select a country";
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

  /// An icon content drawn at the start of the box as a decorative Icon; a
  /// screen reader skips it, and it takes no focus, hover, or tap.
  final StratumIconContent? lead;

  /// How the [lead] draws its box: no fill, a brand tint, or a solid fill.
  final StratumIconStyle leadStyle;

  /// The shortcut whose resolved keys draw before the caret while no value is
  /// picked and the field is not loading, and whose key names end the field's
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

  /// The clear button's name for a screen reader, before the field's name;
  /// null takes the built-in "Clear".
  final String? clearButtonLabel;

  /// Whether a clear button empties the value while an option is picked.
  final bool isClearable;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  /// Called with the value of an option the user picks, once per pick; a pick
  /// of the current value sends nothing.
  ///
  /// The clear button sends null.
  final ValueChanged<T?>? onChanged;

  /// Called after the clear button sends null to [onChanged].
  final VoidCallback? onCleared;

  @override
  bool get dimsWhenDisabled => false;

  @override
  State<StratumDropdown<T>> createState() => _StratumDropdownState<T>();
}

class _StratumDropdownState<T extends Object>
    extends State<StratumDropdown<T>> {
  static const _requiredMark = '✱';
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  FocusNode? _ownFocusNode;
  final StratumOverlayController _listController = StratumOverlayController();

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void dispose() {
    _ownFocusNode?.dispose();
    _listController.dispose();
    super.dispose();
  }

  StratumDropdownOption<T>? get _picked =>
      dropdownPickedOption(options: widget.options, picked: widget.value);

  void _pick(T value) {
    if (value == widget.value) return;
    widget.onChanged?.call(value);
  }

  void _focusOnPress(PointerDownEvent event) => _focusNode.requestFocus();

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
          labelSize: WidgetSize.medium,
          builder: (context, state) => _buildTrigger(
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

  /// The box as the trigger of the list, so the field's frame sees the focus
  /// of the open list as its own and keeps the focused look.
  Widget _buildTrigger(
    BuildContext context,
    StratumFieldFrameState state,
    WidgetSize step,
    StratumDropdownMetrics metrics,
    double height,
    ShortcutHint hint,
  ) {
    final labels = builtInLabelsOf(context);
    final popup = StratumPopupMenu(
      triggerLabel: _name,
      busyLabel: widget.loadingLabel ?? labels.loadingLabel,
      items: dropdownMenuItems(
        options: widget.options,
        picked: widget.value,
        onPick: _pick,
        emptyLabel: widget.emptyLabel ?? labels.noOptionsLabel,
        loading: widget.loading,
      ),
      size: step,
      controller: _listController,
      initialFocusIndex: dropdownInitialFocusIndex(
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
        value: _picked?.label,
        isRequired: widget.isRequired,
        child: Focus(
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          child: Listener(
            onPointerDown: _focusOnPress,
            child: MouseRegion(
              cursor: StratumDisabledScope.of(context)
                  ? SystemMouseCursors.forbidden
                  : WidgetStateMouseCursor.adaptiveClickable.resolve(
                      const <WidgetState>{},
                    ),
              child: _buildBox(context, state, metrics, step, height, hint),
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
    if (!widget.isClearable) return trigger;
    // The clear button sits beside the popup, never inside it, so a press on
    // it never opens the list.
    return FieldTargetHost(
      child: StackLayout(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          trigger,
          if (_showsClear(context))
            _buildClearButton(context, step, metrics, height),
        ],
      ),
    );
  }

  /// Whether the clear button shows: the field is clearable and holds a
  /// picked option, is not loading, and is not disabled.
  bool _showsClear(BuildContext context) =>
      widget.isClearable &&
      _picked != null &&
      !widget.loading &&
      !_isDisabled(context);

  /// The clear button at the end of the box, left of the caret, over the
  /// space [_buildBox] keeps for it.
  Widget _buildClearButton(
    BuildContext context,
    WidgetSize step,
    StratumDropdownMetrics metrics,
    double height,
  ) {
    final name = _name;
    final clearLabel =
        widget.clearButtonLabel ?? builtInLabelsOf(context).clearLabel;
    return Positioned.fill(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            end: metrics.endPadding + dropdownCaretBox + metrics.clearInset,
          ),
          // The button shares the press with the popup below, and claims it.
          child: HitThrough(
            child: ClearButton(
              label: '$clearLabel $name',
              size: step,
              side: metrics.clearSide,
              glyphSize: metrics.clearGlyphSize,
              boxHeight: height,
              onPressed: _clear,
            ),
          ),
        ),
      ),
    );
  }

  /// Empties the value and keeps focus on the field before the app hears of
  /// it, so a focus move in [StratumDropdown.onCleared] wins.
  void _clear() {
    _focusNode.requestFocus();
    widget.onChanged?.call(null);
    widget.onCleared?.call();
  }

  Widget _buildBox(
    BuildContext context,
    StratumFieldFrameState state,
    StratumDropdownMetrics metrics,
    WidgetSize step,
    double height,
    ShortcutHint hint,
  ) {
    final theme = StratumTheme.of(context);
    final picked = _picked;
    final look = DropdownLook.resolve(
      context,
      style: widget.style,
      size: step,
      state: _lookState(state),
      isFilled: picked != null,
      hasLead: widget.lead != null,
      boxHeight: height,
    );
    return ContainerLayout(
      style: WidgetStyle(
        backgroundColor: look.composedFill,
        border: Border.fromBorderSide(
          look.border.copyWith(strokeAlign: _borderAlign(state)),
        ),
        borderRadius: look.radius,
        minHeight: height,
        alignment: AlignmentDirectional.centerStart,
        // The space above and below belongs to the text alone, so a part taller
        // than the text, the caret's 24 px box, never grows the box.
        padding: look.inputPadding.copyWith(top: 0, bottom: 0),
        animationStyle: state.animationStyle.copyWith(
          curve: Curves.easeInOutSine,
        ),
      ),
      child: RowLayout(
        children: [
          Expanded(
            child: _buildLeadAndText(context, look, metrics, step, picked),
          ),
          if (widget.loading)
            _buildSpinner(context, look, metrics)
          else if (widget.isRequired && picked == null)
            _buildRequiredMark(context, look, metrics),
          if (_showsShortcut(hint)) _buildShortcut(hint, metrics),
          if (_showsClear(context))
            SizedBox(width: metrics.clearSide + metrics.clearInset),
          StratumCaret(
            customSize: dropdownCaretBox,
            customColor: _caretInk(context, theme),
          ),
        ],
      ),
    );
  }

  /// The caret's ink: the tertiary one is the whole disabled look, unless a
  /// disabled component above fades it, which then takes the usual ink.
  Color _caretInk(BuildContext context, StratumTheme theme) {
    final ink = theme.color.icon.defaults;
    final isDimmedHere =
        _isDisabled(context) && !StratumDisabled.fadesOf(context);
    return isDimmedHere ? ink.tertiary : ink.secondary;
  }

  /// Where the box border sits: a shaded box keeps it inside until a status
  /// shows, as the design draws the dropdown, else the frame's.
  double _borderAlign(StratumFieldFrameState state) =>
      widget.style == StratumFieldStyle.shaded && state.status == null
      ? BorderSide.strokeAlignInside
      : state.borderAlign;

  /// The look state of the frame's: disabled, else the status message, else
  /// focused (the open list included), else hovered.
  DropdownLookState _lookState(StratumFieldFrameState state) {
    if (state.isDisabled) return DropdownLookState.disabled;
    return switch (state.status) {
      StratumFieldStatus.error => DropdownLookState.negative,
      StratumFieldStatus.warning => DropdownLookState.warning,
      StratumFieldStatus.success => DropdownLookState.positive,
      null when state.isFocused => DropdownLookState.focused,
      null when state.isHovered => DropdownLookState.hovered,
      null => DropdownLookState.normal,
    };
  }

  /// Whether the field is disabled: its own `disabled`, or a disabled
  /// component above it; the build reads it above the base's own scope.
  bool _isDisabled(BuildContext context) =>
      widget.disabled || StratumDisabledScope.of(context);

  /// [child] at the look's disabled opacity while the field is disabled and
  /// no disabled component above already fades it.
  Widget _fadeWhenDisabled(
    BuildContext context,
    DropdownLook look,
    Widget child,
  ) {
    final fades = _isDisabled(context) && !StratumDisabled.fadesOf(context);
    return fades ? Opacity(opacity: look.partOpacity, child: child) : child;
  }

  /// The value, behind the lead when one shows: the value gives way first,
  /// and the lead clips only once the value has nothing left.
  Widget _buildLeadAndText(
    BuildContext context,
    DropdownLook look,
    StratumDropdownMetrics metrics,
    WidgetSize step,
    StratumDropdownOption<T>? picked,
  ) {
    final text = _buildText(look, metrics, picked);
    final lead = widget.lead;
    if (lead == null) return text;
    return LeadClip(
      least: fieldLeadSide(step) + metrics.iconEndPadding,
      child: RowLayout(
        children: [
          _buildLead(context, look, metrics, step, lead),
          Expanded(child: text),
        ],
      ),
    );
  }

  Widget _buildText(
    DropdownLook look,
    StratumDropdownMetrics metrics,
    StratumDropdownOption<T>? picked,
  ) {
    final text = picked?.label ?? widget.placeholder;
    if (text == null) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          end: metrics.itemGap,
          top: look.inputPadding.top,
          bottom: look.inputPadding.bottom,
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: look.valueStyle,
        ),
      ),
    );
  }

  Widget _buildLead(
    BuildContext context,
    DropdownLook look,
    StratumDropdownMetrics metrics,
    WidgetSize step,
    StratumIconContent lead,
  ) {
    final slot = ExcludeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: metrics.iconEndPadding),
        child: FieldLead(
          content: lead,
          style: widget.leadStyle,
          fieldStep: step,
        ),
      ),
    );
    return _fadeWhenDisabled(context, look, slot);
  }

  /// Whether the box leaves room for the caps: no value is picked and the
  /// field is not loading.
  bool get _leavesRoomForCaps => _picked == null && !widget.loading;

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

  /// What the trigger's node reads after the frame's label: the screen-reader
  /// name of a field with no label, then the busy words while it loads. The
  /// arc adds no node, so nothing is announced when it comes or goes.
  String? _extraLabel(BuildContext context) {
    final busy = widget.loadingLabel ?? builtInLabelsOf(context).loadingLabel;
    final parts = [
      if (!_hasLabel) widget.semanticLabel ?? '',
      if (widget.loading) busy,
    ];
    return parts.isEmpty ? null : parts.join('\n');
  }

  Widget _buildSpinner(
    BuildContext context,
    DropdownLook look,
    StratumDropdownMetrics metrics,
  ) {
    final arc = Padding(
      padding: EdgeInsetsDirectional.only(end: metrics.spinnerEndPadding),
      child: StratumSpinnerIndeterminate(customSize: metrics.spinnerSize),
    );
    return _fadeWhenDisabled(context, look, arc);
  }

  Widget _buildRequiredMark(
    BuildContext context,
    DropdownLook look,
    StratumDropdownMetrics metrics,
  ) {
    final mark = ExcludeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          end: metrics.requiredMarkEndPadding,
        ),
        child: Text(
          _requiredMark,
          style: metrics.requiredMarkStyle
              .build(context)
              .copyWith(
                color: StratumTheme.of(context).color.text.defaults.secondary,
              ),
        ),
      ),
    );
    return _fadeWhenDisabled(context, look, mark);
  }
}
