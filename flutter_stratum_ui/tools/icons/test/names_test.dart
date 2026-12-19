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
    for (final (kebab, name) in [
      ('bell', 'bell'),
      ('x-square', 'xSquare'),
      ('arrow-u-down-left', 'arrowUDownLeft'),
      ('text-h-one', 'textHOne'),
    ]) {
      test('names $kebab with no weight suffix', () {
        expect(dartName(kebab), name);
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
    List<String> sixOf(String name) => [
      'PhosphorIconsThin.$name',
      'PhosphorIconsLight.$name',
      'PhosphorIconsRegular.$name',
      'PhosphorIconsBold.$name',
      'PhosphorIconsFill.$name',
      'PhosphorIconsDuotone.$name',
    ];

    test('lists the six names of a set the rebuild drops', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell'],
          committedClasses: [declaring],
        ),
        sixOf('cat'),
      );
    });

    test('lists the dropped sets in sorted order', () {
      expect(
        removedNames(
          shippedSets: ['zebra', 'bell', 'cat'],
          sets: ['bell'],
          committedClasses: [
            'static const IconData bell = IconData(0xE000);\n'
                'static const IconData cat = IconData(0xE001);\n'
                'static const IconData zebra = IconData(0xE002);\n',
          ],
        ),
        [...sixOf('cat'), ...sixOf('zebra')],
      );
    });

    test('lists nothing for a set an earlier rebuild dropped', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell'],
          committedClasses: [declaringBellOnly],
        ),
        isEmpty,
      );
    });

    test('lists nothing when no set is dropped', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell', 'cat'],
          committedClasses: [declaring],
        ),
        isEmpty,
      );
    });

    test('finds a dropped set in the legacy class text alone', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell'],
          committedClasses: [declaringBellOnly, declaring],
        ),
        sixOf('cat'),
      );
    });

    test('finds a dropped set in the new class text alone', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell'],
          committedClasses: [declaring, ''],
        ),
        sixOf('cat'),
      );
    });

    test('lists nothing when no class text exists', () {
      expect(
        removedNames(
          shippedSets: ['bell', 'cat'],
          sets: ['bell'],
          committedClasses: const [],
        ),
        isEmpty,
      );
    });
  });

  group('holderName', () {
    test('gives one holder class per weight', () {
      expect(
        {for (final w in Weight.values) w: holderName(w)},
        {
          Weight.thin: 'PhosphorIconsThin',
          Weight.light: 'PhosphorIconsLight',
          Weight.regular: 'PhosphorIconsRegular',
          Weight.bold: 'PhosphorIconsBold',
          Weight.fill: 'PhosphorIconsFill',
          Weight.duotone: 'PhosphorIconsDuotone',
        },
      );
    });
  });

  group('fontFamily', () {
    test('gives one family per weight', () {
      expect(
        {for (final w in Weight.values) w: fontFamily(w)},
        {
          Weight.thin: 'PhosphorThin',
          Weight.light: 'PhosphorLight',
          Weight.regular: 'PhosphorRegular',
          Weight.bold: 'PhosphorBold',
          Weight.fill: 'PhosphorFill',
          Weight.duotone: 'PhosphorDuotone',
        },
      );
    });

    test('names the duotone back family apart from the front one', () {
      expect(duotoneBackFamily, 'PhosphorDuotoneBack');
    });
  });

  // Covers every set name of the source folder.
  group('every set name of svg/', () {
    final sets = _setNames();

    test('counts 1,530 sets', () {
      expect(sets, hasLength(1530));
    });

    test('is no Dart reserved word', () {
      for (final set in sets) {
        expect(_reserved, isNot(contains(dartName(set))), reason: set);
      }
    });

    test('starts with a letter and holds only letters and digits', () {
      final identifier = RegExp(r'^[a-z][A-Za-z0-9]*$');
      for (final set in sets) {
        expect(dartName(set), matches(identifier), reason: set);
      }
    });

    test('clashes with no other set', () {
      final names = [for (final set in sets) dartName(set)];
      expect(names.toSet(), hasLength(names.length));
    });
  });
}
