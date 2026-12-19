part of '../reorderable_list_view_layout.dart';

/// The motion of one item key: one controller and one curve that run every
/// end the key's calls animate, so the ends of a key never run on different
/// phases. A call that meets a running record freezes each end at what it
/// shows and restarts the controller ([_ReorderableBodyState._restart]).
class _KeyMotion {
  new(this.controller, this.curved);

  final AnimationController controller;
  final CurvedAnimation curved;

  /// Whether its item takes its full extent at once and only fades in, as
  /// an insert before the laid-out range does.
  bool fullExtent = false;

  /// Whether it grows in an item a `moveItem` call moved.
  bool moves = false;

  /// Whether that call moved the item to a later index.
  bool movedDown = false;

  /// Whether the key's item grows in at its data slot.
  bool grows = true;

  /// The item's index in the current data, which each call shifts; null
  /// before the build that settles its insert, or once a call takes it out.
  _DataIndex? dataAt;

  /// The slots the key's calls left, each closing over the motion from its
  /// start extent, which is its exit's `size` along the main axis.
  final List<_Exit> closing = [];

  /// Whether a closing end sits at the old slot of a key the list never
  /// laid out. It is never laid out; [unlaidShare] of [itemExtent] is its
  /// start extent.
  bool closesUnlaid = false;

  /// Whether the unlaid closing end sits before every slot, as the old slot
  /// of an item moved down does, else past the last.
  bool unlaidBefore = false;

  /// The share of [itemExtent] the unlaid closing end starts from.
  double unlaidShare = 0;

  /// The closing ends restarts turned the grow-in into, an exit or
  /// [unlaidEnd], each taking the extent its grow-in showed. The sliver
  /// clears it once a layout joins those ends to its hold, which a layout a
  /// scroll correction cuts short before then does not.
  final Set<Object> handovers = Set.identity();

  /// Notes [end], when there is one, as a closing end a restart turned the
  /// grow-in into.
  void handOver(Object? end) {
    if (end != null) handovers.add(end);
  }

  /// Whether a `moveItem` call reached the record since the list's sliver
  /// last took the ends of its calls on ([_RenderSlotList]).
  bool called = false;

  /// What the sliver names the unlaid closing end by.
  final Object unlaidEnd = Object();

  /// The item's full main-axis extent from its last layout; null until a
  /// layout or a box tells.
  double? itemExtent;

  /// Whether the list sizes the grow-in; false when a caller transition
  /// does, which only its laid-out child tells. Set by each build.
  bool sizedByList = true;

  /// Whether a closing or unlaid end holds room; false for a gap that takes
  /// none ([_Hang]). Set by each build.
  bool takesRoom = true;

  /// Whether the motion sizes at once: the grow-in takes its full extent
  /// and each closing gap holds none. Set by each build.
  bool jumps = false;

  /// The opacity the grow-in fade starts from.
  double fadeFrom = 0;

  /// The grow-in fade, from [fadeFrom] to 1 as [curved] runs.
  Animation<double> get fade => curved.drive(Tween(begin: fadeFrom, end: 1));

  /// The main-axis extent [end] takes now: the one formula the sliver, its
  /// hold, and its debug assert read. Null when it is not known: [itemExtent]
  /// unset, or a caller transition sizes a grow-in, which only its laid-out
  /// child tells.
  double? extentOf(_MoveEnd end) {
    final c = math.max(curved.value, 0.0);
    final full = itemExtent;
    switch (end.kind) {
      case _EndKind.closing:
        if (!takesRoom || jumps) return 0;
        final size = end.exit?.size;
        if (size == null) return null;
        return end.mainOf(size) * (1 - c);
      case _EndKind.unlaid:
        if (full == null) return null;
        if (!takesRoom) return 0;
        return full * unlaidShare * (1 - c);
      case _EndKind.grow:
        if (full == null || !sizedByList) return null;
        return fullExtent || jumps ? full : full * c;
    }
  }

  /// The edge of a moved item's slot that holds still while it grows in
  /// ([_RenderSlotList]); null for any other motion.
  _HeldEdge? get heldEdge {
    if (!moves) return null;
    return movedDown ? _HeldEdge.end : _HeldEdge.start;
  }

  /// The size its item takes coming in: a full-extent item holds its whole
  /// extent and only fades, any other follows [curved].
  Animation<double> get size => fullExtent ? kAlwaysCompleteAnimation : curved;

  /// The leaving copy a `removeItem` call made of the key's item, which runs
  /// on this record; null while the item is in the data.
  _Exit? leaving;

  /// The share of its full size the leaving copy shows at the call.
  double leaveFrom = 1;

  /// The share of a full removal run the leaving copy closes: 1 when it
  /// starts whole or its share is unknown, else the progress the motion had
  /// made, which a reverse run from there takes.
  double leaveRun = 1;

  /// The opacity the leaving copy shows at the call.
  double leaveFadeFrom = 1;

  /// The leaving copy's size share, from [leaveFrom] to 0 as [curved] runs.
  Animation<double> get leavingSize =>
      curved.drive(Tween(begin: leaveFrom, end: 0));

  /// The leaving copy's opacity, from [leaveFadeFrom] to 0 as [curved] runs.
  Animation<double> get leavingFade =>
      curved.drive(Tween(begin: leaveFadeFrom, end: 0));

  /// The status listener of the reveal that waits for this motion to
  /// complete, so every path that ends the motion early can take it off.
  AnimationStatusListener? grown;

  /// Takes [grown] off this motion's controller, if one is still on.
  void dropGrown() {
    final listener = grown;
    if (listener == null) return;
    controller.removeStatusListener(listener);
    grown = null;
  }

  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    dropGrown();
    curved.dispose();
    controller.dispose();
  }
}
