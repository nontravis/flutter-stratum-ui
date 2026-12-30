import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:meta/meta.dart';

/// A render object whose `semanticBounds` reach past its box.
///
/// Internal: no barrel exports this file.
@internal
abstract interface class ReachesPastBox implements RenderObject;

/// A node of its own around a part with a control smaller than its target,
/// described by [properties]. A screen reader that explores by touch drops
/// each point outside a parent's node, so this one reaches as far as each
/// [RenderTapTargetPadding] or other [ReachesPastBox] below it does. Nothing
/// drawn, laid out, or pressed changes.
///
/// It does not look at clips, which cut what is drawn and not what it reaches.
///
/// Internal: no barrel exports this file.
@internal
class TapTargetRoom extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    this.properties = const SemanticsProperties(),
    this.explicitChildNodes = false,
    required super.child,
  });

  final SemanticsProperties properties;

  /// Whether each part below keeps a node of its own, as in [Semantics].
  final bool explicitChildNodes;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTapTargetRoom(
    properties: properties,
    explicitChildNodes: explicitChildNodes,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as RenderSemanticsAnnotations)
        ..properties = properties
        ..explicitChildNodes = explicitChildNodes
        ..textDirection = Directionality.of(context);
}

class _RenderTapTargetRoom extends RenderSemanticsAnnotations {
  new({
    required super.properties,
    required super.explicitChildNodes,
    required super.textDirection,
  }) : super(container: true);

  @override
  Rect get semanticBounds {
    var bounds = super.semanticBounds;
    void find(RenderObject node) {
      if (node is ReachesPastBox || node is RenderTapTargetPadding) {
        bounds = bounds.expandToInclude(
          MatrixUtils.transformRect(
            node.getTransformTo(this),
            node.semanticBounds,
          ),
        );
      }
      // Not a part that is read nowhere, such as a page that is not shown.
      node.visitChildrenForSemantics(find);
    }

    visitChildrenForSemantics(find);
    return bounds;
  }
}
