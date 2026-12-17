import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = builtInLabelsFor(const Locale('en'));

  group('a label', () {
    test('replaces the glyph, the word, and the spoken name', () {
      const key = StratumKey.control(label: 'Ctrl');

      expect(key.glyph(), 'Ctrl');
      expect(key.word(en), 'Ctrl');
      expect(key.spokenName(en), 'Ctrl');
    });

    test('replaces a character key the same way', () {
      const key = StratumKey.character('K', label: 'Kay');

      expect(key.glyph(), 'Kay');
      expect(key.word(en), 'Kay');
      expect(key.spokenName(en), 'Kay');
    });

    test('shows exactly as given in the word, with no lower-casing', () {
      expect(const StratumKey.shift(label: 'SHIFT').word(en), 'SHIFT');
    });

    test('never changes which hardware key the cap matches', () {
      const key = StratumKey.control(label: 'Ctrl');

      expect(key.isDownIn({LogicalKeyboardKey.controlLeft}), isTrue);
      expect(key.isDownIn({LogicalKeyboardKey.controlRight}), isTrue);
      expect(key.isDownIn({LogicalKeyboardKey.shiftLeft}), isFalse);
    });
  });

  group('an empty label', () {
    test('asserts in debug on every factory', () {
      expect(() => StratumKey.shift(label: ''), throwsAssertionError);
      expect(() => StratumKey.control(label: ''), throwsAssertionError);
      expect(() => StratumKey.option(label: ''), throwsAssertionError);
      expect(() => StratumKey.command(label: ''), throwsAssertionError);
      expect(() => StratumKey.character('K', label: ''), throwsAssertionError);
    });
  });

  test('an empty character asserts in debug', () {
    expect(() => StratumKey.character(''), throwsAssertionError);
  });

  group('word', () {
    test('lower-cases the built-in modifier word', () {
      expect(const StratumKey.shift().word(en), 'shift');
      expect(const StratumKey.control().word(en), 'control');
      expect(const StratumKey.option().word(en), 'option');
      expect(const StratumKey.command().word(en), 'command');
    });

    test('keeps a character as given', () {
      expect(const StratumKey.character('K').word(en), 'K');
    });
  });

  group('glyph', () {
    test('reads the modifier glyph', () {
      expect(const StratumKey.shift().glyph(), '⇧');
      expect(const StratumKey.control().glyph(), '⌃');
      expect(const StratumKey.option().glyph(), '⌥');
      expect(const StratumKey.command().glyph(), '⌘');
    });

    test('reads a character as given', () {
      expect(const StratumKey.character('k').glyph(), 'k');
    });
  });

  group('spokenName', () {
    test('reads each modifier by its built-in word as is', () {
      expect(const StratumKey.shift().spokenName(en), 'Shift');
      expect(const StratumKey.control().spokenName(en), 'Control');
      expect(const StratumKey.option().spokenName(en), 'Option');
      expect(const StratumKey.command().spokenName(en), 'Command');
    });

    for (final (character, spoken) in [
      ('Esc', 'Escape'),
      ('Escape', 'Escape'),
      ('esc', 'Escape'),
      (' ', 'Space'),
      ('Enter', 'Return'),
      ('Space', 'Space'),
      ('↑', 'Up arrow'),
      ('↓', 'Down arrow'),
      ('←', 'Left arrow'),
      ('→', 'Right arrow'),
      ('↵', 'Return'),
      ('Return', 'Return'),
      ('⌫', 'Backspace'),
      ('Backspace', 'Backspace'),
    ]) {
      test('reads the alias $character as $spoken', () {
        expect(StratumKey.character(character).spokenName(en), spoken);
      });
    }

    test('reads a plain character as the character', () {
      expect(const StratumKey.character('K').spokenName(en), 'K');
    });
  });

  group('modifier sides', () {
    for (final (key, left, right) in [
      (
        const StratumKey.shift(),
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.shiftRight,
      ),
      (
        const StratumKey.control(),
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.controlRight,
      ),
      (
        const StratumKey.option(),
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.altRight,
      ),
      (
        const StratumKey.command(),
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.metaRight,
      ),
    ]) {
      test('${key.spokenName(en)} is down on either side only', () {
        expect(key.isDownIn({left}), isTrue);
        expect(key.isDownIn({right}), isTrue);
        expect(key.isDownIn({LogicalKeyboardKey.keyA}), isFalse);
        expect(key.isDownIn(const {}), isFalse);
      });
    }
  });

  group('primary', () {
    for (final (platform, resolved) in [
      (TargetPlatform.macOS, const StratumKey.command()),
      (TargetPlatform.iOS, const StratumKey.command()),
      (TargetPlatform.android, const StratumKey.control()),
      (TargetPlatform.windows, const StratumKey.control()),
      (TargetPlatform.linux, const StratumKey.control()),
      (TargetPlatform.fuchsia, const StratumKey.control()),
    ]) {
      test('resolves to ${resolved.spokenName(en)} on $platform', () {
        expect(const StratumKey.primary().resolvedFor(platform), resolved);
      });
    }

    test('keeps its label on the key it resolves to', () {
      expect(
        const StratumKey.primary(label: 'Mod')
            .resolvedFor(TargetPlatform.macOS),
        const StratumKey.command(label: 'Mod'),
      );
    });

    test('leaves every other key as it is', () {
      for (final key in [
        const StratumKey.shift(),
        const StratumKey.control(),
        const StratumKey.option(),
        const StratumKey.command(),
        const StratumKey.character('K'),
      ]) {
        expect(key.resolvedFor(TargetPlatform.macOS), key);
      }
    });

    test('an empty label asserts in debug', () {
      expect(() => StratumKey.primary(label: ''), throwsAssertionError);
    });

    for (final (platform, resolved) in [
      (TargetPlatform.macOS, const StratumKey.command()),
      (TargetPlatform.windows, const StratumKey.control()),
    ]) {
      test('reads as the resolved key on $platform', () {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        const key = StratumKey.primary();

        expect(key.glyph(), resolved.glyph());
        expect(key.word(en), resolved.word(en));
        expect(key.spokenName(en), resolved.spokenName(en));
      });
    }

    test('is down on meta under macOS and on control under Windows', () {
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      const key = StratumKey.primary();
      final meta = {LogicalKeyboardKey.metaLeft};
      final control = {LogicalKeyboardKey.controlRight};

      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(key.isDownIn(meta), isTrue);
      expect(key.isDownIn(control), isFalse);

      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(key.isDownIn(control), isTrue);
      expect(key.isDownIn(meta), isFalse);
    });
  });

  group('a character key', () {
    test('is down when a key with its label is down, case ignored', () {
      expect(
        const StratumKey.character('k').isDownIn({LogicalKeyboardKey.keyK}),
        isTrue,
      );
      expect(
        const StratumKey.character('K').isDownIn({LogicalKeyboardKey.keyK}),
        isTrue,
      );
      expect(
        const StratumKey.character('F1').isDownIn({LogicalKeyboardKey.f1}),
        isTrue,
      );
    });

    test('is up when only another key is down', () {
      const key = StratumKey.character('K');

      expect(key.isDownIn({LogicalKeyboardKey.keyJ}), isFalse);
      expect(key.isDownIn(const {}), isFalse);
    });

    for (final (character, logicalKey) in [
      ('Esc', LogicalKeyboardKey.escape),
      ('escape', LogicalKeyboardKey.escape),
      ('Space', LogicalKeyboardKey.space),
      (' ', LogicalKeyboardKey.space),
      ('↑', LogicalKeyboardKey.arrowUp),
      ('↓', LogicalKeyboardKey.arrowDown),
      ('←', LogicalKeyboardKey.arrowLeft),
      ('→', LogicalKeyboardKey.arrowRight),
      ('↵', LogicalKeyboardKey.enter),
      ('Return', LogicalKeyboardKey.enter),
      ('⌫', LogicalKeyboardKey.backspace),
      ('BACKSPACE', LogicalKeyboardKey.backspace),
    ]) {
      test('names the alias $character down by its mapped key only', () {
        final key = StratumKey.character(character);

        expect(key.isDownIn({logicalKey}), isTrue);
        expect(key.isDownIn({LogicalKeyboardKey.keyA}), isFalse);
      });
    }

    test('is down when the logical key it was given is down', () {
      const key = StratumKey.character(
        '1',
        logicalKey: LogicalKeyboardKey.numpad1,
      );

      expect(key.isDownIn({LogicalKeyboardKey.numpad1}), isTrue);
    });

    test('names a shifted symbol through the logical key of its unshifted '
        'key', () {
      const bare = StratumKey.character('?');
      const named = StratumKey.character(
        '?',
        logicalKey: LogicalKeyboardKey.slash,
      );

      expect(bare.isDownIn({LogicalKeyboardKey.slash}), isFalse);
      expect(named.isDownIn({LogicalKeyboardKey.slash}), isTrue);
    });

    test('marks two keys down when both are held together', () {
      final down = {LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.keyS};

      expect(const StratumKey.command().isDownIn(down), isTrue);
      expect(const StratumKey.character('S').isDownIn(down), isTrue);
      expect(const StratumKey.character('D').isDownIn(down), isFalse);
    });
  });

  test('two equal keys are equal and differ from a labelled one', () {
    expect(const StratumKey.command(), const StratumKey.command());
    expect(
      const StratumKey.character('K'),
      isNot(const StratumKey.character('K', label: 'Kay')),
    );
  });
}
