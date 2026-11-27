import 'dart:io';

import 'package:stratum_icons_tool/artwork_folders.dart';
import 'package:stratum_icons_tool/artwork_rules.dart';
import 'package:test/test.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('artwork_folders_'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('a missing set folder is a problem, not an exception', () {
    Directory('${dir.path}/circle').createSync();
    File('${dir.path}/circle/b.svg').writeAsStringSync('');
    File('${dir.path}/circle/a.svg').writeAsStringSync('');
    File('${dir.path}/circle/notes.txt').writeAsStringSync('');

    final result = readArtworkFiles(dir.path);

    expect(result.files[ArtworkSet.circle], ['a.svg', 'b.svg']);
    expect(result.files[ArtworkSet.rectangle], isEmpty);
    expect(result.files[ArtworkSet.bank], isEmpty);
    expect(result.problems, [
      'artwork/rectangle: folder missing',
      'artwork/bank: folder missing',
    ]);
  });
}
