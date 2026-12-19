import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import 'render_cases.dart';
import 'render_harness.dart';

const _toolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': 'th'},
  'text-scale': {'factor': '2.00'},
};

void main() {
  final cases = renderCases(renderedSections['foundation']!);

  for (final recipe in ['list item', 'toolbar']) {
    testWidgets('the $recipe recipe fits at 390 px and text scale 2.0', (
      tester,
    ) async {
      final c = cases.firstWhere(
        (c) =>
            c.kind == RenderKind.scenario &&
            c.label ==
                '${CatalogFolder.layoutPrimitives}/RowLayout/Example/'
                    'Recipe - $recipe',
      );

      await expectOpens(tester, c, toolbar: _toolbar);
    });
  }
}
