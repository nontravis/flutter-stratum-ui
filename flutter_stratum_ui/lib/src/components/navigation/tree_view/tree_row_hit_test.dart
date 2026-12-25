import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives a point to the first row of a [TreeSliver] that covers it.
///
/// That is the row painted there while a folder slides. While nested folders
/// slide at once, the SDK paints the rows after the inner folder over the rows
/// above; the earlier row still takes the point there, on purpose.
///
/// [child] must be a [TreeSliver] with no indentation. Library-internal: the
/// barrel never exports it.
///
/// WORKAROUND: the SDK's tree sliver clips a sliding row under its folder in
/// paint only and hit-tests the last row first, so a hidden row takes the
/// pointer; remove when the Flutter version this package requires hit-tests a
/// tree sliver as it paints it.
class TreeRowHitTest extends SingleChildRenderObjectWidget {
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTreeRowHitTest();
}

class _RenderTreeRowHitTest extends RenderProxySliver {
  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    final rows = child! as RenderTreeSliver;
    for (var row = rows.firstChild; row != null; row = rows.childAfter(row)) {
      final box = row;
      // A laid out row always has a scroll offset.
      final top = rows.childScrollOffset(box)! - constraints.scrollOffset;
      if (mainAxisPosition < top || mainAxisPosition >= top + box.size.height) {
        continue;
      }
      // A miss inside this row ends the search: a later row is clipped here.
      return BoxHitTestResult.wrap(result).addWithOutOfBandPosition(
        paintOffset: Offset(0, top),
        hitTest: (boxResult) => box.hitTest(
          boxResult,
          position: Offset(crossAxisPosition, mainAxisPosition - top),
        ),
      );
    }
    return false;
  }
}
