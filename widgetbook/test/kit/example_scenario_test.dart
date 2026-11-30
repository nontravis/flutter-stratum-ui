import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_widgetbook/kit/callback_report.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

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
}
