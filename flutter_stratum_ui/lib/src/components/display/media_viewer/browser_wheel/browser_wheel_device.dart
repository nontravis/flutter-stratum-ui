import 'dart:ui' show Offset;

import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_wheel.dart'
    show mediaViewerWheelBurstGap;

/// How a browser makes the numbers of its wheel events, which is what tells a
/// trackpad from a mouse.
enum BrowserWheelMaker {
  /// Chrome or Edge on Windows.
  chromiumOnWindows,

  /// Chrome or Edge on Linux and ChromeOS.
  chromiumOnLinux,

  /// Any other browser, whose events Flutter tells apart by itself.
  other,
}

/// Tells whether a trackpad sent a wheel event that Flutter calls a mouse's.
///
/// Flutter knows a trackpad by a legacy delta of three times the delta, which
/// holds on macOS alone. Elsewhere Chromium shows its two devices so:
/// - momentum comes from a trackpad only;
/// - a mouse wheel turns along one axis in one event;
/// - on Windows a trackpad's delta is a whole number of px before the page's
///   zoom, and its legacy delta equals it, while a mouse's is 120 for a notch
///   of 100 px, or 33.3 px for each line the person set, which shows once a
///   step is long enough for the rounding of the legacy delta;
/// - on Linux it is the mouse whose delta is whole before the zoom, while a
///   trackpad's has a fraction, and momentum has no legacy delta.
///
/// An event that shows none of these is the mouse's, so a mouse wheel of any
/// resolution stays one, unless its stream has already shown a trackpad.
class BrowserWheelDevice {
  new(this.maker);

  /// The page zooms of Chromium's menu.
  static const List<double> _zooms = [
    1 / 4, 1 / 3, 1 / 2, 2 / 3, 3 / 4, 4 / 5, 9 / 10, 1, 11 / 10, 5 / 4, //
    3 / 2, 7 / 4, 2, 5 / 2, 3, 4, 5,
  ];

  /// The px from which a step on Windows tells the two apart: 1 px between the
  /// deltas is rounding, and at 4 lines a notch, the nearest a mouse comes to a
  /// trackpad, they differ by a tenth.
  static const double _tellingStep = 11;

  /// How far a whole number of px may read from one: Chromium computes in
  /// 32-bit floats.
  static const double _rounding = 1e-3;

  final BrowserWheelMaker maker;

  Duration? _lastAt;
  bool _isTrackpad = false;

  /// Whether a trackpad sent the event at [at] of [delta] px with the legacy
  /// delta [legacy], whose sign is the other way round.
  bool isTrackpad(
    Duration at, {
    required Offset delta,
    required Offset legacy,
    required bool? isMomentum,
  }) {
    final last = _lastAt;
    _lastAt = at;
    if (last == null || at - last > mediaViewerWheelBurstGap) {
      _isTrackpad = false;
    }
    if (isMomentum ?? false) return _isTrackpad = true;
    return _isTrackpad = switch (maker) {
      BrowserWheelMaker.chromiumOnWindows =>
        _isEqual(delta.dx, legacy.dx) &&
            _isEqual(delta.dy, legacy.dy) &&
            !_isUneven(delta) &&
            (_isTrackpad ||
                _isOnBothAxes(delta) ||
                delta.distance >= _tellingStep),
      BrowserWheelMaker.chromiumOnLinux =>
        _isTrackpad ||
            _isOnBothAxes(delta) ||
            _isUneven(delta) ||
            _hasNoLegacy(delta, legacy),
      BrowserWheelMaker.other => false,
    };
  }

  /// Whether [legacy] is [delta] cut to a whole number.
  static bool _isEqual(double delta, double legacy) {
    final rest = delta.abs() - legacy.abs();
    return rest > -_rounding && rest < 1 + _rounding;
  }

  static bool _isOnBothAxes(Offset delta) => delta.dx != 0 && delta.dy != 0;

  /// Whether [delta] is no whole number of px at any zoom of the page.
  static bool _isUneven(Offset delta) => !_zooms.any(
    (zoom) => _isWhole(delta.dx * zoom) && _isWhole(delta.dy * zoom),
  );

  static bool _isWhole(double px) =>
      (px - px.roundToDouble()).abs() < _rounding;

  static bool _hasNoLegacy(Offset delta, Offset legacy) =>
      legacy == Offset.zero && delta.distance >= 1 + _rounding;
}
