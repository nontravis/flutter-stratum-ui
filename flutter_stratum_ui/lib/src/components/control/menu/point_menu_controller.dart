import 'dart:ui' show Offset;

import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';

/// Opens a `StratumPopupMenu.atPoint` at a point of the window from code, such
/// as a long press or a right click.
///
/// The caller owns it and disposes it.
class StratumPointMenuController extends StratumOverlayController {
  Offset? _point;

  /// The window point the menu opens at, in global coordinates; null before
  /// the first [openAt].
  Offset? get point => _point;

  @override
  void open() {
    assert(_point != null, 'Open a point menu with openAt.');
    super.open();
  }

  /// Opens the menu at [globalPosition], a point in global coordinates such as
  /// a pointer event's `globalPosition`.
  ///
  /// It does nothing while the menu is open.
  void openAt(Offset globalPosition) {
    if (isOpen) return;
    _point = globalPosition;
    open();
  }
}
