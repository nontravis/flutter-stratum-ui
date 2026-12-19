import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/sample_text.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_theme.dart';

/// Story args of [_Story].
class _StoryArgs extends StoryArgs<SizedBox> {
  const _StoryArgs();

  @override
  List<Arg?> get list => const [];
}

/// A stub story that only carries a name and its scenarios.
class _Story extends Story<SizedBox, _StoryArgs> {
  _Story({required super.name, super.scenarios})
    : super(
        args: const _StoryArgs(),
        builder: (_, _) => const SizedBox.shrink(),
      );
}

typedef _Scenario = Scenario<SizedBox, _StoryArgs>;

/// A page whose Example story holds [scenarios].
Component _page(List<_Scenario> scenarios) => Component(
  name: 'Stub',
  path: 'Display',
  stories: [_Story(name: StoryNames.example, scenarios: scenarios)],
);

GalleryExample _example(String caption, {double width = 20}) => (
  caption: caption,
  build: (_) => SizedBox(key: Key('box-$caption'), width: width, height: 30),
);

Future<void> _pump(
  WidgetTester tester,
  List<GalleryExample> examples, {
  double? width,
  Locale locale = const Locale('en'),
}) async {
  final themes = await loadDefaultThemeSet();
  Widget gallery = Scaffold(body: ExampleGallery(examples: examples));
  if (width != null) gallery = SizedBox(width: width, child: gallery);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('th')],
      home: StratumThemeApplication(
        themes: themes,
        themeMode: ThemeMode.light,
        child: gallery,
      ),
    ),
  );
}

void main() {
  testWidgets('a gallery draws its examples in list order, each caption '
      'under its example', (tester) async {
    await _pump(tester, [_example('one'), _example('two'), _example('three')]);

    final tops = [
      for (final name in ['one', 'two', 'three'])
        tester.getTopLeft(find.byKey(Key('box-$name'))).dy,
    ];
    expect(tops[0], lessThan(tops[1]));
    expect(tops[1], lessThan(tops[2]));
    for (final name in ['one', 'two', 'three']) {
      expect(
        tester.getTopLeft(find.text(name)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byKey(Key('box-$name'))).dy,
        ),
      );
    }
  });

  testWidgets('a gallery draws each example once', (tester) async {
    await _pump(tester, [_example('one'), _example('two'), _example('three')]);

    for (final name in ['one', 'two', 'three']) {
      expect(find.byKey(Key('box-$name')), findsOneWidget);
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('a gallery item resolves its SampleText by the ambient locale', (
    tester,
  ) async {
    const sample = SampleText(th: 'ไทย', en: 'English');
    final example = (
      caption: 'sample',
      build: (BuildContext context) => Text(sample.of(context)),
    );

    await _pump(tester, [example], locale: const Locale('th'));
    expect(find.text('ไทย'), findsOneWidget);
    expect(find.text('English'), findsNothing);

    await _pump(tester, [example]);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('ไทย'), findsNothing);
  });

  testWidgets('a gallery at a 390 px window throws no layout exception', (
    tester,
  ) async {
    await _pump(tester, [
      _example('wide', width: 600),
      _example('narrow'),
    ], width: 390);

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('box-wide')), findsOneWidget);
  });

  test('a gallery scenario refuses no examples, an empty caption, or a repeated one', () {
    _Scenario scenario(List<GalleryExample> examples) =>
        ExampleGalleryScenario<SizedBox, _StoryArgs>(examples: examples);

    expect(
      () => scenario([_example('one'), _example('one')]),
      throwsAssertionError,
    );
    expect(() => scenario([_example('')]), throwsAssertionError);
    expect(() => scenario([]), throwsAssertionError);
  });

  test('isGalleryPage holds for an Example story of one gallery scenario '
      'only', () {
    _Scenario gallery() => ExampleGalleryScenario<SizedBox, _StoryArgs>(
      examples: [_example('one')],
    );
    _Scenario plain() => ExampleScenario<SizedBox, _StoryArgs>(
      name: 'Use',
      scene: (_) => const SizedBox.shrink(),
    );

    expect(isGalleryPage(_page([gallery()])), isTrue);
    expect(isGalleryPage(_page([plain()])), isFalse);
    expect(isGalleryPage(_page([gallery(), plain()])), isFalse);
  });

  test('the gallery scenario name is a single web path segment', () {
    expect(figmaExamplesScenarioName, matches(RegExp(r'^[^:/]+$')));
  });
}
