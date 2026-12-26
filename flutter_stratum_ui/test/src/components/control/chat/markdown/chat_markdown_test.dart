import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/markdown/chat_markdown.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../common/fakes/fake_stratum_theme.dart';
import 'chat_markdown_host.dart';

const String _document =
    '# Release notes\n\n'
    'Intro paragraph.\n\n'
    '- first item\n'
    '- second item\n\n'
    '1. step one\n'
    '2. step two\n\n'
    '```dart\n'
    'final answer = 42;\n'
    '```\n\n'
    'Closing paragraph.';

const String _long =
    '# A heading that is long enough to wrap onto several lines\n\n'
    'A paragraph with plenty of words so that it wraps many times at a '
    'large text scale, including a [link with a long label](https://a.b) '
    'and `inline code that is rather long` in the middle.\n\n'
    '1. an ordered item that also needs to wrap across lines\n'
    '2. another ordered item\n\n'
    '```dart\n'
    'final aVeryLongVariableName = '
    'someFunction(argumentOne, argumentTwo);\n'
    '```\n';

/// The label of each node a screen reader visits, in its order.
List<String> _traversal(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.getSemanticsData().label,
];

/// The one node whose label holds [part]; fails when none or several do.
int _nodeOf(List<String> labels, String part) {
  final hits = [
    for (var i = 0; i < labels.length; i++)
      if (labels[i].contains(part)) i,
  ];
  expect(hits, hasLength(1), reason: '"$part" in $labels');
  return hits.single;
}

/// The paragraphs that wrap, so none inside a horizontal scroll.
Iterable<RenderParagraph> _wrappingParagraphs(WidgetTester tester) sync* {
  final texts = find.descendant(
    of: find.byType(ChatMarkdown),
    matching: find.byType(RichText),
  );
  for (final element in texts.evaluate()) {
    final scroll = element.findAncestorWidgetOfExactType<Scrollable>();
    if (scroll?.axis == Axis.horizontal) continue;
    yield element.renderObject! as RenderParagraph;
  }
}

Size _sizeOfText(WidgetTester tester, String part) => tester.getSize(
  find.descendant(
    of: find.byType(ChatMarkdown),
    matching: find.textContaining(part, findRichText: true),
  ),
);

void main() {
  group('ChatMarkdown', () {
    testWidgets('markdown reads in source order to a screen reader', (
      tester,
    ) async {
      tallView(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        markdownHost(ChatMarkdown(text: _document, onCopyPressed: (_) {})),
      );

      final labels = _traversal(tester);
      final order = [
        _nodeOf(labels, 'Release notes'),
        _nodeOf(labels, 'Intro paragraph.'),
        _nodeOf(labels, 'first item'),
        _nodeOf(labels, 'second item'),
        _nodeOf(labels, 'step one'),
        _nodeOf(labels, 'step two'),
        _nodeOf(labels, 'final answer = 42;'),
        _nodeOf(labels, 'Copy'),
        _nodeOf(labels, 'Closing paragraph.'),
      ];

      for (var i = 1; i < order.length; i++) {
        expect(order[i], greaterThan(order[i - 1]), reason: '$labels');
      }
      handle.dispose();
    });

    testWidgets('markdown wraps at 200% text scale with no overflow and no '
        'clipped text', (tester) async {
      tallView(tester, height: 8000);
      await tester.pumpWidget(
        markdownHost(ChatMarkdown(text: _long, onLinkOpened: (_) {})),
      );
      final lineHeight = _sizeOfText(tester, 'plenty of words').height;

      await tester.pumpWidget(
        markdownHost(
          ChatMarkdown(text: _long, onLinkOpened: (_) {}),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        _sizeOfText(tester, 'plenty of words').height,
        greaterThan(lineHeight * 2),
        reason: 'the paragraph wraps onto more lines',
      );
      expect(tester.getSize(find.byType(ChatMarkdown)).width, hostWidth);
      expect(_wrappingParagraphs(tester), isNotEmpty);
      for (final paragraph in _wrappingParagraphs(tester)) {
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(paragraph.size.width, lessThanOrEqualTo(hostWidth));
        expect(
          paragraph.size.height,
          greaterThanOrEqualTo(paragraph.textSize.height - 0.5),
        );
      }
    });

    testWidgets('a code block scrolls horizontally at 200% text scale '
        'instead of clipping its line', (tester) async {
      tallView(tester, height: 8000);
      await tester.pumpWidget(
        markdownHost(const ChatMarkdown(text: _long), textScale: 2),
      );

      final scrollable = find.descendant(
        of: find.byType(ChatMarkdown),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.right,
        ),
      );
      final position = tester.state<ScrollableState>(scrollable).position;
      expect(position.maxScrollExtent, greaterThan(0));

      await tester.drag(scrollable, const Offset(-120, 0));
      expect(position.pixels, greaterThan(0));
    });

    testWidgets('an open code fence renders while text streams in', (
      tester,
    ) async {
      await tester.pumpWidget(
        markdownHost(
          const ChatMarkdown(text: 'Here is code:\n\n```dart\nfinal a = 1;'),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('final a = 1;'), findsOneWidget);

      await tester.pumpWidget(
        markdownHost(
          const ChatMarkdown(
            text: 'Here is code:\n\n```dart\nfinal a = 1;\nfinal b = 2;',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('final b = 2;'), findsOneWidget);
    });

    testWidgets("each code block's copy button names the copy label and fires "
        'onCopyPressed with the block text', (tester) async {
      final copied = <String>[];
      await tester.pumpWidget(
        markdownHost(
          ChatMarkdown(
            text:
                '```dart\nfinal a = 1;\n```\n\n'
                'between\n\n'
                '```sh\necho hi\n```\n',
            copyLabel: 'Copy code',
            onCopyPressed: copied.add,
          ),
        ),
      );

      final buttons = find.byType(StratumIconButton);
      expect(buttons, findsNWidgets(2));
      expect(
        tester.widget<StratumIconButton>(buttons.first).semanticLabel,
        'Copy code',
      );

      await tester.tap(buttons.first);
      await tester.tap(buttons.last);

      expect(copied, ['final a = 1;', 'echo hi']);
    });

    testWidgets(
      'copy button takes the built-in copy label when none is given',
      (tester) async {
        await tester.pumpWidget(
          markdownHost(
            ChatMarkdown(
              text: '```dart\nfinal a = 1;\n```',
              onCopyPressed: (_) {},
            ),
          ),
        );

        expect(
          tester
              .widget<StratumIconButton>(find.byType(StratumIconButton))
              .semanticLabel,
          builtInLabelsFor(const Locale('en')).copyLabel,
        );
      },
    );

    testWidgets('a code block draws no copy button without onCopyPressed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        markdownHost(const ChatMarkdown(text: '```dart\nfinal a = 1;\n```')),
      );

      expect(find.byType(StratumIconButton), findsNothing);
      expect(find.textContaining('final a = 1;'), findsOneWidget);
      expect(
        _traversal(tester),
        isNot(contains(builtInLabelsFor(const Locale('en')).copyLabel)),
      );
      handle.dispose();
    });
  });

  group('a text that grows', () {
    testWidgets('keeps the same theme objects across rebuilds, so the markdown '
        'package keeps what it laid out', (tester) async {
      GptMarkdownThemeData gptTheme() => tester
          .widget<GptMarkdownTheme>(find.byType(GptMarkdownTheme))
          .gptThemeData;
      ThemeData ambient() => Theme.of(tester.element(find.byType(GptMarkdown)));

      await tester.pumpWidget(markdownHost(const ChatMarkdown(text: 'One')));
      final firstGpt = gptTheme();
      final firstAmbient = ambient();
      await tester.pumpWidget(
        markdownHost(const ChatMarkdown(text: 'One two **three**')),
      );

      expect(gptTheme(), same(firstGpt));
      expect(ambient(), same(firstAmbient));
    });

    testWidgets('builds its theme again when an alert title changes', (
      tester,
    ) async {
      GptMarkdownThemeData gptTheme() => tester
          .widget<GptMarkdownTheme>(find.byType(GptMarkdownTheme))
          .gptThemeData;

      await tester.pumpWidget(markdownHost(const ChatMarkdown(text: 'One')));
      final first = gptTheme();
      await tester.pumpWidget(
        markdownHost(const ChatMarkdown(text: 'One', alertNoteLabel: 'Heads')),
      );

      expect(gptTheme(), isNot(same(first)));
    });
  });

  testWidgets('a code block wider than its bubble draws one scrollbar on '
      'desktop', (tester) async {
    tallView(tester);
    await tester.pumpWidget(
      markdownHost(
        ambient: ThemeData(platform: defaultTargetPlatform),
        ChatMarkdown(text: '```dart\nfinal line = "${'x' * 200}";\n```'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(StratumScrollbar), findsOneWidget);
  }, variant: TargetPlatformVariant.desktop());

  for (final look in StratumScrollbarLook.values) {
    testWidgets(
      'the shown ${look.name} scrollbar lies below the last code line',
      (tester) async {
        tallView(tester);
        await tester.pumpWidget(
          markdownHost(
            ambient: ThemeData(platform: defaultTargetPlatform),
            StratumComponentDefaults(
              styles: const {},
              parts: {
                StratumScrollbar: StratumScrollbarStyle(
                  look: look,
                  visibility: StratumScrollbarVisibility.always,
                ),
              },
              child: ChatMarkdown(
                text: '```dart\nfirst();\nfinal line = "${'x' * 200}";\n```',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final bar = tester.getRect(find.byType(StratumScrollbar));
        final barTop =
            bar.bottom - StratumScrollbarMetrics.of(look).barThickness;
        expect(
          tester.getRect(find.textContaining('final line')).bottom,
          lessThanOrEqualTo(barTop),
        );
      },
      variant: TargetPlatformVariant.desktop(),
    );
  }

  for (final look in StratumScrollbarLook.values) {
    testWidgets('a focused code block paints its ring below the code under the '
        '${look.name} scrollbar look', (tester) async {
      tallView(tester);
      const shot = Key('shot');
      await tester.pumpWidget(
        RepaintBoundary(
          key: shot,
          child: markdownHost(
            ambient: ThemeData(platform: defaultTargetPlatform),
            StratumComponentDefaults(
              styles: const {},
              parts: {StratumScrollbar: StratumScrollbarStyle(look: look)},
              // Tab needs a focused node to start from.
              child: Focus(
                autofocus: true,
                skipTraversal: true,
                child: ChatMarkdown(text: '```dart\n${'x' * 200}\n```'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      final view = tester.getRect(
        find.descendant(
          of: find.byType(ChatMarkdown),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      final focus = fakeTheme.focus;
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(shot),
      );
      final painted = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = (await image.toByteData())!;
        final at =
            Offset(view.center.dx, view.bottom + focus.outsideGap) +
            Offset(0, focus.outsideWidth / 2);
        final offset = (at.dy.floor() * image.width + at.dx.floor()) * 4;
        image.dispose();
        return Color.fromARGB(
          bytes.getUint8(offset + 3),
          bytes.getUint8(offset),
          bytes.getUint8(offset + 1),
          bytes.getUint8(offset + 2),
        );
      });

      expect(painted, isSameColorAs(focus.outsideColor, threshold: 0.01));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a wide table paints one scrollbar thumb inside a page view', (
    tester,
  ) async {
    tallView(tester);
    final head = List.generate(8, (i) => ' column$i ').join('|');
    final rule = List.filled(8, '---').join('|');
    await tester.pumpWidget(
      markdownHost(
        ambient: ThemeData(platform: defaultTargetPlatform),
        StratumComponentDefaults(
          styles: const {},
          parts: const {
            StratumScrollbar: StratumScrollbarStyle(
              visibility: StratumScrollbarVisibility.always,
            ),
          },
          child: SizedBox(
            height: 600,
            child: PageViewLayout(
              children: [ChatMarkdown(text: '|$head|\n|$rule|\n|$head|\n')],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final thumbs = find.byElementPredicate((element) {
      final widget = element.widget;
      if (widget is! CustomPaint ||
          widget.foregroundPainter is! ScrollbarPainter) {
        return false;
      }
      final pattern = paints
        ..something(
          (method, arguments) => method == #drawRRect || method == #drawRect,
        );
      return (pattern as Matcher).matches(element.renderObject, {});
    });
    expect(
      find.descendant(
        of: find.byType(ChatMarkdown),
        matching: thumbs,
        matchRoot: true,
      ),
      findsOneWidget,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
