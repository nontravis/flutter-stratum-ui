import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

/// Where the top navigation bar sits on the page.
enum StratumTopNavigationPosition {
  /// Across the top of the page.
  normal,

  /// Above a side drawer, on the right of the page.
  rightSide,
}

/// Where the middle part of a phone's brand and menu bar or title bar sits.
enum StratumTopNavigationAlign {
  /// The center slot fills the room between the sides, and the title follows
  /// the back control.
  start,

  /// The center slot, or the icon, title, badge, and info control, sits in the
  /// middle of the bar.
  center,
}

/// The look a top navigation bar draws.
enum TopNavigationLook {
  /// The look of a watch or phone window.
  phone,

  /// The look of a header above a side drawer on a wider window.
  rightSide,

  /// The look of a bar on a tablet or wider window.
  desktop,
}

/// Returns the bar look of a window of [size] at [position]; a watch or phone
/// window ignores [position].
TopNavigationLook topNavigationLookOf(
  WindowSize size, {
  StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
}) => switch (size) {
  WindowSize.watch || WindowSize.mobile => TopNavigationLook.phone,
  WindowSize.tablet || WindowSize.desktop || WindowSize.bigDesktop =>
    position == StratumTopNavigationPosition.rightSide
        ? TopNavigationLook.rightSide
        : TopNavigationLook.desktop,
};
