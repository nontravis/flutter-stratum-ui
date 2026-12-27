import 'package:meta/meta.dart';

/// The browser's full screen where there is no browser: it takes nothing.
///
/// Internal: no barrel exports this file.
@internal
class BrowserFullScreen {
  /// Whether the browser went full screen for this call.
  Future<bool> enter() async => false;

  Future<void> exit() async {}

  /// The browser leaving full screen by its own key or button.
  Stream<void> get left => const Stream.empty();
}
