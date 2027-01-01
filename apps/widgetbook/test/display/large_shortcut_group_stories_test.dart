import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/large_shortcut_group.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/window_size_addon.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = StratumLargeShortcutGroupComponent;
final _catalog = [_page];

Future<void> _openGallery(WidgetTester tester) =>
    openScenario<StratumLargeShortcutGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: _catalog,
    );
void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      ['Copy', 'Paste without the style'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each large group draws its keys and its caps', (tester) async {
    await _openGallery(tester);

    final groups = tester
        .widgetList<StratumLargeShortcutGroup>(
          find.byType(StratumLargeShortcutGroup),
        )
        .toList();
    expect(groups.map((g) => g.keys), [
      const [StratumKey.command(), StratumKey.character('C')],
      const [
        StratumKey.shift(),
        StratumKey.command(),
        StratumKey.character('V'),
      ],
    ]);
    expect(groups.map((g) => g.showBackground), [false, true]);
    expect(groups.map((g) => g.darkKeys), [false, true]);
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

  testWidgets("a screen reader reads each shortcut's name", (tester) async {
    await _openGallery(tester);

    // One node is the caption, the other the name of the keys.
    for (final name in ['Copy', 'Paste without the style']) {
      expect(find.bySemanticsLabel(name), findsNWidgets(2), reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
