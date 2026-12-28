import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/recipes.dart';
import 'package:stratum_ui_widgetbook/foundation/layout_primitives/row_layout.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

const _toolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': 'th'},
  'text-scale': {'factor': '2.00'},
};

void main() {
  _fits<ListItemRecipe>('list item');
  _fits<ToolbarRecipe>('toolbar');
}

/// Opens the recipe alone, wherever the RowLayout page lists it.
void _fits<T extends Widget>(String recipe) {
  testWidgets('the $recipe recipe fits at 390 px and text scale 2.0', (
    tester,
  ) async {
    await openScenario<T>(
      tester,
      '${RowLayoutComponent.fullPath}/${StoryNames.example}',
      'Recipe - $recipe',
      toolbar: _toolbar,
      catalog: [RowLayoutComponent],
    );

    expect(tester.takeException(), isNull);
  });
}
