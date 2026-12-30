// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'top_navigation.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumTopNavigation, StoryArgs<StratumTopNavigation>>;
typedef _Scenario = StratumTopNavigationScenario;
typedef _Defaults = StratumTopNavigationDefaults;
typedef _Story = StratumTopNavigationStory;
typedef _Args = TopNavigationKnobsArgs;
final StratumTopNavigationComponent =
    Component<StratumTopNavigation, StoryArgs<StratumTopNavigation>>(
      name: componentMeta.name ?? 'StratumTopNavigation',
      path: componentMeta.path ?? 'navigation',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The top bar of a page, holding page-level controls in a start, a center,
and an end slot.

Also called: Navbar, App Bar. The bar spans the width of its parent, which
must be bounded (inside a `Row`, wrap it in `Expanded`), and is at least
as high as its look draws it. The drawn bar follows its content in any
parent, bounded or not; a tight parent (`Expanded`, `Positioned.fill`) gives
the box the parent's height, with the bar drawn at its top. A slot child
that forces an infinite height raises a layout error.

A window of watch or mobile size draws the mobile look and a larger window
draws the desktop look, from [windowSize] or the nearest window size
scope. The bar keeps its look while the content under it scrolls and
runs no animation of its own.

## Use when

- Every page needs one consistent top bar for its page-level controls

## Don't use when

- The main navigation lives in a side panel; use the side navigation
  instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTopNavigationScenario =
    Scenario<StratumTopNavigation, TopNavigationKnobsArgs>;
typedef StratumTopNavigationDefaults =
    Defaults<StratumTopNavigation, TopNavigationKnobsArgs>;

class StratumTopNavigationStory
    extends Story<StratumTopNavigation, TopNavigationKnobsArgs> {
  StratumTopNavigationStory({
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

class TopNavigationKnobsArgs extends StoryArgs<StratumTopNavigation> {
  TopNavigationKnobsArgs({
    Arg<SlotPreset>? left,
    Arg<SlotPreset>? center,
    Arg<SlotPreset>? right,
    required Arg<Preset<String>> title,
    Arg<SlotPreset>? icon,
    Arg<SlotPreset>? brand,
    required Arg<Preset<StratumTextInput>> searchField,
    required Arg<Preset<StratumBadge>> badge,
    required Arg<Preset<StratumBreadcrumb>> breadcrumbs,
    required Arg<Preset<StratumSortButton>> sortButton,
    required Arg<Preset<StratumFilterButton>> filterButton,
    required Arg<Preset<StratumCloseButton>> closeButton,
    required Arg<Preset<StratumIconButton>> minimizeButton,
    Arg<SlotPreset>? searchButton,
    Arg<SlotPreset>? infoButton,
    Arg<SlotPreset>? moreButton,
    Arg<bool>? showSubMenu,
    Arg<bool>? primary,
    Arg<String?>? backLabel,
    Arg<String?>? forwardLabel,
    Arg<StratumTopNavigationPosition>? position,
    Arg<StratumTopNavigationAlign>? align,
    Arg<bool>? fullWidth,
    Arg<WindowSize?>? windowSize,
    Arg<StratumTopNavigationType>? type,
    Arg<ThemeMode?>? themeMode,
    Arg<bool>? back,
    Arg<bool>? forward,
  }) : this.leftArg = $initArg(
         'left',
         left,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.centerArg = $initArg(
         'center',
         center,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.rightArg = $initArg(
         'right',
         right,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.titleArg = $initArg('title', title, null)!,
       this.iconArg = $initArg(
         'icon',
         icon,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.brandArg = $initArg(
         'brand',
         brand,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.searchFieldArg = $initArg('searchField', searchField, null)!,
       this.badgeArg = $initArg('badge', badge, null)!,
       this.breadcrumbsArg = $initArg('breadcrumbs', breadcrumbs, null)!,
       this.sortButtonArg = $initArg('sortButton', sortButton, null)!,
       this.filterButtonArg = $initArg('filterButton', filterButton, null)!,
       this.closeButtonArg = $initArg('closeButton', closeButton, null)!,
       this.minimizeButtonArg = $initArg(
         'minimizeButton',
         minimizeButton,
         null,
       )!,
       this.searchButtonArg = $initArg(
         'searchButton',
         searchButton,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.infoButtonArg = $initArg(
         'infoButton',
         infoButton,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.moreButtonArg = $initArg(
         'moreButton',
         moreButton,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.showSubMenuArg = $initArg(
         'showSubMenu',
         showSubMenu,
         BoolArg(false),
       )!,
       this.primaryArg = $initArg('primary', primary, BoolArg(true))!,
       this.backLabelArg = $initArg(
         'backLabel',
         backLabel,
         NullableStringArg(null),
       )!,
       this.forwardLabelArg = $initArg(
         'forwardLabel',
         forwardLabel,
         NullableStringArg(null),
       )!,
       this.positionArg = $initArg(
         'position',
         position,
         EnumArg<StratumTopNavigationPosition>(
           StratumTopNavigationPosition.normal,
           values: StratumTopNavigationPosition.values,
         ),
       )!,
       this.alignArg = $initArg(
         'align',
         align,
         EnumArg<StratumTopNavigationAlign>(
           StratumTopNavigationAlign.start,
           values: StratumTopNavigationAlign.values,
         ),
       )!,
       this.fullWidthArg = $initArg('fullWidth', fullWidth, BoolArg(false))!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize,
         NullableEnumArg<WindowSize>(null, values: WindowSize.values),
       )!,
       this.typeArg = $initArg(
         'type',
         type,
         EnumArg<StratumTopNavigationType>(
           StratumTopNavigationType.base,
           values: StratumTopNavigationType.values,
         ),
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.backArg = $initArg('back', back, BoolArg(false))!,
       this.forwardArg = $initArg('forward', forward, BoolArg(false))!;

  TopNavigationKnobsArgs.fixed({
    SlotPreset left = SlotPreset.slot,
    SlotPreset center = SlotPreset.slot,
    SlotPreset right = SlotPreset.slot,
    required Preset<String> title,
    SlotPreset icon = SlotPreset.none,
    SlotPreset brand = SlotPreset.none,
    required Preset<StratumTextInput> searchField,
    required Preset<StratumBadge> badge,
    required Preset<StratumBreadcrumb> breadcrumbs,
    required Preset<StratumSortButton> sortButton,
    required Preset<StratumFilterButton> filterButton,
    required Preset<StratumCloseButton> closeButton,
    required Preset<StratumIconButton> minimizeButton,
    SlotPreset searchButton = SlotPreset.none,
    SlotPreset infoButton = SlotPreset.none,
    SlotPreset moreButton = SlotPreset.none,
    bool showSubMenu = false,
    bool primary = true,
    String? backLabel = null,
    String? forwardLabel = null,
    StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
    StratumTopNavigationAlign align = StratumTopNavigationAlign.start,
    bool fullWidth = false,
    WindowSize? windowSize = null,
    StratumTopNavigationType type = StratumTopNavigationType.base,
    ThemeMode? themeMode = null,
    bool back = false,
    bool forward = false,
  }) : this.leftArg = $initArg('left', Arg.fixed(left), null)!,
       this.centerArg = $initArg('center', Arg.fixed(center), null)!,
       this.rightArg = $initArg('right', Arg.fixed(right), null)!,
       this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.brandArg = $initArg('brand', Arg.fixed(brand), null)!,
       this.searchFieldArg = $initArg(
         'searchField',
         Arg.fixed(searchField),
         null,
       )!,
       this.badgeArg = $initArg('badge', Arg.fixed(badge), null)!,
       this.breadcrumbsArg = $initArg(
         'breadcrumbs',
         Arg.fixed(breadcrumbs),
         null,
       )!,
       this.sortButtonArg = $initArg(
         'sortButton',
         Arg.fixed(sortButton),
         null,
       )!,
       this.filterButtonArg = $initArg(
         'filterButton',
         Arg.fixed(filterButton),
         null,
       )!,
       this.closeButtonArg = $initArg(
         'closeButton',
         Arg.fixed(closeButton),
         null,
       )!,
       this.minimizeButtonArg = $initArg(
         'minimizeButton',
         Arg.fixed(minimizeButton),
         null,
       )!,
       this.searchButtonArg = $initArg(
         'searchButton',
         Arg.fixed(searchButton),
         null,
       )!,
       this.infoButtonArg = $initArg(
         'infoButton',
         Arg.fixed(infoButton),
         null,
       )!,
       this.moreButtonArg = $initArg(
         'moreButton',
         Arg.fixed(moreButton),
         null,
       )!,
       this.showSubMenuArg = $initArg(
         'showSubMenu',
         Arg.fixed(showSubMenu),
         null,
       )!,
       this.primaryArg = $initArg('primary', Arg.fixed(primary), null)!,
       this.backLabelArg = $initArg(
         'backLabel',
         backLabel == null ? null : Arg.fixed(backLabel),
         null,
       ),
       this.forwardLabelArg = $initArg(
         'forwardLabel',
         forwardLabel == null ? null : Arg.fixed(forwardLabel),
         null,
       ),
       this.positionArg = $initArg('position', Arg.fixed(position), null)!,
       this.alignArg = $initArg('align', Arg.fixed(align), null)!,
       this.fullWidthArg = $initArg('fullWidth', Arg.fixed(fullWidth), null)!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize == null ? null : Arg.fixed(windowSize),
         null,
       ),
       this.typeArg = $initArg('type', Arg.fixed(type), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.backArg = $initArg('back', Arg.fixed(back), null)!,
       this.forwardArg = $initArg('forward', Arg.fixed(forward), null)!;

  final Arg<SlotPreset> leftArg;

  final Arg<SlotPreset> centerArg;

  final Arg<SlotPreset> rightArg;

  final Arg<Preset<String>> titleArg;

  final Arg<SlotPreset> iconArg;

  final Arg<SlotPreset> brandArg;

  final Arg<Preset<StratumTextInput>> searchFieldArg;

  final Arg<Preset<StratumBadge>> badgeArg;

  final Arg<Preset<StratumBreadcrumb>> breadcrumbsArg;

  final Arg<Preset<StratumSortButton>> sortButtonArg;

  final Arg<Preset<StratumFilterButton>> filterButtonArg;

  final Arg<Preset<StratumCloseButton>> closeButtonArg;

  final Arg<Preset<StratumIconButton>> minimizeButtonArg;

  final Arg<SlotPreset> searchButtonArg;

  final Arg<SlotPreset> infoButtonArg;

  final Arg<SlotPreset> moreButtonArg;

  final Arg<bool> showSubMenuArg;

  final Arg<bool> primaryArg;

  final Arg<String?>? backLabelArg;

  final Arg<String?>? forwardLabelArg;

  final Arg<StratumTopNavigationPosition> positionArg;

  final Arg<StratumTopNavigationAlign> alignArg;

  final Arg<bool> fullWidthArg;

  final Arg<WindowSize?>? windowSizeArg;

  final Arg<StratumTopNavigationType> typeArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<bool> backArg;

  final Arg<bool> forwardArg;

  SlotPreset get left => leftArg.value;

  SlotPreset get center => centerArg.value;

  SlotPreset get right => rightArg.value;

  Preset<String> get title => titleArg.value;

  SlotPreset get icon => iconArg.value;

  SlotPreset get brand => brandArg.value;

  Preset<StratumTextInput> get searchField => searchFieldArg.value;

  Preset<StratumBadge> get badge => badgeArg.value;

  Preset<StratumBreadcrumb> get breadcrumbs => breadcrumbsArg.value;

  Preset<StratumSortButton> get sortButton => sortButtonArg.value;

  Preset<StratumFilterButton> get filterButton => filterButtonArg.value;

  Preset<StratumCloseButton> get closeButton => closeButtonArg.value;

  Preset<StratumIconButton> get minimizeButton => minimizeButtonArg.value;

  SlotPreset get searchButton => searchButtonArg.value;

  SlotPreset get infoButton => infoButtonArg.value;

  SlotPreset get moreButton => moreButtonArg.value;

  bool get showSubMenu => showSubMenuArg.value;

  bool get primary => primaryArg.value;

  String? get backLabel => backLabelArg?.value;

  String? get forwardLabel => forwardLabelArg?.value;

  StratumTopNavigationPosition get position => positionArg.value;

  StratumTopNavigationAlign get align => alignArg.value;

  bool get fullWidth => fullWidthArg.value;

  WindowSize? get windowSize => windowSizeArg?.value;

  StratumTopNavigationType get type => typeArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  bool get back => backArg.value;

  bool get forward => forwardArg.value;

  @override
  List<Arg?> get list => [
    leftArg,
    centerArg,
    rightArg,
    titleArg,
    iconArg,
    brandArg,
    searchFieldArg,
    badgeArg,
    breadcrumbsArg,
    sortButtonArg,
    filterButtonArg,
    closeButtonArg,
    minimizeButtonArg,
    searchButtonArg,
    infoButtonArg,
    moreButtonArg,
    showSubMenuArg,
    primaryArg,
    backLabelArg,
    forwardLabelArg,
    positionArg,
    alignArg,
    fullWidthArg,
    windowSizeArg,
    typeArg,
    themeModeArg,
    backArg,
    forwardArg,
  ];
}
