import 'dart:io';

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/display/illustration.stories.dart';
import 'package:stratum_ui_widgetbook/display/illustration_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_themes.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;
import 'package:yaml/yaml.dart';

import '../support/open_story.dart';

final _page = '${CatalogSection.display.label}/Illustration';
const _artFolder = 'assets/themes/default/illustrations';
const _placeholderFiles = {
  'flat.svg',
  'multi_color.svg',
  'pair_light.svg',
  'pair_dark.svg',
};
final _hexColor = RegExp(r'#[0-9A-Fa-f]{6}');
const _keyColors = {'#000000', '#FF00FF', '#00FFFF'};

/// The Thai texts only that scene shows, its empty-state line first.
const _exampleScenes = {
  'E-commerce - empty cart': ['ตะกร้าของคุณยังว่าง', 'รวม ฿0.00'],
  'Email - inbox is all caught up': ['อ่านครบทุกฉบับแล้ว', 'ซิงก์ล่าสุด 14:30'],
  'Travel - no flights match the dates': ['ไม่พบเที่ยวบินในวันที่เลือก'],
};

/// Opens the story at [path] in the catalog built from its real theme
/// loader, so every catalog theme carries the app's `default` layer, with the
/// knob values [knobs] (arg name to preset name) and the toolbar values
/// [toolbar]; waits for the art to parse.
Future<void> _open(
  WidgetTester tester,
  String path, {
  Map<String, String> knobs = const {},
  Map<String, Map<String, String>> toolbar = const {},
}) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final themes = (await tester.runAsync(loadCatalogThemes))!;
  final route = Uri(
    path: '/',
    queryParameters: {
      'path': path,
      for (final MapEntry(:key, :value) in knobs.entries)
        key: QueryGroup({'value': value}).toParam(),
      for (final MapEntry(:key, :value) in toolbar.entries)
        key: QueryGroup(value).toParam(),
    },
  ).toString();
  await tester.pumpWidget(
    WidgetbookApp(
      key: UniqueKey(),
      config: catalogConfig(
        components: components,
        themes: themes,
        initialRoute: route,
      ),
    ),
  );
  await _settleArt(tester);
}

/// Pumps until every illustration on screen has a size, giving the real
/// asset reads the event loop they need.
Future<void> _settleArt(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    final sizes = tester
        .widgetList(find.byType(StratumIllustration))
        .map((widget) => tester.getSize(find.byWidget(widget)));
    if (sizes.isNotEmpty && sizes.every((size) => !size.isEmpty)) return;
  }
}

/// The names of the illustrations on screen, in tree order.
List<String> _shownNames(WidgetTester tester) => [
  for (final widget in tester.widgetList<StratumIllustration>(
    find.byType(StratumIllustration),
  ))
    widget.name.key,
];

/// The box the illustration lays out, before the catalog scales its stage.
Size _boxSize(WidgetTester tester) =>
    tester.getSize(find.byType(StratumIllustration));

/// The color painted at the top-left corner inside the art's frame, read
/// from the screen: the pair's two files differ there, light #EEF3F8 and dark
/// #1B2430, so it tells which file draws.
Future<Color> _artFrameColor(WidgetTester tester) async {
  final art = find.descendant(
    of: find.byType(StratumIllustration),
    matching: find.byType(CustomPaint),
  );
  final topLeft = tester.getTopLeft(art);
  final size = tester.getBottomRight(art) - topLeft;
  final inFrame = topLeft + Offset(size.dx / 6, size.dy * 2 / 9);
  final boundary = tester
      .element(art)
      .findAncestorRenderObjectOfType<RenderRepaintBoundary>()!;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    return image.toByteData();
  });
  final local = boundary.globalToLocal(inFrame);
  final width = boundary.size.width.round();
  final offset = (local.dy.round() * width + local.dx.round()) * 4;
  return Color.fromARGB(
    bytes!.getUint8(offset + 3),
    bytes.getUint8(offset),
    bytes.getUint8(offset + 1),
    bytes.getUint8(offset + 2),
  );
}

/// The distinct colors an svg file paints in, upper-cased.
Set<String> _colorsOf(String file) => {
  for (final match in _hexColor.allMatches(
    File('$_artFolder/$file').readAsStringSync(),
  ))
    match[0]!.toUpperCase(),
};

void main() {
  test('the page holds the kit story set', () {
    final component = components.singleWhere((c) => c.fullPath == _page);

    expect(storySetProblems(component), isEmpty);
    expect(
      [for (final story in component.stories) story.name],
      [
        StoryNames.playground,
        StoryNames.variants,
        StoryNames.accessibility,
        StoryNames.example,
      ],
    );
    expect(
      [for (final scenario in component.stories.last.scenarios) scenario.name],
      [
        'E-commerce - empty cart',
        'Email - inbox is all caught up',
        'Travel - no flights match the dates',
      ],
    );
  });

  testWidgets('the Variants story shows a flat, a multi-color, and a paired '
      'placeholder', (tester) async {
    await _open(tester, '$_page/${StoryNames.variants}');

    expect(_shownNames(tester), ['flat', 'multi-color', 'pair']);
    for (final widget in tester.widgetList(find.byType(StratumIllustration))) {
      expect(tester.getSize(find.byWidget(widget)).isEmpty, isFalse);
    }
    expect(_colorsOf('flat.svg'), {'#000000'});
    final multi = _colorsOf('multi_color.svg');
    expect(multi.intersection(_keyColors), _keyColors);
    expect(multi.difference(_keyColors), hasLength(1));
    expect(_colorsOf('pair_light.svg').intersection(_keyColors), isEmpty);
    expect(_colorsOf('pair_dark.svg').intersection(_keyColors), isEmpty);
  });

  testWidgets('the Playground knobs set name, width, label, and theme mode', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    expect(
      [for (final arg in $Playground.args.list) arg?.name],
      ['name', 'width', 'semanticLabel'],
    );

    await _open(
      tester,
      '$_page/${StoryNames.playground}',
      knobs: {'name': 'pair', 'width': '120', 'semanticLabel': 'Label'},
      toolbar: {
        'theme': {'name': 'default · Dark'},
      },
    );

    final illustration = tester.widget<StratumIllustration>(
      find.byType(StratumIllustration),
    );
    expect(illustration.name, IllustrationPlaceholders.pair);
    expect(illustration.width, 120);
    expect(illustration.semanticLabel, illustrationLabel.en);
    expect(_boxSize(tester), const Size(120, 90));
    expect(find.bySemanticsLabel(illustrationLabel.en), findsOneWidget);
    expect(
      StratumThemeApplication.of(
        tester.element(find.byType(StratumIllustration)),
      ).themeMode,
      ThemeMode.dark,
    );
    expect(await _artFrameColor(tester), const Color(0xFF1B2430));
    semantics.dispose();
  });

  testWidgets('an unset knob takes the widget\'s default', (tester) async {
    await _open(tester, '$_page/${StoryNames.playground}');

    final illustration = tester.widget<StratumIllustration>(
      find.byType(StratumIllustration),
    );
    expect(illustration.name, IllustrationPlaceholders.flat);
    expect(illustration.width, isNull);
    expect(illustration.height, isNull);
    expect(illustration.semanticLabel, isNull);
    expect(_boxSize(tester), const Size(240, 180));
  });

  for (final MapEntry(key: name, value: texts) in _exampleScenes.entries) {
    testWidgets('each Example scenario draws its own scene in '
        'Thai: $name', (tester) async {
      await openScenario<StratumIllustration>(
        tester,
        '$_page/Example',
        name,
        toolbar: {
          'viewport': {'name': 'mobile'},
          'locale': {'name': 'th'},
        },
      );
      await _settleArt(tester);

      for (final thai in texts) {
        expect(find.text(thai), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  test('the catalog assets hold only the placeholder art and the generated '
      'sample pictures', () {
    final assets = [
      for (final entity in Directory('assets').listSync(recursive: true))
        if (entity is File) entity.path,
    ]..sort();

    expect(
      assets,
      [
        'assets/sample_image.png',
        'assets/sample_ocean.png',
        'assets/sample_sunset.png',
        for (final file in _placeholderFiles.toList()..sort())
          '$_artFolder/$file',
        'assets/themes/default/theme.yaml',
      ]..sort(),
    );

    final theme = loadYaml(
      File('assets/themes/default/theme.yaml').readAsStringSync(),
    ) as YamlMap;
    expect(theme.keys, [r'$schema', 'illustrations']);
    final named = <String>{
      for (final file
          in ((theme['illustrations'] as YamlMap)['files'] as YamlMap).values)
        ...switch (file) {
          final YamlMap pair => pair.values.cast<String>(),
          final String path => [path],
          _ => const <String>[],
        },
    };
    expect(named, {
      for (final file in _placeholderFiles) 'illustrations/$file',
    });

    final pubspec =
        loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
    expect(
      (pubspec['flutter'] as YamlMap)['assets'],
      containsAll(['assets/themes/default/', '$_artFolder/']),
    );
  });

  test('the Illustration Accessibility story holds the nine scenarios', () {
    final story = StratumIllustrationComponent.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets(
    'each Illustration Accessibility scenario draws the StratumIllustration',
    (tester) async {
      for (final name in StoryNames.accessibilityScenarios) {
        await openAccessibilityScenario<StratumIllustration>(
          tester,
          StratumIllustrationComponent,
          name,
        );
        expect(tester.takeException(), isNull, reason: name);
      }
    },
  );
}
