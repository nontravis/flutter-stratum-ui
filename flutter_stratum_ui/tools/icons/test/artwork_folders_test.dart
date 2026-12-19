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
      'artwork/social: folder missing',
      'artwork/wallet: folder missing',
      'artwork/store: folder missing',
      'artwork/logo: folder missing',
    ]);
  });

  test('the social, wallet, and store folders are listed and sorted', () {
    for (final set in ['social', 'wallet', 'store']) {
      Directory('${dir.path}/$set').createSync();
      File('${dir.path}/$set/b-$set.svg').writeAsStringSync('');
      File('${dir.path}/$set/a-$set.svg').writeAsStringSync('');
    }

    final result = readArtworkFiles(dir.path);

    expect(result.files[ArtworkSet.social], ['a-social.svg', 'b-social.svg']);
    expect(result.files[ArtworkSet.wallet], ['a-wallet.svg', 'b-wallet.svg']);
    expect(result.files[ArtworkSet.store], ['a-store.svg', 'b-store.svg']);
    expect(result.problems, [
      'artwork/circle: folder missing',
      'artwork/rectangle: folder missing',
      'artwork/bank: folder missing',
      'artwork/logo: folder missing',
    ]);
  });
}
