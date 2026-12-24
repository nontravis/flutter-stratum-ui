import 'package:flutter/semantics.dart' show SemanticsRole;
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
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'menu_item_knobs.dart';

part 'menu_item.stories.g.dart';
part 'menu_item.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumShortcutScope(
  shortcuts: [_copyShortcut],
  child: StratumPopupMenu(
    useRootNavigator: false,
    triggerLabel: 'Edit',
    items: [
      StratumMenuItem.action(label: 'Copy', shortcut: _copyShortcut),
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

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55838-84071',
  ),
  usage: _$usage,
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
    'The whole row is one tap target; its checkbox, radio, or toggle is '
        'drawn only and takes no focus of its own.',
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

/// The width of the stand-in for a menu surface every row draws in.
const double _menuWidth = 280;

const _sampleLabel = SampleText(th: 'รายการเมนู', en: 'Menu item');
const _sampleDescription = SampleText(
  th: 'คำอธิบายสั้น ๆ ของตัวเลือก',
  en: 'Helpful description of the option',
);
const _sampleBadge = SampleText(th: 'ใหม่', en: 'New');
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

final _pasteShortcut = StratumKeyboardShortcut(
  id: 'paste',
  keys: const [StratumKey.primary(), StratumKey.character('V')],
  onInvoked: () {},
);

/// Draws [child] on the popover surface color in a column [_menuWidth] wide,
/// the stand-in for a menu surface, under a scope that declares the shortcuts
/// its rows show.
Widget _frame(BuildContext context, Widget child) => StratumShortcutScope(
  shortcuts: [_copyShortcut, _pasteShortcut],
  child: ContainerLayout(
    style: WidgetStyle(
      width: _menuWidth,
      backgroundColor: context.theme.color.background.control.popover,
    ),
    child: child,
  ),
);

MenuItemRow _menuRow(
  StratumMenuItem item, [
  WidgetSize size = WidgetSize.large,
]) => MenuItemRow(item: item, size: size);

/// The Playground's row around [item], with the params [args] sets.
MenuItemRow _playgroundMenuRow(
  BuildContext context,
  MenuItemKnobsArgs args,
  StratumMenuItem item,
) => MenuItemRow(
  item: item,
  moreButton: slotFor(context, args.moreButton, name: 'moreButton'),
  isInMenu: args.isInMenu,
  isExpanded: args.isExpanded,
  size: args.size,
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
  VoidCallback? onPressed,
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
  ),
  MenuRowKind.textField => StratumMenuItem.textField(
    semanticLabel: label,
    placeholder: description,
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
  VoidCallback? onPressed,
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
    onPressed: onPressed,
  ),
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
        onChanged: (next) {
          reportChanged(next);
          set(next);
        },
      );
      return _frame(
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
      );
    },
  ),
  args,
);

/// The row of [kind] with the parts the design shows by default, as a Variants
/// cell draws it: no lead, a caret on an action, and an unchecked control.
StratumMenuItem _sampleItem(
  BuildContext context,
  MenuRowKind kind, {
  StratumIconContent? lead,
  Widget? right,
  bool disabled = false,
  bool loading = false,
  bool value = false,
}) {
  final isAction =
      kind == MenuRowKind.action || kind == MenuRowKind.destructiveAction;
  return _itemOf(
    kind,
    label: switch (kind) {
      MenuRowKind.groupHeading => _sampleGroup.of(context),
      MenuRowKind.textField => _sampleSearch.of(context),
      MenuRowKind.slot => _sampleSlot.of(context),
      _ => _sampleLabel.of(context),
    },
    description: kind == MenuRowKind.textField
        ? _sampleSearch.of(context)
        : _sampleDescription.of(context),
    lead: lead,
    badge: StratumMenuItemBadge.text(_sampleBadge.of(context)),
    shortcut: _copyShortcut,
    right: right,
    submenu: isAction
        ? [StratumMenuItem.action(label: _sampleSubmenuFirst.of(context))]
        : null,
    disabled: disabled,
    loading: loading,
    value: value,
    onChanged: (_) {},
    onPressed: () {},
  );
}

/// The kinds the Figma set draws a DISABLED look for.
const _disabledKinds = [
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

VariantSection _variantSection(
  BuildContext context,
  String title,
  MenuRowKind kind, {
  StratumIconContent? lead,
  Widget? right,
  bool disabled = false,
  bool loading = false,
}) => VariantSection(
  title: title,
  cells: [
    for (final size in _menuSizes)
      VariantCell(
        caption: size.name,
        child: _frame(
          context,
          _menuRow(
            _sampleItem(
              context,
              kind,
              lead: lead,
              right: right,
              disabled: disabled,
              loading: loading,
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
            caption: size.name,
            child: _frame(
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
          caption: hasMoreButton ? '${size.name}, more button' : size.name,
          child: _frame(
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
        caption: size.name,
        child: _frame(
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
        caption: kind.title,
        child: _frame(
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
          caption: disabled ? '${kind.title}, disabled' : kind.title,
          child: _frame(
            context,
            _menuRow(
              _sampleItem(context, kind, value: true, disabled: disabled),
            ),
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
          caption: preset.name,
          child: _frame(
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
        caption: style.name,
        child: _frame(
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

/// Every kind at every size, then the DISABLED and LOADING looks of the kinds
/// that draw them.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final kind in MenuRowKind.values)
      _variantSection(context, kind.title, kind),
    _variantSection(
      context,
      'Group heading with a lead',
      MenuRowKind.groupHeading,
      lead: const StratumIconContent.emoji('🎉'),
    ),
    _variantSection(
      context,
      'Group heading with a right slot',
      MenuRowKind.groupHeading,
      right: slotFor(context, SlotPreset.text, name: 'right'),
    ),
    _headingMoreButtonSection(context),
    _headingSubmenuSection(context),
    _actionBothPartsSection(context),
    _countBadgeSection(context),
    _checkedSection(context),
    _leadContentSection(context),
    _leadStyleSection(context),
    for (final kind in _disabledKinds)
      _variantSection(context, '${kind.title} disabled', kind, disabled: true),
    for (final kind in _loadingKinds)
      _variantSection(context, '${kind.title} loading', kind, loading: true),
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
  setup: (context, _, _) => _variantsGrid(context),
);

/// The row at its defaults, the Accessibility scenarios' component.
Widget _row(BuildContext context) => _frame(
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
    build: (context) => _frame(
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
    build: (context) => _frame(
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
    build: (context) => _frame(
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
  setup: accessibilitySetup,
);

const _editorScenario = 'Editor - editing commands with their shortcuts';
const _documentsScenario = 'Documents - sorting and filtering a list';
const _settingsScenario = 'Settings - switching a setting in place';
const _searchScenario = 'Search - a search field above its results';
const _storageScenario =
    'Storage - rows waiting for data and one not available';

/// A menu of [rows] on the popover surface, centered with room around it.
Widget _menuScene(BuildContext context, List<Widget> rows) => Center(
  child: Padding(
    padding: EdgeInsets.all(context.theme.space.md),
    child: _frame(context, ColumnLayout(children: rows)),
  ),
);

String _text(BuildContext context, String th, String en) =>
    SampleText(th: th, en: en).of(context);

Widget _editorScene(BuildContext context) => _menuScene(context, [
  _menuRow(
    StratumMenuItem.action(
      label: _text(context, 'คัดลอก', 'Copy'),
      shortcut: _copyShortcut,
      onPressed: () {},
    ),
  ),
  _menuRow(
    StratumMenuItem.action(
      label: _text(context, 'วาง', 'Paste'),
      shortcut: _pasteShortcut,
      onPressed: () {},
    ),
  ),
  _menuRow(const StratumMenuItem.divider()),
  _menuRow(
    StratumMenuItem.action(
      label: _text(context, 'ลบตัวกรอง', 'Delete filters'),
      lead: const StratumIconContent.icon(PhosphorIconsRegular.trash),
      isDestructive: true,
      onPressed: () {},
    ),
  ),
]);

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
  scenarios: [
    ExampleScenario(name: _editorScenario, scene: _editorScene),
    ExampleScenario(
      name: _documentsScenario,
      scene: (_) => const _DocumentsMenu(),
    ),
    ExampleScenario(
      name: _settingsScenario,
      scene: (_) => const _SettingsMenu(),
    ),
    ExampleScenario(name: _searchScenario, scene: _searchScene),
    ExampleScenario(name: _storageScenario, scene: _storageScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
