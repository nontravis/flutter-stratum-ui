import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/file.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumFileComponent;
final _catalog = [_page];

void main() {
  test('the File page sits in the File folder of Display', () {
    expect(_page.path, CatalogFolder.file);
  });

  test('the File Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the File Example story holds three scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every File Example scenario draws a file', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumFile>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(find.byType(StratumFile), findsWidgets, reason: scenario.name);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each File Accessibility scenario draws a file', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumFile>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the Variants story draws every format and kind in the three styles, each '
    'with a details line',
    (tester) async {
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

      // 27 formats and 8 kinds in the three styles, then 8 small kinds.
      expect(find.byType(StratumFile), findsNWidgets(27 * 3 + 8 * 3 + 8));
      for (final style in StratumFileStyle.values) {
        expect(
          find.byWidgetPredicate(
            (widget) => widget is StratumFile && widget.style == style,
          ),
          findsNWidgets(
            style == StratumFileStyle.outline ? 27 + 8 + 8 : 27 + 8,
          ),
          reason: '$style',
        );
      }
      expect(find.text('165.7 KB'), findsNWidgets(27 * 3 + 8 * 3 + 8));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the Playground passes its name knob to the file', (
    tester,
  ) async {
    await openStory<StratumFile>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'name': 'Upper case extension'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumFile>(find.byType(StratumFile)).name,
      'PHOTO.JPG',
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its kind knob to the file', (
    tester,
  ) async {
    await openStory<StratumFile>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'kind': 'music'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumFile>(find.byType(StratumFile)).kind,
      StratumFileKind.music,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its style knob to the file', (
    tester,
  ) async {
    await openStory<StratumFile>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'style': 'accent'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumFile>(find.byType(StratumFile)).style,
      StratumFileStyle.accent,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its details knob to the file', (
    tester,
  ) async {
    await openStory<StratumFile>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'details': 'Size and date'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumFile>(find.byType(StratumFile)).details,
      '2.4 MB · 3 May',
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tapping the Playground row shows the onPressed callback '
      'report', (tester) async {
    await openStory<StratumFile>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    await tester.tap(find.byType(StratumFile));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
