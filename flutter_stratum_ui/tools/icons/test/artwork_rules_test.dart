import 'dart:io';

import 'package:stratum_icons_tool/artwork_names.dart';
import 'package:stratum_icons_tool/artwork_rules.dart';
import 'package:stratum_icons_tool/source_rules.dart';
import 'package:test/test.dart';

/// A 24 by 24 one-path SVG.
String _flag() =>
    '<svg width="24" height="24" viewBox="0 0 24 24"><path fill="#fff" d="M0 0h24v24H0z"/></svg>';

/// A 133 by 40 one-path SVG, the shape of a store badge.
String _badge() =>
    '<svg width="133" height="40" viewBox="0 0 133 40"><path fill="#fff" d="M0 0h133v40H0z"/></svg>';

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

  group('the brand sets', () {
    final codes = ArtworkCodes.fromJson({
      'flags': {'thailand': 'TH'},
      'codeless': [
        'facebook',
        'apple-filled-primary',
        'coinbase-wallet',
        'google-play-brand-fixed',
        'facebook-filled-wrong',
        'google-play-brand-wrong',
        'google-play',
        'stratum-logo',
      ],
    });

    ArtworkNames namesOf(Iterable<String> stems) => ArtworkNames.fromJson({
      for (final stem in stems) stem: {'th': 'ชื่อ', 'en': 'Name'},
    });

    List<String> problemsOf(ArtworkSet set, String stem, {String? svg}) => [
      for (final problem in checkArtworkSources(
        files: {
          set: ['$stem.svg'],
        },
        readSvg: (_, _) => svg ?? _flag(),
        codes: codes,
        names: namesOf([stem]),
      ))
        '${problem.file} ${problem.rule}',
    ];

    test('a code-less stem is known in the social, wallet, and store sets', () {
      expect(codes.knows(ArtworkSet.social, 'facebook'), isTrue);
      expect(codes.knows(ArtworkSet.wallet, 'coinbase-wallet'), isTrue);
      expect(codes.knows(ArtworkSet.store, 'google-play-brand-fixed'), isTrue);
      expect(codes.knows(ArtworkSet.logo, 'stratum-logo'), isTrue);
      expect(codes.knows(ArtworkSet.logo, 'thailand'), isFalse);
      expect(codes.knows(ArtworkSet.social, 'thailand'), isFalse);
      expect(codes.knows(ArtworkSet.wallet, 'thailand'), isFalse);
      expect(codes.knows(ArtworkSet.store, 'thailand'), isFalse);
    });

    test('a layer suffix of fixed, primary, or plate is accepted', () {
      expect(problemsOf(ArtworkSet.social, 'apple-filled-primary'), isEmpty);
      expect(problemsOf(ArtworkSet.social, 'facebook'), isEmpty);
      expect(problemsOf(ArtworkSet.wallet, 'coinbase-wallet'), isEmpty);
      expect(
        problemsOf(ArtworkSet.store, 'google-play-brand-fixed', svg: _badge()),
        isEmpty,
      );
    });

    test('the logo set accepts its 40 by 40 file and refuses another size '
        'or stem', () {
      final logo =
          '<svg width="40" height="40" viewBox="0 0 40 40"><path d="M0 0h40v40H0z"/></svg>';

      expect(problemsOf(ArtworkSet.logo, 'stratum-logo', svg: logo), isEmpty);
      expect(problemsOf(ArtworkSet.logo, 'stratum-logo'), [
        'logo/stratum-logo.svg ${SourceRule.frameSize}',
      ]);
      expect(problemsOf(ArtworkSet.logo, 'stratum-mark', svg: logo), [
        'logo/stratum-mark.svg ${SourceRule.layerSuffix}',
        'logo/stratum-mark.svg ${SourceRule.unknownCode}',
      ]);
    });

    test('an unknown layer suffix is refused', () {
      expect(problemsOf(ArtworkSet.social, 'facebook-filled-wrong'), [
        'social/facebook-filled-wrong.svg ${SourceRule.layerSuffix}',
      ]);
      expect(
        problemsOf(ArtworkSet.store, 'google-play-brand-wrong', svg: _badge()),
        ['store/google-play-brand-wrong.svg ${SourceRule.layerSuffix}'],
      );
    });

    for (final (set, stem, accepted) in [
      (ArtworkSet.social, 'apple', true),
      (ArtworkSet.social, 'apple-primary', true),
      (ArtworkSet.social, 'apple-filled', true),
      (ArtworkSet.social, 'apple-filled-plate', true),
      (ArtworkSet.wallet, 'coinbase-wallet-filled-fixed', true),
      (ArtworkSet.social, 'apple-primray', false),
      (ArtworkSet.social, 'google-plat', false),
      (ArtworkSet.social, 'apple-filled-primray', false),
      (ArtworkSet.wallet, 'metamask-filld', false),
      (ArtworkSet.wallet, 'metamask-primary-filled', false),
    ]) {
      test(
        'a ${set.name} stem $stem is ${accepted ? 'accepted' : 'refused'}',
        () {
          final known = ArtworkCodes.fromJson({
            'codeless': [stem],
          });
          final problems = [
            for (final problem in checkArtworkSources(
              files: {
                set: ['$stem.svg'],
              },
              readSvg: (_, _) => _flag(),
              codes: known,
              names: ArtworkNames.fromJson({
                stem: {'th': 'ชื่อ', 'en': 'Name'},
              }),
            ))
              '${problem.file} ${problem.rule}',
          ];

          expect(
            problems,
            accepted
                ? isEmpty
                : ['${set.name}/$stem.svg ${SourceRule.layerSuffix}'],
          );
        },
      );
    }

    test('a store file without a style and a layer is refused', () {
      expect(problemsOf(ArtworkSet.store, 'google-play', svg: _badge()), [
        'store/google-play.svg ${SourceRule.layerSuffix}',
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
