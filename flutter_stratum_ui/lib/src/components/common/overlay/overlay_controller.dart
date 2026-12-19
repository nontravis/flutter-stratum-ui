import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Opens and closes an overlay from code.
///
/// The widget that takes it listens to it and shows or hides its overlay;
/// the caller owns it and disposes it. One host per controller: hand it to
/// one widget at a time, since two would close each other's overlay.
class StratumOverlayController extends ChangeNotifier {
  bool _isOpen = false;
  bool _isDisposed = false;
  int _hostCount = 0;

  /// Whether the overlay is open or opening; false once disposed.
  bool get isOpen => !_isDisposed && _isOpen;

  /// Opens the overlay at once.
  void open() => _set(true);

  /// Closes the overlay; it fades out.
  void close() => _set(false);

  /// Records a widget that shows this controller's overlay.
  ///
  /// Asserts after the frame when two widgets show it at once; checking then
  /// lets one host hand the controller to another within a frame.
  @internal
  void attachHost() {
    _hostCount++;
    if (kDebugMode && _hostCount > 1) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _debugOneHost());
    }
  }

  void _debugOneHost() {
    assert(
      _isDisposed || _hostCount <= 1,
      'A StratumOverlayController was given to two widgets at once. Use one '
      'host per controller: give each overlay its own controller.',
    );
  }

  /// Forgets a widget recorded by [attachHost].
  @internal
  void detachHost() => _hostCount--;

  /// Closes the overlay when no widget shows it and the owner has not
  /// disposed the controller.
  @internal
  void closeIfUnhosted() {
    if (_isDisposed || _hostCount > 0) return;
    close();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _set(bool value) {
    assert(!_isDisposed, 'A disposed StratumOverlayController was used.');
    if (_isOpen == value) return;
    _isOpen = value;
    notifyListeners();
  }
}
