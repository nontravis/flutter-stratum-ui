import 'package:flutter_stratum_ui/src/components/common/model/qr_code_and_barcode/stratum_barcode_type.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/barcode.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/dart_code_view.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' show ComposerDocBlock;

import '../support/open_catalog_path.dart';
import '../support/open_story.dart';

final _page = stories.StratumBarcodeComponent;
final _catalog = [_page];

/// A window tall enough that the docs page builds every section.
const _tallWindow = Size(1200, 6000);

void main() {
  testWidgets('the page opens on its docs in order, with the no-Figma line in '
      'place of a Figma link', (tester) async {
    await openCatalogPath(
      tester,
      _page.docsPath,
      catalog: _catalog,
      windowSize: _tallWindow,
    );

    expect(find.text('No Figma design'), findsOneWidget);
    expect(find.text('Open in Figma'), findsNothing);
    Finder inDocs(Finder matching) => find
        .descendant(of: find.byType(ComposerDocBlock), matching: matching)
        .first;
    final tops = [
      for (final match in [
        find.text('Barcode'),
        find.text('No Figma design'),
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
}
