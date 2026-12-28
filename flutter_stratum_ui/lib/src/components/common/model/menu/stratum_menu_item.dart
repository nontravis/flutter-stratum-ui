import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_menu_item.freezed.dart';

/// One row of a menu.
///
/// Each kind takes only the parts it draws, so a part a kind never shows
/// cannot be passed. A null optional part is hidden. A `badge` is a short word
/// or a number, and the row picks its size and color. A `lead` draws as an icon
/// in its `leadStyle`, at a size the row or heading picks, and is not read
/// aloud. A `shortcut` is declared and run by a scope above the menu; the row
/// shows its resolved keys and binds none.
@valueModel
sealed class StratumMenuItem with _$StratumMenuItem {
  /// A command or destination, closing the menu on press.
  ///
  /// [submenu] shows a caret and opens beside the row, or as a page of the
  /// sheet in a sheet; the row then runs no action of its own. [morePopover]
  /// adds a more button that opens it, as a page of the sheet in a sheet, named
  /// by [moreButtonLabel] for a screen reader. A row takes both: the button
  /// draws before the caret, and a press of the row opens the [submenu].
  /// [isDestructive] draws the row for an action that deletes or cannot be
  /// undone.
  ///
  /// With no [onPressed] or [submenu], a press runs [shortcut]. A row with
  /// neither and no [morePopover], whose [shortcut] cannot run, is inert, with
  /// no focus.
  @Assert(
    'morePopover == null || '
        '(moreButtonLabel != null && moreButtonLabel.length > 0)',
    'A more popover needs a moreButtonLabel',
  )
  @Assert(
    'submenu == null || onPressed == null',
    'A row with a submenu runs no onPressed of its own',
  )
  const factory action({
    required String label,
    String? description,
    StratumIconContent? lead,
    @Default(StratumIconStyle.ghost) StratumIconStyle leadStyle,
    StratumMenuItemBadge? badge,
    StratumKeyboardShortcut? shortcut,
    List<StratumMenuItem>? submenu,
    Widget? morePopover,
    String? moreButtonLabel,
    @Default(false) bool isDestructive,
    @Default(false) bool disabled,
    @Default(false) bool loading,
    VoidCallback? onPressed,
  }) = StratumMenuItemAction;

  /// A row that flips [value] and keeps the menu open.
  const factory checkbox({
    required String label,
    String? description,
    StratumIconContent? lead,
    @Default(StratumIconStyle.ghost) StratumIconStyle leadStyle,
    StratumMenuItemBadge? badge,
    StratumKeyboardShortcut? shortcut,
    required bool value,
    @Default(false) bool disabled,
    @Default(false) bool loading,
    required ValueChanged<bool>? onChanged,

    /// Runs on a press of the text side, then the menu closes; null leaves the
    /// row whole, with one press target.
    VoidCallback? onContentPressed,
  }) = StratumMenuItemCheckbox;

  /// A row that picks one value out of several and closes the menu.
  ///
  /// It sends the app a pick (true), never a clear.
  const factory radio({
    required String label,
    String? description,
    StratumIconContent? lead,
    @Default(StratumIconStyle.ghost) StratumIconStyle leadStyle,
    StratumMenuItemBadge? badge,
    StratumKeyboardShortcut? shortcut,
    required bool value,
    @Default(false) bool disabled,
    @Default(false) bool loading,
    required ValueChanged<bool>? onChanged,

    /// Runs on a press of the text side, then the menu closes; null leaves the
    /// row whole, with one press target.
    VoidCallback? onContentPressed,
  }) = StratumMenuItemRadio;

  /// A row that flips a setting in place and keeps the menu open.
  const factory toggle({
    required String label,
    String? description,
    StratumIconContent? lead,
    @Default(StratumIconStyle.ghost) StratumIconStyle leadStyle,
    StratumMenuItemBadge? badge,
    StratumKeyboardShortcut? shortcut,
    required bool value,
    @Default(false) bool disabled,
    @Default(false) bool loading,
    required ValueChanged<bool>? onChanged,

    /// Runs on a press of the text side, then the menu closes; null leaves the
    /// row whole, with one press target.
    VoidCallback? onContentPressed,
  }) = StratumMenuItemToggle;

  /// A search field with a magnifier, read as [semanticLabel].
  @Assert('semanticLabel.length > 0', 'A text field row needs a semanticLabel')
  const factory textField({
    TextEditingController? controller,
    String? placeholder,
    required String semanticLabel,
    ValueChanged<String>? onChanged,
  }) = StratumMenuItemTextField;

  /// A title over a group of rows, which takes focus and a tap only with a
  /// [submenu].
  ///
  /// With a [submenu] the whole heading acts, and reads aloud, as an action row
  /// with one does. Only a heading takes [right], drawn at its end after the
  /// badge; it takes no tap or focus and is not read. [morePopover] adds a more
  /// button after it, named by [moreButtonLabel] for a screen reader. With no
  /// [submenu], Up and Down Arrow stop on that button.
  @Assert(
    'morePopover == null || '
        '(moreButtonLabel != null && moreButtonLabel.length > 0)',
    'A more popover needs a moreButtonLabel',
  )
  const factory groupHeading(
    String label, {
    StratumMenuItemBadge? badge,
    StratumIconContent? lead,
    @Default(StratumIconStyle.ghost) StratumIconStyle leadStyle,
    Widget? right,
    List<StratumMenuItem>? submenu,
    Widget? morePopover,
    String? moreButtonLabel,
  }) = StratumMenuItemGroupHeading;

  /// A line between groups; it takes no focus.
  const factory divider() = StratumMenuItemDivider;

  /// A row the app draws as [child].
  ///
  /// A slot with [onPressed] needs a [semanticLabel] a screen reader reads.
  @Assert(
    'onPressed == null || (semanticLabel != null && semanticLabel.length > 0)',
    'A slot with onPressed needs a semanticLabel',
  )
  const factory slot({
    required Widget child,
    String? semanticLabel,
    @Default(false) bool disabled,
    VoidCallback? onPressed,
  }) = StratumMenuItemSlot;
}
