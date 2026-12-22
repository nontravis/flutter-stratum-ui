import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../bin/keywords.dart';

// The key of the weight property of a Figma glyph set.
const _weight = '\u{1F3CB}\u{FE0F} weight';

String _unit({
  required String name,
  String level = 'set',
  String? description,
  bool hasWeight = true,
}) => jsonEncode({
  'level': level,
  'name': name,
  'description': ?description,
  'properties': {if (hasWeight) _weight: <String, Object?>{}},
});

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('keywords_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  void write(String file, String text) =>
      File('${dir.path}/$file').writeAsStringSync(text);

  test('reads the keywords of a set with a description and one without', () {
    write(
      'arrowupleft.json',
      _unit(name: 'ArrowUpLeft', description: 'a, b c'),
    );
    write('bell.json', _unit(name: 'Bell'));
    expect(readKeywords(dir), {
      'arrow-up-left': ['a', 'b c'],
      'bell': <String>[],
    });
  });

  test('joins the lines of a description with one space', () {
    write(
      'esc.json',
      _unit(name: 'Esc', description: 'Purpose\nA key,\r\n\nescape, quit'),
    );
    expect(readKeywords(dir), {
      'esc': ['Purpose A key', 'escape', 'quit'],
    });
  });

  test('skips an id file, a non-set unit, and a set with no weight', () {
    write('bell.json', _unit(name: 'Bell', description: 'alarm'));
    write('bell.ids.json', _unit(name: 'BellIds', description: 'x'));
    write('bellvariant.json', _unit(name: 'BellVariant', level: 'variant'));
    write('logo.json', _unit(name: 'Logo', hasWeight: false));
    expect(readKeywords(dir).keys, ['bell']);
  });

  test('sorts the keys of the written file', () {
    write('b.json', _unit(name: 'Bee'));
    write('a.json', _unit(name: 'Ant'));
    final file = File('${dir.path}/keywords.json');
    writeKeywords(file, readKeywords(dir));
    expect((jsonDecode(file.readAsStringSync()) as Map<String, Object?>).keys, [
      'ant',
      'bee',
    ]);
  });
}
