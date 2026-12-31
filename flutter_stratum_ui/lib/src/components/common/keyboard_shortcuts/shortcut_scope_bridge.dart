import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_press.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';

/// Gives a sheet pushed outside its opener's scopes the shortcuts of those
/// scopes, as a menu anchored beside the opener has.
///
/// A shortcut resolved below it finds the scopes from [opener] up, nearest
/// first, after any scope declared inside the sheet. A key the sheet leaves
/// unhandled runs the matching shortcut of those scopes. After a shortcut
/// found through it runs, [onShortcutRun] closes the sheet.
@internal
class ShortcutScopeBridge extends StatefulWidget {
  const new({
    super.key,
    required this.opener,
    required this.child,
    required this.onShortcutRun,
  });

  /// The nearest scope link above the widget that opened the sheet, read
  /// while that widget was still active; null with no scope above it.
  final ShortcutLink? opener;

  final Widget child;

  final VoidCallback onShortcutRun;

  @override
  State<ShortcutScopeBridge> createState() => _ShortcutScopeBridgeState();
}

class _ShortcutScopeBridgeState extends State<ShortcutScopeBridge> {
  late final ShortcutLink _link = ShortcutLink.bridge(
    parent: () => widget.opener,
    onRun: () => widget.onShortcutRun(),
  );

  // The opener sits outside this subtree, so the bridge listens to its link
  // for each chain change instead of depending on it.
  @override
  void initState() {
    super.initState();
    widget.opener?.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(ShortcutScopeBridge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.opener == widget.opener) return;
    oldWidget.opener?.removeListener(_rebuild);
    widget.opener?.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.opener?.removeListener(_rebuild);
    _link.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => ShortcutLinkScope(
    link: _link,
    chain: widget.opener?.chain ?? const [],
    child: ShortcutPressScope(
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) => _link.handleKey(event),
        child: widget.child,
      ),
    ),
  );
}
