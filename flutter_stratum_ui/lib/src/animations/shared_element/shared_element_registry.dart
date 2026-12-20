import 'dart:ui' as ui show FlutterView;

import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Pairs the mounted [SharedElement]s that share a tag, whatever navigator
/// each page sits under.
@internal
class SharedElementRegistry {
  new _();

  /// The one registry of the app; a state pairs only within its own view.
  static final SharedElementRegistry instance = SharedElementRegistry._();

  final Map<Object, Set<SharedElementState>> _byTag = {};
  final Map<SharedElementState, Object> _tagOf = {};
  final Map<ui.FlutterView?, Set<Object>> _inFlight = {};

  /// Whether an element of [tag] is in flight in [view].
  bool isInFlight(Object tag, ui.FlutterView? view) =>
      _inFlight[view]?.contains(tag) ?? false;

  /// Marks [tag] as in flight in [view], so no second flight starts for it
  /// there.
  void beginFlight(Object tag, ui.FlutterView? view) =>
      (_inFlight[view] ??= {}).add(tag);

  /// Marks [tag] as no longer in flight in [view].
  void endFlight(Object tag, ui.FlutterView? view) {
    final tags = _inFlight[view];
    if (tags == null) return;
    tags.remove(tag);
    if (tags.isEmpty) _inFlight.remove(view);
  }

  /// Forgets every element and every flight, so a test starts from none.
  @visibleForTesting
  void reset() {
    _byTag.clear();
    _tagOf.clear();
    _inFlight.clear();
  }

  /// Adds [state] under its current tag.
  void register(SharedElementState state) {
    _tagOf[state] = state.tag;
    (_byTag[state.tag] ??= {}).add(state);
  }

  /// Removes [state] from the tag it was registered under.
  void unregister(SharedElementState state) {
    final tag = _tagOf.remove(state);
    if (tag == null) return;
    final states = _byTag[tag];
    if (states == null) return;
    states.remove(state);
    if (states.isEmpty) _byTag.remove(tag);
  }

  /// The topmost painted element of [tag] that is on screen, on another
  /// route of [destination]'s view, and not already flying; null when none,
  /// and while [tag] is in flight.
  SharedElementState? sourceFor(Object tag, ModalRoute<Object?> destination) {
    final navigator = destination.navigator;
    final view = navigator == null ? null : View.maybeOf(navigator.context);
    if (isInFlight(tag, view)) return null;
    final shown = [
      for (final state in _candidates(tag, destination, view))
        if (state.isOnScreen) state,
    ];
    assert(
      _hasOnePerRoute(tag, shown),
      'Two shown elements on one route share the tag $tag.',
    );
    SharedElementState? found;
    for (final state in shown) {
      final current = found;
      if (current == null || _isAbove(state, current)) found = state;
    }
    return found;
  }

  /// Throws when two of [shown] sit on one route, since a flight could not
  /// tell which one the user meant; a debug build only, as `Hero` does.
  bool _hasOnePerRoute(Object tag, List<SharedElementState> shown) {
    final routes = <ModalRoute<Object?>?>{};
    for (final state in shown) {
      if (routes.add(state.route)) continue;
      throw FlutterError.fromParts([
        ErrorSummary(
          'Two SharedElements on one route share the tag $tag and both show.',
        ),
        ErrorDescription(
          'A flight leaves from one element per route, so a tag must be '
          'unique among the elements a route shows.',
        ),
      ]);
    }
    return true;
  }

  Iterable<SharedElementState> _candidates(
    Object tag,
    ModalRoute<Object?> destination,
    ui.FlutterView? view,
  ) {
    return (_byTag[tag] ?? const <SharedElementState>{}).where(
      (state) =>
          !state.isUnder(destination) &&
          state.view == view &&
          state.flight == null,
    );
  }

  /// Whether [a] paints over [b], by the order of the first container that
  /// holds both.
  bool _isAbove(SharedElementState a, SharedElementState b) {
    final boxA = a.renderBox;
    final boxB = b.renderBox;
    if (boxA == null || boxB == null) return false;
    final chainA = _chainOf(boxA);
    final chainB = _chainOf(boxB);
    for (final ancestor in chainA) {
      if (!chainB.contains(ancestor)) continue;
      final indexA = chainA.indexOf(ancestor);
      final indexB = chainB.indexOf(ancestor);
      if (indexA == 0 || indexB == 0) return false;
      final childA = chainA[indexA - 1];
      final childB = chainB[indexB - 1];
      var isAfter = false;
      var isSeenB = false;
      ancestor.visitChildren((child) {
        if (identical(child, childB)) isSeenB = true;
        if (identical(child, childA)) isAfter = isSeenB;
      });
      return isAfter;
    }
    return false;
  }

  /// [box] and its ancestors, nearest first.
  List<RenderObject> _chainOf(RenderObject box) {
    final chain = <RenderObject>[];
    for (RenderObject? node = box; node != null; node = node.parent) {
      chain.add(node);
    }
    return chain;
  }
}
