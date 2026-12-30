import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/remote/remote_lottie_names.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' show LottieComposition;

/// The names the reader finds in [animation], each as folder and file.
List<(String, String)> _read(List<int> animation) {
  final reader = LottieNameReader(Uint8List.fromList(animation));
  final names = <(String, String)>[];
  while (!reader.isDone) {
    final name = reader.readOn();
    if (name != null) names.add((name.folder, name.file));
  }
  return names;
}

/// The names the player keeps from [animation], each as folder and file.
Future<List<(String, String)>> _play(List<int> animation) async {
  final composition = await LottieComposition.fromBytes(animation);
  return [
    for (final image in composition.images.values)
      (image.dirName, image.fileName),
  ];
}

/// An animation the player plays, with [members] among its own.
List<int> _animation(String members) => utf8.encode(
  '{"v":"5.7.4","fr":30,"ip":0,"op":1,"w":4,"h":4,"layers":[],$members}',
);

final Matcher _isUnreadable = throwsA(isA<UnreadableLottie>());

void main() {
  const mark = '\uFEFF';
  final markedKey = [
    for (final letter in 'assets'.codeUnits) '\\u00${letter.toRadixString(16)}',
  ].join(mark);
  const shapes =
      '"layers":[{"ty":4,"nm":"assets","ks":{},"shapes":[{"ty":"gr","it":'
      '[{"ty":"fl","c":{"k":[1,0.5,-2.5e-3,1E+2]},"o":{"k":100}}]}]}]';
  final files = <String, (String, List<(String, String)>)>{
    'plain': (
      '"assets":[{"id":"a","w":1,"h":2,"u":"i/","p":"a.png","e":0}]',
      [('i/', 'a.png')],
    ),
    'no folder': ('"assets":[{"id":"a","p":"a.png"}]', [('', 'a.png')]),
    'escaped keys': (
      r'"\u0061ss\u0065t\u0073":[{"id":"a","\u0070":"a","\u0075":"b"}]',
      [('b', 'a')],
    ),
    'a key with a byte order mark around each letter': (
      '"$mark$markedKey$mark":[{"id":"a","${mark}p":"a"}]',
      [('', 'a')],
    ),
    'an escaped name': (
      r'"assets":[{"id":"a","p":"\ud83d\ude00\"\\\/\b\f\n\r\t\u00e9.png"}]',
      [('', '\u{1F600}"\\/\b\f\n\r\t\u00e9.png')],
    ),
    'a name with a byte order mark at each run': (
      '"assets":[{"id":"a","p":"${mark}da${r'\u0074'}${mark}a:x$mark"}]',
      [('', 'data:x$mark')],
    ),
    'a repeated key in one asset': (
      '"assets":[{"id":"a","p":"a","u":"b","p":"c","u":"d"}]',
      [('d', 'c')],
    ),
    'several assets members': (
      '"assets":[{"id":"a","p":"a"}],"assets":[],"assets":[{"id":"b","p":"b"}]',
      [('', 'a'), ('', 'b')],
    ),
    'whitespace': (
      '"assets"\t:\r\n [ { "id" : "a" , "p" : "a" } , {"id":"b"} ] ',
      [('', 'a')],
    ),
    'a composition with layers of its own': (
      '"assets":[{"id":"c",$shapes},{"id":"a","p":"a"}]',
      [('', 'a')],
    ),
    'the same keys elsewhere': (
      '"x":{"assets":[{"p":"no"}]},"y":[[{"p":"no"}]],"p":"no",'
          '"assets":[{"id":"a","x":{"p":"no","u":"no"},"y":["no"],"p":"a"}]',
      [('', 'a')],
    ),
    'a key longer than any read': (
      '"${'a' * 100}":1,"assets":[{"id":"a","p":"a","${'p' * 100}":"no"}]',
      [('', 'a')],
    ),
  };

  for (final MapEntry(:key, value: (members, names)) in files.entries) {
    test('$key: the reader finds the names the player finds', () async {
      final animation = _animation(members);

      expect(await _play(animation), names, reason: 'the player');
      expect(_read(animation), names, reason: 'the reader');
    });
  }

  test('a name is found across the end of a step', () {
    const step = LottieNameReader.bytesPerStep;
    const members = r'"assets":[{"p":"\u0061b.png"}]}';
    for (var gap = step - members.length - 8; gap <= step; gap++) {
      expect(_read(utf8.encode('{"x":"${'a' * gap}",$members')), [
        ('', 'ab.png'),
      ], reason: '$gap');
    }
  });

  test('a step ends inside a long value too', () {
    const length = 4 * LottieNameReader.bytesPerStep;
    final files = {
      'many values': '[${List.filled(length ~/ 2, 0).join(',')}]',
      'one string': '"${'a' * length}"',
      'one gap': '0${' ' * length}',
    };
    for (final MapEntry(:key, :value) in files.entries) {
      final reader = LottieNameReader(utf8.encode(value));
      var steps = 0;
      while (!reader.isDone) {
        reader.readOn();
        steps++;
      }
      expect(steps, 5, reason: key);
    }
  });

  test('the deepest file it reads is the deepest the player reads', () async {
    List<int> nested(int depth) =>
        _animation('"x":${'[' * (depth - 1)}${']' * (depth - 1)}');

    expect(_read(nested(maxLottieDepth)), isEmpty);
    await expectLater(_play(nested(maxLottieDepth)), completes);
    expect(() => _read(nested(maxLottieDepth + 1)), _isUnreadable);
    await expectLater(_play(nested(maxLottieDepth + 1)), throwsException);
  });

  test('a file that opens with a byte order mark is read', () {
    expect(_read(utf8.encode('$mark{"assets":[{"p":"a"}]}')), [('', 'a')]);
  });

  test('takes what a JSON decoder takes, and refuses what it refuses', () {
    const values = [
      '',
      ' ',
      '{}',
      '[]',
      '[1]',
      '[1,]',
      '[,1]',
      '[1 2]',
      '[',
      ']',
      '{',
      '}', //
      '[}', '{]', '{"a"}', '{"a":}', '{"a":1,}', '{"a" 1}', '{"a":1 "b":2}', //
      '{1:2}', '{,}', '{"a"::1}', '1 2', '{} x', '[]]', '"a', '"a"', '"', //
      'true', 'false', 'null', 'tru', 'nul', 'truex', 'TRUE', 'x', //
      '0', '-0', '01', '-', '+1', '1.', '.5', '1.5', '1e', '1e5', '1E-5', //
      '1e+', '-1.25e+10', '1.5.5', '--1', '1a', "'a'", '/**/1', '#\n1', //
      r'"\x"', r'"\"', r'"\u12"', r'"\u12g4"', r'"\u12aF"', '"\n"', '"\u0000"',
    ];
    for (final value in values) {
      var isJson = true;
      try {
        jsonDecode(value);
      } on FormatException {
        isJson = false;
      }
      expect(
        () => _read(utf8.encode(value)),
        isJson ? returnsNormally : _isUnreadable,
        reason: jsonEncode(value),
      );
    }
  });

  test('a name of broken text, or of no text, is refused', () {
    final broken = utf8.encode('{"assets":[{"p":"?"}]}');
    broken[broken.indexOf(0x3F)] = 0xFF;

    expect(() => _read(broken), _isUnreadable);
    for (final value in ['1', 'true', 'false', '{}', '[]']) {
      for (final key in ['p', 'u']) {
        final animation = utf8.encode('{"assets":[{"$key":$value}]}');
        expect(() => _read(animation), _isUnreadable, reason: '$key $value');
      }
    }
    expect(_read(utf8.encode('{"assets":[{"p":"a","p":null}]}')), isEmpty);
  });
}
