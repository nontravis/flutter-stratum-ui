import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_close_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/tabs.stories.dart';

import '../support/open_catalog_path.dart';
import '../support/open_story.dart';

/// Where the bars the tests act on sit in the gallery.
const _settingsBar = 0;
const _staysBar = 4;
const _chartsBar = 6;
const _verticalSettingsBar = 10;

Future<void> _openGallery(WidgetTester tester, {String locale = 'en'}) =>
    openScenario<StratumTabs>(
      tester,
      '${StratumTabsComponent.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      toolbar: {
        'locale': {'name': locale},
      },
      catalog: [StratumTabsComponent],
    );

Finder _bar(int position) => find.byType(StratumTabs).at(position);

StratumTabs _barWidget(WidgetTester tester, int position) =>
    tester.widget<StratumTabs>(_bar(position));

Future<void> _tapIn(WidgetTester tester, int position, Finder target) async {
  final found = find.descendant(of: _bar(position), matching: target);
  await tester.ensureVisible(found);
  await tester.pump();
  await tester.tap(found);
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('the Example story draws the horizontal examples, then the '
      'vertical ones', (tester) async {
    await _openGallery(tester);

    final gallery = catalogState(tester).scenario! as ExampleGalleryScenario;

    expect(gallery.examples.map((example) => example.caption), [
      'Project settings, the open tab closable',
      'A billing period with a discount',
      'A preview and its code',
      'Countries with their flags',
      'Kinds of stay, one not available',
      'An inbox filter',
      'Chart types, icons alone',
      'A workspace with three open tasks',
      'A code repository with 30 open issues',
      'A payment method at checkout',
      'Project settings in a side column',
      'A code repository in a side column',
      'Countries in a side column',
      'A workspace in a side column',
      'A billing period in a side column',
      'Kinds of stay in a side column',
      'Payment methods in a side column',
      'Chart types in a side column',
      'A preview and its code in a side column',
      'An inbox filter in a side column',
      'Code and issues in a side column',
    ]);
  });

  testWidgets('closing the open tab removes it and selects the next one', (
    tester,
  ) async {
    await _openGallery(tester);

    for (final position in [_settingsBar, _verticalSettingsBar]) {
      await _tapIn(tester, position, find.byType(TabCloseButton));

      final closed = _barWidget(tester, position);
      expect(closed.items.map((item) => item.label), [
        'Domains',
        'Integrations',
        'Webhooks',
      ]);
      expect(closed.selectedIndex, 0);

      await _tapIn(tester, position, find.text('Webhooks'));

      expect(_barWidget(tester, position).selectedIndex, 2);
    }
  });

  testWidgets('a tap selects a tab, and a tap on a disabled one changes '
      'nothing', (tester) async {
    await _openGallery(tester);

    await _tapIn(tester, _staysBar, find.text('Boats'));
    expect(_barWidget(tester, _staysBar).selectedIndex, 2);

    await _tapIn(tester, _staysBar, find.text('Mountains'));
    expect(_barWidget(tester, _staysBar).selectedIndex, 2);
  });

  for (final (locale, names) in const [
    ('en', ['Bar chart', 'Pie chart', 'Line chart']),
    ('th', ['กราฟแท่ง', 'กราฟพาย', 'กราฟเส้น']),
  ]) {
    testWidgets('an icon-only chart tab reads its chart name in $locale', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _openGallery(tester, locale: locale);

      for (final name in names) {
        expect(
          find.descendant(of: _bar(_chartsBar), matching: find.text(name)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: _bar(_chartsBar),
            matching: find.bySemanticsLabel(RegExp('^$name, ')),
          ),
          findsOneWidget,
        );
      }
      semantics.dispose();
    });
  }
}
