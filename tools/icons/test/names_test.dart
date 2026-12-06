import 'dart:io';

import 'package:stratum_icons_tool/names.dart';
import 'package:stratum_icons_tool/source_rules.dart';
import 'package:test/test.dart';

// The Dart reserved words, written out here so the test judges the names
// without the tool's own list.
const _reserved = {
  'assert', 'break', 'case', 'catch', 'class', 'const', 'continue', //
  'default', 'do', 'else', 'enum', 'extends', 'false', 'final', //
  'finally', 'for', 'if', 'in', 'is', 'new', 'null', 'rethrow', //
  'return', 'super', 'switch', 'this', 'throw', 'true', 'try', 'var', //
  'void', 'while', 'with',
};

/// The kebab set names of `svg/`, read from the working directory
/// `tools/icons`.
List<String> _setNames() {
  final suffix = RegExp(r'-regular\.svg$');
  return [
    for (final file in Directory('svg').listSync().whereType<File>())
      if (suffix.hasMatch(file.uri.pathSegments.last))
        file.uri.pathSegments.last.replaceFirst(suffix, ''),
  ]..sort();
}

void main() {
  group('dartName', () {
    // The input examples, as kebab names of the PascalCase sets.
    for (final (kebab, regular) in [
      ('bell', 'bell'),
      ('x-square', 'xSquare'),
      ('arrow-u-down-left', 'arrowUDownLeft'),
      ('text-h-one', 'textHOne'),
    ]) {
      test('names $kebab in each weight', () {
        expect(dartName(kebab, Weight.regular), regular);
        expect(dartName(kebab, Weight.light), '${regular}Light');
        expect(dartName(kebab, Weight.fill), '${regular}Fill');
      });
    }
  });

  group('kebabName', () {
    for (final (pascal, kebab) in [
      ('Bell', 'bell'),
      ('XSquare', 'x-square'),
      ('ArrowUDownLeft', 'arrow-u-down-left'),
      ('TextHOne', 'text-h-one'),
      ('MoonSunAuto', 'moon-sun-auto'),
    ]) {
      test('turns $pascal into $kebab', () {
        expect(kebabName(pascal), kebab);
      });
    }
  });

  group('removedNames', () {
    const declaring =
        'static const IconData bell = IconData(0xE000);\n'
        'static const IconData cat = IconData(0xE001);\n';
    const declaringBellOnly =
        'static const IconData bell = IconData(0xE000);\n';

    test('lists the three names of a set the rebuild drops', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell'],
          committedClass: declaring,
        ),
        ['cat', 'catLight', 'catFill'],
      );
    });

    test('lists the dropped sets in sorted order', () {
      expect(
        removedNames(
          shippedSets: ['zebra', 'bell', 'cat'],
          sets: ['bell'],
          committedClass:
              'static const IconData bell = IconData(0xE000);\n'
              'static const IconData cat = IconData(0xE001);\n'
              'static const IconData zebra = IconData(0xE002);\n',
        ),
        ['cat', 'catLight', 'catFill', 'zebra', 'zebraLight', 'zebraFill'],
      );
    });

    test('lists nothing for a set an earlier rebuild dropped', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell'],
          committedClass: declaringBellOnly,
        ),
        isEmpty,
      );
    });

    test('lists nothing when no set is dropped', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell', 'cat'],
          committedClass: declaring,
        ),
        isEmpty,
      );
    });
  });

  group('fontFamily', () {
    test('gives one family per weight', () {
      expect(
        {for (final w in Weight.values) w: fontFamily(w)},
        {
          Weight.regular: 'StratumIconsRegular',
          Weight.light: 'StratumIconsLight',
          Weight.fill: 'StratumIconsFill',
        },
      );
    });
  });

  // Covers every set name of the source folder.
  group('every set name of svg/', () {
    final sets = _setNames();

    test('counts 1,256 sets', () {
      expect(sets, hasLength(1256));
    });

    test('is no Dart reserved word, with or without a weight suffix', () {
      for (final set in sets) {
        for (final weight in Weight.values) {
          expect(
            _reserved,
            isNot(contains(dartName(set, weight))),
            reason: set,
          );
        }
      }
    });

    test('starts with a letter and holds only letters and digits', () {
      final identifier = RegExp(r'^[a-z][A-Za-z0-9]*$');
      for (final set in sets) {
        for (final weight in Weight.values) {
          final name = dartName(set, weight);
          expect(name, matches(identifier), reason: '$set $weight');
        }
      }
    });

    test('clashes with no other name of any weight', () {
      final names = [
        for (final set in sets)
          for (final weight in Weight.values) dartName(set, weight),
      ];
      expect(names.toSet(), hasLength(names.length));
    });
  });
}
