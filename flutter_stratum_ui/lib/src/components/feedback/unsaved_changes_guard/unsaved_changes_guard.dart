/// @docImport 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/show_alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/leave_requests.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';

/// Asks the EndUser before the page around [child] closes while [controller]
/// holds unsaved changes.
///
/// A back button, the system back, Esc, and the close button, a drag, or a tap
/// outside of a modal around the guard keep the page and open one
/// [StratumAlertModal]. Leave goes on the way the EndUser asked, with the pop
/// result; Stay, Esc, back, and the alert's close button keep the page. With
/// nothing unsaved every way out works as without the guard. A drag down on
/// Flutter's `showCupertinoSheet` closes it unasked, unless its `enableDrag` is
/// false.
///
/// It sits inside a page, below the app's [Navigator]. Put it around a scroll
/// view, never in an item of a lazy list: one scrolled away guards nothing.
///
/// On the web, closing or reloading the tab, or going to another site, shows
/// the browser's own question while there are unsaved changes; its text is
/// fixed, and some phone browsers close with none.
///
/// On a desktop, closing the last window of the app, or quitting it on macOS,
/// keeps the app and opens the alert; Leave closes the app. The red button of a
/// macOS window asks only with lines in the app's runner, which the setup guide
/// of the package's usage skill gives.
///
/// Guards on one page ask once, with the text of the deepest one that has
/// unsaved changes. A back that would only close a drawer or another local
/// history entry closes it and asks nothing. Nor does it ask while something
/// else on the page refuses the pop, such as an open popover, a
/// [NavigatorPopHandler] with an inner page to leave, or a `PopScope` of
/// yours. A way out that closes a page asks for the changes in every navigator
/// inside it too, once, and one Leave covers them all.
///
/// In a modal layout of several pages it asks only for a way out that closes
/// the page it is in: Esc and back leave a page over it with no alert, while
/// the close button, a drag, and a tap outside ask, and Leave closes the whole
/// modal. Of guards on several closing pages, one on the topmost page asks. Put
/// one guard on each page: a guard around the whole layout counts as on its
/// first page, so leaving a later page drops what was typed there unasked.
///
/// A router runs its own leave check, which this guard cannot hear: wire it to
/// [UnsavedChangesController.confirmLeave].
///
/// The app's own `Navigator.pop` closes the page with no alert, unless a
/// router's leave check runs on it. While changes are unsaved, an iOS swipe from
/// the screen edge moves nothing and asks nothing, so draw a back button on the
/// page: on iOS nothing else leaves it. A null text reads the built-in one in
/// English or Thai. It paints nothing.
///
/// ## Use when
///
/// - A form or editor page can lose what the EndUser typed when it closes
///
/// ## Don't use when
///
/// - The page saves as the EndUser types
/// - The confirm is for an action on the page, not for leaving it; use a
///   [StratumAlertModal]
class UnsavedChangesGuard extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    this.title,
    this.description,
    this.leaveLabel,
    this.stayLabel,
    required this.child,
  }) : assert(
         title != '',
         'UnsavedChangesGuard.title must not be empty; '
         'pass null for the built-in text.',
       ),
       assert(
         description != '',
         'UnsavedChangesGuard.description must not be empty; '
         'pass null for the built-in text.',
       ),
       assert(
         leaveLabel != '',
         'UnsavedChangesGuard.leaveLabel must not be empty; '
         'pass null for the built-in text.',
       ),
       assert(
         stayLabel != '',
         'UnsavedChangesGuard.stayLabel must not be empty; '
         'pass null for the built-in text.',
       );

  /// Says whether there is anything to lose.
  final UnsavedChangesController controller;

  /// The alert's question; null reads the built-in text.
  final String? title;

  /// What leaving costs; null reads the built-in text.
  final String? description;

  /// The label of the destructive button that leaves; null reads the built-in
  /// text.
  final String? leaveLabel;

  /// The label of the button that keeps the page; null reads the built-in text.
  final String? stayLabel;

  /// The page, or the part of it that holds the changes.
  final Widget child;

  @override
  State<UnsavedChangesGuard> createState() => _UnsavedChangesGuardState();
}

class _UnsavedChangesGuardState extends State<UnsavedChangesGuard>
    implements ModalPageGuard, LeaveAsker {
  /// Every route around, innermost first: closing any of them closes this too.
  List<_GuardedRoute> _routes = const [];

  /// The page this is in, null for the first, of every modal layout around.
  Map<ModalPagesController, ModalPageEntry?> _stacks = const {};

  /// The ways out, chosen by a Leave and not yet ended, that cover this guard.
  int _leaves = 0;

  static Iterable<_UnsavedChangesGuardState> _guardsOf(
    UnsavedChangesController controller,
  ) => controller.guards.cast();

  /// Asks with the alert the back of the page on top would open.
  @override
  Future<bool> confirmLeave() {
    _UnsavedChangesGuardState? from;
    for (final guard in _guardsOf(widget.controller)) {
      if (guard._pageHolder == null) continue;
      if (from == null || guard._isAskedBefore(from)) from = guard;
    }
    return from?._pageHolder?._answerRouter() ?? SynchronousFuture<bool>(true);
  }

  /// The guard the back of this guard's page would ask; null when it asks none.
  _UnsavedChangesGuardState? get _pageHolder => _routes.first.deepestHolder;

  bool get _isOnTop =>
      _routes.every((shared) => shared.route?.isCurrent ?? true);

  bool _isAskedBefore(_UnsavedChangesGuardState other) =>
      _isOnTop == other._isOnTop ? depth > other.depth : _isOnTop;

  /// [guards], and every guard that shares a controller with one of them.
  static Set<_UnsavedChangesGuardState> _covered(
    Iterable<_UnsavedChangesGuardState> guards,
  ) => {
    for (final guard in guards) ...[
      guard,
      ..._guardsOf(guard.widget.controller),
    ],
  };

  /// The alert's answer for a router's leave check. A router does not say which
  /// pages it closes, so a Leave covers every guard with changes; one frame is
  /// enough, since it goes on as soon as it hears.
  Future<bool> _answerRouter() {
    final alert = _alert();
    return alert.routerAnswer ??= alert.answer.then((leave) {
      if (leave) _coverForOneFrame(LeaveRequests.instance.askers);
      return leave;
    });
  }

  /// Covers [closing], and every guard that shares a controller with one of
  /// them, until the frame ends.
  static void _coverForOneFrame(Iterable<Object> closing) {
    final guards = _covered(closing.whereType());
    for (final guard in guards) {
      guard.letThrough(isGoingOn: true);
    }
    unawaited(
      WidgetsBinding.instance.endOfFrame.then((_) {
        for (final guard in guards) {
          guard.letThrough(isGoingOn: false);
        }
      }),
    );
  }

  /// Starts, or ends, a way out chosen by a Leave that covers this guard.
  void letThrough({required bool isGoingOn}) {
    _leaves += isGoingOn ? 1 : -1;
    _tellRoutes();
  }

  @override
  bool get holdsPage => widget.controller.hasUnsavedChanges && _leaves == 0;

  @override
  int get depth => (context as Element).depth;

  @override
  Future<bool> ask() => _alert().answer;

  @override
  void initState() {
    super.initState();
    assert(
      Navigator.maybeOf(context) != null,
      'UnsavedChangesGuard found no Navigator above it, so it could never open '
      'its alert. Put it inside a page, such as MaterialApp.home or a page of '
      'your router, not in MaterialApp.builder.',
    );
    widget.controller.guards.add(this);
    widget.controller.addListener(_heedController);
    _tellLeaveRequests();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scopes = _pageScopesAround();
    final routes = _routesAround(scopes);
    _joinStacks({
      // A guard around a whole modal layout closes with its first page.
      for (final PagedModalRoute(:pages)
          in routes.map((it) => it.route).whereType<PagedModalRoute>())
        pages: null,
      // The nearest scope of a stack is the last to set its page.
      for (final scope in scopes.reversed) scope.page.pages: scope.page.entry,
    });
    final left = _routes.where((route) => !routes.contains(route)).toList();
    final joined = routes.where((route) => !_routes.contains(route)).toList();
    _routes = routes;
    for (final route in left) {
      route.remove(this);
    }
    for (final route in joined) {
      route.add(this);
    }
  }

  @override
  void didUpdateWidget(UnsavedChangesGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_heedController);
    oldWidget.controller.guards.remove(this);
    widget.controller.guards.add(this);
    widget.controller.addListener(_heedController);
    _heedController();
  }

  // Detached while inactive: a guard taking this one's place mounts before
  // this one is disposed.
  @override
  void deactivate() {
    widget.controller.guards.remove(this);
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    widget.controller.guards.add(this);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_heedController);
    LeaveRequests.instance.remove(this);
    _joinStacks(const {});
    for (final route in _routes) {
      route.remove(this);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  void _heedController() {
    _tellLeaveRequests();
    _tellRoutes();
  }

  void _tellLeaveRequests() => widget.controller.hasUnsavedChanges
      ? LeaveRequests.instance.add(this)
      : LeaveRequests.instance.remove(this);

  void _tellRoutes() {
    if (!mounted) return;
    for (final route in _routes) {
      route.canPopNotifier.changed();
    }
  }

  /// The modal pages around, innermost first.
  List<InheritedElement> _pageScopesAround() {
    final scopes = <InheritedElement>[];
    context.visitAncestorElements((element) {
      if (element is InheritedElement &&
          element.widget is ModalPageEntryScope) {
        context.dependOnInheritedElement(element);
        scopes.add(element);
      }
      return true;
    });
    return scopes;
  }

  /// The routes around, each told which of [scopes] its navigator is in.
  List<_GuardedRoute> _routesAround(List<InheritedElement> scopes) {
    // With no route around, a modal layout drawn here still asks.
    final routes = _GuardedRoute.of(ModalRoute.of(context)).outward.toList();
    for (final shared in routes) {
      final navigator = shared.route?.navigator?.context as Element?;
      shared.pagesAround = [
        for (final scope in scopes)
          if (navigator != null && scope.depth < navigator.depth) scope.page,
      ];
    }
    return routes;
  }

  void _joinStacks(Map<ModalPagesController, ModalPageEntry?> pages) {
    for (final stack in _stacks.keys.where((it) => !pages.containsKey(it))) {
      stack
        ..removeListener(_tellRoutes)
        ..removeGuard(this);
    }
    pages.forEach((stack, page) {
      if (!_stacks.containsKey(stack)) stack.addListener(_tellRoutes);
      stack.addGuard(this, page: page);
    });
    _stacks = pages;
  }

  /// Covers what [goOn] closes before it runs, since app code that runs as it
  /// closes may ask.
  @override
  void askToLeave(
    VoidCallback goOn, {
    required Iterable<ModalPageGuard> Function() closing,
  }) => unawaited(
    askThen(() async {
      _coverForOneFrame(closing());
      goOn();
    }),
  );

  /// Runs [goOn] when the answer is to leave.
  Future<void> askThen(Future<void> Function() goOn) async {
    if (await ask()) await goOn();
  }

  /// The alert that waits for its answer, whichever guard asked, so a second
  /// way out tried meanwhile gets the same one; else a new one. It covers no
  /// guard: each way out covers what it closes.
  LeaveAlert _alert() => LeaveRequests.instance.waitingAlert ?? _ask();

  LeaveAlert _ask() {
    final texts = widget;
    final navigator = Navigator.of(context, rootNavigator: true);
    final popped = showAlertModal<bool>(
      context,
      builder: (alert) {
        final labels = builtInLabelsOf(alert);
        return StratumAlertModal(
          title: texts.title ?? labels.unsavedChangesTitle,
          description: texts.description ?? labels.unsavedChangesDescription,
          feedbackState: FeedbackState.warning,
          primaryButton: StratumButton(
            label: texts.leaveLabel ?? labels.unsavedChangesLeaveLabel,
            style: StratumButtonStyle.destructive,
            onPressed: () => _answer(alert, leave: true),
          ),
          secondaryButton: StratumButton(
            label: texts.stayLabel ?? labels.unsavedChangesStayLabel,
            onPressed: () => _answer(alert, leave: false),
          ),
        );
      },
    );
    final alert = LeaveAlert(popped: popped, gone: _goneFromTop(navigator));
    LeaveRequests.instance.alertAsked(alert);
    return alert;
  }

  /// Ends, with its pop result, once the route now on top of [navigator] left
  /// the screen, or [navigator] was taken down, even if it was never drawn.
  static Future<Object?> _goneFromTop(NavigatorState navigator) {
    late Route<Object?> top;
    // Pops nothing: the only way to read a navigator's top route.
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    return (top as TransitionRoute<Object?>).completed;
  }

  /// Closes the alert once, however often its button is pressed.
  void _answer(BuildContext alert, {required bool leave}) {
    if (ModalRoute.of(alert)?.isCurrent ?? false) {
      Navigator.of(alert).pop(leave);
    }
  }
}

/// The pop entry of one route for every guard inside it, however many
/// navigators deeper.
///
/// A route that shows a modal layout has no such entry: it asks through its
/// pages instead.
class _GuardedRoute implements PopEntry<Object?> {
  new(this.route);

  /// The one entry of [route]; a new one for null.
  factory of(ModalRoute<Object?>? route) => route == null
      ? _GuardedRoute(null)
      : _entries[route] ??= _GuardedRoute(route);

  static final Expando<_GuardedRoute> _entries = Expando<_GuardedRoute>();

  final ModalRoute<Object?>? route;

  final Set<_UnsavedChangesGuardState> guards = {};

  /// The modal pages the route's navigator is in.
  List<ModalPageEntryScope> pagesAround = const [];

  /// The deepest guard here with changes to lose.
  _UnsavedChangesGuardState? get deepestHolder {
    _UnsavedChangesGuardState? deepest;
    for (final guard in guards.where((guard) => guard.holdsPage)) {
      if (deepest == null || guard.depth > deepest.depth) deepest = guard;
    }
    return deepest;
  }

  bool _isProbing = false;
  bool _isLeaving = false;

  @override
  late final _CanPop canPopNotifier = _CanPop(this);

  /// Whether the route passes. No way out reaches one on a covered page of a
  /// modal's route, but one that closes the whole modal.
  bool get _canPop =>
      _isProbing ||
      pagesAround.any((page) => page.pages.isCovered(page.entry)) ||
      !guards.any((guard) => guard.holdsPage);

  /// This route, then each one around it, read as the walk gets there.
  Iterable<_GuardedRoute> get outward sync* {
    yield this;
    final navigator = route?.navigator;
    final around = navigator == null ? null : ModalRoute.of(navigator.context);
    if (around != null) yield* _GuardedRoute.of(around).outward;
  }

  void add(_UnsavedChangesGuardState guard) {
    final route = this.route;
    if (guards.isEmpty && route != null && route is! PagedModalRoute) {
      route.registerPopEntry(this);
      _hearBeforeOverlays(route);
    }
    guards.add(guard);
    canPopNotifier.changed();
  }

  void remove(_UnsavedChangesGuardState guard) {
    guards.remove(guard);
    if (guards.isEmpty) route?.unregisterPopEntry(this);
    canPopNotifier.changed();
  }

  /// Puts the back entry of the route's overlays after this one. Theirs closes
  /// an overlay as soon as it hears a refused pop, and this entry has to see
  /// that one still refusing.
  void _hearBeforeOverlays(ModalRoute<Object?> route) {
    final back = OverlayRegistry.instance.holdBack(route);
    route
      ..unregisterPopEntry(back)
      ..registerPopEntry(back);
    OverlayRegistry.instance.releaseBack(route);
  }

  @override
  void onPopInvoked(bool didPop) {}

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (didPop || _isRefusedByOthers) return;
    final asked = deepestHolder;
    if (asked == null) return;
    final route = this.route!;
    // An open drawer or other local history entry closes before the page.
    if (route.willHandlePopInternally) return route.navigator?.pop();
    final closing = outward
        .map((shared) => shared.route)
        .whereType<PagedModalRoute>()
        .where((modal) => modal.pages.isClosingWhole)
        .firstOrNull;
    unawaited(asked.askThen(() => _leave(result, closing: closing)));
  }

  /// Goes on the way out of this route that the EndUser asked for, past every
  /// guard it closes; a [closing] modal around closes with all its pages.
  Future<void> _leave(
    Object? result, {
    required PagedModalRoute? closing,
  }) async {
    if (_isLeaving) return;
    _isLeaving = true;
    final covered = <_UnsavedChangesGuardState>{};
    try {
      await _popOutward(result, covered, closing: closing);
    } finally {
      // A page something else kept, or whose app threw, asks again next time.
      await WidgetsBinding.instance.endOfFrame;
      _isLeaving = false;
      for (final guard in covered) {
        guard.letThrough(isGoingOn: false);
      }
    }
  }

  /// Pops this route, else, from the first page of a navigator, the one around
  /// it, else asks the platform to leave the app. Lets through, and adds to
  /// [covered], every guard inside each route it pops and every guard that
  /// shares a controller with one of them.
  Future<void> _popOutward(
    Object? result,
    Set<_UnsavedChangesGuardState> covered, {
    required PagedModalRoute? closing,
  }) async {
    final inside = <_UnsavedChangesGuardState>{};
    for (final shared in outward) {
      final route = shared.route!;
      final navigator = route.navigator;
      // A covered or removed page stays: a pop now would close another one.
      if (!route.isCurrent || navigator == null) return;
      inside.addAll(shared.guards);
      for (final guard in _UnsavedChangesGuardState._covered(shared.guards)) {
        if (covered.add(guard)) guard.letThrough(isGoingOn: true);
      }
      // Two frames: a NavigatorPopHandler here, around another navigator than
      // the asked one, hears after the first that its route now passes, and
      // rebuilds in the second.
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
      // The app took down all that this Leave would lose, so it moved on.
      final isMoot = inside.isNotEmpty && !inside.any((guard) => guard.mounted);
      if (isMoot || !route.isCurrent) return;
      if (closing != null && identical(route, closing)) {
        return closing.closeWhole();
      }
      // The result is the asked page's; a route around takes another type.
      final handedOn = identical(shared, this) ? result : null;
      if (await navigator.maybePop(handedOn) || !navigator.mounted) return;
    }
    LeaveRequests.instance.leaveGiven();
    // Not awaited: a browser that goes back out of the app never replies.
    unawaited(SystemNavigator.pop());
  }

  /// Whether the page would stay without these guards, as when a
  /// [NavigatorPopHandler] sends the back to an inner page or an overlay
  /// closes.
  bool get _isRefusedByOthers {
    _isProbing = true;
    try {
      return route!.popDisposition == RoutePopDisposition.doNotPop;
    } finally {
      _isProbing = false;
    }
  }
}

extension on InheritedElement {
  ModalPageEntryScope get page => widget as ModalPageEntryScope;
}

/// Whether a route's guards let it pop, read live, so a change holds at once.
class _CanPop extends ChangeNotifier implements ValueListenable<bool> {
  new(this._shared);

  final _GuardedRoute _shared;

  @override
  bool get value => _shared._canPop;

  /// Tells the route, which reports it to the system in the next frame.
  void changed() {
    notifyListeners();
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}
