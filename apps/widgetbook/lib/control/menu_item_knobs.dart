import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';

/// The kind of row the Playground draws, as the component's kinds name them.
enum MenuRowKind {
  action('Action'),
  destructiveAction('Destructive action'),
  checkbox('Checkbox'),
  radio('Radio'),
  toggle('Toggle'),
  textField('Text field'),
  groupHeading('Group heading'),
  divider('Divider'),
  slot('Slot');

  const MenuRowKind(this.title);

  /// The name a Variants section and a caption show.
  final String title;
}

/// The leading mark the Playground gives a row that takes one.
enum MenuRowLead { none, icon, avatar }

const _sampleShortBadge = SampleText(th: 'ใหม่', en: 'New');
const _sampleLongBadge = SampleText(
  th: 'รอผู้ดูแลตรวจสอบ',
  en: 'Waiting for review',
);

/// `None`, which draws no badge, then a count, a count past its max, a short
/// text, and a long text.
final menuBadgePresets = <Preset<StratumMenuItemBadge>>[
  const Preset.none(),
  menuCountBadgePreset,
  Preset('Count over max', (context) => const StratumMenuItemBadge.count(100)),
  Preset(
    'Text',
    (context) => StratumMenuItemBadge.text(_sampleShortBadge.of(context)),
  ),
  Preset(
    'Long text',
    (context) => StratumMenuItemBadge.text(_sampleLongBadge.of(context)),
  ),
];

/// The badge the Playground starts on.
final menuCountBadgePreset = Preset<StratumMenuItemBadge>(
  'Count',
  (context) => const StratumMenuItemBadge.count(3),
);

/// One field per `MenuItemRow` constructor param but the focus node, then one
/// per part of the row the Playground sets, the `argsType` of its stories.
///
/// `item` picks the kind of the row the Playground builds, and the fields after
/// `size` fill the parts that kind draws: a kind ignores a part it never shows.
/// The row's press and change callbacks have no field: the Playground reports
/// `onPressed called` or `onChanged called`.
class MenuItemKnobs {
  const MenuItemKnobs({
    this.item = MenuRowKind.action,
    this.moreButton = SlotPreset.none,
    this.isInMenu = false,
    this.isExpanded,
    this.size = WidgetSize.large,
    this.showSubmenu = false,
    this.label = 'Menu item',
    this.description = 'Helpful description of the option',
    this.lead = MenuRowLead.none,
    required this.badge,
    this.shortcut = true,
    this.right = SlotPreset.none,
    this.disabled = false,
    this.loading = false,
  });

  final MenuRowKind item;

  /// The button an action row draws at its end; a kind with none ignores it.
  final SlotPreset moreButton;
  final bool isInMenu;

  /// Null for a row with no submenu, which reports no expanded state.
  final bool? isExpanded;

  final WidgetSize size;

  /// Gives an action or destructive row a submenu; any other kind ignores it.
  final bool showSubmenu;
  final String label;

  /// An empty text hides the description.
  final String description;
  final MenuRowLead lead;
  final Preset<StratumMenuItemBadge> badge;
  final bool shortcut;

  /// What an action row draws in its right slot; a kind with none ignores it.
  final SlotPreset right;
  final bool disabled;
  final bool loading;
}
