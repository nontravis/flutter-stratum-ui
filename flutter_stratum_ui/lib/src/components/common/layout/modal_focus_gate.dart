import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart'
    show firstTabStopIn, requestFocusInViewports;
import 'package:meta/meta.dart';

/// Moves focus to one place in a modal, and returns whether it could.
typedef ModalFocusRequest = bool Function();

class _Rank {
  const new({required this.take, required this.isRanked});

  final ModalFocusRequest take;
  final bool Function(FocusNode node) isRanked;
}

/// Decides when focus may enter the content of one modal route, and where it
/// lands once loading has kept it out.
///
/// While open, a request runs at once. While shut, it is kept, and [open]
/// serves the control that held focus, then a control outside the ranks that
/// got it after that, then the requests from the latest one, then the
/// content's own ranks, then the shown page's first stop, then the first Tab
/// stop.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalFocusGate {
  /// Sits above the content in the focus tree; no stop of its own.
  final FocusNode node = FocusNode(
    debugLabel: 'ModalFocusGate',
    canRequestFocus: false,
    skipTraversal: true,
  );

  var _isShut = false;

  /// The node inside that held focus when the gate shut.
  FocusNode? _held;

  /// The node inside that got the focus after [_held] had lost it: one the app
  /// chose, or one Flutter fell back on.
  FocusNode? _moved;

  final List<ModalFocusRequest> _requests = [];
  ModalFocusRequest? _pageStop;

  /// By owner in attach order, so a page's rank comes after the one it covers.
  final Map<Object, _Rank> _ranks = {};

  bool get isShut => _isShut;

  /// The node to give focus back to later: while shut the one that held it,
  /// since loading parks the focus itself on the route's scope.
  FocusNode? get focused =>
      _isShut ? _held : FocusManager.instance.primaryFocus;

  void dispose() {
    _clear();
    _ranks.clear();
    node.dispose();
  }

  /// Registers how [owner]'s content picks a control when neither the held one
  /// nor a kept request can take focus. [isRanked] tells the nodes it picks
  /// from.
  void attachRank(
    Object owner,
    ModalFocusRequest take, {
    required bool Function(FocusNode node) isRanked,
  }) => _ranks[owner] = _Rank(take: take, isRanked: isRanked);

  void detachRank(Object owner) => _ranks.remove(owner);

  /// Runs [take] now, or once the gate opens.
  void request(ModalFocusRequest take) {
    if (_isShut) {
      _requests.add(take);
    } else {
      take();
    }
  }

  /// As [request], for the first stop of a page that just showed: it yields to
  /// every other request and rank, whichever was made first.
  void requestPageStop(ModalFocusRequest take) {
    if (_isShut) {
      _pageStop = take;
    } else {
      take();
    }
  }

  /// Safe while the tree builds, and must run before the content rebuilds: a
  /// button that rebuild disables or removes has dropped the focus after it.
  void shut() {
    if (_isShut) return;
    _isShut = true;
    _held = node.hasFocus ? FocusManager.instance.primaryFocus : null;
  }

  /// Takes note of a focus that moved inside since [shut]; call before the
  /// content stops taking focus.
  void noteMove() {
    if (!_isShut || !node.hasFocus) return;
    final now = FocusManager.instance.primaryFocus;
    final held = _held;
    if (now == null || now == held) return;
    if (held == null || _canTakeFocus(held)) {
      _held = now;
    } else {
      _moved = now;
    }
  }

  /// Places the focus, unless it sits inside already. Keeps everything for a
  /// later call while the content below [node] cannot take focus yet, the
  /// focus is outside the route's scope, where loading parked it, or the route
  /// is not [isCurrent], such as under a dialog.
  void open({required bool isCurrent}) {
    if (!_isShut || !node.descendantsAreFocusable) return;
    final isAsked = _held != null || _requests.isNotEmpty || _pageStop != null;
    final isInside = node.hasFocus;
    final scopeHasFocus = node.enclosingScope?.hasPrimaryFocus ?? false;
    if (isAsked && !isInside && !(isCurrent && scopeHasFocus)) return;
    final held = _held;
    final moved = _moved;
    final waiting = [
      ..._requests.reversed,
      for (final rank in _ranks.values.toList().reversed) rank.take,
      ?_pageStop,
    ];
    _isShut = false;
    _clear();
    if (!isAsked || isInside) return;
    if (held != null && _canTakeFocus(held)) return _giveBack(held);
    if (moved != null && _canTakeFocus(moved) && !_isRanked(moved)) {
      return _giveBack(moved);
    }
    if (waiting.any((take) => take())) return;
    final stop = firstTabStopIn(node, reveal: false);
    if (stop != null) requestFocusInViewports(stop);
  }

  void _clear() {
    _held = null;
    _moved = null;
    _requests.clear();
    _pageStop = null;
  }

  bool _isRanked(FocusNode node) =>
      _ranks.values.any((rank) => rank.isRanked(node));

  /// A node that left the tree keeps its context, never its parent.
  static bool _canTakeFocus(FocusNode node) =>
      node.parent != null && node.canRequestFocus;

  /// Reveals only a Tab stop: a long content that held the focus itself is
  /// taller than its viewport, so revealing it would scroll it to one end.
  static void _giveBack(FocusNode node) =>
      node.skipTraversal ? node.requestFocus() : requestFocusInViewports(node);
}
