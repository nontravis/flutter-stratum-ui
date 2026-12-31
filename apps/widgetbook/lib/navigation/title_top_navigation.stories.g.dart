// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'title_top_navigation.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumTitleTopNavigation, StoryArgs<StratumTitleTopNavigation>>;
typedef _Scenario = StratumTitleTopNavigationScenario;
typedef _Defaults = StratumTitleTopNavigationDefaults;
typedef _Story = StratumTitleTopNavigationStory;
typedef _Args = TitleTopNavigationKnobsArgs;
final StratumTitleTopNavigationComponent =
    Component<StratumTitleTopNavigation, StoryArgs<StratumTitleTopNavigation>>(
      name: componentMeta.name ?? 'StratumTitleTopNavigation',
      path: componentMeta.path ?? 'navigation',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The header of one page: Back, the page's icon and title, and the actions of
that page. Also called title bar or app bar.

The bar spans the width of its parent, which must be bounded: inside a
`Row`, wrap it in `Expanded`.

## Use when

- The bar names the page a person is on

## Don't use when

- The bar holds the brand or the app's own navigation; use
  [StratumTopNavigation] instead
- A search field takes the place of the title; use
  [StratumSearchTopNavigation] instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTitleTopNavigationScenario =
    Scenario<StratumTitleTopNavigation, TitleTopNavigationKnobsArgs>;
typedef StratumTitleTopNavigationDefaults =
    Defaults<StratumTitleTopNavigation, TitleTopNavigationKnobsArgs>;

class StratumTitleTopNavigationStory
    extends Story<StratumTitleTopNavigation, TitleTopNavigationKnobsArgs> {
  StratumTitleTopNavigationStory({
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

class TitleTopNavigationKnobsArgs extends StoryArgs<StratumTitleTopNavigation> {
  TitleTopNavigationKnobsArgs({
    Arg<String?>? backLabel,
    Arg<String?>? forwardLabel,
    required Arg<Preset<StratumBreadcrumb>> breadcrumbs,
    Arg<SlotPreset>? icon,
    required Arg<Preset<String>> title,
    required Arg<Preset<StratumBadge>> badge,
    Arg<SlotPreset>? infoButton,
    Arg<SlotPreset>? center,
    required Arg<Preset<StratumTopNavigationActions>> actions,
    required Arg<Preset<StratumIconButton>> minimizeButton,
    Arg<StratumTopNavigationPosition>? position,
    Arg<StratumTopNavigationAlign>? align,
    Arg<bool>? fullWidth,
    Arg<bool>? primary,
    Arg<WindowSize?>? windowSize,
    Arg<ThemeMode?>? themeMode,
    Arg<bool>? back,
    Arg<bool>? forward,
  }) : this.backLabelArg = $initArg(
         'backLabel',
         backLabel,
         NullableStringArg(null),
       )!,
       this.forwardLabelArg = $initArg(
         'forwardLabel',
         forwardLabel,
         NullableStringArg(null),
       )!,
       this.breadcrumbsArg = $initArg('breadcrumbs', breadcrumbs, null)!,
       this.iconArg = $initArg(
         'icon',
         icon,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.titleArg = $initArg('title', title, null)!,
       this.badgeArg = $initArg('badge', badge, null)!,
       this.infoButtonArg = $initArg(
         'infoButton',
         infoButton,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.centerArg = $initArg(
         'center',
         center,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.actionsArg = $initArg('actions', actions, null)!,
       this.minimizeButtonArg = $initArg(
         'minimizeButton',
         minimizeButton,
         null,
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
       this.backArg = $initArg('back', back, BoolArg(false))!,
       this.forwardArg = $initArg('forward', forward, BoolArg(false))!;

  TitleTopNavigationKnobsArgs.fixed({
    String? backLabel = null,
    String? forwardLabel = null,
    required Preset<StratumBreadcrumb> breadcrumbs,
    SlotPreset icon = SlotPreset.none,
    required Preset<String> title,
    required Preset<StratumBadge> badge,
    SlotPreset infoButton = SlotPreset.none,
    SlotPreset center = SlotPreset.slot,
    required Preset<StratumTopNavigationActions> actions,
    required Preset<StratumIconButton> minimizeButton,
    StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
    StratumTopNavigationAlign align = StratumTopNavigationAlign.start,
    bool fullWidth = false,
    bool primary = true,
    WindowSize? windowSize = null,
    ThemeMode? themeMode = null,
    bool back = false,
    bool forward = false,
  }) : this.backLabelArg = $initArg(
         'backLabel',
         backLabel == null ? null : Arg.fixed(backLabel),
         null,
       ),
       this.forwardLabelArg = $initArg(
         'forwardLabel',
         forwardLabel == null ? null : Arg.fixed(forwardLabel),
         null,
       ),
       this.breadcrumbsArg = $initArg(
         'breadcrumbs',
         Arg.fixed(breadcrumbs),
         null,
       )!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.badgeArg = $initArg('badge', Arg.fixed(badge), null)!,
       this.infoButtonArg = $initArg(
         'infoButton',
         Arg.fixed(infoButton),
         null,
       )!,
       this.centerArg = $initArg('center', Arg.fixed(center), null)!,
       this.actionsArg = $initArg('actions', Arg.fixed(actions), null)!,
       this.minimizeButtonArg = $initArg(
         'minimizeButton',
         Arg.fixed(minimizeButton),
         null,
       )!,
       this.positionArg = $initArg('position', Arg.fixed(position), null)!,
       this.alignArg = $initArg('align', Arg.fixed(align), null)!,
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
       this.backArg = $initArg('back', Arg.fixed(back), null)!,
       this.forwardArg = $initArg('forward', Arg.fixed(forward), null)!;

  final Arg<String?>? backLabelArg;

  final Arg<String?>? forwardLabelArg;

  final Arg<Preset<StratumBreadcrumb>> breadcrumbsArg;

  final Arg<SlotPreset> iconArg;

  final Arg<Preset<String>> titleArg;

  final Arg<Preset<StratumBadge>> badgeArg;

  final Arg<SlotPreset> infoButtonArg;

  final Arg<SlotPreset> centerArg;

  final Arg<Preset<StratumTopNavigationActions>> actionsArg;

  final Arg<Preset<StratumIconButton>> minimizeButtonArg;

  final Arg<StratumTopNavigationPosition> positionArg;

  final Arg<StratumTopNavigationAlign> alignArg;

  final Arg<bool> fullWidthArg;

  final Arg<bool> primaryArg;

  final Arg<WindowSize?>? windowSizeArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<bool> backArg;

  final Arg<bool> forwardArg;

  String? get backLabel => backLabelArg?.value;

  String? get forwardLabel => forwardLabelArg?.value;

  Preset<StratumBreadcrumb> get breadcrumbs => breadcrumbsArg.value;

  SlotPreset get icon => iconArg.value;

  Preset<String> get title => titleArg.value;

  Preset<StratumBadge> get badge => badgeArg.value;

  SlotPreset get infoButton => infoButtonArg.value;

  SlotPreset get center => centerArg.value;

  Preset<StratumTopNavigationActions> get actions => actionsArg.value;

  Preset<StratumIconButton> get minimizeButton => minimizeButtonArg.value;

  StratumTopNavigationPosition get position => positionArg.value;

  StratumTopNavigationAlign get align => alignArg.value;

  bool get fullWidth => fullWidthArg.value;

  bool get primary => primaryArg.value;

  WindowSize? get windowSize => windowSizeArg?.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  bool get back => backArg.value;

  bool get forward => forwardArg.value;

  @override
  List<Arg?> get list => [
    backLabelArg,
    forwardLabelArg,
    breadcrumbsArg,
    iconArg,
    titleArg,
    badgeArg,
    infoButtonArg,
    centerArg,
    actionsArg,
    minimizeButtonArg,
    positionArg,
    alignArg,
    fullWidthArg,
    primaryArg,
    windowSizeArg,
    themeModeArg,
    backArg,
    forwardArg,
  ];
}
