import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

import '../catalog_pages.dart';
import '../open_story.dart';

/// The Variants story of one component page.
class VariantsCase {
  VariantsCase(this.page);

  final Component page;

  String get description => '${page.fullPath} Variants draws one VariantsGrid';
}

/// The Variants story of each page of [pages] that draws one in a test.
List<VariantsCase> variantsCases(List<Component> pages) => [
  for (final page in pages)
    if (!isFoundation(page) &&
        !isTileGridPage(page) &&
        !needsBrowser(page.fullPath) &&
        page.stories.any((story) => story.name == StoryNames.variants))
      VariantsCase(page),
];

/// Registers one test per Variants story of [pages] that opens it on the
/// mobile window and expects one `VariantsGrid` and no error.
void variantsGridMatrix(List<Component> pages) {
  for (final variants in variantsCases(pages)) {
    final page = variants.page;
    testWidgets(variants.description, (tester) async {
      await openStory<VariantsGrid>(
        tester,
        '${page.fullPath}/${StoryNames.variants}',
        catalog: [page],
        toolbar: const {
          'viewport': {'name': 'mobile'},
        },
      );

      expect(find.byType(VariantsGrid), findsOneWidget);
      final error = tester.takeException();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(noticeCloseTime);

      expect(error, isNull);
    });
  }
}
