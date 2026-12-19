import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void invoke() {}

  test('is enabled unless disabled is set', () {
    final shortcut = StratumKeyboardShortcut(
      id: 'save',
      keys: const [StratumKey.primary(), StratumKey.character('S')],
      onInvoked: invoke,
    );

    expect(shortcut.disabled, isFalse);
  });

  test('an empty id asserts in debug', () {
    expect(
      () => StratumKeyboardShortcut(
        id: '',
        keys: const [StratumKey.character('S')],
        onInvoked: invoke,
      ),
      throwsAssertionError,
    );
  });

  test('keys with no key other than modifiers assert in debug', () {
    expect(
      () => StratumKeyboardShortcut(
        id: 'save',
        keys: const [StratumKey.control(), StratumKey.shift()],
        onInvoked: invoke,
      ),
      throwsA(
        isA<AssertionError>().having(
          (error) => error.message.toString(),
          'message',
          contains('one key other than'),
        ),
      ),
    );
  });

  test('two keys other than modifiers assert in debug', () {
    expect(
      () => StratumKeyboardShortcut(
        id: 'go',
        keys: const [StratumKey.character('G'), StratumKey.character('H')],
        onInvoked: invoke,
      ),
      throwsA(
        isA<AssertionError>().having(
          (error) => error.message.toString(),
          'message',
          contains('one key other than'),
        ),
      ),
    );
  });

  test('an empty key list asserts in debug', () {
    expect(
      () => StratumKeyboardShortcut(
        id: 'save',
        keys: const [],
        onInvoked: invoke,
      ),
      throwsAssertionError,
    );
  });
}
