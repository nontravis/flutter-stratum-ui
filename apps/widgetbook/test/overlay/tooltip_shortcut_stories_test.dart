import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/rich_tooltip.stories.dart';
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip.stories.dart';
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip_container.stories.dart';

import '../support/open_catalog_path.dart';
import '../support/press_shortcut.dart';

void main() {
  for (final (page, shortcut, key, report) in [
    (
      StratumSimpleTooltipComponent,
      'Primary B',
      LogicalKeyboardKey.keyB,
      'bold shortcut called',
    ),
    (
      StratumSimpleTooltipContainerComponent,
      'Primary B',
      LogicalKeyboardKey.keyB,
      'bold shortcut called',
    ),
    (
      StratumRichTooltipComponent,
      'Primary K',
      LogicalKeyboardKey.keyK,
      'share shortcut called',
    ),
  ]) {
    testWidgets('the ${page.name} Playground reports the keys its bubble '
        'shows, each time once', (tester) async {
      await openCatalogPath(
        tester,
        '${page.fullPath}/${StoryNames.playground}',
        knobs: {'shortcut': shortcut},
        catalog: [page],
      );
      expect(find.text(report), findsNothing);

      await pressShortcut(tester, key);
      expect(find.text(report), findsOneWidget);
      await pressShortcut(tester, key);
      expect(find.text(report), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (locale, restored) in [
    ('en', 'Restored "Budget plan"'),
    ('th', 'กู้คืน "แผนงบประมาณ" แล้ว'),
  ]) {
    testWidgets('the undo Example says what its keys brought back: $locale', (
      tester,
    ) async {
      await openCatalogPath(
        tester,
        '${StratumSimpleTooltipComponent.fullPath}/${StoryNames.example}/'
        '$figmaExamplesScenarioName',
        toolbar: {
          'locale': {'name': locale},
        },
        catalog: [StratumSimpleTooltipComponent],
      );
      expect(find.text(restored), findsNothing);

      await pressShortcut(tester, LogicalKeyboardKey.keyZ);

      expect(find.text(restored), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the quick search Example opens a search field, ready to type '
      'in, each time its keys are pressed', (tester) async {
    await openCatalogPath(
      tester,
      '${StratumRichTooltipComponent.fullPath}/${StoryNames.example}/'
      '$figmaExamplesScenarioName',
      catalog: [StratumRichTooltipComponent],
    );
    final field = find.byType(StratumTextInput);
    expect(field, findsNothing);

    await pressShortcut(tester, LogicalKeyboardKey.keyS);
    expect(field, findsOneWidget);
    expect(tester.testTextInput.hasAnyClients, isTrue);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(tester.testTextInput.hasAnyClients, isFalse);
    await pressShortcut(tester, LogicalKeyboardKey.keyS);
    expect(tester.testTextInput.hasAnyClients, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the usage code names what the shortcut does, and the live '
      'sample says it ran', (tester) async {
    await openCatalogPath(
      tester,
      '${StratumSimpleTooltipComponent.fullPath}/Docs',
      catalog: [StratumSimpleTooltipComponent],
    );

    final usage = tester.widget<UsageBox>(find.byType(UsageBox)).usage;
    expect(usage.code, contains('onInvoked: deleteSelection'));
    expect(find.text('deleteSelection called'), findsNothing);

    await pressShortcut(tester, LogicalKeyboardKey.keyD);

    expect(find.text('deleteSelection called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
