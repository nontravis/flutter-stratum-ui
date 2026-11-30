import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/markdown_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/stratum_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:url_launcher/link.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../support/catalog_theme.dart';
import '../../support/knob_probe.dart';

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
        usage: 'Stub()',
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
    final style = _styleOfRun(tester, 'StratumBadge');
    expect(style?.fontFamily, 'monospace');
    expect(style?.backgroundColor, isNotNull);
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
            UsageDocBlock(
              const CatalogDocs(
                figma: null,
                usage: 'Stub()',
                dos: ['Use **bold**'],
                donts: ['Skip `label`'],
                accessibility: [],
              ),
            ),
            const AccessibilityNotesDocBlock(['Reads `label` aloud']),
          ],
        ),
      ),
    );

    expect(_hasMarkup(tester), isFalse);
    expect(_plainTexts(tester), contains('Use bold'));
    expect(_plainTexts(tester), contains('Reads label aloud'));
  });

  testWidgets('the usage code stays copyable code', (tester) async {
    await tester.pumpWidget(
      probeApp(
        child: UsageDocBlock(
          const CatalogDocs(
            figma: null,
            usage: 'Stub(label: `x`)',
            dos: [],
            donts: [],
            accessibility: [],
          ),
        ),
      ),
    );

    final code = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(code.data, 'Stub(label: `x`)');
    expect(code.style?.fontFamily, 'monospace');
  });
}
