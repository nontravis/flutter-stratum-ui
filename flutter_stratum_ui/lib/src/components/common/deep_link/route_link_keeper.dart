import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Keeps the route link the platform pushes while a Stratum layer hides the
/// app's routes, and reports it handled so the app's router never sees it.
///
/// - A layer calls [hold] when it starts hiding the routes and releases the
///   hold when it stops; with no hold standing, [didPushRouteInformation]
///   returns false and the push reaches the app as before.
/// - Only the last kept link is held; an earlier one is dropped.
/// - The last release with a handover replays the kept link as a platform
///   push on the frame that follows, so every router receives it the way it
///   receives any link; a link that reaches the routes before that frame wins
///   and the replay is skipped.
/// - The keeper registers at the first [hold] and stays registered for the
///   process, so it sits ahead of every `Router` the app mounts later. A
///   `Router` mounted before that first hold registered ahead of it and would
///   claim the push first; an app with only the update gate still works,
///   because the gate's full screen removes that `Router`, and its observer
///   with it, while the hold stands.
/// - An observer registered ahead of the keeper that claims every push hides
///   the link from it.
/// - [pendingHandover] lets a layer that shows something over the routes wait
///   for the handover of any other layer first. It covers the frames the
///   replay needs; a router whose redirect takes longer than those can still
///   replace its pages after a dialog opened over them.
@internal
final class RouteLinkKeeper with WidgetsBindingObserver {
  new _();

  /// The keeper every hiding layer of the process shares.
  static final RouteLinkKeeper instance = RouteLinkKeeper._();

  final Set<RouteLinkHold> _holds = {};
  RouteInformation? _kept;
  bool _registered = false;

  /// Names the latest replay; any push the platform makes, kept or not, or a
  /// later replay, outdates the one waiting for its frame.
  int _replayId = 0;

  Future<void>? _pendingHandover;

  /// Whether a hold stands.
  bool get isKeeping => _holds.isNotEmpty;

  /// The replay a release started, until the frame that builds the router's
  /// response to it has passed; null when none runs.
  Future<void>? get pendingHandover => _pendingHandover;

  /// The link kept for the routes, or null.
  RouteInformation? get kept => _kept;

  /// Starts hiding the routes until the returned hold is released.
  RouteLinkHold hold() {
    if (!_registered) {
      _registered = true;
      WidgetsBinding.instance.addObserver(this);
    }
    final hold = RouteLinkHold._(this);
    _holds.add(hold);
    return hold;
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) {
    _replayId++;
    if (!isKeeping) return Future.syncValue(false);
    _kept = routeInformation;
    return Future.syncValue(true);
  }

  Future<void> _release(RouteLinkHold hold, {required bool handOver}) {
    if (!_holds.remove(hold) || isKeeping) return Future.syncValue(null);
    final kept = _kept;
    _kept = null;
    if (!handOver || kept == null) return Future.syncValue(null);
    final replay = _replay(kept);
    _pendingHandover = replay;
    unawaited(
      replay.whenComplete(() {
        if (identical(_pendingHandover, replay)) _pendingHandover = null;
      }),
    );
    return replay;
  }

  /// Pushes [link] to the routes on the next frame, then waits for the frame
  /// that builds the router's response to it.
  Future<void> _replay(RouteInformation link) async {
    final binding = SchedulerBinding.instance;
    final id = ++_replayId;
    final replayed = Completer<void>();
    binding
      ..addPostFrameCallback((_) {
        if (id == _replayId) _push(link);
        replayed.complete();
      })
      // A post-frame callback schedules no frame; with no exit animation
      // running, none would come.
      ..ensureVisualUpdate();
    await replayed.future;
    await binding.endOfFrame;
    await binding.endOfFrame;
  }

  void _push(RouteInformation link) {
    ui.channelBuffers.push(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', {
          'location': link.uri.toString(),
          'state': link.state,
        }),
      ),
      (_) {},
    );
  }

  /// Releases every hold, drops the kept link, and leaves the binding's
  /// observers.
  @visibleForTesting
  void resetForTest() {
    _holds.clear();
    _kept = null;
    _pendingHandover = null;
    _replayId++;
    if (!_registered) return;
    _registered = false;
    WidgetsBinding.instance.removeObserver(this);
  }
}

/// One layer's claim on [RouteLinkKeeper]; the keeper keeps links until every
/// hold is released.
@internal
final class RouteLinkHold {
  new _(this._keeper);

  final RouteLinkKeeper _keeper;

  /// Ends this hold; a second call does nothing.
  ///
  /// With [handOver] false, the last release drops the kept link; with it
  /// true, the last release replays the link to the routes. The returned
  /// future completes after the frame that builds the router's response to
  /// the replay, so a caller may show a dialog over the routes right after.
  Future<void> release({required bool handOver}) =>
      _keeper._release(this, handOver: handOver);
}
