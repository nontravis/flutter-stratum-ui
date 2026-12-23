// Imports the package barrel on purpose, to prove these symbols are public.
// ignore_for_file: stratum_lint/stratum_no_own_barrel_import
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

  test('StratumLargeShortcut and StratumLargeShortcutGroup are public '
      'through the package barrel with every documented param', () {
    void noop() {}
    const customStyle = WidgetStyle(backgroundColor: Color(0xFF123456));

    final cap = StratumLargeShortcut(
      keyboardKey: const StratumKey.character('K'),
      darkKeys: true,
      state: FullWidgetState.pressed,
      disabled: true,
      pressesOnKey: true,
      onPressed: noop,
      semanticLabel: 'Key K',
      customStyle: customStyle,
    );
    const group = StratumLargeShortcutGroup(
      keys: [StratumKey.command(), StratumKey.character('K')],
      showBackground: false,
      darkKeys: true,
      pressesOnKey: true,
      semanticLabel: 'Command K',
      customStyle: customStyle,
    );

    expect(cap.keyboardKey, const StratumKey.character('K'));
    expect(cap.darkKeys, isTrue);
    expect(cap.state, FullWidgetState.pressed);
    expect(cap.disabled, isTrue);
    expect(cap.pressesOnKey, isTrue);
    expect(cap.onPressed, noop);
    expect(cap.semanticLabel, 'Key K');
    expect(cap.customStyle, customStyle);
    expect(group.keys, hasLength(2));
    expect(group.showBackground, isFalse);
    expect(group.darkKeys, isTrue);
    expect(group.pressesOnKey, isTrue);
    expect(group.semanticLabel, 'Command K');
    expect(group.customStyle, customStyle);
  });
}
