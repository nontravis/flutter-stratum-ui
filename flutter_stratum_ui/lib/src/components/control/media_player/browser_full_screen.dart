import 'package:meta/meta.dart';

/// The browser's full screen of the whole page; `createBrowserFullScreen` of
/// the platform's file makes one.
///
/// Internal: no barrel exports this file.
@internal
abstract interface class BrowserFullScreen {
  /// Whether the browser went full screen for this call; false also where the
  /// page already was, which this leaves as it is.
  Future<bool> enter();

  /// Gives back the full screen this took, if the browser still has it.
  Future<void> exit();

  /// The browser leaving full screen by its own key or button.
  Stream<void> get left;
}
