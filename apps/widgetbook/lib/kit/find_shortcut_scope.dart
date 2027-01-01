import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Builds a field whose shown shortcut moves the focus to it, as a search
/// shortcut of an app does.
class FindShortcutScope extends StatefulWidget {
  const FindShortcutScope({
    super.key,
    required this.isDeclared,
    required this.builder,
  });

  /// Whether the field has the shortcut; without it [builder] gets null.
  final bool isDeclared;

  /// Draws the field with the focus node and the shortcut it takes.
  final Widget Function(FocusNode focusNode, StratumKeyboardShortcut? shortcut)
  builder;

  @override
  State<FindShortcutScope> createState() => _FindShortcutScopeState();
}

class _FindShortcutScopeState extends State<FindShortcutScope> {
  final _focusNode = FocusNode();

  late final _shortcut = StratumKeyboardShortcut(
    id: 'find',
    keys: const [StratumKey.primary(), StratumKey.character('K')],
    onInvoked: _focusNode.requestFocus,
  );

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.isDeclared
      ? StratumShortcutScope(
          shortcuts: [_shortcut],
          child: widget.builder(_focusNode, _shortcut),
        )
      : widget.builder(_focusNode, null);
}
