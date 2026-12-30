import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tab_icon_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_close_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_part.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tabs.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:stratum_ui_widgetbook/navigation/tabs.stories.dart';

import '../support/open_catalog_path.dart';
import '../support/open_story.dart';

/// Where the bars the tests act on sit in the gallery.
const _settingsBar = 0;
const _previewBar = 2;
const _countriesBar = 3;
const _staysBar = 4;
const _chartsBar = 6;
const _verticalSettingsBar = 10;

/// The Figma node ids of each drawn style, large, medium, then small.
const _variantNodes = {
  'FILLED': ['56423:14775', '56423:16345', '56423:16367'],
  'UNDERLINE': ['56423:15091', '56423:16310', '56423:16322'],
  'OUTLINE': ['56423:15114', '56423:16378', '56423:16389'],
  'SHADED': ['56423:15103', '56423:16334', '56423:16356'],
};
const _iconVariantNodes = {
  'FILLED': ['56426:16056', '56426:16078', '56426:16100'],
  'UNDERLINE': ['56426:16009', '56426:16021', '56426:16033'],
  'OUTLINE': ['56426:16111', '56426:16122', '56426:16133'],
  'SHADED': ['56426:16045', '56426:16067', '56426:16089'],
};
const _verticalVariantNodes = {
  'FILLED': ['56423:72879', '56423:72901', '56423:72923'],
  'OUTLINE': ['56423:72934', '56423:72945', '56423:72956'],
  'SHADED': ['56423:72868', '56423:72890', '56423:72912'],
};
const _verticalIconVariantNodes = {
  'FILLED': ['56426:24387', '56426:24398', '56426:24409'],
  'OUTLINE': ['56426:24453', '56426:24464', '56426:24475'],
  'SHADED': ['56426:24420', '56426:24431', '56426:24442'],
};

/// The frame width of each horizontal Figma variant, by node id.
const _horizontalFrameWidths = {
  '56423:14775': 328.0,
  '56423:16345': 255.0,
  '56423:16367': 230.0,
  '56423:15091': 288.0,
  '56423:16310': 280.0,
  '56423:16322': 212.0,
  '56423:15114': 306.0,
  '56423:16378': 249.0,
  '56423:16389': 228.0,
  '56423:15103': 320.0,
  '56423:16334': 259.0,
  '56423:16356': 234.0,
  '56426:16056': 304.0,
  '56426:16078': 255.0,
  '56426:16100': 206.0,
  '56426:16009': 256.0,
  '56426:16021': 227.0,
  '56426:16033': 198.0,
  '56426:16111': 282.0,
  '56426:16122': 237.0,
  '56426:16133': 192.0,
  '56426:16045': 296.0,
  '56426:16067': 247.0,
  '56426:16089': 198.0,
};

/// The frame widths of a vertical variant, without and with icons.
const _verticalFrameWidth = 128.0;
const _verticalIconFrameWidth = 88.0;

double _frameWidth(String node) {
  bool isIn(Map<String, List<String>> group) =>
      group.values.any((nodes) => nodes.contains(node));
  if (isIn(_verticalVariantNodes)) return _verticalFrameWidth;
  if (isIn(_verticalIconVariantNodes)) return _verticalIconFrameWidth;
  return _horizontalFrameWidths[node]!;
}

List<String> _variantCaptions() => [
  for (final group in const [
    _variantNodes,
    _iconVariantNodes,
    _verticalVariantNodes,
    _verticalIconVariantNodes,
  ])
    for (final MapEntry(key: style, value: nodes) in group.entries)
      for (final (index, size) in const ['LARGE', 'MEDIUM', 'SMALL'].indexed)
        '🕶️ style=$style, 📐 size=$size, 🔢 tab=3 · ${nodes[index]}',
];

Future<List<VariantSection>> _openVariants(WidgetTester tester) async {
  await openStory<VariantsGrid>(
    tester,
    '${StratumTabsComponent.fullPath}/${StoryNames.variants}',
    catalog: [StratumTabsComponent],
  );
  return tester.widget<VariantsGrid>(find.byType(VariantsGrid)).sections;
}

Finder _barIn(VariantCell cell) => find.descendant(
  of: find.byWidget(cell.child),
  matching: find.byType(StratumTabs),
);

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
  testWidgets('the Variants story draws every style and size of the four tab '
      'sets', (tester) async {
    final sections = await _openVariants(tester);

    final captions = sections
        .expand((section) => section.cells)
        .map((cell) => cell.caption)
        .where((caption) => caption.contains(' · '));
    expect(captions, hasLength(42));
    expect(captions, _variantCaptions());

    final bars = tester.widgetList<StratumTabs>(find.byType(StratumTabs));
    expect(bars.map((bar) => (bar.direction, bar.iconPosition)).toSet(), {
      for (final direction in StratumTabsDirection.values)
        for (final position in StratumTabIconPosition.values)
          (direction, position),
    });
    expect(
      bars
          .where((bar) => bar.style == StratumTabsStyle.underline)
          .map((bar) => bar.direction)
          .toSet(),
      {StratumTabsDirection.horizontal},
    );
  });

  testWidgets('each Variants cell draws the style and size its caption names '
      'at its frame width', (tester) async {
    final sections = await _openVariants(tester);

    final cells = sections
        .expand((section) => section.cells)
        .where((cell) => cell.caption.contains(' · '));
    for (final cell in cells) {
      final bar = tester.widget<StratumTabs>(_barIn(cell));
      final box = find.ancestor(
        of: _barIn(cell),
        matching: find.byType(ContainerLayout),
      );

      expect(
        cell.caption,
        startsWith(
          '🕶️ style=${bar.style.name.toUpperCase()}, '
          '📐 size=${bar.size?.name.toUpperCase()}, ',
        ),
      );
      expect(
        tester.getSize(box.first).width,
        _frameWidth(cell.caption.split(' · ').last),
        reason: cell.caption,
      );
    }
  });

  testWidgets('the disabled Variants section disables only the last tab of a '
      'large horizontal bar of each style', (tester) async {
    final sections = await _openVariants(tester);

    final bars = [
      for (final cell
          in sections.singleWhere((s) => s.title == 'disabled').cells)
        tester.widget<StratumTabs>(_barIn(cell)),
    ];

    expect(bars.map((bar) => bar.style), [
      StratumTabsStyle.filled,
      StratumTabsStyle.underline,
      StratumTabsStyle.outline,
      StratumTabsStyle.shaded,
    ]);
    for (final bar in bars) {
      expect(bar.direction, StratumTabsDirection.horizontal);
      expect(bar.size, WidgetSize.large);
      expect(bar.items.map((item) => item.icon), [null, null, null]);
      expect(bar.items.map((item) => item.disabled), [false, false, true]);
    }
  });

  testWidgets('the equal width Variants section draws one bar of equal tabs '
      'for each style and for icons above the labels', (tester) async {
    final sections = await _openVariants(tester);

    final bars = [
      for (final cell
          in sections.singleWhere((s) => s.title == 'equal width').cells)
        tester.widget<StratumTabs>(_barIn(cell)),
    ];

    expect(bars.map((bar) => (bar.style, bar.iconPosition, bar.equalWidth)), [
      for (final style in StratumTabsStyle.values)
        (style, StratumTabIconPosition.start, true),
      (StratumTabsStyle.filled, StratumTabIconPosition.top, true),
    ]);
  });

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
      'A photo or file picker with equal tabs',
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

  testWidgets('in a narrow window a gallery bar scrolls itself, with no '
      'scrollbar, and a tap on a neighbor brings that tab to the '
      'middle', (tester) async {
    const window = Size(390, 800);
    await openCatalogPath(
      tester,
      '${StratumTabsComponent.fullPath}/${StoryNames.example}/'
      '$figmaExamplesScenarioName',
      catalog: [StratumTabsComponent],
      windowSize: window,
    );
    final bar = _bar(_countriesBar);
    await tester.ensureVisible(bar);
    await tester.pump(const Duration(seconds: 1));

    final width = tester.getSize(find.byKey(exampleSceneKey)).width;
    expect(width, lessThanOrEqualTo(window.width));
    expect(tester.getSize(bar).width, lessThanOrEqualTo(width));
    expect(tester.getSize(_bar(_previewBar)).width, lessThan(width));
    expect(
      find.ancestor(
        of: bar,
        matching: find.descendant(
          of: find.byKey(exampleSceneKey),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                axisDirectionToAxis(widget.axisDirection) == Axis.horizontal,
          ),
        ),
      ),
      findsNothing,
    );
    expect(
      find.descendant(of: bar, matching: find.byType(StratumScrollbar)),
      findsNothing,
    );

    final france = find.descendant(
      of: bar,
      matching: find.widgetWithText(TabPart, 'France'),
    );
    await tester.tap(france);
    await tester.pumpAndSettle();

    expect(_barWidget(tester, _countriesBar).selectedIndex, 1);
    expect(
      tester.getCenter(france).dx,
      moreOrLessEquals(tester.getCenter(bar).dx, epsilon: 1),
    );
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.desktop());
}
