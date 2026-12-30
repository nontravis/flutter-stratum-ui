import 'package:flutter/rendering.dart' show RenderProxyBox;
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
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_text_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/ink_well/stratum_ink_well_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/text_dropdown_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/held_focus_ring.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_lead.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_ring.dart';
import 'package:flutter_stratum_ui/src/components/form/common/lead_clip.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown_list.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown_look.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A light text trigger that shows the picked option's label and opens a list
/// of options, for a quick filter, sort, or view switch.
///
/// The trigger hugs its text and caret and stands 48, 40, or 32 px high by
/// `size`. It carries no label, helper text, or status message; a form field
/// takes `StratumDropdown`. A tap, Enter, Space, or Down Arrow opens the
/// options as a list of radio rows at least 200, 180, or 160 px wide by
/// `size`, 200 px on iOS and Android, and the trigger takes its expanded fill
/// while the list is open, with the caret still. A small trigger takes a tap
/// area of 24, 44, or 48 px by platform around its drawn size.
///
/// ## Use when
///
/// - A toolbar or list header lets the user narrow a list, change its sort
///   order, or switch a view
///
/// ## Don't use when
///
/// - The choice is a form field that validates: use `StratumDropdown`
/// - Only an icon fits: use `StratumIconDropdown`
///
/// ## Accessibility
///
/// - Tab reaches the trigger and shows the focus ring on any focus
/// - A screen reader reads [semanticLabel] and, after a comma, the key names
///   of [shortcut] while its caps show, with the expanded or collapsed state;
///   the badge count is display only
/// - The trigger binds no key of [shortcut]; the scope that declares it runs
///   it
/// - A disabled trigger takes no focus and no tap and does not open
class StratumTextDropdown<T extends Object> extends StratumStatefulWidget {
  const new({
    super.key,
    required this.options,
    this.value,
    required this.semanticLabel,
    this.placeholder,
    this.focusNode,
    this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    this.badgeCount,
    this.shortcut,
    this.emptyLabel,
    this.menuStyle,
    this.useRootNavigator = true,
    this.style = StratumTextDropdownStyle.ghost,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onChanged,
  }) : assert(
         semanticLabel != '',
         'A StratumTextDropdown needs a semanticLabel.',
       );

  /// The options the list offers, top to bottom.
  final List<StratumDropdownOption<T>> options;

  /// The value of the picked option; null or a value no option holds shows the
  /// [placeholder].
  final T? value;

  /// The name a screen reader reads for the trigger, such as "Sort by".
  final String semanticLabel;

  /// The text shown while no option is picked, such as "Select"; never a real
  /// option.
  final String? placeholder;

  /// The trigger's focus; null makes the trigger keep its own.
  final FocusNode? focusNode;

  /// An icon content drawn before the text as a decorative Icon; a screen
  /// reader skips it, and it takes no focus, hover, or tap.
  final StratumIconContent? lead;

  /// How the [lead] draws its box: no fill, a brand tint, or a solid fill.
  final StratumIconStyle leadStyle;

  /// A count shown in a small badge after the text; null shows none.
  final int? badgeCount;

  /// The shortcut whose resolved keys draw after the text as a subtle small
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
  final StratumTextDropdownStyle style;

  /// Called with the value of an option the user picks, once per pick; a pick
  /// of the current value sends nothing.
  final ValueChanged<T>? onChanged;

  @override
  WidgetSize resolveDefaultSize(BuildContext context) =>
      size ??
      TextDropdownSizeScope.maybeOf(context) ??
      super.resolveDefaultSize(context);

  @override
  State<StratumTextDropdown<T>> createState() => _StratumTextDropdownState<T>();
}

class _StratumTextDropdownState<T extends Object>
    extends State<StratumTextDropdown<T>> {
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
    final look = TextDropdownLook.resolve(
      context,
      style: widget.style,
      size: step,
      isExpanded: _listController.isOpen,
      isHovered: _isHovered,
      isDisabled: StratumDisabledScope.of(context),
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
        backgroundColor: look.fill,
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
        tapTargetSize: TextDropdownSizeScope.tapTargetSizeOf(context),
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
              Flexible(child: _buildLeadAndText(look, step)),
              if (widget.badgeCount != null)
                StratumBadge(
                  label: '${widget.badgeCount}',
                  variant: StratumBadgeVariant.subtle,
                  color: StratumBadgeColor.black,
                  size: WidgetSize.small,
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
              SizedBox(
                width: look.caretWidth,
                height: look.caretSize,
                child: OverflowBox(
                  minWidth: look.caretSize,
                  maxWidth: look.caretSize,
                  child: StratumCaret(
                    customSize: look.caretSize,
                    customColor: tokens.color.icon.defaults.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return ShownShortcutReporter(
      id: hint.shownId,
      keyPhrase: hint.keyPhrase,
      child: HeldFocusRing(isHeld: hint.isPressed, child: trigger),
    );
  }

  /// The label, behind the lead when one shows: the label gives way first,
  /// and the lead clips only once the label has nothing left.
  Widget _buildLeadAndText(TextDropdownLook look, WidgetSize step) {
    final lead = widget.lead;
    if (lead == null) return _buildText(look);
    return LeadClip(
      least: fieldLeadSide(step) + look.gap,
      child: RowLayout(
        mainAxisSize: MainAxisSize.min,
        gap: look.gap,
        children: [
          FieldLead(content: lead, style: widget.leadStyle, fieldStep: step),
          Flexible(child: _buildText(look)),
        ],
      ),
    );
  }

  Widget _buildText(TextDropdownLook look) {
    final text = _picked?.label ?? widget.placeholder;
    if (text == null) return const SizedBox.shrink();
    return _EllipsisFloor(
      floor: _ellipsisWidth(look.textStyle),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: look.textStyle,
      ),
    );
  }

  double _ellipsisWidth(TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: '\u2026', style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

/// Reports [floor], the width of an ellipsis, as the narrowest its label
/// shrinks to, where the text alone reports its longest word, so a row that
/// squeezes the label knows how far it can go.
class _EllipsisFloor extends SingleChildRenderObjectWidget {
  const new({required this.floor, required super.child});

  final double floor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEllipsisFloor(floor);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderEllipsisFloor renderObject,
  ) => renderObject.floor = floor;
}

class _RenderEllipsisFloor extends RenderProxyBox {
  new(this._floor);

  double _floor;
  set floor(double value) {
    if (_floor == value) return;
    _floor = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _floor;
}
