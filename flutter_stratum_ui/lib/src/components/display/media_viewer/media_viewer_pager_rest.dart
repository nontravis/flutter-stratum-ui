import 'dart:async' show Timer;

import 'package:flutter/widgets.dart';

/// How near a whole page the pager counts as on it, as a part of a page.
const double _restTolerance = 1e-6;

/// Where the pager around [context] stands, in pages; null outside one.
double? _pagerPlaceOf(BuildContext context) {
  final pager = context.findAncestorStateOfType<ScrollableState>()?.position;
  if (pager == null || !pager.hasPixels || !pager.hasViewportDimension) {
    return null;
  }
  return pager.pixels / pager.viewportDimension;
}

/// Whether the pager around [context] rests on a whole page; true outside one.
///
/// A drag handed over from a zoomed or scrolling item moves the pager with no
/// scroll of its own, so the place counts too.
bool isMediaViewerPagerResting(BuildContext context) {
  final place = _pagerPlaceOf(context);
  if (place == null) return true;
  final isScrolling = context
      .findAncestorStateOfType<ScrollableState>()!
      .position
      .isScrollingNotifier
      .value;
  return !isScrolling && (place - place.roundToDouble()).abs() < _restTolerance;
}

/// Runs a callback once, after the first frame that finds the viewer at rest.
///
/// It asks for no frame of its own: whatever moves the viewer draws them.
class MediaViewerRestWait {
  /// Looks at [_isResting] after each frame until it holds or [cancel] runs.
  ///
  /// With [stillTime], a pager around [_context] that has stood still that
  /// long, as under a finger that holds it, ends the wait too.
  new(this._context, this._isResting, this._onRest, {this.stillTime}) {
    _look();
  }

  final BuildContext _context;
  final ValueGetter<bool> _isResting;
  final VoidCallback _onRest;
  final Duration? stillTime;
  bool _hasEnded = false;
  double? _place;
  Timer? _still;

  void _look() {
    final place = _pagerPlaceOf(_context);
    final stillTime = this.stillTime;
    if (stillTime != null && (_still == null || place != _place)) {
      _place = place;
      _still?.cancel();
      _still = Timer(stillTime, _end);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_hasEnded) return;
      _isResting() ? _end() : _look();
    });
  }

  void _end() {
    cancel();
    _onRest();
  }

  /// Ends the wait with no call.
  void cancel() {
    _hasEnded = true;
    _still?.cancel();
  }
}
