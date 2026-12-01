import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/accessibility_notes_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/description_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/do_dont_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/figma_link_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/docs/section_heading.dart';
import 'package:stratum_ui_widgetbook/kit/docs/stratum_docs.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../../support/catalog_theme.dart';
import '../../support/sections/display_pages.dart';
import '../../support/sections/feedback_pages.dart';

Widget _stubBuild(BuildContext context) => const SizedBox.shrink();

const _docs = CatalogDocs(
  figma: null,
  usage: [ShowUsage(code: 'Stub()', build: _stubBuild)],
  dos: ['Keep it short'],
  donts: ['Nest it'],
  accessibility: ['Reads as a button'],
);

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

void main() {
  test('the docs open in the standard block order', () {
    final blocks = stratumDocs(_docs, args: [StringArg('x', name: 'label')])(
      [],
    );

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DescriptionDocBlock,
      UsageDocBlock,
      DoDontDocBlock,
      AccessibilityNotesDocBlock,
      PropsDocBlock,
    ]);
  });

  test('the page args reach the args block', () {
    final args = <Arg<dynamic>>[StringArg('hello', name: 'label')];

    final blocks = stratumDocs(_docs, args: args)([]);

    expect(blocks.last, isA<PropsDocBlock>());
    expect((blocks.last as PropsDocBlock).args, args);
  });

  test('a section with nothing to show is left out of the blocks', () {
    const bare = CatalogDocs(
      figma: null,
      usage: [],
      dos: [],
      donts: [],
      accessibility: [],
    );

    final blocks = stratumDocs(bare)([]);

    expect(blocks.map((b) => b.runtimeType), [
      ComponentNameDocBlock,
      FigmaLinkDocBlock,
      DescriptionDocBlock,
    ]);
  });

  testWidgets("a page with no Do and Don't keeps every heading equally far "
      'from the section above', (tester) async {
    const noDos = CatalogDocs(
      figma: null,
      usage: [ShowUsage(code: 'Stub()', build: _stubBuild)],
      dos: [],
      donts: [],
      accessibility: ['Reads as a button'],
    );
    await _openDocs(tester, noDos, 'en');

    _expectEqualSectionSpacing(tester);
  });

  for (final name in ['Icons', 'Country flags', 'Payment', 'Toast']) {
    testWidgets('the $name page keeps every heading equally far from the '
        'section above', (tester) async {
      await _openComponent(
        tester,
        [
          ...displayPages,
          ...feedbackPages,
        ].firstWhere((component) => component.name == name),
      );

      _expectEqualSectionSpacing(tester);
    });
  }

  testWidgets('a stub page shows "No Figma design" in the '
      'toolbar language', (tester) async {
    await _openDocs(tester, _docs, 'th');

    expect(find.text('ไม่มีแบบใน Figma'), findsOneWidget);
    expect(find.text('No Figma design'), findsNothing);
  });

  testWidgets('the page shows the name, the Figma link, and the '
      'doc-comment fallback', (tester) async {
    final withFigma = CatalogDocs(
      figma: Uri.parse('https://www.figma.com/design/key/file'),
      usage: _docs.usage,
      dos: _docs.dos,
      donts: _docs.donts,
      accessibility: _docs.accessibility,
    );

    await _openDocs(tester, withFigma, 'en');

    expect(find.text('Stub'), findsWidgets);
    expect(find.text('Open in Figma'), findsOneWidget);
    expect(find.text('No documentation available.'), findsOneWidget);

    await _openDocs(tester, withFigma, 'th');

    expect(find.text('เปิดใน Figma'), findsOneWidget);
  });
}

/// Asserts that no block of the open docs page is empty and that the gap
/// from each block to the next is the same, so every heading sits equally
/// far below the content above it.
void _expectEqualSectionSpacing(WidgetTester tester) {
  final column = tester.renderObject<RenderFlex>(
    find
        .descendant(
          of: find.byType(ComposerDocBlock),
          matching: find.byType(Column),
        )
        .first,
  );
  final blocks = column.getChildrenAsList();
  final headings = tester.widgetList(find.byType(SectionHeading)).length;

  expect(headings, greaterThan(0));
  for (final block in blocks) {
    expect(block.size.height, greaterThan(0));
  }
  final gaps = [
    for (var i = 1; i < blocks.length; i++)
      (blocks[i].parentData! as FlexParentData).offset.dy -
          ((blocks[i - 1].parentData! as FlexParentData).offset.dy +
              blocks[i - 1].size.height),
  ];
  expect(gaps.toSet(), hasLength(1));
}

/// Opens the docs node of a stub page built from [docs] with the toolbar
/// set to [language], and asserts the node is open.
Future<void> _openDocs(
  WidgetTester tester,
  CatalogDocs docs,
  String language,
) async {
  final component = Component(
    name: 'Stub',
    path: 'Foundation',
    docsBuilder: stratumDocs(docs),
    stories: [_StubStory()],
  );
  await _openComponent(tester, component, language: language);
  expect(find.byType(UsageDocBlock), findsOneWidget);
}

/// Opens the docs node of [component] with the toolbar set to [language].
Future<void> _openComponent(
  WidgetTester tester,
  Component component, {
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final set = await loadDefaultThemeSet();
  final route = Uri(
    path: '/',
    queryParameters: {
      'path': component.docsPath,
      'locale': QueryGroup({'name': language}).toParam(),
    },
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
