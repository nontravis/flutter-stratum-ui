import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Marks what a field's scrollbar scrolls, for the [FieldBarLayer] above it.
///
/// Internal: no barrel exports this file.
class FieldBarContent extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MetaData(
    metaData: FieldBarContent,
    behavior: HitTestBehavior.translucent,
    child: child,
  );
}

/// Lets a pointer on the [FieldBarContent] below also reach what is stacked
/// behind this layer, and stops a pointer on the scrollbar around it.
///
/// So one layer of selection gestures behind it takes every press on a field
/// but those on its bar. The content still gets each pointer first.
///
/// Internal: no barrel exports this file.
class FieldBarLayer extends SingleChildRenderObjectWidget {
  const new({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFieldBarLayer();
}

class _RenderFieldBarLayer extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final before = result.path.length;
    final isHit = super.hitTest(result, position: position);
    return isHit && !result.path.skip(before).any(_isContent);
  }

  static bool _isContent(HitTestEntry entry) {
    final target = entry.target;
    return target is RenderMetaData && target.metaData == FieldBarContent;
  }
}
