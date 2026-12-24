import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown_alt_text.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'chat_markdown_host.dart';

Finder _text(String part) => find.textContaining(part, findRichText: true);

Future<void> _pump(WidgetTester tester, String text) => tester.pumpWidget(
  markdownHost(ChatMarkdown(text: text, onLinkOpened: (_) {})),
);

void main() {
  altTextCostAndSmuggling();
  group('ChatMarkdown image alt text', () {
    testWidgets('an image reads as its alt text, with no image widget', (
      tester,
    ) async {
      await _pump(tester, 'See ![a cat](https://x/p.png "title") here.');

      expect(_text('See a cat here.'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(_text('https://x'), findsNothing);
    });

    testWidgets('an image with empty alt text draws nothing', (tester) async {
      await _pump(tester, 'before ![](https://x/p.png) after');

      expect(_text('before  after'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('an HTML img reads as its alt text', (tester) async {
      await _pump(tester, 'See <img src="https://x/p.png" alt="a dog"> here.');

      expect(_text('a dog'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(_text('https://x'), findsNothing);
    });

    testWidgets('an image inside a code fence or an inline code span keeps '
        'its literal text', (tester) async {
      await _pump(
        tester,
        'Use `![a](u)` like this:\n\n```md\n![b](https://x/p.png)\n```\n',
      );

      expect(_text('![a](u)'), findsOneWidget);
      expect(_text('![b](https://x/p.png)'), findsOneWidget);
    });

    testWidgets(
      'an alt text that holds image syntax renders as text and builds '
      'no image',
      (tester) async {
        await tester.pumpWidget(
          markdownHost(const ChatMarkdown(text: '![![x](https://e/a.png)](u)')),
        );

        expect(_text('![x](https://e/a.png)'), findsOneWidget);
        expect(find.byType(Image), findsNothing);
      },
    );

    testWidgets('an alt text cannot join the text after it into an image', (
      tester,
    ) async {
      await _pump(tester, '![a!](u)[b](https://e/a.png)');

      expect(find.byType(Image), findsNothing);
    });

    for (final source in [
      '![- a](u)',
      '![1. a](u)',
      '![# a](u)',
      '![> a](u)',
      r'![$$a$$](u)',
      '![](u)![- a](v)',
    ]) {
      testWidgets('the alt text of $source keeps a block starter at the line '
          'start as literal text', (tester) async {
        await _pump(tester, source);

        final alt = source.substring(
          source.lastIndexOf('![') + 2,
          source.lastIndexOf(']'),
        );
        expect(_text(alt), findsOneWidget);
      });
    }

    testWidgets('a reference image renders its alt text', (tester) async {
      await _pump(tester, 'See ![a cat][r] here.\n\n[r]: https://x/p.png');

      expect(_text('See a cat here.'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('a link is left alone', (tester) async {
      await tester.pumpWidget(
        markdownHost(
          const ChatMarkdown(text: 'Open [docs](https://x/docs) now.'),
        ),
      );

      expect(_text('Open docs now.'), findsOneWidget);
    });
  });
}

/// How many samples each line size takes; the lowest counts, so a sample the
/// machine paused does not.
const int _samples = 15;

/// How far past its share of length the long line's pass may go: a linear
/// pass stays near 1, a quadratic one near 8.
const int _slack = 3;

/// The size of a long line, as a multiple of the short one.
const int _longScale = 8;

/// The time [passes] reads of [line] take, in microseconds.
int _micros(String line, int passes) {
  late String result;
  final watch = Stopwatch()..start();
  for (var i = 0; i < passes; i++) {
    result = replaceImagesWithAltText(line);
  }
  watch.stop();
  expect(result, line);
  return watch.elapsedMicroseconds;
}

/// Fails when the cost of reading grows faster than the line, from [short]
/// to [long].
///
/// One sample reads [short] as many times as its length fits in [long], so
/// both samples last about as long and load slows them alike.
void _expectLinearAndUnchanged(String short, String long) {
  final passes = long.length ~/ short.length;
  var shortest = _micros(short, passes);
  var longest = _micros(long, 1);
  for (var i = 1; i < _samples; i++) {
    shortest = math.min(shortest, _micros(short, passes));
    longest = math.min(longest, _micros(long, 1));
  }

  expect(
    longest,
    lessThan(_slack * shortest * long.length / (short.length * passes)),
    reason:
        '${long.length} chars against $passes reads of ${short.length} chars',
  );
}

/// Backtick runs falling from [count] long, after a "!" so the line is
/// scanned rather than copied.
String _fallingBacktickRuns(int count) =>
    '!${[for (var n = count; n > 0; n--) '`' * n].join('a')}';

void altTextCostAndSmuggling() {
  group('replaceImagesWithAltText', () {
    final hostileLines = <String, String Function(int scale)>{
      '"![" repeated': (scale) => '![' * (3000 * scale),
      '"![a](" repeated': (scale) => '![a](' * (1200 * scale),
      '"<img" with no ">"': (scale) => '<img' * (1500 * scale),
      'backtick runs falling in length': (scale) =>
          _fallingBacktickRuns(100 * scale),
      '"![" repeated, then "]" repeated': (scale) =>
          '![' * (2000 * scale) + ']' * (2000 * scale),
      '"![" repeated, then "](" repeated': (scale) =>
          '![' * (1500 * scale) + '](' * (1500 * scale),
      '"![(" repeated, then "]" repeated': (scale) =>
          '![(' * (1500 * scale) + ']' * (1500 * scale),
      '"![`" repeated, then "]" repeated': (scale) =>
          '![`' * (1500 * scale) + ']' * (1500 * scale),
    };
    for (final shape in hostileLines.entries) {
      test('a line of ${shape.key} is read in one pass', () {
        _expectLinearAndUnchanged(shape.value(1), shape.value(_longScale));
      });

      test('a line of ${shape.key} is read in one pass while the text '
          'defines a reference label', () {
        const defined = '\n\n[r]: https://x/p.png';

        _expectLinearAndUnchanged(
          '${shape.value(1)}$defined',
          '${shape.value(_longScale)}$defined',
        );
      });
    }

    test('alt text comes out escaped so it reads literally', () {
      expect(
        replaceImagesWithAltText('![*a* <b> [c](d)](u)'),
        '&#42;a&#42; &#60;b&#62; &#91;c&#93;&#40;d&#41;',
      );
    });

    test('a reference image reads as its alt text', () {
      const defined = '\n\n[r]: https://x/p.png';

      expect(
        replaceImagesWithAltText('a ![cat][r] b$defined'),
        'a cat b$defined',
      );
      expect(
        replaceImagesWithAltText('a ![cat][] b$defined'),
        'a cat b$defined',
      );
      expect(replaceImagesWithAltText('a ![r] b$defined'), 'a r b$defined');
      expect(replaceImagesWithAltText('a ![r] b'), 'a ![r] b');
    });

    test('an unclosed <img leaves the images after it on the line '
        'replaced', () {
      expect(
        replaceImagesWithAltText('a <img src="u" ![cat](https://e/p.png) b'),
        'a <img src="u" cat b',
      );
    });

    for (final source in [
      '!![](https://e/p.png)[b](https://e/a.png)',
      '!<img src="https://e/p.png">[b](https://e/a.png)',
    ]) {
      testWidgets('a "!" before the image in $source cannot join the link '
          'after it into an image', (tester) async {
        await _pump(tester, source);

        expect(find.byType(LinkSurface), findsOneWidget);
        expect(_text('b'), findsWidgets);
        expect(find.byType(Image), findsNothing);

        final result = replaceImagesWithAltText(source);
        expect(result, isNot(contains('![')));
        expect(result, endsWith('[b](https://e/a.png)'));
      });
    }

    test('a 300-char alt text still replaces its image', () {
      final alt = 'a' * 300;

      expect(replaceImagesWithAltText('![$alt](https://e/p.png)'), alt);
    });

    test('a reference image whose alt text is padded past the label cap '
        'with whitespace reads as its alt text', () {
      final alt = '${' ' * 150}a${' ' * 60}';
      const defined = '\n\n[a]: https://x/p.png';

      expect(
        replaceImagesWithAltText('x ![$alt] y$defined'),
        'x $alt y$defined',
      );
    });

    test(r'an escaped \![ stays literal', () {
      expect(replaceImagesWithAltText(r'a \![b](u) c'), r'a \![b](u) c');
    });
  });
}
