import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StratumShortcut and its pressed state are public through the '
      'package barrel', () {
    const shortcut = StratumShortcut(
      keyboardKey: StratumKey.command(),
      style: StratumShortcutStyle.subtle,
      state: FullWidgetState.pressed,
    );

    expect(shortcut.state, FullWidgetState.pressed);
    expect(shortcut.style, StratumShortcutStyle.subtle);
  });
}
