import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_tree_node.freezed.dart';

/// One node of a tree view, keyed by its stable [id], which is unique in
/// its tree.
@valueModel
abstract class StratumTreeNode with _$StratumTreeNode {
  /// Creates a node that shows [label] and holds [children].
  ///
  /// [trailingCaption] draws at the end of the row and [bottomCaption] under
  /// the label; null draws none, and an empty one is a mistake. [icon] draws
  /// before the label, sized and colored by the tree; a [disabled] node dims.
  ///
  /// An [expandable] node shows its chevron before it has [children], so the
  /// app can fetch them when the user opens it; a [loading] node draws a
  /// spinner at the end of its row and reads the loading label.
  @Assert('id.length > 0', 'StratumTreeNode.id must not be empty')
  @Assert('label.length > 0', 'StratumTreeNode.label must not be empty')
  @Assert(
    'trailingCaption == null || trailingCaption.length > 0',
    'StratumTreeNode.trailingCaption must not be empty',
  )
  @Assert(
    'bottomCaption == null || bottomCaption.length > 0',
    'StratumTreeNode.bottomCaption must not be empty',
  )
  const factory({
    required String id,
    required String label,
    String? trailingCaption,
    String? bottomCaption,
    Widget? icon,
    @Default(false) bool disabled,
    @Default(false) bool expandable,
    @Default(false) bool loading,
    @Default(<StratumTreeNode>[]) List<StratumTreeNode> children,
  }) = _StratumTreeNode;
}
