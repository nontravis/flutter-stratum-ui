import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Turns the browser's own context menu off for the page's life.
///
/// On the web, Flutter builds no context menu of its own while the browser
/// menu is on. A no-op off the web. A test replaces it to count the calls,
/// since `BrowserContextMenu.disableContextMenu` asserts `kIsWeb`.
@internal
Future<void> Function() disableBrowserContextMenu = kIsWeb
    ? BrowserContextMenu.disableContextMenu
    : _noop;

Future<void> _noop() async {}
