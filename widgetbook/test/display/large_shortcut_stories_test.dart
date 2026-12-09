import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/large_shortcut.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/large_shortcut.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';
import '../support/semantics_probe.dart';

final _page = StratumLargeShortcutComponent;
final _catalog = [_page];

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

  testWidgets('the Variants story draws every Figma darkMode, state, and key '
      'value, and a disabled cap with onPressed', (tester) async {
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

    final caps = tester.widgetList<StratumLargeShortcut>(
      find.byType(StratumLargeShortcut),
    );
    expect(tester.takeException(), isNull);
    expect(caps, hasLength(2 * 2 * 5 + 1));
    expect(caps.where((cap) => cap.darkKeys), hasLength(2 * 5));
    expect(
      caps.where((cap) => cap.state == FullWidgetState.pressed),
      hasLength(2 * 5),
    );
    expect(caps.where((cap) => cap.disabled), hasLength(1));
  });

  testWidgets('the Playground keyboardKey knob draws the picked key', (
    tester,
  ) async {
    await openStory<StratumLargeShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'keyboardKey': 'Esc'},
      catalog: _catalog,
    );

    expect(
      find.descendant(
        of: find.byType(StratumLargeShortcut),
        matching: find.text('Esc'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the Playground without pressable draws a cap with no press '
      'action', (tester) async {
    final handle = tester.ensureSemantics();
    await openStory<StratumLargeShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(hasTapAction(tester, find.byType(StratumLargeShortcut)), isFalse);
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground pressable knob shows onPressed called on a tap', (
    tester,
  ) async {
    await openStory<StratumLargeShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'pressable': 'true'},
      catalog: _catalog,
    );

    await tester.tap(find.byType(StratumLargeShortcut));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
  });

  testWidgets('the Playground with disabled on shows no onPressed called on '
      'a tap', (tester) async {
    await openStory<StratumLargeShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'pressable': 'true', 'disabled': 'true'},
      catalog: _catalog,
    );

    await tester.tap(find.byType(StratumLargeShortcut), warnIfMissed: false);
    await tester.pump();

    expect(find.text('onPressed called'), findsNothing);
  });

  for (final (knob, value, matches)
      in <(String, String, bool Function(StratumLargeShortcut))>[
        ('darkKeys', 'true', (cap) => cap.darkKeys),
        ('state', 'pressed', (cap) => cap.state == FullWidgetState.pressed),
        ('disabled', 'true', (cap) => cap.disabled),
        ('pressesOnKey', 'true', (cap) => cap.pressesOnKey),
        ('semanticLabel', 'Sample', (cap) => cap.semanticLabel != null),
        ('customStyle', 'Outlined', (cap) => cap.customStyle != null),
      ]) {
    testWidgets('the Playground $knob knob reaches the cap', (tester) async {
      await openStory<StratumLargeShortcut>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: {knob: value},
        catalog: _catalog,
      );

      final cap = tester.widget<StratumLargeShortcut>(
        find.byType(StratumLargeShortcut),
      );
      expect(matches(cap), isTrue);
    });
  }

  testWidgets('the Playground passes its metrics knob to the cap', (
    tester,
  ) async {
    await openStory<StratumLargeShortcut>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'metrics': 'Larger character'},
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumLargeShortcut>(find.byType(StratumLargeShortcut))
          .metrics,
      StratumLargeShortcutMetrics.of(WidgetSize.medium)
          .copyWith(characterSize: 32),
    );
  });
}
