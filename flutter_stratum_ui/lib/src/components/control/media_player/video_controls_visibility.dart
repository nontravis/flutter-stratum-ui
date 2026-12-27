import 'dart:async';

import 'package:flutter/foundation.dart';

/// How long the controls stay with no use and no hold.
const Duration _kRest = Duration(seconds: 3);

/// Whether the controls over a picture show: they hide after 3 s with no use,
/// unless something holds them or a screen reader runs. It knows nothing of
/// the player, so what else lies over a picture can follow one too.
///
/// Internal: no barrel exports this file.
@internal
class VideoControlsVisibility extends ChangeNotifier {
  /// Starts shown, with the rest running.
  new() {
    _restart();
  }

  // MARK: - Properties

  bool _isShown = true;
  bool _isScreenReaderOn = false;
  bool _isDisposed = false;
  final Set<Object> _holds = {};
  Timer? _rest;

  /// Whether the controls show.
  bool get isShown => _isShown;

  /// Whether a screen reader runs; the controls then never hide.
  bool get isScreenReaderOn => _isScreenReaderOn;

  set isScreenReaderOn(bool value) {
    if (_isScreenReaderOn == value) return;
    _isScreenReaderOn = value;
    if (value) _show();
    _restart();
  }

  // MARK: - Public Methods

  /// Reads a pointer move, a tap, or a key: shows the controls, and starts
  /// their rest again.
  void noteUse() {
    _show();
    _restart();
  }

  /// Reads a finger tap: shows hidden controls, and hides shown ones that
  /// nothing keeps.
  void toggle() {
    if (!_isShown) {
      noteUse();
    } else if (!_isKept) {
      _hide();
    }
  }

  /// Reads a mouse that left the player: hides the controls at once, unless
  /// something keeps them.
  void leave() {
    if (_isShown && !_isKept) _hide();
  }

  /// Keeps the controls shown for [reason] while [isOn], such as an open menu,
  /// a focused control, or a paused clip. The end of the last hold starts a
  /// whole rest, and tells no listener.
  void hold(Object reason, {required bool isOn}) {
    if (isOn) {
      if (!_holds.add(reason)) return;
      _show();
    } else if (!_holds.remove(reason)) {
      return;
    }
    _restart();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _rest?.cancel();
    super.dispose();
  }

  // MARK: - Private Methods

  bool get _isKept => _holds.isNotEmpty || _isScreenReaderOn;

  void _show() {
    if (_isShown) return;
    _isShown = true;
    notifyListeners();
  }

  void _hide() {
    _rest?.cancel();
    _isShown = false;
    notifyListeners();
  }

  void _restart() {
    _rest?.cancel();
    if (_isDisposed || _isKept || !_isShown) return;
    _rest = Timer(_kRest, _hide);
  }
}
