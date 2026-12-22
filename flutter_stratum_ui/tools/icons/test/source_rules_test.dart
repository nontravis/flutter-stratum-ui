import 'dart:io';
import 'dart:isolate';

import 'package:stratum_icons_tool/artwork_names.dart';
import 'package:stratum_icons_tool/artwork_rules.dart';
import 'package:stratum_icons_tool/mirror.dart';
import 'package:stratum_icons_tool/source_rules.dart';
import 'package:test/test.dart';

/// The source holds 9,180 files; a folder far below that is the wrong folder.
const _minimumSourceFiles = 5000;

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

/// A duotone file with a back layer: one path at `opacity` 0.2.
const _withBack =
    '<svg width="24" height="24" fill="none">'
    '<path opacity="0.2" fill="#000" d="M0 0h24v24H0z"/>'
    '<path fill="#000" d="M4 4h4v4H4z"/></svg>';

/// The six weight files of the glyph set [name].
List<String> _set(String name) => [
  for (final weight in Weight.values) '$name-${weight.name}.svg',
];

/// The problems of [files] as `<file> <rule>` lines, so a case reads at a glance.
///
/// A duotone file with no text in [svgs] draws a back layer, so a case names
/// only the file it breaks.
List<String> _problems(
  Iterable<String> files, {
  Map<String, String> svgs = const {},
  Set<String> frontOnly = const {},
}) => [
  for (final problem in checkSources(
    files,
    (name) =>
        svgs[name] ?? (name.endsWith('-duotone.svg') ? _withBack : _oneColor),
    frontOnly: frontOnly,
  ))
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

    group('a file name outside <kebab-name>-(thin|light|regular|bold|fill|duotone).svg', () {
      for (final (bad, alsoBroken) in <(String, List<String>)>[
        ('bell.svg', []),
        ('bell-heavy.svg', []),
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
          '3d-box-bold.svg ${SourceRule.letterFirst}',
          '3d-box-duotone.svg ${SourceRule.letterFirst}',
          '3d-box-fill.svg ${SourceRule.letterFirst}',
          '3d-box-light.svg ${SourceRule.letterFirst}',
          '3d-box-regular.svg ${SourceRule.letterFirst}',
          '3d-box-thin.svg ${SourceRule.letterFirst}',
        ]);
      });

      test('a digit after the first letter passes', () {
        expect(_problems(_set('a11y')), isEmpty);
      });
    });

    test('a glyph name missing a weight lists the file that is missing', () {
      final files = [
        for (final file in _set('bell'))
          if (file != 'bell-light.svg') file,
        ..._set('star'),
      ];

      expect(_problems(files), ['bell-light.svg ${SourceRule.missingWeight}']);
    });

    test('a glyph name missing the duotone weight lists that file', () {
      final files = [
        for (final file in _set('bell'))
          if (file != 'bell-duotone.svg') file,
      ];

      expect(_problems(files), [
        'bell-duotone.svg ${SourceRule.missingWeight}',
      ]);
    });

    test(
      'a glyph name with one weight lists the five files that are missing',
      () {
        expect(
          _problems(['bell-light.svg']),
          unorderedEquals([
            'bell-thin.svg ${SourceRule.missingWeight}',
            'bell-regular.svg ${SourceRule.missingWeight}',
            'bell-bold.svg ${SourceRule.missingWeight}',
            'bell-fill.svg ${SourceRule.missingWeight}',
            'bell-duotone.svg ${SourceRule.missingWeight}',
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

      test('two sets whose Dart names meet: a1 and a-1', () {
        final files = [..._set('a1'), ..._set('a-1')];

        expect(
          _problems(files),
          unorderedEquals([
            for (final file in files) '$file ${SourceRule.duplicateName}',
          ]),
        );
      });

      test(
        'bell and bell-fill give two names, as no weight suffix joins one',
        () {
          expect(_problems([..._set('bell'), ..._set('bell-fill')]), isEmpty);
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

    group('a duotone file and its back layer', () {
      /// The glyph files of `bell` whose duotone file reads [duotone].
      Map<String, String> bell(String duotone) => {'bell-duotone.svg': duotone};

      const withGroup =
          '<svg width="24" height="24"><g opacity="0.2">'
          '<path fill="#000" d="M0 0z"/><path fill="#000" d="M1 1z"/></g>'
          '<path fill="#000" d="M2 2z"/></svg>';
      const twoBacks =
          '<svg width="24" height="24">'
          '<path opacity="0.2" fill="#000" d="M0 0z"/>'
          '<path opacity="0.2" fill="#000" d="M1 1z"/>'
          '<path fill="#000" d="M2 2z"/></svg>';
      const noBack =
          '<svg width="24" height="24"><path fill="#000" d="M0 0z"/></svg>';

      test('a back layer of one path passes', () {
        expect(_problems(_set('bell')), isEmpty);
      });

      test('a back layer of two paths passes, merged into one', () {
        expect(_problems(_set('bell'), svgs: bell(twoBacks)), isEmpty);
      });

      test('a back layer held by a group passes', () {
        expect(_problems(_set('bell'), svgs: bell(withGroup)), isEmpty);
      });

      test('refuses a duotone file with no back layer', () {
        expect(_problems(_set('bell'), svgs: bell(noBack)), [
          'bell-duotone.svg ${SourceRule.noBackLayer}',
        ]);
      });

      test('refuses a duotone file whose back layer is unmarked', () {
        const unmarked =
            '<svg width="24" height="24">'
            '<path opacity="0.3" fill="#000" d="M0 0z"/>'
            '<path fill="#000" fill-opacity="0.2" d="M2 2z"/></svg>';

        expect(_problems(_set('bell'), svgs: bell(unmarked)), [
          'bell-duotone.svg ${SourceRule.noBackLayer}',
        ]);
      });

      test('keys on opacity alone, never on fill-opacity', () {
        const fillOpacity =
            '<svg width="24" height="24">'
            '<path fill="#000" fill-opacity="0.2" d="M0 0z"/></svg>';

        expect(_problems(_set('bell'), svgs: bell(fillOpacity)), [
          'bell-duotone.svg ${SourceRule.noBackLayer}',
        ]);
      });

      test('a mono weight needs no 0.2 element', () {
        expect(
          _problems(_set('bell'), svgs: {'bell-fill.svg': noBack}),
          isEmpty,
        );
      });

      test('a front-only name with no back layer passes', () {
        expect(
          _problems(_set('bell'), svgs: bell(noBack), frontOnly: {'bell'}),
          isEmpty,
        );
      });

      test('a front-only name that holds a back layer passes', () {
        expect(_problems(_set('bell'), frontOnly: {'bell'}), isEmpty);
      });

      test('a front-only name excuses its own set alone', () {
        expect(
          _problems(
            [..._set('bell'), ..._set('cat')],
            svgs: {'bell-duotone.svg': noBack, 'cat-duotone.svg': noBack},
            frontOnly: {'bell'},
          ),
          ['cat-duotone.svg ${SourceRule.noBackLayer}'],
        );
      });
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
          'pin-thin.svg ${SourceRule.missingWeight}',
          'pin-light.svg ${SourceRule.missingWeight}',
          'pin-bold.svg ${SourceRule.missingWeight}',
          'pin-fill.svg ${SourceRule.missingWeight}',
          'pin-duotone.svg ${SourceRule.missingWeight}',
          'bell-light.svg ${SourceRule.multipleColors}',
          for (final weight in Weight.values)
            '4k-${weight.name}.svg ${SourceRule.letterFirst}',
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
        frontOnly: readMirror(
          File.fromUri(folder.uri.resolve('../front_only.txt')),
        ),
      );

      expect(files.length, greaterThan(_minimumSourceFiles));
      expect(problems, isEmpty, reason: problems.take(20).join('\n'));
    });
  });
  group('artwork sources', () {
    String svgOf(
      String size, [
      String inner = '<path fill="#000" d="M0 0z"/>',
    ]) =>
        '<svg width="${size.split('x')[0]}" height="${size.split('x')[1]}">$inner</svg>';

    /// The problems of one [svg] filed as [stem] in each of [sets].
    List<String> artworkProblems(
      Iterable<ArtworkSet> sets,
      String svg, {
      String stem = 'facebook',
    }) => [
      for (final problem in checkArtworkSources(
        files: {
          for (final set in sets) set: ['$stem.svg'],
        },
        readSvg: (_, _) => svg,
        codes: ArtworkCodes.fromJson({
          'codeless': [stem],
        }),
        names: ArtworkNames.fromJson({
          stem: {'th': 'ชื่อ', 'en': 'Name'},
        }),
      ))
        if (problem.rule != SourceRule.oneShape)
          '${problem.file} ${problem.rule}',
    ];

    test('a wide badge frame passes in the store set and fails in the circle '
        'set', () {
      const stem = 'google-play-brand-fixed';
      final badge = svgOf('135x40');

      expect(artworkProblems([ArtworkSet.store], badge, stem: stem), isEmpty);
      expect(artworkProblems([ArtworkSet.circle], badge, stem: stem), [
        'circle/$stem.svg ${SourceRule.frameSize}',
      ]);
    });

    test('a 24 by 24 mark passes in the social set', () {
      expect(artworkProblems([ArtworkSet.social], svgOf('24x24')), isEmpty);
    });

    test('a store badge that is not 40 high is refused', () {
      expect(
        artworkProblems(
          [ArtworkSet.store],
          svgOf('135x24'),
          stem: 'google-play-brand-fixed',
        ),
        ['store/google-play-brand-fixed.svg ${SourceRule.frameSize}'],
      );
    });

    test('a two-file badge with two frames names both files and frames', () {
      const stems = ['appgallery-outline-plate', 'appgallery-outline-primary'];
      final problems = [
        for (final problem in checkArtworkSources(
          files: {
            ArtworkSet.store: [for (final stem in stems) '$stem.svg'],
          },
          readSvg: (_, file) =>
              svgOf(file.contains('plate') ? '133x40' : '120x40'),
          codes: ArtworkCodes.fromJson({'codeless': stems}),
          names: ArtworkNames.fromJson({
            for (final stem in stems) stem: {'th': 'ชื่อ', 'en': 'Name'},
          }),
        ))
          '${problem.file} ${problem.rule}',
      ];

      expect(problems, [
        'store/appgallery-outline-plate.svg 133.0x40.0 vs '
            'store/appgallery-outline-primary.svg 120.0x40.0 '
            '${SourceRule.frameSize}',
      ]);
    });

    for (final attribute in ['opacity', 'fill-opacity', 'stroke-opacity']) {
      for (final (set, stem) in [
        (ArtworkSet.social, 'apple-primary'),
        (ArtworkSet.store, 'appstore-brand-plate'),
      ]) {
        test('a ${set.name} layer holding $attribute below 1 is refused, '
            'as an attribute or in a style', () {
          final size = set == ArtworkSet.store ? '120x40' : '24x24';
          for (final inner in [
            '<path fill="#000" $attribute="0.8" d="M0 0z"/>',
            '<path fill="#000" style="$attribute:0.8" d="M0 0z"/>',
          ]) {
            expect(artworkProblems([set], svgOf(size, inner), stem: stem), [
              '${set.name}/$stem.svg ($attribute) ${SourceRule.layerOpacity}',
            ]);
          }
        });
      }
    }

    for (final (inner, faded) in [
      ('<path fill="#000" opacity="80%" d="M0 0z"/>', 'opacity'),
      ('<path fill="#000000CC" d="M0 0z"/>', 'hex alpha'),
      ('<path fill="#0008" d="M0 0z"/>', 'hex alpha'),
      ('<path fill="rgba(0,0,0,0.8)" d="M0 0z"/>', 'rgba'),
      ('<path style="fill:rgba(0, 0, 0, 80%)" d="M0 0z"/>', 'rgba'),
    ]) {
      test('a primary layer holding $inner is refused', () {
        expect(
          artworkProblems(
            [ArtworkSet.social],
            svgOf('24x24', inner),
            stem: 'apple-primary',
          ),
          ['social/apple-primary.svg ($faded) ${SourceRule.layerOpacity}'],
        );
      });
    }

    for (final inner in [
      '<path fill="#000" opacity="100%" d="M0 0z"/>',
      '<path fill="#000000FF" d="M0 0z"/>',
      '<path fill="#000F" d="M0 0z"/>',
      '<path fill="rgba(0,0,0,1)" d="M0 0z"/>',
    ]) {
      test('a primary layer holding $inner passes', () {
        expect(
          artworkProblems(
            [ArtworkSet.social],
            svgOf('24x24', inner),
            stem: 'apple-primary',
          ),
          isEmpty,
        );
      });
    }

    test('an opaque token-bound layer passes, and a fixed layer may fade', () {
      expect(
        artworkProblems(
          [ArtworkSet.social],
          svgOf('24x24', '<path fill="#000" opacity="1" d="M0 0z"/>'),
          stem: 'apple-primary',
        ),
        isEmpty,
      );
      expect(
        artworkProblems(
          [ArtworkSet.social],
          svgOf('24x24', '<path fill="#000" fill-opacity="0.8" d="M0 0z"/>'),
          stem: 'apple',
        ),
        isEmpty,
      );
    });

    test('the logo, always drawn tinted, is refused when faded and passes '
        'when opaque', () {
      const stem = 'stratum-logo';

      expect(
        artworkProblems(
          [ArtworkSet.logo],
          svgOf('40x40', '<path fill="#000" fill-opacity="0.5" d="M0 0z"/>'),
          stem: stem,
        ),
        ['logo/$stem.svg (fill-opacity) ${SourceRule.layerOpacity}'],
      );
      expect(
        artworkProblems([ArtworkSet.logo], svgOf('40x40'), stem: stem),
        isEmpty,
      );
    });

    test('a store badge that is not wider than tall is refused', () {
      expect(
        artworkProblems(
          [ArtworkSet.store],
          svgOf('1x40'),
          stem: 'google-play-brand-fixed',
        ),
        ['store/google-play-brand-fixed.svg ${SourceRule.frameSize}'],
      );
    });

    test('a layer file whose frame differs from its siblings is refused', () {
      const stems = [
        'google-play-brand-fixed',
        'google-play-brand-plate',
        'google-play-brand-primary',
      ];
      List<String> problemsWith(Map<String, String> sizes) => [
        for (final problem in checkArtworkSources(
          files: {
            ArtworkSet.store: [for (final stem in stems) '$stem.svg'],
          },
          readSvg: (_, file) =>
              svgOf(sizes[file.replaceAll('.svg', '')] ?? '135x40'),
          codes: ArtworkCodes.fromJson({'codeless': stems}),
          names: ArtworkNames.fromJson({
            for (final stem in stems) stem: {'th': 'ชื่อ', 'en': 'Name'},
          }),
        ))
          '${problem.file} ${problem.rule}',
      ];

      expect(problemsWith({}), isEmpty);
      expect(problemsWith({'google-play-brand-plate': '140x40'}), [
        'store/google-play-brand-plate.svg ${SourceRule.frameSize}',
      ]);
    });

    for (final (element, rule) in [
      (
        '<foreignObject width="24" height="24"/>',
        SourceRule.unsupportedElement,
      ),
      (
        '<filter id="f"><feGaussianBlur stdDeviation="2"/></filter>',
        SourceRule.unsupportedElement,
      ),
      ('<image width="24" height="24"/>', SourceRule.rasterImage),
    ]) {
      test('a source holding $element is refused', () {
        expect(artworkProblems([ArtworkSet.social], svgOf('24x24', element)), [
          'social/facebook.svg $rule',
        ]);
      });
    }

    test('a source holding a mask passes, since the compiler draws it', () {
      expect(
        artworkProblems(
          [ArtworkSet.social],
          svgOf('24x24', '<mask id="m"><path fill="white" d="M0 0z"/></mask>'),
        ),
        isEmpty,
      );
    });
  });
}
