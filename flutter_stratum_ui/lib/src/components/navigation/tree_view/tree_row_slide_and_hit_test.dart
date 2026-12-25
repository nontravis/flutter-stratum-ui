import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Slides the rows of a [TreeSliver] and gives them the pointer where the user
/// sees them.
///
/// A folder slides by every row shown below it. It opens or closes at once
/// instead when its slide starts with its row past the sliver's cached window,
/// and from the moment its row is above that window. A point goes to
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
  new(this.tree, this._controller);

  List<TreeSliverNode<String>> tree;

  TreeSliverController _controller;
  set controller(TreeSliverController value) {
    if (identical(value, _controller)) return;
    _controller = value;
    // A new controller comes with a new sliver and new nodes.
    _slides.clear();
  }

  /// The last slide of each folder that has slid. A folder keeps one entry, so
  /// an ended slide stays until the folder slides again.
  final _slides = <TreeSliverNode<String>, _FolderSlide>{};

  @override
  void performLayout() {
    _sizeSlides(child! as RenderTreeSliver);
    super.performLayout();
  }

  /// Rewrites the record of each sliding folder, before the sliver reads it,
  /// to move every row shown below the folder, and drops the record of a
  /// folder that no longer shows or moves at once. A dropped slide stays
  /// dropped until it ends.
  ///
  /// The sliver cuts the distance it sizes at the end of that window, so the
  /// record spans the first row below the folder, which it never cuts, and the
  /// record's value carries the whole move. The map is the sliver's own;
  /// writing an entry marks nothing dirty, and each tick of a slide lays out
  /// again.
  void _sizeSlides(RenderTreeSliver rows) {
    final records = rows.activeAnimations;
    if (records.isEmpty) return;
    final known = {for (final slide in _slides.values) slide.key};
    // A record not seen before names its folder by index, which is true on its
    // first tick only: the slide is held by its folder from then on.
    final newKeyAt = {
      for (final MapEntry(:key, :value) in records.entries)
        if (!known.contains(key)) value.fromIndex - 1: key,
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
        // A closing folder is no longer open, but the sliver holds its rows
        // till its slide ends.
        if (!node.isExpanded && !_controller.isActive(node.children.first)) {
          continue;
        }
        final newKey = newKeyAt[at];
        if (newKey != null) _slides[node] = _FolderSlide(newKey);
        final start = position;
        walk(node.children);
        final slide = _slides[node];
        final record = slide == null ? null : records[slide.key];
        if (slide == null || record == null) continue;
        // Past the window at its start, the sliver sizes no distance for it.
        slide.slides ??= top < windowEnd;
        // Above the window, the sliver draws no rows.
        if (!slide.slides! || top < windowStart) continue;
        final rowExtent = extentOf(at + 1);
        // Rows with no height have nothing to slide, and no share to divide.
        if (rowExtent == 0) continue;
        sliding.add(slide.key);
        final shown = position - start;
        records[slide.key] = slide.resize(
          record,
          row: at + 1,
          rowExtent: rowExtent,
          shown: shown,
        );
        position -= (1 - slide.value) * shown;
      }
    }

    walk(tree);
    for (final slide in _slides.values) {
      if (!sliding.contains(slide.key) && records.containsKey(slide.key)) {
        slide.slides = false;
      }
    }
    records.removeWhere((key, _) => !sliding.contains(key));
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

/// One folder's slide.
///
/// The sliver keeps the distance it first computes for a record, so a change
/// of what shows below the folder, such as a folder sliding inside it, goes
/// into the record's value instead.
class _FolderSlide {
  new(this.key);

  /// The sliver's key for this slide.
  final UniqueKey key;

  /// Whether the folder slides or moves at once, null until chosen.
  bool? slides;

  /// The height of the first row below the folder, which the sliver slides by.
  double? _distance;

  /// How far out the folder is, as the sliver last wrote it.
  double value = 0;
  TreeSliverNodesAnimation? _written;

  /// The record over the one row [row], [rowExtent] high, that hides [shown] by
  /// the part of the folder still in; a [record] written by this object keeps
  /// the value it came from.
  TreeSliverNodesAnimation resize(
    TreeSliverNodesAnimation record, {
    required int row,
    required double rowExtent,
    required double shown,
  }) {
    if (record != _written) value = record.value;
    final distance = _distance ??= rowExtent;
    return _written = (
      fromIndex: row,
      toIndex: row,
      value: 1 - (1 - value) * shown / distance,
    );
  }
}
