import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/form/icon_dropdown.stories.dart';
import 'package:stratum_ui_widgetbook/form/icon_dropdown_knobs.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/open_story.dart';

final _playground = '${CatalogFolder.dropdown}/Icon dropdown/Playground';

final _trigger = find.byType(StratumIconDropdown<String>);

void main() {
  testWidgets('every custom width preset fits the widest trigger content the '
      'Playground shows, at every size', (tester) async {
    await openStory<StratumIconDropdown<String>>(
      tester,
      _playground,
      knobs: {'badgeCount': '24', 'shortcut': 'Control K'},
      catalog: [StratumIconDropdownComponent],
    );
    final widths = <double>[
      for (final preset in iconDropdownCustomWidthPresets)
        ?preset.build(tester.element(_trigger)),
    ];
    var widest = 0.0;
    for (final size in WidgetSize.values) {
      await pickKnob(tester, 'size', size.name);
      widest = math.max(widest, tester.getSize(_trigger).width);
    }
    expect(widths, isNotEmpty);
    for (final width in widths) {
      expect(width, greaterThanOrEqualTo(widest));
    }

    for (final size in WidgetSize.values) {
      await pickKnob(tester, 'size', size.name);
      for (final preset in iconDropdownCustomWidthPresets) {
        await pickKnob(tester, 'customWidth', preset.name);
        final label = '${size.name} ${preset.name}';
        expect(tester.takeException(), isNull, reason: label);
        final width = preset.build(tester.element(_trigger));
        if (width == null) continue;
        expect(tester.getSize(_trigger).width, width, reason: label);
      }
    }
  });
}
