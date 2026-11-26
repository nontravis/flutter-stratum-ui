import 'package:animations/animations.dart'
    show
        FadeThroughTransition,
        PageTransitionSwitcher,
        PageTransitionSwitcherTransitionBuilder,
        SharedAxisTransition,
        SharedAxisTransitionType;
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ClipRectLayer,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        LayerHandle,
        PipelineOwner,
        RenderAligningShiftedBox,
        RenderBoxContainerDefaultsMixin;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart'
    show firstTabStopIn;
import 'package:flutter_stratum_ui/src/src.dart';

/// Swaps [child] for the next child by [transition], and resizes the box
/// from the old child's size to the new one's.
///
/// A child of a new key or type starts a swap; a rebuild that keeps both
/// moves nothing. The motion runs over the theme's default level on its
/// `standard` curve and paints no color behind the children. Under reduced
/// motion every transition cross-fades in place and the box takes the new
/// size at once. [style] paints the box as a box layout paints its own;
/// its `alignment` anchors the box and both children, top start by
/// default.
class Swap extends StatefulWidget {
  const new({
    super.key,
    required this.child,
    this.style,
    this.transition,
    this.reverse = false,
    this.duration,
    this.curve,
  });

  /// The content; a child of a new key or type starts a swap.
  final Widget child;

  /// The box's style, painted around the content.
  final WidgetStyle? style;

  /// How the children move; null takes the theme's `animation.swap`,
  /// [SwapTransition.crossFade] in the package default.
  final SwapTransition? transition;

  /// True runs the three shared-axis transitions backward; the others
  /// ignore it.
  final bool reverse;

  /// The swap's duration; null takes the forward duration of the theme's
  /// default level, 125 ms in the package default.
  final Duration? duration;

  /// The swap's curve; null takes the theme's `standard` curve.
  final Curve? curve;

  @override
  State<Swap> createState() => _SwapState();
}

class _SwapState extends State<Swap> with SingleTickerProviderStateMixin {
  /// 0 at the start of a swap, 1 once the box has its new size.
  late final AnimationController _resize;

  /// The curve of the swap, both for the size and for the children.
  final _curveTween = CurveTween(curve: Curves.easeInOutSine);

  /// The size's progress through the curve.
  late final Animation<double> _progress = _resize.drive(_curveTween);

  /// Takes focus when focus sat inside content that leaves; Tab skips it.
  final _swapNode = FocusNode(debugLabel: 'Swap', skipTraversal: true);

  /// One node per entry, keyed by the entry's key, which only marks the
  /// entry's subtree; a node leaves with its entry.
  final _entryNodes = <Key, FocusNode>{};

  /// The key of the newest entry at the last build.
  Key? _newest;

  /// The transition in force: the widget's, else the theme's, and
  /// [SwapTransition.crossFade] under reduced motion.
  SwapTransition? _transition;

  /// Wraps an entry in [_transition]. It changes only when [_transition] or
  /// [_rtl] does, so the switcher rebuilds its entries then and at no other
  /// rebuild.
  late PageTransitionSwitcherTransitionBuilder _builder;

  /// The duration of the switcher and of the size.
  late Duration _duration;

  var _reduced = false;
  bool? _rtl;

  /// How many swaps have started; the size layer takes its start size at
  /// each.
  var _swaps = 0;

  @override
  void initState() {
    super.initState();
    _resize = AnimationController(vsync: this, value: 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _applyMotion();
  }

  @override
  void didUpdateWidget(Swap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _applyMotion();
    if (Widget.canUpdate(widget.child, oldWidget.child)) return;
    _swaps++;
    // The build below excludes every entry now in the tree from focus, so
    // check now whether focus sits inside one.
    if (_entryNodes.values.any((node) => node.hasFocus)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handOff());
    }
    if (!_reduced) _resize.forward(from: 0);
  }

  @override
  void dispose() {
    for (final node in _entryNodes.values) {
      node.dispose();
    }
    _swapNode.dispose();
    _resize.dispose();
    super.dispose();
  }

  /// Takes the transition from the theme's `swap`, and the duration and the
  /// curve from its `defaultStyle`, unless this instance sets them.
  void _applyMotion() {
    final animation =
        StratumThemeApplication.maybeOf(context)?.animation ??
        StratumAnimation.packageDefault;
    final style = animation.defaultStyle;
    _reduced = context.reducesMotion;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final transition = _reduced
        ? SwapTransition.crossFade
        : widget.transition ?? animation.swap;
    if (transition != _transition || rtl != _rtl) {
      _builder = (child, primary, secondary) =>
          _transitionOf(transition, rtl, child, primary, secondary);
      _transition = transition;
      _rtl = rtl;
    }
    _duration = widget.duration ?? durationOf(style);
    _curveTween.curve = widget.curve ?? curveOf(style);
    _resize.duration = _duration;
    if (_reduced) _resize.value = 1;
  }

  AlignmentGeometry get _alignment =>
      widget.style?.alignment ?? AlignmentDirectional.topStart;

  /// Wraps an entry in [transition], whose axis [rtl] text mirrors.
  ///
  /// The entry's own [primary] controller keys its child, so a change of
  /// wrapper moves the child with its State instead of mounting it anew.
  Widget _transitionOf(
    SwapTransition transition,
    bool rtl,
    Widget content,
    Animation<double> primary,
    Animation<double> secondary,
  ) {
    final child = KeyedSubtree(key: GlobalObjectKey(primary), child: content);
    final entering = primary.drive(_curveTween);
    final leaving = secondary.drive(_curveTween);
    return switch (transition) {
      SwapTransition.crossFade => _fade(entering, leaving, child),
      SwapTransition.fadeThrough => FadeThroughTransition(
        animation: entering,
        secondaryAnimation: leaving,
        fillColor: Colors.transparent,
        child: child,
      ),
      SwapTransition.sharedAxisHorizontal => _sharedAxis(
        SharedAxisTransitionType.horizontal,
        rtl,
        entering,
        leaving,
        child,
      ),
      SwapTransition.sharedAxisVertical => _sharedAxis(
        SharedAxisTransitionType.vertical,
        false,
        entering,
        leaving,
        child,
      ),
      SwapTransition.sharedAxisScaled => _sharedAxis(
        SharedAxisTransitionType.scaled,
        false,
        entering,
        leaving,
        child,
      ),
      SwapTransition.scale => _scale(entering, leaving, child),
    };
  }

  /// Fades in by [entering] and out by [leaving]; the two multiply, so an
  /// entry that turns from entering to leaving fades on from its opacity.
  Widget _fade(
    Animation<double> entering,
    Animation<double> leaving,
    Widget child,
  ) => FadeTransition(
    opacity: entering,
    child: FadeTransition(opacity: ReverseAnimation(leaving), child: child),
  );

  Widget _scale(
    Animation<double> entering,
    Animation<double> leaving,
    Widget child,
  ) => _fade(
    entering,
    leaving,
    ScaleTransition(
      scale: entering.drive(Tween(begin: _scaleFrom, end: 1.0)),
      child: ScaleTransition(
        scale: leaving.drive(Tween(begin: 1.0, end: _scaleFrom)),
        child: child,
      ),
    ),
  );

  /// The shared axis of [type]. [SharedAxisTransition] reads no text
  /// direction, so right-to-left text flips the slide and flips the child
  /// back, which leaves the child's own paint and hits unmirrored.
  Widget _sharedAxis(
    SharedAxisTransitionType type,
    bool mirrored,
    Animation<double> entering,
    Animation<double> leaving,
    Widget child,
  ) {
    final inner = mirrored ? Transform.flip(flipX: true, child: child) : child;
    final axis = SharedAxisTransition(
      animation: entering,
      secondaryAnimation: leaving,
      transitionType: type,
      fillColor: Colors.transparent,
      child: inner,
    );
    return mirrored ? Transform.flip(flipX: true, child: axis) : axis;
  }

  /// Focuses the incoming entry's first node in Tab order, else the swap.
  void _handOff() {
    if (!mounted) return;
    final node = _entryNodes[_newest];
    final incoming = node == null ? null : firstTabStopIn(node);
    (incoming ?? _swapNode).requestFocus();
  }

  /// Drops the nodes of the entries that left, disposing each after the
  /// frame that took its entry out.
  void _dropNodes(List<Widget> entries) {
    final keys = {for (final entry in entries) entry.key};
    _entryNodes.removeWhere((key, node) {
      if (keys.contains(key)) return false;
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
      return true;
    });
  }

  /// Wraps [entry] in the same chain whether it is live or not, so its
  /// State survives the change; only the newest entry takes input.
  Widget _entry(Widget entry, {required bool live}) {
    final key = entry.key!;
    return KeyedSubtree(
      key: key,
      child: Focus(
        focusNode: _entryNodes.putIfAbsent(
          key,
          () => FocusNode(
            debugLabel: 'Swap entry',
            canRequestFocus: false,
            skipTraversal: true,
          ),
        ),
        includeSemantics: false,
        child: IgnorePointer(
          ignoring: !live,
          child: ExcludeFocus(
            excluding: !live,
            child: ExcludeSemantics(excluding: !live, child: entry),
          ),
        ),
      ),
    );
  }

  Widget _layout(List<Widget> entries) {
    _newest = _newestKey(entries);
    _dropNodes(entries);
    return _SwapStack(
      alignment: _alignment,
      newest: _newest,
      children: [
        for (final entry in entries) _entry(entry, live: entry.key == _newest),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _swapNode,
    includeSemantics: false,
    child: ContainerLayout(
      style: widget.style,
      child: _SwapSize(
        progress: _progress,
        swaps: _swaps,
        alignment: _alignment,
        child: PageTransitionSwitcher(
          duration: _duration,
          reverse: widget.reverse,
          transitionBuilder: _builder,
          layoutBuilder: _layout,
          child: widget.child,
        ),
      ),
    ),
  );
}

/// The scale a [SwapTransition.scale] child enters from and leaves to.
const _scaleFrom = 0.8;

/// The key of the newest entry: the largest of the switcher's own
/// `ValueKey`s, whose value is an `int` that grows by one per swap. Under
/// `reverse` the switcher inserts the newest entry below the old one, so it
/// is not always the last.
Key? _newestKey(List<Widget> entries) {
  Key? newest;
  var largest = -1;
  for (final entry in entries) {
    final key = entry.key;
    assert(
      key is ValueKey<Object> && key.value is int,
      'A switcher entry is keyed by its swap number.',
    );
    if (key is ValueKey<Object>) {
      final number = key.value;
      if (number is int && number > largest) {
        largest = number;
        newest = key;
      }
    }
  }
  return newest;
}

/// Lays out every entry loosely at its own size and places each at
/// [alignment]; takes the size of the entry keyed [newest] alone, so a
/// leaving entry adds nothing to the size.
class _SwapStack extends MultiChildRenderObjectWidget {
  const new({
    required this.alignment,
    required this.newest,
    required super.children,
  });

  final AlignmentGeometry alignment;
  final Key? newest;

  int get _newestIndex => children.indexWhere((child) => child.key == newest);

  @override
  _RenderSwapStack createRenderObject(BuildContext context) => _RenderSwapStack(
    alignment: alignment,
    textDirection: Directionality.of(context),
    newest: _newestIndex,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderSwapStack renderObject) {
    renderObject
      ..alignment = alignment
      ..textDirection = Directionality.of(context)
      ..newest = _newestIndex;
  }
}

/// The offset of one entry in a [_RenderSwapStack].
class _SwapParentData extends ContainerBoxParentData<RenderBox>;

class _RenderSwapStack extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  new({
    required AlignmentGeometry alignment,
    required TextDirection textDirection,
    required int newest,
  }) : _alignment = alignment,
       _textDirection = textDirection,
       _newest = newest;

  AlignmentGeometry _alignment;
  set alignment(AlignmentGeometry value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  int _newest;
  set newest(int value) {
    if (value == _newest) return;
    _newest = value;
    markNeedsLayout();
  }

  RenderBox? get _newestChild {
    var child = firstChild;
    for (var i = 0; child != null && i < _newest; i++) {
      child = childAfter(child);
    }
    return _newest < 0 ? null : child;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = _SwapParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _newestChild?.getMinIntrinsicWidth(height) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _newestChild?.getMaxIntrinsicWidth(height) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _newestChild?.getMinIntrinsicHeight(width) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _newestChild?.getMaxIntrinsicHeight(width) ?? 0;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final newest = _newestChild;
    if (newest == null) return constraints.smallest;
    return constraints.constrain(newest.getDryLayout(constraints.loosen()));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final newest = _newestChild;
    final data = newest?.parentData;
    final distance = newest?.getDistanceToActualBaseline(baseline);
    if (distance == null || data is! ContainerBoxParentData<RenderBox>) {
      return null;
    }
    return distance + data.offset.dy;
  }

  @override
  void performLayout() {
    final loose = constraints.loosen();
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(loose, parentUsesSize: true);
    }
    size = constraints.constrain(_newestChild?.size ?? Size.zero);
    final resolved = _alignment.resolve(_textDirection);
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final data = child.parentData;
      if (data is ContainerBoxParentData<RenderBox>) {
        data.offset = resolved.alongOffset(size - child.size as Offset);
      }
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Sizes itself from the size it had at the last swap to its child's size,
/// by [progress], and places the child at [alignment].
///
/// With [progress] at 1 it takes its child's size in the same frame. While
/// [progress] is below 1 it clips to its own box, so a child that slides
/// or overhangs the shrinking box does not paint outside it.
class _SwapSize extends SingleChildRenderObjectWidget {
  const new({
    required this.progress,
    required this.swaps,
    required this.alignment,
    required super.child,
  });

  final Animation<double> progress;

  /// A count that changes at each swap; the box then takes its start size.
  final int swaps;

  final AlignmentGeometry alignment;

  @override
  _RenderSwapSize createRenderObject(BuildContext context) => _RenderSwapSize(
    progress: progress,
    swaps: swaps,
    alignment: alignment,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, _RenderSwapSize renderObject) {
    renderObject
      ..progress = progress
      ..swaps = swaps
      ..alignment = alignment
      ..textDirection = Directionality.of(context);
  }
}

class _RenderSwapSize extends RenderAligningShiftedBox {
  new({
    required Animation<double> progress,
    required int swaps,
    required super.alignment,
    required super.textDirection,
  }) : _progress = progress,
       _swaps = swaps;

  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (value == _progress) return;
    if (attached) _progress.removeListener(_onProgress);
    _progress = value;
    if (attached) _progress.addListener(_onProgress);
    markNeedsLayout();
  }

  int _swaps;
  set swaps(int value) {
    if (value == _swaps) return;
    _swaps = value;
    _from = hasSize ? size : null;
    markNeedsLayout();
  }

  /// The size the last swap started from; null before the first swap.
  Size? _from;

  /// The box size the child alone gives at the last layout.
  Size? _target;

  /// The progress of the last layout.
  double? _laidOutProgress;

  final _clipLayer = LayerHandle<ClipRectLayer>();

  /// Whether the last paint clipped.
  var _clipped = false;

  /// A frame of the swap relays out only while the size moves; with equal
  /// sizes it repaints, which keeps the clip.
  void _onProgress() {
    if (_progress.value == _laidOutProgress) return;
    if (_from == null || _from == _target) {
      markNeedsPaint();
    } else {
      markNeedsLayout();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_onProgress);
  }

  @override
  void detach() {
    _progress.removeListener(_onProgress);
    super.detach();
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }

  Size _eased(Size to) {
    final from = _from;
    return from == null ? to : Size.lerp(from, to, _progress.value) ?? to;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      _eased(child.getDryLayout(constraints.loosen())),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    _laidOutProgress = _progress.value;
    _target = constraints.constrain(child.size);
    size = constraints.constrain(_eased(child.size));
    alignChild();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _clipped = child != null && _progress.value < 1;
    if (!_clipped) {
      _clipLayer.layer = null;
      super.paint(context, offset);
      return;
    }
    _clipLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clipLayer.layer,
    );
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _clipped ? Offset.zero & size : null;
}
