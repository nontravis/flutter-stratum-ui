import 'package:flutter_stratum_ui/src/components/control/media_player/browser_full_screen.dart';
import 'package:meta/meta.dart';

/// The browser's full screen where there is no browser: it takes nothing.
///
/// Internal: no barrel exports this file.
@internal
BrowserFullScreen createBrowserFullScreen() => const _NoBrowserFullScreen();

class _NoBrowserFullScreen implements BrowserFullScreen {
  const new();

  @override
  Future<bool> enter() async => false;

  @override
  Future<void> exit() async {}

  @override
  Stream<void> get left => const Stream.empty();
}
