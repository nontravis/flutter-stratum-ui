import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

/// What the top navigation bar holds besides its slots.
enum StratumTopNavigationType {
  /// The plain bar with only its slots.
  base,

  /// The bar that shows a brand mark.
  brand,

  /// The bar that holds a search field.
  search,

  /// The bar that shows the page title.
  title,
}

/// Where the top navigation bar sits on the page.
enum StratumTopNavigationPosition {
  /// Across the top of the page.
  normal,

  /// Above a side drawer, on the right of the page.
  rightSide,
}

/// Where the middle part of a phone's base or title bar sits.
enum StratumTopNavigationAlign {
  /// The center slot fills the room between the sides, and the title follows
  /// the back control.
  start,

  /// The center slot, or the icon, title, badge, and info control, sits in the
  /// middle of the bar.
  center,
}

/// The look a window gives the top navigation bar.
enum TopNavigationPlatform {
  /// The look of a watch or phone window.
  mobile,

  /// The look of a tablet, desktop, or big desktop window.
  desktop,
}

/// Returns the bar look of a window of [size].
TopNavigationPlatform topNavigationPlatformOf(WindowSize size) =>
    switch (size) {
      WindowSize.watch || WindowSize.mobile => TopNavigationPlatform.mobile,
      WindowSize.tablet ||
      WindowSize.desktop ||
      WindowSize.bigDesktop => TopNavigationPlatform.desktop,
    };
