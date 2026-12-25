import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Slides the rows of a [TreeSliver] and gives them the pointer where the user
/// sees them.
///
/// A folder slides by every row shown below it, unless its own row is outside
/// the sliver's cached window: it then opens or closes at once. A point goes to
/// the first row that covers it, which is the row painted there. While nested
/// folders slide at once, the SDK paints the rows after the inner folder over
/// the rows above; the earlier row still takes the point there, on purpose.
///
/// [child] must be a [TreeSliver] of [tree] and [controller] with no
/// indentation. Library-internal: the barrel never exports it.
///
/// WORKAROUND: the SDK's tree sliver sizes a folder's slide by its direct
/// children only, and cuts that size at the end of the cached window, so rows
/// jump at one end of it; remove when the Flutter version this package requires
/// sizes a slide by every row shown below the folder, however far they reach.
///
/// WORKAROUND: the SDK's tree sliver keeps the record of a slide whose folder
/// a parent has closed over, and its paint then fails on a null; remove when
/// the Flutter version this package requires drops that record.
///
/// WORKAROUND: the SDK's tree sliver, while a folder outside its cached window
/// slides, takes the hidden height off once for each later row and sizes no
/// slide past the window, so it asserts, draws no rows, or fails on a null;
/// remove when the Flutter version this package requires draws its rows right
/// with such a folder.
///
/// WORKAROUND: the SDK's tree sliver clips a sliding row under its folder in
/// paint only and hit-tests the last row first, so a hidden row takes the
/// pointer; remove when the Flutter version this package requires hit-tests a
/// tree sliver as it paints it.
class TreeRowSlideAndHitTest extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.tree,
    required this.controller,
    required Widget super.child,
  });

  /// The very nodes the [TreeSliver] shows, which hold what is open.
  final List<TreeSliverNode<String>> tree;

  /// The controller of that [TreeSliver], which knows the rows it holds.
  final TreeSliverController controller;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTreeRowSlideAndHitTest(tree, controller);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTreeRowSlideAndHitTest)
      ..tree = tree
      ..controller = controller;
  }
}

class _RenderTreeRowSlideAndHitTest extends RenderProxySliver {
  new(this.tree, this.controller);

  List<TreeSliverNode<String>> tree;
  TreeSliverController controller;

  /// The running slides, by the sliver's own key.
  final _slides = <UniqueKey, _FolderSlide>{};

  @override
  void performLayout() {
    _sizeSlides(child! as RenderTreeSliver);
    super.performLayout();
  }

  /// Rewrites the record of each sliding folder, before the sliver reads it,
  /// to move every row shown below the folder, and drops the record of a
  /// folder that no longer shows or is outside the cached window.
  ///
  /// The sliver cuts the distance it sizes at the end of that window, so the
  /// record spans the first row below the folder, which it never cuts, and the
  /// record's value carries the whole move. The map is the sliver's own;
  /// writing an entry marks nothing dirty, and each tick of a slide lays out
  /// again.
  void _sizeSlides(RenderTreeSliver rows) {
    final records = rows.activeAnimations;
    _slides.removeWhere((key, _) => !records.containsKey(key));
    if (records.isEmpty) return;
    final keyOfFolder = {
      for (final MapEntry(:key, :value) in _slides.entries) value.folder: key,
    };
    // A new record names its folder by index, which is true on its first tick.
    final newKeyAt = {
      for (final MapEntry(:key, :value) in records.entries)
        if (!_slides.containsKey(key)) value.fromIndex - 1: key,
    };
    final dimensions = SliverLayoutDimensions(
      scrollOffset: constraints.scrollOffset,
      precedingScrollExtent: constraints.precedingScrollExtent,
      viewportMainAxisExtent: constraints.viewportMainAxisExtent,
      crossAxisExtent: constraints.crossAxisExtent,
    );
    final windowStart = constraints.scrollOffset + constraints.cacheOrigin;
    final windowEnd = windowStart + constraints.remainingCacheExtent;
    double extentOf(int index) => rows.itemExtentBuilder(index, dimensions)!;
    var index = 0;
    // Where the row at [index] sits. Inside a sliding folder, that folder's
    // own hidden height is not yet taken off, so a row never reads higher than
    // it is.
    var position = 0.0;
    final sliding = <UniqueKey>{};

    void walk(List<TreeSliverNode<String>> level) {
      for (final node in level) {
        final at = index++;
        final top = position;
        position += extentOf(at);
        if (node.children.isEmpty) continue;
        final key = keyOfFolder[node] ?? newKeyAt[at];
        // A closing folder is no longer open, but the sliver holds its rows
        // till its slide ends, with a record or with none.
        if (key == null &&
            !node.isExpanded &&
            !controller.isActive(node.children.first)) {
          continue;
        }
        final start = position;
        walk(node.children);
        if (key == null || top < windowStart || top >= windowEnd) continue;
        final distance = extentOf(at + 1);
        // Rows with no height have nothing to slide, and no share to divide.
        if (distance == 0) continue;
        sliding.add(key);
        final slide = _slides[key] ??= _FolderSlide(node, distance);
        final shown = position - start;
        records[key] = slide.resize(records[key]!, row: at + 1, shown: shown);
        position -= (1 - slide.value) * shown;
      }
    }

    walk(tree);
    records.removeWhere((key, _) => !sliding.contains(key));
    _slides.removeWhere((key, _) => !sliding.contains(key));
  }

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

/// One folder's running slide.
///
/// The sliver keeps the distance it first computes for a record, so a change
/// of what shows below the folder, such as a folder sliding inside it, goes
/// into the record's value instead.
class _FolderSlide {
  new(this.folder, this.distance);

  final TreeSliverNode<String> folder;

  /// The height of the first row below the folder, which the sliver slides by.
  final double distance;

  /// How far out the folder is, as the sliver last wrote it.
  double value = 0;
  TreeSliverNodesAnimation? _written;

  /// The record over the one row [row] that hides [shown] by the part of the
  /// folder still in; a [record] written by this object keeps the value it came
  /// from.
  TreeSliverNodesAnimation resize(
    TreeSliverNodesAnimation record, {
    required int row,
    required double shown,
  }) {
    if (record != _written) value = record.value;
    return _written = (
      fromIndex: row,
      toIndex: row,
      value: 1 - (1 - value) * shown / distance,
    );
  }
}
