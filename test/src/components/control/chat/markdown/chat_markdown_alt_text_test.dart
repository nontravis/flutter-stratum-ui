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

/// How long [run] takes, in milliseconds.
int _millis(void Function() run) {
  final watch = Stopwatch()..start();
  run();
  return watch.elapsedMilliseconds;
}

void _expectLinearAndUnchanged(String line) {
  late String result;
  final millis = _millis(() => result = replaceImagesWithAltText(line));
  expect(
    millis,
    lessThan(_budgetMillis),
    reason: 'one line of ${line.length} chars',
  );
  expect(result, line);
}

/// Far above a linear pass, far below a quadratic one on these lines.
const int _budgetMillis = 1000;

const int _repeats = 50000;

void altTextCostAndSmuggling() {
  group('replaceImagesWithAltText', () {
    final hostileLines = <String, String>{
      '"![" repeated': '![' * 25000,
      '"![a](" repeated': '![a](' * 10000,
      '"<img" with no ">"': '<img' * 12500,
      'backtick runs falling in length': [for (var n = 300; n > 0; n--) '`' * n]
          .join('a'),
      '"![" repeated, then "]" repeated': '![' * _repeats + ']' * _repeats,
      '"![" repeated, then "](" repeated': '![' * _repeats + '](' * _repeats,
      '"![(" repeated, then "]" repeated': '![(' * _repeats + ']' * _repeats,
      '"![`" repeated, then "]" repeated': '![`' * _repeats + ']' * _repeats,
    };
    for (final shape in hostileLines.entries) {
      test('a line of ${shape.key} is read in one pass', () {
        _expectLinearAndUnchanged(shape.value);
      });

      test('a line of ${shape.key} is read in one pass while the text '
          'defines a reference label', () {
        _expectLinearAndUnchanged('${shape.value}\n\n[r]: https://x/p.png');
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
