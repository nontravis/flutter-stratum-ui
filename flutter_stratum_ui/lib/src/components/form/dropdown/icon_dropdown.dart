import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_icon_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/ink_well/stratum_ink_well_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_ring.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_list.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown_look.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A light icon trigger that opens a list of options, for a quick view or
/// setting switch in a dense toolbar or table row.
///
/// The trigger hugs its icon and caret and stands 48, 40, or 32 px high by
/// `size`. The icon is decorative and never the name: [semanticLabel] names
/// what the list changes. A tap, Enter, Space, or Down Arrow opens the
/// options as a list of radio rows at least 200 px wide, and the trigger takes
/// its expanded fill while the list is open, with the caret still. A small
/// trigger takes a tap area of 24, 44, or 48 px by platform around its drawn
/// size.
///
/// ## Use when
///
/// - A dense toolbar or table row needs a list trigger and the icon is clear
///   in context
///
/// ## Don't use when
///
/// - The icon alone may not tell users what the list changes: use
///   `StratumTextDropdown`
/// - The choice is a form field that validates: use `StratumDropdown`
/// - The items run actions rather than set a value: open a `StratumPopupMenu`
///   from an icon button
///
/// ## Accessibility
///
/// - Tab reaches the trigger and shows the focus ring on any focus
/// - A screen reader reads [semanticLabel] and, after a comma, the key names
///   of [shortcut] while its caps show, with the expanded or collapsed state;
///   the icon and badge count are display only
/// - The trigger binds no key of [shortcut]; the scope that declares it runs
///   it
/// - A disabled trigger takes no focus and no tap and does not open
class StratumIconDropdown<T extends Object> extends StratumStatefulWidget {
  const new({
    super.key,
    required this.options,
    this.value,
    required this.icon,
    required this.semanticLabel,
    this.focusNode,
    this.badgeCount,
    this.shortcut,
    this.emptyLabel,
    this.menuStyle,
    this.useRootNavigator = true,
    this.style = StratumIconDropdownStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onChanged,
  }) : assert(
         semanticLabel != '',
         'A StratumIconDropdown needs a semanticLabel.',
       );

  /// The options the list offers, top to bottom.
  final List<StratumDropdownOption<T>> options;

  /// The value of the picked option, whose row the list marks and opens on;
  /// null or a value no option holds marks none.
  final T? value;

  /// The glyph the trigger shows; decorative, a screen reader skips it.
  final IconData icon;

  /// The name a screen reader reads for the trigger, such as "Sort by".
  final String semanticLabel;

  /// The trigger's focus; null makes the trigger keep its own.
  final FocusNode? focusNode;

  /// A count shown in a small badge after the icon; null shows none.
  final int? badgeCount;

  /// The shortcut whose resolved keys draw after the icon as a subtle small
  /// group, and whose key names end the trigger's name while the caps show;
  /// null shows none.
  ///
  /// A tap opens the list and never runs it, and the trigger binds no key.
  final StratumKeyboardShortcut? shortcut;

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

  /// How the box is filled and bordered.
  final StratumIconDropdownStyle style;

  /// Called with the value of an option the user picks, once per pick; a pick
  /// of the current value sends nothing.
  final ValueChanged<T>? onChanged;

  /// The trigger draws its own disabled look: the disabled fill, a tertiary
  /// caret, and a half-faded icon and badge.
  @override
  bool get dimsWhenDisabled => false;

  @override
  State<StratumIconDropdown<T>> createState() => _StratumIconDropdownState<T>();
}

class _StratumIconDropdownState<T extends Object>
    extends State<StratumIconDropdown<T>> {
  static const _insideRingStyle = StratumInkWellStyle(focus: insideFocusRing);

  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  final StratumOverlayController _listController = StratumOverlayController();
  bool _isHovered = false;

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  StratumDropdownOption<T>? get _picked =>
      dropdownPickedOption(options: widget.options, picked: widget.value);

  void _pick(T value) {
    if (value == widget.value) return;
    widget.onChanged?.call(value);
  }

  /// The popup opens the list from its own pointer and key handling; the tap
  /// surface only gives the trigger its focus, ring, and button role.
  void _ignoreTap() {}

  void _trackHover(bool isHovered) {
    if (isHovered == _isHovered) return;
    setState(() => _isHovered = isHovered);
  }

  @override
  Widget build(BuildContext context) {
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumDropdownMetrics.of(step).height,
      steps: _steps,
    );
    final labels = builtInLabelsOf(context);
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: StratumPopupMenu(
        triggerLabel: widget.semanticLabel,
        items: dropdownMenuItems(
          options: widget.options,
          picked: widget.value,
          onPick: _pick,
          emptyLabel: widget.emptyLabel ?? labels.noOptionsLabel,
          loading: false,
        ),
        size: fit.step,
        controller: _listController,
        initialFocusIndex: dropdownInitialFocusIndex(
          options: widget.options,
          picked: widget.value,
          loading: false,
        ),
        fitsWidestRow: true,
        menuStyle: widget.menuStyle,
        useRootNavigator: widget.useRootNavigator,
        child: ListenableBuilder(
          listenable: _listController,
          builder: (context, _) =>
              _buildTrigger(context, fit.step, fit.width, fit.height),
        ),
      ),
    );
  }

  Widget _buildTrigger(
    BuildContext context,
    WidgetSize step,
    double? width,
    double? height,
  ) {
    final tokens = StratumTheme.of(context);
    final isDisabled = StratumDisabledScope.of(context);
    final look = IconDropdownLook.resolve(
      context,
      style: widget.style,
      size: step,
      isExpanded: _listController.isOpen,
      isHovered: _isHovered,
      isDisabled: isDisabled,
    );
    final hint = ShortcutHint.of(
      context,
      widget.shortcut,
      componentDisabled: widget.disabled,
      ownAction: _ignoreTap,
    );
    final caps = hint.capsKeys;
    final trigger = ContainerLayout(
      style: WidgetStyle(
        width: width,
        minHeight: height ?? StratumDropdownMetrics.of(step).height,
        padding: look.padding,
        borderRadius: look.radius,
        backgroundColor: look.composedFill,
        border: look.border == BorderSide.none
            ? null
            : Border.fromBorderSide(look.border),
        animationStyle: context.reducesMotion
            ? AnimationStyle.noAnimation
            : tokens.animation.fast.copyWith(
                curve: Curves.easeInOutSine,
                reverseCurve: Curves.easeInOutSine,
              ),
      ),
      interaction: Interaction(
        onTap: _ignoreTap,
        disabled: widget.disabled,
        focusNode: widget.focusNode,
        disabledPressAnimation: true,
        onHover: _trackHover,
        customStyle: _insideRingStyle,
      ),
      child: Semantics(
        value: _picked?.label,
        child: ExcludeSemantics(
          child: RowLayout(
            mainAxisSize: MainAxisSize.min,
            gap: look.gap,
            children: [
              _fadedWhenDisabled(
                context,
                look,
                Icon(
                  widget.icon,
                  size: look.iconSize,
                  color: tokens.color.icon.defaults.secondary,
                ),
              ),
              if (widget.badgeCount != null)
                _fadedWhenDisabled(
                  context,
                  look,
                  StratumBadge(
                    label: '${widget.badgeCount}',
                    variant: StratumBadgeVariant.subtle,
                    color: StratumBadgeColor.black,
                    size: WidgetSize.small,
                  ),
                ),
              if (caps != null)
                StratumDisabled(
                  disabled: hint.capsDimmed,
                  child: StratumShortcutGroup(
                    keys: caps,
                    style: StratumShortcutStyle.subtle,
                    size: WidgetSize.small,
                  ),
                ),
              StratumCaret(
                customSize: look.caretSize,
                customColor: isDisabled
                    ? tokens.color.icon.defaults.tertiary
                    : tokens.color.icon.defaults.secondary,
              ),
            ],
          ),
        ),
      ),
    );
    return ShownShortcutReporter(
      id: hint.shownId,
      keyPhrase: hint.keyPhrase,
      child: trigger,
    );
  }

  /// [child] at the look's icon opacity while the trigger is disabled and no
  /// ancestor already fades it.
  Widget _fadedWhenDisabled(
    BuildContext context,
    IconDropdownLook look,
    Widget child,
  ) {
    final fades =
        StratumDisabledScope.of(context) && !StratumDisabled.fadesOf(context);
    return fades ? Opacity(opacity: look.iconOpacity, child: child) : child;
  }
}
