import 'dart:io';

import 'package:stratum_icons_tool/artwork_rules.dart';
import 'package:stratum_icons_tool/count_artwork.dart';
import 'package:test/test.dart';

const _fixtureFile = '''
abstract final class StratumCircleFlags {
  static const StratumArtwork thailand = StratumArtwork(
    name: 'thailand',
    code: 'TH',
    thaiName: 'ไทย',
    englishName: 'Thailand',
    data: 'AAAA+/11',
  );

  static const StratumArtwork japan = StratumArtwork(
    name: 'japan',
    code: 'JP',
    thaiName: 'ญี่ปุ่น',
    englishName: 'Japan',
    data: 'BBBB/+22==',
  );
}
''';

void main() {
  test('counts each set\'s artwork found in compiled output', () {
    const compiled =
        'var a="AAAA+/11",b="BBBB/+22==",c="CCCC33",d="unrelated";';

    final counts = countArtwork(
      compiledJs: compiled,
      dataMarkers: {
        ArtworkSet.circle: ['AAAA+/11', 'BBBB/+22=='],
        ArtworkSet.rectangle: ['ZZZZ99'],
        ArtworkSet.bank: ['CCCC33', 'DDDD44'],
      },
    );

    expect(counts, {
      ArtworkSet.circle: 2,
      ArtworkSet.rectangle: 0,
      ArtworkSet.bank: 1,
    });
  });

  test('counts constants that share one data text as one artwork', () {
    final counts = countArtwork(
      compiledJs: 'var a="AAAA+/11";',
      dataMarkers: {
        ArtworkSet.circle: ['AAAA+/11', 'AAAA+/11'],
        ArtworkSet.rectangle: [],
        ArtworkSet.bank: [],
      },
    );

    expect(counts[ArtworkSet.circle], 1);
  });

  test('reads one marker per constant from a generated file', () {
    final folder = _writeFolder(circle: _fixtureFile);

    final markers = readDataMarkers(folder);

    expect(markers, {
      ArtworkSet.circle: ['AAAA+/11', 'BBBB/+22=='],
      ArtworkSet.rectangle: ['RRRR'],
      ArtworkSet.bank: ['KKKK'],
    });
  });

  test('reads a data text shared by two constants once', () {
    final folder = _writeFolder(
      circle: _fixtureFile.replaceFirst('BBBB/+22==', 'AAAA+/11'),
    );

    expect(readDataMarkers(folder)[ArtworkSet.circle], ['AAAA+/11']);
  });

  test('refuses a generated file whose data lines miss a declaration', () {
    final folder = _writeFolder(
      circle: _fixtureFile.replaceFirst(
        "data: 'BBBB/+22=='",
        'data: japanBytes',
      ),
    );

    expect(
      () => readDataMarkers(folder),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          allOf(contains('stratum_circle_flags.g.dart'), contains('1 data')),
        ),
      ),
    );
  });
}

Directory _writeFolder({required String circle}) {
  final folder = Directory.systemTemp.createTempSync('count_artwork_test');
  addTearDown(() => folder.deleteSync(recursive: true));
  File('${folder.path}/stratum_circle_flags.g.dart').writeAsStringSync(circle);
  File('${folder.path}/stratum_rectangle_flags.g.dart')
      .writeAsStringSync("    data: 'RRRR',\n");
  File('${folder.path}/stratum_bank_logos.g.dart')
      .writeAsStringSync("    data: 'KKKK',\n");
  return folder;
}
