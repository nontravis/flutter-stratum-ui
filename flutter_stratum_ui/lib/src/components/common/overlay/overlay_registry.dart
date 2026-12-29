import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:meta/meta.dart';

/// What an overlay is, which decides what its opening closes.
@internal
enum OverlayKind {
  /// A hint beside a control; one shows at a time.
  tooltip,

  /// A panel the user works in; it closes any open tooltip.
  popover,

  /// A list of choices; it closes any open tooltip and takes the place of any
  /// panel it does not sit inside, as a popover does.
  menu,
}

/// An overlay the [OverlayRegistry] can close.
@internal
abstract interface class OverlayParticipant {
  OverlayKind get kind;

  /// The controller that opens and closes the overlay.
  StratumOverlayController get controller;

  /// The element the overlay is hosted in; an overlay opened by a control
  /// inside this one's content sits below it.
  BuildContext get context;

  /// Whether a tooltip hosted inside this overlay's host stays open as this
  /// overlay opens, such as the name of a button that opens a panel on hover.
  bool get keepsTriggerTooltip;

  /// The routes the overlay sits under, nearest first.
  List<ModalRoute<Object?>> get routes;

  /// Whether the overlay sits on the route the user is looking at.
  bool get isOnCurrentRoute;

  /// Whether an overlay opened above a route covering this one leaves it open.
  bool get staysOpenUnderRoute;

  /// Closes the overlay because another one took its place.
  void dismiss();

  /// Closes the overlay because the user pressed Escape.
  void dismissByEscape();
}

/// A tooltip whose hover delay runs.
@internal
abstract interface class WaitingTooltip {
  /// The element of the tooltip's trigger.
  BuildContext get context;

  /// Drops the opening that waits.
  void cancelOpen();
}

/// The open overlays, oldest first, shared by every tooltip, popover, and menu.
///
/// It keeps one tooltip open at a time, closes tooltips when a popover or menu
/// opens, keeps one popover and menu chain open at a time, and answers Escape
/// for the topmost overlay before any focused widget sees the key, so the key
/// goes no further while an overlay is open.
@internal
class OverlayRegistry {
  /// The registry every overlay of the app shares.
  static final OverlayRegistry instance = OverlayRegistry();

  final List<OverlayParticipant> _open = [];

  /// The overlays hidden with their control, which show again with it.
  final Set<OverlayParticipant> _hidden = {};
  final Set<WaitingTooltip> _waiting = {};
  final Map<ModalRoute<Object?>, RouteBack> _backs = {};
  int _skipHolds = 0;
  bool _isListeningForKeys = false;
  bool _isEscapeHeld = false;

  /// Whether the next tooltip may open at once: one is open, or one closed
  /// a moment ago.
  bool get isSkipWindowOpen =>
      _skipHolds > 0 ||
      _open.any((o) => o.kind == OverlayKind.tooltip && !_isHeld(o));

  /// Opens the skip window for one holder; pair it with [releaseSkipWindow].
  void holdSkipWindow() => _skipHolds++;

  /// Ends one holder's skip window.
  void releaseSkipWindow() {
    if (_skipHolds > 0) _skipHolds--;
  }

  /// Holds [tooltip] until [stopsWaiting], so that a popover or menu which
  /// opens meanwhile drops it.
  void waits(WaitingTooltip tooltip) => _waiting.add(tooltip);

  /// Ends [waits] for [tooltip].
  void stopsWaiting(WaitingTooltip tooltip) => _waiting.remove(tooltip);

  /// Records [overlay] as the topmost open overlay and closes what it
  /// replaces: a tooltip closes the tooltips, and a popover or menu closes the
  /// tooltips and every popover and menu it does not sit inside. While a route
  /// covers an overlay that [OverlayParticipant.staysOpenUnderRoute], an
  /// overlay opened above that route leaves it open.
  ///
  /// A hidden overlay it would replace closes too, and so stays away.
  void opened(OverlayParticipant overlay) {
    _open.remove(overlay);
    _hidden.remove(overlay);
    for (final other in [..._open, ..._hidden]) {
      if (_replaces(overlay, other)) other.dismiss();
    }
    if (overlay.kind != OverlayKind.tooltip) {
      for (final tooltip in List.of(_waiting)) {
        if (!_keepsName(overlay, tooltip.context)) tooltip.cancelOpen();
      }
    }
    _open.add(overlay);
    _listenForKeys();
  }

  static bool _replaces(OverlayParticipant opening, OverlayParticipant other) {
    // An opening on the covered page itself, or beside it, still takes the
    // other's place.
    if (_isHeld(other) && _opensAboveCover(opening, other)) return false;
    return switch (other.kind) {
      OverlayKind.tooltip => !_keepsName(opening, other.context),
      OverlayKind.popover || OverlayKind.menu =>
        opening.kind != OverlayKind.tooltip &&
            !_sitsInside(opening.context, other),
    };
  }

  /// Whether the tooltip at [tooltip] names the trigger of [panel], which
  /// keeps that name.
  static bool _keepsName(OverlayParticipant panel, BuildContext tooltip) =>
      panel.keepsTriggerTooltip && _sitsInside(tooltip, panel);

  static bool _isHeld(OverlayParticipant overlay) =>
      overlay.staysOpenUnderRoute && !overlay.isOnCurrentRoute;

  /// Whether [opening] sits above a route that covers [held], on the navigator
  /// that pushed it.
  static bool _opensAboveCover(
    OverlayParticipant opening,
    OverlayParticipant held,
  ) =>
      opening.isOnCurrentRoute &&
      held.routes.any(
        (covered) =>
            !covered.isCurrent &&
            opening.routes.any((route) => route.navigator == covered.navigator),
      );

  /// Whether [inner]'s host is built inside [outer]'s overlay content.
  static bool _sitsInside(BuildContext inner, OverlayParticipant outer) {
    if (!inner.mounted || !outer.context.mounted) return false;
    var found = false;
    inner.visitAncestorElements((ancestor) {
      found = identical(ancestor, outer.context);
      return !found;
    });
    return found;
  }

  /// The back-press entry of [route], shared by every overlay on it; pair it
  /// with [releaseBack].
  RouteBack holdBack(ModalRoute<Object?> route) {
    final back = _backs.putIfAbsent(route, () => RouteBack._(this, route));
    back._holds++;
    return back;
  }

  /// Ends one [holdBack] of [route]; the last release drops its entry.
  void releaseBack(ModalRoute<Object?> route) {
    final back = _backs[route];
    if (back == null || --back._holds > 0) return;
    _backs.remove(route);
    back._dispose();
  }

  /// Closes every open menu, as after a keyboard shortcut ran.
  void dismissMenus() {
    for (final overlay in List.of(_open)) {
      if (overlay.kind == OverlayKind.menu) overlay.dismiss();
    }
  }

  /// Records that [overlay] hid with its control, until [opened] or [closed].
  void hid(OverlayParticipant overlay) {
    closed(overlay);
    _hidden.add(overlay);
  }

  /// Forgets [overlay] once it is closed or gone.
  void closed(OverlayParticipant overlay) {
    _open.remove(overlay);
    _hidden.remove(overlay);
    if (_open.isEmpty && !_isEscapeHeld) _stopListeningForKeys();
  }

  void _listenForKeys() {
    if (_isListeningForKeys) return;
    _isListeningForKeys = true;
    FocusManager.instance.addEarlyKeyEventHandler(_onKeyEvent);
  }

  void _stopListeningForKeys() {
    if (!_isListeningForKeys) return;
    _isListeningForKeys = false;
    FocusManager.instance.removeEarlyKeyEventHandler(_onKeyEvent);
  }

  OverlayParticipant? _topmostOnCurrentRoute() {
    for (final overlay in _open.reversed) {
      if (overlay.isOnCurrentRoute) return overlay;
    }
    return null;
  }

  /// The open overlay whose own trigger [tooltip] names; null with none.
  OverlayParticipant? _panelNamedBy(OverlayParticipant tooltip) {
    for (final overlay in _open) {
      if (_keepsName(overlay, tooltip.context)) {
        return overlay;
      }
    }
    return null;
  }

  KeyEventResult _onKeyEvent(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    switch (event) {
      case KeyDownEvent():
        final topmost = _topmostOnCurrentRoute();
        if (topmost == null) return KeyEventResult.ignored;
        _isEscapeHeld = true;
        // Escape on a button's name also closes the panel the button opened.
        // Where the panel is the topmost, as after keyboard focus, it closes
        // alone and the name stays.
        final panel = topmost.kind == OverlayKind.tooltip
            ? _panelNamedBy(topmost)
            : null;
        topmost.dismissByEscape();
        panel?.dismissByEscape();
        return KeyEventResult.handled;
      case KeyRepeatEvent() when _isEscapeHeld:
        return KeyEventResult.handled;
      case KeyUpEvent() when _isEscapeHeld:
        _isEscapeHeld = false;
        if (_open.isEmpty) _stopListeningForKeys();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }
}

/// The one back-press entry of a route, shared by its overlays.
///
/// While any overlay on the route is blocking, a pop is refused and the
/// topmost blocking overlay, the one Escape would close, closes. It is one
/// entry per route, so a refused pop closes one overlay however many block.
@internal
class RouteBack implements PopEntry<Object?> {
  new _(this._registry, this._route) {
    _route.registerPopEntry(this);
  }

  final OverlayRegistry _registry;
  final ModalRoute<Object?> _route;
  final Map<StratumOverlayController, VoidCallback> _blockers = {};
  int _holds = 0;

  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier<bool>(true);

  /// Makes a back press close the overlay [controller] opens, through
  /// [onBack], until [unblock].
  void block(StratumOverlayController controller, VoidCallback onBack) {
    _blockers[controller] = onBack;
    canPopNotifier.value = false;
  }

  /// Ends [block] for [controller].
  void unblock(StratumOverlayController controller) {
    _blockers.remove(controller);
    canPopNotifier.value = _blockers.isEmpty;
  }

  @override
  void onPopInvoked(bool didPop) {}

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (didPop) return;
    for (final overlay in _registry._open.reversed) {
      final onBack = _blockers[overlay.controller];
      if (onBack != null) {
        onBack();
        return;
      }
    }
  }

  void _dispose() {
    _route.unregisterPopEntry(this);
    canPopNotifier.dispose();
  }
}
