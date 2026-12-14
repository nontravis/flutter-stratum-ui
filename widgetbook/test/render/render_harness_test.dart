import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_catalog_path.dart';
import 'render_cases.dart';
import 'render_harness.dart';

/// Story args of [_StubStory].
class _NoArgs extends StoryArgs<Widget> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

class _StubStory extends Story<Widget, _NoArgs> {
  _StubStory(
    String name,
    Widget Function(BuildContext) build, {
    super.scenarios,
  }) : super(
         name: name,
         args: const _NoArgs(),
         builder: (context, _) => build(context),
       );
}

Component _component(String name, Widget Function(BuildContext) build) =>
    Component(
      name: name,
      path: 'Foundation',
      stories: [_StubStory('Story', build)],
    );

RenderCase _storyCase(Component component) =>
    renderCases([component]).firstWhere((c) => c.kind == RenderKind.story);

Component _docsWith(Widget block) => Component(
  name: 'Docs stub',
  path: 'Foundation',
  docsBuilder: (_) => [WidgetDocBlock(block)],
  stories: [],
);

RenderCase _docsCase(Component component) =>
    renderCases([component]).firstWhere((c) => c.kind == RenderKind.docs);

Component _docsWithRun(
  void Function(BuildContext) run, {
  Widget Function(BuildContext, Widget)? host,
}) => _docsWith(UsageBox(RunUsage(code: 'run();', run: run, host: host)));

Component _withScenarios(List<String> names) => Component(
  name: 'Scenes',
  path: 'Foundation',
  stories: [
    _StubStory(
      'Story',
      (_) => const SizedBox(),
      scenarios: [
        for (final name in names) Scenario<Widget, _NoArgs>(name: name),
      ],
    ),
  ],
);

RenderCase _scenarioCase(Component component) =>
    renderCases([component]).firstWhere((c) => c.kind == RenderKind.scenario);

class _Throws extends StatelessWidget {
  const _Throws();

  @override
  Widget build(BuildContext context) => throw StateError('boom');
}

class _ThrowsLate extends StatefulWidget {
  const _ThrowsLate();

  @override
  State<_ThrowsLate> createState() => _ThrowsLateState();
}

class _ThrowsLateState extends State<_ThrowsLate> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 50), () => throw StateError('late'));
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

class _PushesRoute extends StatefulWidget {
  const _PushesRoute();

  @override
  State<_PushesRoute> createState() => _PushesRouteState();
}

class _PushesRouteState extends State<_PushesRoute> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        showDialog<void>(context: context, builder: (_) => const SizedBox()),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  testWidgets('passes on a story that renders', (tester) async {
    await expectOpens(
      tester,
      _storyCase(_component('Plain', (_) => const Text('hello'))),
    );
  });

  testWidgets('reports a throw in build', (tester) async {
    await expectLater(
      expectOpens(
        tester,
        _storyCase(_component('Throws', (_) => const _Throws())),
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('reports a throw raised after the first frame', (tester) async {
    // A timer's uncaught error reaches the test framework, not the tester, so
    // catch it where the framework would fail the test.
    final reported = <FlutterErrorDetails>[];
    final original = reportTestException;
    reportTestException = (details, _) => reported.add(details);
    try {
      await expectOpens(
        tester,
        _storyCase(_component('Late', (_) => const _ThrowsLate())),
      );
    } finally {
      reportTestException = original;
    }

    expect(reported.map((d) => d.exception), [isA<StateError>()]);
  });

  testWidgets('taps each Run button once', (tester) async {
    var taps = 0;

    await expectOpens(tester, _docsCase(_docsWithRun((_) => taps++)));

    expect(taps, 1);
  });

  testWidgets('reports a throw raised by tapping a Run button', (tester) async {
    final docs = _docsWithRun((_) => throw StateError('run'));

    await expectLater(
      expectOpens(tester, _docsCase(docs)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('reports a Run button that no tap can reach', (tester) async {
    final docs = _docsWithRun(
      (_) {},
      host: (_, button) => Stack(
        children: [
          button,
          Positioned.fill(child: ModalBarrier(dismissible: false)),
        ],
      ),
    );

    await expectLater(
      expectOpens(tester, _docsCase(docs)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('reports a Run example the page draws no button for', (
    tester,
  ) async {
    final docs = _docsWithRun((_) {}, host: (_, _) => const SizedBox());

    await expectLater(
      expectOpens(tester, _docsCase(docs)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('reports a scenario whose route does not resolve', (
    tester,
  ) async {
    final scenes = _withScenarios(['Left / Right']);

    await expectLater(
      expectOpens(tester, _scenarioCase(scenes)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('reports a toolbar value that does not decode', (tester) async {
    final component = _component('Plain', (_) => const Text('hello'));

    await expectLater(
      openCatalogPath(
        tester,
        _storyCase(component).route,
        toolbar: {
          'locale': {'name': 'xx'},
        },
        catalog: [component],
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('opens a Docs page at phone width', (tester) async {
    final docs = _docsWith(
      const Row(
        children: [
          SizedBox(width: 200, height: 20),
          SizedBox(width: 200, height: 20),
        ],
      ),
    );

    await expectLater(
      expectOpens(tester, _docsCase(docs)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('reports a layout overflow', (tester) async {
    await expectLater(
      expectOpens(
        tester,
        _storyCase(
          _component(
            'Overflow',
            (_) => const Row(
              children: [
                SizedBox(width: 300, height: 20),
                SizedBox(width: 300, height: 20),
              ],
            ),
          ),
        ),
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('reports a route left on the root navigator', (tester) async {
    await expectLater(
      expectOpens(
        tester,
        _storyCase(_component('Route', (_) => const _PushesRoute())),
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  test('renderCases yields one case per story, scenario, and component docs '
      'page, and none for a browser-only page', () {
    final withScenarios = Component(
      name: 'Two',
      path: 'Foundation',
      stories: [
        _StubStory(
          'Story',
          (_) => const SizedBox(),
          scenarios: [
            Scenario<Widget, _NoArgs>(name: 'A'),
            Scenario<Widget, _NoArgs>(name: 'B'),
          ],
        ),
      ],
    );
    final webView = Component(
      name: 'Web view',
      path: 'Utility',
      stories: [_StubStory('Story', (_) => const SizedBox())],
    );

    expect(
      [
        for (final c in renderCases([withScenarios, webView]))
          (c.kind, c.label),
      ],
      [
        (RenderKind.story, 'Foundation/Two/Story'),
        (RenderKind.scenario, 'Foundation/Two/Story/A'),
        (RenderKind.scenario, 'Foundation/Two/Story/B'),
        (RenderKind.docs, 'Foundation/Two/Docs'),
      ],
    );
  });
}
