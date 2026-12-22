import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/reorder_handle/reorder_handle.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/reorder_handle.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumReorderHandleComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Reorder handle',
);

Iterable<StratumReorderHandle> _handles(WidgetTester tester) =>
    tester.widgetList<StratumReorderHandle>(find.byType(StratumReorderHandle));

void main() {
  for (final (knob, value, matches)
      in <(String, String, bool Function(StratumReorderHandle))>[
        ('semanticLabel', 'Custom label', (h) => h.semanticLabel != null),
        ('style', 'outline', (h) => h.style == StratumButtonStyle.outline),
        ('size', 'large', (h) => h.size == WidgetSize.large),
        ('customSize', '64', (h) => h.customSize == 64),
        ('disabled', 'true', (h) => h.disabled),
        ('themeMode', 'dark', (h) => h.themeMode == ThemeMode.dark),
        ('customStyle', 'Larger', (h) => h.customStyle != null),
        ('metrics', 'Larger glyph', (h) => h.metrics != null),
      ]) {
    testWidgets('the Playground $knob knob reaches every handle', (
      tester,
    ) async {
      await openStory<StratumReorderHandle>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: {knob: value},
        catalog: _catalog,
      );

      expect(_handles(tester), isNotEmpty);
      expect(_handles(tester).every(matches), isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the Playground passes its customStyle and metrics presets as '
      'models', (tester) async {
    await openStory<StratumReorderHandle>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'customStyle': 'Larger', 'metrics': 'Larger glyph'},
      catalog: _catalog,
    );

    final handle = _handles(tester).first;
    expect(
      handle.customStyle,
      const StratumIconButtonCustomStyle(side: 64, glyphSide: 32),
    );
    expect(
      handle.metrics,
      StratumIconButtonMetrics.of(WidgetSize.medium)
          .copyWith(glyphSide: 28, padding: 6),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground menu opens on a tap and a pick moves the item', (
    tester,
  ) async {
    await openStory<StratumReorderHandle>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      toolbar: {
        'viewport': {'name': 'desktop'},
      },
      catalog: _catalog,
    );
    final first = find.text('Buy milk');
    final last = find.text('Water the plants');
    expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(last).dy));

    await tester.tap(find.byType(StratumReorderHandle).first);
    await tester.pumpAndSettle();
    expect(find.text('Move to the end'), findsOneWidget);
    expect(find.text('Move to the start'), findsNothing);

    await tester.tap(find.text('Move to the end'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(first).dy,
      greaterThan(tester.getTopLeft(last).dy),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style, enabled and disabled', (
    tester,
  ) async {
    await openStory<StratumReorderHandle>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(
      {for (final handle in _handles(tester)) (handle.style, handle.disabled)},
      {
        for (final style in StratumButtonStyle.values) ...[
          (style, false),
          (style, true),
        ],
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Screen reader scenario opens with a handle in a list', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumReorderHandle>(
      tester,
      _page,
      StoryNames.screenReader,
    );

    expect(_handles(tester), isNotEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  const exampleScenarios = [
    'Productivity - ordering a to-do list',
    'Music - ordering a playlist',
    'Settings - ordering the quick actions',
  ];

  for (final name in exampleScenarios) {
    testWidgets('the Example scenario "$name" places a handle in each row', (
      tester,
    ) async {
      await openScenario<StratumReorderHandle>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(_handles(tester).length, greaterThan(1));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
