import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';

/// The caption of a Variants cell that draws [value], a combination the Figma
/// set has no variant for.
String noFigmaVariantCaption(String value) => '$value · no Figma variant';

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

const _sampleShortBadge = SampleText(th: 'ใหม่', en: 'New');
const _sampleLongBadge = SampleText(
  th: 'รอผู้ดูแลตรวจสอบ',
  en: 'Waiting for review',
);

/// `None`, which draws no lead, then one content of each kind: a glyph, an
/// emoji, a square avatar, and a circle avatar.
final menuLeadPresets = <Preset<StratumIconContent>>[
  const Preset.none(),
  Preset(
    'Glyph',
    (context) => const StratumIconContent.icon(
      PhosphorIconsRegular.pencilSimple,
      filled: PhosphorIconsFill.pencilSimple,
    ),
  ),
  Preset('Emoji', (context) => const StratumIconContent.emoji('🎉')),
  Preset(
    'Square avatar',
    (context) => const StratumIconContent.squareAvatar(
      initials: 'TH',
      color: StratumBadgeColor.blue,
    ),
  ),
  Preset(
    'Circle avatar',
    (context) => const StratumIconContent.circleAvatar(
      initials: 'JC',
      color: StratumBadgeColor.blue,
    ),
  ),
];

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
/// The row's callbacks have no field: the Playground reports each call, such as
/// `onPressed called`, `onChanged called`, or `onHover called`.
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
    required this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    required this.badge,
    this.shortcut = true,
    this.value = false,
    this.split = false,
    this.right = SlotPreset.none,
    this.disabled = false,
    this.loading = false,
  });

  final MenuRowKind item;

  /// The button an action row or a group heading draws at its end; a kind with
  /// none ignores it.
  final SlotPreset moreButton;
  final bool isInMenu;

  /// Null for a row with no submenu, which reports no expanded state.
  final bool? isExpanded;

  final WidgetSize size;

  /// Gives an action, a destructive action, or a group heading a submenu; any
  /// other kind ignores it.
  final bool showSubmenu;
  final String label;

  /// An empty text hides the description.
  final String description;
  final Preset<StratumIconContent> lead;
  final StratumIconStyle leadStyle;
  final Preset<StratumMenuItemBadge> badge;
  final bool shortcut;

  /// Whether a checkbox, radio, or toggle starts on. The Playground keeps the
  /// value the user picks, which this knob does not follow, until the knob
  /// changes: to clear a radio picked while it is off, turn it on, then off.
  final bool value;

  /// Gives a checkbox, radio, or toggle a press of its own on its text, which
  /// splits the row in two; any other kind ignores it.
  final bool split;

  /// What a group heading draws in its right slot; a kind with none ignores it.
  final SlotPreset right;
  final bool disabled;
  final bool loading;
}
