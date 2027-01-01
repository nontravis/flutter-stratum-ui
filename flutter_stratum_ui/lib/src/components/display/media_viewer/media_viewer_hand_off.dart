import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/painting.dart' show Offset;

/// What a page may ask of the viewer's one paging swipe.
///
/// The swipe hears every finger, pan, and wheel over the viewer by itself, and
/// lets any part under them take its own; a page speaks up only for what its
/// own gestures won.
abstract interface class MediaViewerHandOff {
  /// Whether the viewer stands in a route of its own; false in a page that
  /// scrolls, which keeps its Tab, wheel, and vertical drag.
  bool get standsAlone;

  /// Whether the pager sits off its page, so the whole drag moves it back.
  bool get isDisplaced;

  /// Whether the viewer heads to another item than the one in view, whose zoom
  /// then no longer keeps a swipe.
  bool get isLeaving;

  /// Hands over the finger, mouse, or trackpad pan [pointer], which won a
  /// sideways drag on an item at 1×, until it lifts, whatever becomes of the
  /// page meanwhile.
  ///
  /// Its travel counts from the global place [from], where a pinch left it, and
  /// from its press by default.
  void take(int pointer, {Offset? from});

  /// Notes that a drag of the viewer's own took the mouse press [pointer], so
  /// the page hears no tap though it may still be a click.
  void takePress(int pointer);

  /// Keeps the press [pointer] from being a click on the page, as one that
  /// stops a fling is none.
  void refuseClick(int pointer);

  /// Whether the page reads the click of the mouse press [pointer] itself, as a
  /// drag of the viewer's own took it.
  bool leavesClick(int pointer);

  /// Leaves a light flick of the trackpad pan [pointer], told as it lands, to a
  /// part under it that scrolls sideways: too short a pan for that part to win
  /// is still its own.
  void leaveLightFlick(int pointer);

  /// Keeps every finger, pan, and wheel from paging and closing while a drag of
  /// [control] runs, from [isOn] true until it is false. What moved the pager
  /// goes back.
  void holdFor(Object control, {required bool isOn});

  /// Shows the item the viewer heads to at once, as a command for the item in
  /// view is meant for the one the controls name.
  void land();

  /// Moves the pager by [dx], the part of a drag's horizontal distance on the
  /// screen that a zoomed item cannot pan at its bound, and returns the part
  /// of [dx] it did not use, as the pager never crosses its page back to the
  /// far side, its first and last page, or the page beside it.
  double drag(double dx);

  /// Settles the pager, as a drag of a zoomed item ends at [velocityX] logical
  /// px per second, or as a second finger ends a drag that was handed over.
  void release(double velocityX);

  /// Whether the wheel [event] pages, by the way its swipe or turn moves, and
  /// so no scroll may take it.
  bool isSideways(PointerScrollEvent event);

  /// Takes the wheel [event] before a scroll under the pointer can; not one
  /// that a page around the viewer scrolls by.
  void claim(PointerScrollEvent event);

  /// Notes that the item zoomed, panned, or scrolled by the wheel [event], so
  /// the turn or swipe it belongs to pages nothing.
  void hold(PointerScrollEvent event);
}
