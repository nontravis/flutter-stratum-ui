import 'dart:io';

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/illustration.stories.dart';
import 'package:stratum_ui_widgetbook/display/illustration_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:yaml/yaml.dart';

import '../support/open_story.dart';
import '../support/variant_cells.dart';
import '../support/story_examples.dart';

final _page = '${CatalogSection.display.label}/Illustration';
final _catalog = [StratumIllustrationComponent];
const _artFolder = 'assets/themes/default/illustrations';
const _placeholderFiles = {
  'flat.svg',
  'multi_color.svg',
  'pair_light.svg',
  'pair_dark.svg',
};
final _hexColor = RegExp(r'#[0-9A-Fa-f]{6}');
const _keyColors = {'#000000', '#FF00FF', '#00FFFF'};

/// Opens the story at [path] on the Illustration page's own catalog with the
/// knob values [knobs] (arg name to preset name) and the toolbar values
/// [toolbar]; waits for the art to parse.
Future<void> _open(
  WidgetTester tester,
  String path, {
  Map<String, String> knobs = const {},
  Map<String, Map<String, String>> toolbar = const {},
}) async {
  await openStory<StratumIllustration>(
    tester,
    path,
    knobs: knobs,
    toolbar: toolbar,
    catalog: _catalog,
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

  testWidgets(
    'the Playground knobs set name, width, height, label, and theme mode',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        expect(
          [for (final arg in $Playground.args.list) arg?.name],
          ['name', 'width', 'height', 'semanticLabel', 'decorative'],
        );

        await _open(
          tester,
          '$_page/${StoryNames.playground}',
          knobs: {
            'name': 'pair',
            'width': '120',
            'height': '120',
            'semanticLabel': 'Sample label',
          },
          toolbar: {
            'theme': {'name': 'default · Dark'},
          },
        );

        final illustration = tester.widget<StratumIllustration>(
          find.byType(StratumIllustration),
        );
        expect(illustration.name, IllustrationPlaceholders.pair);
        expect(illustration.width, 120);
        expect(illustration.height, 120);
        expect(illustration.semanticLabel, illustrationLabel.en);
        expect(_boxSize(tester), const Size(120, 120));
        expect(find.bySemanticsLabel(illustrationLabel.en), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(
          StratumThemeApplication.of(
            tester.element(find.byType(StratumIllustration)),
          ).themeMode,
          ThemeMode.dark,
        );
        expect(await _artFrameColor(tester), const Color(0xFF1B2430));
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('an unset knob takes the widget\'s default', (tester) async {
    await _open(tester, '$_page/${StoryNames.playground}');

    final illustration = tester.widget<StratumIllustration>(
      find.byType(StratumIllustration),
    );
    expect(illustration.name, IllustrationPlaceholders.flat);
    expect(illustration.width, isNull);
    expect(illustration.height, isNull);
    expect(illustration.semanticLabel, 'Flat illustration');
    expect(_boxSize(tester), const Size(240, 180));
  });

  test('every placeholder has words in both toolbar languages', () {
    expect(
      IllustrationPlaceholders.words.keys,
      unorderedEquals(IllustrationPlaceholders.all),
    );
    for (final words in IllustrationPlaceholders.words.values) {
      expect(words.en, isNotEmpty);
      expect(words.th, isNotEmpty);
    }
  });

  for (final name in IllustrationPlaceholders.all) {
    for (final (:locale, :pick) in [
      (locale: 'en', pick: (SampleText words) => words.en),
      (locale: 'th', pick: (SampleText words) => words.th),
    ]) {
      testWidgets('the default label of ${name.key} is its words in '
          '$locale', (tester) async {
        await _open(
          tester,
          '$_page/${StoryNames.playground}',
          knobs: {'name': name.key},
          toolbar: {
            'locale': {'name': locale},
          },
        );

        expect(
          tester
              .widget<StratumIllustration>(find.byType(StratumIllustration))
              .semanticLabel,
          pick(IllustrationPlaceholders.words[name]!),
        );
      });
    }
  }

  testWidgets('the decorative knob adds no node', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await _open(
        tester,
        '$_page/${StoryNames.playground}',
        knobs: {'decorative': 'true'},
      );

      final illustration = tester.widget<StratumIllustration>(
        find.byType(StratumIllustration),
      );
      expect(illustration.semanticLabel, isNull);
      expect(
        find.descendant(
          of: find.byType(StratumIllustration),
          matching: find.bySemanticsLabel(RegExp('.+')),
        ),
        findsNothing,
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('the Example scenes draw no slot placeholder', (tester) async {
    final story = StratumIllustrationComponent.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );
    final buttons = <int>[];
    for (final scenario in storyExamples(story)) {
      await openScenario<StratumIllustration>(
        tester,
        '$_page/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(find.byType(StratumSlot), findsNothing, reason: scenario.name);
      buttons.add(find.byType(StratumButton).evaluate().length);
    }

    // The cart, the inbox, and the flight scene, in that order.
    expect(buttons, [1, 0, 1]);
  });

  test('the catalog assets hold only the placeholder art and the generated '
      'sample pictures and media', () {
    final assets = [
      for (final entity in Directory('assets').listSync(recursive: true))
        if (entity is File && !entity.uri.pathSegments.last.startsWith('.'))
          entity.path,
    ]..sort();

    expect(
      assets,
      [
        'assets/sample_audio.mp3',
        'assets/sample_clip.mp4',
        'assets/sample_image.png',
        'assets/sample_ocean.png',
        'assets/sample_shop_mark.png',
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

  testWidgets('each Variants cell names its Figma variant and draws it', (
    tester,
  ) async {
    final cells = await openFigmaCells(tester, StratumIllustrationComponent);

    expect(cells.map((cell) => cell.caption), [
      '🏞️ image=LIST_IS_EMPTY · 56191:105296',
      '🏞️ image=DONE · 56191:105314',
    ]);
    await _settleArt(tester);

    for (final cell in cells) {
      final art = inCell(cell, find.byType(StratumIllustration));
      expect(tester.getSize(art).width, 256, reason: cell.caption);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
