/// @docImport 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/show_alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';

/// Asks the EndUser before the page around [child] closes while [controller]
/// holds unsaved changes.
///
/// A back button, the system back, Esc, and the close button, a drag, or a tap
/// outside of a modal around the guard keep the page and open one
/// [StratumAlertModal]. Leave goes on the way the EndUser asked, with the pop
/// result; Stay, Esc, back, and the alert's close button keep the page. With
/// nothing unsaved every way out works as without the guard.
///
/// Guards on one page ask once, with the text of the deepest one that has
/// unsaved changes. A back that would only close a drawer or another local
/// history entry closes it and asks nothing. Nor does it ask while something
/// else on the page refuses the pop, such as an open popover, a
/// [NavigatorPopHandler] with an inner page to leave, or a `PopScope` of
/// yours. A Leave from the first page of a nested navigator passes the guards
/// of the pages around it.
///
/// The app's own `Navigator.pop` closes the page with no alert. While changes
/// are unsaved, an iOS swipe from the screen edge moves nothing and asks
/// nothing; the page's back button asks. A null text reads the built-in one in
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
    implements PopEntry<Object?> {
  /// The frames a [NavigatorPopHandler] around needs to learn that a route
  /// inside now passes: the route's `NavigationNotification` is sent after one
  /// frame, and the handler rebuilds in the next.
  static const int _framesToHearAnInnerRoute = 2;

  /// The guards on each route, which answer a way out together.
  static final Expando<_GuardedRoute> _routes = Expando<_GuardedRoute>();

  ModalRoute<Object?>? _route;

  _GuardedRoute? _shared;

  @override
  late final _CanPop canPopNotifier = _CanPop(this);

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(canPopNotifier.changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (_shared != null && route == _route) return;
    _leaveRoute();
    _route = route;
    final shared = route == null
        ? _GuardedRoute()
        : _routes[route] ??= _GuardedRoute();
    _shared = shared..guards.add(this);
    shared.isOpen.addListener(canPopNotifier.changed);
    if (route == null) return;
    route.registerPopEntry(this);
    _hearBeforeOverlays(route);
  }

  @override
  void didUpdateWidget(UnsavedChangesGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(canPopNotifier.changed);
    widget.controller.addListener(canPopNotifier.changed);
    canPopNotifier.changed();
  }

  @override
  void dispose() {
    widget.controller.removeListener(canPopNotifier.changed);
    _leaveRoute();
    canPopNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  @override
  void onPopInvoked(bool didPop) {}

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (!didPop) _shared!.attempt(this, result);
  }

  void _leaveRoute() {
    _shared?.guards.remove(this);
    _shared?.isOpen.removeListener(canPopNotifier.changed);
    _route?.unregisterPopEntry(this);
  }

  /// Puts the back entry of the route's overlays after this one. Theirs closes
  /// an overlay as soon as it hears a refused pop, and this guard has to see
  /// that entry still refusing.
  void _hearBeforeOverlays(ModalRoute<Object?> route) {
    final back = OverlayRegistry.instance.holdBack(route);
    route
      ..unregisterPopEntry(back)
      ..registerPopEntry(back);
    OverlayRegistry.instance.releaseBack(route);
  }

  Future<bool> _ask() async {
    final labels = builtInLabelsOf(context);
    final title = widget.title ?? labels.unsavedChangesTitle;
    final description = widget.description ?? labels.unsavedChangesDescription;
    final leaveLabel = widget.leaveLabel ?? labels.unsavedChangesLeaveLabel;
    final stayLabel = widget.stayLabel ?? labels.unsavedChangesStayLabel;
    final leave = await showAlertModal<bool>(
      context,
      builder: (alert) => StratumAlertModal(
        title: title,
        description: description,
        feedbackState: FeedbackState.warning,
        primaryButton: StratumButton(
          label: leaveLabel,
          style: StratumButtonStyle.destructive,
          onPressed: () => _answer(alert, leave: true),
        ),
        secondaryButton: StratumButton(
          label: stayLabel,
          onPressed: () => _answer(alert, leave: false),
        ),
      ),
    );
    return leave ?? false;
  }

  /// Closes the alert once, however often its button is pressed.
  void _answer(BuildContext alert, {required bool leave}) {
    if (ModalRoute.of(alert)?.isCurrent ?? false) {
      Navigator.of(alert).pop(leave);
    }
  }

  /// Whether the modal layout around shows a page past its first, which makes
  /// its route refuse a pop on its own.
  bool get _isOnLaterModalPage =>
      context
          .getInheritedWidgetOfExactType<ModalLayoutScope>()
          ?.pages
          ?.canPop ??
      false;

  /// Goes on the way out the EndUser asked for, past every guard on it.
  Future<void> _goOn(Object? result) async {
    // A covered or removed page stays: a pop now would close another one.
    if (!mounted || _shared!.isOpen.value) return;
    if (!(_route?.isCurrent ?? false)) return;
    final opened = <_GuardedRoute>[];
    await _popOutward(result, opened);
    // A page something else kept asks again on the next way out.
    await WidgetsBinding.instance.endOfFrame;
    for (final shared in opened) {
      shared.isOpen.value = false;
    }
  }

  /// Pops this page, else, from the first page of a navigator, the one around
  /// it, else asks the platform to leave the app. Adds to [opened] each route
  /// whose guards it lets the pop through.
  Future<void> _popOutward(Object? result, List<_GuardedRoute> opened) async {
    var route = _route;
    while (route != null) {
      final navigator = route.navigator;
      if (!route.isCurrent || navigator == null) return;
      final shared = _routes[route];
      if (shared != null) {
        shared.isOpen.value = true;
        opened.add(shared);
      }
      await _untilReady(route);
      if (!mounted || !route.isCurrent) return;
      if (await navigator.maybePop(result) || !navigator.mounted) return;
      route = ModalRoute.of(navigator.context);
    }
    await SystemNavigator.pop();
  }

  /// Waits one frame, then more while [route] still refuses, up to
  /// [_framesToHearAnInnerRoute]; past them something else refuses.
  Future<void> _untilReady(ModalRoute<Object?> route) async {
    var frames = 0;
    do {
      await WidgetsBinding.instance.endOfFrame;
      frames++;
    } while (mounted &&
        frames < _framesToHearAnInnerRoute &&
        route.popDisposition == RoutePopDisposition.doNotPop);
  }
}

/// What the guards on one route share: one question, and one way out.
class _GuardedRoute {
  final Set<_UnsavedChangesGuardState> guards = {};

  /// Whether a Leave is going on, which every guard here lets through.
  final ValueNotifier<bool> isOpen = ValueNotifier(false);

  /// The alert's pending answer, true for leave; null while none shows.
  Future<bool>? _question;

  bool _isAttempted = false;

  /// Whether every guard here reads as passing, so that the route tells of its
  /// other entries alone.
  bool isProbing = false;

  /// Takes a refused pop, which every guard of the route hears, once. [heard]
  /// is the first to hear it.
  void attempt(_UnsavedChangesGuardState heard, Object? result) {
    if (isOpen.value || _isAttempted) return;
    _isAttempted = true;
    // Read now: an entry that hears later may stop refusing as it acts.
    final isRefusedByOthers = _isRefusedByOthers(heard);
    scheduleMicrotask(() {
      _isAttempted = false;
      if (!isRefusedByOthers) _handle(result);
    });
  }

  /// Whether the page would stay without these guards, as when a
  /// [NavigatorPopHandler] sends the back to an inner page or an overlay
  /// closes.
  bool _isRefusedByOthers(_UnsavedChangesGuardState heard) {
    final route = heard._route;
    if (route == null || heard._isOnLaterModalPage) return false;
    isProbing = true;
    final disposition = route.popDisposition;
    isProbing = false;
    return disposition == RoutePopDisposition.doNotPop;
  }

  void _handle(Object? result) {
    _UnsavedChangesGuardState? guard;
    for (final other in guards) {
      if (other.widget.controller.hasUnsavedChanges &&
          (guard == null || _depth(other) > _depth(guard))) {
        guard = other;
      }
    }
    if (guard == null) return;
    final route = guard._route;
    // An open drawer or other local history entry closes before the page.
    if (route != null && route.willHandlePopInternally) {
      if (route.isCurrent) route.navigator?.pop();
    } else {
      final asked = guard;
      unawaited(_askThen(asked, () => asked._goOn(result)));
    }
  }

  Future<void> _askThen(
    _UnsavedChangesGuardState guard,
    Future<void> Function() goOn,
  ) async {
    // A second way out tried while the alert shows gets the same answer.
    final leave = await (_question ??= guard._ask().whenComplete(
      () => _question = null,
    ));
    if (leave) await goOn();
  }

  int _depth(_UnsavedChangesGuardState guard) =>
      (guard.context as Element).depth;
}

/// Whether a guard lets its route pop, read live, so a change holds at once.
class _CanPop extends ChangeNotifier implements ValueListenable<bool> {
  new(this._guard);

  final _UnsavedChangesGuardState _guard;

  @override
  bool get value {
    final shared = _guard._shared!;
    return shared.isProbing ||
        shared.isOpen.value ||
        !_guard.widget.controller.hasUnsavedChanges;
  }

  /// Tells the route, which reports it to the system in the next frame.
  void changed() {
    notifyListeners();
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}
