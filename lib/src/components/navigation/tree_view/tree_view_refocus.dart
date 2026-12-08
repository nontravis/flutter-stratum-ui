import 'package:flutter_stratum_ui/src/src.dart';

/// Replaces [treeViewRefocuses] in a debug build or a test; null keeps the
/// platform's value.
///
/// Library-internal: the barrel never exports it; tests set it to run the web
/// path off the web.
@visibleForTesting
bool? debugTreeViewRefocusOverride;

/// Whether the tree takes back its own keyboard focus after a row opens or
/// closes; true on the web only.
bool get treeViewRefocuses {
  var value = kIsWeb;
  assert(() {
    value = debugTreeViewRefocusOverride ?? value;
    return true;
  }(), 'The override applies in a debug build only.');
  return value;
}
