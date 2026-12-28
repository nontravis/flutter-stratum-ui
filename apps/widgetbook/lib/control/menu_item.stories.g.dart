// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'menu_item.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<MenuItemRow, StoryArgs<MenuItemRow>>;
typedef _Scenario = MenuItemRowScenario;
typedef _Defaults = MenuItemRowDefaults;
typedef _Story = MenuItemRowStory;
typedef _Args = MenuItemKnobsArgs;
final MenuItemRowComponent = Component<MenuItemRow, StoryArgs<MenuItemRow>>(
  name: componentMeta.name ?? 'MenuItemRow',
  path: componentMeta.path ?? 'control',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''One row of a menu, drawn as an action, a destructive action, a checkbox, a
radio, a toggle, a group heading, a divider, a text field, or a slot.

Reads every nested part's size from [size], so no nested style is exposed.
A selection row nests its control as a picture: the row's one tap surface
takes the press and the focus, and the control takes neither. A checkbox or
radio row draws its control, then its lead, then its text. With a content
callback a selection row is split: a line stands between its control and its
text, and each side is a tap surface with its own focus, tint, and ring.

A group heading with no submenu and a divider build with no focus node, so
arrow traversal passes over them. A heading with a submenu is one tap
surface with the fills and ring of an action row, in the heading's own look.

A row with a shortcut that a scope above declares draws its resolved caps,
ends its name with their key names, and binds no key. An action row with
no press action of its own runs the shortcut on a press, and is inert while
the shortcut cannot run.

Internal: no barrel exports this file, so it changes with no deprecation.''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef MenuItemRowScenario = Scenario<MenuItemRow, MenuItemKnobsArgs>;
typedef MenuItemRowDefaults = Defaults<MenuItemRow, MenuItemKnobsArgs>;

class MenuItemRowStory extends Story<MenuItemRow, MenuItemKnobsArgs> {
  MenuItemRowStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    required super.args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  });
}

class MenuItemKnobsArgs extends StoryArgs<MenuItemRow> {
  MenuItemKnobsArgs({
    Arg<MenuRowKind>? item,
    Arg<SlotPreset>? moreButton,
    Arg<bool>? isInMenu,
    Arg<bool?>? isExpanded,
    Arg<WidgetSize>? size,
    Arg<bool>? showSubmenu,
    Arg<String>? label,
    Arg<String>? description,
    required Arg<Preset<StratumIconContent>> lead,
    Arg<StratumIconStyle>? leadStyle,
    required Arg<Preset<StratumMenuItemBadge>> badge,
    Arg<bool>? shortcut,
    Arg<bool>? value,
    Arg<bool>? split,
    Arg<SlotPreset>? right,
    Arg<bool>? disabled,
    Arg<bool>? loading,
  }) : this.itemArg = $initArg(
         'item',
         item,
         EnumArg<MenuRowKind>(MenuRowKind.action, values: MenuRowKind.values),
       )!,
       this.moreButtonArg = $initArg(
         'moreButton',
         moreButton,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.isInMenuArg = $initArg('isInMenu', isInMenu, BoolArg(false))!,
       this.isExpandedArg = $initArg(
         'isExpanded',
         isExpanded,
         NullableBoolArg(null),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         EnumArg<WidgetSize>(WidgetSize.large, values: WidgetSize.values),
       )!,
       this.showSubmenuArg = $initArg(
         'showSubmenu',
         showSubmenu,
         BoolArg(false),
       )!,
       this.labelArg = $initArg('label', label, StringArg('Menu item'))!,
       this.descriptionArg = $initArg(
         'description',
         description,
         StringArg('Helpful description of the option'),
       )!,
       this.leadArg = $initArg('lead', lead, null)!,
       this.leadStyleArg = $initArg(
         'leadStyle',
         leadStyle,
         EnumArg<StratumIconStyle>(
           StratumIconStyle.ghost,
           values: StratumIconStyle.values,
         ),
       )!,
       this.badgeArg = $initArg('badge', badge, null)!,
       this.shortcutArg = $initArg('shortcut', shortcut, BoolArg(true))!,
       this.valueArg = $initArg('value', value, BoolArg(false))!,
       this.splitArg = $initArg('split', split, BoolArg(false))!,
       this.rightArg = $initArg(
         'right',
         right,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!;

  MenuItemKnobsArgs.fixed({
    MenuRowKind item = MenuRowKind.action,
    SlotPreset moreButton = SlotPreset.none,
    bool isInMenu = false,
    bool? isExpanded = null,
    WidgetSize size = WidgetSize.large,
    bool showSubmenu = false,
    String label = 'Menu item',
    String description = 'Helpful description of the option',
    required Preset<StratumIconContent> lead,
    StratumIconStyle leadStyle = StratumIconStyle.ghost,
    required Preset<StratumMenuItemBadge> badge,
    bool shortcut = true,
    bool value = false,
    bool split = false,
    SlotPreset right = SlotPreset.none,
    bool disabled = false,
    bool loading = false,
  }) : this.itemArg = $initArg('item', Arg.fixed(item), null)!,
       this.moreButtonArg = $initArg(
         'moreButton',
         Arg.fixed(moreButton),
         null,
       )!,
       this.isInMenuArg = $initArg('isInMenu', Arg.fixed(isInMenu), null)!,
       this.isExpandedArg = $initArg(
         'isExpanded',
         isExpanded == null ? null : Arg.fixed(isExpanded),
         null,
       ),
       this.sizeArg = $initArg('size', Arg.fixed(size), null)!,
       this.showSubmenuArg = $initArg(
         'showSubmenu',
         Arg.fixed(showSubmenu),
         null,
       )!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.leadArg = $initArg('lead', Arg.fixed(lead), null)!,
       this.leadStyleArg = $initArg('leadStyle', Arg.fixed(leadStyle), null)!,
       this.badgeArg = $initArg('badge', Arg.fixed(badge), null)!,
       this.shortcutArg = $initArg('shortcut', Arg.fixed(shortcut), null)!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.splitArg = $initArg('split', Arg.fixed(split), null)!,
       this.rightArg = $initArg('right', Arg.fixed(right), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!;

  final Arg<MenuRowKind> itemArg;

  final Arg<SlotPreset> moreButtonArg;

  final Arg<bool> isInMenuArg;

  final Arg<bool?>? isExpandedArg;

  final Arg<WidgetSize> sizeArg;

  final Arg<bool> showSubmenuArg;

  final Arg<String> labelArg;

  final Arg<String> descriptionArg;

  final Arg<Preset<StratumIconContent>> leadArg;

  final Arg<StratumIconStyle> leadStyleArg;

  final Arg<Preset<StratumMenuItemBadge>> badgeArg;

  final Arg<bool> shortcutArg;

  final Arg<bool> valueArg;

  final Arg<bool> splitArg;

  final Arg<SlotPreset> rightArg;

  final Arg<bool> disabledArg;

  final Arg<bool> loadingArg;

  MenuRowKind get item => itemArg.value;

  SlotPreset get moreButton => moreButtonArg.value;

  bool get isInMenu => isInMenuArg.value;

  bool? get isExpanded => isExpandedArg?.value;

  WidgetSize get size => sizeArg.value;

  bool get showSubmenu => showSubmenuArg.value;

  String get label => labelArg.value;

  String get description => descriptionArg.value;

  Preset<StratumIconContent> get lead => leadArg.value;

  StratumIconStyle get leadStyle => leadStyleArg.value;

  Preset<StratumMenuItemBadge> get badge => badgeArg.value;

  bool get shortcut => shortcutArg.value;

  bool get value => valueArg.value;

  bool get split => splitArg.value;

  SlotPreset get right => rightArg.value;

  bool get disabled => disabledArg.value;

  bool get loading => loadingArg.value;

  @override
  List<Arg?> get list => [
    itemArg,
    moreButtonArg,
    isInMenuArg,
    isExpandedArg,
    sizeArg,
    showSubmenuArg,
    labelArg,
    descriptionArg,
    leadArg,
    leadStyleArg,
    badgeArg,
    shortcutArg,
    valueArg,
    splitArg,
    rightArg,
    disabledArg,
    loadingArg,
  ];
}
