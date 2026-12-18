import 'package:flutter_stratum_ui/src/components/form/text_input/tag_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('split keeps the last piece and splits on comma and line break', () {
    expect(splitPaste('a, b\nc'), ['a', ' b', 'c']);
    expect(splitPaste('b,c'), ['b', 'c']);
    expect(splitPaste('a\r\nb\rc'), ['a', 'b', 'c']);
    expect(splitPaste('d,'), ['d', '']);
    expect(splitPaste('solo'), ['solo']);
  });

  for (final (name, comma) in [
    ('Arabic comma', '\u060C'),
    ('full-width comma', '\uFF0C'),
    ('ideographic comma', '\u3001'),
  ]) {
    test('the $name separates pieces like the comma', () {
      expect(hasTagSeparator(comma), isTrue);
      expect(splitPaste('a${comma}b$comma'), ['a', 'b', '']);
    });
  }

  test('the semicolon stays text', () {
    expect(hasTagSeparator('a;b'), isFalse);
    expect(splitPaste('a;b'), ['a;b']);
  });

  test('inserted text drops the head and tail an edit leaves alone', () {
    expect(insertedText('x, y', 'x, yz'), 'z');
    expect(insertedText('x, y', 'm, n'), 'm, n');
    expect(insertedText('a', 'a,'), ',');
    expect(insertedText('ab', 'a,b'), ',');
    expect(hasTagSeparator(insertedText('x, y', 'm, n')), isTrue);
  });

  test('commit trims and skips a blank piece silently', () {
    final result = commitPieces(['  c ', '   ', ''], ['a']);

    expect(result.next, ['a', 'c']);
    expect(result.outcomes.map((o) => (o is TagAdded, o.value)), [(true, 'c')]);
  });

  test('commit skips a piece equal to a tag, case-sensitive', () {
    final result = commitPieces([' a ', 'A'], ['a']);

    expect(result.next, ['a', 'A']);
    expect(result.outcomes[0], isA<TagDuplicate>());
    expect(result.outcomes[0].value, 'a');
    expect(result.outcomes[1], isA<TagAdded>());
  });

  test('commit skips a piece repeated within one paste', () {
    final result = commitPieces(['b', ' b'], const []);

    expect(result.next, ['b']);
    expect(result.outcomes[0], isA<TagAdded>());
    expect(result.outcomes[1], isA<TagDuplicate>());
  });

  test('settle joins left-out pieces and returns one alone with no '
      'separator', () {
    final some = settlePending(['a', 'x', 'y'], ['a']);
    expect(some.text, 'x, y');
    expect(some.accepted, ['a']);

    final one = settlePending(['a', 'x'], ['a']);
    expect(one.text, 'x');

    final all = settlePending(['a'], ['a']);
    expect(all.text, '');
  });
}
