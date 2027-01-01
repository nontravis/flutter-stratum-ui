// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'search_top_navigation.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      StratumSearchTopNavigation,
      StoryArgs<StratumSearchTopNavigation>
    >;
typedef _Scenario = StratumSearchTopNavigationScenario;
typedef _Defaults = StratumSearchTopNavigationDefaults;
typedef _Story = StratumSearchTopNavigationStory;
typedef _Args = SearchTopNavigationKnobsArgs;
final StratumSearchTopNavigationComponent =
    Component<
      StratumSearchTopNavigation,
      StoryArgs<StratumSearchTopNavigation>
    >(
      name: componentMeta.name ?? 'StratumSearchTopNavigation',
      path: componentMeta.path ?? 'navigation',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The header of a search page: Back, one search field, and the actions on the
results, such as sort and filter.

The bar spans the width of its parent, which must be bounded: inside a
`Row`, wrap it in `Expanded`.

## Use when

- The search field takes the place of the page title on a phone or in a side
  panel

## Don't use when

- Search is one action beside a title; give the search button to
  [StratumTitleTopNavigation] instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumSearchTopNavigationScenario =
    Scenario<StratumSearchTopNavigation, SearchTopNavigationKnobsArgs>;
typedef StratumSearchTopNavigationDefaults =
    Defaults<StratumSearchTopNavigation, SearchTopNavigationKnobsArgs>;

class StratumSearchTopNavigationStory
    extends Story<StratumSearchTopNavigation, SearchTopNavigationKnobsArgs> {
  StratumSearchTopNavigationStory({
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

class SearchTopNavigationKnobsArgs
    extends StoryArgs<StratumSearchTopNavigation> {
  SearchTopNavigationKnobsArgs({
    required Arg<RequiredPreset<StratumTextInput>> searchField,
    Arg<String?>? backLabel,
    required Arg<Preset<StratumTopNavigationActions>> actions,
    Arg<StratumTopNavigationPosition>? position,
    Arg<bool>? fullWidth,
    Arg<bool>? primary,
    Arg<WindowSize?>? windowSize,
    Arg<ThemeMode?>? themeMode,
    Arg<bool>? back,
  }) : this.searchFieldArg = $initArg('searchField', searchField, null)!,
       this.backLabelArg = $initArg(
         'backLabel',
         backLabel,
         NullableStringArg(null),
       )!,
       this.actionsArg = $initArg('actions', actions, null)!,
       this.positionArg = $initArg(
         'position',
         position,
         EnumArg<StratumTopNavigationPosition>(
           StratumTopNavigationPosition.normal,
           values: StratumTopNavigationPosition.values,
         ),
       )!,
       this.fullWidthArg = $initArg('fullWidth', fullWidth, BoolArg(false))!,
       this.primaryArg = $initArg('primary', primary, BoolArg(true))!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize,
         NullableEnumArg<WindowSize>(null, values: WindowSize.values),
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.backArg = $initArg('back', back, BoolArg(false))!;

  SearchTopNavigationKnobsArgs.fixed({
    required RequiredPreset<StratumTextInput> searchField,
    String? backLabel = null,
    required Preset<StratumTopNavigationActions> actions,
    StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
    bool fullWidth = false,
    bool primary = true,
    WindowSize? windowSize = null,
    ThemeMode? themeMode = null,
    bool back = false,
  }) : this.searchFieldArg = $initArg(
         'searchField',
         Arg.fixed(searchField),
         null,
       )!,
       this.backLabelArg = $initArg(
         'backLabel',
         backLabel == null ? null : Arg.fixed(backLabel),
         null,
       ),
       this.actionsArg = $initArg('actions', Arg.fixed(actions), null)!,
       this.positionArg = $initArg('position', Arg.fixed(position), null)!,
       this.fullWidthArg = $initArg('fullWidth', Arg.fixed(fullWidth), null)!,
       this.primaryArg = $initArg('primary', Arg.fixed(primary), null)!,
       this.windowSizeArg = $initArg(
         'windowSize',
         windowSize == null ? null : Arg.fixed(windowSize),
         null,
       ),
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.backArg = $initArg('back', Arg.fixed(back), null)!;

  final Arg<RequiredPreset<StratumTextInput>> searchFieldArg;

  final Arg<String?>? backLabelArg;

  final Arg<Preset<StratumTopNavigationActions>> actionsArg;

  final Arg<StratumTopNavigationPosition> positionArg;

  final Arg<bool> fullWidthArg;

  final Arg<bool> primaryArg;

  final Arg<WindowSize?>? windowSizeArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<bool> backArg;

  RequiredPreset<StratumTextInput> get searchField => searchFieldArg.value;

  String? get backLabel => backLabelArg?.value;

  Preset<StratumTopNavigationActions> get actions => actionsArg.value;

  StratumTopNavigationPosition get position => positionArg.value;

  bool get fullWidth => fullWidthArg.value;

  bool get primary => primaryArg.value;

  WindowSize? get windowSize => windowSizeArg?.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  bool get back => backArg.value;

  @override
  List<Arg?> get list => [
    searchFieldArg,
    backLabelArg,
    actionsArg,
    positionArg,
    fullWidthArg,
    primaryArg,
    windowSizeArg,
    themeModeArg,
    backArg,
  ];
}
