import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/assertion_matchers.dart';

const _declared = [StratumKey.primary(), StratumKey.character('S')];
const _saveAll = [
  StratumKey.primary(),
  StratumKey.shift(),
  StratumKey.character('S'),
];
const _windowsSave = [
  StratumKey.control(),
  StratumKey.shift(),
  StratumKey.character('S'),
];

void main() {
  group('StratumShortcutOverride', () {
    test('overrides with equal keys are equal', () {
      expect(
        StratumShortcutOverride.keys(_saveAll),
        StratumShortcutOverride.keys(_saveAll),
      );
      expect(
        StratumShortcutOverride.platforms({TargetPlatform.windows: _saveAll}),
        StratumShortcutOverride.platforms({TargetPlatform.windows: _saveAll}),
      );
      expect(
        const StratumShortcutOverride.off(),
        const StratumShortcutOverride.off(),
      );
    });

    test('overrides with other keys differ', () {
      expect(
        StratumShortcutOverride.keys(_saveAll),
        isNot(StratumShortcutOverride.keys(_windowsSave)),
      );
      expect(
        StratumShortcutOverride.keys(_saveAll),
        isNot(
          StratumShortcutOverride.platforms({TargetPlatform.windows: _saveAll}),
        ),
      );
    });

    test('keys replace the declared keys on every platform', () {
      final override = StratumShortcutOverride.keys(_saveAll);

      for (final platform in TargetPlatform.values) {
        expect(override.keysFor(platform, _declared), _saveAll);
      }
    });

    test('platforms replace the declared keys only on the platforms named', () {
      final override = StratumShortcutOverride.platforms({
        TargetPlatform.windows: _windowsSave,
      });

      expect(override.keysFor(TargetPlatform.windows, _declared), _windowsSave);
      expect(override.keysFor(TargetPlatform.macOS, _declared), _declared);
    });

    test('off leaves no keys', () {
      expect(
        const StratumShortcutOverride.off().keysFor(
          TargetPlatform.macOS,
          _declared,
        ),
        isNull,
      );
    });

    test('empty keys assert in debug', () {
      expect(
        () => StratumShortcutOverride.keys(const []),
        throwsA(isAssertionNaming('must not be empty')),
      );
    });

    test('keys with two keys other than modifiers assert in debug', () {
      expect(
        () => StratumShortcutOverride.keys(const [
          StratumKey.character('G'),
          StratumKey.character('H'),
        ]),
        throwsA(isAssertionNaming('one key other than')),
      );
    });

    test('an empty platform entry asserts in debug', () {
      expect(
        () => StratumShortcutOverride.platforms(const {
          TargetPlatform.windows: [],
        }),
        throwsA(isAssertionNaming('must not be empty')),
      );
    });

    test('a platform entry with only modifiers asserts in debug', () {
      expect(
        () => StratumShortcutOverride.platforms(const {
          TargetPlatform.windows: [StratumKey.control()],
        }),
        throwsA(isAssertionNaming('one key other than')),
      );
    });
  });
}
