import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Draws the rows of [tree] in a [TreeSliver] and slides them out from under
/// their folder as it opens, and back under it as it closes.
///
/// Each row is as tall as the part of it that shows, wherever the row is, so a
/// slide moves every row below it, and a hidden row takes no pointer. A new
/// [controller] needs a new [key]. Library-internal: the barrel never exports
/// it.
///
/// WORKAROUND: the SDK's tree sliver slides rows by the direct children of the
/// folder only, up to the end of its cached window, asserts or draws no rows
/// when the folder is outside that window, and gives a hidden row the pointer,
/// so it never sees a slide here; remove when the Flutter version this package
/// requires slides every row below a folder, wherever the folder is.
class TreeRowSlide extends StatefulWidget {
  const new({
    super.key,
    required this.tree,
    required this.controller,
    required this.animationStyle,
    required this.extentOf,
    required this.rowBuilder,
  });

  final List<TreeSliverNode<String>> tree;
  final TreeSliverController controller;

  /// The slide of a folder; a zero duration opens and closes it at once.
  final AnimationStyle animationStyle;

  /// The height in px of the whole row of a node.
  final double Function(TreeSliverNode<Object?> node) extentOf;
  final TreeSliverNodeBuilder rowBuilder;

  @override
  State<TreeRowSlide> createState() => _TreeRowSlideState();
}

class _TreeRowSlideState extends State<TreeRowSlide> {
  final _heights = _ShownHeights();

  @override
  Widget build(BuildContext context) {
    _heights
      ..tree = widget.tree
      ..extentOf = widget.extentOf;
    return _HeightsLayout(
      heights: _heights,
      child: TreeSliver<String>(
        tree: widget.tree,
        controller: widget.controller,
        addSemanticIndexes: false,
        toggleAnimationStyle: widget.animationStyle,
        onNodeToggle: widget.animationStyle.duration == Duration.zero
            ? null
            : _heights.startSlide,
        indentation: TreeSliverIndentationType.none,
        treeRowExtentBuilder: (node, _) => _heights.of(node),
        treeNodeBuilder: (context, node, style) => ConstraintsTransformBox(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.hardEdge,
          constraintsTransform: (shown) {
            final extent = widget.extentOf(node);
            return shown.copyWith(minHeight: extent, maxHeight: extent);
          },
          child: widget.rowBuilder(context, node, style),
        ),
      ),
    );
  }
}

/// Measures the rows before the sliver below it lays them out.
class _HeightsLayout extends SingleChildRenderObjectWidget {
  const new({required this.heights, required Widget super.child});

  final _ShownHeights heights;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightsLayout(heights);
}

class _RenderHeightsLayout extends RenderProxySliver {
  new(this.heights);

  final _ShownHeights heights;

  @override
  void performLayout() {
    final records = (child! as RenderTreeSliver).activeAnimations;
    heights.measure(records);
    // Hidden while the sliver lays out, which would move the rows by them once
    // more. The map is the sliver's own, so a change marks nothing dirty.
    final kept = {...records};
    records.clear();
    super.performLayout();
    records.addAll(kept);
  }
}

/// How tall the part of each row is that shows.
class _ShownHeights {
  late List<TreeSliverNode<String>> tree;
  late double Function(TreeSliverNode<Object?> node) extentOf;

  /// The sliding folders, in the order the sliver keeps its records: a folder
  /// turned back in the middle keeps its place.
  final _slides = <TreeSliverNode<Object?>, _Slide>{};

  /// The rows a sliding folder can cut, empty while none slides.
  final _heights = <TreeSliverNode<Object?>, double>{};

  double of(TreeSliverNode<Object?> node) => _heights[node] ?? extentOf(node);

  void startSlide(TreeSliverNode<Object?> node) =>
      (_slides[node] ??= _Slide()).awaitsKey = true;

  void measure(Map<UniqueKey, TreeSliverNodesAnimation> records) {
    _matchSlides(records);
    _heights.clear();
    if (_slides.isNotEmpty) _measureRows(tree, [], records);
  }

  /// Gives each started slide its record, and drops each ended one.
  ///
  /// A record names its folder by an index that is behind by the rows another
  /// folder's end took out in the same frame, so the order tells instead.
  void _matchSlides(Map<UniqueKey, TreeSliverNodesAnimation> records) {
    final known = {for (final slide in _slides.values) slide.key};
    final newKeys = records.keys.where((key) => !known.contains(key)).iterator;
    for (final slide in _slides.values) {
      if (!slide.awaitsKey || !newKeys.moveNext()) continue;
      slide
        ..key = newKeys.current
        ..awaitsKey = false;
    }
    _slides.removeWhere(
      (_, slide) => !slide.awaitsKey && !records.containsKey(slide.key),
    );
  }

  /// Adds the rows of [level], and of each open or sliding folder in it, to
  /// [rows]. A folder part way out hides the rest of its height from the first
  /// row below it on.
  void _measureRows(
    List<TreeSliverNode<Object?>> level,
    List<TreeSliverNode<Object?>> rows,
    Map<UniqueKey, TreeSliverNodesAnimation> records,
  ) {
    for (final node in level) {
      rows.add(node);
      _heights[node] = extentOf(node);
      final slide = _slides[node];
      if (slide == null && !node.isExpanded) continue;
      final first = rows.length;
      _measureRows(node.children, rows, records);
      final record = records[slide?.key];
      if (record == null) continue;
      final below = rows.sublist(first);
      var hidden =
          (1 - record.value) * below.fold(0.0, (total, row) => total + of(row));
      for (final row in below) {
        if (hidden <= 0) break;
        final cut = math.min(hidden, of(row));
        _heights[row] = of(row) - cut;
        hidden -= cut;
      }
    }
  }
}

/// One folder's slide.
class _Slide {
  /// The sliver's key for the record of this slide, null until its first tick.
  UniqueKey? key;

  /// Whether the folder was toggled since [key] was read, which gives the slide
  /// a new key at its next tick.
  bool awaitsKey = true;
}
