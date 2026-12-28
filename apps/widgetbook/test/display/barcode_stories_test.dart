import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/barcode.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' show ComposerDocBlock, QueryGroup;

import '../support/open_catalog_path.dart';
import '../support/open_story.dart';
import '../support/variant_cells.dart';

final _page = stories.StratumBarcodeComponent;
final _catalog = [_page];

/// A window tall enough that the docs page builds every section.
const _tallWindow = Size(1200, 6000);

Future<void> _openGallery(WidgetTester tester) => openScenario<StratumBarcode>(
  tester,
  '${_page.fullPath}/${StoryNames.example}',
  figmaExamplesScenarioName,
  catalog: _catalog,
);

List<bool> _expired(WidgetTester tester) => [
  for (final code in tester.widgetList<StratumBarcode>(
    find.byType(StratumBarcode),
  ))
    code.expired,
];

void main() {
  testWidgets('the page opens on its docs in order, with its Figma link', (
    tester,
  ) async {
    await openCatalogPath(
      tester,
      _page.docsPath,
      catalog: _catalog,
      windowSize: _tallWindow,
    );

    expect(find.text('Open in Figma'), findsOneWidget);
    expect(find.text('No Figma design'), findsNothing);
    Finder inDocs(Finder matching) => find
        .descendant(of: find.byType(ComposerDocBlock), matching: matching)
        .first;
    final tops = [
      for (final match in [
        find.text('Barcode'),
        find.text('Open in Figma'),
        find.textContaining(
          'Draws the data a backend sends as a barcode',
          findRichText: true,
        ),
        find.text('Usage'),
        find.text("Do and Don't"),
        find.text('Accessibility'),
        find.text('Props'),
      ])
        tester.getTopLeft(inDocs(match)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(tops.toSet(), hasLength(tops.length));
  });

  testWidgets('each usage example previews above its code', (tester) async {
    await openCatalogPath(
      tester,
      _page.docsPath,
      catalog: _catalog,
      windowSize: _tallWindow,
    );

    final usage =
        (_page.docsBuilder!([]).whereType<UsageDocBlock>().single).docs.usage;
    expect(usage.length, greaterThanOrEqualTo(3));
    expect(usage, everyElement(isA<ShowUsage>()));
    expect(find.byType(UsageBox), findsNWidgets(usage.length));
    for (var i = 0; i < usage.length; i++) {
      final preview = find.byType(UsagePreview).at(i);
      expect(
        find.descendant(of: preview, matching: find.byType(StratumBarcode)),
        findsOneWidget,
        reason: 'example ${i + 1} draws its code',
      );
      expect(
        find.descendant(of: preview, matching: find.text("Can't show code")),
        i == usage.length - 1 ? findsOneWidget : findsNothing,
        reason: 'only the last example shows the error look: ${i + 1}',
      );
      expect(
        tester.getBottomLeft(preview).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byType(DartCodeView).at(i)).dy,
        ),
        reason: 'example ${i + 1}',
      );
    }
  });

  test('the stories come in the set order', () {
    expect(
      [for (final story in _page.stories) story.name],
      [
        StoryNames.playground,
        StoryNames.variants,
        StoryNames.accessibility,
        StoryNames.example,
      ],
    );
    expect(storySetProblems(_page), isEmpty);
    expect(_page.path, CatalogFolder.qrCodeAndBarcode);
  });

  testWidgets('the Variants story draws every symbology as bars and only its '
      'error cell shows the error look', (tester) async {
    await openStory<StratumBarcode>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    for (final type in StratumBarcodeType.values) {
      expect(
        find.byWidgetPredicate(
          (widget) => widget is StratumBarcode && widget.type == type,
        ),
        findsWidgets,
        reason: type.name,
      );
    }
    expect(find.text("Can't show code"), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      [
        'A product at the till',
        "A parcel's tracking number",
        'A coupon that ran out',
      ],
    );
  });

  testWidgets('every example holds data its code can draw', (tester) async {
    await _openGallery(tester);

    expect(find.byType(StratumBarcode), findsNWidgets(3));
    expect(find.text("Can't show code"), findsNothing);
  });

  testWidgets('Refresh brings the expired code back', (tester) async {
    await _openGallery(tester);
    expect(_expired(tester), [false, false, true]);

    await tester.ensureVisible(find.text('Refresh'));
    await tester.tap(find.text('Refresh'));
    await settleCatalog(tester);
    expect(_expired(tester), [false, false, false]);

    catalogState(tester)
        .updateQueryGroup('locale', const QueryGroup({'name': 'th'}));
    await settleCatalog(tester);
    expect(
      Localizations.localeOf(tester.element(find.byType(ExampleGallery))),
      const Locale('th'),
    );
    expect(_expired(tester), [false, false, false]);
  });

  testWidgets('each barcode holds its own data and symbology', (tester) async {
    await _openGallery(tester);

    expect(
      [
        for (final code in tester.widgetList<StratumBarcode>(
          find.byType(StratumBarcode),
        ))
          (code.data, code.type),
      ],
      [
        ('5901234123457', StratumBarcodeType.ean13),
        ('TH2712345678', StratumBarcodeType.code128),
        ('SAVE-2026-0417', StratumBarcodeType.code128),
      ],
    );
  });

  testWidgets('each Variants cell names its Figma variant and draws it', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells.map((cell) => cell.caption), [
      '🔖 type=CODE_128, 🚦 state=CODE · 40002391:349640',
      '🔖 type=EAN_13, 🚦 state=CODE · 40002391:349719',
      '🔖 type=EAN_8, 🚦 state=CODE · 40002391:349798',
      '🔖 type=UPC_A, 🚦 state=CODE · 40002391:349877',
      '🔖 type=UPC_E, 🚦 state=CODE · 40002391:349956',
      '🔖 type=CODE_39, 🚦 state=CODE · 40002391:350035',
      '🔖 type=CODE_93, 🚦 state=CODE · 40002391:350114',
      '🔖 type=ITF, 🚦 state=CODE · 40002391:350193',
      '🔖 type=ITF_14, 🚦 state=CODE · 40002391:350272',
      '🔖 type=CODABAR, 🚦 state=CODE · 40002391:350351',
      '🔖 type=CODE_128, 🚦 state=CODE · 40002391:349640',
      '🔖 type=CODE_128, 🚦 state=LOADING · 40002391:349646',
      '🔖 type=CODE_128, 🚦 state=EXPIRED · 40002391:349663',
      '🔖 type=CODE_128, 🚦 state=ERROR · 40002391:349653',
      '🔖 type=CODE_128, 🚦 state=CODE · 40002391:349640',
      '🔖 type=CODE_128, 🚦 state=CODE · 40002391:349640',
    ]);

    final samples = [
      'STRATUM-2026',
      '5901234123457',
      '96385074',
      '036000291452',
      '01234565',
      'STRATUM 39',
      'STRATUM93',
      '12345678',
      '15400141288763',
      '40156',
    ];
    for (final (index, cell) in cells.indexed) {
      final code = inCell(cell, find.byType(StratumBarcode));
      final drawn = tester.widget<StratumBarcode>(code);
      final state = variantValues(cell)['state'];
      expect(drawn.loading, state == 'LOADING', reason: cell.caption);
      expect(drawn.expired, state == 'EXPIRED', reason: cell.caption);
      expect(drawn.data == null, state == 'LOADING' || state == 'ERROR');
      expect(tester.getSize(code).width, 320, reason: cell.caption);
      if (index < samples.length) {
        expect(
          tester.widget<StratumBarcode>(code).data,
          samples[index],
          reason: cell.caption,
        );
        expect(tester.getSize(code).height, 120, reason: cell.caption);
        expect(inCell(cell, find.text("Can't show code")), findsNothing);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });
}
