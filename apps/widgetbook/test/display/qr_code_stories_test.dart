import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/qr_code.stories.dart' as stories;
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

final _page = stories.StratumQrCodeComponent;
final _catalog = [_page];

/// A window tall enough that the docs page builds every section.
const _tallWindow = Size(1200, 6000);

Future<void> _openGallery(WidgetTester tester) => openScenario<StratumQrCode>(
  tester,
  '${_page.fullPath}/${StoryNames.example}',
  figmaExamplesScenarioName,
  catalog: _catalog,
);

List<bool> _expired(WidgetTester tester) => [
  for (final code in tester.widgetList<StratumQrCode>(
    find.byType(StratumQrCode),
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
        find.text('QR code'),
        find.text('Open in Figma'),
        find.textContaining(
          'Draws the data a backend sends as a QR code',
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
        find.descendant(of: preview, matching: find.byType(StratumQrCode)),
        findsOneWidget,
        reason: 'example ${i + 1} draws its code',
      );
      expect(
        find.descendant(of: preview, matching: find.text("Can't show code")),
        findsNothing,
        reason: 'example ${i + 1} holds data the code fits',
      );
      expect(
        find.descendant(of: preview, matching: find.text('Code expired')),
        i == usage.length - 1 ? findsOneWidget : findsNothing,
        reason: 'only the last example shows the expired look: ${i + 1}',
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

  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      ['Open a page on a phone', 'Pay at a shop', 'A pass that ran out'],
    );
  });

  testWidgets('every example holds data its code can draw', (tester) async {
    await _openGallery(tester);

    expect(find.byType(StratumQrCode), findsNWidgets(3));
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

  testWidgets('Refresh works from the keyboard', (tester) async {
    await _openGallery(tester);

    await tester.ensureVisible(find.text('Refresh'));
    Focus.of(tester.element(find.text('Refresh'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleCatalog(tester);

    expect(_expired(tester), [false, false, false]);
  });

  testWidgets('each code holds its own data and logo', (tester) async {
    await _openGallery(tester);

    expect(
      [
        for (final code in tester.widgetList<StratumQrCode>(
          find.byType(StratumQrCode),
        ))
          (code.data, code.logo),
      ],
      const [
        ('https://example.com/tickets/TH-2026-0417', null),
        (
          'https://example.com/pay/INV-2041',
          AssetImage('assets/sample_shop_mark.png'),
        ),
        ('https://example.com/pass/DP-88213', null),
      ],
    );
  });

  testWidgets('each Variants cell names its Figma variant and draws it', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, _page);

    expect(cells.map((cell) => cell.caption), [
      '🚦 state=CODE, 🔘 logo=False · 40002391:349501',
      '🚦 state=LOADING, 🔘 logo=False · 40002391:349505',
      '🚦 state=EXPIRED, 🔘 logo=False · 40002391:349514',
      '🚦 state=ERROR, 🔘 logo=False · 40002391:349508',
      '🚦 state=CODE, 🔘 logo=False · 40002391:349501',
      '🚦 state=CODE, 🔘 logo=True · 40002391:349568',
      '🚦 state=CODE, 🔘 logo=False · 40002391:349501',
    ]);

    for (final cell in cells) {
      final code = inCell(cell, find.byType(StratumQrCode));
      expect(tester.getSize(code), const Size(200, 200), reason: cell.caption);
      final drawn = tester.widget<StratumQrCode>(code);
      final state = variantValues(cell)['state'];
      expect(drawn.loading, state == 'LOADING', reason: cell.caption);
      expect(drawn.expired, state == 'EXPIRED', reason: cell.caption);
      expect(
        drawn.logo != null,
        cell.caption.contains('logo=True'),
        reason: cell.caption,
      );
      if (cell.caption.contains('EXPIRED')) {
        expect(inCell(cell, find.text('Code expired')), findsOneWidget);
        expect(inCell(cell, find.text('Refresh')), findsOneWidget);
      }
      expect(
        inCell(cell, find.text("Can't show code")),
        cell.caption.contains('ERROR') ? findsOneWidget : findsNothing,
        reason: cell.caption,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });
}
