import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_row_tap_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_view_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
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
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'tree_view_figma_examples.dart';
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
    'Put an icon on all rows of a tree or on none of them, so they read '
        'alike.',
    'Pass a different icon for an open folder; at rest the icon is what '
        'shows it.',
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
const _treeItem = SampleText(
  th: 'ป้ายกำกับรายการต้นไม้',
  en: 'Tree item label',
);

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
  showIcon: BoolArg(true),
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
    showExpandButton: args.showExpandButton,
    rowTapAction: args.rowTapAction,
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
    required super.showExpandButton,
    required super.rowTapAction,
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

  /// [nodes] with the open folder icon on each open node that has an icon.
  List<StratumTreeNode> _withOpenIcons(List<StratumTreeNode> nodes) => [
    for (final node in nodes)
      node.copyWith(
        icon:
            node.icon != null &&
                _expandedIds.contains(node.id) &&
                (node.expandable || node.children.isNotEmpty)
            ? const Icon(PhosphorIconsRegular.folderOpen)
            : node.icon,
        children: _withOpenIcons(node.children),
      ),
  ];

  @override
  Widget build(BuildContext context) => StratumTreeView(
    nodes: _withOpenIcons(widget.nodes),
    expandedIds: _expandedIds,
    selectedId: _selectedId,
    showGuideLines: widget.showGuideLines,
    showExpandButton: widget.showExpandButton,
    rowTapAction: widget.rowTapAction,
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
  Set<String> open = const {},
  bool icons = false,
  bool captions = false,
}) {
  Icon? iconOf(String id) => icons
      ? Icon(
          open.contains(id)
              ? PhosphorIconsRegular.folderOpen
              : PhosphorIconsRegular.folder,
        )
      : null;
  return [
    StratumTreeNode(
      id: 'documents',
      label: _documents.of(context),
      icon: iconOf('documents'),
      trailingCaption: captions ? '12' : null,
      children: [
        StratumTreeNode(
          id: 'invoices',
          label: _invoices.of(context),
          icon: iconOf('invoices'),
          bottomCaption: captions ? '2.4 MB' : null,
        ),
      ],
    ),
    StratumTreeNode(
      id: 'pictures',
      label: _pictures.of(context),
      icon: iconOf('pictures'),
      trailingCaption: captions ? '348' : null,
    ),
    StratumTreeNode(
      id: 'music',
      label: _music.of(context),
      icon: iconOf('music'),
    ),
  ];
}

/// Figma's node id of the three-item tree at each size.
const _treeNodeIds = {
  WidgetSize.large: '56714:40378',
  WidgetSize.medium: '56714:47212',
  WidgetSize.small: '56714:55380',
};

/// The rows Figma draws: one per held state and selection, at each size.
const _rowVariants = [
  _RowVariant(
    disabled: false,
    selected: false,
    nodeIds: {
      WidgetSize.large: '55803:88970',
      WidgetSize.medium: '55803:89048',
      WidgetSize.small: '55803:89126',
    },
  ),
  _RowVariant(
    disabled: false,
    selected: true,
    nodeIds: {
      WidgetSize.large: '55803:89678',
      WidgetSize.medium: '55803:89758',
      WidgetSize.small: '55803:89838',
    },
  ),
  _RowVariant(
    disabled: true,
    selected: false,
    nodeIds: {
      WidgetSize.large: '55803:89204',
      WidgetSize.medium: '55803:89282',
      WidgetSize.small: '55803:89360',
    },
  ),
  _RowVariant(
    disabled: true,
    selected: true,
    nodeIds: {
      WidgetSize.large: '40001560:318654',
      WidgetSize.medium: '40001560:318666',
      WidgetSize.small: '40001560:318678',
    },
  ),
];

final class _RowVariant {
  const _RowVariant({
    required this.disabled,
    required this.selected,
    required this.nodeIds,
  });

  final bool disabled;
  final bool selected;
  final Map<WidgetSize, String> nodeIds;

  String captionOf(WidgetSize size) =>
      '🚦 state=${disabled ? 'DISABLED' : 'NORMAL'}, '
      '✅ selected=${selected ? 'True' : 'False'}, '
      '📐 size=${size.name.toUpperCase()} · ${nodeIds[size]}';
}

/// A closed folder as Figma draws it in the tree and row variants.
StratumTreeNode _variantNode(
  BuildContext context,
  String id, {
  bool disabled = false,
}) => StratumTreeNode(
  id: id,
  label: _treeItem.of(context),
  icon: const Icon(PhosphorIconsLight.folder),
  expandable: true,
  disabled: disabled,
);

/// A tree as wide as its Figma frame and tall enough to show every one of
/// [nodes], none of which has a caption.
///
/// A row grows above the Figma height with the text scale and the platform's
/// tap height.
Widget _variantTree({
  required WidgetSize size,
  required List<StratumTreeNode> nodes,
  String? selectedId,
}) => Builder(
  builder: (context) {
    final metrics = StratumTreeViewMetrics.of(size);
    final rowExtent = TreeViewRow.extentOf(
      context,
      step: size,
      metrics: metrics,
      height: metrics.rowHeight,
      hasBottomCaption: false,
    );
    return ContainerLayout(
      style: WidgetStyle(
        width: 280,
        height:
            nodes.length *
            math.max(rowExtent, TapTargetSize.currentMinimum.height),
      ),
      child: StratumTreeView(size: size, nodes: nodes, selectedId: selectedId),
    );
  },
);

/// A tree in the bounded box its own scroll view needs.
Widget _boxed(Widget tree) => fixedBox(width: 280, height: 200, child: tree);

/// Each held Figma variant of the tree and its row, then the expand button,
/// guide lines, captions, loading, and expandable values with Documents open
/// and Pictures selected.
Widget _variantsGrid() => Builder(
  builder: (context) {
    const open = {'documents'};
    StratumTreeView tree({
      StratumTreeExpandButtonMode showExpandButton =
          StratumTreeExpandButtonMode.onHover,
      bool guideLines = false,
      bool captions = false,
      List<StratumTreeNode>? nodes,
    }) => StratumTreeView(
      nodes:
          nodes ??
          _folders(context, open: open, icons: true, captions: captions),
      expandedIds: open,
      selectedId: 'pictures',
      showGuideLines: guideLines,
      showExpandButton: showExpandButton,
    );
    return VariantsGrid(
      sections: [
        VariantSection(
          title: 'Tree',
          cells: [
            for (final MapEntry(key: size, value: nodeId)
                in _treeNodeIds.entries)
              VariantCell(
                caption:
                    '📐 size=${size.name.toUpperCase()}, 🔢 items=3 · $nodeId',
                child: _variantTree(
                  size: size,
                  nodes: [
                    for (var item = 1; item <= 3; item++)
                      _variantNode(context, 'item-$item'),
                  ],
                ),
              ),
          ],
        ),
        VariantSection(
          title: 'Row',
          cells: [
            for (final row in _rowVariants)
              for (final size in row.nodeIds.keys)
                VariantCell(
                  caption: row.captionOf(size),
                  child: _variantTree(
                    size: size,
                    nodes: [
                      _variantNode(context, 'item', disabled: row.disabled),
                    ],
                    selectedId: row.selected ? 'item' : null,
                  ),
                ),
          ],
        ),
        VariantSection(
          title: 'expand button',
          cells: [
            VariantCell(caption: 'on hover', child: _boxed(tree())),
            VariantCell(
              caption: 'always',
              child: _boxed(
                tree(showExpandButton: StratumTreeExpandButtonMode.always),
              ),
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
        nodes: _folders(context, open: open, icons: true),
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
      th: 'ไอคอนโฟลเดอร์เปิด และแถวลูกอยู่ใต้แถวนี้',
      en: 'An open folder icon, and the children sit below',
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

final $Example = _Story(
  scenarios: [ExampleGalleryScenario(examples: treeViewExamples)],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
