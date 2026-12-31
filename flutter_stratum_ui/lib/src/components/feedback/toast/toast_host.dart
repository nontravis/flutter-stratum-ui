import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/primary_key.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/loading_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/model/responsive/responsive.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_close_timer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_content_change.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_live_region.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_placement.dart'
    show defaultToastPlacement, toastManagerKey;
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_request.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:toastification/toastification.dart'
    show
        ToastificationCallbacks,
        ToastificationConfig,
        ToastificationConfigProvider,
        ToastificationItem,
        ToastificationWrapper,
        toastification;

/// [kind]'s accessible name: [kindLabels]'s entry for [kind] when it holds
/// one, else the built-in name, the same name the host's announcement and the
/// plain look's icon both show; null with no [kind].
String? _kindLabel(
  BuildContext context,
  FeedbackState? kind,
  Map<FeedbackState, String>? kindLabels,
) {
  if (kind == null) return null;
  final override = kindLabels?[kind];
  if (override != null) return override;
  final labels = builtInLabelsOf(context);
  return switch (kind) {
    FeedbackState.positive => labels.noticePositiveLabel,
    FeedbackState.negative => labels.noticeNegativeLabel,
    FeedbackState.warning => labels.noticeWarningLabel,
    FeedbackState.info => labels.noticeInfoLabel,
  };
}

/// Whether the primary key is command on [defaultTargetPlatform], which is
/// where F8 is a media key, so the host shortcut's default order puts
/// Option+T first.
bool get _appleTargetPlatform => primaryIsCommand(defaultTargetPlatform);

/// `focusShortcuts`'s default order: Option+T then F8 on macOS and iOS,
/// F8 then Alt+T on every other platform.
List<SingleActivator> _defaultFocusShortcuts() {
  const optionT = SingleActivator(LogicalKeyboardKey.keyT, alt: true);
  const f8 = SingleActivator(LogicalKeyboardKey.f8);
  return _appleTargetPlatform ? [optionT, f8] : [f8, optionT];
}

/// [activator]'s name for the built-in hint: its modifiers then its key,
/// joined by `+`, Alt written Option on macOS and iOS.
String _shortcutKeyName(SingleActivator activator) {
  final parts = [
    if (activator.control) 'Ctrl',
    if (activator.alt && _appleTargetPlatform) 'Option',
    if (activator.alt && !_appleTargetPlatform) 'Alt',
    if (activator.meta) 'Meta',
    if (activator.shift) 'Shift',
    activator.trigger.keyLabel,
  ];
  return parts.join('+');
}

/// The host shortcut's intent: move focus into the newest notice on
/// screen.
class _FocusNewestNoticeIntent extends Intent {
  const new();
}

/// [notice]'s first descendant in its [FocusTraversalPolicy]'s order, or
/// null when it holds none: generic over whatever look rendered it, plain
/// or an app `builder`.
FocusNode? _firstTraversableDescendant(FocusNode notice) {
  // Tree order is the order the nodes attached, which an update that adds a
  // control leaves behind the drawn one.
  final nodes = notice.traversalDescendants.toList();
  if (nodes.length < 2) return nodes.firstOrNull;
  final policy = FocusTraversalGroup.maybeOfNode(nodes.first);
  if (policy == null) return nodes.first;
  // ignore: invalid_use_of_protected_member, the only way to read the order Tab follows
  return policy.sortDescendants(nodes, nodes.first).first;
}

/// The first traversable descendant of the newest [showOrder] entry whose
/// notice [tracking] holds a node for and that holds one, or null while
/// none does: [showOrder] is [StratumToastHostState._present]'s own call
/// order, never the order a notice's widget happened to mount, since
/// `toastification`'s `AnimatedList` always inserts the newest at index 0
/// and builds children in ascending index order, so a mount-order list
/// picks the oldest, not the newest, once two notices show inside the
/// same frame.
FocusNode? _newestFocusableControl(
  Iterable<ToastificationItem> showOrder,
  Map<ToastificationItem, FocusNode> tracking,
) {
  for (final item in showOrder.toList().reversed) {
    final notice = tracking[item];
    final control = notice == null ? null : _firstTraversableDescendant(notice);
    if (control != null) return control;
  }
  return null;
}

/// Invokes [_FocusNewestNoticeIntent]: requests focus on the first
/// traversable descendant of the newest open notice that holds one,
/// whatever look built it; disabled while no open notice holds one, so the
/// shortcut manager passes the key on to an outer handler.
class _FocusNewestNoticeAction extends Action<_FocusNewestNoticeIntent> {
  new(this._host);

  final StratumToastHostState _host;

  FocusNode? get _target =>
      _newestFocusableControl(_host._open.keys, _host._noticeTrackingNodes);

  @override
  bool get isActionEnabled => _target != null;

  @override
  bool invoke(_FocusNewestNoticeIntent intent) {
    final target = _target;
    target?.requestFocus();
    return target != null;
  }

  @override
  KeyEventResult toKeyEventResult(
    _FocusNewestNoticeIntent intent,
    covariant Object? invokeResult,
  ) => invokeResult == true ? KeyEventResult.handled : KeyEventResult.ignored;
}

/// Places one notice host above the app's navigator, in
/// `MaterialApp.builder`, and shows every notice of every
/// `context.showToast` call under it.
///
/// One solid notice shows at a time, each further one queued in call
/// order; float notices stack up to 3 per corner, a fourth closing that
/// corner's oldest. A solid notice spans the full screen width, its fill
/// under the status bar or home indicator and its content padded by that
/// inset.
///
/// Mount ONE root host per process: `toastification` keeps one wrapper
/// `GlobalKey` and one manager per alignment for the whole process, so a
/// second root host, in another view or window, draws its notices into
/// the first one's navigator; a debug build throws on it. A host nested
/// under another reuses the outer one's wrapper. An app that already
/// wraps its root in a `ToastificationWrapper` keeps it, and the host adds
/// none.
class StratumToastHost extends StatefulWidget {
  const new({
    super.key,
    required this.child,
    this.builder,
    this.closeButtonLabel,
    this.kindLabels,
    this.focusShortcuts,
    this.focusShortcutHint,
  }) : assert(
         closeButtonLabel != '',
         'StratumToastHost.closeButtonLabel must not be empty; pass null for '
         'the built-in label.',
       ),
       assert(
         focusShortcutHint != '',
         'StratumToastHost.focusShortcutHint must not be empty; pass null for '
         'the built-in hint.',
       );

  final Widget child;

  /// The app's own look for every notice, replacing the plain look only:
  /// placement, queue, timers, close paths, and the announcement stay the
  /// host's.
  final StratumToastBuilder? builder;

  /// Replaces the built-in close button label in the announcement and the
  /// close button's accessible name; null keeps the built-in label. An empty
  /// string asserts in debug builds.
  final String? closeButtonLabel;

  /// Replaces the built-in kind name per [FeedbackState] in the announcement
  /// and the icon's accessible name; a kind missing from the map, or a
  /// null [kindLabels], keeps that kind's built-in name. An empty name asserts
  /// in debug builds.
  final Map<FeedbackState, String>? kindLabels;

  /// The keys that move focus into the newest notice on screen, null
  /// keeping the platform-ordered default (Option+T then F8 on macOS and
  /// iOS, F8 then Alt+T elsewhere); an empty list turns the shortcut off
  /// and drops the hint from the announcement.
  final List<SingleActivator>? focusShortcuts;

  /// Replaces the built-in shortcut hint in the announcement, which otherwise
  /// names the first `focusShortcuts` entry; null keeps the built-in hint. An
  /// empty string asserts in debug builds.
  final String? focusShortcutHint;

  /// The host state above [context], or the `FlutterError` of a tree with
  /// none.
  ///
  /// Reads through `getInheritedWidgetOfExactType`, so a call from an
  /// event handler registers no rebuild tie to the host.
  static StratumToastHostState of(BuildContext context) {
    final host = maybeOf(context);
    if (host == null) {
      throw FlutterError(
        'No StratumToastHost found in context.\n'
        'Place one above the caller, e.g. '
        'MaterialApp(builder: (context, child) => '
        'StratumToastHost(child: child!)).',
      );
    }
    return host;
  }

  /// The host state above [context], or null when none sits above it.
  ///
  /// Lets a caller check for a host before a `showToast` call, so a missing
  /// host never reaches [of]'s `FlutterError`.
  @internal
  static StratumToastHostState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_StratumToastHostScope>()?.host;

  @override
  State<StratumToastHost> createState() => StratumToastHostState();
}

/// The host's state: the solid queue, the float stacks, and the show
/// call into `toastification` at the placement's manager key.
class StratumToastHostState extends State<StratumToastHost> {
  /// The show context below the float config; float notices read it.
  final GlobalKey _floatKey = GlobalKey(debugLabel: 'StratumToastHost.float');

  /// The show context below the solid config; solid notices read it.
  final GlobalKey _solidKey = GlobalKey(debugLabel: 'StratumToastHost.solid');

  /// What reads a notice aloud on Android, over the host's child.
  final GlobalKey<ToastLiveRegionState> _liveRegionKey = GlobalKey(
    debugLabel: 'StratumToastHost.liveRegion',
  );

  /// Solid notices waiting for the one on screen to close, in call order.
  final List<_HeldNotice> _solidQueue = [];

  /// Whether a solid notice holds the solid slot: from its show until it
  /// closes with no solid notice queued behind it, the slot passing
  /// straight to the next queued one otherwise.
  bool _solidShowing = false;

  /// Every open notice, shown and not yet closed, in true show order: the
  /// order [_present] ran, never a queued one, and never the order its
  /// widget happened to mount.
  ///
  /// [_closed] is the one transition out of it.
  final Map<ToastificationItem, _OpenNotice> _open = {};

  /// Each float alignment's peek stack, made on its first notice and kept
  /// for the host's life, so a notice leaving it still reads its last shape.
  final Map<Alignment, ToastFloatStack> _stacks = {};

  /// Each float alignment's corner item: the one `toastification` item,
  /// with no timer, that draws the whole corner, while each notice's own
  /// item keeps only its timer and draws nothing.
  final Map<Alignment, ToastificationItem> _corners = {};

  /// The items a microtask is about to dismiss, still in their manager's list.
  final Set<ToastificationItem> _leavingList = {};

  bool _disposed = false;

  /// Whether the host sits in the tree. A notice's view can build after its
  /// host left and before the host's dispose, when no lookup from the host's
  /// own contexts is legal.
  bool _isInTree = true;

  /// The window's `viewPadding` as [_viewPadding] read it last.
  EdgeInsets _lastViewPadding = EdgeInsets.zero;

  /// How many [dismissAll] calls have run: deferred work queued before the
  /// latest one never runs.
  int _dismissals = 0;

  /// Every mounted host in this process: a dispose clears the shared
  /// managers only once none is left, and a debug build throws on a second
  /// root host.
  static final Set<StratumToastHostState> _liveHosts = {};

  /// Every mounted notice's own focus-tracking node, so [_trackFocus] can
  /// tell focus inside a notice from focus outside every notice.
  final Set<FocusNode> _noticeFocusNodes = {};

  /// Each currently-mounted notice's own focus-tracking node, by its
  /// `ToastificationItem`: the host shortcut requests focus on the first
  /// traversable descendant of the newest [_open] entry that has one,
  /// whatever look built it, and [_closed] returns focus when the closing
  /// notice's node holds it.
  final Map<ToastificationItem, FocusNode> _noticeTrackingNodes = {};

  /// Where the overlay of the notices lies in the window.
  final _OverlayPlaceNotifier _overlayPlace = _OverlayPlaceNotifier();

  /// The shortcut's bound action, created once so its enabled check reads
  /// live state from this host.
  late final _FocusNewestNoticeAction _focusNewestNoticeAction =
      _FocusNewestNoticeAction(this);

  /// The most recent focus that sat outside every open notice, so a close
  /// can return focus there instead of wherever the route scope's own
  /// traversal history parks it, which drops the node Tab's `parentScope`
  /// edge unfocused on the way in.
  FocusNode? _lastFocusOutsideNotices;

  @override
  void initState() {
    super.initState();
    final othersLive = _liveHosts.isNotEmpty;
    _liveHosts.add(this);
    FocusManager.instance.addListener(_trackFocus);
    assert(() {
      // Checked once the frame ends: a host that replaces another in one
      // frame meets it here, before the old one's dispose.
      if (othersLive) {
        SchedulerBinding.instance.addPostFrameCallback(
          (_) => _debugCheckOneRootHost(),
        );
      }
      return true;
    }(), 'schedules the debug-only one-root-host check');
  }

  /// Throws while a second host with no host above it is mounted.
  void _debugCheckOneRootHost() {
    if (_disposed) return;
    final roots = _liveHosts.where(
      (host) =>
          !host._disposed &&
          host.context.findAncestorStateOfType<StratumToastHostState>() == null,
    );
    if (roots.length <= 1) return;
    throw FlutterError(
      'More than one root StratumToastHost is mounted.\n'
      'toastification keeps one wrapper GlobalKey and one manager per '
      'alignment for the whole process, so a second root host draws its '
      "notices into the first one's navigator. Keep one root "
      'StratumToastHost per process, in MaterialApp.builder.',
    );
  }

  /// Remembers [FocusManager.instance]'s primary focus whenever it sits
  /// outside every open notice, so a later manual close knows where to
  /// return it.
  void _trackFocus() {
    final current = FocusManager.instance.primaryFocus;
    if (current != null && !_insideANotice(current)) {
      _lastFocusOutsideNotices = current;
    }
  }

  void _registerNoticeFocus(ToastificationItem item, FocusNode node) {
    _noticeFocusNodes.add(node);
    _noticeTrackingNodes[item] = node;
  }

  /// Drops [node] for [item] only while it is still the one registered, so
  /// a stale state never clears a live registration.
  void _unregisterNoticeFocus(ToastificationItem item, FocusNode node) {
    _noticeFocusNodes.remove(node);
    if (identical(_noticeTrackingNodes[item], node)) {
      _noticeTrackingNodes.remove(item);
    }
  }

  /// Whether [node] sits inside any open notice's own focus-tracking node.
  bool _insideANotice(FocusNode node) =>
      _noticeFocusNodes.contains(node) ||
      node.ancestors.any(_noticeFocusNodes.contains);

  @override
  void activate() {
    super.activate();
    _isInTree = true;
  }

  @override
  void deactivate() {
    _isInTree = false;
    super.deactivate();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_trackFocus);
    for (final stack in _stacks.values) {
      stack.dispose();
    }
    _dropUnclosedItems();
    _endQueued();
    _overlayPlace.dispose();
    _liveHosts.remove(this);
    if (_liveHosts.isEmpty) {
      // WORKAROUND: toastification keeps process-wide managers keyed by
      // alignment, each holding its overlay entry and the running close
      // timers, so they outlive any host and fail the test teardown; remove
      // when a toastification release owns its managers' lifecycle.
      // ignore: invalid_use_of_visible_for_testing_member, reads toastification's process-wide managers
      for (final manager in toastification.managers.values) {
        // ignore: invalid_use_of_visible_for_testing_member, see above.
        for (final item in manager.notifications) {
          if (item.isRunning) item.stop();
        }
      }
      // ignore: invalid_use_of_visible_for_testing_member, see above.
      toastification.managers.clear();
    }
    _disposed = true;
    super.dispose();
  }

  /// Takes off the shared lists, once this frame's tree is final, this
  /// host's corner items and each notice no timer is sure to remove: a float
  /// one, whose pause at dispose never lifts, since no exit or focus change
  /// runs on unmount, one [_OpenNotice.closesWithoutHost] does not hold for,
  /// and, with the last host, every one, since that host stops all item
  /// timers.
  void _dropUnclosedItems() {
    final isLastHost = _liveHosts.length == 1;
    bool isUnclosed(_OpenNotice notice) =>
        isLastHost ||
        notice.placement is StratumToastFloat ||
        !notice.closesWithoutHost;
    final dropped = [
      ..._corners.values,
      for (final MapEntry(key: item, value: notice) in _open.entries)
        if (isUnclosed(notice)) item,
    ];
    // Read now: the last host clears the shared map right after this.
    final items = [
      for (final item in dropped)
        // ignore: invalid_use_of_visible_for_testing_member, reads toastification's process-wide managers
        (item, toastification.managers[item.alignment]),
    ];
    for (final notice in _open.values) {
      notice.cancelHostTime();
    }
    _corners.clear();
    _open.removeWhere((_, notice) => isUnclosed(notice));
    // WORKAROUND: AnimatedList's insertItem completes a zero-time insert in
    // a microtask that throws when the item already left, and a corner item
    // lands at zero time in a post-frame callback, so a dismissal in the
    // same post-frame phase waits for that microtask; remove when Flutter's
    // insertItem tolerates an item removed before its insert completes.
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => scheduleMicrotask(() {
        for (final (item, manager) in items) {
          // With every host gone, an overlay that left took its notices
          // along: a dismissal there only starts a timer nothing waits for.
          if (_liveHosts.isEmpty &&
              // ignore: invalid_use_of_visible_for_testing_member, see above.
              !(manager?.overlayEntry?.mounted ?? false)) {
            continue;
          }
          manager?.dismiss(item, showRemoveAnimation: false);
        }
      }),
    );
  }

  /// Shows [call] now, or queues it when it is a solid notice and one
  /// shows already, and returns the notice's controller.
  ///
  /// A call with no placement takes the default for the window size, and
  /// one with no size the theme's default size, both read here from the
  /// host's own context, so the caller registers no rebuild tie to the
  /// window size and a queued notice keeps the size its call saw. On a host
  /// that left the tree, nothing shows and the controller does nothing.
  StratumToastController show(StratumToastRequest call) {
    if (_disposed) {
      return StratumToastController(onUpdate: (_) {}, onClose: () {});
    }
    final held = _HeldNotice(
      call,
      call.placement ?? defaultToastPlacement(context.windowSize),
      call.size ?? _defaultSize(),
      _dismissals,
    );
    _whenOverlayIsFree(() => _show(held));
    return StratumToastController(
      onUpdate: (change) => _update(held, change),
      onClose: () => _whenOverlayIsFree(() => _closeByApp(held)),
    );
  }

  /// Whether [held] can still show or change: the host lives, no dismiss-all
  /// ran since its call, and it has not ended for good.
  bool _isLive(_HeldNotice held) =>
      !_disposed &&
      held.dismissals == _dismissals &&
      held.stage != _NoticeStage.ended;

  /// Gives [held] the content [change] makes of its newest one now, so the
  /// call made last wins, and shows it once the overlay is free.
  void _update(_HeldNotice held, ToastContentChange change) {
    if (!_isLive(held)) return;
    held.content = change(held.content);
    _whenOverlayIsFree(() => _showNewest(held));
  }

  /// Shows [held]'s newest content and starts the close time again when it is
  /// on screen. A card that shows work and is off its rest changes, and starts
  /// its close time, once it rests. One closed while busy shows as a new
  /// notice at its first content that is not busy.
  void _showNewest(_HeldNotice held) {
    if (!_isLive(held)) return;
    if (held.stage == _NoticeStage.closedWhileBusy) {
      if (held.content.isBusy) return;
      held.stage = _NoticeStage.waiting;
      _show(held);
      return;
    }
    final item = held.item;
    final notice = item == null ? null : _open[item];
    if (notice == null) return;
    // Only a card showing work owes its outcome to whether it comes to rest.
    if (notice.shown.value.isBusy && notice.swipeProgress > 0) {
      notice.isDrawDue = true;
      return;
    }
    _draw(notice);
  }

  /// Draws the newest content on [notice]'s card, announces changed words,
  /// keeps focus in the notice, and starts its close time again.
  void _draw(_OpenNotice notice) {
    if (_disposed || !identical(_open[notice.item], notice)) return;
    final held = notice.held;
    final before = notice.shown.value;
    final after = held.content;
    _keepFocus(notice);
    final comesForward = _comesForward(notice, after);
    if (comesForward) _moveToEnd(notice);
    notice
      ..isDrawDue = false
      ..shown.value = after;
    if (held.placement is StratumToastFloat) {
      final stack = _stackAt(notice.item.alignment);
      if (comesForward) {
        stack.bringToFront(notice.item);
      } else if (before != after) {
        stack.touch(notice.item);
      }
    }
    final context = switch (held.placement) {
      StratumToastSolid() => _solidKey.currentContext!,
      StratumToastFloat() => _floatKey.currentContext!,
    };
    if (before.kind != after.kind ||
        before.title != after.title ||
        before.message != after.message) {
      _announce(context, after, withHint: false);
    }
    notice.restartTime(
      _closeTimeOf(context, held.content),
      () => _closeOnTime(notice.item),
    );
  }

  /// Whether [after] is an outcome that lands behind another notice of a
  /// collapsed float stack.
  bool _comesForward(_OpenNotice notice, StratumToastRequest after) {
    if (notice.placement is! StratumToastFloat || after.isBusy) return false;
    final stack = _stackAt(notice.item.alignment);
    return !stack.expanded && (stack.depthOf(notice.item) ?? 0) > 0;
  }

  /// Makes [notice] the newest of [_open], the order the host shortcut, the
  /// eviction, and [_nearestItsEdge] read.
  void _moveToEnd(_OpenNotice notice) {
    _open
      ..remove(notice.item)
      ..[notice.item] = notice;
  }

  /// Moves focus on once the next frame has drawn [notice], when that took
  /// the focused control away: to the notice's first control, else out of the
  /// notices. A control that stays keeps focus, and so does one the app moved
  /// focus to meanwhile.
  void _keepFocus(_OpenNotice notice) {
    final tracking = _noticeTrackingNodes[notice.item];
    final focused = FocusManager.instance.primaryFocus;
    if (tracking == null || focused == null || !tracking.hasFocus) return;
    // Runs before the focus manager applies the loss, so no frame shows focus
    // outside the notice.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_disposed || !identical(_open[notice.item], notice)) return;
      final current = FocusManager.instance.primaryFocus;
      if (current != null && current != focused) return;
      if (focused.parent != null && focused.canRequestFocus) return;
      final next = _firstTraversableDescendant(tracking);
      if (next != null) {
        next.requestFocus();
        return;
      }
      _returnFocus();
    });
  }

  /// Ends [held] for the app: a queued notice leaves the queue, one on screen
  /// leaves as by its close button, and one closed while busy drops its
  /// outcome.
  void _closeByApp(_HeldNotice held) {
    if (!_isLive(held)) return;
    final item = held.item;
    if (item == null) {
      _solidQueue.remove(held);
      held.stage = _NoticeStage.ended;
      return;
    }
    _dismissWhereverAdded(item, animate: false);
    _closed(item, byApp: true);
  }

  /// Closes [item] at the end of a time the host ran, as `toastification`'s
  /// own timer closes one.
  void _closeOnTime(ToastificationItem item) {
    toastification.dismiss(item);
    _closed(item);
  }

  static Duration? _closeTimeOf(
    BuildContext context,
    StratumToastRequest request,
  ) => toastCloseTime(
    hasAction: request.hasAction,
    screenReader: MediaQuery.accessibleNavigationOf(context),
    isBusy: request.isBusy,
  );

  /// The theme's default widget size for the window, read from the host's
  /// own context, the way [show] reads the default placement.
  WidgetSize _defaultSize() => context
      .themeData(null)
      .defaultWidgetSize
      .valueForWindow(() => context.windowSize);

  /// Closes every notice at once, float and solid, shown, paused, or held,
  /// and empties the solid queue, so no queued notice ever shows; a show
  /// issued before this call that still waits for its frame never lands.
  ///
  /// Each close runs [_closed], so a notice holding focus returns it,
  /// and runs no exit animation while `context.reducesMotion` is true.
  /// With no notice showing or queued, it does nothing.
  void dismissAll() {
    if (_disposed) return;
    _dismissals++;
    _endQueued();
    final animate = !context.reducesMotion;
    for (final item in _open.keys.toList()) {
      _dismissWhereverAdded(item, animate: animate);
      _closed(item, byApp: true);
    }
    // A slot passing to a queued notice in a deferred frame callback never
    // lands now, so nothing holds the slot.
    _solidShowing = false;
  }

  /// Ends every solid notice still waiting, so none ever shows.
  void _endQueued() {
    for (final held in _solidQueue) {
      held.stage = _NoticeStage.ended;
    }
    _solidQueue.clear();
  }

  /// Dismisses [item] from `toastification` now when its manager already
  /// lists it, else once this frame's add has run, on the manager that
  /// holds it: [_closed] may retire that manager from the map first.
  // WORKAROUND: toastification adds each item in a post-frame callback and
  // dismisses only an item already in its manager's list, looked up by
  // alignment, so an item shown this frame needs its own manager after
  // the add; remove when toastification adds items synchronously.
  // WORKAROUND: AnimatedList's insertItem completes a zero-time insert in a
  // microtask that throws when the item already left, so a dismissal in the
  // post-frame phase of the add waits for that microtask; remove when
  // Flutter's insertItem tolerates an item removed before its insert
  // completes.
  void _dismissWhereverAdded(ToastificationItem item, {required bool animate}) {
    // ignore: invalid_use_of_visible_for_testing_member, reads toastification's process-wide managers
    final manager = toastification.managers[item.alignment];
    if (manager == null) return;
    void dismissOnceLanded({required bool animate}) {
      _leavingList.add(item);
      scheduleMicrotask(() {
        _leavingList.remove(item);
        manager.dismiss(item, showRemoveAnimation: animate);
      });
    }

    final scheduler = SchedulerBinding.instance;
    // ignore: invalid_use_of_visible_for_testing_member, see above.
    if (!manager.notifications.contains(item)) {
      scheduler.addPostFrameCallback((_) => dismissOnceLanded(animate: false));
    } else if (scheduler.schedulerPhase == SchedulerPhase.postFrameCallbacks) {
      dismissOnceLanded(animate: animate);
    } else {
      manager.dismiss(item, showRemoveAnimation: animate);
    }
  }

  /// Runs [work] now while the scheduler is idle or running post-frame
  /// callbacks, where an overlay insert is legal, else once this frame
  /// ends, with a frame requested so it never waits for an unrelated one.
  ///
  /// A [dismissAll] call before the deferred run voids it: all deferred work
  /// (a show, an update, a close, or a queued notice taking the solid slot)
  /// acts on a notice that call ends.
  void _whenOverlayIsFree(VoidCallback work) {
    final scheduler = SchedulerBinding.instance;
    switch (scheduler.schedulerPhase) {
      case SchedulerPhase.idle || SchedulerPhase.postFrameCallbacks:
        work();
      case SchedulerPhase.transientCallbacks ||
          SchedulerPhase.midFrameMicrotasks ||
          SchedulerPhase.persistentCallbacks:
        final dismissals = _dismissals;
        scheduler
          ..addPostFrameCallback((_) {
            if (!_disposed && dismissals == _dismissals) work();
          })
          ..ensureVisualUpdate();
    }
  }

  /// [show]'s own work, once the overlay takes an insert.
  void _show(_HeldNotice held) {
    if (!_isLive(held)) return;
    switch (held.placement) {
      case StratumToastSolid():
        if (_solidShowing) {
          _solidQueue.add(held);
          return;
        }
        _solidShowing = true;
        _present(held);
      case StratumToastFloat(:final corner):
        _present(held);
        _evictOverCap(corner);
    }
  }

  /// Hands [held] to `toastification` at its placement's manager key
  /// under the direction of the show context, so solid notices reach the
  /// solid config and float notices the float one, opens it in
  /// [_open], and announces it on show, never while queued.
  void _present(_HeldNotice held) {
    final request = held.content;
    final placement = held.placement;
    final context = switch (placement) {
      StratumToastSolid() => _solidKey.currentContext,
      StratumToastFloat() => _floatKey.currentContext,
    };
    assert(context != null, 'the host is not mounted');
    final direction = Directionality.of(context!);
    final alignment = toastManagerKey(placement, direction);
    _announce(context, request, withHint: true);
    final isFloat = placement is StratumToastFloat;
    // `toastification` builds an item only after its add, so [notice] is set.
    late final _OpenNotice notice;
    final item = toastification.showCustom(
      context: context,
      overlayState: _ownOverlay(),
      alignment: alignment,
      autoCloseDuration: _closeTimeOf(context, request),
      // A float notice's own item draws nothing, so its list motion moves
      // nothing.
      // WORKAROUND: AnimatedList's insertItem throws when an item inserted at
      // zero time leaves before its insert completes, which an eviction or a
      // dismiss-all in the insert frame does, so a float item keeps a
      // nonzero time; remove when Flutter's insertItem tolerates it.
      animationDuration: isFloat
          ? _normalDuration(context)
          : _animationDuration(context),
      animationBuilder: isFloat ? _asIs : _animate,
      // A float notice's corner item draws it, so its own item draws
      // nothing and adds no height to the list.
      builder: isFloat
          ? _drawsNothing
          : (_, item) => _HeightReporter(
              onHeight: _solidHeight.report,
              child: _ToastView(
                key: GlobalObjectKey(item),
                notice: notice,
                host: this,
              ),
            ),
      callbacks: ToastificationCallbacks(onAutoCompleteCompleted: _closed),
    );
    notice = _OpenNotice(item, held);
    _open[item] = notice;
    held
      ..item = item
      ..stage = _NoticeStage.open;
    if (isFloat) {
      _showCorner(context, alignment);
      final stack = _stackAt(alignment)
        ..add(
          item,
          isCompact: held.content.layout == StratumToastLayout.compact,
        );
      if (stack.expanded) _pause(item, _PauseReason.expanded);
    }
    // WORKAROUND: toastification queues the insert in a post-frame callback
    // without scheduling a frame; remove when it schedules one itself.
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  /// The view of the open float [item]. The global key keeps the
  /// notice's element, and every state under it, as the corner moves it.
  Widget _floatViewOf(ToastificationItem item) {
    return _ToastView(
      key: GlobalObjectKey(item),
      notice: _open[item]!,
      host: this,
    );
  }

  /// The overlay of the navigator this host wraps, so a notice sits under the
  /// host and reads the page areas and the theme the host provides.
  ///
  /// Null leaves the choice to `toastification`, which takes the nearest
  /// overlay above the host when there is one: under another host, which gives
  /// its areas there, and where the path to a navigator branches, since the
  /// first of several, as of tabs, may be a hidden one. A navigator beside
  /// other widgets is such a branch too, so there a notice may lie over its
  /// footer.
  OverlayState? _ownOverlay() {
    if (context.findAncestorStateOfType<StratumToastHostState>() != null) {
      return null;
    }
    var element = _appSubtree();
    while (element != null) {
      if (element case StatefulElement(:final NavigatorState state)) {
        return state.overlay;
      }
      final children = <Element>[];
      element.visitChildElements(children.add);
      element = children.length == 1 ? children.single : null;
    }
    return null;
  }

  /// The element of the app's own subtree, past every part of the host.
  Element? _appSubtree() {
    Element? found;
    void visit(Element element) {
      if (found != null) return;
      if (element.widget is _AppSubtree) {
        found = element;
      } else {
        element.visitChildElements(visit);
      }
    }

    context.visitChildElements(visit);
    return found;
  }

  /// Adds no motion and no layer: the corner runs every float motion.
  static Widget _asIs(
    BuildContext _,
    Animation<double> _,
    Alignment _,
    Widget child,
  ) => child;

  static Widget _drawsNothing(BuildContext _, ToastificationItem _) =>
      const SizedBox.shrink();

  /// Shows [alignment]'s corner item unless it shows already: one
  /// [ToastFloatCorner] lays out every float notice there on one timeline.
  void _showCorner(BuildContext context, Alignment alignment) {
    if (_corners.containsKey(alignment)) return;
    final stack = _stackAt(alignment);
    _corners[alignment] = toastification.showCustom(
      context: context,
      overlayState: _ownOverlay(),
      alignment: alignment,
      // Lands whole at once: the corner runs every enter itself.
      animationDuration: Duration.zero,
      animationBuilder: _asIs,
      // The global key keeps the corner's state across toastification's
      // unkeyed list slots, which shift by one each time an item lands.
      builder: (cornerContext, corner) => ToastFloatCorner(
        key: GlobalObjectKey(corner),
        stack: stack,
        atTop: alignment.y < 0,
        side: alignment.x,
        duration: cornerContext.reducesMotion
            ? Duration.zero
            : _normalDuration(cornerContext),
        viewOf: _floatViewOf,
        onEmptied: () => _retireCorner(alignment),
      ),
    );
  }

  /// Closes [alignment]'s corner item once its last notice has left, and
  /// frees its manager as [_retireManagerOf] does.
  void _retireCorner(Alignment alignment) {
    if (_disposed || _stackAt(alignment).length > 0) return;
    final corner = _corners.remove(alignment);
    if (corner == null) return;
    toastification.dismiss(corner, showRemoveAnimation: false);
    _retireManagerOf(corner);
  }

  /// Announces [request] as its kind name, its title, then its message,
  /// then, [withHint] on desktop and web only, the shortcut hint, in the app's
  /// text direction, taking no focus; a missing kind or title adds no part.
  /// Android reads it from a live region, any other platform as an
  /// announcement.
  void _announce(
    BuildContext context,
    StratumToastRequest request, {
    required bool withHint,
  }) {
    final kindName = _kindLabel(context, request.kind, widget.kindLabels);
    final hint = withHint ? _shortcutHint(context) : null;
    final announcement = [
      ?kindName,
      ?request.title,
      request.message,
      ?hint,
    ].join(', ');
    if (ToastLiveRegion.isUsed) {
      _liveRegionKey.currentState?.read(announcement);
      return;
    }
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        announcement,
        Directionality.of(context),
      ),
    );
  }

  List<SingleActivator> get _focusShortcuts =>
      widget.focusShortcuts ?? _defaultFocusShortcuts();

  /// Whether the layer a notice was last reached from still loads.
  ValueGetter<bool>? _isLoadingUnder;

  bool _isShortcut(KeyEvent event) => _focusShortcuts.any(
    (shortcut) => shortcut.accepts(event, HardwareKeyboard.instance),
  );

  /// Focuses the newest notice when [event] is the host shortcut, for a layer
  /// that keeps the key from bubbling here.
  void _reachByShortcut(KeyEvent event, ValueGetter<bool> isLoading) {
    if (_isShortcut(event) &&
        _focusNewestNoticeAction.invoke(const _FocusNewestNoticeIntent())) {
      _isLoadingUnder = isLoading;
    }
  }

  /// Whether a notice keeps [event] from the app under a loading layer.
  bool _keepsFromApp(KeyEvent event) =>
      (_isLoadingUnder?.call() ?? false) &&
      !passesFromNoticeWhileLoading(event) &&
      !_isShortcut(event);

  /// Whether [_announce] speaks the shortcut hint: desktop or the web
  /// only.
  bool get _hearsShortcutHint =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux;

  /// The announcement's shortcut hint, or null to speak none: off the
  /// desktop-and-web set, or with `focusShortcuts` empty.
  String? _shortcutHint(BuildContext context) {
    if (!_hearsShortcutHint) return null;
    final shortcuts = _focusShortcuts;
    if (shortcuts.isEmpty) return null;
    final override = widget.focusShortcutHint;
    if (override != null) return override;
    final keyName = _shortcutKeyName(shortcuts.first);
    return builtInLabelsOf(context).noticeShortcutHint(keyName);
  }

  /// The theme's `normal` animation level, the show and hide duration.
  static Duration _normalDuration(BuildContext context) =>
      context.theme.animation.normal.duration ??
      const Duration(milliseconds: 300);

  /// A solid notice's show and hide duration: the theme's `normal` level,
  /// zero under reduced motion, where `_ToastView` fades the look in on
  /// its own.
  Duration _animationDuration(BuildContext context) {
    // WORKAROUND: toastification animates each item's heightFactor from 0
    // to 1 over the first 60% of the show whatever the animationBuilder
    // returns, so a nonzero duration still resizes and slides the notice
    // under reduced motion; remove when a toastification release skips its
    // size animation under disabled animations.
    return context.reducesMotion ? Duration.zero : _normalDuration(context);
  }

  /// Fades [child] on [animation]; toastification pre-curves the intervals
  /// it hands (easeInOut), and the size curve stays theirs.
  Widget _animate(
    BuildContext context,
    Animation<double> animation,
    Alignment alignment,
    Widget child,
  ) {
    // WORKAROUND: toastification hard-codes Curves.easeInOut intervals, so
    // the theme's easeInOutSine cannot drive the show and hide through the
    // package's builder; remove when a toastification release takes a
    // curve per phase. No widget test can assert the curve's shape (the
    // animated rect under full motion only proves the show is not
    // vacuous); removing this line early would compile and pass
    // every test while silently reverting to easeInOut.
    return FadeTransition(opacity: animation, child: child);
  }

  /// Closes that corner's oldest notice when the corner holds more than the
  /// cap, through [_closed] as any close, then dismisses it after this
  /// frame's add: `toastification` adds each item in a post-frame
  /// callback, and this one registers after that add, so it dismisses a
  /// live item.
  void _evictOverCap(StratumToastCorner corner) {
    final atCorner = [
      for (final MapEntry(key: item, value: notice) in _open.entries)
        if (notice.placement case StratumToastFloat(corner: final at)
            when at == corner)
          item,
    ];
    if (atCorner.length <= ToastFloatStack.cap) return;
    final oldest = atCorner.first;
    _closed(oldest);
    // WORKAROUND: toastification adds each item in a post-frame callback
    // and dismisses only an item already in the list, so the eviction of
    // a same-frame add must run after it; remove when toastification adds
    // items synchronously (upstream issue #193).
    SchedulerBinding.instance.addPostFrameCallback((_) {
      toastification.dismiss(oldest);
    });
  }

  /// The one transition out of [_open], run once per notice whatever
  /// closed it: its own timer, any close path of its look, or an eviction.
  ///
  /// A later call for the same notice does nothing, so a second close
  /// never shows a second queued solid notice. It returns focus when the
  /// notice held it, frees the notice's manager once its alignment holds
  /// no open notice, and hands the solid slot to the next queued notice;
  /// [atOnce] closes a float notice with no exit motion. A card closed while
  /// it shows work, unless [byApp], still gets its outcome: as a new notice
  /// now when that arrived after the card began to leave.
  void _closed(
    ToastificationItem item, {
    bool atOnce = false,
    bool byApp = false,
  }) {
    final notice = _open.remove(item);
    if (notice == null) return;
    notice.cancelHostTime();
    final held = notice.held;
    held
      ..item = null
      ..stage = switch ((
        byApp || !notice.shown.value.isBusy,
        held.content.isBusy,
      )) {
        (true, _) => _NoticeStage.ended,
        (false, true) => _NoticeStage.closedWhileBusy,
        (false, false) => _NoticeStage.waiting,
      };
    _returnFocusIfInside(item);
    _stacks[item.alignment]?.remove(item, atOnce: atOnce);
    _retireManagerOf(item);
    if (notice.placement is StratumToastSolid) _passSolidSlot();
    // Behind the slot's next notice, which was waiting first.
    if (held.stage == _NoticeStage.waiting) {
      _whenOverlayIsFree(() => _show(held));
    }
  }

  /// Hands the solid slot to the next queued solid notice, or frees it
  /// with none queued.
  void _passSolidSlot() {
    if (_solidQueue.isEmpty) {
      _solidShowing = false;
      return;
    }
    _whenOverlayIsFree(() {
      // A close of the last waiting notice can run before this does.
      if (_solidQueue.isEmpty) {
        _solidShowing = false;
        return;
      }
      _present(_solidQueue.removeAt(0));
    });
  }

  /// Returns focus from a closing notice that holds it, as [_returnFocus]
  /// does.
  void _returnFocusIfInside(ToastificationItem item) {
    final notice = _noticeTrackingNodes[item];
    if (notice == null || !notice.hasFocus) return;
    _returnFocus();
  }

  /// Sends focus out of the notices: to the last focus outside every notice
  /// while that node is still in the focus tree and can take focus, else to
  /// the focus its scope held before, which is the current route's.
  void _returnFocus() {
    final target = _lastFocusOutsideNotices;
    // A detached node keeps its context, and a focus request on it waits
    // for its return, so only its parent tells it is still in the tree.
    if (target != null && target.parent != null && target.canRequestFocus) {
      target.requestFocus();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus(
      disposition: UnfocusDisposition.previouslyFocusedChild,
    );
  }

  /// Drops [item]'s `toastification` manager from the process-wide map
  /// once its alignment holds no open notice and no corner item, so the
  /// next show there builds a fresh manager and overlay entry.
  // WORKAROUND: toastification removes an emptied manager's overlay entry
  // on a wall-clock timer, 50 ms after a close without animation or the
  // exit animation plus 50 ms after one with it, while it adds an item to
  // that entry only in a post-frame callback, so a show landing between
  // the two goes into an entry the timer then removes, and never draws;
  // remove when toastification keeps an emptied entry for an item added
  // after the close, or adds items synchronously.
  void _retireManagerOf(ToastificationItem item) {
    final alignment = item.alignment;
    if (_corners.containsKey(alignment)) return;
    if (_open.keys.any((open) => open.alignment == alignment)) return;
    // ignore: invalid_use_of_visible_for_testing_member, reads toastification's process-wide managers
    final manager = toastification.managers[alignment];
    if (manager == null ||
        // ignore: invalid_use_of_visible_for_testing_member, see above.
        !manager.notifications.every(_leavingList.contains)) {
      return;
    }
    // ignore: invalid_use_of_visible_for_testing_member, see above.
    toastification.managers.remove(alignment);
  }

  /// The peek stack of the float notices at [alignment].
  ToastFloatStack _stackAt(Alignment alignment) => _stacks.putIfAbsent(
    alignment,
    () => ToastFloatStack(
      onExpandedChanged: (expanded) => _holdStack(alignment, expanded),
      onMoved: _placeAgain,
    ),
  );

  /// Has the margins place the notices again, after this frame.
  void _placeAgain() {
    final context = _floatKey.currentContext;
    if (context == null) return;
    PageAreasRegistry.controllerOf(context)?.wake();
  }

  /// The height of the solid notice on screen.
  late final _solidHeight = ToastRestHeight(_placeAgain);

  /// The host whose notices [context], inside its overlay, draws.
  static StratumToastHostState? _hostOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_StratumToastHostScope>()?.host;

  /// Where a bottom notice of [height] from [left] to [right] rests, as a
  /// distance above the bottom of [box]; [rest] is its place above the
  /// keyboard, the footer, and the floating bottom.
  ///
  /// The place [gap] under the page's header replaces [rest] only where the
  /// page has a header, the notice does not fit between that header and
  /// [rest] or would there lie over what the page keeps clear, and the new
  /// place stays above the keyboard.
  static _BottomPlace _placeOf(
    _ToastBox box,
    double rest, {
    required double height,
    required double topInset,
    required double gap,
    required double left,
    required double right,
  }) {
    final header = box.headerBottom;
    if (header == null) return _BottomPlace(rest, fit: double.infinity);
    final screen = box.size.height;
    final room = screen - math.max(topInset, header) - gap;
    final clear = box.keepClear;
    var fit = room - rest;
    // The tallest notice that does not reach up into the kept-clear part.
    if (clear != null &&
        clear.left < right &&
        clear.right > left &&
        clear.top < screen - rest) {
      fit = math.min(fit, screen - rest - clear.bottom);
    }
    final underHeader = room - height;
    final isMoved = height > 0 && height > fit && underHeader >= box.keyboard;
    return _BottomPlace(isMoved ? underHeader : rest, fit: fit);
  }

  /// Pauses every open notice at [alignment] while its stack is [expanded],
  /// and ends that pause once it collapses.
  void _holdStack(Alignment alignment, bool expanded) {
    for (final item in _open.keys.where((i) => i.alignment == alignment)) {
      expanded
          ? _pause(item, _PauseReason.expanded)
          : _resume(item, _PauseReason.expanded);
    }
  }

  /// Collapses [stack] on a tap outside it, first sending focus out when it
  /// holds focus, so no notice keeps its timer paused by focus; a control
  /// that takes focus on that tap then takes it from there.
  void _collapseOnTapOutside(ToastFloatStack stack, int device) {
    if (!stack.expanded) return;
    if (stack.holdsFocus) _returnFocus();
    stack.collapse(device: device);
  }

  /// Pauses [item]'s close timer for [reason] while it is open.
  void _pause(ToastificationItem item, _PauseReason reason) =>
      _open[item]?.pause(reason);

  /// Ends [reason]'s pause of [item]'s close timer while it is open.
  void _resume(ToastificationItem item, _PauseReason reason) =>
      _open[item]?.resume(reason);

  /// The edge inset of a solid notice at [placement]: the fill runs under the
  /// bar while the content pads by it.
  EdgeInsets _edgeInset(StratumToastPlacement placement) {
    if (placement is! StratumToastSolid) return EdgeInsets.zero;
    final viewPadding = _viewPadding();
    return switch (placement.edge) {
      StratumToastEdge.top => EdgeInsets.only(top: viewPadding.top),
      StratumToastEdge.bottom => EdgeInsets.only(bottom: viewPadding.bottom),
    };
  }

  /// Closes [item] with no removal animation of `toastification`: every
  /// close path of a look (close button, Esc, swipe, and an action tap)
  /// ends here, then runs [_closed] as a timer close does. A float notice
  /// leaves on its corner's timeline, except one [swiped] away, whose drag
  /// already carried it off and whose dismissed `Dismissible` must never
  /// remount.
  void _closeItem(ToastificationItem item, {bool swiped = false}) {
    toastification.dismiss(item, showRemoveAnimation: false);
    _closed(item, atOnce: swiped);
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.kindLabels?.values.every((name) => name.isNotEmpty) ?? true,
      'StratumToastHost.kindLabels must hold no empty name; leave a kind out '
      'for its built-in name.',
    );
    // The Shortcuts and Actions pair wraps the host's child, above the
    // Navigator, so a key press from any focused route, a dialog
    // included, bubbles to it.
    return Shortcuts(
      shortcuts: {
        for (final activator in _focusShortcuts)
          activator: const _FocusNewestNoticeIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _FocusNewestNoticeIntent: _focusNewestNoticeAction,
        },
        child: NoticeShortcutScope(
          reach: _reachByShortcut,
          child: PageAreasRegistry(
            child: _OverlayPlaceScope(
              notifier: _overlayPlace,
              child: ToastificationConfigProvider(
                config: _floatConfig,
                child: Builder(
                  key: _floatKey,
                  builder: (floatContext) => _StratumToastHostScope(
                    host: this,
                    child: ToastificationConfigProvider(
                      config: _solidConfig,
                      child: Builder(
                        key: _solidKey,
                        builder: (solidContext) => ToastLiveRegion(
                          key: _liveRegionKey,
                          child: _wrapWhenNoWrapperAbove(
                            solidContext,
                            widget.child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The host's own wrapper, only when no `ToastificationWrapper` sits
  /// above, since its global key allows one per tree.
  // WORKAROUND: toastification's `ToastificationWrapper` holds a single
  // `GlobalKey<OverlayState>`, so a second instance under the same app
  // throws on the duplicate key; remove when the wrapper supports more
  // than one per tree or drops the global key.
  Widget _wrapWhenNoWrapperAbove(BuildContext context, Widget child) {
    final app = _AppSubtree(child: child);
    if (context.findAncestorWidgetOfExactType<ToastificationWrapper>() !=
        null) {
      return app;
    }
    return ToastificationWrapper(child: app);
  }

  /// The float config: no width of its own, since [_floatMargin] sizes and
  /// places each float corner through its side margins.
  // WORKAROUND: toastification creates one `ToastificationManager` per
  // alignment on the first show (`managers.putIfAbsent` in
  // `lib/src/core/toastification.dart`) and that manager's config, read
  // once at creation (`toastification_manager.dart`, `config.itemWidth`),
  // outlives every later build of this `ToastificationConfigProvider`; an
  // `itemWidth` here would freeze at the window size and theme of the
  // first show, while the margin builder runs on every build of the
  // overlay entry; remove when a toastification release re-reads the
  // config per item, not per manager.
  static const ToastificationConfig _floatConfig = ToastificationConfig(
    itemWidth: double.infinity,
    applyMediaQueryViewInsets: false,
    marginBuilder: _floatMargin,
    maxToastLimit: _floatListLimit,
  );

  /// How many items a float manager's list holds before `toastification`
  /// drops its oldest: far above the corner cap, since the host caps each
  /// corner itself and the oldest item may be a corner item.
  static const int _floatListLimit = 64;

  /// The solid config: full width, the edge's negative `viewPadding` as
  /// the margin that cancels what `toastification` adds, and the keyboard
  /// owned by the margin itself.
  static const ToastificationConfig _solidConfig = ToastificationConfig(
    itemWidth: double.infinity,
    applyMediaQueryViewInsets: false,
    marginBuilder: _solidMargin,
  );

  /// The float margin: [_FloatFrame]'s gaps less the `viewPadding`
  /// `toastification` adds on every side, so the overlay's list box is the
  /// corner's own rect, its width capped and its corner hugged whatever
  /// look draws its notices, and takes no tap beside it.
  ///
  /// A pure function of the overlay entry's own context: `toastification`
  /// calls it on every build of that entry, and its registry read
  /// rebuilds the entry on every page-areas write.
  static EdgeInsets _floatMargin(
    BuildContext context,
    AlignmentGeometry alignment,
  ) {
    _OverlayPlaceNotifier.watchFrom(context);
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final resolved = alignment.resolve(Directionality.of(context));
    final frame = _FloatFrame.of(context, resolved, viewPadding: viewPadding);
    // The margin alone says which height would move the corner.
    _hostOf(context)?._stacks[resolved]?.restHeight.fit = frame.fit;
    return frame.marginLess(viewPadding);
  }

  /// The solid margin of the edge: on top, the negative `viewPadding` that
  /// cancels the `viewPadding` `toastification` adds on top, so the fill
  /// reaches the screen edge; on bottom, the higher of the keyboard and
  /// the page's `footer` or `bottom` less that same `viewPadding`, so the
  /// fill reaches the screen edge with neither, and sits directly above
  /// the higher one otherwise.
  ///
  /// A pure function of the overlay entry's own context, as
  /// [_floatMargin] is.
  static EdgeInsets _solidMargin(
    BuildContext context,
    AlignmentGeometry alignment,
  ) {
    _OverlayPlaceNotifier.watchFrom(context);
    final y = alignment.resolve(Directionality.of(context)).y;
    final viewPadding = MediaQuery.viewPaddingOf(context);
    if (y < 0) return EdgeInsets.only(top: -viewPadding.top);
    final box = _ToastBox.of(context);
    final solid = _hostOf(context)?._solidHeight;
    final place = _placeOf(
      box,
      math.max(box.keyboard, box.bar),
      height: solid?.value ?? 0,
      topInset: viewPadding.top,
      gap: 0,
      left: 0,
      right: box.size.width,
    );
    solid?.fit = place.fit;
    return EdgeInsets.only(bottom: place.rest - viewPadding.bottom);
  }

  /// The areas of the innermost registered page on the current route;
  /// null with no page registered.
  ///
  /// Reads the registry from [context] itself, so every registration
  /// and areas write rebuilds the overlay entry's margin; a handle whose
  /// route a push has covered loses to an inner current one rather than
  /// placing a notice against a covered page.
  static PageAreas? _currentAreasOf(BuildContext context) =>
      PageAreasRegistry.maybeOf(context)?.current()?.value;

  /// The areas of the innermost registered page on the current route and
  /// of every page on stage it nests in, read as [_currentAreasOf] reads.
  static List<PageAreas> _currentNestOf(BuildContext context) =>
      PageAreasRegistry.maybeOf(context)?.currentNest() ?? const [];

  /// The window's `viewPadding`, read from the host's own context outside
  /// `toastification`'s list, whose `MediaQuery.removePadding` zeroes it; the
  /// last one read once the host left the tree.
  ///
  /// Reads the `viewPadding` aspect alone, so a keyboard or resize frame
  /// rebuilds no host builder.
  EdgeInsets _viewPadding() {
    final context = _floatKey.currentContext;
    if (_isInTree && context != null) {
      _lastViewPadding = MediaQuery.viewPaddingOf(context);
    }
    return _lastViewPadding;
  }

  /// Whether [item] is the open notice nearest its screen edge: no notice
  /// shown after it shares its alignment.
  bool _nearestItsEdge(ToastificationItem item) {
    var after = false;
    for (final open in _open.keys) {
      if (after && open.alignment == item.alignment) return false;
      if (identical(open, item)) after = true;
    }
    return true;
  }
}

/// Marks where the app's own subtree starts, for the host to find it.
///
/// Holds no [GlobalKey] of the host's State: a new host State would then
/// remount the app that `ToastificationWrapper`'s own key moves under it.
class _AppSubtree extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Where a bottom notice rests, [rest] above the screen bottom, and [fit], the
/// tallest one that keeps the place above the footer.
final class _BottomPlace {
  const new(this.rest, {required this.fit});

  final double rest;
  final double fit;
}

/// Where a float notice sits, in global coordinates: its gap from the
/// screen's left and right edges and from the screen edge it anchors to.
final class _FloatFrame {
  const new({
    required this.left,
    required this.right,
    required this.edge,
    required this.atTop,
    required this.fit,
  });

  /// [alignment]'s frame, read from [context]: the theme's notice width
  /// and `space.lg` float margin, the box the app is laid out in, the
  /// keyboard, and the innermost registered page; [viewPadding] the window's
  /// system insets, which a context inside `toastification`'s list no longer
  /// holds.
  ///
  /// The notice keeps inside the safe area, narrowed to the page body on a
  /// desktop page, `space.lg` in from each side, at most the notice
  /// width wide: a start or end corner hugs its side, a center one stays
  /// centered. Its gap from a top edge clears the status bar, and on a
  /// desktop page the header; from a bottom edge, the higher of the home
  /// indicator, the keyboard, and the page's `footer` and `bottom`, on
  /// every window size.
  factory of(
    BuildContext context,
    Alignment alignment, {
    required EdgeInsets viewPadding,
  }) {
    final theme = context.theme;
    final lg = theme.space.lg;
    final box = _ToastBox.of(context);
    final size = box.size;
    final desktop = _narrowsToPageBody.resolve(WindowSize.fromSize(size));
    final body = desktop ? box.body : null;
    final from = math.max(viewPadding.left, body?.left ?? 0) + lg;
    final to =
        math.min(size.width - viewPadding.right, body?.right ?? size.width) -
        lg;
    final width = math.max(
      0.0,
      math.min(theme.layouts.maxWidthMobile, to - from),
    );
    final left = math.max(0.0, switch (alignment.x) {
      < 0 => from,
      > 0 => to - width,
      _ => (from + to - width) / 2,
    });
    final atTop = alignment.y < 0;
    final below = math.max(math.max(viewPadding.bottom, box.keyboard), box.bar);
    final place = atTop
        ? null
        : StratumToastHostState._placeOf(
            box,
            below + lg,
            height:
                StratumToastHostState._hostOf(context)
                    ?._stacks[alignment]
                    ?.restHeight
                    .value ??
                0,
            topInset: viewPadding.top,
            gap: lg,
            left: left,
            right: left + width,
          );
    return _FloatFrame(
      left: left,
      right: math.max(0.0, size.width - left - width),
      edge: place?.rest ?? math.max(viewPadding.top, body?.top ?? 0) + lg,
      atTop: atTop,
      fit: place?.fit ?? double.infinity,
    );
  }

  final double left;
  final double right;

  /// The gap from the anchored screen edge, top or bottom.
  final double edge;

  /// Whether the notice anchors to the top edge, else the bottom one.
  final bool atTop;

  /// The tallest corner that keeps this place, as [ToastRestHeight.fit] reads.
  final double fit;

  /// The margin that places the notice here once `toastification` adds
  /// [viewPadding] on every side.
  EdgeInsets marginLess(EdgeInsets viewPadding) => EdgeInsets.only(
    left: left - viewPadding.left,
    right: right - viewPadding.right,
    top: atTop ? edge - viewPadding.top : 0,
    bottom: atTop ? 0 : edge - viewPadding.bottom,
  );

  /// The notice's corners: each one on the anchored edge takes [screen]'s
  /// radius at that screen corner less the larger of its two gaps from
  /// it, never less than [token]; every other corner, every corner of a
  /// notice not [nearest] the edge, and every corner while [screen] is
  /// null take [token].
  BorderRadius corners(
    BorderRadius? screen,
    double token, {
    required bool nearest,
  }) {
    final flat = Radius.circular(token);
    if (screen == null || !nearest) return BorderRadius.all(flat);
    Radius curve(Radius corner, double side) =>
        Radius.circular(math.max(token, corner.x - math.max(side, edge)));
    return atTop
        ? BorderRadius.only(
            topLeft: curve(screen.topLeft, left),
            topRight: curve(screen.topRight, right),
            bottomLeft: flat,
            bottomRight: flat,
          )
        : BorderRadius.only(
            topLeft: flat,
            topRight: flat,
            bottomLeft: curve(screen.bottomLeft, left),
            bottomRight: curve(screen.bottomRight, right),
          );
  }
}

/// Whether a float notice narrows to the registered page's body instead
/// of spanning the app's box: only on a desktop page.
const Responsive<bool> _narrowsToPageBody = Responsive(false, desktop: true);

/// Tells [onHeight] the height [child] lays out at, during that layout.
class _HeightReporter extends SingleChildRenderObjectWidget {
  const new({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightReporter(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderHeightReporter renderObject,
  ) => renderObject.onHeight = onHeight;
}

class _RenderHeightReporter extends RenderProxyBox {
  new(this.onHeight);

  ValueChanged<double> onHeight;

  @override
  void performLayout() {
    super.performLayout();
    onHeight(size.height);
  }
}

/// The box the notices are laid out in, that of their overlay, and what lies
/// in it, all from its own top left corner.
final class _ToastBox {
  const new({
    required this.size,
    required this.keyboard,
    required this.body,
    required this.bar,
    required this.headerBottom,
    required this.keepClear,
  });

  /// Reads [context] inside the overlay. The page areas and the keyboard come
  /// in window coordinates and turn into the box's here alone; with no
  /// [_OverlayPlaceScope] above, the box is the window.
  factory of(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    final place =
        context
            .dependOnInheritedWidgetOfExactType<_OverlayPlaceScope>()
            ?.notifier
            ?.value ??
        _OverlayPlace.wholeWindow();
    final size = place.sizeIn(window);
    var bar = 0.0;
    double? headerBottom;
    for (final areas in StratumToastHostState._currentNestOf(context)) {
      for (final top in [areas.footerTop, areas.bottomTop].nonNulls) {
        bar = math.max(bar, size.height - place.heightOf(top));
      }
      if (areas.headerBottom case final end?) {
        headerBottom = math.max(headerBottom ?? 0, place.heightOf(end));
      }
    }
    final current = StratumToastHostState._currentAreasOf(context);
    // A page reports a rect's corner in the window, its size unscaled.
    Rect? inBox(Rect? rect) =>
        rect == null ? null : place.toOverlay(rect.topLeft) & rect.size;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return _ToastBox(
      size: size,
      keyboard: inset == 0
          ? 0
          : math.max(0.0, size.height - place.heightOf(window.height - inset)),
      body: inBox(current?.body),
      bar: bar,
      headerBottom: headerBottom,
      keepClear: inBox(current?.keepClear),
    );
  }

  final Size size;

  /// How far the keyboard covers the box from its bottom.
  final double keyboard;

  /// The current page's body; null with no page.
  final Rect? body;

  /// How far the highest `footer` or floating `bottom` top of the pages on
  /// stage sits above the box's bottom, the `bottom`'s gap under it included;
  /// zero with none.
  final double bar;

  /// The lowest header end of the pages on stage; null with no header.
  final double? headerBottom;

  /// The current page's part that a bottom notice must not lie over; null with
  /// none.
  final Rect? keepClear;
}

/// Where the overlay of the notices lies in the window.
@immutable
final class _OverlayPlace {
  const new({required this.fromWindow, required this.shortfall});

  /// An overlay that fills the window, unscaled.
  factory wholeWindow() =>
      _OverlayPlace(fromWindow: Matrix4.identity(), shortfall: Offset.zero);

  /// Turns window coordinates into the overlay's.
  final Matrix4 fromWindow;

  /// How much narrower and shorter than the window the overlay is, so a box
  /// that follows the window follows a resize in the same frame.
  final Offset shortfall;

  Size sizeIn(Size window) =>
      Size(window.width - shortfall.dx, window.height - shortfall.dy);

  Offset toOverlay(Offset inWindow) =>
      MatrixUtils.transformPoint(fromWindow, inWindow);

  /// The overlay's own height at the window's [y].
  double heightOf(double y) => toOverlay(Offset(0, y)).dy;

  @override
  bool operator ==(Object other) =>
      other is _OverlayPlace &&
      other.fromWindow == fromWindow &&
      other.shortfall == shortfall;

  @override
  int get hashCode => Object.hash(fromWindow, shortfall);
}

/// The [_OverlayPlace] of the notices, the whole window until the first
/// report.
class _OverlayPlaceNotifier extends ValueNotifier<_OverlayPlace> {
  new() : super(_OverlayPlace.wholeWindow());

  OverlayState? _overlay;
  PageAreasController? _pages;
  bool _isScheduled = false;
  bool _isDisposed = false;

  /// Follows the overlay above [context], one of its entries, under the
  /// nearest [_OverlayPlaceScope].
  static void watchFrom(BuildContext context) {
    final place = context
        .getInheritedWidgetOfExactType<_OverlayPlaceScope>()
        ?.notifier;
    if (place == null) return;
    place
      .._overlay = Overlay.maybeOf(context)
      .._pages = PageAreasRegistry.controllerOf(context)
      .._schedule();
  }

  /// Reports after the next frame, and every one after it. It asks for no
  /// frame: a box that moved or resized has drawn one.
  void _schedule() {
    if (_isScheduled || _isDisposed) return;
    _isScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback(_report);
  }

  void _report(Duration _) {
    _isScheduled = false;
    final overlay = _overlay;
    if (_isDisposed || overlay == null || !overlay.mounted) return;
    final box = overlay.context.findRenderObject();
    if (box is RenderBox && box.attached && box.hasSize) {
      final toWindow = box.getTransformTo(null);
      _pages?.overlayRect.value = MatrixUtils.transformRect(
        toWindow,
        Offset.zero & box.size,
      );
      final fromWindow = Matrix4.tryInvert(toWindow);
      // A box scaled to nothing has no place to read.
      if (fromWindow != null) {
        final window = MediaQuery.sizeOf(overlay.context);
        value = _OverlayPlace(
          fromWindow: fromWindow,
          shortfall: Offset(
            window.width - box.size.width,
            window.height - box.size.height,
          ),
        );
      }
    }
    _schedule();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// Publishes the overlay's place to the margins inside it.
class _OverlayPlaceScope extends InheritedNotifier<_OverlayPlaceNotifier> {
  const new({required super.notifier, required super.child});
}

/// Publishes the host state to `context.showToast` callers.
class _StratumToastHostScope extends InheritedWidget {
  const new({required this.host, required super.child});

  final StratumToastHostState host;

  @override
  bool updateShouldNotify(_StratumToastHostScope oldWidget) => false;
}

/// Where a held notice stands: in the solid queue or before its frame, on
/// screen, closed while its work still ran, or gone for good.
enum _NoticeStage { waiting, open, closedWhileBusy, ended }

/// The one notice of a `showToast` call, which outlives any showing of it.
final class _HeldNotice {
  new(this.content, this.placement, this.size, this.dismissals);

  /// The newest content, on screen or not.
  StratumToastRequest content;

  /// The call's placement, its default resolved when the call arrived.
  final StratumToastPlacement placement;

  /// The call's size, its default resolved when the call arrived.
  final WidgetSize size;

  /// The host's dismiss-all count when the call arrived.
  final int dismissals;

  _NoticeStage stage = _NoticeStage.waiting;

  /// The item of the showing on screen, null while none is.
  ToastificationItem? item;
}

/// One showing of a held notice: the content its view draws, and why its
/// close timer is paused right now, so the timer resumes only once every
/// reason has ended.
///
/// `toastification`'s item times a notice never updated. The first update
/// retires that timer for good, and a [ToastCloseTimer] of the host times the
/// notice from then on; a pause or resume drives only the one in force.
///
/// Lives in the host, never in the notice's widget state, so it outlasts
/// any rebuild of `toastification`'s list.
final class _OpenNotice {
  new(this.item, this.held) : shown = ValueNotifier(held.content);

  final ToastificationItem item;
  final _HeldNotice held;

  /// What the view draws; nothing writes it once the notice closed, or while
  /// a card showing work is off its rest, so a leaving card keeps its content.
  final ValueNotifier<StratumToastRequest> shown;

  /// How far a swipe has carried the card, zero at rest and one gone.
  double swipeProgress = 0;

  /// Whether newer content waits for the card to come to rest.
  bool isDrawDue = false;

  final Set<_PauseReason> _pauses = {};
  bool _isItemTimerRetired = false;
  ToastCloseTimer? _hostTime;

  StratumToastPlacement get placement => held.placement;

  WidgetSize get size => held.size;

  /// The layout the Figma look draws [shown] in.
  StratumToastLayout get drawnLayout {
    final request = shown.value;
    return drawnToastLayout(
      layout: request.layout,
      placement: placement,
      title: request.title,
      primaryButton: request.primaryButton,
      secondaryButton: request.secondaryButton,
      link: request.link,
    );
  }

  bool get isPill => drawnLayout == StratumToastLayout.compact;

  /// Whether a timer still closes this notice once its host left: only the
  /// item's own, while it has a close time. A pause held then still lifts,
  /// since the view outlives the host.
  bool get closesWithoutHost => !_isItemTimerRetired && item.hasTimer;

  /// Starts the close time again from zero, [time] long, none when null,
  /// held while a pause reason is.
  void restartTime(Duration? time, VoidCallback onEnd) {
    item.stop();
    _isItemTimerRetired = true;
    cancelHostTime();
    if (time == null) return;
    final timer = _hostTime = ToastCloseTimer(time, onEnd);
    if (_pauses.isEmpty) timer.start();
  }

  void cancelHostTime() => _hostTime?.cancel();

  /// Pauses the close timer when [reason] is the first one to hold it.
  void pause(_PauseReason reason) {
    if (!_pauses.add(reason) || _pauses.length > 1) return;
    _isItemTimerRetired ? _hostTime?.pause() : item.pause();
  }

  /// Resumes the close timer when [reason] was the last one holding it.
  void resume(_PauseReason reason) {
    if (!_pauses.remove(reason) || _pauses.isNotEmpty) return;
    _isItemTimerRetired ? _hostTime?.start() : item.start();
  }
}

/// One notice as its look reads it, wrapped in its pause, key, and swipe
/// close paths: hover, focus inside, and touch each pause the close
/// timer, and the timer resumes only once all three have ended, a
/// cancelled touch counting as ended; Esc while focus is inside, the
/// close button, and a horizontal swipe close it.
class _ToastView extends StatefulWidget {
  const new({super.key, required this.notice, required this.host});

  final _OpenNotice notice;
  final StratumToastHostState host;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with TickerProviderStateMixin {
  /// `Dismissible`'s own settle and resize durations, kept under full
  /// motion.
  static const Duration _swipeSettle = Duration(milliseconds: 200);
  static const Duration _swipeResize = Duration(milliseconds: 300);

  /// The notice's own fade-in under reduced motion, where a notice lands
  /// in zero time: a solid notice's whole look, a float notice's content;
  /// it rests at full opacity otherwise.
  late final AnimationController _reducedMotionFade = AnimationController(
    vsync: this,
    value: 1,
  );

  late final Animation<double> _opacity = CurvedAnimation(
    parent: _reducedMotionFade,
    curve: Curves.easeInOutSine,
  );

  bool _faded = false;

  /// The float stack it listens to, null for a solid notice.
  ToastFloatStack? _stack;

  /// Whether the look last drew its corners as the notice nearest its edge,
  /// true while no screen corner makes that matter.
  bool _drawnNearest = true;

  /// The front notice's radius the look last drew, null for its own corners.
  double? _drawnFrontRadius;

  /// The surface's ease beside the corner's motion, to the last new
  /// [_drawnFrontRadius] or to a compact notice's new content; null at rest.
  _SurfaceEase? _surfaceEase;

  /// Whether the next build starts [_surfaceEase], once it can read the time
  /// the corner takes in that frame.
  bool _isSurfaceEaseDue = false;

  /// Ends [_surfaceEase]: a front notice of a new radius but the same size
  /// moves no card, so the corner's own end would not tell.
  Timer? _surfaceRest;

  /// The dissolve of the old content into the new, resting at 1.
  late final AnimationController _dissolve = AnimationController(
    vsync: this,
    value: 1,
  );
  late final CurvedAnimation _dissolveProgress = CurvedAnimation(
    parent: _dissolve,
    curve: Curves.easeInOutSine,
  );

  /// Notifies as a dissolve begins, while the old content is still on screen.
  final ValueNotifier<int> _dissolveStarts = ValueNotifier(0);

  /// The ease of a solid notice to a new height, resting at 1.
  late final AnimationController _height = AnimationController(
    vsync: this,
    value: 1,
  );
  late final CurvedAnimation _heightProgress = CurvedAnimation(
    parent: _height,
    curve: Curves.easeInOutSine,
  );

  /// Runs for the time of one change from the last update, null after it: the
  /// next update inside it shows its words at once, so words that keep coming
  /// stay readable.
  Timer? _sinceUpdate;

  /// The pointers down on the notice.
  final Set<int> _fingers = {};

  /// The devices of the pointers that rest on the notice.
  final Set<int> _mice = {};

  /// The swipe's direction, held while a finger is down or a swipe holds the
  /// card aside, which a trackpad does with no pointer down, so a drag ends as
  /// it began when an update turns the close button on or off.
  DismissDirection _swipe = DismissDirection.none;

  StratumToastRequest get _request => widget.notice.shown.value;

  StratumToastPlacement get _placement => widget.notice.placement;

  WidgetSize get _size => widget.notice.size;

  ToastificationItem get _item => widget.notice.item;

  @override
  void initState() {
    super.initState();
    widget.notice.shown.addListener(_contentChanged);
    if (_placement is! StratumToastFloat) return;
    _stack = widget.host._stackAt(_item.alignment)..addListener(_stackChanged);
  }

  bool get _isOpen => identical(widget.host._open[_item], widget.notice);

  /// Eases to the front notice's radius, or back from it, as the stack asks,
  /// and to a compact notice's new content; else draws the screen-corner curve
  /// once the notice becomes the one nearest its edge. One pushed back
  /// otherwise keeps the corners it has, and one that left keeps them as it
  /// leaves.
  void _stackChanged() {
    if (!_isOpen) return;
    if (_frontRadius(context) != _drawnFrontRadius ||
        (_isCompactFloat && _stack!.isTouched(_item))) {
      setState(() => _isSurfaceEaseDue = true);
    } else if (_surfaceEase != null ||
        (!_drawnNearest && widget.host._nearestItsEdge(_item))) {
      setState(() {});
    }
  }

  /// Starts the surface's ease when one is due, or again when the corner
  /// starts its motion over, for the time the corner takes, so the surface and
  /// a compact notice's cross-fade land with the cards.
  void _easeSurfaceWithCorner(BuildContext context) {
    if (_stack == null) return;
    final startsOver =
        _surfaceEase != null && ToastFloatCorner.startsOverIn(context);
    if (!_isSurfaceEaseDue && !startsOver) return;
    _isSurfaceEaseDue = false;
    _surfaceRest?.cancel();
    if (context.reducesMotion) {
      _surfaceEase = null;
      return;
    }
    final time = ToastFloatCorner.timeToRestOf(context);
    _surfaceEase = _SurfaceEase(time);
    if (_isCompactFloat && _dissolve.isAnimating) {
      _dissolve.animateTo(1, duration: time);
    }
    // Rebuilds the look at rest once the change has landed.
    _surfaceRest = Timer(time, () => setState(() => _surfaceEase = null));
  }

  /// The resting radius of the notice in front while this one is an older one
  /// of a collapsed stack and either draws the pill, so nothing square shows
  /// past a round end; else null.
  double? _frontRadius(BuildContext context) {
    final stack = _stack;
    if (stack == null || widget.host.widget.builder != null) return null;
    if (stack.expanded || (stack.depthOf(_item) ?? 0) == 0) return null;
    final front = widget.host._open[stack.notices.last];
    if (front == null || !(front.isPill || _isPill)) return null;
    return _radiusOf(context, front);
  }

  /// The radius [notice] rests at, before any screen corner.
  double _radiusOf(BuildContext context, _OpenNotice notice) {
    final request = notice.shown.value;
    return toastRadiusOf(
      context,
      drawn: notice.drawnLayout,
      size: notice.size,
      isBusy: request.isBusy,
      pageSnack: StratumToastHostState._currentAreasOf(context)?.snack,
      customStyle: request.customStyle,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reducesMotion = context.reducesMotion;
    // Reduced motion turned on mid-change lands it.
    if (reducesMotion) {
      if (_dissolve.isAnimating) _dissolve.value = 1;
      if (_height.isAnimating) _height.value = 1;
    }
    if (_faded) return;
    _faded = true;
    if (!reducesMotion) return;
    _reducedMotionFade
      ..duration = StratumToastHostState._normalDuration(context)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    widget.notice.shown.removeListener(_contentChanged);
    _stack?.removeListener(_stackChanged);
    _sinceUpdate?.cancel();
    _surfaceRest?.cancel();
    _dissolveProgress.dispose();
    _dissolve.dispose();
    _dissolveStarts.dispose();
    _heightProgress.dispose();
    _height.dispose();
    _reducedMotionFade.dispose();
    super.dispose();
  }

  /// Runs before the new content builds: the look takes its picture and the
  /// dissolve starts, or ends at once when the last update is still fresh.
  void _contentChanged() {
    if (context.reducesMotion) return;
    final duration = StratumToastHostState._normalDuration(context);
    if (_sinceUpdate != null) {
      _dissolve.value = 1;
    } else {
      _dissolveStarts.value++;
      _dissolve
        ..duration = duration
        ..forward(from: 0);
    }
    _sinceUpdate?.cancel();
    // Rebuilds the look at rest once the last change has landed.
    _sinceUpdate = Timer(duration, () => setState(() => _sinceUpdate = null));
  }

  void _easeHeight() => _height
    ..duration = context.reducesMotion
        ? Duration.zero
        : StratumToastHostState._normalDuration(context)
    ..forward(from: 0);

  void _pause(_PauseReason reason) => widget.host._pause(_item, reason);

  void _resume(_PauseReason reason) => widget.host._resume(_item, reason);

  void _mouseEntered(PointerEnterEvent event) {
    _mice.add(event.device);
    _pause(_PauseReason.hover);
  }

  void _mouseLeft(PointerExitEvent event) {
    _mice.remove(event.device);
    if (_mice.isEmpty) _resume(_PauseReason.hover);
  }

  void _fingerDown(PointerDownEvent event) {
    _fingers.add(event.pointer);
    _pause(_PauseReason.touch);
  }

  void _fingerUp(PointerEvent event) {
    _fingers.remove(event.pointer);
    if (_fingers.isNotEmpty) return;
    // The drag ends before the rebuild that may change its direction. The
    // notice may have closed under the finger.
    if (mounted) setState(() {});
    _resume(_PauseReason.touch);
  }

  void _focusInside(bool inside) {
    inside ? _pause(_PauseReason.focus) : _resume(_PauseReason.focus);
    widget.host._stacks[_item.alignment]?.focus(_item, inside: inside);
  }

  /// Closes the notice through the host's single close path
  /// ([StratumToastHostState._closeItem] then
  /// [StratumToastHostState._closed]), the one a timer close takes too.
  void _close({bool swiped = false}) =>
      widget.host._closeItem(_item, swiped: swiped);

  void _swiped(DismissUpdateDetails details) {
    final notice = widget.notice..swipeProgress = details.progress;
    if (details.progress > 0) return;
    if (notice.isDrawDue) widget.host._draw(notice);
    if (_swipe != _swipeAtRest) setState(() {});
  }

  bool get _isPill => widget.notice.isPill;

  bool get _drawsPill => widget.host.widget.builder == null && _isPill;

  /// Whether an update may change the notice's width; no update changes this,
  /// so the notice stays mounted.
  bool get _isCompactFloat =>
      _placement is StratumToastFloat &&
      _request.layout == StratumToastLayout.compact;

  /// A pill that is not busy draws no close button, under an app look too.
  bool get _isCloseable =>
      _request.isCloseable && (_request.isBusy || !_isPill);

  /// The swipe needs the close button as its tap alternative, so it goes off
  /// with it.
  DismissDirection get _swipeAtRest =>
      _isCloseable ? DismissDirection.horizontal : DismissDirection.none;

  /// The notice as its look reads it, with [context] resolving the
  /// close button and kind labels, a passed prop winning over the built-in
  /// one.
  StratumToastNotice _notice(BuildContext context) => StratumToastNotice(
    message: _request.message,
    title: _request.title,
    kind: _request.kind,
    accent: _request.accent,
    layout: _request.layout,
    size: _size,
    placement: _placement,
    insets: widget.host._edgeInset(_placement),
    pageSnack: StratumToastHostState._currentAreasOf(context)?.snack,
    customStyle: _request.customStyle,
    close: _close,
    primaryButton: _request.primaryButton,
    secondaryButton: _request.secondaryButton,
    link: _request.link,
    icon: _request.icon,
    showIcon: _request.showIcon,
    showCloseable: widget.host.widget.builder == null
        ? _isCloseable
        : _request.isCloseable,
    isBusy: _request.isBusy,
    closeLabel:
        widget.host.widget.closeButtonLabel ??
        builtInLabelsOf(context).closeButtonLabel,
    kindLabel: _kindLabel(
      context,
      _request.kind,
      widget.host.widget.kindLabels,
    ),
  );

  /// The look: the app `builder`'s when set, else the plain look; both
  /// read the same notice, and a tap on one of its own slot widgets, matched
  /// by identity wherever the look places it, closes it.
  Widget _look(BuildContext context) {
    final notice = _notice(context);
    return FeedbackSlotScope(
      slots: [?notice.primaryButton, ?notice.secondaryButton, ?notice.link],
      afterPress: notice.close,
      child: _lookOf(context, notice),
    );
  }

  Widget _lookOf(BuildContext context, StratumToastNotice notice) {
    final builder = widget.host.widget.builder;
    if (builder == null) {
      _easeSurfaceWithCorner(context);
      return ToastChangeScope(
        progress: _dissolveProgress,
        starts: _dissolveStarts,
        isChanging:
            (_sinceUpdate != null || _surfaceEase != null) &&
            !context.reducesMotion,
        duration:
            _surfaceEase?.duration ??
            StratumToastHostState._normalDuration(context),
        curve: _surfaceEase ?? Curves.easeInOutSine,
        child: StratumToastPlainLook(
          notice: notice,
          corners: _corners(context),
        ),
      );
    }
    // A stacked card takes the newest card's height, and a changing one the
    // eased height; an app look fits it.
    return ToastCardFit(
      atTop: _placement is StratumToastFloat && _item.alignment.y < 0,
      child: builder(context, notice),
    );
  }

  /// The plain look's corners: a float notice's corners follow its screen
  /// corner, floored at the Figma radius of its layout and size, unless it
  /// takes the front notice's; null for a solid one, which the look draws
  /// square.
  BorderRadius? _corners(BuildContext context) {
    if (_placement is! StratumToastFloat) return null;
    if (_isOpen) _drawnFrontRadius = _frontRadius(context);
    final front = _drawnFrontRadius;
    if (front != null) return BorderRadius.circular(front);
    final token = _radiusOf(context, widget.notice);
    // A pill keeps its round ends beside any screen corner.
    if (_drawsPill) return BorderRadius.circular(token);
    final screen = context.deviceWindow.radius;
    if (screen == null) return BorderRadius.circular(token);
    final frame = _FloatFrame.of(
      context,
      _item.alignment,
      viewPadding: widget.host._viewPadding(),
    );
    _drawnNearest = widget.host._nearestItsEdge(_item);
    return frame.corners(screen, token, nearest: _drawnNearest);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.notice.shown,
    builder: (context, _, _) => _slot(context),
  );

  Widget _slot(BuildContext context) {
    final view = _view(context);
    if (_placement is! StratumToastFloat) return view;
    final stack = widget.host._stackAt(_item.alignment);
    return ToastStackSlot(
      stack: stack,
      item: _item,
      size: _size,
      contentFade: _opacity,
      onTapOutside: (device) =>
          widget.host._collapseOnTapOutside(stack, device),
      child: view,
    );
  }

  /// The notice with its pause, key, swipe, and dismiss-action close
  /// paths.
  Widget _view(BuildContext context) {
    final reducesMotion = context.reducesMotion;
    if (_fingers.isEmpty && widget.notice.swipeProgress == 0) {
      _swipe = _swipeAtRest;
    }
    final card = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          _close();
          return KeyEventResult.handled;
        }
        return widget.host._keepsFromApp(event)
            ? KeyEventResult.handled
            : KeyEventResult.ignored;
      },
      child: MouseRegion(
        onEnter: _mouseEntered,
        onExit: _mouseLeft,
        child: Listener(
          onPointerDown: _fingerDown,
          onPointerUp: _fingerUp,
          onPointerCancel: _fingerUp,
          child: _PauseOnFocus(
            host: widget.host,
            item: _item,
            onFocusInside: _focusInside,
            // The slot loosens the width it gives a notice: a pill hugs
            // its content in it, and every other look fills it. One widget
            // for both, so an update between them keeps the look mounted.
            child: SizedBox(
              width: _drawsPill ? null : double.infinity,
              // A float notice's card enters opaque: the stack fades in its
              // content alone.
              child: _placement is StratumToastFloat
                  ? _look(context)
                  : ToastFade(
                      opacity: _opacity,
                      child: ToastHeightEase(
                        progress: _heightProgress,
                        changes: widget.notice.shown,
                        onHeightChanged: _easeHeight,
                        child: _look(context),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    final swipe = Dismissible(
      key: ValueKey(_item.id),
      direction: _swipe,
      // Under reduced motion the finger's own drag is the only motion: no
      // settle after release, and no resize of the notices beside it.
      movementDuration: reducesMotion ? Duration.zero : _swipeSettle,
      // The resize would collapse a box as wide as the corner, which the
      // older notices would spread to; behind a pill the corner closes the
      // gap alone.
      resizeDuration: reducesMotion || _drawsPill ? null : _swipeResize,
      onUpdate: _swiped,
      onDismissed: (_) => _close(swiped: true),
      child: _isCompactFloat ? ToastSwipeCard(child: card) : card,
    );
    // The dismiss action wraps every notice here, the plain look's and an
    // app builder's alike, so each carries exactly one.
    return Semantics(
      container: true,
      onDismiss: _close,
      child: _isCompactFloat ? ToastSwipeRoom(child: swipe) : swipe,
    );
  }
}

/// `Curves.easeInOutSine` for one run of [duration].
///
/// Each run is a curve unequal to every other, so a surface that gets a new
/// one eases again even toward the style it was already easing to.
class _SurfaceEase extends Curve {
  const new(this.duration);

  final Duration duration;

  @override
  double transformInternal(double t) => Curves.easeInOutSine.transform(t);
}

/// Why a notice's close timer is paused.
enum _PauseReason { hover, focus, touch, expanded }

/// Pauses the notice's timer while focus holds inside [child], however
/// many focusable children it holds, and resumes once focus leaves them
/// all.
///
/// Owns a pass-through node, never a scope: a `FocusScopeNode` with
/// `canRequestFocus` false blocks Tab's descent into the notice's buttons,
/// while a plain unfocusable node reports `hasFocus` for every descendant
/// and stays out of traversal.
class _PauseOnFocus extends StatefulWidget {
  const new({
    required this.host,
    required this.item,
    required this.onFocusInside,
    required this.child,
  });

  /// Registers this notice's own focus-tracking node with the host while
  /// mounted, so the host can tell this notice's focus from focus outside
  /// every notice, return focus when it closes holding it, and find it by
  /// true show order for the host shortcut.
  final StratumToastHostState host;

  /// This notice's own item, the key [StratumToastHostState._open]
  /// resolves by.
  final ToastificationItem item;

  final ValueChanged<bool> onFocusInside;
  final Widget child;

  @override
  State<_PauseOnFocus> createState() => _PauseOnFocusState();
}

class _PauseOnFocusState extends State<_PauseOnFocus> {
  /// Whether focus is inside, checked on every focus change.
  bool _inside = false;

  late final FocusNode _node = FocusNode(
    debugLabel: 'StratumToast.notice',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    // The node itself hears nothing when an update removes the focused control
    // and focus leaves: a detached node has no ancestors to notify.
    FocusManager.instance.addListener(_changed);
    widget.host._registerNoticeFocus(widget.item, _node);
  }

  @override
  void dispose() {
    widget.host._unregisterNoticeFocus(widget.item, _node);
    FocusManager.instance.removeListener(_changed);
    _node.dispose();
    super.dispose();
  }

  void _changed() {
    final inside = _node.hasFocus;
    if (inside != _inside) {
      _inside = inside;
      widget.onFocusInside(inside);
    }
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _node, child: widget.child);
}
