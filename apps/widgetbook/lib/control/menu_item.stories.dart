import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart'
    show MenuMoreButton;
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_report.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'menu_editor_scene.dart';
import 'menu_item_knobs.dart';

part 'menu_item.stories.g.dart';
part 'menu_item.stories.usage.g.dart';

/// Says under the live sample that its shortcut ran.
final _usageReport = UsageReport();

/// The action the shown usage code names; an app copies the selection here.
void copySelection() => _usageReport.report('copySelection');

@UsageExample.show()
Widget _example(BuildContext context) {
  final copyShortcut = StratumKeyboardShortcut(
    id: 'copy',
    keys: const [StratumKey.primary(), StratumKey.character('C')],
    onInvoked: copySelection,
  );
  return StratumShortcutScope(
    shortcuts: [copyShortcut],
    child: StratumPopupMenu(
      useRootNavigator: false,
      triggerLabel: 'Edit',
      items: [
        StratumMenuItem.action(label: 'Copy', shortcut: copyShortcut),
        const StratumMenuItem.divider(),
        StratumMenuItem.action(
          label: 'Delete',
          isDestructive: true,
          onPressed: () {},
        ),
      ],
      child: StratumButton(
        label: 'Edit',
        style: StratumButtonStyle.outline,
        onPressed: () {},
      ),
    ),
  );
}

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55838-84071',
  ),
  usage: _usageReport.around(_$usage),
  dos: [
    'Write the label as a short verb or noun phrase in sentence case, with no '
        'closing punctuation; it stays on one line.',
    'Use a count badge for a number and a text badge for a short word, such '
        'as a status.',
    'Give a row a shortcut that a scope above the menu declares: the row shows '
        'its keys and binds none.',
    'Put the destructive action last, after a divider, and give it a verb '
        'label so its red color is not the only cue.',
    'Give a slot row that has a press action a semantic label, and a text '
        'field row its required label.',
    'Split a checkbox, radio, or toggle row only when its text opens something '
        'of its own.',
  ],
  donts: [
    'Use it when a full menu surface is needed; a popup menu draws the '
        'surface and the row inside it.',
    'Use it for a row of a list, table, or side navigation.',
    'Give a checkbox, radio, or toggle row a submenu or a more button.',
    'Give any row but a group heading a right slot, or put a control in that '
        'slot, which takes no tap and no focus.',
  ],
  accessibility: [
    'In a menu, the row reads as a menu item, a menu item checkbox, or a '
        'menu item radio by its kind, and reports checked or not checked; a '
        'toggle row announces on or off.',
    'A checkbox, radio, or toggle row is one tap target, and its control is '
        'drawn only, unless the row is split: then the control and the text '
        'are two targets, each read by the label, and the Left and Right '
        'Arrow keys move focus between them.',
    'In a split row, the control sets the value, and the text runs '
        'onContentPressed and closes the menu.',
    'A group heading with no submenu reads as a heading and takes no focus; '
        'a divider row takes no focus.',
    'A group heading with a submenu is one tap target and reads as a menu '
        'item that is expanded or collapsed, in place of a heading.',
    'The lead and the right slot of a group heading are not read.',
    'A more button on a group heading reads after the heading, as a button '
        'named by its label; the up and down arrows stop on it when the '
        'heading has no submenu.',
    'On an action row or a group heading with a more button and a submenu, '
        'the arrow toward the end reaches the button, then opens the submenu.',
    'While its shortcut caps show, the row name ends with the key names after '
        'a comma; the caps are not read a second time.',
    'A row with a shortcut and no press action runs the shortcut on a press; '
        'one whose shortcut cannot run is dimmed and takes no focus.',
    'A disabled row fades, announces disabled, and is skipped by the arrows.',
    'On iOS and Android the rows are large at least, so each is 48 px high '
        'or more; at 200% text the rows grow taller and nothing clips.',
    'When the keys run its shortcut, a row with hidden caps shows its pressed '
        'fill for 100 ms, with nothing announced, and raised caps sink in its '
        'place; a disabled or loading row shows none.',
  ],
);

const meta = Meta(MenuItemRow.new, argsType: MenuItemKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Menu item',
  path: CatalogFolder.menu,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three sizes the Figma MenuItem set draws.
const _menuSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// The node id of each Figma variant the Variants cells draw.
const _variantIds = <String, String>{
  'type=ACTION, size=SMALL, state=NORMAL': '55838:84433',
  'type=ACTION, size=MEDIUM, state=NORMAL': '55838:84239',
  'type=ACTION, size=LARGE, state=NORMAL': '55834:83872',
  'type=ACTION_DESTRUCTIVE, size=SMALL, state=NORMAL': '55838:85439',
  'type=ACTION_DESTRUCTIVE, size=MEDIUM, state=NORMAL': '55838:85426',
  'type=ACTION_DESTRUCTIVE, size=LARGE, state=NORMAL': '55838:85413',
  'type=CHECKBOX, size=SMALL, state=NORMAL': '55838:85916',
  'type=CHECKBOX, size=MEDIUM, state=NORMAL': '55838:85903',
  'type=CHECKBOX, size=LARGE, state=NORMAL': '55838:85890',
  'type=RADIO, size=SMALL, state=NORMAL': '55838:86548',
  'type=RADIO, size=MEDIUM, state=NORMAL': '55838:86533',
  'type=RADIO, size=LARGE, state=NORMAL': '55838:86518',
  'type=TOGGLE, size=SMALL, state=NORMAL': '55838:87128',
  'type=TOGGLE, size=MEDIUM, state=NORMAL': '55838:87113',
  'type=TOGGLE, size=LARGE, state=NORMAL': '55838:87098',
  'type=TEXT_FIELD, size=SMALL, state=NORMAL': '55839:87692',
  'type=TEXT_FIELD, size=MEDIUM, state=NORMAL': '55839:87690',
  'type=TEXT_FIELD, size=LARGE, state=NORMAL': '55839:87688',
  'type=GROUP_HEADING, size=SMALL, state=NORMAL': '55839:86073',
  'type=GROUP_HEADING, size=MEDIUM, state=NORMAL': '55839:86060',
  'type=GROUP_HEADING, size=LARGE, state=NORMAL': '55839:86047',
  'type=DIVIDER, size=SMALL, state=NORMAL': '55839:87129',
  'type=DIVIDER, size=MEDIUM, state=NORMAL': '55839:87127',
  'type=DIVIDER, size=LARGE, state=NORMAL': '55839:87125',
  'type=SLOT, size=SMALL, state=NORMAL': '55838:88451',
  'type=SLOT, size=MEDIUM, state=NORMAL': '55838:88436',
  'type=SLOT, size=LARGE, state=NORMAL': '55838:88421',
  'type=ACTION, size=SMALL, state=HOVERED': '55838:84445',
  'type=ACTION, size=MEDIUM, state=HOVERED': '55838:84251',
  'type=ACTION, size=LARGE, state=HOVERED': '55838:84072',
  'type=ACTION_DESTRUCTIVE, size=SMALL, state=HOVERED': '55838:85478',
  'type=ACTION_DESTRUCTIVE, size=MEDIUM, state=HOVERED': '55838:85465',
  'type=ACTION_DESTRUCTIVE, size=LARGE, state=HOVERED': '55838:85452',
  'type=CHECKBOX, size=SMALL, state=HOVERED': '55838:85955',
  'type=CHECKBOX, size=MEDIUM, state=HOVERED': '55838:85942',
  'type=CHECKBOX, size=LARGE, state=HOVERED': '55838:85929',
  'type=RADIO, size=SMALL, state=HOVERED': '55838:86593',
  'type=RADIO, size=MEDIUM, state=HOVERED': '55838:86578',
  'type=RADIO, size=LARGE, state=HOVERED': '55838:86563',
  'type=TOGGLE, size=SMALL, state=HOVERED': '55838:87173',
  'type=TOGGLE, size=MEDIUM, state=HOVERED': '55838:87158',
  'type=TOGGLE, size=LARGE, state=HOVERED': '55838:87143',
  'type=SLOT, size=SMALL, state=HOVERED': '55838:88496',
  'type=SLOT, size=MEDIUM, state=HOVERED': '55838:88481',
  'type=SLOT, size=LARGE, state=HOVERED': '55838:88466',
  'type=ACTION, size=SMALL, state=PRESSED': '55839:85099',
  'type=ACTION, size=MEDIUM, state=PRESSED': '55839:84816',
  'type=ACTION, size=LARGE, state=PRESSED': '55839:84533',
  'type=ACTION_DESTRUCTIVE, size=SMALL, state=PRESSED': '55839:85160',
  'type=ACTION_DESTRUCTIVE, size=MEDIUM, state=PRESSED': '55839:84877',
  'type=ACTION_DESTRUCTIVE, size=LARGE, state=PRESSED': '55839:84594',
  'type=CHECKBOX, size=SMALL, state=PRESSED': '55839:85112',
  'type=CHECKBOX, size=MEDIUM, state=PRESSED': '55839:84829',
  'type=CHECKBOX, size=LARGE, state=PRESSED': '55839:84546',
  'type=RADIO, size=SMALL, state=PRESSED': '55839:85127',
  'type=RADIO, size=MEDIUM, state=PRESSED': '55839:84844',
  'type=RADIO, size=LARGE, state=PRESSED': '55839:84561',
  'type=TOGGLE, size=SMALL, state=PRESSED': '55839:85142',
  'type=TOGGLE, size=MEDIUM, state=PRESSED': '55839:84859',
  'type=TOGGLE, size=LARGE, state=PRESSED': '55839:84576',
  'type=SLOT, size=SMALL, state=PRESSED': '55839:85157',
  'type=SLOT, size=MEDIUM, state=PRESSED': '55839:84874',
  'type=SLOT, size=LARGE, state=PRESSED': '55839:84591',
  'type=ACTION, size=SMALL, state=DISABLED': '55838:84457',
  'type=ACTION, size=MEDIUM, state=DISABLED': '55838:84263',
  'type=ACTION, size=LARGE, state=DISABLED': '55838:84098',
  'type=ACTION_DESTRUCTIVE, size=SMALL, state=DISABLED': '55838:85517',
  'type=ACTION_DESTRUCTIVE, size=MEDIUM, state=DISABLED': '55838:85504',
  'type=ACTION_DESTRUCTIVE, size=LARGE, state=DISABLED': '55838:85491',
  'type=CHECKBOX, size=SMALL, state=DISABLED': '55838:85994',
  'type=CHECKBOX, size=MEDIUM, state=DISABLED': '55838:85981',
  'type=CHECKBOX, size=LARGE, state=DISABLED': '55838:85968',
  'type=RADIO, size=SMALL, state=DISABLED': '55838:86638',
  'type=RADIO, size=MEDIUM, state=DISABLED': '55838:86623',
  'type=RADIO, size=LARGE, state=DISABLED': '55838:86608',
  'type=TOGGLE, size=SMALL, state=DISABLED': '55838:87218',
  'type=TOGGLE, size=MEDIUM, state=DISABLED': '55838:87203',
  'type=TOGGLE, size=LARGE, state=DISABLED': '55838:87188',
  'type=SLOT, size=SMALL, state=DISABLED': '55838:88541',
  'type=SLOT, size=MEDIUM, state=DISABLED': '55838:88526',
  'type=SLOT, size=LARGE, state=DISABLED': '55838:88511',
  'type=ACTION, size=SMALL, state=LOADING': '4116:13419',
  'type=ACTION, size=MEDIUM, state=LOADING': '4116:12773',
  'type=ACTION, size=LARGE, state=LOADING': '4116:9549',
  'type=ACTION_DESTRUCTIVE, size=SMALL, state=LOADING': '4116:13427',
  'type=ACTION_DESTRUCTIVE, size=MEDIUM, state=LOADING': '4116:12781',
  'type=ACTION_DESTRUCTIVE, size=LARGE, state=LOADING': '4116:12574',
  'type=CHECKBOX, size=SMALL, state=LOADING': '4116:13435',
  'type=CHECKBOX, size=MEDIUM, state=LOADING': '4116:12789',
  'type=CHECKBOX, size=LARGE, state=LOADING': '4116:12601',
  'type=RADIO, size=SMALL, state=LOADING': '4116:13445',
  'type=RADIO, size=MEDIUM, state=LOADING': '4116:12799',
  'type=RADIO, size=LARGE, state=LOADING': '4116:12638',
  'type=TOGGLE, size=SMALL, state=LOADING': '4116:13455',
  'type=TOGGLE, size=MEDIUM, state=LOADING': '4116:12809',
  'type=TOGGLE, size=LARGE, state=LOADING': '4116:12674',
};

/// The width of the stand-in for a menu surface every row draws in, the frame
/// width of every Figma variant.
const double _menuWidth = 280;

/// The menu widths of the narrow rows, down to the least width of a large menu.
const _narrowWidths = [320.0, 280.0, 200.0];

const _sampleLabel = SampleText(th: 'รายการเมนู', en: 'Menu item');
const _sampleDescription = SampleText(
  th: 'คำอธิบายสั้น ๆ ของตัวเลือก',
  en: 'Helpful description of the option',
);
const _sampleLongLabel = SampleText(
  th: 'คัดลอกลิงก์ไปยังหน้านี้',
  en: 'Copy a link to this page',
);
const _sampleBadge = SampleText(th: 'ป้าย', en: 'Badge');
const _sampleGroup = SampleText(th: 'ชื่อกลุ่ม', en: 'Group heading');
const _sampleMoreLabel = SampleText(
  th: 'เพิ่มเติมเกี่ยวกับกลุ่ม',
  en: 'More about the group',
);
const _sampleGroupDetail = SampleText(
  th: 'รายละเอียดของกลุ่ม',
  en: 'Details of the group',
);
const _sampleRowMoreLabel = SampleText(
  th: 'เพิ่มเติมเกี่ยวกับรายการ',
  en: 'More about the item',
);
const _sampleRowDetail = SampleText(
  th: 'รายละเอียดของรายการ',
  en: 'Details of the item',
);
const _sampleSearch = SampleText(th: 'ค้นหา', en: 'Search');
const _sampleSubmenuFirst = SampleText(th: 'ตัวเลือกแรก', en: 'First option');
const _sampleSubmenuSecond = SampleText(
  th: 'ตัวเลือกที่สอง',
  en: 'Second option',
);
const _sampleSlot = SampleText(
  th: 'แถวที่แอปวาดเอง',
  en: 'A row the app draws',
);

final _copyShortcut = StratumKeyboardShortcut(
  id: 'copy',
  keys: const [StratumKey.primary(), StratumKey.character('C')],
  onInvoked: () {},
);

/// The shortcut whose caps the Figma variants draw.
final _sampleShortcut = StratumKeyboardShortcut(
  id: 'sample',
  keys: const [
    StratumKey.primary(),
    StratumKey.shift(),
    StratumKey.character('S'),
  ],
  onInvoked: () {},
);

/// Draws [child] on the popover surface color in a column [width] wide, the
/// stand-in for a menu surface.
Widget _surface(
  BuildContext context,
  Widget child, {
  double width = _menuWidth,
}) => ContainerLayout(
  style: WidgetStyle(
    width: width,
    backgroundColor: context.theme.color.background.control.popover,
  ),
  child: child,
);

MenuItemRow _menuRow(
  StratumMenuItem item, [
  WidgetSize size = WidgetSize.large,
]) => MenuItemRow(item: item, size: size);

/// The Playground's row around [item], with the params [args] sets.
MenuItemRow _playgroundMenuRow(
  BuildContext context,
  MenuItemKnobsArgs args,
  StratumMenuItem item, {
  VoidCallback? onPressed,
  ValueChanged<bool>? onHover,
}) => MenuItemRow(
  item: item,
  moreButton: slotFor(context, args.moreButton, name: 'moreButton'),
  isInMenu: args.isInMenu,
  isExpanded: args.isExpanded,
  size: args.size,
  onPressed: onPressed,
  onHover: onHover,
);

/// Whether a row of [kind] can open a submenu.
bool _takesSubmenu(MenuRowKind kind) =>
    kind == MenuRowKind.action ||
    kind == MenuRowKind.destructiveAction ||
    kind == MenuRowKind.groupHeading;

/// The row of [kind], given every part that kind draws.
StratumMenuItem _itemOf(
  MenuRowKind kind, {
  required String label,
  String? description,
  StratumIconContent? lead,
  StratumIconStyle leadStyle = StratumIconStyle.ghost,
  StratumMenuItemBadge? badge,
  StratumKeyboardShortcut? shortcut,
  Widget? right,
  List<StratumMenuItem>? submenu,
  bool disabled = false,
  bool loading = false,
  bool value = false,
  ValueChanged<bool>? onChanged,
  ValueChanged<String>? onTextChanged,
  VoidCallback? onPressed,
  VoidCallback? onContentPressed,
}) => switch (kind) {
  MenuRowKind.action || MenuRowKind.destructiveAction => StratumMenuItem.action(
    label: label,
    description: description,
    lead: lead,
    leadStyle: leadStyle,
    badge: badge,
    shortcut: shortcut,
    isDestructive: kind == MenuRowKind.destructiveAction,
    disabled: disabled,
    loading: loading,
    submenu: submenu,
    onPressed: submenu == null ? onPressed : null,
  ),
  MenuRowKind.checkbox => StratumMenuItem.checkbox(
    label: label,
    description: description,
    lead: lead,
    leadStyle: leadStyle,
    badge: badge,
    shortcut: shortcut,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
    onContentPressed: onContentPressed,
  ),
  MenuRowKind.radio => StratumMenuItem.radio(
    label: label,
    description: description,
    lead: lead,
    leadStyle: leadStyle,
    badge: badge,
    shortcut: shortcut,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
    onContentPressed: onContentPressed,
  ),
  MenuRowKind.toggle => StratumMenuItem.toggle(
    label: label,
    description: description,
    lead: lead,
    leadStyle: leadStyle,
    badge: badge,
    shortcut: shortcut,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
    onContentPressed: onContentPressed,
  ),
  MenuRowKind.textField => StratumMenuItem.textField(
    semanticLabel: label,
    placeholder: description,
    onChanged: onTextChanged,
  ),
  MenuRowKind.groupHeading => StratumMenuItem.groupHeading(
    label,
    badge: badge,
    lead: lead,
    leadStyle: leadStyle,
    right: right,
    submenu: submenu,
  ),
  MenuRowKind.divider => const StratumMenuItem.divider(),
  MenuRowKind.slot => StratumMenuItem.slot(
    child: Text(label),
    semanticLabel: label,
    disabled: disabled,
    onPressed: onPressed,
  ),
};

/// A fresh set of knobs: one per constructor param, then one per row part.
MenuItemKnobsArgs _knobs() => MenuItemKnobsArgs(
  size: EnumArg<WidgetSize>(WidgetSize.large, name: 'size', values: _menuSizes),
  lead: presetKnob('lead', menuLeadPresets),
  badge: PresetArg(
    menuCountBadgePreset,
    name: 'badge',
    values: menuBadgePresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
MenuItemKnobsArgs _fixedKnobs() => MenuItemKnobsArgs.fixed(
  lead: const Preset.none(),
  badge: menuCountBadgePreset,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
MenuItemRow _frameChild(BuildContext context, MenuItemKnobsArgs args) =>
    _menuRow(
      StratumMenuItem.action(label: _sampleLabel.of(context), onPressed: () {}),
    );

/// Holds a value and sets it on each change, so a story's row answers a tap;
/// a new [initial] under a new key starts it again.
class _Live extends StatefulWidget {
  const _Live({super.key, required this.initial, required this.builder});

  final bool initial;
  final Widget Function(
    BuildContext context,
    bool value,
    ValueChanged<bool> set,
  )
  builder;

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late bool _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The Playground's row, drawn from [args]; a kind ignores a part it never
/// shows.
MenuItemRow _playgroundRow(
  BuildContext context,
  MenuItemKnobsArgs args, {
  bool value = false,
  ValueChanged<bool>? onChanged,
  ValueChanged<String>? onTextChanged,
  VoidCallback? onPressed,
  VoidCallback? onContentPressed,
  ValueChanged<bool>? onHover,
}) => _playgroundMenuRow(
  context,
  args,
  _itemOf(
    args.item,
    label: args.label,
    description: args.description.isEmpty ? null : args.description,
    lead: args.lead.build(context),
    leadStyle: args.leadStyle,
    badge: args.badge.build(context),
    shortcut: args.shortcut ? _copyShortcut : null,
    right: slotFor(context, args.right, name: 'right'),
    submenu: args.showSubmenu && _takesSubmenu(args.item)
        ? [
            StratumMenuItem.action(
              label: _sampleSubmenuFirst.of(context),
              onPressed: () {},
            ),
            StratumMenuItem.action(
              label: _sampleSubmenuSecond.of(context),
              onPressed: () {},
            ),
          ]
        : null,
    disabled: args.disabled,
    loading: args.loading,
    value: value,
    onChanged: onChanged,
    onTextChanged: onTextChanged,
    onPressed: onPressed,
    onContentPressed: onContentPressed,
  ),
  onPressed: onPressed,
  onHover: onHover,
);

/// The Playground's stage: a host that keeps the value the user flips until
/// the kind or the `value` knob changes, with the callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  MenuItemKnobsArgs args,
) => playgroundSetup(
  context,
  _Live(
    key: ValueKey((args.item, args.value)),
    initial: args.value,
    builder: (context, value, set) {
      final reportPressed = reportCallback(context, 'onPressed');
      final reportChanged = reportValue<bool>(context, 'onChanged');
      final row = _playgroundRow(
        context,
        args,
        value: value,
        onPressed: reportPressed,
        onContentPressed: args.split
            ? reportCallback(context, 'onContentPressed')
            : null,
        onChanged: (next) {
          reportChanged(next);
          set(next);
        },
        onTextChanged: reportValue<String>(context, 'onChanged'),
        onHover: reportValue<bool>(context, 'onHover'),
      );
      return reportShortcuts(
        [_copyShortcut],
        child: _surface(
          context,
          // A row that reads by a menu role needs the menu around it.
          args.isInMenu
              ? Semantics(
                  container: true,
                  explicitChildNodes: true,
                  role: SemanticsRole.menu,
                  label: args.label,
                  child: row,
                )
              : row,
        ),
      );
    },
  ),
  args,
);

/// The row of [kind] with the parts the design shows by default, as a Variants
/// cell draws it: no lead, a caret on an action, and an unchecked control.
/// [hasSubmenu] gives a group heading its caret too.
StratumMenuItem _sampleItem(
  BuildContext context,
  MenuRowKind kind, {
  StratumIconContent? lead,
  Widget? right,
  bool hasSubmenu = false,
  bool disabled = false,
  bool loading = false,
  bool value = false,
  VoidCallback? onContentPressed,
}) {
  if (kind == MenuRowKind.slot) {
    return StratumMenuItem.slot(
      semanticLabel: _sampleSlot.of(context),
      disabled: disabled,
      onPressed: () {},
      child: const StratumSlot(),
    );
  }
  final isAction =
      kind == MenuRowKind.action || kind == MenuRowKind.destructiveAction;
  return _itemOf(
    kind,
    label: switch (kind) {
      MenuRowKind.groupHeading => _sampleGroup.of(context),
      MenuRowKind.textField => _sampleSearch.of(context),
      _ => _sampleLabel.of(context),
    },
    description: kind == MenuRowKind.textField
        ? _sampleSearch.of(context)
        : _sampleDescription.of(context),
    lead: lead,
    badge: StratumMenuItemBadge.text(_sampleBadge.of(context)),
    shortcut: _sampleShortcut,
    right: right,
    submenu: isAction || (hasSubmenu && kind == MenuRowKind.groupHeading)
        ? [StratumMenuItem.action(label: _sampleSubmenuFirst.of(context))]
        : null,
    disabled: disabled,
    loading: loading,
    value: value,
    onChanged: (_) {},
    onPressed: () {},
    onContentPressed: onContentPressed,
  );
}

/// The kinds the Figma set draws HOVERED, PRESSED, and DISABLED looks for.
const _pressableKinds = [
  MenuRowKind.action,
  MenuRowKind.destructiveAction,
  MenuRowKind.checkbox,
  MenuRowKind.radio,
  MenuRowKind.toggle,
  MenuRowKind.slot,
];

/// The kinds the Figma set draws a LOADING look for.
const _loadingKinds = [
  MenuRowKind.action,
  MenuRowKind.destructiveAction,
  MenuRowKind.checkbox,
  MenuRowKind.radio,
  MenuRowKind.toggle,
];

/// The states of the Figma set a cell draws.
enum _FigmaState { normal, hovered, pressed, disabled, loading }

/// The name the Figma set gives [kind].
String _figmaTypeOf(MenuRowKind kind) => switch (kind) {
  MenuRowKind.action => 'ACTION',
  MenuRowKind.destructiveAction => 'ACTION_DESTRUCTIVE',
  MenuRowKind.checkbox => 'CHECKBOX',
  MenuRowKind.radio => 'RADIO',
  MenuRowKind.toggle => 'TOGGLE',
  MenuRowKind.textField => 'TEXT_FIELD',
  MenuRowKind.groupHeading => 'GROUP_HEADING',
  MenuRowKind.divider => 'DIVIDER',
  MenuRowKind.slot => 'SLOT',
};

/// The caption of the cell that draws one Figma variant: its name and node id.
String _figmaCaption(MenuRowKind kind, WidgetSize size, _FigmaState state) {
  final variant =
      'type=${_figmaTypeOf(kind)}, size=${size.name.toUpperCase()}, '
      'state=${state.name.toUpperCase()}';
  return '$variant · ${_variantIds[variant]}';
}

/// The Figma variants of [kind] in [state], one cell per size. A pressed row
/// that changes a value draws it on, as Figma does.
VariantSection _figmaSection(
  BuildContext context,
  String title,
  MenuRowKind kind, [
  _FigmaState state = _FigmaState.normal,
]) => VariantSection(
  title: title,
  cells: [
    for (final size in _menuSizes)
      VariantCell(
        caption: _figmaCaption(kind, size, state),
        child: _surface(
          context,
          MenuItemRow(
            item: _sampleItem(
              context,
              kind,
              hasSubmenu: true,
              disabled: state == _FigmaState.disabled,
              loading: state == _FigmaState.loading,
              value: state == _FigmaState.pressed,
            ),
            size: size,
            // ignore: invalid_use_of_internal_member, no pointer rests on a cell.
            forcedState: switch (state) {
              _FigmaState.hovered => FullWidgetState.hovered,
              _FigmaState.pressed => FullWidgetState.pressed,
              _ => null,
            },
          ),
        ),
      ),
  ],
);

/// A group heading with [lead] or [right], which no Figma variant draws, at
/// each size.
VariantSection _headingPartSection(
  BuildContext context,
  String title, {
  StratumIconContent? lead,
  Widget? right,
}) => VariantSection(
  title: title,
  cells: [
    for (final size in _menuSizes)
      VariantCell(
        caption: noFigmaVariantCaption(size.name),
        child: _surface(
          context,
          _menuRow(
            _sampleItem(
              context,
              MenuRowKind.groupHeading,
              lead: lead,
              right: right,
            ),
            size,
          ),
        ),
      ),
  ],
);

/// A group heading with a more button at each size.
VariantSection _headingMoreButtonSection(BuildContext context) =>
    VariantSection(
      title: 'Group heading with a more button',
      cells: [
        for (final size in _menuSizes)
          VariantCell(
            caption: noFigmaVariantCaption(size.name),
            child: _surface(
              context,
              MenuItemRow(
                item: _sampleItem(context, MenuRowKind.groupHeading),
                moreButton: MenuMoreButton(
                  popover: Text(_sampleGroupDetail.of(context)),
                  semanticLabel: _sampleMoreLabel.of(context),
                ),
                size: size,
              ),
            ),
          ),
      ],
    );

/// A group heading with a submenu at each size, alone and with a more button
/// before its caret.
VariantSection _headingSubmenuSection(BuildContext context) => VariantSection(
  title: 'Group heading with a submenu',
  cells: [
    for (final hasMoreButton in const [false, true])
      for (final size in _menuSizes)
        VariantCell(
          caption: noFigmaVariantCaption(
            hasMoreButton ? '${size.name}, more button' : size.name,
          ),
          child: _surface(
            context,
            MenuItemRow(
              item: StratumMenuItem.groupHeading(
                _sampleGroup.of(context),
                submenu: [
                  StratumMenuItem.action(
                    label: _sampleSubmenuFirst.of(context),
                  ),
                ],
              ),
              moreButton: hasMoreButton
                  ? MenuMoreButton(
                      popover: Text(_sampleGroupDetail.of(context)),
                      semanticLabel: _sampleMoreLabel.of(context),
                    )
                  : null,
              size: size,
            ),
          ),
        ),
  ],
);

/// An action row with a more button before the caret of its submenu, at each
/// size.
VariantSection _actionBothPartsSection(BuildContext context) => VariantSection(
  title: 'Action with a more button and a submenu',
  cells: [
    for (final size in _menuSizes)
      VariantCell(
        caption: noFigmaVariantCaption(size.name),
        child: _surface(
          context,
          MenuItemRow(
            item: StratumMenuItem.action(
              label: _sampleLabel.of(context),
              submenu: [
                StratumMenuItem.action(label: _sampleSubmenuFirst.of(context)),
              ],
            ),
            moreButton: MenuMoreButton(
              popover: Text(_sampleRowDetail.of(context)),
              semanticLabel: _sampleRowMoreLabel.of(context),
            ),
            size: size,
          ),
        ),
      ),
  ],
);

/// A count badge on the three rows that size or place it differently; the cells
/// of each kind show a text badge.
VariantSection _countBadgeSection(BuildContext context) => VariantSection(
  title: 'Count badge',
  cells: [
    for (final kind in const [
      MenuRowKind.action,
      MenuRowKind.destructiveAction,
      MenuRowKind.groupHeading,
    ])
      VariantCell(
        caption: noFigmaVariantCaption(kind.title),
        child: _surface(
          context,
          _menuRow(
            _itemOf(
              kind,
              label: kind == MenuRowKind.groupHeading
                  ? _sampleGroup.of(context)
                  : _sampleLabel.of(context),
              badge: const StratumMenuItemBadge.count(3),
              onPressed: () {},
            ),
          ),
        ),
      ),
  ],
);

/// The checkbox, radio, and toggle rows while on, enabled and disabled.
VariantSection _checkedSection(BuildContext context) => VariantSection(
  title: 'Checked',
  cells: [
    for (final disabled in const [false, true])
      for (final kind in const [
        MenuRowKind.checkbox,
        MenuRowKind.radio,
        MenuRowKind.toggle,
      ])
        VariantCell(
          caption: noFigmaVariantCaption(
            disabled ? '${kind.title}, disabled' : kind.title,
          ),
          child: _surface(
            context,
            _menuRow(
              _sampleItem(context, kind, value: true, disabled: disabled),
            ),
          ),
        ),
  ],
);

/// The checkbox, radio, and toggle rows split in two, with a lead and a
/// description: each at every size, then disabled and loading at large. The
/// split is a property of the row, not a Figma variant.
VariantSection _splitSection(BuildContext context) {
  const kinds = [MenuRowKind.checkbox, MenuRowKind.radio, MenuRowKind.toggle];
  VariantCell cell(
    MenuRowKind kind,
    String caption, {
    WidgetSize size = WidgetSize.large,
    bool disabled = false,
    bool loading = false,
  }) => VariantCell(
    caption: noFigmaVariantCaption('${kind.title}, $caption'),
    child: _surface(
      context,
      _menuRow(
        _sampleItem(
          context,
          kind,
          lead: const StratumIconContent.icon(
            PhosphorIconsRegular.pencilSimple,
            filled: PhosphorIconsFill.pencilSimple,
          ),
          disabled: disabled,
          loading: loading,
          onContentPressed: () {},
        ),
        size,
      ),
    ),
  );
  return VariantSection(
    title: 'Split',
    cells: [
      for (final kind in kinds)
        for (final size in _menuSizes) cell(kind, size.name, size: size),
      for (final kind in kinds) ...[
        cell(kind, 'disabled', disabled: true),
        cell(kind, 'loading', loading: true),
      ],
    ],
  );
}

/// Each row in ever narrower menus: a long label is cut, then the shortcut keys
/// hide, while a short label keeps them.
VariantSection _narrowSection(BuildContext context) => VariantSection(
  title: 'Narrow menu',
  cells: [
    for (final (name, label, badge) in [
      ('long label and badge', _sampleLongLabel, _sampleBadge),
      ('long label', _sampleLongLabel, null),
      ('short label', _sampleLabel, null),
    ])
      for (final width in _narrowWidths)
        VariantCell(
          caption: noFigmaVariantCaption('$name, ${width.round()} px'),
          child: _surface(
            context,
            _menuRow(
              StratumMenuItem.action(
                label: label.of(context),
                badge: badge == null
                    ? null
                    : StratumMenuItemBadge.text(badge.of(context)),
                shortcut: _sampleShortcut,
                onPressed: () {},
              ),
            ),
            width: width,
          ),
        ),
  ],
);

/// An action row with each content a lead takes.
VariantSection _leadContentSection(BuildContext context) => VariantSection(
  title: 'Lead content',
  cells: [
    for (final preset in menuLeadPresets)
      if (preset.build(context) case final lead?)
        VariantCell(
          caption: noFigmaVariantCaption(preset.name),
          child: _surface(
            context,
            _menuRow(
              StratumMenuItem.action(
                label: _sampleLabel.of(context),
                lead: lead,
                onPressed: () {},
              ),
            ),
          ),
        ),
  ],
);

/// An action row with a glyph lead in each style.
VariantSection _leadStyleSection(BuildContext context) => VariantSection(
  title: 'Lead style',
  cells: [
    for (final style in StratumIconStyle.values)
      VariantCell(
        caption: noFigmaVariantCaption(style.name),
        child: _surface(
          context,
          _menuRow(
            StratumMenuItem.action(
              label: _sampleLabel.of(context),
              lead: const StratumIconContent.icon(
                PhosphorIconsRegular.pencilSimple,
                filled: PhosphorIconsFill.pencilSimple,
              ),
              leadStyle: style,
              onPressed: () {},
            ),
          ),
        ),
      ),
  ],
);

/// Every kind at every size, then the HOVERED, PRESSED, DISABLED, and LOADING
/// looks of the kinds that draw them.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final kind in MenuRowKind.values)
      _figmaSection(context, kind.title, kind),
    _headingPartSection(
      context,
      'Group heading with a lead',
      lead: const StratumIconContent.emoji('🎉'),
    ),
    _headingPartSection(
      context,
      'Group heading with a right slot',
      right: slotFor(context, SlotPreset.text, name: 'right'),
    ),
    _headingMoreButtonSection(context),
    _headingSubmenuSection(context),
    _actionBothPartsSection(context),
    _countBadgeSection(context),
    _checkedSection(context),
    _splitSection(context),
    _narrowSection(context),
    _leadContentSection(context),
    _leadStyleSection(context),
    for (final kind in _pressableKinds)
      _figmaSection(
        context,
        '${kind.title} hovered',
        kind,
        _FigmaState.hovered,
      ),
    for (final kind in _pressableKinds)
      _figmaSection(
        context,
        '${kind.title} pressed',
        kind,
        _FigmaState.pressed,
      ),
    for (final kind in _pressableKinds)
      _figmaSection(
        context,
        '${kind.title} disabled',
        kind,
        _FigmaState.disabled,
      ),
    for (final kind in _loadingKinds)
      _figmaSection(
        context,
        '${kind.title} loading',
        kind,
        _FigmaState.loading,
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundRow(context, args),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) =>
      shortcutReport([_sampleShortcut], child: _variantsGrid(context)),
);

/// The row at its defaults, the Accessibility scenarios' component.
Widget _row(BuildContext context) => _surface(
  context,
  _menuRow(
    StratumMenuItem.action(
      label: _sampleLabel.of(context),
      description: _sampleDescription.of(context),
      lead: const StratumIconContent.icon(PhosphorIconsRegular.pencilSimple),
      badge: const StratumMenuItemBadge.count(3),
      shortcut: _copyShortcut,
      onPressed: () {},
    ),
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive'),
    cue: const SampleText(
      th: 'ป้ายที่เป็นคำกริยา และวางหลังเส้นคั่น',
      en: 'A verb label, after a divider',
    ),
    build: (context) => _surface(
      context,
      ColumnLayout(
        children: [
          _menuRow(const StratumMenuItem.divider()),
          _menuRow(
            StratumMenuItem.action(
              label: _sampleLabel.of(context),
              isDestructive: true,
              onPressed: () {},
            ),
          ),
        ],
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => _surface(
      context,
      _menuRow(
        StratumMenuItem.action(
          label: _sampleLabel.of(context),
          disabled: true,
          onPressed: () {},
        ),
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เลือกแล้ว', en: 'Checked'),
    cue: const SampleText(
      th: 'เครื่องหมายถูกในกล่อง',
      en: 'The checkmark in the box',
    ),
    build: (context) => _surface(
      context,
      _menuRow(
        StratumMenuItem.checkbox(
          label: _sampleLabel.of(context),
          value: true,
          onChanged: (_) {},
        ),
      ),
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _row, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, child, args) => shortcutReport([
    _copyShortcut,
  ], child: accessibilitySetup(context, child, args)),
);

const _editorScenario = 'Editor - editing commands with their shortcuts';
const _documentsScenario = 'Documents - sorting and filtering a list';
const _settingsScenario = 'Settings - switching a setting in place';
const _alertsScenario =
    'Notifications - switching an alert or opening its page';
const _calendarScenario = 'Calendar - showing a calendar or opening its page';
const _searchScenario = 'Search - a search field above its results';
const _storageScenario =
    'Storage - rows waiting for data and one not available';

/// A menu of [rows] on the popover surface, centered and padded.
Widget _menuScene(BuildContext context, List<Widget> rows) => Center(
  heightFactor: 1,
  child: Padding(
    padding: EdgeInsets.all(context.theme.space.md),
    child: _surface(
      context,
      ColumnLayout(mainAxisSize: MainAxisSize.min, children: rows),
    ),
  ),
);

String _text(BuildContext context, String th, String en) =>
    SampleText(th: th, en: en).of(context);

Widget _editorScene(BuildContext _) => MenuEditorScene(
  menuBuilder: (context, items) =>
      _menuScene(context, [for (final item in items) _menuRow(item)]),
);

/// The Documents menu: one sort order out of three, then two filters.
class _DocumentsMenu extends StatefulWidget {
  const _DocumentsMenu();

  @override
  State<_DocumentsMenu> createState() => _DocumentsMenuState();
}

class _DocumentsMenuState extends State<_DocumentsMenu> {
  int _order = 0;
  bool _shared = true;
  bool _starred = false;

  @override
  Widget build(BuildContext context) {
    final orders = [
      _text(context, 'ใหม่สุดก่อน', 'Newest first'),
      _text(context, 'เก่าสุดก่อน', 'Oldest first'),
      _text(context, 'ตามชื่อ', 'By name'),
    ];
    return _menuScene(context, [
      _menuRow(
        StratumMenuItem.groupHeading(_text(context, 'เรียงตาม', 'Sort by')),
      ),
      for (var i = 0; i < orders.length; i++)
        _menuRow(
          StratumMenuItem.radio(
            label: orders[i],
            value: _order == i,
            onChanged: (_) => setState(() => _order = i),
          ),
        ),
      _menuRow(const StratumMenuItem.divider()),
      _menuRow(
        StratumMenuItem.groupHeading(
          _text(context, 'แสดง', 'Show'),
          badge: const StratumMenuItemBadge.count(2),
        ),
      ),
      _menuRow(
        StratumMenuItem.checkbox(
          label: _text(context, 'แชร์ให้ฉัน', 'Shared with me'),
          value: _shared,
          onChanged: (next) => setState(() => _shared = next),
        ),
      ),
      _menuRow(
        StratumMenuItem.checkbox(
          label: _text(context, 'ติดดาว', 'Starred'),
          value: _starred,
          onChanged: (next) => setState(() => _starred = next),
        ),
      ),
    ]);
  }
}

/// The Settings menu: two settings that switch in place.
class _SettingsMenu extends StatefulWidget {
  const _SettingsMenu();

  @override
  State<_SettingsMenu> createState() => _SettingsMenuState();
}

class _SettingsMenuState extends State<_SettingsMenu> {
  bool _dark = false;
  bool _alerts = true;

  @override
  Widget build(BuildContext context) => _menuScene(context, [
    _menuRow(
      StratumMenuItem.toggle(
        label: _text(context, 'โหมดมืด', 'Dark mode'),
        description: _text(
          context,
          'เปลี่ยนสีของทั้งแอป',
          'Changes the colors of the whole app',
        ),
        value: _dark,
        onChanged: (next) => setState(() => _dark = next),
      ),
    ),
    _menuRow(
      StratumMenuItem.toggle(
        label: _text(context, 'การแจ้งเตือน', 'Notifications'),
        value: _alerts,
        onChanged: (next) => setState(() => _alerts = next),
      ),
    ),
  ]);
}

/// A menu of split rows that hold their own values: the control of a row sets
/// it, and the text stands for the page the row would open.
class _SplitMenu extends StatefulWidget {
  const _SplitMenu({required this.kind, required this.rows});

  /// Checkbox or toggle, the kinds that switch one row at a time.
  final MenuRowKind kind;

  /// The label and description of each row; all but the last start on.
  final List<(SampleText, SampleText)> rows;

  @override
  State<_SplitMenu> createState() => _SplitMenuState();
}

class _SplitMenuState extends State<_SplitMenu> {
  late final List<bool> _values = [
    for (var i = 0; i < widget.rows.length; i++) i < widget.rows.length - 1,
  ];

  @override
  Widget build(BuildContext context) => _menuScene(context, [
    for (final (i, (label, description)) in widget.rows.indexed)
      _menuRow(
        _itemOf(
          widget.kind,
          label: label.of(context),
          description: description.of(context),
          value: _values[i],
          onChanged: (next) => setState(() => _values[i] = next),
          onContentPressed: () {},
        ),
      ),
  ]);
}

const _alertRows = [
  (
    SampleText(th: 'แจ้งเตือนโปรโมชัน', en: 'Promotion alerts'),
    SampleText(th: 'เลือกเสียงและเวลา', en: 'Choose sounds and times'),
  ),
  (
    SampleText(th: 'อัปเดตคำสั่งซื้อ', en: 'Order updates'),
    SampleText(th: 'พุชและอีเมล', en: 'Push and email'),
  ),
  (
    SampleText(th: 'แจ้งเตือนความปลอดภัย', en: 'Security alerts'),
    SampleText(th: 'พุช อีเมล และ SMS', en: 'Push, email, and SMS'),
  ),
];

const _calendarRows = [
  (
    SampleText(th: 'ปฏิทินงาน', en: 'Work calendar'),
    SampleText(th: '12 กิจกรรมในสัปดาห์นี้', en: '12 events this week'),
  ),
  (
    SampleText(th: 'ส่วนตัว', en: 'Personal'),
    SampleText(th: '4 กิจกรรมในสัปดาห์นี้', en: '4 events this week'),
  ),
  (
    SampleText(th: 'วันเกิด', en: 'Birthdays'),
    SampleText(th: '2 กิจกรรมในสัปดาห์นี้', en: '2 events this week'),
  ),
];

Widget _searchScene(BuildContext context) => _menuScene(context, [
  _menuRow(
    StratumMenuItem.textField(
      semanticLabel: _text(context, 'ค้นหาผู้ติดต่อ', 'Search contacts'),
      placeholder: _text(context, 'ค้นหา', 'Search'),
    ),
  ),
  _menuRow(
    StratumMenuItem.groupHeading(
      _text(context, 'รายการโปรด', 'Favorites'),
      badge: const StratumMenuItemBadge.count(2),
    ),
  ),
  _menuRow(
    StratumMenuItem.action(
      label: _text(context, 'สมหญิง ใจดี', 'Somying Jaidee'),
      lead: const StratumIconContent.circleAvatar(initials: 'SJ'),
      onPressed: () {},
    ),
  ),
  _menuRow(
    StratumMenuItem.action(
      label: _text(context, 'อนันต์ สุขสันต์', 'Anan Suksan'),
      lead: const StratumIconContent.circleAvatar(initials: 'AS'),
      onPressed: () {},
    ),
  ),
]);

Widget _storageScene(BuildContext context) => _menuScene(context, [
  for (var i = 0; i < 3; i++)
    _menuRow(
      StratumMenuItem.action(
        label: _text(context, 'กำลังโหลด', 'Loading'),
        loading: true,
        onPressed: () {},
      ),
    ),
  _menuRow(
    StratumMenuItem.action(
      label: _text(context, 'แชร์โฟลเดอร์', 'Share folder'),
      description: _text(
        context,
        'ใช้ไม่ได้ในโฟลเดอร์ที่เป็นของคนอื่น',
        'Not available in a folder owned by someone else',
      ),
      lead: const StratumIconContent.icon(PhosphorIconsRegular.folder),
      disabled: true,
      onPressed: () {},
    ),
  ),
]);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _editorScenario, scene: _editorScene),
    ExampleScenario(
      name: _documentsScenario,
      scene: (_) => const _DocumentsMenu(),
    ),
    ExampleScenario(
      name: _settingsScenario,
      scene: (_) => const _SettingsMenu(),
    ),
    ExampleScenario(
      name: _alertsScenario,
      scene: (_) =>
          const _SplitMenu(kind: MenuRowKind.toggle, rows: _alertRows),
    ),
    ExampleScenario(
      name: _calendarScenario,
      scene: (_) =>
          const _SplitMenu(kind: MenuRowKind.checkbox, rows: _calendarRows),
    ),
    ExampleScenario(name: _searchScenario, scene: _searchScene),
    ExampleScenario(name: _storageScenario, scene: _storageScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
