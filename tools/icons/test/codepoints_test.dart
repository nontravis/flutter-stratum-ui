import 'dart:convert';
import 'dart:io';

import 'package:stratum_icons_tool/codepoints.dart';
import 'package:test/test.dart';

void main() {
  group('assignCodepoints', () {
    const shipped = {'bell': 0xE000, 'cat': 0xE001};

    // Covers a re-exported shape keeping its set list, and an insert that
    // sorts between two shipped sets.
    for (final (name, sets, expected) in [
      ('an unchanged set list', ['bell', 'cat'], shipped),
      (
        'a set inserted mid-sort',
        ['bell', 'bird', 'cat'],
        {...shipped, 'bird': 0xE002},
      ),
      ('a removed set', ['cat'], shipped),
    ]) {
      test('keeps every shipped codepoint for $name', () {
        expect(assignCodepoints(shipped: shipped, sets: sets), expected);
      });
    }

    test('gives a new set one codepoint above the highest shipped one', () {
      expect(
        assignCodepoints(
          shipped: const {'bell': 0xE000},
          sets: ['bell', 'cat'],
        ),
        {'bell': 0xE000, 'cat': 0xE001},
      );
    });

    test('starts at 0xE000 when nothing is shipped, in sorted set order', () {
      expect(assignCodepoints(shipped: const {}, sets: ['cat', 'bell']), {
        'bell': 0xE000,
        'cat': 0xE001,
      });
    });

    test('never reuses the codepoint of a removed set', () {
      final result = assignCodepoints(shipped: shipped, sets: ['bell', 'ant']);
      expect(result['ant'], 0xE002);
      expect(result['cat'], 0xE001);
    });
  });

  group('checkCodepoints', () {
    List<String> lines(Map<String, int> shipped) => [
      for (final problem in checkCodepoints(shipped)) '$problem',
    ];

    test('returns no problem for distinct codepoints from 0xE000', () {
      expect(checkCodepoints({'bell': 0xE000, 'cat': 0xE001}), isEmpty);
    });

    test('lists every key of a shared codepoint', () {
      expect(
        lines({'ant': 0xE000, 'bell': 0xE001, 'cat': 0xE001, 'dog': 0xE001}),
        [
          'bell: 0xE001 shared-codepoint',
          'cat: 0xE001 shared-codepoint',
          'dog: 0xE001 shared-codepoint',
        ],
      );
    });

    test('lists a codepoint below 0xE000', () {
      expect(lines({'bell': 0xDFFF}), ['bell: 0xDFFF below-private-use']);
    });

    test('lists a key once for each rule it breaks', () {
      expect(lines({'bell': 0x41, 'cat': 0x41}), [
        'bell: 0x41 below-private-use',
        'bell: 0x41 shared-codepoint',
        'cat: 0x41 below-private-use',
        'cat: 0x41 shared-codepoint',
      ]);
    });
  });

  group('codepoints file', () {
    late Directory folder;

    setUp(() => folder = Directory.systemTemp.createTempSync('codepoints'));
    tearDown(() => folder.deleteSync(recursive: true));

    test('reads a missing file as an empty map', () {
      expect(readCodepoints(File('${folder.path}/none.json')), isEmpty);
    });

    test('round-trips and writes sorted keys', () {
      final file = File('${folder.path}/codepoints.json');
      writeCodepoints(file, {'cat': 0xE001, 'bell': 0xE000});

      expect(readCodepoints(file), {'bell': 0xE000, 'cat': 0xE001});
      final written =
          jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      expect(written.keys.toList(), ['bell', 'cat']);
    });
  });

  test(
    'puts the anchor one above the highest codepoint, removed sets included',
    () {
      expect(anchorCodepoint({'bell': 0xE000, 'cat': 0xE001}), 0xE002);
      // A removed set keeps its entry, so the anchor stays above its codepoint.
      expect(anchorCodepoint({'bell': 0xE000, 'gone': 0xE007}), 0xE008);
      expect(anchorCodepoint({}), firstCodepoint);
    },
  );

  test('keys the committed codepoint map by set name, one entry per set', () {
    final keys = (jsonDecode(
      File('codepoints.json').readAsStringSync(),
    ) as Map<String, Object?>).keys;
    final sets = {
      for (final file in Directory('svg').listSync().whereType<File>())
        if (file.path.endsWith('.svg'))
          file.uri.pathSegments.last.replaceFirst(
            RegExp(r'-(thin|light|regular|bold|fill|duotone)\.svg$'),
            '',
          ),
    };
    expect(
      keys.where(
        (k) => RegExp(r'-(thin|light|regular|bold|fill|duotone)$').hasMatch(k),
      ),
      isEmpty,
    );
    expect(keys, containsAll(sets));
  });
}
