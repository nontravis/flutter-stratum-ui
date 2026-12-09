import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/shortcut.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';
import '../support/semantics_probe.dart';

final _page = StratumShortcutComponent;
final _catalog = [_page];

void main() {
  test('the Shortcut page sits under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  testWidgets('each Shortcut Accessibility scenario draws its widget', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumShortcut>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every Figma key at each style, size, '
      'and state, and a disabled cap', (tester) async {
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

    final caps = tester.widgetList<StratumShortcut>(
      find.byType(StratumShortcut),
    );
    expect(caps, hasLength(2 * 2 * 3 * 5 + 1));
    expect(caps.where((cap) => cap.disabled), hasLength(1));
    expect(
      caps.singleWhere((cap) => cap.disabled).size,
      WidgetSize.medium,
      reason: 'the disabled cap sets the size its caption names',
    );
    expect(
      caps.where((cap) => cap.state == FullWidgetState.pressed),
      hasLength(2 * 3 * 5),
    );
  });

  testWidgets('the Playground without pressable draws a cap with no press '
      'action', (tester) async {
    final handle = tester.ensureSemantics();
    await openStory<StratumShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(hasTapAction(tester, find.byType(StratumShortcut)), isFalse);
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground pressable knob reports each press', (
    tester,
  ) async {
    await openStory<StratumShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'pressable': 'true'},
      catalog: _catalog,
    );

    await tester.tap(find.byType(StratumShortcut));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
  });

  testWidgets('the Playground passes its metrics knob to the cap', (
    tester,
  ) async {
    await openStory<StratumShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'metrics': 'Larger glyph'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumShortcut>(find.byType(StratumShortcut)).metrics,
      StratumShortcutMetrics.of(WidgetSize.medium).copyWith(glyph: 20),
    );
  });
}
