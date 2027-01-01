// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'top_navigation_actions.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      StratumTopNavigationActions,
      StoryArgs<StratumTopNavigationActions>
    >;
typedef _Scenario = StratumTopNavigationActionsScenario;
typedef _Defaults = StratumTopNavigationActionsDefaults;
typedef _Story = StratumTopNavigationActionsStory;
typedef _Args = TopNavigationActionsKnobsArgs;
final StratumTopNavigationActionsComponent =
    Component<
      StratumTopNavigationActions,
      StoryArgs<StratumTopNavigationActions>
    >(
      name: componentMeta.name ?? 'StratumTopNavigationActions',
      path: componentMeta.path ?? 'navigation',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The icon actions at the end of a page or search header, in one fixed order:
search, sort, filter, the app's own items, more, close, and the sub menu
caret.

## Use when

- Inside [StratumTitleTopNavigation] and [StratumSearchTopNavigation], or
  in the right slot of [StratumTopNavigation] on a phone

## Don't use when

- The actions finish a flow step at the bottom of the screen; use the bottom
  actions instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTopNavigationActionsScenario =
    Scenario<StratumTopNavigationActions, TopNavigationActionsKnobsArgs>;
typedef StratumTopNavigationActionsDefaults =
    Defaults<StratumTopNavigationActions, TopNavigationActionsKnobsArgs>;

class StratumTopNavigationActionsStory
    extends Story<StratumTopNavigationActions, TopNavigationActionsKnobsArgs> {
  StratumTopNavigationActionsStory({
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

class TopNavigationActionsKnobsArgs
    extends StoryArgs<StratumTopNavigationActions> {
  TopNavigationActionsKnobsArgs({
    required Arg<Preset<StratumIconButton>> searchButton,
    required Arg<Preset<StratumSortButton>> sortButton,
    required Arg<Preset<StratumFilterButton>> filterButton,
    Arg<SlotPreset>? right,
    required Arg<Preset<StratumIconButton>> moreButton,
    required Arg<Preset<StratumCloseButton>> closeButton,
    Arg<bool>? showSubMenu,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
  }) : this.searchButtonArg = $initArg('searchButton', searchButton, null)!,
       this.sortButtonArg = $initArg('sortButton', sortButton, null)!,
       this.filterButtonArg = $initArg('filterButton', filterButton, null)!,
       this.rightArg = $initArg(
         'right',
         right,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.moreButtonArg = $initArg('moreButton', moreButton, null)!,
       this.closeButtonArg = $initArg('closeButton', closeButton, null)!,
       this.showSubMenuArg = $initArg(
         'showSubMenu',
         showSubMenu,
         BoolArg(false),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  TopNavigationActionsKnobsArgs.fixed({
    required Preset<StratumIconButton> searchButton,
    required Preset<StratumSortButton> sortButton,
    required Preset<StratumFilterButton> filterButton,
    SlotPreset right = SlotPreset.slot,
    required Preset<StratumIconButton> moreButton,
    required Preset<StratumCloseButton> closeButton,
    bool showSubMenu = false,
    bool disabled = false,
    ThemeMode? themeMode = null,
  }) : this.searchButtonArg = $initArg(
         'searchButton',
         Arg.fixed(searchButton),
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
       this.rightArg = $initArg('right', Arg.fixed(right), null)!,
       this.moreButtonArg = $initArg(
         'moreButton',
         Arg.fixed(moreButton),
         null,
       )!,
       this.closeButtonArg = $initArg(
         'closeButton',
         Arg.fixed(closeButton),
         null,
       )!,
       this.showSubMenuArg = $initArg(
         'showSubMenu',
         Arg.fixed(showSubMenu),
         null,
       )!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<Preset<StratumIconButton>> searchButtonArg;

  final Arg<Preset<StratumSortButton>> sortButtonArg;

  final Arg<Preset<StratumFilterButton>> filterButtonArg;

  final Arg<SlotPreset> rightArg;

  final Arg<Preset<StratumIconButton>> moreButtonArg;

  final Arg<Preset<StratumCloseButton>> closeButtonArg;

  final Arg<bool> showSubMenuArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  Preset<StratumIconButton> get searchButton => searchButtonArg.value;

  Preset<StratumSortButton> get sortButton => sortButtonArg.value;

  Preset<StratumFilterButton> get filterButton => filterButtonArg.value;

  SlotPreset get right => rightArg.value;

  Preset<StratumIconButton> get moreButton => moreButtonArg.value;

  Preset<StratumCloseButton> get closeButton => closeButtonArg.value;

  bool get showSubMenu => showSubMenuArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    searchButtonArg,
    sortButtonArg,
    filterButtonArg,
    rightArg,
    moreButtonArg,
    closeButtonArg,
    showSubMenuArg,
    disabledArg,
    themeModeArg,
  ];
}
