import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Slides the rows of a [TreeSliver] and gives them the pointer where the user
/// sees them.
///
/// A folder slides by every row shown below it. A point goes to the first row
/// that covers it, which is the row painted there. While nested folders slide
/// at once, the SDK paints the rows after the inner folder over the rows above;
/// the earlier row still takes the point there, on purpose.
///
/// [child] must be a [TreeSliver] of [tree] with no indentation.
/// Library-internal: the barrel never exports it.
///
/// WORKAROUND: the SDK's tree sliver sizes a folder's slide by its direct
/// children only, so the rows below its open folders jump at one end of it;
/// remove when the Flutter version this package requires sizes a slide by
/// every shown row.
///
/// WORKAROUND: the SDK's tree sliver keeps the record of a slide whose folder
/// a parent has closed over, and its paint then fails on a null; remove when
/// the Flutter version this package requires drops that record.
///
/// WORKAROUND: the SDK's tree sliver clips a sliding row under its folder in
/// paint only and hit-tests the last row first, so a hidden row takes the
/// pointer; remove when the Flutter version this package requires hit-tests a
/// tree sliver as it paints it.
class TreeRowSlideAndHitTest extends SingleChildRenderObjectWidget {
  const new({super.key, required this.tree, required Widget super.child});

  /// The very nodes the [TreeSliver] shows, which hold what is open.
  final List<TreeSliverNode<String>> tree;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTreeRowSlideAndHitTest(tree);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTreeRowSlideAndHitTest).tree = tree;
  }
}

class _RenderTreeRowSlideAndHitTest extends RenderProxySliver {
  new(this.tree);

  List<TreeSliverNode<String>> tree;

  /// The running slides, by the sliver's own key.
  final _slides = <UniqueKey, _FolderSlide>{};

  @override
  void performLayout() {
    _sizeSlides(child! as RenderTreeSliver);
    super.performLayout();
  }

  /// Rewrites the record of each sliding folder, before the sliver reads it,
  /// to cover every row shown below the folder, and drops the record of a
  /// folder that no longer shows.
  ///
  /// The map is the sliver's own; writing an entry marks nothing dirty, and
  /// each tick of a slide lays out again.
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
    var index = 0;
    final onShow = <UniqueKey>{};

    _RowRun measure(List<TreeSliverNode<String>> level) {
      final run = _RowRun();
      for (final node in level) {
        final at = index++;
        final extent = rows.itemExtentBuilder(at, dimensions)!;
        run.add(extent: extent, shown: extent);
        if (node.children.isEmpty) continue;
        final key = keyOfFolder[node] ?? newKeyAt[at];
        // A closing folder is no longer open, but its rows stay till it ends.
        // Its first tick records it before any layout.
        if (key == null && !node.isExpanded) continue;
        final below = measure(node.children);
        if (key == null) {
          run.add(extent: below.extent, shown: below.shown);
          continue;
        }
        onShow.add(key);
        final slide = _slides[key] ??= _FolderSlide(node, below.extent);
        records[key] = slide.resize(
          records[key]!,
          fromIndex: at + 1,
          toIndex: index - 1,
          shown: below.shown,
        );
        run.add(extent: below.extent, shown: slide.value * below.shown);
      }
      return run;
    }

    measure(tree);
    records.removeWhere((key, _) => !onShow.contains(key));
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

/// The height of a run of rows: [extent] in full, [shown] as far as the
/// folders sliding inside the run have let it out.
class _RowRun {
  double extent = 0;
  double shown = 0;

  void add({required double extent, required double shown}) {
    this.extent += extent;
    this.shown += shown;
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

  /// The height of the rows below the folder when its slide was first seen;
  /// the sliver slides by no more than this.
  final double distance;

  /// How far out the folder is, as the sliver last wrote it.
  double value = 0;
  TreeSliverNodesAnimation? _written;

  /// The record that hides [shown] by the part of the folder still in; a
  /// [record] written by this object keeps the value it came from.
  TreeSliverNodesAnimation resize(
    TreeSliverNodesAnimation record, {
    required int fromIndex,
    required int toIndex,
    required double shown,
  }) {
    if (record != _written) value = record.value;
    return _written = (
      fromIndex: fromIndex,
      toIndex: toIndex,
      value: 1 - (1 - value) * shown / distance,
    );
  }
}
