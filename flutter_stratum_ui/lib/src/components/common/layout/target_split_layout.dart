import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ChildLayoutHelper,
        ChildLayouter,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        RenderProxyBox;
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lays [main] and [menu] side by side at one drawn height, the menu part
/// overlapping the main part by [seam], with [divider] and [overlay] over both.
///
/// Each part's tap target and semantics node grow to [minimumTarget] away from
/// the other part into room the parent leaves; short of room, the menu widens
/// by what the main part can give up past its own least width, or, with
/// [menuKeepsTarget], by all the main part has.
///
/// With [hitOnly] the layout keeps the drawn footprint and each part's target
/// grows past the box away from the other part, which the nearest
/// `HitOnlyRegion` reaches through the parts' own hit-only surfaces.
class TargetSplitLayout extends StatelessWidget {
  const new({
    super.key,
    required this.main,
    required this.menu,
    this.divider,
    this.overlay,
    required this.menuWidth,
    required this.seam,
    required this.minimumTarget,
    required this.textDirection,
    this.mainOnTop = false,
    this.menuKeepsTarget = false,
    this.drawnWidth,
    this.hitOnly = false,
  });

  /// The part on the start side; its drawn box sets the height of both.
  final Widget main;

  /// The part on the end side, laid out at [menuWidth].
  final Widget menu;

  /// A line at its own size on the seam, centered on the drawn height and
  /// painted above both parts; null lays none.
  final Widget? divider;

  /// A child laid over both drawn parts; null lays none.
  final Widget? overlay;

  /// The drawn width of the menu part while the parent leaves its target room
  /// to grow; with less room, the menu part widens up to [minimumTarget], as
  /// far as the main part stays at its own least width, or, with
  /// [menuKeepsTarget], as far as the parent's width reaches.
  final double menuWidth;

  /// The width by which the menu part overlaps the main part.
  final double seam;

  /// The smallest tap target of a part.
  final Size minimumTarget;

  /// Puts the main part on the start side.
  final TextDirection textDirection;

  /// Paints the main part over the menu part, so its focus ring shows whole.
  final bool mainOnTop;

  /// Lets the menu part reach [minimumTarget] before the main part keeps its
  /// own least width, so the main part narrows past it.
  final bool menuKeepsTarget;

  /// The drawn width of both parts together, kept to the parent's constraints
  /// and, where they leave room, to the menu part plus the main part's least
  /// width; the targets grow into the room the parent leaves past it. Null
  /// draws the main part as wide as its content or the parent's constraints
  /// ask.
  final double? drawnWidth;

  /// Whether the layout keeps the drawn footprint, leaving the room each
  /// target grows into to the parts' hit-only surfaces and a `HitOnlyRegion`
  /// above, while the semantics nodes grow past the box.
  final bool hitOnly;

  @override
  Widget build(BuildContext context) => _TargetSplit(
    menuWidth: menuWidth,
    seam: seam,
    minimumTarget: minimumTarget,
    textDirection: textDirection,
    mainOnTop: mainOnTop,
    menuKeepsTarget: menuKeepsTarget,
    drawnWidth: drawnWidth,
    hitOnly: hitOnly,
    children: [
      _TargetBounds(child: main),
      _TargetBounds(child: menu),
      divider ?? const SizedBox.shrink(),
      overlay ?? const SizedBox.shrink(),
    ],
  );
}

/// Gives [child] one semantics node, merging its own, over the tap target
/// the split layout settles for it; layout and paint stay as drawn.
class _TargetBounds extends SingleChildRenderObjectWidget {
  const new({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTargetBounds();
}

class _RenderTargetBounds extends RenderProxyBox {
  @override
  Rect get semanticBounds {
    if (parentData case final _SplitParentData data) {
      return data.target.shift(-data.offset);
    }
    return super.semanticBounds;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }
}

class _SplitParentData extends ContainerBoxParentData<RenderBox> {
  /// The part's tap target in the layout's coordinates.
  Rect target = Rect.zero;
}

/// The sizes one layout pass settles.
class _SplitPlan {
  const new({
    required this.size,
    required this.main,
    required this.mainConstraints,
    required this.menuWidth,
    required this.start,
  });

  final Size size;
  final Size main;

  /// The constraints the main part was last laid out with.
  final BoxConstraints mainConstraints;

  /// The drawn width of the menu part.
  final double menuWidth;

  /// The blank growth the drawn parts leave on their start side.
  final double start;
}

class _TargetSplit extends MultiChildRenderObjectWidget {
  const new({
    required this.menuWidth,
    required this.seam,
    required this.minimumTarget,
    required this.textDirection,
    required this.mainOnTop,
    required this.menuKeepsTarget,
    required this.drawnWidth,
    required this.hitOnly,
    required super.children,
  });

  final double menuWidth;
  final double seam;
  final Size minimumTarget;
  final TextDirection textDirection;
  final bool mainOnTop;
  final bool menuKeepsTarget;
  final double? drawnWidth;
  final bool hitOnly;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTargetSplit(
    menuWidth: menuWidth,
    seam: seam,
    minimumTarget: minimumTarget,
    textDirection: textDirection,
    mainOnTop: mainOnTop,
    menuKeepsTarget: menuKeepsTarget,
    drawnWidth: drawnWidth,
    hitOnly: hitOnly,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTargetSplit)
      ..menuWidth = menuWidth
      ..seam = seam
      ..minimumTarget = minimumTarget
      ..textDirection = textDirection
      ..mainOnTop = mainOnTop
      ..menuKeepsTarget = menuKeepsTarget
      ..drawnWidth = drawnWidth
      ..hitOnly = hitOnly;
  }
}

class _RenderTargetSplit extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _SplitParentData>
    implements HitOnlyReachOwner {
  new({
    required double menuWidth,
    required double seam,
    required Size minimumTarget,
    required TextDirection textDirection,
    required bool mainOnTop,
    required bool menuKeepsTarget,
    required double? drawnWidth,
    required bool hitOnly,
  }) : _menuWidth = menuWidth,
       _seam = seam,
       _minimumTarget = minimumTarget,
       _textDirection = textDirection,
       _mainOnTop = mainOnTop,
       _menuKeepsTarget = menuKeepsTarget,
       _drawnWidth = drawnWidth,
       _hitOnly = hitOnly;

  double _menuWidth;
  set menuWidth(double value) {
    if (_menuWidth == value) return;
    _menuWidth = value;
    markNeedsLayout();
  }

  double _seam;
  set seam(double value) {
    if (_seam == value) return;
    _seam = value;
    markNeedsLayout();
  }

  Size _minimumTarget;
  set minimumTarget(Size value) {
    if (_minimumTarget == value) return;
    _minimumTarget = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _mainOnTop;
  set mainOnTop(bool value) {
    if (_mainOnTop == value) return;
    _mainOnTop = value;
    markNeedsPaint();
  }

  bool _menuKeepsTarget;
  set menuKeepsTarget(bool value) {
    if (_menuKeepsTarget == value) return;
    _menuKeepsTarget = value;
    markNeedsLayout();
  }

  double? _drawnWidth;
  set drawnWidth(double? value) {
    if (_drawnWidth == value) return;
    _drawnWidth = value;
    markNeedsLayout();
  }

  bool _hitOnly;
  set hitOnly(bool value) {
    if (_hitOnly == value) return;
    _hitOnly = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SplitParentData) {
      child.parentData = _SplitParentData();
    }
  }

  RenderBox get _main => firstChild!;
  RenderBox get _menu => childAfter(_main)!;
  RenderBox get _divider => childAfter(_menu)!;
  RenderBox get _overlay => childAfter(_divider)!;

  /// The two parts, the one painted on top last.
  List<RenderBox> get _paintOrder =>
      _mainOnTop ? [_menu, _main] : [_main, _menu];

  _SplitParentData _dataOf(RenderBox child) =>
      child.parentData! as _SplitParentData;

  /// The width the menu part adds to the main part's drawn width.
  double get _joined => _menuWidth - _seam;

  /// How far a part drawn [width] wide falls short of the minimum target.
  double _targetGrowthOf(double width) =>
      math.max(0.0, _minimumTarget.width - width);

  /// The room the layout reserves for a part drawn [width] wide to grow into;
  /// none when hit-only, which grows past the box.
  double _growthOf(double width) => _hitOnly ? 0.0 : _targetGrowthOf(width);

  /// The least height the layout keeps; none when hit-only.
  double get _footHeight => _hitOnly ? 0.0 : _minimumTarget.height;

  /// The least width of the main part's room; none when hit-only.
  double get _footWidth => _hitOnly ? 0.0 : _minimumTarget.width;

  /// The width the main part is laid out at under [_drawnWidth], never below
  /// its own least width while the parent leaves room for it, and kept to the
  /// parent's constraints; null when no drawn width is set.
  double? _drawnMainWidth(BoxConstraints constraints) {
    final width = _drawnWidth;
    if (width == null) return null;
    final room = constraints.hasBoundedWidth
        ? math.max(0.0, constraints.maxWidth - _joined)
        : double.infinity;
    final drawn = math.max(
      constraints.constrainWidth(width) - _joined,
      _main.getMinIntrinsicWidth(double.infinity),
    );
    return math.min(drawn, room);
  }

  /// The parent's constraints, less the width the menu part adds; tight to
  /// the drawn main width when [_drawnWidth] is set.
  BoxConstraints _mainConstraints(BoxConstraints constraints) {
    final drawn = _drawnMainWidth(constraints);
    return BoxConstraints(
      minWidth: drawn ?? math.max(0.0, constraints.minWidth - _joined),
      maxWidth:
          drawn ??
          (constraints.hasBoundedWidth
              ? math.max(0.0, constraints.maxWidth - _joined)
              : double.infinity),
      minHeight: constraints.minHeight,
      maxHeight: constraints.maxHeight,
    );
  }

  _SplitPlan _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    var mainConstraints = _mainConstraints(constraints);
    var main = layoutChild(_main, mainConstraints);
    // The menu target grows into the room the parent leaves past the drawn
    // parts; what that room lacks widens the menu part and narrows the main,
    // below the main part's own least width, down to the seam it overlaps,
    // only when the menu keeps its target.
    final spare = constraints.hasBoundedWidth
        ? math.max(0.0, constraints.maxWidth - main.width - _joined)
        : double.infinity;
    final least = _menuKeepsTarget
        ? _seam
        : _main.getMinIntrinsicWidth(double.infinity);
    final widen = math.min(
      math.max(0.0, main.width - least),
      math.max(0.0, _growthOf(_menuWidth) - spare),
    );
    if (widen > 0) {
      mainConstraints = BoxConstraints.tightFor(width: main.width - widen)
          .copyWith(
            minHeight: constraints.minHeight,
            maxHeight: constraints.maxHeight,
          );
      main = layoutChild(_main, mainConstraints);
    }
    final menuWidth = _menuWidth + widen;
    final drawnWidth = main.width + menuWidth - _seam;
    final endGrowth = _growthOf(menuWidth);
    final size = constraints.constrain(
      Size(
        drawnWidth + _growthOf(main.width) + endGrowth,
        math.max(main.height, _footHeight),
      ),
    );
    // The menu target takes the room first, the main target what is left.
    final room = math.max(0.0, size.width - drawnWidth);
    return _SplitPlan(
      size: size,
      main: main,
      mainConstraints: mainConstraints,
      menuWidth: menuWidth,
      start: room - math.min(room, endGrowth),
    );
  }

  double _intrinsicWidth(double mainWidth) =>
      math.max(
        _drawnMainWidth(const BoxConstraints()) ?? mainWidth,
        _footWidth,
      ) +
      _joined +
      _growthOf(_menuWidth);

  /// The widest the main part draws in a layout [width] wide: the width left
  /// once the menu part and its target growth take theirs.
  double _mainWidthIn(double width) =>
      _drawnMainWidth(const BoxConstraints()) ??
      math.max(0.0, width - _joined - _growthOf(_menuWidth));

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth(_main.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth(_main.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(_main.getMinIntrinsicHeight(_mainWidthIn(width)), _footHeight);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(_main.getMaxIntrinsicHeight(_mainWidthIn(width)), _footHeight);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final plan = _plan(constraints, ChildLayoutHelper.dryLayoutChild);
    final distance = _main.getDryBaseline(plan.mainConstraints, baseline);
    return distance == null
        ? null
        : distance + (plan.size.height - plan.main.height) / 2;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _main.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance + _dataOf(_main).offset.dy;
  }

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild);
    size = plan.size;
    final drawnHeight = plan.main.height;
    final menuWidth = plan.menuWidth;
    final drawnWidth = plan.main.width + menuWidth - _seam;
    _menu.layout(
      BoxConstraints.tightFor(width: menuWidth, height: drawnHeight),
      parentUsesSize: true,
    );
    final ltr = _textDirection == TextDirection.ltr;
    final left = ltr ? plan.start : size.width - plan.start - drawnWidth;
    final y = (size.height - drawnHeight) / 2;
    final menuLeft = ltr ? left + plan.main.width - _seam : left;
    _place(
      _main,
      Offset(ltr ? left : left + menuWidth - _seam, y),
      growsLeft: ltr,
    );
    _place(_menu, Offset(menuLeft, y), growsLeft: !ltr);
    _divider.layout(
      BoxConstraints.loose(Size(menuWidth, drawnHeight)),
      parentUsesSize: true,
    );
    final divider = _divider.size;
    _dataOf(_divider).offset = Offset(
      ltr ? menuLeft : menuLeft + menuWidth - divider.width,
      y + (drawnHeight - divider.height) / 2,
    );
    _overlay.layout(
      BoxConstraints.tightFor(width: drawnWidth, height: drawnHeight),
    );
    _dataOf(_overlay).offset = Offset(left, y);
  }

  @override
  Rect? hitOnlyReachOf(RenderTapTargetPadding surface) {
    if (!_hitOnly || !hasSize) return null;
    for (final part in [_main, _menu]) {
      if (!_isAncestorOrSelf(part, surface)) continue;
      return MatrixUtils.transformRect(
        getTransformTo(surface),
        _dataOf(part).target,
      );
    }
    return null;
  }

  bool _isAncestorOrSelf(RenderObject ancestor, RenderObject node) {
    for (RenderObject? up = node; up != null; up = up.parent) {
      if (identical(up, ancestor)) return true;
    }
    return false;
  }

  /// Puts [part] at [offset] and grows its target to the minimum, to the left
  /// when [growsLeft], else to the right, inside this layout's box, or past it
  /// when hit-only.
  void _place(RenderBox part, Offset offset, {required bool growsLeft}) {
    final data = _dataOf(part)..offset = offset;
    final drawn = offset & part.size;
    final growth = _targetGrowthOf(drawn.width);
    final height = math.max(drawn.height, _minimumTarget.height);
    final grown = Rect.fromLTRB(
      growsLeft ? drawn.left - growth : drawn.left,
      drawn.center.dy - height / 2,
      growsLeft ? drawn.right : drawn.right + growth,
      drawn.center.dy + height / 2,
    );
    final target = _hitOnly ? grown : grown.intersect(Offset.zero & size);
    if (data.target == target) return;
    data.target = target;
    part.markNeedsSemanticsUpdate();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final part in _paintOrder.reversed) {
      final offset = _dataOf(part).offset;
      if ((offset & part.size).contains(position)) {
        return result.addWithPaintOffset(
          offset: offset,
          position: position,
          hitTest: (result, transformed) =>
              part.hitTest(result, position: transformed),
        );
      }
    }
    if (_hitOnly) return false;
    for (final part in [_main, _menu]) {
      final data = _dataOf(part);
      if (!data.target.contains(position)) continue;
      // A tap in the blank growth lands on the part's center.
      return result.addWithPaintOffset(
        offset: data.offset,
        position: position,
        hitTest: (result, _) =>
            part.hitTest(result, position: part.size.center(Offset.zero)),
      );
    }
    return false;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [..._paintOrder, _divider, _overlay]) {
      context.paintChild(child, _dataOf(child).offset + offset);
    }
  }
}
