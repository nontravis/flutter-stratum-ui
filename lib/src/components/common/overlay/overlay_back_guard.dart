import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';

/// Makes a back press close an overlay before it pops the route.
///
/// While `isBlocking` is true a pop is refused and `onBack` runs, so the first
/// back closes the overlay and the next pops the route. The route's one entry
/// in the [OverlayRegistry] picks the topmost blocking overlay, the order
/// Escape closes in, so a refused pop closes one overlay.
@internal
class OverlayBackGuard {
  /// Guards the overlay [controller] opens; [onBack] closes it.
  new({
    required StratumOverlayController controller,
    required VoidCallback onBack,
  }) : _controller = controller,
       _onBack = onBack;

  final VoidCallback _onBack;
  final OverlayRegistry _registry = OverlayRegistry.instance;
  StratumOverlayController _controller;
  ModalRoute<Object?>? _route;
  RouteBack? _back;
  bool _isBlocking = false;

  /// The controller of the guarded overlay.
  set controller(StratumOverlayController value) {
    if (identical(value, _controller)) return;
    _back?.unblock(_controller);
    _controller = value;
    _sync();
  }

  /// Follows the route [context] sits on; call it from `didChangeDependencies`.
  void attach(BuildContext context) {
    final next = ModalRoute.of(context);
    if (next == _route) return;
    _release();
    _route = next;
    if (next != null) {
      _back = _registry.holdBack(next);
      _sync();
    }
  }

  /// Whether a back press is refused and closes the overlay.
  set isBlocking(bool value) {
    _isBlocking = value;
    _sync();
  }

  void _sync() {
    if (_isBlocking) {
      _back?.block(_controller, _onBack);
    } else {
      _back?.unblock(_controller);
    }
  }

  void _release() {
    _back?.unblock(_controller);
    final route = _route;
    if (route != null) _registry.releaseBack(route);
    _back = null;
    _route = null;
  }

  /// Releases the route entry.
  void dispose() => _release();
}
