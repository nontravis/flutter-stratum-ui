import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_view_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'tree_view_knobs.dart';

part 'tree_view.stories.g.dart';
part 'tree_view.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const SizedBox(
  width: 240,
  height: 120,
  child: StratumTreeView(
    nodes: [
      StratumTreeNode(id: 'docs', label: 'Documents'),
      StratumTreeNode(id: 'pics', label: 'Pictures'),
    ],
    selectedId: 'docs',
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=948-443',
  ),
  usage: _$usage,
  dos: [
    'Give every node a stable `id`; the tree keys expansion and selection '
        'by it.',
    'Place the tree in a parent with a bounded height; it owns its scroll '
        'view.',
  ],
  donts: [
    'Use a tree for a flat set; a list takes that.',
    'Pass an empty label; a debug build stops on it.',
  ],
  accessibility: [
    'A screen reader reads each row by its label, captions, level, position, '
        'and open state, and a loading row with the loading label; the '
        'loadingLabel, levelLabel, positionLabel, expandedLabel, and '
        'collapsedLabel knobs set those texts and empty reads the built-in '
        'ones.',
    'A screen reader opens and closes an enabled expandable row by its expand '
        'and collapse actions.',
    'An empty list draws nothing and adds no node.',
  ],
);

const meta = Meta(StratumTreeView.new, argsType: TreeViewKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Tree view',
  path: CatalogSection.navigation.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _documents = SampleText(th: 'เอกสาร', en: 'Documents');
const _pictures = SampleText(th: 'รูปภาพ', en: 'Pictures');
const _music = SampleText(th: 'เพลง', en: 'Music');
const _invoices = SampleText(th: 'ใบแจ้งหนี้', en: 'Invoices');

final _nodes = <RequiredPreset<List<StratumTreeNode>>>[
  RequiredPreset(
    'Three folders',
    (context) => [
      StratumTreeNode(
        id: 'documents',
        label: _documents.of(context),
        children: [
          StratumTreeNode(id: 'invoices', label: _invoices.of(context)),
        ],
      ),
      StratumTreeNode(id: 'pictures', label: _pictures.of(context)),
      StratumTreeNode(id: 'music', label: _music.of(context)),
    ],
  ),
  RequiredPreset(
    'With captions',
    (context) => [
      StratumTreeNode(
        id: 'documents',
        label: _documents.of(context),
        trailingCaption: '12',
        children: [
          StratumTreeNode(
            id: 'invoices',
            label: _invoices.of(context),
            bottomCaption: '2.4 MB',
          ),
        ],
      ),
      StratumTreeNode(
        id: 'pictures',
        label: _pictures.of(context),
        trailingCaption: '348',
      ),
      StratumTreeNode(id: 'music', label: _music.of(context)),
    ],
  ),
  RequiredPreset('Empty', (context) => const []),
];

final _expandedIds = <RequiredPreset<Set<String>>>[
  RequiredPreset('None open', (context) => const {}),
  RequiredPreset('Documents open', (context) => const {'documents'}),
];

final _selectedIds = <Preset<String>>[
  const Preset.none(),
  Preset('Documents', (context) => 'documents'),
  Preset('Pictures', (context) => 'pictures'),
];

/// The level labels this page offers: the built-in one, then one in the
/// caller's own words.
final _levelLabels = <Preset<String Function(int level)>>[
  const Preset.none(),
  Preset(
    'Depth',
    (context) =>
        (level) => 'depth $level',
  ),
];

/// The position labels this page offers: the built-in one, then one in the
/// caller's own words.
final _positionLabels = <Preset<String Function(int position, int count)>>[
  const Preset.none(),
  Preset(
    'Item of total',
    (context) =>
        (position, count) => 'item $position of $count',
  ),
];

/// A cleared text knob reads `''`; the widget takes null for the built-in label.
String? _textOrNull(String? value) => value?.isEmpty ?? true ? null : value;

/// [nodes] with the Playground's icon, disabled, expandable, and loading
/// knobs applied.
List<StratumTreeNode> _decorated(
  List<StratumTreeNode> nodes, {
  required bool showIcon,
  required bool showDisabled,
  required bool expandable,
  required bool loading,
  bool topLevel = true,
}) => [
  for (final (index, node) in nodes.indexed)
    node.copyWith(
      icon: showIcon ? const Icon(PhosphorIconsRegular.folder) : null,
      disabled: showDisabled && topLevel && index == 0,
      expandable: expandable && node.children.isEmpty,
      loading: loading && topLevel && index == 1,
      children: _decorated(
        node.children,
        showIcon: showIcon,
        showDisabled: showDisabled,
        expandable: expandable,
        loading: loading,
        topLevel: false,
      ),
    ),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
TreeViewKnobsArgs _knobs() => TreeViewKnobsArgs(
  nodes: requiredPresetKnob('nodes', _nodes),
  expandedIds: requiredPresetKnob('expandedIds', _expandedIds),
  selectedId: presetKnob('selectedId', _selectedIds),
  levelLabel: presetKnob('levelLabel', _levelLabels),
  positionLabel: presetKnob('positionLabel', _positionLabels),
  size: NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
  customWidth: presetKnob('customWidth', treeViewCustomWidthPresets),
  customHeight: presetKnob('customHeight', treeViewCustomHeightPresets),
  metrics: presetKnob('metrics', treeViewMetricsPresets),
  showIcon: BoolArg(false),
  showDisabled: BoolArg(false),
  expandable: BoolArg(false),
  loading: BoolArg(false),
);

/// Gives the tree the bounded box its own scroll view needs.
Widget _boundedSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => playgroundSetup(
  context,
  SizedBox(width: 320, height: 280, child: child),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _boundedSetup,
  builder: (context, args) => _PlaygroundTree(
    nodes: _decorated(
      args.nodes.valueOf(context),
      showIcon: args.showIcon,
      showDisabled: args.showDisabled,
      expandable: args.expandable,
      loading: args.loading,
    ),
    expandedIds: args.expandedIds.valueOf(context),
    selectedId: args.selectedId.build(context),
    showGuideLines: args.showGuideLines,
    loadingLabel: _textOrNull(args.loadingLabel),
    levelLabel: args.levelLabel.build(context),
    positionLabel: args.positionLabel.build(context),
    expandedLabel: _textOrNull(args.expandedLabel),
    collapsedLabel: _textOrNull(args.collapsedLabel),
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    onSelected: reportValue(context, 'onSelected'),
    onExpandChanged: _reportExpandChanged(context),
    metrics: args.metrics.build(context),
  ),
);

void Function(String id, bool expanded) _reportExpandChanged(
  BuildContext context,
) {
  final report = CallbackReport.reporter(context, 'onExpandChanged');
  return (_, _) => report();
}

/// The Playground's tree: a [StratumTreeView] whose open and selected ids
/// are the knobs' until the user taps, then the ones the tree reports; a
/// knob that changes them takes over again.
class _PlaygroundTree extends StratumTreeView {
  const _PlaygroundTree({
    required super.nodes,
    required super.expandedIds,
    required super.selectedId,
    required super.showGuideLines,
    required super.loadingLabel,
    required super.levelLabel,
    required super.positionLabel,
    required super.expandedLabel,
    required super.collapsedLabel,
    required super.size,
    required super.customWidth,
    required super.customHeight,
    required super.onSelected,
    required super.onExpandChanged,
    required super.metrics,
  });

  @override
  State<StratumTreeView> createState() => _PlaygroundTreeState();
}

class _PlaygroundTreeState extends State<_PlaygroundTree> {
  late Set<String> _expandedIds = widget.expandedIds;
  late String? _selectedId = widget.selectedId;

  @override
  void didUpdateWidget(_PlaygroundTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!setEquals(oldWidget.expandedIds, widget.expandedIds)) {
      _expandedIds = widget.expandedIds;
    }
    if (oldWidget.selectedId != widget.selectedId) {
      _selectedId = widget.selectedId;
    }
  }

  void _select(String id) {
    setState(() => _selectedId = id);
    widget.onSelected?.call(id);
  }

  void _setExpanded(String id, bool expanded) {
    setState(
      () => _expandedIds = {
        for (final open in _expandedIds)
          if (open != id) open,
        if (expanded) id,
      },
    );
    widget.onExpandChanged?.call(id, expanded);
  }

  @override
  Widget build(BuildContext context) => StratumTreeView(
    nodes: widget.nodes,
    expandedIds: _expandedIds,
    selectedId: _selectedId,
    showGuideLines: widget.showGuideLines,
    loadingLabel: widget.loadingLabel,
    levelLabel: widget.levelLabel,
    positionLabel: widget.positionLabel,
    expandedLabel: widget.expandedLabel,
    collapsedLabel: widget.collapsedLabel,
    size: widget.size,
    customWidth: widget.customWidth,
    customHeight: widget.customHeight,
    onSelected: _select,
    onExpandChanged: _setExpanded,
    metrics: widget.metrics,
  );
}

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TreeViewKnobsArgs _fixedKnobs() => TreeViewKnobsArgs.fixed(
  nodes: _nodes.first,
  expandedIds: _expandedIds.first,
  selectedId: _selectedIds.first,
  levelLabel: _levelLabels.first,
  positionLabel: _positionLabels.first,
  customWidth: treeViewCustomWidthPresets.first,
  customHeight: treeViewCustomHeightPresets.first,
  metrics: treeViewMetricsPresets.first,
);

/// The component of a story that draws its own layout through `setup`, which
/// drops this child.
StratumTreeView _frameChild(BuildContext context, TreeViewKnobsArgs args) =>
    const StratumTreeView(nodes: []);

/// The folders every look draws: Documents holds Invoices, beside Pictures
/// and Music.
List<StratumTreeNode> _folders(
  BuildContext context, {
  bool icons = false,
  bool captions = false,
}) {
  final icon = icons ? const Icon(PhosphorIconsRegular.folder) : null;
  return [
    StratumTreeNode(
      id: 'documents',
      label: _documents.of(context),
      icon: icon,
      trailingCaption: captions ? '12' : null,
      children: [
        StratumTreeNode(
          id: 'invoices',
          label: _invoices.of(context),
          icon: icon,
          bottomCaption: captions ? '2.4 MB' : null,
        ),
      ],
    ),
    StratumTreeNode(
      id: 'pictures',
      label: _pictures.of(context),
      icon: icon,
      trailingCaption: captions ? '348' : null,
    ),
    StratumTreeNode(id: 'music', label: _music.of(context), icon: icon),
  ];
}

/// The sizes the tree draws.
const _variantSizes = [WidgetSize.small, WidgetSize.medium, WidgetSize.large];

/// A tree in the bounded box its own scroll view needs.
Widget _boxed(Widget tree) => fixedBox(width: 280, height: 200, child: tree);

/// Each size, then the guide lines, captions, and row states, with Documents
/// open and Pictures selected.
Widget _variantsGrid() => Builder(
  builder: (context) {
    StratumTreeView tree({
      WidgetSize? size,
      bool guideLines = false,
      bool icons = true,
      bool captions = false,
      List<StratumTreeNode>? nodes,
    }) => StratumTreeView(
      nodes: nodes ?? _folders(context, icons: icons, captions: captions),
      expandedIds: const {'documents'},
      selectedId: 'pictures',
      showGuideLines: guideLines,
      size: size,
    );
    return VariantsGrid(
      sections: [
        VariantSection(
          title: 'size',
          cells: [
            for (final size in _variantSizes)
              VariantCell(
                caption: size.name,
                child: _boxed(tree(size: size)),
              ),
          ],
        ),
        VariantSection(
          title: 'guide lines',
          cells: [
            VariantCell(caption: 'off', child: _boxed(tree())),
            VariantCell(caption: 'on', child: _boxed(tree(guideLines: true))),
          ],
        ),
        VariantSection(
          title: 'captions',
          cells: [
            VariantCell(
              caption: 'trailing and bottom',
              child: _boxed(tree(captions: true)),
            ),
          ],
        ),
        VariantSection(
          title: 'row states',
          cells: [
            VariantCell(
              caption: 'disabled first row',
              child: _boxed(
                tree(
                  nodes: [
                    for (final (index, node) in _folders(context).indexed)
                      node.copyWith(disabled: index == 0),
                  ],
                ),
              ),
            ),
            VariantCell(
              caption: 'loading second row',
              child: _boxed(
                tree(
                  nodes: [
                    for (final (index, node) in _folders(context).indexed)
                      node.copyWith(loading: index == 1),
                  ],
                ),
              ),
            ),
            VariantCell(
              caption: 'expandable before its children load',
              child: _boxed(
                tree(
                  nodes: [
                    for (final (index, node) in _folders(context).indexed)
                      node.copyWith(expandable: index == 2),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  },
);

/// The tree the Accessibility scenarios draw, with [open] rows open.
Widget _tree(BuildContext context, {Set<String> open = const {'documents'}}) =>
    _boxed(
      StratumTreeView(
        nodes: _folders(context, icons: true),
        expandedIds: open,
        selectedId: 'documents',
        onSelected: (_) {},
        onExpandChanged: (_, _) {},
      ),
    );

final _motionTrigger = MotionTrigger(
  label: const SampleText(
    th: 'เปิดโฟลเดอร์เอกสาร',
    en: 'Open the Documents folder',
  ),
  build: (context, triggered) =>
      _tree(context, open: triggered ? const {'documents'} : const {}),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'แถวที่เลือก', en: 'Selected row'),
    cue: const SampleText(
      th: 'แถบพื้นหลังเต็มแถวและการอ่านว่าเลือกอยู่',
      en: 'A fill behind the whole row, read as selected',
    ),
    build: _tree,
  ),
  AccessibilityState(
    name: const SampleText(th: 'แถวที่เปิดอยู่', en: 'Open row'),
    cue: const SampleText(
      th: 'ลูกศรชี้ลง และแถวลูกอยู่ใต้แถวนี้',
      en: 'The chevron points down and the children sit below',
    ),
    build: _tree,
  ),
  AccessibilityState(
    name: const SampleText(th: 'แถวที่ปิดใช้งาน', en: 'Disabled row'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => _boxed(
      StratumTreeView(
        nodes: [
          for (final (index, node) in _folders(context, icons: true).indexed)
            node.copyWith(disabled: index == 1),
        ],
        onSelected: (_) {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'แถวที่กำลังโหลด', en: 'Loading row'),
    cue: const SampleText(
      th: 'รูปวงหมุนที่ท้ายแถว',
      en: 'The spinner shape at the end of the row',
    ),
    build: (context) => _boxed(
      StratumTreeView(
        nodes: [
          for (final (index, node) in _folders(context, icons: true).indexed)
            node.copyWith(loading: index == 2),
        ],
        onSelected: (_) {},
      ),
    ),
  ),
];

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _tree,
    motionTrigger: _motionTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _storageScenario = 'Cloud storage: folders of a shared drive';
const _shopScenario = 'E-commerce: a category menu';
const _workspaceScenario = 'Project management: a folder that loads on open';
const _bankScenario = 'Banking: accounts grouped by branch';

/// A tree in a side panel as an app places it, open and selected as the user
/// taps; [nodesOf] builds its rows.
class _TreeScene extends StatefulWidget {
  const _TreeScene({
    required this.nodesOf,
    required this.open,
    required this.selected,
    this.guideLines = false,
    this.size,
  });

  final List<StratumTreeNode> Function(BuildContext context) nodesOf;
  final Set<String> open;
  final String selected;
  final bool guideLines;
  final WidgetSize? size;

  @override
  State<_TreeScene> createState() => _TreeSceneState();
}

class _TreeSceneState extends State<_TreeScene> {
  late Set<String> _open = widget.open;
  late String _selected = widget.selected;

  @override
  Widget build(BuildContext context) => ContainerLayout(
    style: WidgetStyle(
      width: 320,
      height: 320,
      padding: EdgeInsets.all(context.theme.space.md),
    ),
    child: StratumTreeView(
      nodes: widget.nodesOf(context),
      expandedIds: _open,
      selectedId: _selected,
      showGuideLines: widget.guideLines,
      size: widget.size,
      onSelected: (id) => setState(() => _selected = id),
      onExpandChanged: (id, expanded) => setState(
        () => _open = {
          for (final open in _open)
            if (open != id) open,
          if (expanded) id,
        },
      ),
    ),
  );
}

List<StratumTreeNode> _storageNodes(BuildContext context) => [
  StratumTreeNode(
    id: 'team',
    label: const SampleText(th: 'งานของทีม', en: 'Team files').of(context),
    icon: const Icon(PhosphorIconsRegular.folder),
    trailingCaption: '24',
    children: [
      StratumTreeNode(
        id: 'budget',
        label: const SampleText(
          th: 'งบประมาณ 2569',
          en: 'Budget 2026',
        ).of(context),
        icon: const Icon(PhosphorIconsRegular.folder),
        bottomCaption: '18.2 MB',
      ),
      StratumTreeNode(
        id: 'contracts',
        label: const SampleText(th: 'สัญญา', en: 'Contracts').of(context),
        icon: const Icon(PhosphorIconsRegular.folder),
        bottomCaption: '6.7 MB',
      ),
    ],
  ),
  StratumTreeNode(
    id: 'photos',
    label: _pictures.of(context),
    icon: const Icon(PhosphorIconsRegular.folder),
    trailingCaption: '348',
  ),
];

List<StratumTreeNode> _shopNodes(BuildContext context) => [
  StratumTreeNode(
    id: 'women',
    label: const SampleText(th: 'ผู้หญิง', en: 'Women').of(context),
    children: [
      StratumTreeNode(
        id: 'shoes',
        label: const SampleText(th: 'รองเท้า', en: 'Shoes').of(context),
        children: [
          StratumTreeNode(
            id: 'sneakers',
            label: const SampleText(
              th: 'รองเท้าผ้าใบ',
              en: 'Sneakers',
            ).of(context),
            trailingCaption: '48',
          ),
          StratumTreeNode(
            id: 'sandals',
            label: const SampleText(
              th: 'รองเท้าแตะ',
              en: 'Sandals',
            ).of(context),
            trailingCaption: '31',
          ),
        ],
      ),
      StratumTreeNode(
        id: 'bags',
        label: const SampleText(th: 'กระเป๋า', en: 'Bags').of(context),
        trailingCaption: '75',
      ),
    ],
  ),
  StratumTreeNode(
    id: 'men',
    label: const SampleText(th: 'ผู้ชาย', en: 'Men').of(context),
    children: [
      StratumTreeNode(
        id: 'watches',
        label: const SampleText(th: 'นาฬิกา', en: 'Watches').of(context),
        trailingCaption: '19',
      ),
    ],
  ),
];

List<StratumTreeNode> _workspaceNodes(BuildContext context) => [
  StratumTreeNode(
    id: 'launch',
    label: const SampleText(th: 'โครงการเปิดตัว', en: 'Launch').of(context),
    icon: const Icon(PhosphorIconsRegular.folder),
    children: [
      StratumTreeNode(
        id: 'plan',
        label: const SampleText(th: 'แผนงาน', en: 'Plan').of(context),
        icon: const Icon(PhosphorIconsRegular.folder),
      ),
    ],
  ),
  StratumTreeNode(
    id: 'archive',
    label: const SampleText(th: 'เก็บถาวร', en: 'Archive').of(context),
    icon: const Icon(PhosphorIconsRegular.folder),
    loading: true,
  ),
  StratumTreeNode(
    id: 'research',
    label: const SampleText(th: 'งานวิจัย', en: 'Research').of(context),
    icon: const Icon(PhosphorIconsRegular.folder),
    expandable: true,
  ),
];

List<StratumTreeNode> _bankNodes(BuildContext context) => [
  StratumTreeNode(
    id: 'silom',
    label: const SampleText(th: 'สาขาสีลม', en: 'Silom branch').of(context),
    icon: const Icon(PhosphorIconsRegular.bank),
    children: [
      StratumTreeNode(
        id: 'savings',
        label: const SampleText(th: 'ออมทรัพย์', en: 'Savings').of(context),
        trailingCaption: '฿42,350',
      ),
      StratumTreeNode(
        id: 'closed',
        label: const SampleText(
          th: 'บัญชีที่ปิดแล้ว',
          en: 'Closed account',
        ).of(context),
        trailingCaption: '฿0',
        disabled: true,
      ),
    ],
  ),
  StratumTreeNode(
    id: 'siam',
    label: const SampleText(th: 'สาขาสยาม', en: 'Siam branch').of(context),
    icon: const Icon(PhosphorIconsRegular.bank),
    children: [
      StratumTreeNode(
        id: 'current',
        label: const SampleText(th: 'กระแสรายวัน', en: 'Current').of(context),
        trailingCaption: '฿8,120',
      ),
    ],
  ),
];

Widget _storageScene(BuildContext context) => const _TreeScene(
  nodesOf: _storageNodes,
  open: {'team'},
  selected: 'budget',
);

Widget _shopScene(BuildContext context) => const _TreeScene(
  nodesOf: _shopNodes,
  open: {'women', 'shoes'},
  selected: 'sneakers',
  guideLines: true,
  size: WidgetSize.small,
);

Widget _workspaceScene(BuildContext context) => const _TreeScene(
  nodesOf: _workspaceNodes,
  open: {'launch'},
  selected: 'plan',
  size: WidgetSize.large,
);

Widget _bankScene(BuildContext context) => const _TreeScene(
  nodesOf: _bankNodes,
  open: {'silom', 'siam'},
  selected: 'savings',
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _storageScenario, scene: _storageScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _workspaceScenario, scene: _workspaceScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
