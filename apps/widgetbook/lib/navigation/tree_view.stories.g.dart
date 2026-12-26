// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'tree_view.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumTreeView, StoryArgs<StratumTreeView>>;
typedef _Scenario = StratumTreeViewScenario;
typedef _Defaults = StratumTreeViewDefaults;
typedef _Story = StratumTreeViewStory;
typedef _Args = TreeViewKnobsArgs;
final StratumTreeViewComponent =
    Component<StratumTreeView, StoryArgs<StratumTreeView>>(
      name: componentMeta.name ?? 'StratumTreeView',
      path: componentMeta.path ?? 'navigation',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a hierarchy of nodes as indented rows the user can open and close.

Also called: Tree. The tree draws every row from [nodes] inside its own
scroll view; only rows on screen build. The tree is controlled: a row is
open when its id is in [expandedIds] and selected when its id is
[selectedId], so fresh node objects with the same ids keep both. A change
of [expandedIds] opens and closes rows with a slide on the theme's
`fast` level, a jump under reduced motion. [onSelected] reports the id of a
tapped row, and [rowTapAction] says whether a tap on the body of an
expandable row selects it or opens or closes it. A tap on its chevron only
opens or closes it.

With [showExpandButton] at `onHover`, a row with an icon and sub items draws
the icon at rest and, unless it is disabled, its chevron in the icon's place
while the row is hovered, pressed, or carries the focus ring. A row with
sub items and no icon always shows its chevron, and iOS and Android show
both side by side.

The tree is one Tab stop that tracks one row: the up and down arrows move
to the previous and next enabled row, the right arrow opens a closed row
or enters an open one, the left arrow closes an open row or returns to its
parent (both swap under right-to-left), and Enter acts on the tracked row
as a tap on its body does.

The tree takes the full width its parent gives, or [customWidth] in px
when set, and scrolls its own rows, so its parent must bound its height: a
debug build asserts otherwise.

A [customHeight] sets the height of every row in px; the text, captions,
icon, chevron, level space, padding, and gap take the largest size step
that fits it. [metrics] replaces the lengths of the step for this tree,
below a custom height.

A node marked `expandable` can be opened before it has children, and a
`loading` node draws a spinner at the end of its row and reads
[loadingLabel] with its label.

## Use when

- Browsing a nested set such as folders or categories

## Don't use when

- The set is flat; use a list instead

## Accessibility

- Reads each row as a list item: its text, captions, level, position, and
  open state, and a loading row's loading label too; the open state sits in
  the label and the expanded flag stays unset, since it would read twice
  and drop the localized text
- Reads the selected row as selected, and offers a screen reader the
  open or close action on an enabled expandable row''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTreeViewScenario = Scenario<StratumTreeView, TreeViewKnobsArgs>;
typedef StratumTreeViewDefaults = Defaults<StratumTreeView, TreeViewKnobsArgs>;

class StratumTreeViewStory extends Story<StratumTreeView, TreeViewKnobsArgs> {
  StratumTreeViewStory({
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

class TreeViewKnobsArgs extends StoryArgs<StratumTreeView> {
  TreeViewKnobsArgs({
    required Arg<RequiredPreset<List<StratumTreeNode>>> nodes,
    required Arg<RequiredPreset<Set<String>>> expandedIds,
    required Arg<Preset<String>> selectedId,
    Arg<bool>? showGuideLines,
    Arg<StratumTreeExpandButtonMode>? showExpandButton,
    Arg<StratumTreeRowTapAction>? rowTapAction,
    Arg<String?>? loadingLabel,
    required Arg<Preset<String Function(int)>> levelLabel,
    required Arg<Preset<String Function(int, int)>> positionLabel,
    Arg<String?>? expandedLabel,
    Arg<String?>? collapsedLabel,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<StratumTreeViewMetrics>> metrics,
    Arg<bool>? showIcon,
    Arg<bool>? showDisabled,
    Arg<bool>? expandable,
    Arg<bool>? loading,
  }) : this.nodesArg = $initArg('nodes', nodes, null)!,
       this.expandedIdsArg = $initArg('expandedIds', expandedIds, null)!,
       this.selectedIdArg = $initArg('selectedId', selectedId, null)!,
       this.showGuideLinesArg = $initArg(
         'showGuideLines',
         showGuideLines,
         BoolArg(false),
       )!,
       this.showExpandButtonArg = $initArg(
         'showExpandButton',
         showExpandButton,
         EnumArg<StratumTreeExpandButtonMode>(
           StratumTreeExpandButtonMode.onHover,
           values: StratumTreeExpandButtonMode.values,
         ),
       )!,
       this.rowTapActionArg = $initArg(
         'rowTapAction',
         rowTapAction,
         EnumArg<StratumTreeRowTapAction>(
           StratumTreeRowTapAction.select,
           values: StratumTreeRowTapAction.values,
         ),
       )!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         loadingLabel,
         NullableStringArg(null),
       )!,
       this.levelLabelArg = $initArg('levelLabel', levelLabel, null)!,
       this.positionLabelArg = $initArg('positionLabel', positionLabel, null)!,
       this.expandedLabelArg = $initArg(
         'expandedLabel',
         expandedLabel,
         NullableStringArg(null),
       )!,
       this.collapsedLabelArg = $initArg(
         'collapsedLabel',
         collapsedLabel,
         NullableStringArg(null),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.showIconArg = $initArg('showIcon', showIcon, BoolArg(false))!,
       this.showDisabledArg = $initArg(
         'showDisabled',
         showDisabled,
         BoolArg(false),
       )!,
       this.expandableArg = $initArg('expandable', expandable, BoolArg(false))!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!;

  TreeViewKnobsArgs.fixed({
    required RequiredPreset<List<StratumTreeNode>> nodes,
    required RequiredPreset<Set<String>> expandedIds,
    required Preset<String> selectedId,
    bool showGuideLines = false,
    StratumTreeExpandButtonMode showExpandButton =
        StratumTreeExpandButtonMode.onHover,
    StratumTreeRowTapAction rowTapAction = StratumTreeRowTapAction.select,
    String? loadingLabel = null,
    required Preset<String Function(int)> levelLabel,
    required Preset<String Function(int, int)> positionLabel,
    String? expandedLabel = null,
    String? collapsedLabel = null,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    required Preset<StratumTreeViewMetrics> metrics,
    bool showIcon = false,
    bool showDisabled = false,
    bool expandable = false,
    bool loading = false,
  }) : this.nodesArg = $initArg('nodes', Arg.fixed(nodes), null)!,
       this.expandedIdsArg = $initArg(
         'expandedIds',
         Arg.fixed(expandedIds),
         null,
       )!,
       this.selectedIdArg = $initArg(
         'selectedId',
         Arg.fixed(selectedId),
         null,
       )!,
       this.showGuideLinesArg = $initArg(
         'showGuideLines',
         Arg.fixed(showGuideLines),
         null,
       )!,
       this.showExpandButtonArg = $initArg(
         'showExpandButton',
         Arg.fixed(showExpandButton),
         null,
       )!,
       this.rowTapActionArg = $initArg(
         'rowTapAction',
         Arg.fixed(rowTapAction),
         null,
       )!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         loadingLabel == null ? null : Arg.fixed(loadingLabel),
         null,
       ),
       this.levelLabelArg = $initArg(
         'levelLabel',
         Arg.fixed(levelLabel),
         null,
       )!,
       this.positionLabelArg = $initArg(
         'positionLabel',
         Arg.fixed(positionLabel),
         null,
       )!,
       this.expandedLabelArg = $initArg(
         'expandedLabel',
         expandedLabel == null ? null : Arg.fixed(expandedLabel),
         null,
       ),
       this.collapsedLabelArg = $initArg(
         'collapsedLabel',
         collapsedLabel == null ? null : Arg.fixed(collapsedLabel),
         null,
       ),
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
       this.showIconArg = $initArg('showIcon', Arg.fixed(showIcon), null)!,
       this.showDisabledArg = $initArg(
         'showDisabled',
         Arg.fixed(showDisabled),
         null,
       )!,
       this.expandableArg = $initArg(
         'expandable',
         Arg.fixed(expandable),
         null,
       )!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!;

  final Arg<RequiredPreset<List<StratumTreeNode>>> nodesArg;

  final Arg<RequiredPreset<Set<String>>> expandedIdsArg;

  final Arg<Preset<String>> selectedIdArg;

  final Arg<bool> showGuideLinesArg;

  final Arg<StratumTreeExpandButtonMode> showExpandButtonArg;

  final Arg<StratumTreeRowTapAction> rowTapActionArg;

  final Arg<String?>? loadingLabelArg;

  final Arg<Preset<String Function(int)>> levelLabelArg;

  final Arg<Preset<String Function(int, int)>> positionLabelArg;

  final Arg<String?>? expandedLabelArg;

  final Arg<String?>? collapsedLabelArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<StratumTreeViewMetrics>> metricsArg;

  final Arg<bool> showIconArg;

  final Arg<bool> showDisabledArg;

  final Arg<bool> expandableArg;

  final Arg<bool> loadingArg;

  RequiredPreset<List<StratumTreeNode>> get nodes => nodesArg.value;

  RequiredPreset<Set<String>> get expandedIds => expandedIdsArg.value;

  Preset<String> get selectedId => selectedIdArg.value;

  bool get showGuideLines => showGuideLinesArg.value;

  StratumTreeExpandButtonMode get showExpandButton => showExpandButtonArg.value;

  StratumTreeRowTapAction get rowTapAction => rowTapActionArg.value;

  String? get loadingLabel => loadingLabelArg?.value;

  Preset<String Function(int)> get levelLabel => levelLabelArg.value;

  Preset<String Function(int, int)> get positionLabel => positionLabelArg.value;

  String? get expandedLabel => expandedLabelArg?.value;

  String? get collapsedLabel => collapsedLabelArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<StratumTreeViewMetrics> get metrics => metricsArg.value;

  bool get showIcon => showIconArg.value;

  bool get showDisabled => showDisabledArg.value;

  bool get expandable => expandableArg.value;

  bool get loading => loadingArg.value;

  @override
  List<Arg?> get list => [
    nodesArg,
    expandedIdsArg,
    selectedIdArg,
    showGuideLinesArg,
    showExpandButtonArg,
    rowTapActionArg,
    loadingLabelArg,
    levelLabelArg,
    positionLabelArg,
    expandedLabelArg,
    collapsedLabelArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    metricsArg,
    showIconArg,
    showDisabledArg,
    expandableArg,
    loadingArg,
  ];
}
