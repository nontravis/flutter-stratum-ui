import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut_group/stratum_shortcut_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/shortcut_group.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = StratumShortcutGroupComponent;
final _catalog = [_page];

void main() {
  test('the Shortcut group page sits under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  testWidgets('each Shortcut group Accessibility scenario draws its widget', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumShortcutGroup>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every Figma style, size, and onColor '
      'value with every Figma key', (tester) async {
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

    final groups = tester.widgetList<StratumShortcutGroup>(
      find.byType(StratumShortcutGroup),
    );
    expect(tester.takeException(), isNull);
    expect(groups, hasLength(2 * 3 * 2));
    expect(groups.where((group) => group.onColor), hasLength(2 * 3));
    expect(groups.every((group) => group.keys.length == 5), isTrue);
  });

  testWidgets('the Playground keys knob draws the picked key list', (
    tester,
  ) async {
    await openStory<StratumShortcutGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'keys': 'Command S'},
      catalog: _catalog,
    );

    expect(find.text('⌘'), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
    expect(find.text('⇧'), findsNothing);
  });

  testWidgets('the Playground passes its metrics and shortcutMetrics knobs '
      'to the group', (tester) async {
    await openStory<StratumShortcutGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'metrics': 'Wide gap', 'shortcutMetrics': 'Larger glyph'},
      catalog: _catalog,
    );

    final group = tester.widget<StratumShortcutGroup>(
      find.byType(StratumShortcutGroup),
    );
    expect(
      group.metrics,
      StratumShortcutGroupMetrics.of(WidgetSize.medium).copyWith(gap: 12),
    );
    expect(
      group.shortcutMetrics,
      StratumShortcutMetrics.of(WidgetSize.medium).copyWith(glyph: 20),
    );
  });
}
