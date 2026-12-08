import 'dart:io';
import 'dart:isolate';

import 'package:stratum_icons_tool/source_rules.dart';
import 'package:test/test.dart';

/// The source holds 3,768 files; a folder far below that is the wrong folder.
const _minimumSourceFiles = 1000;

/// The `svg/` folder of the package, found from the package root so the test
/// runs from any working directory.
Future<Directory> _sourceFolder() async {
  final library = await Isolate.resolvePackageUri(
    Uri.parse('package:stratum_icons_tool/source_rules.dart'),
  );
  if (library == null) {
    throw StateError('package:stratum_icons_tool does not resolve');
  }
  return Directory.fromUri(library.resolve('../svg/'));
}

const _oneColor =
    '<svg width="24" height="24" fill="none"><path fill="#000" d="M0 0h24v24H0z"/></svg>';

/// The three weight files of the glyph set [name].
List<String> _set(String name) => [
  for (final weight in Weight.values) '$name-${weight.name}.svg',
];

/// The problems of [files] as `<file> <rule>` lines, so a case reads at a glance.
List<String> _problems(
  Iterable<String> files, {
  Map<String, String> svgs = const {},
}) => [
  for (final problem in checkSources(files, (name) => svgs[name] ?? _oneColor))
    '${problem.file} ${problem.rule}',
];

void main() {
  group('checkSources', () {
    test('returns no problem for a clean set', () {
      final files = [
        ..._set('bell'),
        ..._set('arrow-u-down-left'),
        ..._set('text-h-one'),
      ];

      expect(_problems(files), isEmpty);
    });

    group('a file name outside <kebab-name>-(regular|light|fill).svg', () {
      for (final (bad, alsoBroken) in <(String, List<String>)>[
        ('bell.svg', []),
        ('bell-bold.svg', []),
        ('Bell-regular.svg', [SourceRule.letterFirst]),
        ('bell_regular.svg', []),
        ('bell--regular.svg', []),
        ('-bell-regular.svg', [SourceRule.letterFirst]),
        ('bell-regular.png', []),
        ('bell-regular.svg.bak', []),
      ]) {
        test(bad, () {
          expect(
            _problems([..._set('bell'), bad]),
            unorderedEquals([
              '$bad ${SourceRule.fileName}',
              for (final rule in alsoBroken) '$bad $rule',
            ]),
          );
        });
      }
    });

    group('a glyph name that starts with a non-letter', () {
      test('lists each weight file of a digit-leading set', () {
        expect(_problems(_set('3d-box')), [
          '3d-box-fill.svg ${SourceRule.letterFirst}',
          '3d-box-light.svg ${SourceRule.letterFirst}',
          '3d-box-regular.svg ${SourceRule.letterFirst}',
        ]);
      });

      test('a digit after the first letter passes', () {
        expect(_problems(_set('a11y')), isEmpty);
      });
    });

    test('a glyph name missing a weight lists the file that is missing', () {
      final files = ['bell-regular.svg', 'bell-fill.svg', ..._set('star')];

      expect(_problems(files), ['bell-light.svg ${SourceRule.missingWeight}']);
    });

    test(
      'a glyph name with one weight lists the two files that are missing',
      () {
        expect(
          _problems(['bell-light.svg']),
          unorderedEquals([
            'bell-regular.svg ${SourceRule.missingWeight}',
            'bell-fill.svg ${SourceRule.missingWeight}',
          ]),
        );
      },
    );

    group('a duplicate name', () {
      test('one file listed twice', () {
        final files = [..._set('bell'), 'bell-light.svg'];

        expect(_problems(files), [
          'bell-light.svg ${SourceRule.duplicateName}',
        ]);
      });

      test(
        'two sets whose Dart names meet: bell in fill and bell-fill in regular',
        () {
          final files = [..._set('bell'), ..._set('bell-fill')];

          expect(
            _problems(files),
            unorderedEquals([
              'bell-fill.svg ${SourceRule.duplicateName}',
              'bell-fill-regular.svg ${SourceRule.duplicateName}',
            ]),
          );
        },
      );
    });

    group('a reserved-word name', () {
      for (final word in ['switch', 'class', 'new', 'null', 'in']) {
        test(word, () {
          expect(_problems([..._set('bell'), ..._set(word)]), [
            '$word-regular.svg ${SourceRule.reservedWord}',
          ]);
        });
      }

      test('a longer name containing a reserved word is fine', () {
        expect(
          _problems([..._set('switch-camera'), ..._set('class-room')]),
          isEmpty,
        );
      });
    });

    group('an SVG with more than one color', () {
      test('two fill colors', () {
        final svgs = {
          'bell-fill.svg': '<svg width="24" height="24"><path fill="#000"/><path fill="#f00"/></svg>',
        };

        expect(_problems(_set('bell'), svgs: svgs), [
          'bell-fill.svg ${SourceRule.multipleColors}',
        ]);
      });

      test('a fill color and a stroke color', () {
        final svgs = {
          'bell-light.svg': '<svg width="24" height="24"><path fill="#000" stroke="#00f"/></svg>',
        };

        expect(_problems(_set('bell'), svgs: svgs), [
          'bell-light.svg ${SourceRule.multipleColors}',
        ]);
      });

      test('a color set by a style declaration', () {
        final svgs = {
          'bell-light.svg': '<svg width="24" height="24"><path fill="#000" style="stroke: #00f"/></svg>',
        };

        expect(_problems(_set('bell'), svgs: svgs), [
          'bell-light.svg ${SourceRule.multipleColors}',
        ]);
      });

      for (final svg in [
        '<svg width="24" height="24"><stop stop-color="#000"/><stop stop-color="#fff"/></svg>',
        '<svg width="24" height="24"><stop style="stop-color: #000"/><stop style="stop-color:#fff"/></svg>',
        "<svg width='24' height='24'><path style='fill:#000'/><path style='stroke:#f00'/></svg>",
      ]) {
        test('two colors are refused: $svg', () {
          expect(_problems(_set('bell'), svgs: {'bell-fill.svg': svg}), [
            'bell-fill.svg ${SourceRule.multipleColors}',
          ]);
        });
      }

      for (final svg in [
        "<svg width='24' height='24'><path fill=\"#000\" style='stroke:#000'/></svg>",
        "<svg width='24' height='24'><path style='stroke:#000;fill:#000'/></svg>",
        '<svg width="24" height="24"><stop stop-color="#000"/><stop stop-color="#000"/></svg>',
        '<svg width="24" height="24" fill="none"><path fill="#000" stroke="none"/></svg>',
        '<svg width="24" height="24"><path fill="#000"/><path fill="#000"/></svg>',
        '<svg width="24" height="24"><path fill="#FFF"/><path fill="#ffffff"/></svg>',
        "<svg width='24' height='24'><path fill='#000' fill-rule='evenodd' stroke-width='2'/></svg>",
        '<svg width="24" height="24"><path d="M0 0"/></svg>',
        '<svg width="24" height="24"><path fill="url(#g)"/><stop stop-color="#000"/><stop stop-color="#000"/></svg>',
      ]) {
        test('one color or none passes: $svg', () {
          expect(
            _problems(_set('bell'), svgs: {'bell-fill.svg': svg}),
            isEmpty,
          );
        });
      }
    });

    group('an SVG whose frame is not 24 by 24', () {
      for (final svg in [
        '<svg width="25" height="24"><path fill="#000"/></svg>',
        '<svg width="24" height="25"><path fill="#000"/></svg>',
        '<svg viewBox="0 0 25 24" width="24" height="24"><path fill="#000"/></svg>',
        '<svg><path fill="#000"/></svg>',
        '<path fill="#000"/>',
        '<svg width="24"><path fill="#000"/></svg>',
        '<svg width="24px" height="24px"><path fill="#000"/></svg>',
        '<svg viewBox="0 0 24"><path fill="#000"/></svg>',
      ]) {
        test('is refused: $svg', () {
          expect(_problems(_set('bell'), svgs: {'bell-fill.svg': svg}), [
            'bell-fill.svg ${SourceRule.frameSize}',
          ]);
        });
      }

      for (final svg in [
        '<svg width="24" height="24"><path fill="#000"/></svg>',
        '<svg width="24.0" height="24.0"><path fill="#000"/></svg>',
        '<svg viewBox="0 0 24 24"><path fill="#000"/></svg>',
        '<svg viewBox="0,0,24,24"><path fill="#000"/></svg>',
        '<svg viewBox="2 2 24 24"><path fill="#000"/></svg>',
        '<svg viewBox="0 0 24 24" width="48" height="48"><path fill="#000"/></svg>',
        "<svg width='24' height='24'><path fill='#000'/></svg>",
      ]) {
        test('passes: $svg', () {
          expect(
            _problems(_set('bell'), svgs: {'bell-fill.svg': svg}),
            isEmpty,
          );
        });
      }
    });

    test('lists every offending file of one run, not only the first', () {
      final files = [
        ..._set('bell'),
        'star.svg',
        ..._set('class'),
        'pin-regular.svg',
        ..._set('4k'),
      ];
      final svgs = {
        'bell-light.svg': '<svg width="24" height="24"><path fill="#000"/><path fill="#f00"/></svg>',
        'pin-regular.svg':
            '<svg width="25" height="24"><path fill="#000"/></svg>',
      };

      expect(
        _problems(files, svgs: svgs),
        unorderedEquals([
          'star.svg ${SourceRule.fileName}',
          'class-regular.svg ${SourceRule.reservedWord}',
          'pin-light.svg ${SourceRule.missingWeight}',
          'pin-fill.svg ${SourceRule.missingWeight}',
          'bell-light.svg ${SourceRule.multipleColors}',
          '4k-regular.svg ${SourceRule.letterFirst}',
          '4k-light.svg ${SourceRule.letterFirst}',
          '4k-fill.svg ${SourceRule.letterFirst}',
          'pin-regular.svg ${SourceRule.frameSize}',
        ]),
      );
    });

    test('lists a file that breaks two rules once for each', () {
      final svgs = {
        'switch-regular.svg': '<svg width="24" height="24"><path fill="#000"/><path fill="#f00"/></svg>',
      };

      expect(
        _problems(_set('switch'), svgs: svgs),
        unorderedEquals([
          'switch-regular.svg ${SourceRule.reservedWord}',
          'switch-regular.svg ${SourceRule.multipleColors}',
        ]),
      );
    });

    test('reports no problem over the Figma glyph files of svg/', () async {
      final folder = await _sourceFolder();
      final files = [
        for (final entity in folder.listSync())
          if (entity is File) entity.uri.pathSegments.last,
      ];

      final problems = checkSources(
        files,
        (name) => File.fromUri(folder.uri.resolve(name)).readAsStringSync(),
      );

      expect(files.length, greaterThan(_minimumSourceFiles));
      expect(problems, isEmpty, reason: problems.take(20).join('\n'));
    });
  });
}
