import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_hint.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/bent_radius.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/hover_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart'
    show menuMoreButtonSide;
import 'package:flutter_stratum_ui/src/components/control/menu/menu_row_badge_line.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_row_split.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The opacity of a disabled row's label.
const double _disabledLabelOpacity = 0.4;

/// The opacity of a disabled plain row's description.
const double _disabledDescriptionOpacity = 0.7;

/// The opacity of a destructive row's description outside high contrast, and of
/// a disabled destructive medium row's.
const double _destructiveDescriptionOpacity = 0.6;

/// The opacity of a disabled destructive row's description, except at medium.
const double _disabledDestructiveDescriptionOpacity = 0.4;

/// The inset above and below a group heading's right slot.
const double _rightInset = 8;

/// The opacity of a disabled row's lead, badge, shortcut, and caret.
const double _disabledPartOpacity = 0.5;

/// The least height of a group heading with a submenu on a touch platform.
const double _pressableHeadingMinHeight = 48;

/// The step of a group heading's lead, one for every row size.
const WidgetSize _headingLeadStep = WidgetSize.medium;

/// The side of the caret that opens a submenu.
const double _caretSide = 16;

/// The size step Figma draws for [size]; the undrawn sizes take the nearest.
WidgetSize _menuControlSize(WidgetSize size) => switch (size) {
  WidgetSize.extraTiny ||
  WidgetSize.tiny ||
  WidgetSize.small => WidgetSize.small,
  WidgetSize.medium => WidgetSize.medium,
  WidgetSize.large ||
  WidgetSize.huge ||
  WidgetSize.extraHuge => WidgetSize.large,
};

/// The size step Figma draws a row's badge at, for a row drawn at [drawn]: a
/// group heading's badge is medium down to medium and a pressable row's only
/// at large.
WidgetSize _menuBadgeSize(WidgetSize drawn, {required bool isHeading}) =>
    switch (drawn) {
      WidgetSize.large => WidgetSize.medium,
      WidgetSize.medium when isHeading => WidgetSize.medium,
      _ => WidgetSize.small,
    };

void _ignoreChange(Object? _) {}

void _ignorePress() {}

/// The control a selection row nests.
enum _SelectionKind { checkbox, radio, toggle }

/// The parts every kind of row shares, read from the row's item.
class _RowParts {
  const new({
    required this.label,
    this.description,
    this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    this.badge,
    this.shortcut,
    this.hasSubmenu = false,
    this.hasMorePopover = false,
    this.isDestructive = false,
    required this.disabled,
    required this.loading,
    this.onTap,
    this.onContentTap,
    this.selection,
    this.value = false,
  });

  /// The parts of [item], an action, checkbox, radio, or toggle row, or a group
  /// heading, which draws its right slot itself; with [isInert] an action row
  /// reads as disabled.
  static _RowParts of(StratumMenuItem item, {bool isInert = false}) =>
      switch (item) {
        StratumMenuItemAction() => _RowParts(
          label: item.label,
          description: item.description,
          lead: item.lead,
          leadStyle: item.leadStyle,
          badge: item.badge,
          shortcut: item.shortcut,
          hasSubmenu: item.submenu != null,
          hasMorePopover: item.morePopover != null,
          isDestructive: item.isDestructive,
          disabled: item.disabled || isInert,
          loading: item.loading,
          onTap: item.onPressed,
        ),
        StratumMenuItemCheckbox(
          :final onChanged,
          :final onContentPressed,
          :final value,
        ) =>
          _RowParts(
            label: item.label,
            description: item.description,
            lead: item.lead,
            leadStyle: item.leadStyle,
            badge: item.badge,
            shortcut: item.shortcut,
            disabled: item.disabled,
            loading: item.loading,
            onTap: onChanged == null ? null : () => onChanged(!value),
            onContentTap: onContentPressed,
            selection: _SelectionKind.checkbox,
            value: value,
          ),
        StratumMenuItemRadio(
          :final onChanged,
          :final onContentPressed,
          :final value,
        ) =>
          _RowParts(
            label: item.label,
            description: item.description,
            lead: item.lead,
            leadStyle: item.leadStyle,
            badge: item.badge,
            shortcut: item.shortcut,
            disabled: item.disabled,
            loading: item.loading,
            onTap: onChanged == null ? null : () => onChanged(true),
            onContentTap: onContentPressed,
            selection: _SelectionKind.radio,
            value: value,
          ),
        StratumMenuItemToggle(
          :final onChanged,
          :final onContentPressed,
          :final value,
        ) =>
          _RowParts(
            label: item.label,
            description: item.description,
            lead: item.lead,
            leadStyle: item.leadStyle,
            badge: item.badge,
            shortcut: item.shortcut,
            disabled: item.disabled,
            loading: item.loading,
            onTap: onChanged == null ? null : () => onChanged(!value),
            onContentTap: onContentPressed,
            selection: _SelectionKind.toggle,
            value: value,
          ),
        StratumMenuItemGroupHeading() => _RowParts(
          label: item.label,
          lead: item.lead,
          leadStyle: item.leadStyle,
          badge: item.badge,
          hasSubmenu: item.submenu != null,
          hasMorePopover: item.morePopover != null,
          disabled: false,
          loading: false,
        ),
        _ => throw ArgumentError.value(item, 'item', 'Not a drawn row kind'),
      };

  final String label;
  final String? description;
  final StratumIconContent? lead;
  final StratumIconStyle leadStyle;
  final StratumMenuItemBadge? badge;
  final StratumKeyboardShortcut? shortcut;
  final bool hasSubmenu;
  final bool hasMorePopover;
  final bool isDestructive;
  final bool disabled;
  final bool loading;

  /// Runs on a press; null leaves the row with no press.
  final VoidCallback? onTap;

  /// Runs on a press of the text side; null leaves the row whole.
  final VoidCallback? onContentTap;

  /// Whether the control and the text are two press targets.
  bool get isSplit => onContentTap != null;

  /// The control a checkbox, radio, or toggle row nests; null on an action.
  final _SelectionKind? selection;

  /// The press action that keeps a shortcut from running on a press: [onTap],
  /// else one that does nothing for a row whose press means something else (a
  /// selection or a submenu); null for an action row a shortcut may run.
  VoidCallback? get ownAction =>
      onTap ?? (selection != null || hasSubmenu ? _ignorePress : null);

  /// Whether [hint] leaves the row inert: nothing runs on a press. A row with
  /// a more popover never is, as its more button stays reachable, and a
  /// loading row never is, as busy wins.
  bool isInertFor(ShortcutHint hint) =>
      hint.isInert && !hasMorePopover && !loading;

  /// What the row draws, reads, and runs for its shortcut at [context]; with
  /// [readsPress], also whether its keys ran it, which rebuilds [context].
  ShortcutHint hintAt(BuildContext context, {bool readsPress = false}) =>
      ShortcutHint.of(
        context,
        shortcut,
        componentDisabled: disabled,
        ownAction: ownAction,
        readsPress: readsPress,
      );

  /// Whether the nested control is on.
  final bool value;
}

/// One row of a menu, drawn as an action, a destructive action, a checkbox, a
/// radio, a toggle, a group heading, a divider, a text field, or a slot.
///
/// Reads every nested part's size from [size], so no nested style is exposed.
/// A selection row nests its control as a picture: the row's one tap surface
/// takes the press and the focus, and the control takes neither. A checkbox or
/// radio row draws its control, then its lead, then its text. With a content
/// callback a selection row is split: a line stands between its control and its
/// text, and each side is a tap surface with its own focus, tint, and ring.
///
/// A group heading with no submenu and a divider build with no focus node, so
/// arrow traversal passes over them. A heading with a submenu is one tap
/// surface with the fills and ring of an action row, in the heading's own look.
///
/// A row with a shortcut that a scope above declares draws its resolved caps,
/// ends its name with their key names, and binds no key. An action row with
/// no press action of its own runs the shortcut on a press, and is inert while
/// the shortcut cannot run.
///
/// Internal: no barrel exports this file, so it changes with no deprecation.
class MenuItemRow extends StratumStatelessWidget {
  const new({
    super.key,
    required this.item,
    this.focusNode,
    @internal this.contentFocusNode,
    this.moreButton,
    this.isInMenu = false,
    this.isExpanded,
    @internal this.isHighlighted,
    @internal this.forcedState,
    @internal this.isSelected,
    @internal this.drawsFocusRing = true,
    @internal this.drawsContentFocusRing = true,
    required WidgetSize size,
    this.onPressed,
    this.onHover,
    @internal this.onContentPressed,
    @internal this.onContentHover,
  }) : _step = size;

  /// The row to draw.
  final StratumMenuItem item;

  /// Runs after the row's own press action, on every press of an enabled
  /// row, or of the control side of a split one; null adds nothing.
  final VoidCallback? onPressed;

  /// The focus node of the row's tap surface, so the list around it can move
  /// focus to the row; null leaves the surface its own. Passed only to a row
  /// that [takesFocus]. A split row gives it to its control side.
  final FocusNode? focusNode;

  /// Called with true as the pointer enters the row and false as it leaves.
  final ValueChanged<bool>? onHover;

  /// Runs after the item's own content callback, on every press of the text
  /// side of a split row; null adds nothing.
  final VoidCallback? onContentPressed;

  /// The focus node of the text side of a split row; null leaves the surface
  /// its own.
  final FocusNode? contentFocusNode;

  /// Called with true as the pointer enters the text side of a split row and
  /// false as it leaves; [onHover] then reports the control side alone.
  final ValueChanged<bool>? onContentHover;

  /// Whether the text side of a split row draws its focus ring when the
  /// keyboard drives focus, as [drawsFocusRing] is for the control side.
  final bool drawsContentFocusRing;

  /// The more button an action row or a group heading draws at its end, which
  /// the list builds so it can move focus to it; null draws none. Both draw it
  /// before the caret of their submenu. An action row leaves the button's tap
  /// area to grow over its own height, so the button never makes it taller; a
  /// heading grows around its line on iOS and Android until the tap area fits
  /// inside it.
  final Widget? moreButton;

  /// Whether a menu's semantics hold the row, which then reads by a menu role
  /// as the framework requires of one; false reads a row that stands alone as
  /// a plain tap target.
  final bool isInMenu;

  /// Whether the submenu the row opens is open; null for a row with no
  /// submenu, which reports no expanded state.
  final bool? isExpanded;

  /// Whether a list that keeps focus elsewhere highlights the row: true draws
  /// the hover tint, and the focus ring the row draws once focused while the
  /// keyboard drives focus, false draws the row at rest even under the
  /// pointer; null leaves the look to the pointer and focus. Does nothing on a
  /// split row, which no such list draws.
  final bool? isHighlighted;

  /// The hovered or pressed look a pressable row draws with no pointer on it,
  /// for a page that shows each state; null, or any other state, leaves the
  /// look to the pointer. Does nothing on a split row.
  final FullWidgetState? forcedState;

  /// Whether the row draws its focus ring when the keyboard drives focus; a
  /// list sets it false while the pointer moved the highlight or focus, so
  /// a hovered row draws its hover fill alone.
  final bool drawsFocusRing;

  /// Whether the row reads as selected, for a list whose rows are options; the
  /// row then reports `selected` in place of `checked` or its menu role. Null
  /// keeps the row's own reading. Does nothing on a split row.
  final bool? isSelected;

  final WidgetSize _step;

  /// Whether the row for [item] takes focus at [context]: a pressable row
  /// that is neither disabled nor loading, and not inert. A heading with no
  /// submenu, a divider, and a text field take none.
  ///
  /// An action row with a shortcut and no press action of its own is inert
  /// while no scope above [context] can run the shortcut.
  static bool takesFocus(StratumMenuItem item, BuildContext context) {
    if (item is StratumMenuItemSlot) {
      return !item.disabled && item.onPressed != null;
    }
    if (item is StratumMenuItemGroupHeading) return item.submenu != null;
    if (item is StratumMenuItemDivider || item is StratumMenuItemTextField) {
      return false;
    }
    final row = _RowParts.of(item);
    return !row.disabled &&
        !row.loading &&
        !row.isInertFor(row.hintAt(context));
  }

  /// Whether [item] is a checkbox, radio, or toggle row with a content
  /// callback, which draws its control and its text as two press targets.
  static bool isSplit(StratumMenuItem item) => switch (item) {
    StratumMenuItemCheckbox(:final onContentPressed) ||
    StratumMenuItemRadio(:final onContentPressed) ||
    StratumMenuItemToggle(:final onContentPressed) => onContentPressed != null,
    _ => false,
  };

  /// Whether [item] draws as a loading row.
  static bool isLoading(StratumMenuItem item) => switch (item) {
    StratumMenuItemAction(:final loading) ||
    StratumMenuItemCheckbox(:final loading) ||
    StratumMenuItemRadio(:final loading) ||
    StratumMenuItemToggle(:final loading) => loading,
    _ => false,
  };

  /// The height this row draws at [width], read from the row's own sizes and
  /// text rather than by laying it out; null for a row with a part this does
  /// not measure: a loading row, a split row, a badge, a shortcut, a submenu, a
  /// more button, or a kind other than action, checkbox, radio, or toggle.
  ///
  /// A list that knows its row heights scrolls to any row at once.
  double? measureHeight(
    BuildContext context,
    double width, {
    double? labelHeight,
  }) {
    final row = _measuredParts(context);
    if (row == null) return null;
    final theme = StratumTheme.of(context);
    final padding = _paddingOf(theme);
    final lead = row.lead == null ? 0.0 : _slotSide + theme.space.xs4;
    final leadingControlWidth = _leadingControlWidthOf(theme, row.selection);
    final leadingControl = switch (row.selection) {
      _SelectionKind.checkbox =>
        StratumCheckboxMetrics.of(_drawn).side + _boxPaddingOf(theme).vertical,
      _SelectionKind.radio =>
        StratumRadioMetrics.of(_drawn).side + _boxPaddingOf(theme).vertical,
      _ => 0.0,
    };
    final toggle = row.selection == _SelectionKind.toggle
        ? StratumToggleMetrics.of(_drawn).height +
              _togglePaddingOf(theme).vertical
        : 0.0;
    final firstLine = math.max(
      _slotSide,
      labelHeight ?? labelLineHeight(context),
    );
    final description = row.description;
    final text = description == null
        ? firstLine
        : firstLine +
              theme.space.xs5 +
              _textHeight(
                context,
                StratumTextStyle.body.s12.colorSecondary.build(context),
                description,
                2,
                width -
                    2 * padding -
                    lead -
                    leadingControlWidth -
                    _contentStartOf(theme) -
                    _trailingToggleWidthOf(theme, row.selection),
              );
    return 2 * padding +
        math.max(
          math.max(row.lead == null ? 0 : _slotSide, leadingControl),
          math.max(toggle, text),
        );
  }

  /// The parts of this row when it is one this class measures, else null: an
  /// action, checkbox, radio, or toggle row that is not split, with no loading,
  /// badge, shortcut caps at [context], submenu, or more button.
  _RowParts? _measuredParts(BuildContext context) {
    final isMeasured = switch (item) {
      StratumMenuItemAction(:final submenu, :final morePopover) =>
        submenu == null && morePopover == null,
      StratumMenuItemCheckbox() ||
      StratumMenuItemRadio() ||
      StratumMenuItemToggle() => true,
      _ => false,
    };
    if (!isMeasured || moreButton != null) return null;
    final row = _RowParts.of(item);
    if (row.loading ||
        row.isSplit ||
        row.badge != null ||
        _drawsCaps(context, row)) {
      return null;
    }
    return row;
  }

  /// Whether [row] draws shortcut caps at [context]: its shortcut resolves to
  /// keys the hint visibility shows.
  static bool _drawsCaps(BuildContext context, _RowParts row) =>
      row.hintAt(context).capsKeys != null;

  /// The width this row hugs to, from its own sizes and text rather than by
  /// laying it out: the row's padding around its lead, its selection control,
  /// and the wider of its one-line label and description. Null for a row that
  /// [measureHeight] does not measure.
  ///
  /// A list that does not lay its rows out takes its width from the widest.
  double? measureWidth(BuildContext context) {
    final row = _measuredParts(context);
    if (row == null) return null;
    final theme = StratumTheme.of(context);
    final lead = row.lead == null ? 0.0 : _slotSide + theme.space.xs4;
    final label = _textWidth(context, _labelType.build(context), row.label);
    final description = row.description;
    final text = description == null
        ? label
        : math.max(
            label,
            _textWidth(
              context,
              StratumTextStyle.body.s12.colorSecondary.build(context),
              description,
            ),
          );
    return 2 * _paddingOf(theme) +
        lead +
        _leadingControlWidthOf(theme, row.selection) +
        _contentStartOf(theme) +
        text +
        _trailingToggleWidthOf(theme, row.selection);
  }

  /// The width a checkbox or radio takes beside the text column, its gap to
  /// the text included; zero for any other [kind].
  double _leadingControlWidthOf(StratumTheme theme, _SelectionKind? kind) =>
      switch (kind) {
        _SelectionKind.checkbox =>
          StratumCheckboxMetrics.of(_drawn).side +
              _boxPaddingOf(theme).horizontal +
              theme.space.xs4,
        _SelectionKind.radio =>
          StratumRadioMetrics.of(_drawn).side +
              _boxPaddingOf(theme).horizontal +
              theme.space.xs4,
        _ => 0.0,
      };

  /// The width a toggle takes after the text column, the column's end padding
  /// and the gap to the toggle included; zero for any other [kind].
  double _trailingToggleWidthOf(StratumTheme theme, _SelectionKind? kind) =>
      kind == _SelectionKind.toggle
      ? StratumToggleMetrics.of(_drawn).width +
            _togglePaddingOf(theme).horizontal +
            2 * theme.space.xs4
      : 0.0;

  /// The height of the one line a label draws: a label never wraps, so it is
  /// the same for every label of this row's size at the text scale above
  /// [context], and a list measures it once.
  double labelLineHeight(BuildContext context) =>
      _textHeight(context, _labelType.build(context), 'Ag', 1, null);

  /// The sizes and text styles of the theme that [measureHeight] and
  /// [measureWidth] read, the same for every row of one size.
  ///
  /// Holds [PatchedFontMetrics.generation], since a font that registers under
  /// the family a style already names changes the width of its text.
  Object measureThemeKey(BuildContext context) {
    final theme = StratumTheme.of(context);
    return (
      PatchedFontMetrics.generation,
      theme.space.sm,
      theme.space.xs2,
      theme.space.xs4,
      theme.space.xs5,
      _labelType.build(context),
      StratumTextStyle.body.s12.colorSecondary.build(context),
    );
  }

  /// What [measureHeight] reads from the row itself, so a row whose key is
  /// unchanged measures the same: its kind, label, description, lead, and the
  /// parts that keep it from being measured, whether its caps show at
  /// [context] among them.
  Object measureKey(BuildContext context) {
    final row = switch (item) {
      StratumMenuItemAction() ||
      StratumMenuItemCheckbox() ||
      StratumMenuItemRadio() ||
      StratumMenuItemToggle() => _RowParts.of(item),
      _ => null,
    };
    return (
      item.runtimeType,
      row?.label,
      row?.description,
      row?.lead != null,
      row?.loading,
      row?.isSplit,
      row?.badge != null,
      row == null ? null : _drawsCaps(context, row),
      row?.hasSubmenu,
      item is StratumMenuItemAction &&
          (item as StratumMenuItemAction).morePopover != null,
    );
  }

  static double _textWidth(BuildContext context, TextStyle style, String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  static double _textHeight(
    BuildContext context,
    TextStyle style,
    String text,
    int maxLines,
    double? width,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxLines,
    )..layout(maxWidth: width ?? double.infinity);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  @override
  WidgetSize get size => _step;

  @override
  bool get disabled => switch (item) {
    StratumMenuItemAction(:final disabled) ||
    StratumMenuItemCheckbox(:final disabled) ||
    StratumMenuItemRadio(:final disabled) ||
    StratumMenuItemToggle(:final disabled) ||
    StratumMenuItemSlot(:final disabled) => disabled,
    _ => false,
  };

  @override
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return switch (item) {
      final StratumMenuItemGroupHeading heading when heading.submenu == null =>
        _heading(context, theme, heading),
      StratumMenuItemDivider() => _divider(theme),
      final StratumMenuItemTextField field => _textField(theme, field),
      final StratumMenuItemSlot slot => _slot(context, theme, slot),
      _ => _hoverScoped(context, theme),
    };
  }

  AnimationStyle _animationOf(BuildContext context, StratumTheme theme) =>
      context.reducesMotion
      ? AnimationStyle.noAnimation
      : AnimationStyle(
          duration: theme.animation.fast.duration,
          curve: Curves.easeInOutSine,
        );

  /// Runs the row's own action, else its shortcut, then [onPressed]; an enabled
  /// row with neither still takes the press and focus.
  void _press(ShortcutHint hint) {
    hint.tap?.call();
    onPressed?.call();
  }

  /// Runs the item's content callback, then [onContentPressed].
  void _pressContent(VoidCallback onContentTap) {
    onContentTap();
    onContentPressed?.call();
  }

  /// What a screen reader reads of a pressable row: its label, its shown badge
  /// text as the value unless it is loading, its description as the hint, and
  /// whether it is enabled, since a disabled row has no press to report it. In
  /// a menu it also reads by its kind as a menu role, with the checked state of
  /// a checkbox or radio, or the on state of a toggle. Its label ends with the
  /// key names of the shortcut whose caps it draws. The control side of a split
  /// row reads the same but for the badge, which [_contentSemanticsOf] reads.
  SemanticsProperties _semanticsOf(_RowParts row, ShortcutHint hint) {
    final blocked = row.disabled || row.loading;
    final isSelected = row.isSplit ? null : this.isSelected;
    final selection = isInMenu && isSelected == null ? row.selection : null;
    return SemanticsProperties(
      label: '${row.label}${row.loading ? '' : hint.nameSuffix ?? ''}',
      hint: row.description,
      value: row.loading || row.isSplit ? null : row.badge?.shownText,
      enabled: !blocked,
      expanded: isExpanded,
      selected: isSelected,
      role: !isInMenu
          ? null
          : switch (selection) {
              _SelectionKind.checkbox => SemanticsRole.menuItemCheckbox,
              _SelectionKind.radio => SemanticsRole.menuItemRadio,
              _ => SemanticsRole.menuItem,
            },
      checked: switch (selection) {
        _SelectionKind.checkbox || _SelectionKind.radio => row.value,
        _ => null,
      },
      toggled: selection == _SelectionKind.toggle ? row.value : null,
    );
  }

  /// What a screen reader reads of the text side of a split row: its label, its
  /// badge, and its description, with no state of the control.
  SemanticsProperties _contentSemanticsOf(_RowParts row) => SemanticsProperties(
    label: row.label,
    hint: row.description,
    value: row.loading ? null : row.badge?.shownText,
    enabled: !row.disabled && !row.loading,
    role: isInMenu ? SemanticsRole.menuItem : null,
  );

  /// A row with a more button takes its hover from a region around the whole
  /// row, so the pointer resting on the button keeps the row hovered; a row
  /// without one takes it from its own face.
  Widget _hoverScoped(BuildContext context, StratumTheme theme) {
    if (moreButton == null) return _pressableRow(context, theme);
    return HoverBuilder(
      onHover: onHover,
      builder: (context, hovered, _) =>
          _pressableRow(context, theme, regionHovered: hovered),
    );
  }

  Widget _pressableRow(
    BuildContext context,
    StratumTheme theme, {
    bool? regionHovered,
  }) {
    final plain = _RowParts.of(item);
    final hint = plain.hintAt(context, readsPress: true);
    final row = plain.isInertFor(hint)
        ? _RowParts.of(item, isInert: true)
        : plain;
    if (row.onContentTap case final onContentTap?) {
      return MenuRowWidth(
        child: _splitRow(context, theme, row, hint, onContentTap),
      );
    }
    final radius = BorderRadius.circular(_radiusOf(theme));
    final heading = switch (item) {
      final StratumMenuItemGroupHeading heading => heading,
      _ => null,
    };
    final padding = heading == null
        ? EdgeInsetsDirectional.all(_paddingOf(theme))
        : _headingPaddingOf(theme, heading);
    final surface = _reporting(
      row,
      hint,
      child: _surface(
        context,
        theme,
        semantics: _semanticsOf(row, hint),
        padding: padding,
        radius: radius,
        onTap: row.disabled || row.loading ? null : () => _press(hint),
        onHover: regionHovered == null ? onHover : null,
        focusNode: focusNode,
        drawsRing: drawsFocusRing,
        hovered: isHighlighted ?? regionHovered,
        isPressed: _showsKeyPress(row, hint),
        child: heading == null
            ? _content(context, theme, row, hint)
            : ExcludeSemantics(child: _headingContent(context, theme, heading)),
      ),
    );
    final highlight = isHighlighted;
    final ringed = highlight == null
        ? surface
        : ValueListenableBuilder<bool>(
            valueListenable: FocusVisibility.instance,
            builder: (context, showsRing, child) => StratumFocusBorder(
              state: highlight && showsRing && drawsFocusRing
                  ? FullWidgetState.focused
                  : FullWidgetState.normal,
              borderRadius: radius,
              child: child!,
            ),
            child: surface,
          );
    final more = moreButton;
    return MenuRowWidth(
      child: more == null
          ? ringed
          : StackLayout(
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                ringed,
                if (heading == null)
                  _moreSlot(theme, more, isBeforeCaret: _drawsCaret(row))
                else
                  _headingMoreSlot(theme, padding, more, hasCaret: true),
              ],
            ),
    );
  }

  /// Whether [row] shows a press its keys caused: only with no caps, which
  /// sink by themselves.
  bool _showsKeyPress(_RowParts row, ShortcutHint hint) =>
      hint.isPressed && hint.capsKeys == null && !row.disabled && !row.loading;

  /// [child] with the key names that end its name reported; a loading row's
  /// name drops them, so it reports none.
  Widget _reporting(
    _RowParts row,
    ShortcutHint hint, {
    required Widget child,
  }) => ShownShortcutReporter(
    id: row.loading ? null : hint.shownId,
    keyPhrase: row.loading ? null : hint.keyPhrase,
    child: child,
  );

  /// One tap surface around [child], tinted by its own pointer; a null [onTap]
  /// takes no press, focus, or tint. [hovered] draws the hover tint, or none,
  /// in place of the pointer's, and [isPressed] draws the press tint with no
  /// pointer on it.
  Widget _surface(
    BuildContext context,
    StratumTheme theme, {
    required SemanticsProperties semantics,
    required EdgeInsetsDirectional padding,
    required BorderRadiusGeometry radius,
    required VoidCallback? onTap,
    required ValueChanged<bool>? onHover,
    required FocusNode? focusNode,
    required bool drawsRing,
    TapTargetSize tapTargetSize = TapTargetSize.shrinkWrap,
    bool? hovered,
    bool isPressed = false,
    required Widget child,
  }) {
    final animation = _animationOf(context, theme);
    return ContainerLayout(
      style: WidgetStyle(borderRadius: radius),
      interaction: Interaction(
        onTap: onTap,
        onHover: onHover ?? _ignoreHover,
        focusNode: focusNode,
        focusType: drawsRing ? FocusType.focusedVisible : FocusType.invisible,
        disabled: onTap == null,
        disabledPressAnimation: true,
        tapTargetSize: tapTargetSize,
      ),
      semantics: semantics,
      builder: (context, surface) => ContainerLayout(
        style: WidgetStyle(
          padding: padding,
          borderRadius: radius,
          backgroundColor: onTap == null
              ? null
              : _fillOf(
                  theme,
                  surface.copyWith(
                    hovered: hovered ?? surface.hovered,
                    pressed: surface.pressed || isPressed,
                  ),
                ),
          animationStyle: animation,
        ),
        child: child,
      ),
    );
  }

  /// The control and the text of [row] as two tap surfaces with a line between
  /// them; a press of the text runs [onContentTap].
  ///
  /// Each side holds its own padding, up to the line, so its tint and ring
  /// reach the line.
  Widget _splitRow(
    BuildContext context,
    StratumTheme theme,
    _RowParts row,
    ShortcutHint hint,
    VoidCallback onContentTap,
  ) {
    final blocked = row.disabled || row.loading;
    final controlAtEnd = row.selection == _SelectionKind.toggle;
    final padding = _paddingOf(theme);
    return MenuRowSplit(
      controlAtEnd: controlAtEnd,
      minimumTarget: TapTargetSize.currentMinimum,
      control: _reporting(
        row,
        hint,
        child: _surface(
          context,
          theme,
          semantics: _semanticsOf(row, hint),
          padding: _sidePaddingOf(theme, isAtStart: !controlAtEnd),
          radius: _sideRadiusOf(theme, isAtStart: !controlAtEnd),
          onTap: blocked ? null : () => _press(hint),
          onHover: onHover,
          focusNode: focusNode,
          drawsRing: drawsFocusRing,
          isPressed: _showsKeyPress(row, hint),
          tapTargetSize: TapTargetSize.hitOnly,
          child: ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [?_control(context, theme, row)],
          ),
        ),
      ),
      line: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsetsDirectional.symmetric(
            vertical: padding + theme.space.xs5,
          ),
        ),
        child: const StratumDivider(axis: Axis.vertical),
      ),
      content: _surface(
        context,
        theme,
        semantics: _contentSemanticsOf(row),
        padding: _sidePaddingOf(theme, isAtStart: controlAtEnd),
        radius: _sideRadiusOf(theme, isAtStart: controlAtEnd),
        onTap: blocked ? null : () => _pressContent(onContentTap),
        onHover: onContentHover,
        focusNode: contentFocusNode,
        drawsRing: drawsContentFocusRing,
        child: RowLayout(
          crossAxisAlignment: CrossAxisAlignment.start,
          gap: theme.space.xs4,
          children: [
            ?_lead(context, theme, row),
            Expanded(child: _text(context, theme, row, hint)),
          ],
        ),
      ),
    );
  }

  /// The padding of one side of a split row: the row's own on every edge but
  /// the one at the line, which holds the line's room and the gap of the row.
  EdgeInsetsDirectional _sidePaddingOf(
    StratumTheme theme, {
    required bool isAtStart,
  }) {
    final outer = _paddingOf(theme);
    final lineRoom = _drawn == WidgetSize.large
        ? theme.space.xs4
        : theme.space.xs5;
    final inner = theme.space.xs4 + lineRoom;
    return EdgeInsetsDirectional.fromSTEB(
      isAtStart ? outer : inner,
      outer,
      isAtStart ? inner : outer,
      outer,
    );
  }

  /// The corners of one side of a split row: the row's on its outer edge, and
  /// square at the line.
  BorderRadiusDirectional _sideRadiusOf(
    StratumTheme theme, {
    required bool isAtStart,
  }) {
    final radius = Radius.circular(_radiusOf(theme));
    return BorderRadiusDirectional.horizontal(
      start: isAtStart ? radius : Radius.zero,
      end: isAtStart ? Radius.zero : radius,
    );
  }

  /// [more] centered on the end slot the row reserves for it, in line with the
  /// first line of text.
  ///
  /// The button's tap area is as big as the platform sets, so its box starts
  /// above and before the slot by half of what it exceeds it, never past the
  /// row's own edge: the area grows over the row's padding and leaves the row
  /// as tall as it was.
  Widget _moreSlot(
    StratumTheme theme,
    Widget more, {
    required bool isBeforeCaret,
  }) {
    final padding = _paddingOf(theme);
    final overHeight = math.max(
      0,
      TapTargetSize.currentMinimum.height - menuMoreButtonSide,
    );
    return PositionedDirectional(
      top: math.max(
        0,
        padding + (_slotSide - menuMoreButtonSide - overHeight) / 2,
      ),
      end: _moreEndOffset(
        padding,
        caretShift: isBeforeCaret ? _caretSide + theme.space.xs4 : 0,
      ),
      child: more,
    );
  }

  /// The row's face: the padding and corner radius every kind draws.
  Widget _face(
    StratumTheme theme, {
    required EdgeInsetsDirectional padding,
    required Widget child,
    Color? fill,
    AnimationStyle? animation,
  }) => ContainerLayout(
    style: WidgetStyle(
      padding: padding,
      borderRadius: BorderRadius.circular(_radiusOf(theme)),
      backgroundColor: fill,
      animationStyle: animation,
    ),
    child: child,
  );

  /// A heading with no submenu, which takes no press and no focus.
  Widget _heading(
    BuildContext context,
    StratumTheme theme,
    StratumMenuItemGroupHeading heading,
  ) {
    final padding = _headingPaddingOf(theme, heading);
    final title = Semantics(
      container: true,
      header: true,
      label: heading.label,
      value: heading.badge?.shownText,
      child: ExcludeSemantics(
        child: MenuRowWidth(
          child: _face(
            theme,
            padding: padding,
            child: _headingContent(context, theme, heading),
          ),
        ),
      ),
    );
    final more = moreButton;
    if (more == null) return title;
    return StackLayout(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        title,
        _headingMoreSlot(theme, padding, more, hasCaret: false),
      ],
    );
  }

  /// The padding around the line of [heading].
  ///
  /// On a touch platform it leaves room above and below the line for the more
  /// button's tap area. What a heading with a submenu still lacks of its least
  /// height there goes below the line, so the label keeps its place.
  EdgeInsetsDirectional _headingPaddingOf(
    StratumTheme theme,
    StratumMenuItemGroupHeading heading,
  ) {
    final space = theme.space;
    final tapHeight = TapTargetSize.currentMinimum.height;
    final reach = moreButton == null ? 0.0 : (tapHeight - _slotSide) / 2;
    final (side, above) = _drawn == WidgetSize.large
        ? (space.md, space.md)
        : (space.sm, space.xs);
    final top = math.max(above, reach);
    final isTouch = tapHeight > menuMoreButtonSide;
    final missing = heading.submenu != null && isTouch
        ? _pressableHeadingMinHeight - top - _slotSide
        : 0.0;
    return EdgeInsetsDirectional.fromSTEB(
      side,
      top,
      side,
      [space.xs3, reach, missing].reduce(math.max),
    );
  }

  /// The line of [heading], with the caret of its submenu last and a place for
  /// its more button before that.
  Widget _headingContent(
    BuildContext context,
    StratumTheme theme,
    StratumMenuItemGroupHeading heading,
  ) {
    final space = theme.space;
    final badge = heading.badge;
    final lead = heading.lead;
    final right = heading.right;
    return ContainerLayout(
      style: WidgetStyle(minHeight: _slotSide),
      child: RowLayout(
        crossAxisAlignment: CrossAxisAlignment.center,
        gap: space.xs2,
        children: [
          if (lead != null)
            StratumIcon.decorative(
              content: lead,
              style: heading.leadStyle,
              size: _headingLeadStep,
            ),
          Expanded(
            child: MenuRowBadgeLine(
              gap: space.xs2,
              capsBadge: badge is StratumMenuItemBadgeText,
              label: Text(
                heading.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _labelType.colorSecondary.build(context),
              ),
              badge: badge == null ? null : _badge(badge, isHeading: true),
              end: right == null ? null : _rightSlot(right),
            ),
          ),
          if (moreButton != null)
            const ContainerLayout(
              style: WidgetStyle(width: menuMoreButtonSide),
            ),
          if (heading.submenu != null) _caret(theme, isDimmed: false),
        ],
      ),
    );
  }

  /// [more] centered on a heading's line, over the place the line reserves for
  /// it, in a heading padded by [padding]; the caret follows it when the
  /// heading [hasCaret].
  ///
  /// The box reaches as far above the line as below it, so its middle is the
  /// line's at any line height. It stays inside the heading, since nothing
  /// outside a row's box takes a tap.
  Widget _headingMoreSlot(
    StratumTheme theme,
    EdgeInsetsDirectional padding,
    Widget more, {
    required bool hasCaret,
  }) => PositionedDirectional(
    top: math.max(0, padding.top - padding.bottom),
    bottom: math.max(0, padding.bottom - padding.top),
    end: _moreEndOffset(
      padding.end,
      caretShift: hasCaret ? _caretSide + theme.space.xs2 : 0,
    ),
    child: Center(child: more),
  );

  /// How far from the row's end edge a more button's tap area starts, so the
  /// drawn button inside it sits [padding] from that edge, or [caretShift] more
  /// when the caret and the gap before it follow.
  double _moreEndOffset(double padding, {required double caretShift}) {
    final overWidth = TapTargetSize.currentMinimum.width - menuMoreButtonSide;
    return math.max(0, padding + caretShift - math.max(0, overWidth) / 2);
  }

  Widget _divider(StratumTheme theme) {
    final space = theme.space;
    final padding = switch (_drawn) {
      WidgetSize.large => EdgeInsetsDirectional.all(space.sm),
      WidgetSize.medium => EdgeInsetsDirectional.symmetric(
        horizontal: space.xs2,
        vertical: space.sm,
      ),
      _ => EdgeInsetsDirectional.all(space.xs2),
    };
    return _face(theme, padding: padding, child: const StratumDivider());
  }

  Widget _textField(StratumTheme theme, StratumMenuItemTextField field) {
    final space = theme.space;
    final padding = switch (_drawn) {
      WidgetSize.large => EdgeInsetsDirectional.symmetric(
        horizontal: space.sm,
        vertical: space.md,
      ),
      WidgetSize.medium => EdgeInsetsDirectional.symmetric(
        horizontal: space.xs,
        vertical: space.xs2,
      ),
      _ => EdgeInsetsDirectional.symmetric(
        horizontal: space.xs,
        vertical: space.xs3,
      ),
    };
    // The field draws no label of its own, so its node takes the name here,
    // and the merge leaves one node for a screen reader to stop on.
    return MergeSemantics(
      child: Semantics(
        label: field.semanticLabel,
        child: _face(
          theme,
          padding: padding,
          child: StratumTextInput(
            controller: field.controller,
            placeholder: field.placeholder,
            onChanged: field.onChanged,
            leftItem: const StratumTextInputLeftItem.icon(
              icon: PhosphorIconsRegular.magnifyingGlass,
            ),
            size: _drawn,
          ),
        ),
      ),
    );
  }

  Widget _slot(
    BuildContext context,
    StratumTheme theme,
    StratumMenuItemSlot slot,
  ) {
    final radius = BorderRadius.circular(_radiusOf(theme));
    // The content sits inside the padding, with its own smaller corners; the
    // row's corner would cut into them.
    final contentRadius = BorderRadius.circular(_smallRadiusOf(theme));
    final content = ContainerLayout(
      style: WidgetStyle(opacity: slot.disabled ? _disabledPartOpacity : null),
      child: slot.child,
    );
    final modalShape = ModalShapeScope.maybeOf(context);
    // Inside a modal layout the clip measures its own box, a padding inside
    // the face, so it bends to its own place, not the face's.
    final child = modalShape == null
        ? ClipRRect(borderRadius: contentRadius, child: content)
        : BentRadius(
            scope: modalShape,
            child: BentClipRRect(borderRadius: contentRadius, child: content),
          );
    final padding = EdgeInsetsDirectional.all(_paddingOf(theme));
    final onPressed = slot.onPressed;
    if (onPressed == null) {
      return _face(theme, padding: padding, child: child);
    }
    final animation = _animationOf(context, theme);
    return ContainerLayout(
      style: WidgetStyle(borderRadius: radius),
      interaction: Interaction(
        onTap: slot.disabled ? null : onPressed,
        onHover: onHover ?? _ignoreHover,
        focusNode: focusNode,
        disabled: slot.disabled,
        disabledPressAnimation: true,
        tapTargetSize: TapTargetSize.shrinkWrap,
      ),
      semantics: SemanticsProperties(
        label: slot.semanticLabel,
        enabled: !slot.disabled,
        role: isInMenu ? SemanticsRole.menuItem : null,
      ),
      builder: (context, surface) => _face(
        theme,
        padding: padding,
        fill: slot.disabled ? null : _fillOf(theme, surface),
        animation: animation,
        child: ExcludeSemantics(child: child),
      ),
    );
  }

  static void _ignoreHover(bool hovered) {}

  /// The size step Figma draws for [size]; the undrawn sizes take the nearest.
  WidgetSize get _drawn => _menuControlSize(_step);

  /// The side of the lead, the height of the first line, and the height of the
  /// caret slot.
  double get _slotSide => StratumMenuItemMetrics.of(_drawn).slotSide;

  /// The corner radius the design draws: a heading, a divider, and a text field
  /// have smaller corners than the other kinds.
  double _radiusOf(StratumTheme theme) => switch (item) {
    StratumMenuItemGroupHeading() ||
    StratumMenuItemDivider() ||
    StratumMenuItemTextField() => _smallRadiusOf(theme),
    _ => _drawn == WidgetSize.small ? theme.radius.md : theme.radius.lg,
  };

  /// The smaller corner radius the design draws.
  double _smallRadiusOf(StratumTheme theme) =>
      _drawn == WidgetSize.small ? theme.radius.xs2 : theme.radius.xs;

  double _paddingOf(StratumTheme theme) => switch (_drawn) {
    WidgetSize.large => theme.space.sm,
    _ => theme.space.xs2,
  };

  double _contentStartOf(StratumTheme theme) =>
      StratumMenuItemMetrics.of(_drawn).contentStart ?? theme.space.xs4;

  StratumTextStyle get _labelType => switch (_drawn) {
    WidgetSize.large => StratumTextStyle.body.s16.colorPrimary,
    WidgetSize.medium => StratumTextStyle.body.s14.colorPrimary,
    _ => StratumTextStyle.body.s12.colorPrimary,
  };

  FontSize get _labelFontSize => switch (_drawn) {
    WidgetSize.large => FontSize.s16,
    WidgetSize.medium => FontSize.s14,
    _ => FontSize.s12,
  };

  /// The hover or press tint of the pointer on [surface]; null at rest.
  Color? _fillOf(StratumTheme theme, InteractionState surface) =>
      switch (_stateOf(surface)) {
        FullWidgetState.pressed => theme.color.state.pressLight,
        FullWidgetState.hovered => theme.color.state.hoverLight,
        _ => null,
      };

  FullWidgetState _stateOf(InteractionState surface) {
    final forced = isSplit(item) ? null : forcedState;
    return surface.pressed || forced == FullWidgetState.pressed
        ? FullWidgetState.pressed
        : surface.hovered || forced == FullWidgetState.hovered
        ? FullWidgetState.hovered
        : FullWidgetState.normal;
  }

  Widget _content(
    BuildContext context,
    StratumTheme theme,
    _RowParts row,
    ShortcutHint hint,
  ) {
    final control = _control(context, theme, row);
    final isToggle = row.selection == _SelectionKind.toggle;
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: theme.space.xs4,
      children: [
        if (!isToggle) ?control,
        ?_lead(context, theme, row),
        Expanded(child: _text(context, theme, row, hint)),
        if (isToggle) ?control,
        if (moreButton != null)
          const ContainerLayout(style: WidgetStyle(width: menuMoreButtonSide)),
        if (_drawsCaret(row))
          ExcludeSemantics(child: _caret(theme, isDimmed: row.disabled)),
      ],
    );
  }

  /// The control of [row] in its slot, unread since the row reads its state;
  /// null for an action.
  Widget? _control(BuildContext context, StratumTheme theme, _RowParts row) {
    final selection = row.selection;
    if (selection == null) return null;
    final slot = _controlSlot(theme, row, selection);
    return ExcludeSemantics(child: _onFirstLine(context, slot));
  }

  /// The lead of [row], unread; null when it has none.
  Widget? _lead(BuildContext context, StratumTheme theme, _RowParts row) {
    final lead = row.lead;
    if (lead == null) return null;
    final slot = _leadSlot(theme, row, lead);
    return ExcludeSemantics(child: _onFirstLine(context, slot));
  }

  /// [part] centered on the first line, in a box at least as high as that line:
  /// it stays put once loaded, and grows with a part the theme makes taller.
  Widget _onFirstLine(BuildContext context, Widget part) => ContainerLayout(
    style: WidgetStyle(
      minHeight: math.max(_slotSide, labelLineHeight(context)),
    ),
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [part],
    ),
  );

  Widget _leadSlot(StratumTheme theme, _RowParts row, StratumIconContent lead) {
    final side = _slotSide;
    final isNegative =
        row.isDestructive &&
        row.leadStyle == StratumIconStyle.ghost &&
        lead is StratumIconGlyph;
    return ContainerLayout(
      style: WidgetStyle(
        width: side,
        height: side,
        opacity: row.disabled ? _disabledPartOpacity : null,
      ),
      child: row.loading
          ? StratumOvalSkeleton(dimension: side)
          : StratumIcon.decorative(
              content: lead,
              style: row.leadStyle,
              size: StratumMenuItemMetrics.of(_drawn).leadStep,
              customStyle: isNegative
                  ? StratumIconCustomStyle(
                      foreground: theme.color.icon.color.negative,
                    )
                  : null,
            ),
    );
  }

  Widget _text(
    BuildContext context,
    StratumTheme theme,
    _RowParts row,
    ShortcutHint hint,
  ) {
    final description = row.description;
    return ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsetsDirectional.only(
          start: _contentStartOf(theme),
          end: row.selection == _SelectionKind.toggle ? theme.space.xs4 : 0,
        ),
      ),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: theme.space.xs5,
        children: [
          _firstLine(context, theme, row, hint),
          if (description != null)
            ExcludeSemantics(
              child: _description(context, theme, row, description),
            ),
        ],
      ),
    );
  }

  Widget _firstLine(
    BuildContext context,
    StratumTheme theme,
    _RowParts row,
    ShortcutHint hint,
  ) {
    final badge = row.badge;
    final caps = hint.capsKeys;
    final showsExtras = !row.loading;
    return ContainerLayout(
      style: WidgetStyle(minHeight: _slotSide),
      child: RowLayout(
        crossAxisAlignment: CrossAxisAlignment.center,
        gap: theme.space.xs2,
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: MenuRowBadgeLine(
                gap: theme.space.xs2,
                capsBadge: badge is StratumMenuItemBadgeText,
                // The control and the lead center on the label's line, so a
                // count taller than it must not move that line.
                badgeOverhangs: true,
                label: _label(context, theme, row),
                badge: showsExtras && badge != null
                    ? _dimmed(
                        row.disabled,
                        _badge(
                          badge,
                          isHeading: false,
                          isDestructive: row.isDestructive,
                        ),
                      )
                    : null,
              ),
            ),
          ),
          if (showsExtras && caps != null)
            ExcludeSemantics(
              child: _caps(caps, row.disabled || hint.capsDimmed),
            ),
        ],
      ),
    );
  }

  /// The shortcut's [caps]; dimmed ones stay up while their keys are down.
  Widget _caps(List<StratumKey> caps, bool isDimmed) => _dimmed(
    isDimmed,
    StratumShortcutGroup(
      keys: caps,
      size: WidgetSize.small,
      pressesOnKey: !isDimmed,
    ),
  );

  /// [badge] as a row or heading draws it, at the size the row picks: a text in
  /// a subtle black badge, red with [isDestructive], and a number in a filled
  /// red counter on every row. A counter with too little room scales down
  /// whole, since a cut number reads as another number.
  Widget _badge(
    StratumMenuItemBadge badge, {
    required bool isHeading,
    bool isDestructive = false,
  }) {
    final size = _menuBadgeSize(_drawn, isHeading: isHeading);
    return switch (badge) {
      StratumMenuItemBadgeText(:final label) => StratumBadge(
        label: label,
        maxLines: 1,
        size: size,
        variant: StratumBadgeVariant.subtle,
        color: isDestructive ? StratumBadgeColor.red : StratumBadgeColor.black,
      ),
      StratumMenuItemBadgeCount(:final count, :final max) => ContainerLayout(
        fit: BoxFit.scaleDown,
        child: StratumCounter(
          count: count,
          max: max,
          size: size,
          variant: StratumCounterVariant.filled,
          color: StratumBadgeColor.red,
        ),
      ),
    };
  }

  /// The control of a selection row, drawn only: it takes no press, focus, or
  /// reading of its own, so the row, or the side of a split row, that holds it
  /// takes the press. It keeps its normal look while the row is hovered or
  /// pressed, and fades itself in a disabled row.
  Widget _controlSlot(
    StratumTheme theme,
    _RowParts row,
    _SelectionKind selection,
  ) {
    final step = _drawn;
    final label = row.label;
    final isToggle = selection == _SelectionKind.toggle;
    final slotPadding = isToggle
        ? _togglePaddingOf(theme)
        : _boxPaddingOf(theme);
    final box = switch (selection) {
      _SelectionKind.checkbox => Size.square(
        StratumCheckboxMetrics.of(step).side,
      ),
      _SelectionKind.radio => Size.square(StratumRadioMetrics.of(step).side),
      _SelectionKind.toggle => Size(
        StratumToggleMetrics.of(step).width,
        StratumToggleMetrics.of(step).height,
      ),
    };
    final control = row.loading
        ? ContainerLayout(
            style: WidgetStyle(width: box.width, height: box.height),
            child: selection == _SelectionKind.checkbox
                ? const StratumSquareSkeleton()
                : const StratumOvalSkeleton(),
          )
        : ExcludeFocus(
            child: IgnorePointer(
              child: ContainerLayout(
                style: WidgetStyle(width: box.width, height: box.height),
                child: switch (selection) {
                  _SelectionKind.checkbox => StratumCheckbox(
                    value: row.value,
                    semanticLabel: label,
                    size: step,
                    onChanged: _ignoreChange,
                  ),
                  _SelectionKind.radio => RadioGroup<bool>(
                    groupValue: row.value ? true : null,
                    onChanged: _ignoreChange,
                    child: StratumRadio<bool>(
                      value: true,
                      semanticLabel: label,
                      size: step,
                    ),
                  ),
                  _SelectionKind.toggle => StratumToggle(
                    value: row.value,
                    semanticLabel: label,
                    size: step,
                    onChanged: _ignoreChange,
                  ),
                },
              ),
            ),
          );
    return ContainerLayout(
      style: WidgetStyle(padding: slotPadding),
      child: control,
    );
  }

  /// The padding around a checkbox or radio, which Figma draws by size.
  EdgeInsetsDirectional _boxPaddingOf(StratumTheme theme) => switch (_drawn) {
    WidgetSize.large => EdgeInsetsDirectional.fromSTEB(
      theme.space.xs5,
      theme.space.xs5,
      theme.space.xs4,
      theme.space.xs5,
    ),
    WidgetSize.medium => EdgeInsetsDirectional.all(theme.space.xs4),
    _ => EdgeInsetsDirectional.fromSTEB(
      theme.space.xs5,
      theme.space.xs5,
      0,
      theme.space.xs5,
    ),
  };

  /// The padding around a toggle: none at its start.
  EdgeInsetsDirectional _togglePaddingOf(StratumTheme theme) {
    final inset = _drawn == WidgetSize.medium
        ? theme.space.xs4
        : theme.space.xs5;
    return EdgeInsetsDirectional.only(top: inset, end: inset, bottom: inset);
  }

  Widget _label(BuildContext context, StratumTheme theme, _RowParts row) {
    if (row.loading) {
      return StratumTextSkeleton(
        fontSize: _labelFontSize,
        length: StratumTextSkeletonLength.half,
      );
    }
    final type = row.isDestructive
        ? _labelType.color(theme.color.text.color.negative)
        : _labelType;
    return ContainerLayout(
      style: WidgetStyle(opacity: row.disabled ? _disabledLabelOpacity : null),
      child: Text(
        row.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: type.build(context),
      ),
    );
  }

  Widget _description(
    BuildContext context,
    StratumTheme theme,
    _RowParts row,
    String description,
  ) {
    if (row.loading) {
      return const StratumTextSkeleton(
        fontSize: FontSize.s12,
        length: StratumTextSkeletonLength.twoFifths,
      );
    }
    final type = row.isDestructive
        ? StratumTextStyle.body.s12.color(theme.color.text.color.negative)
        : StratumTextStyle.body.s12.colorSecondary;
    return ContainerLayout(
      style: WidgetStyle(opacity: _descriptionOpacityOf(context, row)),
      child: Text(
        description,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: type.build(context),
      ),
    );
  }

  double? _descriptionOpacityOf(BuildContext context, _RowParts row) {
    if (!row.isDestructive) {
      return row.disabled ? _disabledDescriptionOpacity : null;
    }
    if (!row.disabled) {
      return StratumThemeApplication.isHighContrast(context)
          ? null
          : _destructiveDescriptionOpacity;
    }
    return _drawn == WidgetSize.medium
        ? _destructiveDescriptionOpacity
        : _disabledDestructiveDescriptionOpacity;
  }

  /// [right] as a group heading draws it: a picture, which takes no tap and no
  /// focus.
  Widget _rightSlot(Widget right) => ExcludeFocus(
    child: IgnorePointer(
      child: ContainerLayout(
        style: const WidgetStyle(
          padding: EdgeInsetsDirectional.symmetric(vertical: _rightInset),
        ),
        child: right,
      ),
    ),
  );

  /// Whether [row] draws the caret of a submenu.
  bool _drawsCaret(_RowParts row) => row.hasSubmenu && !row.loading;

  Widget _caret(StratumTheme theme, {required bool isDimmed}) => _dimmed(
    isDimmed,
    ContainerLayout(
      style: WidgetStyle(
        width: _caretSide,
        height: _slotSide,
        alignment: Alignment.center,
      ),
      child: StratumCaret(
        direction: StratumCaretDirection.end,
        style: StratumCaretGlyph.light,
        customSize: _caretSide,
        customColor: theme.color.icon.defaults.secondary,
      ),
    ),
  );

  /// [child] at the opacity of a disabled part while [isDimmed].
  Widget _dimmed(bool isDimmed, Widget child) => ContainerLayout(
    style: WidgetStyle(opacity: isDimmed ? _disabledPartOpacity : null),
    child: child,
  );
}
