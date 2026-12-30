// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'tabs.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumTabs, StoryArgs<StratumTabs>>;
typedef _Scenario = StratumTabsScenario;
typedef _Defaults = StratumTabsDefaults;
typedef _Story = StratumTabsStory;
typedef _Args = TabsKnobsArgs;
final StratumTabsComponent = Component<StratumTabs, StoryArgs<StratumTabs>>(
  name: componentMeta.name ?? 'StratumTabs',
  path: componentMeta.path ?? 'navigation',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Shows a bar of tabs, one of which is selected.

Also called: Tab bar. The bar draws only itself; the Developer places each
tab's content.

A [customWidth] sets the width of the bar in px, in place of the width its
direction gives it. A [customHeight] sets the height of each tab in px; its
text, padding, and corners take the largest size step that fits it.
[metrics] replaces the lengths of the step for this bar, below a custom
height.

With [equalWidth], every tab of a horizontal bar is as wide as its widest
tab, and the tabs share a [customWidth] with room to spare.

A vertical bar is one column wide, and its tabs fill the column; a tab's
label wraps inside it. With the icons above the labels the column is
narrower, and each icon and label sit centered on the tab.

A bar whose tabs outgrow it scrolls along its direction and draws no
scrollbar.

The bar is controlled: the Developer owns the list and the index. A tap on
a tab calls [onSelected]; a tap on a close button calls [onClose], and then
[onSelected] with the index to select in the list without the closed tab.

## Use when

- Switching between views that share one place on screen

## Don't use when

- The views are steps in a fixed order; use a stepper instead

## Accessibility

- Reads the bar as a tab bar and each tab as one tab: its label, its
  place, its badge, and whether it is selected and enabled
- Reads a close button apart from its tab''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumTabsScenario = Scenario<StratumTabs, TabsKnobsArgs>;
typedef StratumTabsDefaults = Defaults<StratumTabs, TabsKnobsArgs>;

class StratumTabsStory extends Story<StratumTabs, TabsKnobsArgs> {
  StratumTabsStory({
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

class TabsKnobsArgs extends StoryArgs<StratumTabs> {
  TabsKnobsArgs({
    required Arg<RequiredPreset<List<StratumTabItem>>> items,
    Arg<int>? selectedIndex,
    Arg<StratumTabsDirection>? direction,
    Arg<StratumTabIconPosition>? iconPosition,
    Arg<String?>? closeButtonLabel,
    required Arg<Preset<String Function(int, int)>> positionLabel,
    Arg<bool>? equalWidth,
    Arg<StratumTabsStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<StratumTabsMetrics>> metrics,
    Arg<bool>? showBadge,
    Arg<bool>? showIcon,
    Arg<bool>? showDisabled,
    Arg<bool>? showLabel,
    Arg<String?>? semanticsLabel,
  }) : this.itemsArg = $initArg('items', items, null)!,
       this.selectedIndexArg = $initArg(
         'selectedIndex',
         selectedIndex,
         IntArg(0),
       )!,
       this.directionArg = $initArg(
         'direction',
         direction,
         EnumArg<StratumTabsDirection>(
           StratumTabsDirection.horizontal,
           values: StratumTabsDirection.values,
         ),
       )!,
       this.iconPositionArg = $initArg(
         'iconPosition',
         iconPosition,
         EnumArg<StratumTabIconPosition>(
           StratumTabIconPosition.start,
           values: StratumTabIconPosition.values,
         ),
       )!,
       this.closeButtonLabelArg = $initArg(
         'closeButtonLabel',
         closeButtonLabel,
         NullableStringArg(null),
       )!,
       this.positionLabelArg = $initArg('positionLabel', positionLabel, null)!,
       this.equalWidthArg = $initArg('equalWidth', equalWidth, BoolArg(false))!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumTabsStyle>(
           StratumTabsStyle.filled,
           values: StratumTabsStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.showBadgeArg = $initArg('showBadge', showBadge, BoolArg(false))!,
       this.showIconArg = $initArg('showIcon', showIcon, BoolArg(false))!,
       this.showDisabledArg = $initArg(
         'showDisabled',
         showDisabled,
         BoolArg(false),
       )!,
       this.showLabelArg = $initArg('showLabel', showLabel, BoolArg(true))!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
         NullableStringArg(null),
       )!;

  TabsKnobsArgs.fixed({
    required RequiredPreset<List<StratumTabItem>> items,
    int selectedIndex = 0,
    StratumTabsDirection direction = StratumTabsDirection.horizontal,
    StratumTabIconPosition iconPosition = StratumTabIconPosition.start,
    String? closeButtonLabel = null,
    required Preset<String Function(int, int)> positionLabel,
    bool equalWidth = false,
    StratumTabsStyle style = StratumTabsStyle.filled,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    required Preset<StratumTabsMetrics> metrics,
    bool showBadge = false,
    bool showIcon = false,
    bool showDisabled = false,
    bool showLabel = true,
    String? semanticsLabel = null,
  }) : this.itemsArg = $initArg('items', Arg.fixed(items), null)!,
       this.selectedIndexArg = $initArg(
         'selectedIndex',
         Arg.fixed(selectedIndex),
         null,
       )!,
       this.directionArg = $initArg('direction', Arg.fixed(direction), null)!,
       this.iconPositionArg = $initArg(
         'iconPosition',
         Arg.fixed(iconPosition),
         null,
       )!,
       this.closeButtonLabelArg = $initArg(
         'closeButtonLabel',
         closeButtonLabel == null ? null : Arg.fixed(closeButtonLabel),
         null,
       ),
       this.positionLabelArg = $initArg(
         'positionLabel',
         Arg.fixed(positionLabel),
         null,
       )!,
       this.equalWidthArg = $initArg(
         'equalWidth',
         Arg.fixed(equalWidth),
         null,
       )!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.showBadgeArg = $initArg('showBadge', Arg.fixed(showBadge), null)!,
       this.showIconArg = $initArg('showIcon', Arg.fixed(showIcon), null)!,
       this.showDisabledArg = $initArg(
         'showDisabled',
         Arg.fixed(showDisabled),
         null,
       )!,
       this.showLabelArg = $initArg('showLabel', Arg.fixed(showLabel), null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel == null ? null : Arg.fixed(semanticsLabel),
         null,
       );

  final Arg<RequiredPreset<List<StratumTabItem>>> itemsArg;

  final Arg<int> selectedIndexArg;

  final Arg<StratumTabsDirection> directionArg;

  final Arg<StratumTabIconPosition> iconPositionArg;

  final Arg<String?>? closeButtonLabelArg;

  final Arg<Preset<String Function(int, int)>> positionLabelArg;

  final Arg<bool> equalWidthArg;

  final Arg<StratumTabsStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<StratumTabsMetrics>> metricsArg;

  final Arg<bool> showBadgeArg;

  final Arg<bool> showIconArg;

  final Arg<bool> showDisabledArg;

  final Arg<bool> showLabelArg;

  final Arg<String?>? semanticsLabelArg;

  RequiredPreset<List<StratumTabItem>> get items => itemsArg.value;

  int get selectedIndex => selectedIndexArg.value;

  StratumTabsDirection get direction => directionArg.value;

  StratumTabIconPosition get iconPosition => iconPositionArg.value;

  String? get closeButtonLabel => closeButtonLabelArg?.value;

  Preset<String Function(int, int)> get positionLabel => positionLabelArg.value;

  bool get equalWidth => equalWidthArg.value;

  StratumTabsStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<StratumTabsMetrics> get metrics => metricsArg.value;

  bool get showBadge => showBadgeArg.value;

  bool get showIcon => showIconArg.value;

  bool get showDisabled => showDisabledArg.value;

  bool get showLabel => showLabelArg.value;

  String? get semanticsLabel => semanticsLabelArg?.value;

  @override
  List<Arg?> get list => [
    itemsArg,
    selectedIndexArg,
    directionArg,
    iconPositionArg,
    closeButtonLabelArg,
    positionLabelArg,
    equalWidthArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    metricsArg,
    showBadgeArg,
    showIconArg,
    showDisabledArg,
    showLabelArg,
    semanticsLabelArg,
  ];
}
