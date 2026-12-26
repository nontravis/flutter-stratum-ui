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

class _TreeRowSlideState extends State<TreeRowSlide>
    with TickerProviderStateMixin {
  final _heights = _ShownHeights();

  @override
  void dispose() {
    for (final slide in _heights.slides.values) {
      slide.clock.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _heights
      ..tree = widget.tree
      ..extentOf = widget.extentOf
      ..forget();
    return _HeightsLayout(
      heights: _heights,
      child: TreeSliver<String>(
        tree: widget.tree,
        controller: widget.controller,
        addSemanticIndexes: false,
        toggleAnimationStyle: widget.animationStyle,
        onNodeToggle: _onToggle,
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

  void _onToggle(TreeSliverNode<Object?> node) {
    _heights.forget();
    if (widget.animationStyle.duration != Duration.zero) _startSlide(node);
  }

  /// Slides [node] to its new state, from where it stands.
  ///
  /// Runs a clock in step with the sliver's own, which names no folder: both
  /// take the same calls at the same toggles, so they tick and end together.
  void _startSlide(TreeSliverNode<Object?> node) {
    final slide = (_heights.slides[node] ??= _Slide(_newClock(node)))
      ..curve = widget.animationStyle.curve ?? TreeSliver.defaultAnimationCurve;
    if (node.isExpanded) {
      slide.clock.forward();
    } else {
      slide.clock.reverse();
    }
  }

  AnimationController _newClock(TreeSliverNode<Object?> node) {
    final clock = AnimationController(
      vsync: this,
      value: node.isExpanded ? 0 : 1,
      duration:
          widget.animationStyle.duration ?? TreeSliver.defaultAnimationDuration,
    );
    return clock..addStatusListener((status) {
      if (status.isAnimating) return;
      _heights.slides.remove(node);
      clock.dispose();
    });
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
    heights.measure();
    // The sliver would move the rows by its own slides once more. The map is
    // the sliver's own, so a change marks nothing dirty.
    (child! as RenderTreeSliver).activeAnimations.clear();
    super.performLayout();
    final laidOut = child!.geometry!;
    if (laidOut.scrollOffsetCorrection != null) return;
    // The sliver guesses the end from the average row it laid out, which is
    // wrong for rows of more than one height, hidden ones among them.
    geometry = laidOut.copyWith(
      scrollExtent: heights.extent,
      maxPaintExtent: heights.extent,
    );
  }
}

/// How tall the part of each row is that shows.
class _ShownHeights {
  late List<TreeSliverNode<String>> tree;
  late double Function(TreeSliverNode<Object?> node) extentOf;

  /// The slide of each folder that opens or closes.
  final slides = <TreeSliverNode<Object?>, _Slide>{};

  final _heights = <TreeSliverNode<Object?>, double>{};

  /// The height in px of all rows together.
  double extent = 0;

  /// Whether the heights hold until [forget], so a scroll measures nothing.
  bool _isKept = false;

  double of(TreeSliverNode<Object?> node) => _heights[node] ?? extentOf(node);

  /// Measures again at the next layout, for a change of the rows or of their
  /// heights.
  void forget() => _isKept = false;

  void measure() {
    if (_isKept) return;
    _heights.clear();
    final rows = <TreeSliverNode<Object?>>[];
    _measureRows(tree, rows);
    extent = _heightOf(rows);
    _isKept = slides.isEmpty;
  }

  double _heightOf(List<TreeSliverNode<Object?>> rows) =>
      rows.fold(0, (total, row) => total + of(row));

  /// Adds the rows of [level], and of each open or sliding folder in it, to
  /// [rows]. A folder part way out hides the rest of its height from the first
  /// row below it on.
  void _measureRows(
    List<TreeSliverNode<Object?>> level,
    List<TreeSliverNode<Object?>> rows,
  ) {
    for (final node in level) {
      rows.add(node);
      _heights[node] = extentOf(node);
      final slide = slides[node];
      if (slide == null && !node.isExpanded) continue;
      final first = rows.length;
      _measureRows(node.children, rows);
      if (slide == null) continue;
      final below = rows.sublist(first);
      var hidden = (1 - slide.shown) * _heightOf(below);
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
  new(this.clock);

  /// Runs from shut, 0, to open, 1.
  final AnimationController clock;
  late Curve curve;

  /// The part of the folder's rows that shows; past 0 or 1 on a curve that
  /// overshoots.
  double get shown => curve.transform(clock.value);
}
