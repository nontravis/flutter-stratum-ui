// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/markdown_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/stratum_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:syntax_highlight/syntax_highlight.dart';
import 'package:url_launcher/link.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../support/catalog_theme.dart';
import '../../support/knob_probe.dart';

Widget _stubBuild(BuildContext context) => const SizedBox.shrink();

class _NoArgs extends StoryArgs<_Stub> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

class _Stub extends StatelessWidget {
  const _Stub();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _StubStory extends Story<_Stub, _NoArgs> {
  _StubStory()
    : super(name: 'Story', args: const _NoArgs(), builder: (_, _) => _Stub());
}

/// Every plain-text run of the rendered rich text, in order.
List<String> _plainTexts(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((rich) => rich.text.toPlainText())
    .toList();

bool _hasMarkup(WidgetTester tester) =>
    _plainTexts(tester).any((t) => t.contains('**') || t.contains('`'));

/// The style of the first span that carries exactly [text], or null.
TextStyle? _styleOfRun(WidgetTester tester, String text) {
  TextStyle? found;
  for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
    rich.text.visitChildren((span) {
      if (span is TextSpan && span.text == text) found ??= span.style;
      return true;
    });
  }
  return found;
}

sdk.ColorScheme _paneScheme(Brightness brightness) =>
    sdk.ThemeData(brightness: brightness).colorScheme;

Future<void> _pumpUnderPane(
  WidgetTester tester,
  Brightness brightness,
  String markdown,
) => tester.pumpWidget(
  probeApp(
    child: sdk.Theme(
      data: sdk.ThemeData(brightness: brightness),
      child: SingleChildScrollView(child: MarkdownText(markdown)),
    ),
  ),
);

/// The corner radius of [box], or null when it has none.
double? _radiusOf(DecoratedBox box) {
  final decoration = box.decoration;
  if (decoration is! BoxDecoration) return null;
  final radius = decoration.borderRadius;
  return radius is BorderRadius ? radius.topLeft.x : null;
}

Future<void> _openDescription(WidgetTester tester, String? docComment) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final set = await loadDefaultThemeSet();
  final component = Component(
    name: 'Stub',
    path: 'Foundation',
    docComment: docComment,
    docsBuilder: stratumDocs(
      const CatalogDocs(
        figma: null,
        usage: [ShowUsage(code: 'Stub()', build: _stubBuild)],
        dos: [],
        donts: [],
        accessibility: [],
      ),
    ),
    stories: [_StubStory()],
  );
  final route = Uri(
    path: '/',
    queryParameters: {'path': component.docsPath},
  ).toString();
  await tester.pumpWidget(
    WidgetbookApp(
      key: UniqueKey(),
      config: Config(
        components: catalogConfig(
          components: [component],
          themes: {'default': set},
        ).components,
        addons: catalogAddons({'default': set}),
        initialRoute: route,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetDartCodeViewCache);

  for (final (source, expected) in [
    ('[StratumBadge]', '`StratumBadge`'),
    ('[WidgetSize.large]', '`WidgetSize.large`'),
    ('[docs](https://flutter.dev)', '[docs](https://flutter.dev)'),
    ('`[x]`', '`[x]`'),
    (
      'a [StratumBadge] and [link](https://a.b)',
      'a `StratumBadge` and [link](https://a.b)',
    ),
    ('the [label] text', 'the `label` text'),
    ('call [build](https://a.b)', 'call [build](https://a.b)'),
    ('```\n[x]\n```', '```\n[x]\n```'),
    ('`a\n[x]`', '`a\n[x]`'),
    ('`a\n\n[x]`', '`a\n\n`x``'),
  ]) {
    test('markdownFromDartdoc turns "$source" into "$expected"', () {
      expect(markdownFromDartdoc(source), expected);
    });
  }

  testWidgets('markdown renders inline code, bold, italics, lists, and '
      'links', (tester) async {
    await tester.pumpWidget(
      probeApp(
        child: const MarkdownText(
          '`code` **bold** *it*\n\n- one\n- two\n\n[site](https://example.com)',
        ),
      ),
    );

    expect(_hasMarkup(tester), isFalse);
    expect(_plainTexts(tester).where((t) => t.contains('•')), hasLength(2));
    final link = tester.widget<Link>(find.byType(Link));
    expect(link.target, LinkTarget.blank);
    expect(link.uri, Uri.parse('https://example.com'));
    expect(find.text('site'), findsOneWidget);
  });

  for (final href in [
    'javascript:alert(1)',
    'data:text/html,hi',
    'file:///etc/passwd',
    'http://[bad',
  ]) {
    testWidgets('a link to "$href" renders as plain text', (tester) async {
      await tester.pumpWidget(probeApp(child: MarkdownText('[x]($href)')));

      expect(find.byType(Link), findsNothing);
      expect(find.text('x'), findsOneWidget);
    });
  }

  testWidgets('an http link opens as a link', (tester) async {
    await tester.pumpWidget(
      probeApp(child: const MarkdownText('[x](http://example.com)')),
    );

    expect(find.byType(Link), findsOneWidget);
  });

  for (final href in ['http://example.com', 'javascript:alert(1)']) {
    testWidgets('a link to "$href" in a sentence keeps the sentence in one '
        'paragraph', (tester) async {
      await tester.pumpWidget(
        probeApp(child: MarkdownText('Read [the guide]($href) before use.')),
      );

      final paragraph = find.byWidgetPredicate((widget) {
        if (widget is! RichText) return false;
        final text = widget.text.toPlainText();
        return text.contains('Read') && text.contains('before use.');
      });
      expect(paragraph, findsOneWidget);
      expect(
        find.byType(Link),
        href.startsWith('http') ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('a web link in a sentence draws at the text scale once', (
    tester,
  ) async {
    Future<double> linkHeightAt(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: probeApp(
            child: const MarkdownText(
              'Read [the guide](http://example.com) before use.',
            ),
          ),
        ),
      );
      return tester.getRect(find.byType(Link)).height;
    }

    final plain = await linkHeightAt(1);
    final doubled = await linkHeightAt(2);

    expect(doubled, closeTo(plain * 2, plain * 0.25));
  });

  testWidgets('inline code in a sentence draws at the text scale once', (
    tester,
  ) async {
    Future<double> codeHeightAt(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: probeApp(
            child: const MarkdownText('Read `the guide` before use.'),
          ),
        ),
      );
      return tester.getRect(find.text('the guide')).height;
    }

    final plain = await codeHeightAt(1);
    final doubled = await codeHeightAt(2);

    expect(doubled, closeTo(plain * 2, plain * 0.25));
  });

  testWidgets('inline code reads in place within its sentence for a screen '
      'reader', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        probeApp(child: const MarkdownText('Reads `label` aloud')),
      );

      // The paragraph joins its text and the code's label with line breaks.
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label.replaceAll(RegExp(r'\s+'), ' ') == 'Reads label aloud',
        ),
        findsOneWidget,
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('inline code in a heading takes the heading size and weight', (
    tester,
  ) async {
    await tester.pumpWidget(probeApp(child: const MarkdownText('`Foo`')));
    final plain = tester.widget<Text>(find.text('Foo')).style!;
    await tester.pumpWidget(
      probeApp(child: const MarkdownText('# Use `Foo` here')),
    );
    final inHeading = tester.widget<Text>(find.text('Foo')).style!;

    expect(inHeading.fontSize, greaterThan(plain.fontSize!));
    expect(inHeading.fontWeight, FontWeight.bold);
    expect(inHeading.fontFamily, 'monospace');
  });

  testWidgets('a heading of each level reads as a header to a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        probeApp(child: const MarkdownText('# A\n\n## B\n\n### C\n\nbody')),
      );

      for (final heading in ['A', 'B', 'C']) {
        final run = find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == heading,
        );
        expect(
          tester.getSemantics(run),
          matchesSemantics(label: heading, isHeader: true),
          reason: heading,
        );
      }
      expect(
        tester.getSemantics(
          find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText() == 'body',
          ),
        ),
        matchesSemantics(label: 'body'),
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('a heading keeps its inline code, link and emphasis', (
    tester,
  ) async {
    await tester.pumpWidget(
      probeApp(
        child: const MarkdownText(
          '## Use `Foo` and [a site](https://example.com) **now**',
        ),
      ),
    );

    expect(find.text('Foo'), findsOneWidget);
    expect(find.text('a site'), findsOneWidget);
    expect(tester.widget<Link>(find.byType(Link)).uri?.host, 'example.com');
    expect(_styleOfRun(tester, 'now')!.fontWeight, FontWeight.bold);
  });

  testWidgets('an image shows its alt text and fetches nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      probeApp(
        child: const MarkdownText('![a chart](https://example.com/a.png)'),
      ),
    );

    expect(find.byType(Image), findsNothing);
    expect(find.text('a chart'), findsOneWidget);
  });

  testWidgets('a description with a dartdoc reference shows it as inline '
      'code', (tester) async {
    await _openDescription(tester, 'Wraps a [StratumBadge] for a count.');

    expect(
      _plainTexts(tester).any((t) => t.contains('[StratumBadge]')),
      isFalse,
    );
    final code = tester.widget<Text>(find.text('StratumBadge'));
    expect(code.style?.fontFamily, 'monospace');
    final boxes = tester
        .widgetList<DecoratedBox>(
          find.ancestor(
            of: find.text('StratumBadge'),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where((box) => _radiusOf(box) == 4);
    expect(boxes, hasLength(1));
  });

  testWidgets('a component with no dartdoc shows the fallback line', (
    tester,
  ) async {
    await _openDescription(tester, null);

    expect(tester.takeException(), isNull);
    expect(find.text('No documentation available.'), findsOneWidget);
  });

  testWidgets("Do, Don't, and accessibility notes render markdown", (
    tester,
  ) async {
    await tester.pumpWidget(
      probeApp(
        child: ColumnLayout(
          children: [
            const DoDontDocBlock(
              dos: ['Use **bold**'],
              donts: ['Skip `label`'],
            ),
            const AccessibilityNotesDocBlock(['Reads `label` aloud']),
          ],
        ),
      ),
    );

    expect(_hasMarkup(tester), isFalse);
    expect(_plainTexts(tester), contains('Use bold'));
    expect(_plainTexts(tester), contains('Reads ￼ aloud'));
    expect(find.text('label'), findsNWidgets(2));
  });

  for (final brightness in Brightness.values) {
    final scheme = _paneScheme(brightness);

    testWidgets("inline code takes the pane's code surface with rounded "
        'corners under a ${brightness.name} pane', (tester) async {
      await _pumpUnderPane(tester, brightness, 'a `b` c');

      final boxes = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .where((box) => _radiusOf(box) == 4)
          .toList();
      expect(boxes, hasLength(1));
      expect(
        (boxes.single.decoration as BoxDecoration).color,
        scheme.surfaceContainerHighest,
      );
      expect(
        _plainTexts(tester).where((t) => t.contains('a') && t.contains('c')),
        hasLength(1),
      );
      final code = tester.widget<Text>(find.text('b'));
      expect(code.style?.fontFamily, 'monospace');
      expect(code.style?.color, scheme.onSurface);
    });

    testWidgets('links take the pane accent, underlined under a '
        '${brightness.name} pane', (tester) async {
      await _pumpUnderPane(tester, brightness, '[site](https://example.com)');

      final style = tester.widget<Text>(find.text('site')).style;
      expect(style?.color, scheme.primary);
      expect(style?.decoration, TextDecoration.underline);
      expect(tester.widget<Link>(find.byType(Link)).target, LinkTarget.blank);
    });

    testWidgets('headings, tables, and quotes render styled under a '
        '${brightness.name} pane', (tester) async {
      await _pumpUnderPane(
        tester,
        brightness,
        '# A\n\n## B\n\n### C\n\n| x | y |\n|---|---|\n| 1 | 2 |\n\n> q',
      );

      final sizes = [
        for (final heading in ['A', 'B', 'C'])
          _styleOfRun(tester, heading)!.fontSize!,
      ];
      expect(sizes[0], greaterThan(sizes[1]));
      expect(sizes[1], greaterThan(sizes[2]));
      for (final heading in ['A', 'B', 'C']) {
        expect(_styleOfRun(tester, heading)!.fontWeight, FontWeight.bold);
      }
      expect(tester.widget<Table>(find.byType(Table)).border, isNotNull);
      expect(_plainTexts(tester).any((t) => t.contains('>')), isFalse);
      final quote = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .where(
            (box) =>
                box.decoration is BoxDecoration &&
                (box.decoration as BoxDecoration).color ==
                    scheme.surfaceContainerHighest &&
                (box.decoration as BoxDecoration).border != null,
          );
      expect(quote, hasLength(1));
    });

    testWidgets('fenced code is highlighted under a ${brightness.name} '
        'pane', (tester) async {
      highlighterThemeLoader = (_) => Future<HighlighterTheme>.error('off');
      await _pumpUnderPane(tester, brightness, '```dart\nconst a = 1;\n```');

      expect(find.byType(DartCodeView), findsOneWidget);
      expect(
        tester.widget<DartCodeView>(find.byType(DartCodeView)).code,
        'const a = 1;',
      );
    });
  }

  testWidgets('the usage code stays copyable code', (tester) async {
    const code = 'Stub(label: `x`)';
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      probeApp(
        child: UsageDocBlock(
          const CatalogDocs(
            figma: null,
            usage: [ShowUsage(code: code, build: _stubBuild)],
            dos: [],
            donts: [],
            accessibility: [],
          ),
        ),
      ),
    );

    expect(tester.widget<DartCodeView>(find.byType(DartCodeView)).code, code);
    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(copied, [code]);
  });
}
