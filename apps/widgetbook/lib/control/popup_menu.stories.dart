import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'popup_menu_knobs.dart';

part 'popup_menu.stories.g.dart';
part 'popup_menu.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumPopupMenu(
  useRootNavigator: false,
  triggerLabel: 'Sort by',
  items: [
    StratumMenuItem.radio(
      label: 'Newest first',
      value: true,
      onChanged: (_) {},
    ),
    StratumMenuItem.radio(
      label: 'Oldest first',
      value: false,
      onChanged: (_) {},
    ),
  ],
  child: StratumButton(
    label: 'Sort by',
    style: StratumButtonStyle.outline,
    onPressed: () {},
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=55839-94577',
  ),
  usage: _$usage,
  dos: [
    'Name the trigger in triggerLabel with the words the menu is about, such '
        'as "Sort by": a screen reader reads it as the menu\'s name too.',
    'Put the destructive action last, after a divider, and give it a verb '
        'label so its red color is not the only cue.',
    'Use a radio row for one choice out of several, a checkbox row for a '
        'filter that stays ticked, and a toggle row for a setting switched '
        'in place.',
  ],
  donts: [
    'Use it to pick a value that the control then shows; a dropdown does '
        'that.',
    'Use it for a long task or a form; a popover or a modal fits that.',
    'Pass an empty items list: the menu has nothing to read or press.',
  ],
  accessibility: [
    'The trigger reads as a button named by triggerLabel that is expanded or '
        'collapsed, and the open list reads as a menu with the same name.',
    'Each row reads as a menu item, a menu item checkbox, or a menu item '
        'radio with its checked state; a toggle row reads its on state.',
    'Opening moves focus to the first enabled row; Esc, an outside tap, or a '
        'route change closes the menu and returns focus to the trigger.',
    'A run of loading rows reads as one busy node with the loading label.',
    'On iOS and Android the rows are large at least, so each is 48 px high '
        'or more.',
  ],
);

const meta = Meta(StratumPopupMenu.new, argsType: PopupMenuKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Popup menu',
  path: CatalogFolder.menu,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The three sizes the Figma menu draws.
const _menuSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

const _triggerLabel = SampleText(th: 'แก้ไข', en: 'Edit');

/// A fresh set of knobs: one per constructor param that takes one.
PopupMenuKnobsArgs _knobs() => PopupMenuKnobsArgs(
  items: requiredPresetKnob('items', popupMenuItemsPresets),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _menuSizes),
  customWidth: presetKnob('customWidth', popupMenuCustomWidthPresets),
  customHeight: presetKnob('customHeight', popupMenuCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PopupMenuKnobsArgs _fixedKnobs() => PopupMenuKnobsArgs.fixed(
  items: popupMenuItemsPresets.first,
  customWidth: popupMenuCustomWidthPresets.first,
  customHeight: popupMenuCustomHeightPresets.first,
);

/// The button that opens a menu in the stories.
Widget _trigger(BuildContext context, String label) => StratumButton(
  label: label,
  style: StratumButtonStyle.outline,
  trailingIcon: PhosphorIconsRegular.caretDown,
  onPressed: () {},
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumPopupMenu _frameChild(BuildContext context, PopupMenuKnobsArgs args) =>
    StratumPopupMenu(
      useRootNavigator: false,
      triggerLabel: _triggerLabel.of(context),
      items: const [StratumMenuItem.action(label: 'Copy')],
      child: _trigger(context, _triggerLabel.of(context)),
    );

/// Rows with no callback report, for the stories that have none.
List<StratumMenuItem> _plainItems(BuildContext context) => [
  StratumMenuItem.action(
    label: PopupMenuTexts.copy.of(context),
    shortcut: popupMenuCopyShortcut,
    onPressed: () {},
  ),
  StratumMenuItem.action(label: PopupMenuTexts.paste.of(context)),
  const StratumMenuItem.divider(),
  StratumMenuItem.checkbox(
    label: PopupMenuTexts.shared.of(context),
    value: true,
    onChanged: (_) {},
  ),
  StratumMenuItem.radio(
    label: PopupMenuTexts.newest.of(context),
    value: false,
    onChanged: (_) {},
  ),
  StratumMenuItem.toggle(
    label: PopupMenuTexts.darkMode.of(context),
    value: true,
    onChanged: (_) {},
  ),
  StratumMenuItem.action(
    label: PopupMenuTexts.delete.of(context),
    lead: const StratumIconContent.icon(PhosphorIconsRegular.trash),
    isDestructive: true,
    onPressed: () {},
  ),
];

/// An open menu drawn in place, with no overlay, so a grid shows many at once.
class _OpenMenu extends StatefulWidget {
  const _OpenMenu({required this.items, required this.size});

  final List<StratumMenuItem> items;
  final WidgetSize size;

  @override
  State<_OpenMenu> createState() => _OpenMenuState();
}

class _OpenMenuState extends State<_OpenMenu> {
  final FocusScopeNode _scope = FocusScopeNode(debugLabel: 'Open menu');

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MenuList(
    items: widget.items,
    size: widget.size,
    scopeNode: _scope,
    semanticLabel: _triggerLabel.of(context),
    onClose: () {},
  );
}

/// The trigger over the menu it opens, drawn open in place with no overlay so
/// a grid shows many at once; the trigger is the page's real component.
Widget _openMenu(
  BuildContext context, {
  List<StratumMenuItem>? items,
  WidgetSize size = WidgetSize.large,
}) {
  final rows = items ?? _plainItems(context);
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.xs2,
    children: [
      StratumPopupMenu(
        useRootNavigator: false,
        triggerLabel: _triggerLabel.of(context),
        items: rows,
        size: size,
        child: _trigger(context, _triggerLabel.of(context)),
      ),
      _OpenMenu(items: rows, size: size),
    ],
  );
}

/// Every size of the open menu, then a menu that is loading and one with
/// nothing but a few rows.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'Size',
      cells: [
        for (final size in _menuSizes)
          VariantCell(
            caption: size.name,
            child: _openMenu(context, size: size),
          ),
      ],
    ),
    VariantSection(
      title: 'Loading',
      cells: [
        VariantCell(
          caption: 'three rows loading',
          child: _openMenu(
            context,
            items: const [
              StratumMenuItem.action(label: 'Loading', loading: true),
              StratumMenuItem.action(label: 'Loading', loading: true),
              StratumMenuItem.action(label: 'Loading', loading: true),
            ],
          ),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) =>
      inPopupMenuShortcutScope(playgroundSetup(context, child, args)),
  builder: (context, args) => StratumPopupMenu(
    useRootNavigator: false,
    triggerLabel: args.triggerLabel,
    items: args.items.valueOf(context),
    menuStyle: args.menuStyle,
    sheetTitle: args.sheetTitle,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    themeMode: args.themeMode,
    child: _trigger(context, args.triggerLabel),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => inPopupMenuShortcutScope(_variantsGrid(context)),
);

/// States the High contrast scenario names, with the cue beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive'),
    cue: const SampleText(
      th: 'ป้ายที่เป็นคำกริยา และวางหลังเส้นคั่น',
      en: 'A verb label, after a divider',
    ),
    build: (context) => _openMenu(
      context,
      items: [
        const StratumMenuItem.divider(),
        StratumMenuItem.action(
          label: PopupMenuTexts.delete.of(context),
          isDestructive: true,
          onPressed: () {},
        ),
      ],
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'เลือกแล้ว', en: 'Checked'),
    cue: const SampleText(
      th: 'เครื่องหมายถูกในกล่อง',
      en: 'The checkmark in the box',
    ),
    build: (context) => _openMenu(
      context,
      items: [
        StratumMenuItem.checkbox(
          label: PopupMenuTexts.shared.of(context),
          value: true,
          onChanged: (_) {},
        ),
      ],
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _openMenu(
      context,
      items: _plainItems(context).skip(3).take(3).toList(),
    ),
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, child, args) =>
      inPopupMenuShortcutScope(accessibilitySetup(context, child, args)),
);

const _accountScenario = 'Account - a menu opened from a name';
const _documentsScenario = 'Documents - sorting and filtering a list';
const _editorScenario = 'Editor - edit commands with their shortcuts';
const _toolbarScenario = 'Toolbar - a short list in a dense layout';
const _settingsScenario = 'Settings - switching a setting in place';

/// [trigger] opening a menu of [items], centered with room below it.
Widget _scene(
  BuildContext context, {
  required SampleText trigger,
  required List<StratumMenuItem> items,
  WidgetSize? size,
}) => Align(
  alignment: Alignment.topCenter,
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      StratumPopupMenu(
        useRootNavigator: false,
        triggerLabel: trigger.of(context),
        items: items,
        size: size,
        child: _trigger(context, trigger.of(context)),
      ),
    ],
  ),
);

Widget _accountScene(BuildContext context) => _scene(
  context,
  trigger: const SampleText(th: 'สมหญิง ใจดี', en: 'Somying Jaidee'),
  items: [
    StratumMenuItem.action(
      label: const SampleText(th: 'โปรไฟล์', en: 'Profile').of(context),
      lead: const StratumIconContent.icon(PhosphorIconsRegular.user),
      onPressed: () {},
    ),
    StratumMenuItem.action(
      label: const SampleText(th: 'ตั้งค่า', en: 'Settings').of(context),
      lead: const StratumIconContent.icon(PhosphorIconsRegular.gear),
      onPressed: () {},
    ),
    const StratumMenuItem.divider(),
    StratumMenuItem.action(
      label: const SampleText(th: 'ออกจากระบบ', en: 'Sign out').of(context),
      isDestructive: true,
      onPressed: () {},
    ),
  ],
);

/// The Documents menu: one sort order out of three, then a filter.
class _DocumentsMenu extends StatefulWidget {
  const _DocumentsMenu();

  @override
  State<_DocumentsMenu> createState() => _DocumentsMenuState();
}

class _DocumentsMenuState extends State<_DocumentsMenu> {
  int _order = 0;
  bool _shared = true;

  @override
  Widget build(BuildContext context) {
    final orders = [
      PopupMenuTexts.newest.of(context),
      PopupMenuTexts.oldest.of(context),
    ];
    return _scene(
      context,
      trigger: PopupMenuTexts.sortBy,
      items: [
        StratumMenuItem.groupHeading(PopupMenuTexts.sortBy.of(context)),
        for (var i = 0; i < orders.length; i++)
          StratumMenuItem.radio(
            label: orders[i],
            value: _order == i,
            onChanged: (_) => setState(() => _order = i),
          ),
        const StratumMenuItem.divider(),
        StratumMenuItem.checkbox(
          label: PopupMenuTexts.shared.of(context),
          value: _shared,
          onChanged: (next) => setState(() => _shared = next),
        ),
      ],
    );
  }
}

Widget _editorScene(BuildContext context) => _scene(
  context,
  trigger: _triggerLabel,
  items: _plainItems(context).take(3).toList(),
);

Widget _toolbarScene(BuildContext context) => _scene(
  context,
  trigger: const SampleText(th: 'มุมมอง', en: 'View'),
  size: WidgetSize.small,
  items: [
    StratumMenuItem.action(
      label: const SampleText(th: 'ขยายเข้า', en: 'Zoom in').of(context),
      onPressed: () {},
    ),
    StratumMenuItem.action(
      label: const SampleText(th: 'ขยายออก', en: 'Zoom out').of(context),
      onPressed: () {},
    ),
  ],
);

/// The Settings menu: a toggle that switches in place.
class _SettingsMenu extends StatefulWidget {
  const _SettingsMenu();

  @override
  State<_SettingsMenu> createState() => _SettingsMenuState();
}

class _SettingsMenuState extends State<_SettingsMenu> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) => _scene(
    context,
    trigger: const SampleText(th: 'การแสดงผล', en: 'Appearance'),
    items: [
      StratumMenuItem.toggle(
        label: PopupMenuTexts.darkMode.of(context),
        value: _dark,
        onChanged: (next) => setState(() => _dark = next),
      ),
    ],
  );
}

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _accountScenario, scene: _accountScene),
    ExampleScenario(
      name: _documentsScenario,
      scene: (_) => const _DocumentsMenu(),
    ),
    ExampleScenario(name: _editorScenario, scene: _editorScene),
    ExampleScenario(name: _toolbarScenario, scene: _toolbarScene),
    ExampleScenario(
      name: _settingsScenario,
      scene: (_) => const _SettingsMenu(),
    ),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, child, args) =>
      inPopupMenuShortcutScope(exampleSetup(context, child, args)),
);
