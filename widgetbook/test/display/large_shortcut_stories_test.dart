import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/display/large_shortcut.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = components.singleWhere(
  (component) => component.name == 'Large shortcut',
);

void main() {
  test('the Large shortcut page sits under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  testWidgets('each Large shortcut Accessibility scenario draws its widget', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumLargeShortcut>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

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

    final shortcuts = tester.widgetList<StratumLargeShortcut>(
      find.byType(StratumLargeShortcut),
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
    await openStory<StratumLargeShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'keys': 'Command Shift P'},
    );

    expect(find.text('command'), findsOneWidget);
    expect(find.text('shift'), findsOneWidget);
    expect(find.text('P'), findsOneWidget);
    expect(find.text('K'), findsNothing);
  });
}
