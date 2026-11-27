import 'dart:io';

import 'package:stratum_icons_tool/mirror.dart';
import 'package:test/test.dart';

void main() {
  test('lists each mirror name that matches no glyph set', () {
    expect(
      unknownMirrorNames(
        {'arrow-left', 'arow-right'},
        ['arrow-left', 'arrow-right'],
      ),
      ['arow-right'],
    );
  });

  test('returns nothing when every name matches a set', () {
    expect(
      unknownMirrorNames(
        {'arrow-left', 'arrow-right'},
        ['arrow-left', 'arrow-right', 'bell'],
      ),
      isEmpty,
    );
  });

  test('sorts the unknown names', () {
    expect(unknownMirrorNames({'zeta', 'alpha', 'bell'}, ['bell']), [
      'alpha',
      'zeta',
    ]);
  });

  test('reads names trimmed and skips blank lines', () {
    final temp = Directory.systemTemp.createTempSync('stratum_mirror_test_');
    addTearDown(() => temp.deleteSync(recursive: true));
    final file = File('${temp.path}/mirror.txt')
      ..writeAsStringSync(' arrow-left \n\narrow-right\n');

    expect(readMirror(file), {'arrow-left', 'arrow-right'});
  });

  test('the committed mirror list matches the glyph sets of svg/', () {
    final sets = {
      for (final file in Directory('svg').listSync().whereType<File>())
        if (file.path.endsWith('.svg'))
          () {
            final name = file.uri.pathSegments.last;
            final key = name.substring(0, name.length - '.svg'.length);
            return key.substring(0, key.lastIndexOf('-'));
          }(),
    };

    expect(unknownMirrorNames(readMirror(File('mirror.txt')), sets), isEmpty);
  });
}
