import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumPopupMenu` constructor param that takes a knob, the
/// `argsType` of its stories.
///
/// The rows' press and change callbacks have no field: the stories wire each
/// to report its name on screen.
class PopupMenuKnobs {
  const PopupMenuKnobs({
    this.triggerLabel = 'Edit',
    required this.items,
    this.menuStyle,
    this.sheetTitle,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.themeMode,
  });

  final String triggerLabel;
  final RequiredPreset<List<StratumMenuItem>> items;
  final StratumMenuStyle? menuStyle;
  final String? sheetTitle;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final ThemeMode? themeMode;
}

/// The texts the menu's presets and scenes share, in Thai and English.
abstract final class PopupMenuTexts {
  static const copy = SampleText(th: 'คัดลอก', en: 'Copy');
  static const paste = SampleText(th: 'วาง', en: 'Paste');
  static const delete = SampleText(th: 'ลบตัวกรอง', en: 'Delete filters');
  static const sortBy = SampleText(th: 'เรียงตาม', en: 'Sort by');
  static const sortByMore = SampleText(
    th: 'เพิ่มเติมเกี่ยวกับการเรียง',
    en: 'More about sorting',
  );
  static const sortByDetail = SampleText(
    th: 'ลำดับนี้ใช้กับทุกรายการ',
    en: 'The order applies to every item.',
  );
  static const newest = SampleText(th: 'ใหม่สุดก่อน', en: 'Newest first');
  static const oldest = SampleText(th: 'เก่าสุดก่อน', en: 'Oldest first');
  static const shared = SampleText(th: 'แชร์ให้ฉัน', en: 'Shared with me');
  static const darkMode = SampleText(th: 'โหมดมืด', en: 'Dark mode');
  static const recent = SampleText(th: 'ล่าสุด', en: 'Recent');
  static const recentMore = SampleText(
    th: 'เพิ่มเติมเกี่ยวกับรายการล่าสุด',
    en: 'More about recent items',
  );
  static const recentDetail = SampleText(
    th: 'แสดงเอกสารที่เปิดในสัปดาห์นี้',
    en: 'Shows the documents opened this week.',
  );
  static const favorites = SampleText(th: 'รายการโปรด', en: 'Favorites');
  static const report = SampleText(
    th: 'รายงานประจำเดือน',
    en: 'Monthly report',
  );
  static const budget = SampleText(th: 'แผนงบประมาณ', en: 'Budget plan');
}

/// The shortcut of the copy row.
final popupMenuCopyShortcut = StratumKeyboardShortcut(
  id: 'copy',
  keys: const [StratumKey.primary(), StratumKey.character('C')],
  onInvoked: () {},
);

/// The shortcut of the paste row.
final popupMenuPasteShortcut = StratumKeyboardShortcut(
  id: 'paste',
  keys: const [StratumKey.primary(), StratumKey.character('V')],
  onInvoked: () {},
);

/// The shortcuts the menu rows show.
final popupMenuShortcuts = [popupMenuCopyShortcut, popupMenuPasteShortcut];

/// [child] under a scope that declares [popupMenuShortcuts], which run nothing.
Widget inPopupMenuShortcutScope(Widget child) =>
    StratumShortcutScope(shortcuts: popupMenuShortcuts, child: child);

/// The edit commands: two actions with shortcuts, a divider, then a
/// destructive action.
List<StratumMenuItem> editCommands(BuildContext context) {
  final pressed = reportCallback(context, 'onPressed');
  return [
    StratumMenuItem.action(
      label: PopupMenuTexts.copy.of(context),
      shortcut: popupMenuCopyShortcut,
      onPressed: pressed,
    ),
    StratumMenuItem.action(
      label: PopupMenuTexts.paste.of(context),
      shortcut: popupMenuPasteShortcut,
      onPressed: pressed,
    ),
    const StratumMenuItem.divider(),
    StratumMenuItem.action(
      label: PopupMenuTexts.delete.of(context),
      lead: const StratumIconContent.icon(PhosphorIconsRegular.trash),
      isDestructive: true,
      onPressed: pressed,
    ),
  ];
}

/// A sort order picked from radio rows, then two filter rows.
List<StratumMenuItem> sortAndFilter(BuildContext context) {
  final changed = reportValue<bool>(context, 'onChanged');
  return [
    StratumMenuItem.groupHeading(
      PopupMenuTexts.sortBy.of(context),
      morePopover: Text(PopupMenuTexts.sortByDetail.of(context)),
      moreButtonLabel: PopupMenuTexts.sortByMore.of(context),
    ),
    StratumMenuItem.radio(
      label: PopupMenuTexts.newest.of(context),
      value: true,
      onChanged: changed,
    ),
    StratumMenuItem.radio(
      label: PopupMenuTexts.oldest.of(context),
      value: false,
      onChanged: changed,
    ),
    const StratumMenuItem.divider(),
    StratumMenuItem.checkbox(
      label: PopupMenuTexts.shared.of(context),
      value: true,
      onChanged: changed,
    ),
    StratumMenuItem.toggle(
      label: PopupMenuTexts.darkMode.of(context),
      value: false,
      onChanged: changed,
    ),
  ];
}

/// A row that opens a submenu and has a more button, a group heading that opens
/// a submenu, then a row that waits for data.
List<StratumMenuItem> submenuAndLoading(BuildContext context) => [
  StratumMenuItem.action(
    label: PopupMenuTexts.recent.of(context),
    submenu: [
      StratumMenuItem.action(
        label: PopupMenuTexts.report.of(context),
        onPressed: reportCallback(context, 'onPressed'),
      ),
    ],
    morePopover: Text(PopupMenuTexts.recentDetail.of(context)),
    moreButtonLabel: PopupMenuTexts.recentMore.of(context),
  ),
  StratumMenuItem.groupHeading(
    PopupMenuTexts.favorites.of(context),
    submenu: [
      for (final document in const [
        PopupMenuTexts.report,
        PopupMenuTexts.budget,
      ])
        StratumMenuItem.action(
          label: document.of(context),
          onPressed: reportCallback(context, 'onPressed'),
        ),
    ],
  ),
  const StratumMenuItem.action(label: 'Loading', loading: true),
];

/// A toggle, a checkbox, and a radio row, each split in two by a press of its
/// own on the text, then a plain action row.
List<StratumMenuItem> splitSettings(BuildContext context) {
  final changed = reportValue<bool>(context, 'onChanged');
  final contentPressed = reportCallback(context, 'onContentPressed');
  return [
    StratumMenuItem.toggle(
      label: PopupMenuTexts.darkMode.of(context),
      value: false,
      onChanged: changed,
      onContentPressed: contentPressed,
    ),
    StratumMenuItem.checkbox(
      label: PopupMenuTexts.shared.of(context),
      value: true,
      onChanged: changed,
      onContentPressed: contentPressed,
    ),
    StratumMenuItem.radio(
      label: PopupMenuTexts.newest.of(context),
      value: false,
      onChanged: changed,
      onContentPressed: contentPressed,
    ),
    StratumMenuItem.action(
      label: PopupMenuTexts.copy.of(context),
      onPressed: reportCallback(context, 'onPressed'),
    ),
  ];
}

/// The rows of the menu: edit commands, a sort and filter list, two submenus
/// with a loading row, then settings in split rows.
final popupMenuItemsPresets = <RequiredPreset<List<StratumMenuItem>>>[
  const RequiredPreset('Edit commands', editCommands),
  const RequiredPreset('Sort and filter', sortAndFilter),
  const RequiredPreset('Submenu and loading row', submenuAndLoading),
  const RequiredPreset('Split settings', splitSettings),
];

/// The `customWidth` presets: `None`, which hugs the rows from the least width of
/// the size, then 320 and 400 px.
final popupMenuCustomWidthPresets = customSizePresets(const [320.0, 400.0]);

/// The `customHeight` presets: `None`, which grows with the rows, then 120 and
/// 200 px, the tallest the surface grows before its rows scroll.
final popupMenuCustomHeightPresets = customSizePresets(const [120.0, 200.0]);
