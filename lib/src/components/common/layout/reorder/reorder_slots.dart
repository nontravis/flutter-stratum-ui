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

/// The list's sliver under varied extents. From the first layout that lays
/// out an end of a running `moveItem` call to the move's end, the items past
/// all its ends hold still and the items between them slide, as if the call
/// came after any scroll since; a move no layout laid an end of moves
/// nothing on screen. The SDK lays out forward from the first child, so an
/// end before it would leave the move's other ends to move every item past
/// them: for such a move, each layout moves the first child back by what
/// its other ends grew since the last one ([_endsToHold]), read from their
/// laid-out children, else from their motion. Every other move, and every
/// other slot's motion, keeps that forward layout.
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

  /// The ends the last layout held the items past, at the extent it gave
  /// each.
  List<_HeldEnd> _held = const [];

  /// The running moves, by [_RunningMove.record], that this layout or an
  /// earlier one laid out an end of; only such a move is held, and it stays
  /// held once an end leaves the laid-out range. An item kept alive off
  /// screen is not laid out, so it never decides what moves.
  Set<_KeyMotion> _shown = const {};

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
    final held = _held;
    _held = const [];
    final holds = _holdPastMoves(held);
    for (final move in _moves) {
      move.record.handovers.clear();
    }
    if (!holds) return;
    super.performLayout();
    if (geometry?.scrollOffsetCorrection != null) return;
    _noteMoves();
    _held = _endsToHold();
    assert(
      _debugMotionMatchesLayout(),
      'a moveItem end drifted from its motion',
    );
  }

  /// Moves the first child back by what each end of [held] grew since the
  /// last layout, its move running or just ended. False when slot 0 then
  /// lands off the list's start, or the first child before it: the first
  /// child goes to the start, and the viewport corrects its scroll by as
  /// much, so no item on screen moves.
  bool _holdPastMoves(List<_HeldEnd> held) {
    final first = firstChild;
    final start = first == null ? null : _parentDataOf(first).layoutOffset;
    if (first == null || start == null || held.isEmpty) return true;
    var growth = 0.0;
    final now = <_HeldEnd>[];
    for (final end in held) {
      final extent = _extentNow(end.end, box: end.box, layOut: true);
      if (extent == null) continue;
      growth += extent - end.extent;
      now.add(_HeldEnd(end.end, box: end.box, extent: extent));
    }
    // A restart turns the end that grew in into a closing end that keeps
    // the extent it showed: that end carries the extent in.
    final firstSlot = indexOf(first);
    for (final move in _moves) {
      if (!held.any((end) => identical(end.end.record, move.record))) continue;
      for (final end in move.ends) {
        if (!move.record.handovers.contains(end.shows)) continue;
        if (held.any((was) => was.end.sameEnd(end))) continue;
        if (_slotOf(end) < firstSlot) continue;
        final extent = _extentNow(end, layOut: true);
        if (extent == null) continue;
        growth += extent;
        now.add(_HeldEnd(end, extent: extent));
      }
    }
    if (growth.abs() < precisionErrorTolerance) return true;
    final offset = start - growth;
    final placed = indexOf(first) == 0 || offset < 0 ? 0.0 : offset;
    _parentDataOf(first).layoutOffset = placed;
    final correction = placed - offset;
    if (correction.abs() < precisionErrorTolerance) return true;
    _held = now;
    geometry = SliverGeometry(scrollOffsetCorrection: correction);
    return false;
  }

  /// Notes each move of [moves] this layout lays out an end of, on top of
  /// those an earlier one did, and each laid-out grow-in's full extent.
  void _noteMoves() {
    if (_moves.isEmpty) {
      _shown = const {};
      return;
    }
    _shown = {
      for (final move in _moves)
        if (_shown.contains(move.record) ||
            move.ends.any((end) => _laidEnd(end) != null))
          move.record,
    };
    for (final move in _moves) {
      for (final end in move.ends) {
        if (end.kind != _EndKind.grow) continue;
        final full = _fullExtentOf(_laidEnd(end));
        if (full != null) move.record.itemExtent = full;
      }
    }
  }

  /// Each end, at or past the first child, of each move held ([_shown]) with
  /// an end before the first child, at its extent now.
  List<_HeldEnd> _endsToHold() {
    final first = firstChild;
    if (first == null || _moves.isEmpty) return const [];
    final firstSlot = indexOf(first);
    return [
      for (final move in _moves)
        if (_shown.contains(move.record) &&
            move.slots.any((slot) => slot < firstSlot))
          for (final end in move.ends)
            if (_slotOf(end) >= firstSlot)
              if (_extentNow(end) case final extent?)
                _HeldEnd(
                  end,
                  extent: extent,
                  box: end.record.extentOf(end) == null ? _laidEnd(end) : null,
                ),
    ];
  }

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
