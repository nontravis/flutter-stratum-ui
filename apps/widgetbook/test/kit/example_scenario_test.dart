import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/callback_report.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';
import '../support/story_examples.dart';

const _names = [
  'Food delivery - rider is arriving',
  'Banking - transfer failed, retry',
  'Chat - message sent while offline',
];
const _story = 'Foundation/Stub/Example';
const _builderChild = ValueKey('builder child');

/// The scene marker each stub scenario draws.
class _Scene extends StatelessWidget {
  const _Scene(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => Text(name);
}

/// Story args of [_ExampleStory].
class _NoArgs extends StoryArgs<Widget> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

/// A story that draws its scenarios' scenes and never its own builder.
class _ExampleStory extends Story<Widget, _NoArgs> {
  _ExampleStory({List<Scenario<Widget, _NoArgs>>? scenarios})
    : super(
        name: 'Example',
        args: const _NoArgs(),
        setup: exampleSetup,
        builder: (_, _) => const SizedBox(key: _builderChild),
        scenarios:
            scenarios ??
            [
              for (final n in _names)
                ExampleScenario(name: n, scene: (_) => _Scene(n)),
            ],
      );
}

typedef _Example = ExampleScenario<Widget, _NoArgs>;

_Example _use(
  String name, {
  WidgetBuilder? scene,
  bool needsWholeStage = false,
}) => ExampleScenario(
  name: name,
  scene: scene ?? (_) => _Scene(name),
  needsWholeStage: needsWholeStage,
);

/// Opens the one page of [examples] and returns its story.
Future<_ExampleStory> _openRealUses(
  WidgetTester tester,
  List<_Example> examples, {
  Map<String, Map<String, String>> toolbar = const {},
}) async {
  final story = _ExampleStory(scenarios: exampleScenarios(examples));
  await openScenario<SizedBox>(
    tester,
    _story,
    realUsesScenarioName,
    toolbar: toolbar,
    catalog: _catalog(story),
  );
  return story;
}

Widget _box(String key, {double height = 40}) =>
    SizedBox(key: Key(key), width: 40, height: height);

/// A scene that holds a count of its own taps.
class _Counter extends StatefulWidget {
  const _Counter(this.name);

  final String name;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        reportCallback(context, widget.name)();
        setState(() => _count++);
      },
      child: Text('${widget.name} $_count'),
    ),
  );
}

List<Component> _catalog([_ExampleStory? story]) => [
  Component(
    name: 'Stub',
    path: 'Foundation',
    stories: [story ?? _ExampleStory()],
  ),
];

void main() {
  for (final name in _names) {
    testWidgets('the "$name" scenario draws its own scene and '
        'no other', (tester) async {
      await openScenario<_Scene>(tester, _story, name, catalog: _catalog());

      expect(tester.widget<_Scene>(find.byType(_Scene)).name, name);
      expect(find.byKey(_builderChild), findsNothing);
    });
  }

  testWidgets('the Example story itself draws its first '
      'scenario\'s scene', (tester) async {
    await openStory<_Scene>(tester, _story, catalog: _catalog());

    expect(tester.widget<_Scene>(find.byType(_Scene)).name, _names.first);
  });

  testWidgets('a scenario built outside the catalog app draws its own '
      'scene', (tester) async {
    final story = _ExampleStory();
    Component(name: 'Stub', path: 'Foundation', stories: [story]);

    await tester.pumpWidget(
      Builder(
        builder: (context) =>
            story.scenarios[1].buildWithConfig(context, const Config()),
      ),
    );

    expect(tester.widget<_Scene>(find.byType(_Scene)).name, _names[1]);
  });

  testWidgets('a scene scenario that is not an Example scenario draws its '
      'own scene through the example setup', (tester) async {
    final story = _ExampleStory(
      scenarios: [
        SceneScenario(name: 'Plain scene', scene: (_) => const _Scene('x')),
      ],
    );

    await openScenario<_Scene>(
      tester,
      _story,
      'Plain scene',
      catalog: _catalog(story),
    );

    expect(tester.widget<_Scene>(find.byType(_Scene)).name, 'x');
    expect(find.byKey(_builderChild), findsNothing);
  });

  testWidgets('an Example scenario is a scene scenario', (tester) async {
    final scenario = ExampleScenario<Widget, _NoArgs>(
      name: 'n',
      scene: (_) => const _Scene('n'),
    );

    expect(scenario, isA<SceneScenario<Widget, _NoArgs>>());
  });

  testWidgets('an Example scenario named "App type: use" reads "App type - '
      'use", so its page opens in a browser', (tester) async {
    final scenario = ExampleScenario<Widget, _NoArgs>(
      name: 'Chat: message sent',
      scene: (_) => const _Scene('n'),
    );

    expect(scenario.name, 'Chat - message sent');
  });

  testWidgets('a story with no example scenario throws a state '
      'error', (tester) async {
    final story = _ExampleStory(scenarios: [Scenario(name: 'Plain')]);
    Component(name: 'Stub', path: 'Foundation', stories: [story]);

    await tester.pumpWidget(
      Builder(
        builder: (context) =>
            story.scenarios.first.buildWithConfig(context, const Config()),
      ),
    );

    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets('a scene can report a callback', (tester) async {
    final story = _ExampleStory(
      scenarios: [
        ExampleScenario(
          name: _names.first,
          scene: (context) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: reportCallback(context, 'onTap'),
            child: const Text('tap'),
          ),
        ),
      ],
    );
    await openScenario<GestureDetector>(
      tester,
      _story,
      _names.first,
      catalog: _catalog(story),
    );
    expect(find.text('onTap called'), findsNothing);

    await tester.tap(find.text('tap'));
    await tester.pump();

    expect(find.text('onTap called'), findsOneWidget);
  });

  test('the examples of a page make one scenario, and each one that needs the '
      'whole stage follows it under its own name', () {
    final scenarios = exampleScenarios([
      _use('A - one'),
      _use('B - stage', needsWholeStage: true),
      _use('C - two'),
      _use('D - stage', needsWholeStage: true),
    ]);

    expect(
      [for (final scenario in scenarios) scenario.name],
      [realUsesScenarioName, 'B - stage', 'D - stage'],
    );
    expect(
      [
        for (final example in (scenarios.first as RealUsesScenario).examples)
          example.name,
      ],
      ['A - one', 'C - two'],
    );
  });

  test('examples that all need the whole stage make no shared scenario', () {
    final scenarios = exampleScenarios([
      _use('A - stage', needsWholeStage: true),
    ]);

    expect([for (final scenario in scenarios) scenario.name], ['A - stage']);
  });

  test('a page refuses no examples or a repeated name', () {
    expect(() => exampleScenarios(<_Example>[]), throwsAssertionError);
    expect(
      () => exampleScenarios([_use('A - one'), _use('A: one')]),
      throwsAssertionError,
    );
  });

  test('the shared scenario name is a single web path segment', () {
    expect(realUsesScenarioName, matches(RegExp(r'^[^:/]+$')));
  });

  testWidgets('the shared page draws every example in list order, each name '
      'under its scene', (tester) async {
    await _openRealUses(tester, [
      _use('A - one', scene: (_) => _box('one')),
      _use('B - two', scene: (_) => _box('two')),
    ]);

    final one = tester.getRect(find.byKey(const Key('one')));
    final two = tester.getRect(find.byKey(const Key('two')));
    final caption = tester.getRect(find.text('A - one'));
    expect(caption.top, greaterThanOrEqualTo(one.bottom));
    expect(two.top, greaterThanOrEqualTo(caption.bottom));
    expect(find.text('B - two'), findsOneWidget);
  });

  testWidgets('a scene on the shared page takes the stage width, keeps its own '
      'height, and one that expands stops at the stage height', (tester) async {
    await _openRealUses(tester, [
      _use('A - own height', scene: (_) => _box('own')),
      _use(
        'B - expands',
        scene: (_) => const SizedBox.expand(key: Key('full')),
      ),
    ]);

    final scenes = find.byKey(exampleSceneKey);
    final stage = tester.getSize(
      find
          .ancestor(
            of: find.byType(ExampleGallery),
            matching: find.byType(LayoutBuilder),
          )
          .first,
    );
    expect(tester.getSize(scenes.first), Size(stage.width, 40));
    expect(tester.getSize(scenes.last), stage);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the shared page scrolls vertically to its last '
      'example', (tester) async {
    await _openRealUses(tester, [
      for (var i = 0; i < 4; i++)
        _use('App $i - tall', scene: (_) => _box('tall $i', height: 500)),
    ]);
    final last = find.byKey(const Key('tall 3'));
    final top = tester.getTopLeft(last).dy;

    await tester.ensureVisible(last);
    await tester.pump();

    expect(tester.getTopLeft(last).dy, lessThan(top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a scene on the shared page keeps its state and its callback '
      'report to itself', (tester) async {
    await _openRealUses(tester, [
      _use('A - one', scene: (_) => const _Counter('one')),
      _use('B - two', scene: (_) => const _Counter('two')),
    ]);

    await tester.tap(find.text('two 0'));
    await tester.pump();

    expect(find.text('one 0'), findsOneWidget);
    expect(find.text('two 1'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(exampleSceneKey),
        matching: find.text('two called'),
      ),
      findsNothing,
    );
    final report = tester.getRect(find.text('two called'));
    expect(
      report.top,
      greaterThanOrEqualTo(tester.getRect(find.text('two 1')).bottom),
    );
    expect(report.bottom, lessThan(tester.getRect(find.text('B - two')).top));
  });

  testWidgets('the shared page does not overflow a 390 px window at 200% '
      'text', (tester) async {
    await _openRealUses(
      tester,
      [
        _use(
          'Banking - a transfer that failed and asks the reader to retry it',
          scene: (_) => const Text(
            'A long line of sample text that has to wrap at this width',
          ),
        ),
        _use('B - two', scene: (_) => _box('two')),
      ],
      toolbar: const {
        'viewport': {'name': 'mobile'},
        'text-scale': {'factor': '2.00'},
      },
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(exampleSceneKey).first).width,
      lessThanOrEqualTo(390),
    );
  });

  testWidgets('openScenario opens an example of the shared page by its name, '
      'alone', (tester) async {
    final story = _ExampleStory(
      scenarios: exampleScenarios([_use('A - one'), _use('B - two')]),
    );

    await openScenario<_Scene>(
      tester,
      _story,
      'B - two',
      catalog: _catalog(story),
    );

    expect(tester.widget<_Scene>(find.byType(_Scene)).name, 'B - two');
    expect(find.byKey(exampleSceneKey), findsOneWidget);
  });

  test('the examples of a story are those of the shared page, then those that '
      'stand alone', () {
    final story = _ExampleStory(
      scenarios: exampleScenarios([
        _use('A - stage', needsWholeStage: true),
        _use('B - one'),
        _use('C - two'),
      ]),
    );

    expect(
      [for (final example in storyExamples(story)) example.name],
      ['B - one', 'C - two', 'A - stage'],
    );
  });
}
