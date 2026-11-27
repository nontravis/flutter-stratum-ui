import 'dart:io';

import 'package:stratum_icons_tool/artwork_rules.dart';
import 'package:stratum_icons_tool/artwork_shipped.dart';
import 'package:test/test.dart';

const _shipped = {
  ArtworkSet.circle: {'thailand', 'united-kingdom'},
  ArtworkSet.rectangle: {'thailand', 'united-kingdom'},
  ArtworkSet.bank: {'kbank', 'none'},
};

void main() {
  group('removedArtworkNames', () {
    test('a kept file name keeps its constant and lists nothing', () {
      // Art never enters the comparison: a name is kept or it is removed.
      expect(removedArtworkNames(shipped: _shipped, built: _shipped), isEmpty);
    });

    test('a first run with nothing shipped lists nothing', () {
      expect(
        removedArtworkNames(
          shipped: const {},
          built: const {
            ArtworkSet.circle: {'thailand'},
          },
        ),
        isEmpty,
      );
    });

    test('a name added by the rebuild lists nothing', () {
      expect(
        removedArtworkNames(
          shipped: _shipped,
          built: {
            ..._shipped,
            ArtworkSet.bank: {'kbank', 'none', 'ttb'},
          },
        ),
        isEmpty,
      );
    });

    test('a rebuild that drops names lists each one as Class.name', () {
      final removed = removedArtworkNames(
        shipped: _shipped,
        built: const {
          ArtworkSet.circle: {'thailand'},
          ArtworkSet.rectangle: {'thailand', 'united-kingdom'},
          ArtworkSet.bank: {'none'},
        },
      );

      expect(removed, [
        'StratumCircleFlags.unitedKingdom',
        'StratumBankLogos.kbank',
      ]);
    });

    test('a renamed file lists its old name', () {
      final removed = removedArtworkNames(
        shipped: _shipped,
        built: {
          ..._shipped,
          ArtworkSet.bank: {'kasikorn', 'none'},
        },
      );

      expect(removed, ['StratumBankLogos.kbank']);
    });

    test('a set missing from built lists every shipped name of it', () {
      final removed = removedArtworkNames(
        shipped: const {
          ArtworkSet.bank: {'none', 'kbank'},
        },
        built: const {},
      );

      expect(removed, ['StratumBankLogos.kbank', 'StratumBankLogos.none']);
    });
  });

  group('shipped.json', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('artwork_shipped_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('a missing file reads as nothing shipped', () {
      expect(readShippedArtwork(File('${dir.path}/none.json')), isEmpty);
    });

    test('a write sorts each set and a read returns it', () {
      final file = File('${dir.path}/shipped.json');

      writeShippedArtwork(file, {
        ArtworkSet.circle: {'thailand', 'albania'},
        ArtworkSet.rectangle: {'japan'},
        ArtworkSet.bank: {'none', 'baac'},
      });

      expect(
        file.readAsStringSync(),
        '{\n'
        '  "circle": [\n    "albania",\n    "thailand"\n  ],\n'
        '  "rectangle": [\n    "japan"\n  ],\n'
        '  "bank": [\n    "baac",\n    "none"\n  ]\n'
        '}\n',
      );
      expect(readShippedArtwork(file), {
        ArtworkSet.circle: {'albania', 'thailand'},
        ArtworkSet.rectangle: {'japan'},
        ArtworkSet.bank: {'baac', 'none'},
      });
    });
  });
}
