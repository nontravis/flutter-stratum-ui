import 'dart:io';

import 'package:stratum_icons_tool/artwork_names.dart';
import 'package:stratum_icons_tool/artwork_rules.dart';
import 'package:stratum_icons_tool/source_rules.dart';
import 'package:test/test.dart';

/// A 24 by 24 one-path SVG.
String _flag() =>
    '<svg width="24" height="24" viewBox="0 0 24 24"><path fill="#fff" d="M0 0h24v24H0z"/></svg>';

final _codes = ArtworkCodes.fromJson({
  'flags': {'thailand': 'TH', 'japan': 'JP'},
  'banks': {'kasikorn': 'KBANK'},
  'codeless': ['earth', 'none'],
});

final _names = ArtworkNames.fromJson({
  'thailand': {'th': 'ไทย', 'en': 'Thailand'},
  'japan': {'th': 'ญี่ปุ่น', 'en': 'Japan'},
  'earth': {'th': 'โลก', 'en': 'Earth'},
  'kasikorn': {'th': 'กสิกรไทย', 'en': 'Kasikorn'},
  'none': {'th': 'ไม่มี', 'en': 'None'},
});

const _clean = {
  ArtworkSet.circle: ['thailand', 'japan', 'earth'],
  ArtworkSet.rectangle: ['thailand', 'japan', 'earth'],
  ArtworkSet.bank: ['kasikorn', 'none'],
};

/// The problems of [files] as `<file> <rule>` lines, so a case reads at a glance.
List<String> _problems(
  Map<ArtworkSet, List<String>> files, {
  Map<String, String> svgs = const {},
  ArtworkCodes? codes,
  ArtworkNames? names,
}) => [
  for (final problem in checkArtworkSources(
    files: {
      for (final MapEntry(:key, :value) in files.entries)
        key: [for (final name in value) '$name.svg'],
    },
    readSvg: (set, file) => svgs['${set.name}/$file'] ?? _flag(),
    codes: codes ?? _codes,
    names: names ?? _names,
  ))
    '${problem.file} ${problem.rule}',
];

void main() {
  group('checkArtworkSources', () {
    test('a clean export lists nothing', () {
      expect(_problems(_clean), isEmpty);
    });

    test('a circle flag whose frame is not 24 by 24 is listed', () {
      expect(
        _problems(
          _clean,
          svgs: {'circle/japan.svg': '<svg width="32" height="32"></svg>'},
        ),
        ['circle/japan.svg ${SourceRule.frameSize}'],
      );
    });

    test('a rectangle flag whose frame is not 24 by 24 is listed', () {
      expect(
        _problems(
          _clean,
          svgs: {'rectangle/japan.svg': '<svg viewBox="0 0 22 16"></svg>'},
        ),
        ['rectangle/japan.svg ${SourceRule.frameSize}'],
      );
    });

    test('a bank logo whose frame is not 24 by 24 is listed', () {
      expect(
        _problems(
          _clean,
          svgs: {'bank/kasikorn.svg': '<svg width="48" height="24"></svg>'},
        ),
        ['bank/kasikorn.svg ${SourceRule.frameSize}'],
      );
    });

    test('an SVG with an image element is listed as a raster image', () {
      expect(
        _problems(
          _clean,
          svgs: {
            'circle/japan.svg': '<svg width="24" height="24"><image width="24" height="24"/></svg>',
          },
        ),
        ['circle/japan.svg ${SourceRule.rasterImage}'],
      );
    });

    test('an SVG whose href holds an embedded image is listed', () {
      expect(
        _problems(
          _clean,
          svgs: {
            'bank/none.svg': '<svg width="24" height="24"><use xlink:href="data:image/png;base64,AAAA"/></svg>',
          },
        ),
        ['bank/none.svg ${SourceRule.rasterImage}'],
      );
    });

    test('an SVG whose style holds an embedded image is listed', () {
      expect(
        _problems(
          _clean,
          svgs: {
            'bank/none.svg': '<svg width="24" height="24"><rect style="fill:url(data:image/png;base64,AAAA)"/></svg>',
          },
        ),
        ['bank/none.svg ${SourceRule.rasterImage}'],
      );
    });

    test('a flag file named in no code and not code-less is listed', () {
      expect(
        _problems({
          ..._clean,
          ArtworkSet.circle: [..._clean[ArtworkSet.circle]!, 'narnia'],
          ArtworkSet.rectangle: [..._clean[ArtworkSet.rectangle]!, 'narnia'],
        }),
        [
          'circle/narnia.svg ${SourceRule.missingName}',
          'circle/narnia.svg ${SourceRule.unknownCode}',
          'rectangle/narnia.svg ${SourceRule.missingName}',
          'rectangle/narnia.svg ${SourceRule.unknownCode}',
        ],
      );
    });

    test('a bank file named in no code and not code-less is listed', () {
      expect(
        _problems(
          {
            ..._clean,
            ArtworkSet.bank: [..._clean[ArtworkSet.bank]!, 'vault'],
          },
          names: ArtworkNames.fromJson({
            'thailand': {'th': 'ไทย', 'en': 'Thailand'},
            'japan': {'th': 'ญี่ปุ่น', 'en': 'Japan'},
            'earth': {'th': 'โลก', 'en': 'Earth'},
            'kasikorn': {'th': 'กสิกรไทย', 'en': 'Kasikorn'},
            'none': {'th': 'ไม่มี', 'en': 'None'},
            'vault': {'th': 'ห้องนิรภัย', 'en': 'Vault'},
          }),
        ),
        ['bank/vault.svg ${SourceRule.unknownCode}'],
      );
    });

    test('a flag code taken from the bank list does not pass', () {
      expect(
        _problems({
          ArtworkSet.circle: ['kasikorn'],
          ArtworkSet.rectangle: ['kasikorn'],
        }),
        [
          'circle/kasikorn.svg ${SourceRule.unknownCode}',
          'rectangle/kasikorn.svg ${SourceRule.unknownCode}',
        ],
      );
    });

    test('a flag that exists in the circle shape alone is listed', () {
      expect(
        _problems({
          ..._clean,
          ArtworkSet.rectangle: ['thailand', 'earth'],
        }),
        ['circle/japan.svg ${SourceRule.oneShape}'],
      );
    });

    test('a flag that exists in the rectangle shape alone is listed', () {
      expect(
        _problems({
          ..._clean,
          ArtworkSet.circle: ['japan', 'earth'],
        }),
        ['rectangle/thailand.svg ${SourceRule.oneShape}'],
      );
    });

    test('a flag with no English name is listed', () {
      expect(
        _problems(
          _clean,
          names: ArtworkNames.fromJson({
            'thailand': {'th': 'ไทย', 'en': ''},
            'japan': {'th': 'ญี่ปุ่น', 'en': 'Japan'},
            'earth': {'th': 'โลก', 'en': 'Earth'},
            'kasikorn': {'th': 'กสิกรไทย', 'en': 'Kasikorn'},
            'none': {'th': 'ไม่มี', 'en': 'None'},
          }),
        ),
        [
          'circle/thailand.svg ${SourceRule.missingName}',
          'rectangle/thailand.svg ${SourceRule.missingName}',
        ],
      );
    });

    test('a bank with no Thai name is listed', () {
      expect(
        _problems(
          _clean,
          names: ArtworkNames.fromJson({
            'thailand': {'th': 'ไทย', 'en': 'Thailand'},
            'japan': {'th': 'ญี่ปุ่น', 'en': 'Japan'},
            'earth': {'th': 'โลก', 'en': 'Earth'},
            'kasikorn': {'en': 'Kasikorn'},
            'none': {'th': 'ไม่มี', 'en': 'None'},
          }),
        ),
        ['bank/kasikorn.svg ${SourceRule.missingName}'],
      );
    });

    test('every broken file is listed in one run', () {
      final problems = _problems(
        {
          ArtworkSet.circle: ['thailand', 'japan', 'earth', 'narnia'],
          ArtworkSet.rectangle: ['thailand', 'earth'],
          ArtworkSet.bank: ['kasikorn', 'none'],
        },
        svgs: {
          'circle/thailand.svg': '<svg width="32" height="32"></svg>',
          'circle/earth.svg':
              '<svg width="24" height="24"><image href="x"/></svg>',
        },
      );
      expect(problems, [
        'circle/earth.svg ${SourceRule.rasterImage}',
        'circle/japan.svg ${SourceRule.oneShape}',
        'circle/narnia.svg ${SourceRule.missingName}',
        'circle/narnia.svg ${SourceRule.oneShape}',
        'circle/narnia.svg ${SourceRule.unknownCode}',
        'circle/thailand.svg ${SourceRule.frameSize}',
      ]);
    });
  });

  group('ArtworkNames', () {
    test('a missing names file reads as empty', () {
      final names = ArtworkNames.read(File('/no/such/dir/names.json'));
      expect(names.of('thailand'), isNull);
    });

    test('a names file gives each Thai and English name', () {
      final names = ArtworkNames.fromJson({
        'thailand': {'th': 'ไทย', 'en': 'Thailand'},
      });
      expect(names.of('thailand'), (th: 'ไทย', en: 'Thailand'));
    });
  });
}
