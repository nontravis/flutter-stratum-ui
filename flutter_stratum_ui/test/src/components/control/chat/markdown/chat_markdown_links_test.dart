import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../common/fakes/fake_stratum_theme.dart';
import 'chat_markdown_host.dart';

const String _url = 'https://example.com/docs?a=1';
const String _source = '[docs]($_url)';

Offset _onLink(WidgetTester tester) =>
    tester.getTopLeft(find.byType(ChatMarkdown)) + const Offset(10, 10);

Future<MouseCursor> _cursorOver(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await mouse.addPointer(location: const Offset(700, 700));
  addTearDown(mouse.removePointer);
  await mouse.moveTo(at);
  await tester.pump();
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
}

Iterable<TextSpan> _spans(WidgetTester tester) sync* {
  for (final paragraph in tester.widgetList<RichText>(find.byType(RichText))) {
    final found = <TextSpan>[];
    paragraph.text.visitChildren((span) {
      if (span is TextSpan) found.add(span);
      return true;
    });
    yield* found;
  }
}

void main() {
  group('ChatMarkdown links', () {
    testWidgets('a link is a real link with onLinkOpened: semantics link, '
        'pointer cursor, and a tap that reports its URL', (tester) async {
      final handle = tester.ensureSemantics();
      final opened = <String>[];
      await tester.pumpWidget(
        markdownHost(ChatMarkdown(text: _source, onLinkOpened: opened.add)),
      );

      final node = tester.getSemantics(find.bySemanticsLabel('docs'));
      expect(node.getSemanticsData().flagsCollection.isLink, isTrue);
      expect(
        node.getSemanticsData().linkUrl,
        isNull,
        reason: 'no href reaches the web semantics tree',
      );
      expect(
        await _cursorOver(tester, _onLink(tester)),
        SystemMouseCursors.click,
      );

      await tester.tapAt(_onLink(tester));
      expect(opened, [_url]);
      handle.dispose();
    });

    testWidgets('a link with an empty label shows and reads its URL as its '
        'name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        markdownHost(ChatMarkdown(text: '[]($_url)', onLinkOpened: (_) {})),
      );

      expect(find.byType(LinkSurface), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(LinkSurface),
          matching: find.textContaining(_url, findRichText: true),
        ),
        findsWidgets,
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(_url))
            .getSemanticsData()
            .flagsCollection
            .isLink,
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('a link with no onLinkOpened draws as plain body text: no '
        'underline, no link colour, no pointer cursor, no link semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(markdownHost(const ChatMarkdown(text: _source)));

      final spans = _spans(tester).where((span) => span.text == 'docs');
      expect(spans, isNotEmpty);
      for (final span in spans) {
        expect(
          span.style?.decoration ?? TextDecoration.none,
          TextDecoration.none,
        );
        expect(span.style?.color, fakeTextColors[FontColor.primary]);
      }
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('docs'))
            .getSemanticsData()
            .flagsCollection
            .isLink,
        isFalse,
      );
      expect(
        await _cursorOver(tester, _onLink(tester)),
        isNot(SystemMouseCursors.click),
      );
      handle.dispose();
    });
  });

  group('ChatMarkdown link schemes', () {
    /// Each way the renderer reads a link, with [url] as its target.
    final routes = <String, String Function(String url)>{
      'a markdown link': (url) => '[docs]($url)',
      'an autolink': (url) => '<$url>',
      'an HTML anchor': (url) => '<a href="$url">docs</a>',
      'a reference link': (url) => '[docs][r]\n\n[r]: $url',
    };
    const unsafe = [
      'javascript:alert(1)',
      'JavaScript:alert(1)',
      'data:text/html,hi',
      'file:///etc/passwd',
      '/relative/path',
      '//evil.example.com/x',
      'xmpp:a@example.com',
      '&#106;avascript:alert(1)',
    ];

    for (final route in routes.entries) {
      for (final url in unsafe) {
        testWidgets('${route.key} to $url draws as plain text with no link '
            'semantics, no tap, and no cursor', (tester) async {
          final handle = tester.ensureSemantics();
          final opened = <String>[];
          await tester.pumpWidget(
            markdownHost(
              ChatMarkdown(text: route.value(url), onLinkOpened: opened.add),
            ),
          );

          expect(find.byType(LinkSurface), findsNothing);
          for (final node
              in tester.semantics.simulatedAccessibilityTraversal()) {
            final data = node.getSemanticsData();
            expect(data.flagsCollection.isLink, isFalse);
            expect(data.linkUrl, isNull);
          }
          await tester.tapAt(_onLink(tester));
          expect(opened, isEmpty);
          expect(
            await _cursorOver(tester, _onLink(tester)),
            isNot(SystemMouseCursors.click),
          );
          handle.dispose();
        });
      }
    }

    for (final url in [
      'https://example.com/a',
      'HTTPS://EXAMPLE.COM/a',
      'http://example.com/a',
      'mailto:a@example.com',
    ]) {
      testWidgets('a markdown link to $url is a link and reports its URL', (
        tester,
      ) async {
        final opened = <String>[];
        await tester.pumpWidget(
          markdownHost(
            ChatMarkdown(text: '[docs]($url)', onLinkOpened: opened.add),
          ),
        );

        expect(find.byType(LinkSurface), findsOneWidget);
        await tester.tapAt(_onLink(tester));
        expect(opened, [url]);
      });
    }

    testWidgets('a citation whose definition is not a safe link never reports '
        'its URL', (tester) async {
      final opened = <String>[];
      await tester.pumpWidget(
        markdownHost(
          ChatMarkdown(
            text: 'A claim [1]\n\n[1]: javascript:alert(1)',
            onLinkOpened: opened.add,
          ),
        ),
      );

      await tester.tap(find.textContaining('1', findRichText: true).first);
      expect(opened, isEmpty);
    });
  });

  group('ChatMarkdown link keyboard', () {
    /// [markdown] after a focusable [before], so Tab has a place to start.
    Future<void> pumpAfter(
      WidgetTester tester,
      FocusNode before,
      ChatMarkdown markdown,
    ) async {
      await tester.pumpWidget(
        markdownHost(
          Column(
            children: [
              Focus(focusNode: before, child: const SizedBox(height: 8)),
              markdown,
            ],
          ),
        ),
      );
      before.requestFocus();
      await tester.pump();
    }

    testWidgets('Tab reaches a link in reading order and Enter '
        'reports its URL', (tester) async {
      final opened = <String>[];
      final before = FocusNode();
      addTearDown(before.dispose);
      await pumpAfter(
        tester,
        before,
        ChatMarkdown(
          text:
              '[first](https://a.example/1) and [second](https://a.example/2)',
          onLinkOpened: opened.add,
        ),
      );

      for (final key in [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.enter,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pump();
      }

      expect(opened, ['https://a.example/1', 'https://a.example/2']);
    });

    testWidgets('a focused link takes the focus of the link surface', (
      tester,
    ) async {
      final before = FocusNode();
      addTearDown(before.dispose);
      await pumpAfter(
        tester,
        before,
        ChatMarkdown(text: '[docs](https://a.example/1)', onLinkOpened: (_) {}),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(LinkSurface), findsOneWidget);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'LinkSurface');
    });
  });
}
