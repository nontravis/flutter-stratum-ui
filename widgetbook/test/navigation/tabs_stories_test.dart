import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/tabs.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/open_story.dart';

final _page = stories.StratumTabsComponent;
final _catalog = [_page];

/// What each Example scenario draws: its bar's style, size, and tab count, and
/// the label of its first tab in Thai.
const _scenes = <String, (StratumTabsStyle, WidgetSize, int, String)>{
  'Banking - sections of a settings page': (
    StratumTabsStyle.shaded,
    WidgetSize.medium,
    5,
    'บัญชี',
  ),
  'Code editor - open documents the user can close': (
    StratumTabsStyle.outline,
    WidgetSize.small,
    4,
    'งบประมาณ.xlsx',
  ),
  'E-commerce - orders with a count of new items': (
    StratumTabsStyle.filled,
    WidgetSize.large,
    3,
    'คำสั่งซื้อใหม่',
  ),
  'Travel - a booking section that is not available now': (
    StratumTabsStyle.shaded,
    WidgetSize.large,
    4,
    'เที่ยวบิน',
  ),
};

/// What each icon-above-label Example scenario draws: its bar's style, size,
/// and tab count, whether it hides its labels, and the label of its first tab
/// in Thai.
const _iconScenes = <String, (StratumTabsStyle, WidgetSize, int, bool, String)>{
  'Email - a side rail of app areas': (
    StratumTabsStyle.shaded,
    WidgetSize.medium,
    3,
    false,
    'กล่องจดหมาย',
  ),
  'Music player - a compact icon rail': (
    StratumTabsStyle.filled,
    WidgetSize.small,
    4,
    true,
    'หน้าแรก',
  ),
  'Fitness - an area not available now': (
    StratumTabsStyle.outline,
    WidgetSize.large,
    3,
    false,
    'ออกกำลังกาย',
  ),
};

void main() {
  test('the Tabs page sits directly under Navigation', () {
    expect(_page.path, CatalogSection.navigation.label);
  });

  testWidgets('the Tabs Playground draws the label of each tab', (
    tester,
  ) async {
    await openStory<StratumTabs>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Tabs Variants draw a vertical bar of each style at each '
      'size', (tester) async {
    await openStory<StratumTabs>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final bars = tester.widgetList<StratumTabs>(find.byType(StratumTabs));
    expect(bars.map((bar) => bar.direction).toSet(), {
      StratumTabsDirection.vertical,
    });
    expect(
      {for (final bar in bars) (bar.iconPosition, bar.style, bar.size)},
      {
        for (final iconPosition in StratumTabIconPosition.values)
          for (final style in [
            StratumTabsStyle.filled,
            StratumTabsStyle.outline,
            StratumTabsStyle.shaded,
          ])
            for (final size in [
              WidgetSize.small,
              WidgetSize.medium,
              WidgetSize.large,
            ])
              (iconPosition, style, size),
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: name, value: scene) in _scenes.entries) {
    testWidgets('the Example scenario "$name" draws a vertical bar of its own '
        'style and size in Thai', (tester) async {
      final (style, size, count, first) = scene;
      await openScenario<StratumTabs>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        toolbar: {
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );

      final bar = tester.widget<StratumTabs>(find.byType(StratumTabs));
      expect(bar.direction, StratumTabsDirection.vertical);
      expect(bar.style, style);
      expect(bar.size, size);
      expect(bar.items, hasLength(count));
      expect(find.text(first), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final MapEntry(key: name, value: scene) in _iconScenes.entries) {
    testWidgets('the Example scenario "$name" draws a vertical bar with the '
        'icon above each label', (tester) async {
      final (style, size, count, hidden, first) = scene;
      await openScenario<StratumTabs>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        toolbar: {
          'locale': {'name': 'th'},
        },
        catalog: _catalog,
      );

      final bar = tester.widget<StratumTabs>(find.byType(StratumTabs));
      expect(bar.direction, StratumTabsDirection.vertical);
      expect(bar.iconPosition, StratumTabIconPosition.top);
      expect(bar.style, style);
      expect(bar.size, size);
      expect(bar.items, hasLength(count));
      expect(bar.items.every((item) => item.icon != null), isTrue);
      expect(bar.items.every((item) => item.showLabel != hidden), isTrue);
      expect(find.text(first), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the Tabs High contrast scenario draws a different bar for '
      'each state', (tester) async {
    await openAccessibilityScenario<StratumTabs>(
      tester,
      _page,
      StoryNames.highContrast,
      catalog: _catalog,
    );

    // One string per bar: its style, then each tab's disabled, badge, and
    // close flags. A string compares by value, which a list would not.
    final looks = [
      for (final bar in tester.widgetList<StratumTabs>(
        find.byType(StratumTabs),
      ))
        '${bar.style.name} ${[for (final item in bar.items) '${item.disabled ? 'D' : '-'}'
              '${item.badge != null ? 'B' : '-'}'
              '${item.closable ? 'C' : '-'}'].join(',')}',
    ];
    expect(looks, hasLength(greaterThanOrEqualTo(3)));
    expect(looks.toSet(), hasLength(looks.length));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('closing a document of the Code editor scenario removes its '
      'tab', (tester) async {
    await openScenario<StratumTabs>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Code editor - open documents the user can close',
      catalog: _catalog,
    );

    final before = tester.widget<StratumTabs>(find.byType(StratumTabs));
    before.onClose!(1);
    await tester.pump();

    final after = tester.widget<StratumTabs>(find.byType(StratumTabs));
    expect(after.items, hasLength(before.items.length - 1));
    expect(find.text('report.docx'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final style in StratumTabsStyle.values) {
    for (final direction in StratumTabsDirection.values) {
      final refused =
          style == StratumTabsStyle.underline &&
          direction == StratumTabsDirection.vertical;
      testWidgets(
        'the Tabs Playground at ${style.name} and ${direction.name} '
        '${refused ? 'shows a notice in place of the bar' : 'draws the bar'}',
        (tester) async {
          await openStory<PlaygroundFrame>(
            tester,
            '${_page.fullPath}/${StoryNames.playground}',
            knobs: {'style': style.name, 'direction': direction.name},
            catalog: _catalog,
          );

          expect(
            find.byType(StratumTabs),
            refused ? findsNothing : findsOneWidget,
          );
          expect(
            find.textContaining('has no underline style'),
            refused ? findsOneWidget : findsNothing,
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }

  testWidgets('the Tabs Playground swaps the bar for the notice when a knob '
      'picks vertical with underline', (tester) async {
    await openStory<PlaygroundFrame>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'style': 'underline'},
      catalog: _catalog,
    );
    expect(find.byType(StratumTabs), findsOneWidget);

    await pickKnob(tester, 'direction', 'vertical');
    await tester.pump();

    expect(find.byType(StratumTabs), findsNothing);
    expect(find.textContaining('has no underline style'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
