import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'open_story.dart';

/// The Variants cells of [page] that name a Figma node, in page order.
Future<List<VariantCell>> openFigmaCells(
  WidgetTester tester,
  Component page,
) async {
  await openStory<VariantsGrid>(
    tester,
    '${page.fullPath}/${StoryNames.variants}',
    catalog: [page],
  );
  return [
    for (final section
        in tester.widget<VariantsGrid>(find.byType(VariantsGrid)).sections)
      for (final cell in section.cells)
        if (cell.caption.contains(' · ')) cell,
  ];
}

/// The Figma property values the caption of [cell] names, by property.
Map<String, String> variantValues(VariantCell cell) => {
  for (final match in RegExp(
    r'(\w+)=([\w-]+)',
  ).allMatches(cell.caption.split(' · ').first))
    match[1]!: match[2]!,
};

/// [matching] inside the widget of [cell]; cells that draw one variant may
/// share a widget instance, and each draws the same.
Finder inCell(VariantCell cell, Finder matching) => find.descendant(
  of: find.byWidget(cell.child).first,
  matching: matching,
  matchRoot: true,
);
