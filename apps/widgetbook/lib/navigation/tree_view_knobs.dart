import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_row_tap_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_view_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumTreeView` constructor param, the `argsType` of its
/// stories.
///
/// `onSelected` and `onExpandChanged` have no field: the story always passes
/// callbacks that report them.
class TreeViewKnobs {
  const TreeViewKnobs({
    required this.nodes,
    required this.expandedIds,
    required this.selectedId,
    this.showGuideLines = false,
    this.showExpandButton = StratumTreeExpandButtonMode.onHover,
    this.rowTapAction = StratumTreeRowTapAction.select,
    this.loadingLabel,
    required this.levelLabel,
    required this.positionLabel,
    this.expandedLabel,
    this.collapsedLabel,
    this.size,
    required this.customWidth,
    required this.customHeight,
    required this.metrics,
    this.showIcon = false,
    this.showDisabled = false,
    this.expandable = false,
    this.loading = false,
  });

  final RequiredPreset<List<StratumTreeNode>> nodes;
  final RequiredPreset<Set<String>> expandedIds;
  final Preset<String> selectedId;
  final bool showGuideLines;
  final StratumTreeExpandButtonMode showExpandButton;
  final StratumTreeRowTapAction rowTapAction;

  /// What a screen reader adds for a loading row; empty reads the built-in
  /// label.
  final String? loadingLabel;

  /// What a screen reader reads for a row's level; `None` reads the built-in
  /// text.
  final Preset<String Function(int level)> levelLabel;

  /// What a screen reader reads for a row's place among its siblings; `None`
  /// reads the built-in text.
  final Preset<String Function(int position, int count)> positionLabel;

  /// What a screen reader reads for an open row; empty reads the built-in
  /// text.
  final String? expandedLabel;

  /// What a screen reader reads for a closed row; empty reads the built-in
  /// text.
  final String? collapsedLabel;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final Preset<StratumTreeViewMetrics> metrics;

  /// Whether every node carries an icon before its label.
  final bool showIcon;

  /// Whether the first top-level node is disabled.
  final bool showDisabled;

  /// Whether every node with no children is expandable, so it shows its
  /// chevron before its children load.
  final bool expandable;

  /// Whether the second top-level node is loading: it draws a spinner at the
  /// end of its row.
  final bool loading;
}

/// The `customHeight` presets of the tree: `None`, then 32, 44, 56 px.
final treeViewCustomHeightPresets = customSizePresets(const [32.0, 44.0, 56.0]);

/// The `customWidth` presets of the tree: `None`, then 200, 280, 360 px.
final treeViewCustomWidthPresets = customSizePresets(const [
  200.0,
  280.0,
  360.0,
]);

/// `None`, which leaves the tree on its Figma step, then the small step, and a
/// medium step whose levels sit 48 px apart.
final treeViewMetricsPresets = <Preset<StratumTreeViewMetrics>>[
  const Preset.none(),
  Preset(
    'Small step',
    (context) => StratumTreeViewMetrics.of(WidgetSize.small),
  ),
  Preset(
    'Wide levels',
    (context) =>
        StratumTreeViewMetrics.of(WidgetSize.medium)
            .copyWith(levelSpaceStep: 48),
  ),
];
