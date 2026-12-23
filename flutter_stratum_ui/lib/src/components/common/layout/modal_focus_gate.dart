import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart'
    show firstTabStopIn, requestFocusInViewports;
import 'package:meta/meta.dart';

/// Moves focus to one place in a modal, and returns whether it could.
typedef ModalFocusRequest = bool Function();

/// Decides when focus may enter the content of one modal route, and where it
/// lands once loading has kept it out.
///
/// While open, a request runs at once. While shut, it is kept, and [open]
/// serves the control that held focus, then the requests from the latest one,
/// then the content's own ranks, then the shown page's first stop, then the
/// first Tab stop.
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

  final List<ModalFocusRequest> _requests = [];
  ModalFocusRequest? _pageStop;

  /// By owner in attach order, so a page's rank comes after the one it covers.
  final Map<Object, ModalFocusRequest> _ranks = {};

  bool get isShut => _isShut;

  /// The node to give focus back to later: while shut the one that held it,
  /// since loading parks the focus itself on the route's scope.
  FocusNode? get focused =>
      _isShut ? _held : FocusManager.instance.primaryFocus;

  void dispose() => node.dispose();

  /// Registers how [owner]'s content picks a control when neither the held one
  /// nor a kept request can take focus.
  void attachRank(Object owner, ModalFocusRequest take) => _ranks[owner] = take;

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

  /// Places the focus, unless it has left the route's scope, where loading
  /// parked it, such as to a dialog opened on top. Call after the frame that
  /// lets the content take focus.
  void open() {
    if (!_isShut) return;
    final held = _held;
    final waiting = [
      ..._requests.reversed,
      ..._ranks.values.toList().reversed,
      ?_pageStop,
    ];
    final isAsked = held != null || _requests.isNotEmpty || _pageStop != null;
    _isShut = false;
    _held = null;
    _requests.clear();
    _pageStop = null;
    if (!isAsked || !(node.enclosingScope?.hasPrimaryFocus ?? false)) return;
    // A node that left the tree keeps its context, never its parent.
    if (held != null && held.parent != null && held.canRequestFocus) {
      return requestFocusInViewports(held);
    }
    if (waiting.any((take) => take())) return;
    final stop = firstTabStopIn(node, reveal: false);
    if (stop != null) requestFocusInViewports(stop);
  }
}
