import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:stratum_icons_tool/artwork_names.dart';
import 'package:test/test.dart';

void main() {
  const flagCodes = {'thailand': 'TH', 'japan': 'JP', 'kosovo': 'XK'};
  const cldrTh = {'TH': 'ไทย', 'JP': 'ญี่ปุ่น', '004': 'อัฟกานิสถาน'};
  const cldrEn = {'TH': 'Thailand', 'JP': 'Japan', '004': 'Afghanistan'};

  test('a CLDR name wins over a hand name for the same flag code', () {
    final merged = mergeNames(
      flagCodes: flagCodes,
      cldrTh: cldrTh,
      cldrEn: cldrEn,
      byHand: const {'thailand': (th: 'ประเทศไทย', en: 'Siam')},
    );

    expect(merged['thailand'], (th: 'ไทย', en: 'Thailand'));
  });

  test('a hand name fills a flag code CLDR lacks', () {
    final merged = mergeNames(
      flagCodes: flagCodes,
      cldrTh: cldrTh,
      cldrEn: cldrEn,
      byHand: const {'kosovo': (th: 'โคโซโว', en: 'Kosovo')},
    );

    expect(merged['kosovo'], (th: 'โคโซโว', en: 'Kosovo'));
  });

  test('a hand name fills only the language CLDR lacks for a flag code', () {
    final merged = mergeNames(
      flagCodes: const {'thailand': 'TH'},
      cldrTh: const {'TH': 'ไทย'},
      cldrEn: const {},
      byHand: const {'thailand': (th: 'ประเทศไทย', en: 'Siam')},
    );

    expect(merged['thailand'], (th: 'ไทย', en: 'Siam'));
  });

  test('a bank takes its hand name even where CLDR holds its code as a '
      'region', () {
    final merged = mergeNames(
      flagCodes: flagCodes,
      cldrTh: cldrTh,
      cldrEn: cldrEn,
      byHand: const {'bangkok-bank': (th: 'กรุงเทพ', en: 'Bangkok Bank')},
    );

    expect(merged['bangkok-bank'], (th: 'กรุงเทพ', en: 'Bangkok Bank'));
  });

  test('a flag with no name in either source is left out, so the source '
      'rules list it', () {
    final merged = mergeNames(
      flagCodes: flagCodes,
      cldrTh: cldrTh,
      cldrEn: cldrEn,
      byHand: const {},
    );

    expect(merged.containsKey('kosovo'), isFalse);
    expect(merged.keys, containsAll(['thailand', 'japan']));
  });

  test('every social, wallet, store, and logo stem has a hand name in both '
      'languages', () async {
    final library = await Isolate.resolvePackageUri(
      Uri.parse('package:stratum_icons_tool/artwork_names.dart'),
    );
    final root = library!.resolve('../artwork/');
    final byHand = jsonDecode(
      File.fromUri(root.resolve('names_by_hand.json')).readAsStringSync(),
    ) as Map<String, Object?>;
    final stems = [
      for (final set in ['social', 'wallet', 'store', 'logo'])
        for (final file in Directory.fromUri(root.resolve('$set/')).listSync())
          if (file is File && file.path.endsWith('.svg'))
            file.uri.pathSegments.last.replaceAll('.svg', ''),
    ];

    expect(stems, isNotEmpty);
    for (final stem in stems) {
      final entry = byHand[stem] as Map<String, Object?>?;
      expect(entry?['th'], isNotEmpty, reason: '$stem has no Thai name');
      expect(entry?['en'], isNotEmpty, reason: '$stem has no English name');
    }
  });
}
