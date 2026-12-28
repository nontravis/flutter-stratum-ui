import 'package:flutter/services.dart' show KeyEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_keys.dart';
import 'package:meta/meta.dart';

/// Keeps the viewer's own keys from an item under an open menu: while the focus
/// is in a menu that [child] opened, a key that pages, pans, steps, or zooms
/// stops here once the menu has left it. Every other key goes on, Escape too.
@internal
class MediaViewerMenuKeys extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  static final Set<LogicalKeyboardKey> _viewerKeys = {
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.pageUp,
    LogicalKeyboardKey.pageDown,
    LogicalKeyboardKey.equal,
    LogicalKeyboardKey.add,
    LogicalKeyboardKey.numpadAdd,
    LogicalKeyboardKey.minus,
    LogicalKeyboardKey.numpadSubtract,
    LogicalKeyboardKey.digit0,
    LogicalKeyboardKey.numpad0,
  };

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: (_, event) => _onKey(context, event),
    child: child,
  );

  static KeyEventResult _onKey(BuildContext context, KeyEvent event) =>
      _viewerKeys.contains(event.logicalKey) && isFocusInMenuUnder(context)
      ? KeyEventResult.skipRemainingHandlers
      : KeyEventResult.ignored;
}
