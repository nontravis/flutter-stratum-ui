import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_icon.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/file_icon.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumFileIconComponent;
final _catalog = [_page];

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

void main() {
  test('the File Icon page sits in the File folder of Display', () {
    expect(_page.path, CatalogFolder.file);
  });

  test('the File Icon Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the File Icon Example story holds three scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every File Icon Example scenario draws an icon', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumFileIcon>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(find.byType(StratumFileIcon), findsWidgets, reason: scenario.name);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each File Icon Accessibility scenario draws an icon', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumFileIcon>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws an icon for every format in both '
      'styles', (tester) async {
    final set = await loadDefaultThemeSet();
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: set,
        themeMode: ThemeMode.light,
        child: Localizations(
          locale: const Locale('en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(1200, 4000)),
              child: Builder(
                builder: (context) => stories.$Variants.setup(
                  context,
                  const SizedBox.shrink(),
                  stories.$Variants.args,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(StratumFileIcon), findsNWidgets(27 * 2 + 2));
    expect(find.byType(Icon), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground passes its file knob to the icon', (
    tester,
  ) async {
    await openStory<StratumFileIcon>(
      tester,
      _playground,
      knobs: {'file': 'Bare extension'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumFileIcon>(find.byType(StratumFileIcon)).file,
      'pdf',
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its style knob to the icon', (
    tester,
  ) async {
    await openStory<StratumFileIcon>(
      tester,
      _playground,
      knobs: {'style': 'shaded'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumFileIcon>(find.byType(StratumFileIcon)).style,
      StratumFileStyle.shaded,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its loading knob to the icon', (
    tester,
  ) async {
    await openStory<StratumFileIcon>(
      tester,
      _playground,
      knobs: {'loading': 'true'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumFileIcon>(find.byType(StratumFileIcon)).loading,
      isTrue,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its semanticsLabel knob to the icon', (
    tester,
  ) async {
    await openStory<StratumFileIcon>(
      tester,
      _playground,
      knobs: {'semanticsLabel': 'PDF file'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumFileIcon>(find.byType(StratumFileIcon))
          .semanticsLabel,
      'PDF file',
    );
    await tester.pumpWidget(const SizedBox());
  });
}
