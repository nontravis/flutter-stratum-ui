import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/enclosing_routes.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:meta/meta.dart';

/// Counts the item a chart's own input reads as an open tooltip of the app, so
/// Escape or another tooltip clears it, wherever the chart names it.
@internal
class ChartReadingEntry implements OverlayParticipant {
  /// [_clear] ends the reading.
  new(this._clear);

  final VoidCallback _clear;
  BuildContext? _host;
  List<ModalRoute<Object?>> _routes = const [];
  bool _isOpen = false;

  @override
  OverlayKind get kind => OverlayKind.tooltip;

  /// Only a back press asks an overlay for this, and no reading blocks one.
  @override
  final StratumOverlayController controller = StratumOverlayController();

  /// The registry asks an open entry alone, which has a host.
  @override
  BuildContext get context => _host!;

  @override
  bool get keepsTriggerTooltip => false;

  @override
  List<ModalRoute<Object?>> get routes => _routes;

  @override
  bool get isOnCurrentRoute => areAllCurrent(_routes);

  @override
  bool get staysOpenUnderRoute => false;

  @override
  void dismiss() => _clear();

  @override
  void dismissByEscape() => _clear();

  /// Whether the item is named on screen and counts as open.
  bool get isOpen => _isOpen;

  set isOpen(bool isOpen) {
    if (isOpen == _isOpen) return;
    _isOpen = isOpen;
    if (isOpen) {
      OverlayRegistry.instance.opened(this);
      // The overlay it replaced may have had the app end this reading
      // meanwhile.
      if (!_isOpen) OverlayRegistry.instance.closed(this);
    } else {
      OverlayRegistry.instance.closed(this);
    }
  }

  /// Puts the entry under [host], again whenever the routes above it change.
  // The routes are read here so Escape never looks up the tree.
  void attach(BuildContext host) {
    _host = host;
    _routes = enclosingRoutesOf(host);
  }

  /// Closes the entry once [host] leaves the page; nothing when another host
  /// has taken it over, as one that replaces [host] attaches first.
  void detach(BuildContext host) {
    if (!identical(host, _host)) return;
    isOpen = false;
    _host = null;
    _routes = const [];
  }

  void dispose() {
    isOpen = false;
    controller.dispose();
  }
}
