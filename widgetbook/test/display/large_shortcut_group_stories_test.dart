import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/large_shortcut_group.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:stratum_ui_widgetbook/shell/window_size_addon.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = StratumLargeShortcutGroupComponent;
final _catalog = [_page];

void main() {
  test('the Large shortcut group page sits under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  testWidgets(
    'each Large shortcut group Accessibility scenario draws its widget',
    (tester) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await openAccessibilityScenario<StratumLargeShortcutGroup>(
          tester,
          _page,
          name,
        );
        expect(tester.takeException(), isNull, reason: name);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('the Variants story draws every Figma darkKeys and '
      'showBackground value with every Figma key', (tester) async {
    // A window wide enough for the five Figma caps in the test font.
    tester.view
      ..physicalSize = const Size(1600, 1200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final set = await tester.runAsync(loadDefaultThemeSet);
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: set!,
        themeMode: ThemeMode.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: Builder(
              builder: (context) => $Variants.setup(
                context,
                const SizedBox.shrink(),
                $Variants.args,
              ),
            ),
          ),
        ),
      ),
    );

    final shortcuts = tester.widgetList<StratumLargeShortcutGroup>(
      find.byType(StratumLargeShortcutGroup),
    );
    expect(tester.takeException(), isNull);
    expect(shortcuts, hasLength(2 * 2));
    expect(shortcuts.where((shortcut) => shortcut.darkKeys), hasLength(2));
    expect(
      shortcuts.where((shortcut) => shortcut.showBackground),
      hasLength(2),
    );
    expect(shortcuts.every((shortcut) => shortcut.keys.length == 5), isTrue);
  });

  testWidgets('the Playground keys knob draws the picked key list', (
    tester,
  ) async {
    await openStory<StratumLargeShortcutGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'keys': 'Command Shift P'},
      catalog: _catalog,
    );

    expect(find.text('command'), findsOneWidget);
    expect(find.text('shift'), findsOneWidget);
    expect(find.text('P'), findsOneWidget);
    expect(find.text('K'), findsNothing);
  });

  testWidgets('the Playground hugs the caps instead of filling the stage', (
    tester,
  ) async {
    await openStory<StratumLargeShortcutGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    final stageWidth = catalogWindowSizes[WindowSize.mobile]!.width;
    expect(
      tester.getSize(find.byType(StratumLargeShortcutGroup)).width,
      lessThan(stageWidth),
    );
  });

  testWidgets('the Playground passes its largeShortcutMetrics knob to the '
      'group', (tester) async {
    await openStory<StratumLargeShortcutGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'largeShortcutMetrics': 'Larger character'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumLargeShortcutGroup>(
            find.byType(StratumLargeShortcutGroup),
          )
          .largeShortcutMetrics,
      StratumLargeShortcutMetrics.of(WidgetSize.medium)
          .copyWith(characterSize: 32),
    );
  });
}
