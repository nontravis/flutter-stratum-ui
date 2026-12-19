part of '../reorderable_list_view_layout.dart';

// The frame plan: each build of the list lays its data
// items and each leaving item or closing gap out as sliver children of
// their own, so an item's subtree lives in one sliver child from its insert
// to the end of its exit. Every index the list reports or gives
// semantics stays an index of the app's data; the slot render objects give
// a data item its data index, a leaving item no screen-reader node, a
// leaving item that takes no room its place over the item that took its
// own, and `prototypeItem` its measure, as the sliver's own child, with no
// paint, room, or focus.

/// Where a build lays each data item and each leaving item or closing gap
/// out, as sliver slots: a slot holds a data item or one of [exits],
/// and every index the list reports or gives semantics stays an index of
/// the app's data.
class _FramePlan {
  const new({
    required this.dataCount,
    required this.exits,
    required this.noRoom,
  });

  /// The plan for [dataCount] items and [exits], in the list's order. A
  /// leaving item that takes room sits at its gap; one that takes none
  /// ([noRoom]) sits just after the item that takes its place and fades
  /// over it, or, past the last item, hangs past its far edge.
  factory of(
    List<_Exit> exits, {
    required int dataCount,
    required bool noRoom,
  }) {
    final planned = <_PlannedExit>[];
    for (final exit in exits) {
      final gap = exit.gap.value.clamp(0, dataCount);
      final past = gap >= dataCount;
      final entry = _PlannedExit(
        exit,
        after: noRoom && !past ? gap + 1 : gap,
        back: noRoom && !past,
      );
      // Stable by `after`: exits at one gap keep the list's order.
      var at = planned.length;
      while (at > 0 && planned[at - 1].after > entry.after) {
        at -= 1;
      }
      planned.insert(at, entry);
    }
    return _FramePlan(dataCount: dataCount, exits: planned, noRoom: noRoom);
  }

  /// The plan of a list with no items and no leaving ones.
  static const none = _FramePlan(dataCount: 0, exits: [], noRoom: false);

  final int dataCount;

  /// The leaving items and closing gaps, by slot.
  final List<_PlannedExit> exits;

  /// Whether a leaving item takes no room while it leaves.
  final bool noRoom;

  int get childCount => dataCount + exits.length;

  /// Whether a leaving item hangs back over the item before it, the only
  /// slot the sliver's paint must reach past its edge ([_PaintsHangs]).
  bool get hangs => exits.any((entry) => entry.back);

  /// The data index, or the leaving item, at [slot].
  ({int? data, _PlannedExit? exit}) at(int slot) {
    var before = 0;
    for (final (index, entry) in exits.indexed) {
      final at = entry.after + index;
      if (at == slot) return (data: null, exit: entry);
      if (at > slot) break;
      before = index + 1;
    }
    return (data: slot - before, exit: null);
  }

  /// The data items before [slot], from 0 to [childCount]: a leaving item
  /// or closing gap counts the ones before it.
  int dataBefore(int slot) {
    final (:data, :exit) = at(slot.clamp(0, childCount));
    return data ?? exit?.after ?? 0;
  }

  /// The slot the SDK's fixed-extent list's *max* formula finds at [offset]
  /// when each data item takes [extent] and each leaving one none: the
  /// first slot whose end reaches [offset], or the last slot when none
  /// does. [minSlotAt] mirrors the SDK's other, *min* formula; the two
  /// differ at an offset that is an exact multiple of [extent].
  ///
  /// Reads products of [extent], as the SDK's fixed-extent list does, so
  /// it costs O(exits), not a sum from slot 0.
  int slotAt(double offset, double extent) {
    if (offset == 0) return 0;
    if (!(extent > 0) || extent * dataCount < offset) return childCount - 1;
    // The fewest data items that reach the offset; division may miss by one.
    var items = (offset / extent).ceil().clamp(1, dataCount);
    if (items > 1 && extent * (items - 1) >= offset) items -= 1;
    if (extent * items < offset) items += 1;
    return slotOfData(items - 1);
  }

  /// The slot the SDK's fixed-extent list's *min* formula finds at [offset]
  /// when each data item takes [extent] and each leaving one none: the
  /// data item [offset] falls inside, rounded to the nearest item within
  /// `precisionErrorTolerance` first so a scroll offset landing on an exact
  /// multiple of [extent] does not fall short of it.
  ///
  /// Reads products of [extent], as the SDK's fixed-extent list does, so
  /// it costs O(exits), not a sum from slot 0.
  int minSlotAt(double offset, double extent) {
    if (offset == 0) return 0;
    if (!(extent > 0) || extent * dataCount < offset) return childCount - 1;
    final estimate = offset / extent;
    final rounded = estimate.round();
    final item = (estimate - rounded).abs() * extent < precisionErrorTolerance
        ? rounded
        : estimate.floor();
    return slotOfData(item.clamp(0, dataCount - 1));
  }

  /// The slot of the data item at [index].
  int slotOfData(int index) {
    var slot = index;
    for (final entry in exits) {
      if (entry.after > index) break;
      slot += 1;
    }
    return slot;
  }

  /// The slot of the leaving item or closing gap whose frame key is [key];
  /// null for none.
  int? slotOfExit(Key key) {
    for (final (index, entry) in exits.indexed) {
      if (entry.exit.frameKey == key) return entry.after + index;
    }
    return null;
  }
}

/// A leaving item or closing gap in a [_FramePlan]: [after] data items sit
/// before it, and [back] hangs it back over the item before it.
class _PlannedExit {
  const new(this.exit, {required this.after, required this.back});

  final _Exit exit;
  final int after;
  final bool back;
}

/// The semantics of one slot: a data item's own node at its data index; a
/// leaving item, [index] null, none.
class _SlotSemantics extends SingleChildRenderObjectWidget {
  const new({
    required this.index,
    required this.exit,
    this.growth,
    super.child,
  });

  final int? index;

  /// The leaving item or closing gap this slot shows; null for a data item.
  final _Exit? exit;

  /// The grow-in motion of the data item a `moveItem` call moved here;
  /// null for any other slot.
  final _KeyMotion? growth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSlotSemantics(index)
        ..exit = exit
        ..growth = growth;

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSlotSemantics renderObject,
  ) {
    renderObject
      ..index = index
      ..exit = exit
      ..growth = growth;
  }
}

class _RenderSlotSemantics extends RenderProxyBox {
  new(this._index);

  /// The leaving item or closing gap this slot shows, as the build that
  /// laid it out gave it; the body drops an ended one once it is laid out.
  _Exit? exit;

  /// The grow-in motion of the moved item in this slot, as the build that
  /// laid it out gave it ([_SlotSemantics.growth]).
  _KeyMotion? growth;

  /// The data index of the item in this slot, as the build that laid it
  /// out gave it; null for a leaving item or closing gap. The body reads
  /// the laid-out data range from it ([_ReorderableBodyState._laidOut]).
  int? get index => _index;
  int? _index;
  set index(int? value) {
    if (value == _index) return;
    _index = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final index = _index;
    if (index == null) return;
    config
      ..isSemanticBoundary = true
      ..indexInParent = index;
  }
}

/// A leaving item that takes no room ([hang]): a slot of no extent whose
/// child paints from the leading edge of the item before it, [back], or
/// past that item's far edge, over it. [extent], when given,
/// is the child's own main-axis extent, and [clip] clips the child to the
/// item it fades over. Any other slot lays its child out as it is.
class _Hang extends SingleChildRenderObjectWidget {
  const new({
    required this.axis,
    required this.hang,
    required this.back,
    required this.clip,
    required this.extent,
    super.child,
  });

  final Axis axis;
  final bool hang;
  final bool back;
  final bool clip;
  final double? extent;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHang(
    axis: axis,
    hang: hang,
    back: back,
    clip: clip,
    extent: extent,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderHang renderObject) {
    renderObject
      ..axis = axis
      ..hang = hang
      ..back = back
      ..clip = clip
      ..extent = extent;
  }
}

class _RenderHang extends RenderProxyBox {
  new({
    required Axis axis,
    required bool hang,
    required bool back,
    required bool clip,
    required double? extent,
  }) : _axis = axis,
       _hang = hang,
       _back = back,
       _clip = clip,
       _extent = extent;

  Axis _axis;
  set axis(Axis value) {
    if (value == _axis) return;
    _axis = value;
    markNeedsLayout();
  }

  bool _hang;
  set hang(bool value) {
    if (value == _hang) return;
    _hang = value;
    markNeedsLayout();
  }

  bool _back;
  set back(bool value) {
    if (value == _back) return;
    _back = value;
    markNeedsPaint();
  }

  bool _clip;
  set clip(bool value) {
    if (value == _clip) return;
    _clip = value;
    markNeedsPaint();
  }

  double? _extent;
  set extent(double? value) {
    if (value == _extent) return;
    _extent = value;
    markNeedsLayout();
  }

  /// Whether this leaving item paints back over the item before it.
  bool get hangsBack => _hang && _back;

  final _clipHandle = LayerHandle<ClipRectLayer>();

  double _main(Size size) => _axis == Axis.vertical ? size.height : size.width;

  Size _zeroExtent(BoxConstraints constraints) => constraints.constrain(
    _axis == Axis.vertical
        ? Size(constraints.maxWidth, 0)
        : Size(0, constraints.maxHeight),
  );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    if (!_hang) return super.computeDryLayout(constraints);
    return _zeroExtent(constraints);
  }

  @override
  void performLayout() {
    if (!_hang) {
      super.performLayout();
      return;
    }
    final c = constraints;
    final extent = _extent;
    child?.layout(
      _axis == Axis.vertical
          ? BoxConstraints(
              minWidth: c.minWidth,
              maxWidth: c.maxWidth,
              minHeight: extent ?? 0,
              maxHeight: extent ?? double.infinity,
            )
          : BoxConstraints(
              minHeight: c.minHeight,
              maxHeight: c.maxHeight,
              minWidth: extent ?? 0,
              maxWidth: extent ?? double.infinity,
            ),
      parentUsesSize: true,
    );
    size = _zeroExtent(c);
  }

  /// The child's paint offset and, with [clip], the rect of the item it
  /// fades over, both in this box's coordinates; read at paint, once the
  /// sliver laid every slot out.
  ({Offset shift, Rect? clip}) _placement() {
    final child = this.child;
    RenderObject slot = this;
    while (slot.parent is! RenderSliverMultiBoxAdaptor) {
      final parent = slot.parent;
      if (parent == null || child == null) {
        return (shift: Offset.zero, clip: null);
      }
      slot = parent;
    }
    final sliver = slot.parent! as RenderSliverMultiBoxAdaptor;
    var back = 0.0;
    if (_back) {
      for (
        var before = sliver.childBefore(slot as RenderBox);
        before != null;
        before = sliver.childBefore(before)
      ) {
        final extent = _main(before.size);
        if (extent > 0) {
          back = extent;
          break;
        }
      }
    }
    final direction = applyGrowthDirectionToAxisDirection(
      sliver.constraints.axisDirection,
      sliver.constraints.growthDirection,
    );
    final reversed = axisDirectionIsReversed(direction);
    final along = reversed ? back - _main(child!.size) : -back;
    final shift = _axis == Axis.vertical ? Offset(0, along) : Offset(along, 0);
    if (!_clip) return (shift: shift, clip: null);
    final start = reversed ? 0.0 : -back;
    return (
      shift: shift,
      clip: _axis == Axis.vertical
          ? Rect.fromLTWH(0, start, size.width, back)
          : Rect.fromLTWH(start, 0, back, size.height),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (!_hang || child == null) {
      _clipHandle.layer = null;
      super.paint(context, offset);
      return;
    }
    final (:shift, :clip) = _placement();
    if (clip == null) {
      _clipHandle.layer = null;
      context.paintChild(child, offset + shift);
      return;
    }
    _clipHandle.layer = context.pushClipRect(
      needsCompositing,
      offset,
      clip,
      (context, offset) => context.paintChild(child, offset + shift),
      oldLayer: _clipHandle.layer,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (!_hang) return;
    final (:shift, clip: _) = _placement();
    transform.translateByDouble(shift.dx, shift.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_hang) return false;
    return super.hitTestChildren(result, position: position);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) {
    if (!_hang) return null;
    return _placement().clip;
  }

  @override
  void dispose() {
    _clipHandle.layer = null;
    super.dispose();
  }
}

/// Paints each leaving item of no extent that hangs back over the item the
/// trailing edge cuts: the sliver's own paint skips it, as it
/// paints a child only when the child's leading edge lies inside the paint
/// extent. Its hit test and semantics stay off ([_RenderHang]).
mixin _PaintsHangs on RenderSliverMultiBoxAdaptor {
  /// Whether the frame plan holds a leaving item that hangs back
  /// ([_FramePlan.hangs]); with none, as at rest, paint walks no child.
  bool get hangs => _hangs;
  var _hangs = false;
  set hangs(bool value) {
    if (value == _hangs) return;
    _hangs = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (!_hangs) return;
    final end = constraints.remainingPaintExtent;
    var hosted = false;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final extent = paintExtentOf(child);
      if (childMainAxisPosition(child) < end) {
        hosted = hosted || extent > 0;
        continue;
      }
      // A box with an extent past the edge leaves no item there to hang
      // over, nor does any slot after it.
      if (extent > 0) return;
      final hang = child is _RenderSlotSemantics ? child.child : null;
      if (!hosted || hang is! _RenderHang || !hang.hangsBack) continue;
      final transform = Matrix4.identity();
      applyPaintTransform(child, transform);
      if (MatrixUtils.getAsTranslation(transform) case final shift?) {
        context.paintChild(child, offset + shift);
      }
    }
  }
}

/// The list's sliver under varied extents: a [SliverList] whose element
/// keeps the item the last frame laid out first where it stands across a
/// build that settles the calls of [slotsBefore].
class _SlotList extends SliverList {
  const new({
    required super.delegate,
    required this.slotsBefore,
    required this.hangs,
    required this.moves,
  });

  /// The calls this build settles, which give the slots they add before the
  /// item the last frame laid out first; null keeps each slot's offset by
  /// its number, as the SDK's own rebuild does.
  final _TurnCalls? slotsBefore;

  /// Whether a leaving item hangs back ([_FramePlan.hangs]).
  final bool hangs;

  /// The running `moveItem` calls, whose ends the sliver holds the items
  /// past ([_RenderSlotList]).
  final List<_RunningMove> moves;

  @override
  SliverMultiBoxAdaptorElement createElement() => _SlotListElement(this);

  @override
  RenderSliverList createRenderObject(BuildContext context) =>
      _RenderSlotList(childManager: context as SliverMultiBoxAdaptorElement)
        ..hangs = hangs
        ..moves = moves;

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderSlotList renderObject,
  ) {
    renderObject
      ..hangs = hangs
      ..moves = moves;
  }
}

/// The SDK's [SliverList] element, which keeps each slot's layout offset by
/// its number across a rebuild, save in a build that settles calls
/// ([_SlotList.slotsBefore]): there the anchor ([_anchorsOf]) takes the
/// offset of its own old slot, shifted only by the slots the insert and
/// remove calls added or dropped before it, so a move moves no item on
/// screen; the sliver lays the slots before it out back from it.
///
/// Slot 0 keeps the offset the last frame laid it out at, none when that
/// frame did not lay it out: the SDK's rebuild puts a slot it builds there
/// at offset 0, from which the sliver would lay every slot out by number.
class _SlotListElement extends SliverMultiBoxAdaptorElement {
  new(_SlotList super.widget) : super(replaceMovedChildren: true);

  /// The widget whose turn this element applied: a rebuild under the same
  /// widget applies none.
  Widget? _shifted;

  @override
  void performRebuild() {
    final widget = this.widget as _SlotList;
    final turn = identical(widget, _shifted) ? null : widget.slotsBefore;
    _shifted = widget;
    final sliver = renderObject;
    final laid = [
      for (
        var child = sliver.firstChild;
        child != null;
        child = sliver.childAfter(child)
      )
        _LaidSlot(
          child,
          slot: sliver.indexOf(child),
          offset: sliver.childScrollOffset(child),
          data: child is _RenderSlotSemantics ? child.index : null,
        ),
    ];
    final offsets = <int, double>{
      for (final slot in laid) slot.slot: ?slot.offset,
    };
    final held = <int, RenderBox>{};
    sliver.visitChildren((child) {
      if (child is RenderBox) held[sliver.indexOf(child)] = child;
    });
    super.performRebuild();
    final anchors = turn == null
        ? const <_Anchor>[]
        : _anchorsOf(laid, offsets, turn);
    final anchor = anchors.where((anchor) => anchor.offset != null).firstOrNull;
    if (anchor != null) {
      _placeAround(anchor, offsets, laid, held, turn!);
    } else {
      _placeByNumber(offsets, anchors.firstOrNull?.shift ?? 0);
    }
    assert(
      sliver.debugNeedsLayout || _everySlotPlaced(),
      'a rebuild left a slot with no layout offset and no layout to set one',
    );
  }

  /// Each slot the last frame laid out, as [laid] lists them, that still
  /// holds a data item, at the data index [turn]'s calls give it though
  /// none moved it or took it out, in order: each anchors at the offset of
  /// its own old slot shifted by the slots [turn]'s insert and remove calls
  /// added before it, when the last frame laid that slot out. An item the
  /// app moved with no call sits elsewhere, so it never anchors. A slot
  /// those calls dropped before the laid-out range puts the first items on
  /// slots it did not lay out, so a later one anchors, as a `removeItem`
  /// alone does.
  Iterable<_Anchor> _anchorsOf(
    List<_LaidSlot> laid,
    Map<int, double> offsets,
    _TurnCalls turn,
  ) sync* {
    final sliver = renderObject;
    final now = <RenderBox, int>{
      for (
        var child = sliver.firstChild;
        child != null;
        child = sliver.childAfter(child)
      )
        child: sliver.indexOf(child),
    };
    for (final slot in laid) {
      final data = slot.data;
      final box = slot.box;
      final index = now[box];
      if (data == null || index == null) continue;
      if (box is! _RenderSlotSemantics) continue;
      final followed = turn.follow(data);
      if (followed == null || box.index != followed.index) continue;
      final shifted = slot.slot + followed.slotsBefore;
      yield _Anchor(box, shift: index - shifted, offset: offsets[shifted]);
    }
  }

  /// Lays each slot at the offset its number, less [shift], held in the
  /// last frame: with no anchor, the calls' slots before the laid-out range
  /// outnumber its slots, and the first item no call moved gives the shift
  /// ([_anchorsOf]). With no shift, only slot 0 changes ([_SlotListElement]);
  /// every other slot keeps the SDK's offset.
  void _placeByNumber(Map<int, double> offsets, int shift) {
    final sliver = renderObject;
    var moved = false;
    for (
      var child = sliver.firstChild;
      child != null;
      child = sliver.childAfter(child)
    ) {
      final index = sliver.indexOf(child);
      if (shift == 0 && index != 0) break;
      if (child.parentData case final SliverMultiBoxAdaptorParentData data) {
        final offset = offsets[index - shift];
        if (data.layoutOffset == offset) continue;
        data.layoutOffset = offset;
        moved = shift != 0 || moved;
      }
    }
    if (moved) sliver.markNeedsLayout();
  }

  /// Lays [anchor] at its offset and the run of slots just before it that
  /// a call of [turn] inserted or moved there too, for they grow in from
  /// 0 px; each slot past it at the offset its number, shifted as
  /// [anchor]'s, held in the last frame. A slot before the run keeps an
  /// offset only when it is its box's own ([_ownOffset]); any other takes
  /// none, and the sliver lays it out back from the run. [held] gives the
  /// box each slot held before the rebuild, kept-alive ones included.
  void _placeAround(
    _Anchor anchor,
    Map<int, double> offsets,
    List<_LaidSlot> laid,
    Map<int, RenderBox> held,
    _TurnCalls turn,
  ) {
    final sliver = renderObject;
    final at = sliver.indexOf(anchor.box);
    final run = _runStart(anchor.box, turn);
    final laidAt = {for (final slot in laid) slot.slot: slot.box};
    var moved = false;
    for (
      var child = sliver.firstChild;
      child != null;
      child = sliver.childAfter(child)
    ) {
      final index = sliver.indexOf(child);
      if (child.parentData case final SliverMultiBoxAdaptorParentData data) {
        final offset = switch (index) {
          _ when index >= at => offsets[index - anchor.shift],
          _ when index >= run => anchor.offset,
          _ => _ownOffset(
            child,
            rebuilt: data.layoutOffset,
            shift: anchor.shift,
            laidAt: laidAt,
            held: held,
            offsets: offsets,
          ),
        };
        if (data.layoutOffset == offset) continue;
        data.layoutOffset = offset;
        moved = true;
      }
    }
    if (moved) sliver.markNeedsLayout();
  }

  /// The offset of [child], which the rebuild left at [rebuilt], when it is
  /// the child's own: slot 0's from the last frame, the list's start
  /// ([_SlotListElement]); the one the last frame laid it out at, at its
  /// slot less [shift] ([laidAt]); or, with no shift, the one a box the last
  /// frame did not lay out keeps in the slot it held before the rebuild
  /// ([held]); else null. The rebuild gives a box new to its slot the
  /// offset the slot's last box held: another box's.
  double? _ownOffset(
    RenderBox child, {
    required double? rebuilt,
    required int shift,
    required Map<int, RenderBox> laidAt,
    required Map<int, RenderBox> held,
    required Map<int, double> offsets,
  }) {
    final index = renderObject.indexOf(child);
    if (index == 0) return offsets[0];
    final old = laidAt[index - shift];
    if (old != null) return old == child ? offsets[index - shift] : null;
    return shift == 0 && held[index] == child ? rebuilt : null;
  }

  /// The first index of the unbroken run of slots just before [anchor]
  /// whose items a call of [turn] inserted or moved; [anchor]'s own with
  /// none.
  int _runStart(RenderBox anchor, _TurnCalls turn) {
    final sliver = renderObject;
    var run = sliver.indexOf(anchor);
    for (
      var child = sliver.childBefore(anchor);
      child is _RenderSlotSemantics;
      child = sliver.childBefore(child)
    ) {
      final index = child.index;
      if (sliver.indexOf(child) != run - 1) break;
      if (index == null || !turn.grows(index)) break;
      run -= 1;
    }
    return run;
  }

  bool _everySlotPlaced() {
    final sliver = renderObject;
    for (
      var child = sliver.firstChild;
      child != null;
      child = sliver.childAfter(child)
    ) {
      if (sliver.childScrollOffset(child) == null) return false;
    }
    return true;
  }
}

/// A slot the last frame laid out, as the element read it before a rebuild.
class _LaidSlot {
  const new(
    this.box, {
    required this.slot,
    required this.offset,
    required this.data,
  });

  final RenderBox box;
  final int slot;
  final double? offset;

  /// The data index the last build gave it; null for a leaving item or
  /// closing gap.
  final int? data;
}

/// A slot a rebuild may keep on screen ([_SlotListElement._anchorsOf]).
class _Anchor {
  const new(this.box, {required this.shift, required this.offset});

  final RenderBox box;

  /// The slots its index moved by, less those the insert and remove calls
  /// added before it: each slot takes the offset the slot this many before
  /// it held in the last frame.
  final int shift;

  /// The offset it takes; null when the last frame laid out no slot there.
  final double? offset;
}

/// The insert, remove, and move calls of one turn, in call order, and the
/// moves the list reported, which a build settles; the list's sliver reads
/// them in its rebuild ([_SlotListElement]).
class _TurnCalls {
  const new(this.calls);

  final List<_TurnCall> calls;

  /// The item the last build drew at data index [frame], followed through
  /// the calls: its data index after them, and the slots that move the
  /// screen added less dropped before it: a remove that leaves no item in
  /// its slot drops one, and an item that takes its full extent at once
  /// adds one; a move whose item grows in counts neither
  /// ([_TurnCall.fullExtent]). Null when a call moved it or took it out.
  _Followed? follow(int frame) {
    var index = frame;
    var slots = 0;
    for (final call in calls) {
      final from = call.from?.value;
      final to = call.to?.value;
      if (index == from) return null;
      if (from != null && index > from) {
        index -= 1;
        if ((to == null || call.fullExtent) && !call.keepsSlot) slots -= 1;
      }
      if (to != null && index >= to) {
        if (call.fullExtent) slots += 1;
        index += 1;
      }
    }
    return _Followed(index, slots);
  }

  /// Whether a call inserted or moved the item at data index [index] after
  /// the calls, and it grows in from 0 px: an item that takes its full
  /// extent at once counts a slot instead ([follow]).
  bool grows(int index) {
    var at = index;
    for (final call in calls.reversed) {
      final from = call.from?.value;
      final to = call.to?.value;
      if (at == to) return !call.fullExtent;
      if (to != null && at > to) at -= 1;
      if (from != null && at >= from) at += 1;
    }
    return false;
  }
}

/// One call of a turn ([_TurnCalls]), by its indices in the data before
/// it: a remove at [from], an insert at [to], or a move from one to the
/// other.
class _TurnCall {
  const new({
    this.from,
    this.to,
    this.keepsSlot = false,
    this.fullExtent = false,
  });

  final _DataIndex? from;
  final _DataIndex? to;

  /// Whether its remove leaves a leaving item in the slot.
  final bool keepsSlot;

  /// Whether the item it inserts takes its full extent at once, as an insert
  /// before the laid-out range and a move the list reported do, rather than
  /// growing in from 0 px, as a `moveItem` call's does. A move whose item
  /// grows in counts no slot: its closing gap and grow-in offset each other,
  /// and the sliver holds the items past both while they run
  /// ([_RenderSlotList]).
  final bool fullExtent;
}

/// An item of the last frame followed through a turn ([_TurnCalls.follow]).
class _Followed {
  const new(this.index, this.slotsBefore);

  /// Its data index after the calls.
  final int index;

  /// The slots the calls that move the screen added less dropped before it.
  final int slotsBefore;
}

/// The list's sliver under varied extents. While a `moveItem` call runs, the
/// items on screen past all its ends hold still, and the items between them
/// slide only when an end lies inside the list's own viewport; each layout
/// moves the first child back by what the ends it holds grew since the
/// last layout ([_endsToHold]).
class _RenderSlotList extends RenderSliverList with _PaintsHangs {
  new({required super.childManager});

  /// The running `moveItem` calls ([_SlotList.moves]); each tick of their
  /// motion lays the sliver out again, laid-out ends or not.
  List<_RunningMove> get moves => _moves;
  List<_RunningMove> _moves = const [];
  set moves(List<_RunningMove> value) {
    if (identical(value, _moves)) return;
    if (attached) _listenTo(_moves, listen: false);
    _moves = value;
    if (attached) _listenTo(_moves, listen: true);
    markNeedsLayout();
  }

  /// The ends the hold took on, at the extent it gave each: after a
  /// completed layout, every end it held the items past; after a layout a
  /// scroll correction cut short, only those taken on before it, which the
  /// layout the viewport asks for next starts from.
  List<_HeldEnd> _held = const [];

  /// Every end the last layout laid out, at the extent it gave each.
  List<_HeldEnd> _lastEnds = const [];

  /// Where the last layout's first laid-out child starts, in layout
  /// offsets; null when it laid out none.
  double? _lastLaidStart;

  /// Where the last layout's last laid-out child ends, in layout offsets.
  double? _lastLaidEnd;

  /// The running moves, by [_RunningMove.record], that this layout or an
  /// earlier one laid out an end of; only such a move is held, and it stays
  /// held once an end leaves the laid-out range. An item kept alive off
  /// screen is not laid out, so it never decides what moves.
  Set<_KeyMotion> _shown = const {};

  /// The running moves, by [_RunningMove.record], held by the view: each
  /// with a slot before the view, read in the first layout that laid out an
  /// end of it and again in each while it is held, the calls that chain on
  /// its key included. One whose slots all lie inside or past the view by
  /// then slides the items between its ends to the motion's end.
  Set<_KeyMotion> _heldByView = const {};

  void _listenTo(List<_RunningMove> moves, {required bool listen}) {
    for (final motion in {for (final move in moves) move.record.curved}) {
      if (listen) {
        motion.addListener(markNeedsLayout);
      } else {
        motion.removeListener(markNeedsLayout);
      }
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listenTo(_moves, listen: true);
  }

  @override
  void detach() {
    _listenTo(_moves, listen: false);
    super.detach();
  }

  @override
  void performLayout() {
    if (_moves.isEmpty && _held.isEmpty) {
      _layOutAtRest();
      return;
    }
    final called = _calledEnds();
    final kept = [
      for (final end in _held)
        if (!called.contains(end.end.shows)) end,
    ];
    // What the hold has taken on so far, which a layout the viewport asks
    // for again after a scroll correction starts from.
    final now = _held = <_HeldEnd>[];
    if (_holdPast(kept, now) == null) return;
    super.performLayout();
    if (geometry?.scrollOffsetCorrection != null) return;
    final released = _noteMoves(kept);
    final joining = _joiningEnds(kept, called);
    final moved = _holdPast(joining, now, less: _release(released, now));
    _takeCalls();
    if (moved == null) return;
    if (moved != 0) {
      super.performLayout();
      if (geometry?.scrollOffsetCorrection != null) return;
    }
    _noteLayout([
      for (final end in kept)
        if (!released.contains(end)) end,
      ...joining,
    ]);
    assert(
      _debugMotionMatchesLayout(),
      'a moveItem end drifted from its motion',
    );
  }

  /// Lays the sliver out with no move running and none just ended.
  void _layOutAtRest() {
    super.performLayout();
    if (geometry?.scrollOffsetCorrection != null) return;
    _shown = const {};
    _heldByView = const {};
    _lastEnds = const [];
    _noteLaidRange();
  }

  /// What the ends the calls the hold has not taken on yet made show
  /// ([_MoveEnd.shows]): the grow-in of each move a call reached
  /// ([_KeyMotion.called]), now at a slot of its own, and the closing ends
  /// it turned grow-ins into ([_KeyMotion.handovers]).
  Set<Object> _calledEnds() {
    if (_moves.isEmpty) return const {};
    final called = Set<Object>.identity();
    for (final move in _moves) {
      final record = move.record;
      if (record.called) called.add(record);
      called.addAll(record.handovers);
    }
    return called;
  }

  /// Clears the calls' marks once the hold has taken their ends on, so a
  /// layout the viewport asks for again does not take them on twice.
  void _takeCalls() {
    for (final move in _moves) {
      move.record
        ..called = false
        ..handovers.clear();
    }
  }

  /// Moves the first child back by what each end of [ends] grew since the
  /// extent it holds, less [less], and adds each, at its extent now, to
  /// [now]. Answers the growth it moved by, or null when slot 0 then lands
  /// off the list's start, or the first child before it: the first child
  /// goes to the start, and the viewport corrects its scroll by as much.
  double? _holdPast(
    List<_HeldEnd> ends,
    List<_HeldEnd> now, {
    double less = 0,
  }) {
    final first = firstChild;
    final start = first == null ? null : _parentDataOf(first).layoutOffset;
    if (first == null || start == null || ends.isEmpty && less == 0) return 0;
    var growth = -less;
    for (final end in ends) {
      final extent = _extentNow(end.end, box: end.box, layOut: true);
      if (extent == null) continue;
      growth += extent - end.extent;
      now.add(_HeldEnd(end.end, box: end.box, extent: extent));
    }
    if (growth.abs() < precisionErrorTolerance) return 0;
    final offset = start - growth;
    final placed = indexOf(first) == 0 || offset < 0 ? 0.0 : offset;
    _parentDataOf(first).layoutOffset = placed;
    final correction = placed - offset;
    if (correction.abs() < precisionErrorTolerance) return growth;
    geometry = SliverGeometry(scrollOffsetCorrection: correction);
    return null;
  }

  /// Takes each end of [released], which this layout's first pass held,
  /// off [now], and answers what they grew in that pass, which the items
  /// past them then move by.
  double _release(List<_HeldEnd> released, List<_HeldEnd> now) {
    var growth = 0.0;
    for (final end in released) {
      final held = now.firstWhere((was) => was.end.sameEnd(end.end));
      growth += held.extent - end.extent;
      now.remove(held);
    }
    return growth;
  }

  /// Each end this layout holds that the last one did not, of [kept], at
  /// what its place showed in the last layout ([_lastExtentOf]).
  List<_HeldEnd> _joiningEnds(List<_HeldEnd> kept, Set<Object> called) => [
    for (final end in _endsToHold(viewKeeps: (end) => !_pastView(end)))
      if (!kept.any((was) => was.end.sameEnd(end.end)))
        _HeldEnd(end.end, box: end.box, extent: _lastExtentOf(end, called)),
  ];

  /// What the place of [end], at its extent now, showed in the last layout:
  /// for an end a call in [called] made since, the extent it starts from
  /// where that layout laid its place out, so an end that sized at once,
  /// under reduced motion, moves nothing on screen; for any other, the
  /// extent that layout laid it out at; else its extent now.
  double _lastExtentOf(_HeldEnd end, Set<Object> called) {
    if (called.contains(end.end.shows)) {
      if (!_wasLaidOut(end.end)) return end.extent;
      return _startExtentOf(end.end) ?? end.extent;
    }
    for (final was in _lastEnds) {
      if (was.end.sameEnd(end.end)) return was.extent;
    }
    return end.extent;
  }

  /// Whether the last layout laid out the place of [end].
  bool _wasLaidOut(_MoveEnd end) {
    final from = _lastLaidStart;
    final to = _lastLaidEnd;
    final place = _placeOf(end);
    if (from == null || to == null || place == null) return false;
    return place >= from && place < to;
  }

  /// Notes what the next layout reads: the ends this one holds, every end
  /// it lays out at its extent now, and the range it laid out. [wasHeld]
  /// stay held.
  void _noteLayout(List<_HeldEnd> wasHeld) {
    _held = _endsToHold(
      viewKeeps: (end) =>
          wasHeld.any((was) => was.end.sameEnd(end)) || !_pastView(end),
    );
    _lastEnds = _moves.isEmpty
        ? const []
        : [
            for (final move in _moves)
              for (final end in move.ends)
                if (_laidEnd(end) != null) ?_heldNow(end),
          ];
    _noteLaidRange();
  }

  /// Notes the range this layout laid out, in layout offsets.
  void _noteLaidRange() {
    final first = firstChild;
    final last = lastChild;
    _lastLaidStart = first == null ? null : childScrollOffset(first);
    _lastLaidEnd = last == null
        ? null
        : (childScrollOffset(last) ?? 0) + paintExtentOf(last);
  }

  /// Notes each laid-out grow-in's full extent, each move of [moves] this
  /// layout lays out an end of, on top of those an earlier one did, and
  /// which of those the view holds ([_heldByView]). Answers the ends of
  /// [kept], which this layout holds so far, whose move the view held until
  /// this layout and no longer holds.
  List<_HeldEnd> _noteMoves(List<_HeldEnd> kept) {
    for (final move in _moves) {
      for (final end in move.ends) {
        if (end.kind != _EndKind.grow) continue;
        final full = _fullExtentOf(_laidEnd(end));
        if (full != null) move.record.itemExtent = full;
      }
    }
    final first = firstChild;
    final shown = {
      for (final move in _moves)
        if (_shown.contains(move.record) ||
            move.ends.any((end) => _laidEnd(end) != null))
          move.record,
    };
    final was = _heldByView;
    if (first != null) {
      _heldByView = {
        for (final move in _moves)
          if (shown.contains(move.record) &&
              _isHeldByView(move, indexOf(first), kept))
            move.record,
      };
    }
    _shown = shown;
    final running = {for (final move in _moves) move.record};
    return [
      for (final end in kept)
        if (running.contains(end.end.record) &&
            was.contains(end.end.record) &&
            !_heldByView.contains(end.end.record))
          end,
    ];
  }

  /// Whether the view holds [move] after this layout, which lays the first
  /// child at [firstSlot] and holds [held] so far: a move it reads
  /// ([_heldByView]) when a slot of it lies before the view, any other as
  /// the last layout left it.
  bool _isHeldByView(_RunningMove move, int firstSlot, List<_HeldEnd> held) {
    final record = move.record;
    final reads = _heldByView.contains(record) || !_shown.contains(record);
    return reads && _hasSlotBeforeView(move, firstSlot, held);
  }

  /// Whether a slot of [move] lies before the view: an end before it, or
  /// the old place, before the first child at [firstSlot], of an item that
  /// left no gap. [held] are the ends this layout holds so far.
  bool _hasSlotBeforeView(
    _RunningMove move,
    int firstSlot,
    List<_HeldEnd> held,
  ) {
    final endSlots = {for (final end in move.ends) end.slot};
    bool isHeld(_MoveEnd end) => held.any((was) => was.end.sameEnd(end));
    return move.ends.any(
          (end) => _beforeView(end, firstSlot, held: isHeld(end)),
        ) ||
        move.slots.any((slot) => !endSlots.contains(slot) && slot < firstSlot);
  }

  /// Whether [end] lies before the view: laid out, its slot at its full
  /// settled extent ends at or before the view's start; else its slot sits
  /// before the first child, at [firstSlot]. A [held] end settles against
  /// the items past it, which hold, so its slot ends where its child does;
  /// any other settles from its place.
  bool _beforeView(_MoveEnd end, int firstSlot, {required bool held}) {
    final child = _laidEnd(end);
    final place = _placeOf(end);
    final start = child == null ? null : childScrollOffset(child);
    if (child == null || place == null || start == null) {
      return _slotOf(end) < firstSlot;
    }
    final slotEnd = held
        ? start + paintExtentOf(child)
        : place + (_settledExtentOf(end) ?? paintExtentOf(child));
    return slotEnd <= _viewStart + precisionErrorTolerance;
  }

  /// Where the slot of [end] starts, in layout offsets; null when no child
  /// shows it. A gap that takes no room sits past the item that took its
  /// place, so its slot starts where that item does.
  double? _placeOf(_MoveEnd end) {
    final child = _laidEnd(end);
    if (child == null) return null;
    final takesNoRoom = end.kind == _EndKind.closing && !end.record.takesRoom;
    return childScrollOffset(takesNoRoom ? childBefore(child) ?? child : child);
  }

  /// The extent [end] starts from: the item growing in from 0 px, a gap
  /// from the extent its item showed; null when its motion does not tell.
  double? _startExtentOf(_MoveEnd end) {
    final full = end.record.itemExtent;
    return switch ((end.kind, end.exit?.size)) {
      (_EndKind.grow, _) => end.record.fullExtent ? full : 0,
      (_EndKind.closing, final size?) => end.mainOf(size),
      (_EndKind.unlaid, _) when full != null => full * end.record.unlaidShare,
      _ => null,
    };
  }

  /// Whether [end] lies past the view: not laid out, or laid out from the
  /// view's end on; an end that only touches that edge lies past it.
  bool _pastView(_MoveEnd end) {
    final child = _laidEnd(end);
    final start = child == null ? null : childScrollOffset(child);
    return start == null || start >= _viewEnd - precisionErrorTolerance;
  }

  /// The extent [end] takes at rest: the full extent of the item growing in,
  /// from its motion, else, under a caller transition, from its laid-out
  /// item; or the extent a gap closes from; null when neither tells.
  double? _settledExtentOf(_MoveEnd end) => switch ((
    end.kind,
    end.exit?.size,
  )) {
    (_EndKind.grow, _) => end.record.itemExtent ?? _itemExtentOf(_laidEnd(end)),
    (_EndKind.closing, final size?) => end.mainOf(size),
    _ => null,
  };

  /// The ends to hold the items past, at their extent now, at or past the
  /// first child: of each move held by the view ([_heldByView]), those
  /// [viewKeeps] keeps; of each other move shown with a slot before the
  /// first child, every one, so the items between its ends go on sliding.
  List<_HeldEnd> _endsToHold({required bool Function(_MoveEnd end) viewKeeps}) {
    final first = firstChild;
    if (first == null || _moves.isEmpty) return const [];
    final firstSlot = indexOf(first);
    bool holds(_RunningMove move, _MoveEnd end) =>
        _heldByView.contains(move.record)
        ? viewKeeps(end)
        : _shown.contains(move.record) &&
              move.slots.any((slot) => slot < firstSlot);
    return [
      for (final move in _moves)
        for (final end in move.ends)
          if (_slotOf(end) >= firstSlot && holds(move, end)) ?_heldNow(end),
    ];
  }

  /// [end] at its extent now; null when nothing tells it ([_extentNow]).
  _HeldEnd? _heldNow(_MoveEnd end) {
    final extent = _extentNow(end);
    if (extent == null) return null;
    return _HeldEnd(
      end,
      extent: extent,
      box: end.record.extentOf(end) == null ? _laidEnd(end) : null,
    );
  }

  /// Where the list's own viewport starts along the main axis, in this
  /// sliver's layout offsets: a leading padding sliver has already taken
  /// its share out of the constraints.
  double get _viewStart => constraints.scrollOffset;

  /// Where the list's own viewport ends along the main axis, in this
  /// sliver's layout offsets.
  double get _viewEnd => _viewStart + constraints.remainingPaintExtent;

  /// The extent [end] takes now: its key's motion's ([_KeyMotion.extentOf]);
  /// where a caller transition sizes it, its laid-out child's, or [box]'s,
  /// the child it had, once a build that ended its move no longer marks it,
  /// laid out again with [layOut]; null when neither tells.
  double? _extentNow(_MoveEnd end, {RenderBox? box, bool layOut = false}) {
    final extent = end.record.extentOf(end);
    if (extent != null) return extent;
    final child = _laidEnd(end) ?? (box?.parent == this ? box : null);
    if (child == null) return null;
    if (layOut) {
      child.layout(constraints.asBoxConstraints(), parentUsesSize: true);
    }
    return paintExtentOf(child);
  }

  /// The full main-axis extent of the item growing in at [slot], from the
  /// box its grow-in sizes; null for none.
  double? _fullExtentOf(RenderBox? slot) {
    RenderObject? node = slot;
    while (node is RenderObjectWithChildMixin<RenderBox>) {
      if (node is _RenderItemSize) return node.fullExtent;
      node = node.child;
    }
    return null;
  }

  /// The main-axis extent the item in [slot] lays out at under a caller
  /// transition ([_ItemExtent]); null for none.
  double? _itemExtentOf(RenderBox? slot) {
    RenderObject? node = slot;
    while (node is RenderObjectWithChildMixin<RenderBox>) {
      if (node is _RenderItemExtent) {
        final size = node.laidSize;
        if (size == null) return null;
        return constraints.axis == Axis.vertical ? size.height : size.width;
      }
      node = node.child;
    }
    return null;
  }

  /// The laid-out child that shows [end]; null when none does.
  RenderBox? _laidEnd(_MoveEnd end) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (child is! _RenderSlotSemantics) continue;
      if (identical(child.exit, end.shows) ||
          identical(child.growth, end.shows)) {
        return child;
      }
    }
    return null;
  }

  /// The slot of [end]: its laid-out child's, else the one the build gave.
  int _slotOf(_MoveEnd end) {
    final laid = _laidEnd(end);
    return laid == null ? end.slot : indexOf(laid);
  }

  /// Whether each laid-out end whose motion sizes it has the extent that
  /// motion gives it, so the two never drift apart.
  bool _debugMotionMatchesLayout() {
    for (final move in _moves) {
      for (final end in move.ends) {
        final child = _laidEnd(end);
        final extent = end.record.extentOf(end);
        if (child == null || extent == null) continue;
        final laid = paintExtentOf(child);
        if ((laid - extent).abs() > precisionErrorTolerance) {
          throw FlutterError(
            'A moveItem end at slot ${indexOf(child)} laid out at $laid px '
            'while its motion gives $extent px',
          );
        }
      }
    }
    return true;
  }

  static SliverMultiBoxAdaptorParentData _parentDataOf(RenderBox child) =>
      child.parentData! as SliverMultiBoxAdaptorParentData;
}

/// A running `moveItem` call, as a build of the list hands it to its
/// sliver ([_RenderSlotList]): the slots of its ends, a moved item that
/// left no gap counting its old place at -1 when it moved down, before every
/// slot, else at the slot past the last; and the ends that take room.
class _RunningMove {
  const new({required this.record, required this.slots, required this.ends});

  /// The motion of the key the move belongs to; it names the move from
  /// build to build.
  final _KeyMotion record;

  final List<int> slots;

  /// The item growing in, the gap its call left, and the gaps of the moves
  /// of its item that call cut short; or a gap alone. Each one laid out or
  /// not.
  final List<_MoveEnd> ends;
}

/// One end of a [_RunningMove] that takes room: the gap the item left, or
/// the item growing in.
class _MoveEnd {
  const new({
    required this.record,
    required this.kind,
    required this.slot,
    required this.axis,
    this.exit,
  });

  /// The motion of the key the end belongs to; it gives the end's extent
  /// ([_KeyMotion.extentOf]).
  final _KeyMotion record;

  final _EndKind kind;

  /// Its slot as the build gave it.
  final int slot;

  /// The list's scroll axis.
  final Axis axis;

  /// The gap's exit, for a closing end.
  final _Exit? exit;

  /// What its slot shows: the gap's exit, the item's grow-in motion, or the
  /// name of the unlaid end.
  Object get shows => switch (kind) {
    _EndKind.closing => exit ?? record,
    _EndKind.grow => record,
    _EndKind.unlaid => record.unlaidEnd,
  };

  /// The extent of [size] along the scroll axis.
  double mainOf(Size size) => axis == Axis.vertical ? size.height : size.width;

  /// Whether [other] shows what this end shows.
  bool sameEnd(_MoveEnd other) =>
      kind == other.kind && identical(shows, other.shows);
}

/// What a [_MoveEnd] shows.
enum _EndKind {
  /// The item growing in.
  grow,

  /// The gap the item left, an exit closing over the motion.
  closing,

  /// The old slot of a key the list never laid out.
  unlaid,
}

/// An end of a running move a layout held the items past, at [extent], the
/// extent that layout gave it ([_KeyMotion.extentOf]).
class _HeldEnd {
  const new(this.end, {required this.extent, this.box});

  final _MoveEnd end;
  final double extent;

  /// The end's child then, kept only for an end its record cannot size.
  final RenderBox? box;
}

/// The list's sliver under every fixed extent: a varied-extent list whose
/// slots take the plan's extents ([_ReorderSliverState._slotExtent]), and
/// which measures [prototypeItem], when given, as a child of its own before
/// it lays its slots out, so a new size of the prototype lays the list out
/// again, as `SliverPrototypeExtentList` does. The prototype has no paint,
/// no hit test, and no semantics, and hands its main-axis extent to
/// [onExtent].
class _PrototypeExtent extends SliverVariedExtentList {
  const new({
    required super.delegate,
    required super.itemExtentBuilder,
    required this.uniformPlan,
    required this.prototypeItem,
    required this.onExtent,
    required this.hangs,
  });

  /// The plan the slots lay out by when every data item takes one extent,
  /// under `itemExtent` or `prototypeItem`; null under `itemExtentBuilder`.
  final ValueGetter<_FramePlan>? uniformPlan;

  final Widget? prototypeItem;
  final ValueSetter<double> onExtent;

  /// Whether a leaving item hangs back ([_FramePlan.hangs]).
  final bool hangs;

  @override
  SliverMultiBoxAdaptorElement createElement() => _PrototypeExtentElement(this);

  @override
  _RenderPrototypeExtent createRenderObject(BuildContext context) =>
      _RenderPrototypeExtent(
        childManager: context as _PrototypeExtentElement,
        itemExtentBuilder: itemExtentBuilder,
        uniformPlan: uniformPlan,
        onExtent: onExtent,
      )..hangs = hangs;

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPrototypeExtent renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject
      ..uniformPlan = uniformPlan
      ..onExtent = onExtent
      ..hangs = hangs;
  }
}

/// The SDK's `_SliverPrototypeExtentListElement`, with an optional
/// prototype: it holds the prototype's element in a slot of its own beside
/// the list's children.
class _PrototypeExtentElement extends SliverMultiBoxAdaptorElement {
  new(_PrototypeExtent super.widget);

  @override
  _RenderPrototypeExtent get renderObject =>
      super.renderObject as _RenderPrototypeExtent;

  Element? _prototype;
  static final Object _prototypeSlot = Object();

  @override
  void insertRenderObjectChild(
    covariant RenderObject child,
    covariant Object slot,
  ) {
    if (slot == _prototypeSlot) {
      renderObject.child = child as RenderBox;
    } else {
      super.insertRenderObjectChild(child, slot as int);
    }
  }

  @override
  void didAdoptChild(RenderBox child) {
    if (child != renderObject.child) super.didAdoptChild(child);
  }

  @override
  void moveRenderObjectChild(RenderBox child, Object oldSlot, Object newSlot) {
    assert(newSlot != _prototypeSlot, 'The prototype never moves');
    super.moveRenderObjectChild(child, oldSlot as int, newSlot as int);
  }

  @override
  void removeRenderObjectChild(RenderBox child, Object slot) {
    if (renderObject.child == child) {
      renderObject.child = null;
    } else {
      super.removeRenderObjectChild(child, slot as int);
    }
  }

  @override
  void visitChildren(ElementVisitor visitor) {
    if (_prototype case final prototype?) visitor(prototype);
    super.visitChildren(visitor);
  }

  @override
  void mount(Element? parent, Object? newSlot) {
    super.mount(parent, newSlot);
    _prototype = updateChild(
      _prototype,
      (widget as _PrototypeExtent).prototypeItem,
      _prototypeSlot,
    );
  }

  @override
  void update(covariant _PrototypeExtent newWidget) {
    super.update(newWidget);
    _prototype = updateChild(
      _prototype,
      newWidget.prototypeItem,
      _prototypeSlot,
    );
  }
}

class _RenderPrototypeExtent extends RenderSliverVariedExtentList
    with _PaintsHangs {
  new({
    required _PrototypeExtentElement super.childManager,
    required super.itemExtentBuilder,
    required ValueGetter<_FramePlan>? uniformPlan,
    required this.onExtent,
  }) : _uniformPlan = uniformPlan;

  ValueSetter<double> onExtent;

  ValueGetter<_FramePlan>? _uniformPlan;
  set uniformPlan(ValueGetter<_FramePlan>? value) {
    if (value == _uniformPlan) return;
    _uniformPlan = value;
    markNeedsLayout();
  }

  /// The plan and the one extent of its data items, under `itemExtent` or
  /// `prototypeItem`; null under `itemExtentBuilder`.
  ///
  /// Under one extent a slot's offset is a product, as on the SDK's
  /// fixed-extent list, not the varied-extent list's sum from slot 0.
  ({_FramePlan plan, double extent})? get _uniform {
    final plan = _uniformPlan?.call();
    if (plan == null) return null;
    if (plan.dataCount == 0) return (plan: plan, extent: 0);
    final first = plan.slotOfData(0);
    final extent = itemExtentBuilder(first, layoutDimensions) ?? 0;
    return (plan: plan, extent: extent);
  }

  @override
  double indexToLayoutOffset(double itemExtent, int index) {
    final uniform = _uniform;
    if (uniform == null) return super.indexToLayoutOffset(itemExtent, index);
    return uniform.extent * uniform.plan.dataBefore(index);
  }

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset, double itemExtent) {
    final uniform = _uniform;
    if (uniform == null) {
      return super.getMinChildIndexForScrollOffset(scrollOffset, itemExtent);
    }
    return uniform.plan.minSlotAt(scrollOffset, uniform.extent);
  }

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset, double itemExtent) {
    final uniform = _uniform;
    if (uniform == null) {
      return super.getMaxChildIndexForScrollOffset(scrollOffset, itemExtent);
    }
    return uniform.plan.slotAt(scrollOffset, uniform.extent);
  }

  @override
  double computeMaxScrollOffset(
    SliverConstraints constraints,
    double itemExtent,
  ) {
    final uniform = _uniform;
    if (uniform == null) {
      return super.computeMaxScrollOffset(constraints, itemExtent);
    }
    return uniform.extent * uniform.plan.dataCount;
  }

  /// The prototype, laid out with its size used: a new size of it lays
  /// this sliver out again.
  RenderBox? get child => _child;
  RenderBox? _child;
  set child(RenderBox? value) {
    if (_child case final old?) dropChild(old);
    _child = value;
    if (value != null) adoptChild(value);
    markNeedsLayout();
  }

  @override
  void performLayout() {
    if (_child case final child?) {
      child.layout(constraints.asBoxConstraints(), parentUsesSize: true);
      onExtent(
        constraints.axis == Axis.vertical
            ? child.size.height
            : child.size.width,
      );
    }
    super.performLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _child?.attach(owner);
  }

  @override
  void detach() {
    super.detach();
    _child?.detach();
  }

  @override
  void redepthChildren() {
    if (_child case final child?) redepthChild(child);
    super.redepthChildren();
  }

  // The prototype takes no part in paint, hit testing, or semantics: the
  // sliver's own paint, hit test, and semantics walk read only its slots.
  @override
  void visitChildren(RenderObjectVisitor visitor) {
    if (_child case final child?) visitor(child);
    super.visitChildren(visitor);
  }
}
