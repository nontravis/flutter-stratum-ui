import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:stratum_ui_widgetbook/components.g.dart' show components;
import 'package:stratum_ui_widgetbook/kit/custom_size_presets.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/catalog_pages.dart';
import '../support/open_catalog_path.dart';
import 'knob_driver.dart';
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
    super.setup,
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

/// Draws a box that animates without end.
class _Loops extends StatefulWidget {
  const _Loops();

  @override
  State<_Loops> createState() => _LoopsState();
}

class _LoopsState extends State<_Loops> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _controller,
    child: const SizedBox(width: 10, height: 10),
  );
}

/// Rests until the wait a load has before its spinner shows is over.
class _LoopsLate extends StatefulWidget {
  const _LoopsLate();

  @override
  State<_LoopsLate> createState() => _LoopsLateState();
}

class _LoopsLateState extends State<_LoopsLate> {
  bool _isLate = false;
  late final Timer _wait;

  @override
  void initState() {
    super.initState();
    _wait = Timer(
      const Duration(milliseconds: 300),
      () => setState(() => _isLate = true),
    );
  }

  @override
  void dispose() {
    _wait.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _isLate ? const _Loops() : const SizedBox(width: 10, height: 10);
}

/// A page whose one Accessibility scenario, named [scenario], draws [scene].
Component _accessibilityPage(
  String path,
  String name,
  Widget scene, {
  String scenario = 'Default',
}) => Component(
  name: name,
  path: path,
  stories: [
    _StubStory(
      StoryNames.accessibility,
      (_) => scene,
      scenarios: [Scenario<Widget, _NoArgs>(name: scenario)],
    ),
  ],
);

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

/// Story args of [_KnobStory]: one bool knob named `on`.
class _OnArgs extends StoryArgs<Widget> {
  _OnArgs();

  final on = BoolArg(false, name: 'on');

  @override
  List<Arg?> get list => [on];
}

class _KnobStory extends Story<Widget, _OnArgs> {
  _KnobStory()
    : super(
        name: 'Story',
        args: _OnArgs(),
        builder: (context, args) => Text(args.on.value ? 'is on' : 'is off'),
      );
}

final _knobStory = _KnobStory();
final _knobComponent = Component(
  name: 'Knobbed',
  path: 'Foundation',
  stories: [_knobStory],
);
final _knobPath = renderCases([_knobComponent])
    .firstWhere((c) => c.kind == RenderKind.story)
    .route;

/// Story args of a [_playground]: the knobs it is given.
class _ListArgs extends StoryArgs<Widget> {
  _ListArgs(this.knobs);

  final List<Arg> knobs;

  @override
  List<Arg?> get list => knobs;
}

class _ListStory extends Story<Widget, _ListArgs> {
  _ListStory(List<Arg> knobs, Widget Function(BuildContext) build)
    : super(
        name: 'Playground',
        args: _ListArgs(knobs),
        builder: (context, _) => build(context),
      );
}

/// A component whose one story is a Playground over [knobs], drawn by [build].
Component _playground(List<Arg> knobs, Widget Function(BuildContext) build) =>
    Component(
      name: 'Driven',
      path: 'Foundation',
      stories: [_ListStory(knobs, build)],
    );

int _one(BuildContext _) => 1;

/// Matches a [TestFailure] whose message holds [text].
Matcher _failureWith(String text) => isA<TestFailure>().having(
  (failure) => failure.message,
  'message',
  contains(text),
);

/// A picture whose load never completes.
class _NeverImage extends ImageProvider<_NeverImage> {
  @override
  Future<_NeverImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _NeverImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: Completer<ui.Codec>().future,
    scale: 1,
  );
}

/// A component with the shared size props that draws nothing.
class _SizedStub extends StratumStatelessWidget {
  const _SizedStub({super.customWidth, super.customHeight});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A sized page's Playground: a `size` knob and [knobs], drawn by [build].
Component _sizedPlayground(
  List<Arg> knobs,
  Widget Function(BuildContext) build, {
  String? path,
  bool fill = false,
}) => Component(
  name: 'Sized',
  path: path ?? CatalogSection.display.label,
  stories: [
    _ListStory([
      NullableEnumArg<WidgetSize>(
        null,
        name: 'size',
        values: const [WidgetSize.small, WidgetSize.large],
      ),
      ...knobs,
    ], (context) => PlaygroundFrame(fill: fill, child: build(context))),
  ],
);

/// A page whose Example story draws one scene per entry of [scenes], by name.
Component _exampleScenes(Map<String, WidgetBuilder> scenes) => Component(
  name: 'Examples',
  path: 'Foundation',
  stories: [
    _StubStory(
      StoryNames.example,
      (_) => const SizedBox(),
      setup: exampleSetup,
      scenarios: [
        for (final MapEntry(:key, :value) in scenes.entries)
          ExampleScenario<Widget, _NoArgs>(name: key, scene: value),
      ],
    ),
  ],
);

/// A 40 px square with nothing drawn and [label] as its semantics label.
Widget _labelled(String label) => Semantics(
  label: label,
  container: true,
  child: const SizedBox(width: 40, height: 40),
);

RenderCase _exampleCase(Component component, String labelEnd) =>
    renderCases([component]).firstWhere(
      (c) => c.kind == RenderKind.scenario && c.label.endsWith(labelEnd),
    );

/// A page of [section] whose Playground draws [frame].
Component _framedPlayground(
  String section,
  PlaygroundFrame frame, {
  String name = 'Framed',
}) => Component(
  name: name,
  path: section,
  stories: [_StubStory(StoryNames.playground, (_) => frame)],
);

/// Opens [page]'s Playground and checks its frame against the page table, the
/// way [expectOpens] does for a page it does not skip.
Future<void> _expectFrame(WidgetTester tester, Component page) async {
  await openCatalogPath(tester, _storyCase(page).route, catalog: [page]);
  expectPlaygroundFrame(tester, page);
}

void main() {
  testWidgets('an open with a knob in the route draws the story with that '
      'knob value', (tester) async {
    await openCatalogPath(
      tester,
      _knobPath,
      knobs: {'on': 'true'},
      catalog: [_knobComponent],
    );

    expect(find.text('is on'), findsOneWidget);
  });

  testWidgets('an open fails when a knob value does not decode to itself', (
    tester,
  ) async {
    await expectLater(
      openCatalogPath(
        tester,
        _knobPath,
        knobs: {'on': 'maybe'},
        catalog: [_knobComponent],
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('an open puts every knob back when the test ends', (
    tester,
  ) async {
    final arg = _knobStory.args.on;
    // Teardowns run last in, first out: this one runs after the open's reset.
    addTearDown(() => expect(arg.value, arg.initialValue));

    await openCatalogPath(
      tester,
      _knobPath,
      knobs: {'on': 'true'},
      catalog: [_knobComponent],
    );

    expect(arg.value, isTrue);
  });

  testWidgets('picking an arg value redraws the story in place', (
    tester,
  ) async {
    await openCatalogPath(tester, _knobPath, catalog: [_knobComponent]);
    // ignore: invalid_use_of_internal_member, the app element is the one that must stay.
    final app = tester.element(find.byType(WidgetbookApp));
    expect(find.text('is off'), findsOneWidget);

    await pickArg(tester, _knobStory.args.on, true);

    expect(find.text('is on'), findsOneWidget);
    // ignore: invalid_use_of_internal_member, the app element is the one that must stay.
    expect(tester.element(find.byType(WidgetbookApp)), same(app));
  });

  testWidgets('the knob driver fails when one preset throws', (tester) async {
    final knob = PresetArg<int>(
      const Preset('Fine', _one),
      name: 'size',
      values: [
        const Preset('Fine', _one),
        Preset('Boom', (_) => throw StateError('boom')),
      ],
    );
    final component = _playground([
      knob,
    ], (context) => Text('${knob.value.build(context)}'));

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('the knob driver fails when a bool value throws', (tester) async {
    final knob = BoolArg(false, name: 'on');
    final component = _playground([
      knob,
    ], (_) => knob.value ? const _Throws() : const SizedBox());

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('the knob driver fails when a value pushes a root route', (
    tester,
  ) async {
    final knob = BoolArg(false, name: 'on');
    final component = _playground([
      knob,
    ], (_) => knob.value ? const _PushesRoute() : const SizedBox());

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('the knob driver leaves every knob at its default', (
    tester,
  ) async {
    // Both start on true, so the last value each is tried with (false) is not
    // its default: only the driver's reset puts it back.
    final first = BoolArg(true, name: 'first');
    final second = BoolArg(true, name: 'second');
    final drawn = <(bool, bool)>{};
    final component = _playground([first, second], (_) {
      drawn.add((first.value, second.value));
      return const SizedBox();
    });

    await expectOpens(tester, _storyCase(component));

    expect(drawn, {(true, true), (false, true), (true, false)});
    expect([first.value, second.value], [true, true]);
  });

  testWidgets('an arg of an unknown field type fails the driver', (
    tester,
  ) async {
    final component = _playground([
      IterableArg<int>([1], name: 'many', values: [1, 2]),
    ], (_) => const SizedBox());

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(isA<StateError>()),
    );
  });

  testWidgets('the custom size check fails when a preset does not reach the '
      'component', (tester) async {
    final width = presetKnob<double>('customWidth', customSizePresets([40]));
    final height = presetKnob<double>('customHeight', customSizePresets([40]));
    // Reads the height preset but drops the width one.
    final component = _sizedPlayground([
      width,
      height,
    ], (context) => _SizedStub(customHeight: height.value.build(context)));

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(_failureWith('customWidth = 40')),
    );
  });

  testWidgets('the custom size check fails when a sized Playground lacks the '
      'width knob', (tester) async {
    final height = presetKnob<double>('customHeight', customSizePresets([40]));
    final component = _sizedPlayground([
      height,
    ], (context) => _SizedStub(customHeight: height.value.build(context)));

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(_failureWith('custom size knobs held')),
    );
  });

  testWidgets('the custom size check reaches a Layout primitives page', (
    tester,
  ) async {
    final side = presetKnob<double>('customSize', customSizePresets([40]));
    final component = _sizedPlayground(
      [side],
      (_) => const SizedBox(width: 10, height: 10),
      path: CatalogFolder.layoutPrimitives,
      fill: true,
    );

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(_failureWith('custom size knobs held')),
    );
  });

  testWidgets('the custom size check passes when both presets reach the '
      'component', (tester) async {
    final width = presetKnob<double>('customWidth', customSizePresets([40]));
    final height = presetKnob<double>('customHeight', customSizePresets([40]));
    final component = _sizedPlayground([width, height], (context) {
      return _SizedStub(
        customWidth: width.value.build(context),
        customHeight: height.value.build(context),
      );
    });

    await expectOpens(tester, _storyCase(component));
  });

  testWidgets('the custom size check fails when a mark-side preset reaches '
      'the width', (tester) async {
    final side = presetKnob<double>('customSize', customSizePresets([40]));
    // Steps sets an inner mark's side, so its width must stay null.
    final component = Component(
      name: 'Steps',
      path: CatalogSection.display.label,
      stories: [
        _ListStory(
          [
            NullableEnumArg<WidgetSize>(
              null,
              name: 'size',
              values: const [WidgetSize.small, WidgetSize.large],
            ),
            side,
          ],
          (context) {
            final value = side.value.build(context);
            return PlaygroundFrame(
              child: _SizedStub(customWidth: value, customHeight: value),
            );
          },
        ),
      ],
    );

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(_failureWith('customSize = 40')),
    );
  });

  test('every page the custom size tables name is a current catalog page', () {
    final pages = {for (final page in components) page.fullPath};

    expect(customSizeTablePaths.difference(pages), isEmpty);
  });

  test('every page the harness tables name is a current catalog page', () {
    final pages = {for (final page in components) page.fullPath};
    final named = {
      ...harnessTablePaths,
      ...loopingPagePaths,
      ...browserOnlyPagePaths,
    };

    expect(named.difference(pages), isEmpty);
  });

  test('knobValues lists a slider by its minimum and maximum', () {
    final arg = IntArg(
      3,
      name: 'count',
      style: const SliderIntArgStyle(min: 1, max: 5, divisions: 4),
    );

    expect(knobValues(arg), [1, 5]);
  });

  test('knobValues adds null for a nullable knob', () {
    final arg = NullableEnumArg<WidgetSize>(
      null,
      name: 'size',
      values: const [WidgetSize.small, WidgetSize.large],
    );

    expect(knobValues(arg), [WidgetSize.small, WidgetSize.large, null]);
  });

  test('knobValues gives a text knob one long sample', () {
    final values = knobValues(StringArg('', name: 'label'));

    expect(values, hasLength(1));
    expect((values.single! as String).length, greaterThan(40));
  });

  test('knobValues leaves a knob with no known valid range unlisted', () {
    final args = <Arg<Object?>>[
      IntArg(1, name: 'count'),
      DoubleArg(1, name: 'ratio'),
      ColorArg(const Color(0xFF000000), name: 'color'),
      DurationArg(Duration.zero, name: 'wait'),
      DateTimeArg(DateTime(2020), name: 'day'),
    ];

    for (final arg in args) {
      expect(knobValues(arg), isEmpty, reason: arg.name);
    }
  });

  testWidgets('the English pass fails on Thai text in the scene', (
    tester,
  ) async {
    final page = _exampleScenes({'Greeting': (_) => const Text('สวัสดี')});

    await expectLater(
      expectOpens(
        tester,
        _exampleCase(page, 'in English, dark, right to left'),
      ),
      throwsA(
        isA<TestFailure>().having(
          (e) => e.message,
          'message',
          contains('the English scene shows Thai text'),
        ),
      ),
    );
  });

  testWidgets('the Thai pass fails when the scene shows no Thai text', (
    tester,
  ) async {
    final page = _exampleScenes({'Greeting': (_) => const Text('Hello')});

    await expectLater(
      expectOpens(tester, _exampleCase(page, 'in Thai')),
      throwsA(
        isA<TestFailure>().having(
          (e) => e.message,
          'message',
          contains('the Thai scene shows no Thai text'),
        ),
      ),
    );
  });

  testWidgets('the Thai pass passes a scene that shows Thai text', (
    tester,
  ) async {
    final page = _exampleScenes({'Greeting': (_) => const Text('สวัสดี')});

    await expectOpens(tester, _exampleCase(page, 'in Thai'));
  });

  testWidgets('the Thai pass checks each scene of the shared page', (
    tester,
  ) async {
    final page = Component(
      name: 'Examples',
      path: 'Foundation',
      stories: [
        _StubStory(
          StoryNames.example,
          (_) => const SizedBox(),
          setup: exampleSetup,
          scenarios: exampleScenarios<Widget, _NoArgs>([
            ExampleScenario(
              name: 'A - thai',
              scene: (_) => const Text('สวัสดี'),
            ),
            ExampleScenario(
              name: 'B - english',
              scene: (_) => const Text('Hello'),
            ),
          ]),
        ),
      ],
    );

    await expectLater(
      expectOpens(tester, _exampleCase(page, 'in Thai')),
      throwsA(
        isA<TestFailure>().having(
          (e) => e.message,
          'message',
          contains('the Thai scene shows no Thai text'),
        ),
      ),
    );
  });

  testWidgets('the English pass fails when the page draws no Example scene', (
    tester,
  ) async {
    final base = _storyCase(_component('Plain', (_) => const Text('hello')));
    final c = RenderCase(
      component: base.component,
      kind: base.kind,
      story: base.story,
      route: base.route,
      label: base.label,
      expectsNoThai: true,
    );

    await expectLater(
      expectOpens(tester, c),
      throwsA(
        isA<TestFailure>().having(
          (e) => e.message,
          'message',
          contains('draws no Example scene'),
        ),
      ),
    );
  });

  test('the toolbar passes open each Example scenario twice more', () {
    final page = _exampleScenes({
      'First': (_) => const SizedBox(),
      'Second': (_) => const SizedBox(),
    });
    final other = Component(
      name: 'Other',
      path: 'Foundation',
      stories: [
        _StubStory(
          'Story',
          (_) => const SizedBox(),
          scenarios: [Scenario<Widget, _NoArgs>(name: 'Left')],
        ),
      ],
    );

    expect(
      [
        for (final c in renderCases([page, other]))
          if (c.kind == RenderKind.scenario) c.label,
      ],
      [
        'Foundation/Examples/Example/First',
        'Foundation/Examples/Example/First at 2.00x text in Thai',
        'Foundation/Examples/Example/First at 2.00x text in English, dark, '
            'right to left',
        'Foundation/Examples/Example/Second',
        'Foundation/Examples/Example/Second at 2.00x text in Thai',
        'Foundation/Examples/Example/Second at 2.00x text in English, dark, '
            'right to left',
        'Foundation/Other/Story/Left',
      ],
    );
  });

  test('a recipe scenario of a primitive page opens at base and in English, '
      'dark, right to left, with no Thai pass', () {
    final page = Component(
      name: 'ColumnLayout',
      path: CatalogFolder.layoutPrimitives,
      stories: [
        _StubStory(
          StoryNames.example,
          (_) => const SizedBox(),
          setup: exampleSetup,
          scenarios: [
            ExampleScenario<Widget, _NoArgs>(
              name: 'Food delivery: order',
              scene: (_) => const SizedBox(),
            ),
            for (final name in StoryNames.recipeScenarios)
              ExampleScenario<Widget, _NoArgs>(
                name: name,
                scene: (_) => const SizedBox(),
              ),
          ],
        ),
      ],
    );
    final labels = [
      for (final c in renderCases([page]))
        if (c.kind == RenderKind.scenario) c.label,
    ];
    const root = 'Foundation/Layout primitives/ColumnLayout/Example';

    expect(labels.where((label) => label.endsWith('in Thai')), [
      '$root/Food delivery - order at 2.00x text in Thai',
    ]);
    for (final name in StoryNames.recipeScenarios) {
      expect(labels.where((label) => label.contains(name)), [
        '$root/$name',
        '$root/$name at 2.00x text in English, dark, right to left',
      ]);
    }
  });

  test('the Variants story of a primitive page opens at large text in Thai, '
      'and in English, dark, right to left', () {
    final page = Component(
      name: 'ColumnLayout',
      path: CatalogFolder.layoutPrimitives,
      stories: [_StubStory(StoryNames.variants, (_) => const SizedBox())],
    );
    const root = 'Foundation/Layout primitives/ColumnLayout/Variants';

    expect(
      [
        for (final c in renderCases([page]))
          if (c.kind == RenderKind.story) c.label,
      ],
      [
        root,
        '$root at 2.00x text in Thai',
        '$root at 2.00x text in English, dark, right to left',
      ],
    );
  });

  testWidgets('the dark right-to-left pass reaches the scene', (tester) async {
    final page = _exampleScenes({
      'Probe': (context) => Text(
        '${Directionality.of(context).name} '
        '${Theme.of(context).brightness.name} '
        '${MediaQuery.textScalerOf(context).scale(10)}',
      ),
    });
    final c = _exampleCase(page, 'in English, dark, right to left');

    await expectOpens(tester, c);

    expect(
      find.descendant(
        of: find.byKey(exampleSceneKey),
        matching: find.text('rtl dark 20.0'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the rest check fails on an Accessibility scene that keeps '
      'animating', (tester) async {
    final page = _accessibilityPage('Foundation', 'Busy', const _Loops());

    await expectLater(
      expectOpens(tester, _scenarioCase(page)),
      throwsA(_failureWith('a frame is still scheduled')),
    );
  });

  testWidgets('the rest check lets a page that loops on purpose keep '
      'animating', (tester) async {
    final page = _accessibilityPage(
      CatalogFolder.loading,
      'Spinner',
      const _Loops(),
      scenario: StoryNames.contrastAndLabels,
    );

    await expectOpens(tester, _scenarioCase(page));
  });

  testWidgets('the rest check fails a scenario of a looping page that does '
      'not loop on purpose', (tester) async {
    final page = _accessibilityPage(
      CatalogFolder.loading,
      'Spinner',
      const _Loops(),
      scenario: StoryNames.reducedMotion,
    );

    await expectLater(
      expectOpens(tester, _scenarioCase(page)),
      throwsA(_failureWith('a frame is still scheduled')),
    );
  });

  testWidgets('the rest check fails a looping-table scenario that comes to '
      'rest', (tester) async {
    final page = _accessibilityPage(
      CatalogFolder.loading,
      'Spinner',
      const Text('hello'),
      scenario: StoryNames.contrastAndLabels,
    );

    await expectLater(
      expectOpens(tester, _scenarioCase(page)),
      throwsA(_failureWith('remove it from the looping table')),
    );
  });

  testWidgets('the rest check lets a page that loops on purpose start to '
      'animate late', (tester) async {
    final page = _accessibilityPage(
      CatalogFolder.loading,
      'Spinner',
      const _LoopsLate(),
      scenario: StoryNames.contrastAndLabels,
    );

    await expectOpens(tester, _scenarioCase(page));
  });

  testWidgets('the rest check fails on an Accessibility scene that starts to '
      'animate late and never stops', (tester) async {
    final page = _accessibilityPage('Foundation', 'Late', const _LoopsLate());

    await expectLater(
      expectOpens(tester, _scenarioCase(page)),
      throwsA(_failureWith('a frame is still scheduled')),
    );
  });

  testWidgets('the rest check passes an Accessibility scene that stops', (
    tester,
  ) async {
    final page = _accessibilityPage('Foundation', 'Still', const Text('hello'));

    await expectOpens(tester, _scenarioCase(page));
  });

  testWidgets('the frame check fails when a hug page fills the stage', (
    tester,
  ) async {
    final page = _framedPlayground(
      CatalogSection.display.label,
      const PlaygroundFrame(fill: true, child: SizedBox(width: 10, height: 10)),
    );

    await expectLater(
      expectOpens(tester, _storyCase(page)),
      throwsA(_failureWith('the page table says false')),
    );
  });

  testWidgets('the frame check fails when a fill page does not fill', (
    tester,
  ) async {
    final page = _framedPlayground(
      CatalogSection.layout.label,
      const PlaygroundFrame(child: SizedBox(width: 10, height: 10)),
      name: 'PageLayout',
    );

    await expectLater(
      expectOpens(tester, _storyCase(page)),
      throwsA(_failureWith('the page table says true')),
    );
  });

  testWidgets('the page table says a Layout primitives folder page fills the '
      'stage', (tester) async {
    final page = _framedPlayground(
      CatalogFolder.layoutPrimitives,
      const PlaygroundFrame(fill: true, child: SizedBox(width: 10, height: 10)),
    );

    await _expectFrame(tester, page);
  });

  testWidgets('the frame check reaches a Layout primitives page', (
    tester,
  ) async {
    final page = _framedPlayground(
      CatalogFolder.layoutPrimitives,
      const PlaygroundFrame(child: SizedBox(width: 10, height: 10)),
    );

    await expectLater(
      expectOpens(tester, _storyCase(page)),
      throwsA(_failureWith('the page table says true')),
    );
  });

  testWidgets('the page table says PageLayout fills the stage', (tester) async {
    final page = _framedPlayground(
      CatalogSection.layout.label,
      const PlaygroundFrame(fill: true, child: SizedBox(width: 10, height: 10)),
      name: 'PageLayout',
    );

    await _expectFrame(tester, page);
  });

  testWidgets('the page table says CardLayout hugs', (tester) async {
    final page = _framedPlayground(
      CatalogSection.layout.label,
      const PlaygroundFrame(fill: true, child: SizedBox(width: 10, height: 10)),
      name: 'CardLayout',
    );

    await expectLater(
      _expectFrame(tester, page),
      throwsA(_failureWith('the page table says false')),
    );
  });

  testWidgets('the frame check fails when a hug Playground is not centered', (
    tester,
  ) async {
    final page = _framedPlayground(
      CatalogSection.display.label,
      const PlaygroundFrame(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 10, height: 10),
      ),
    );

    await expectLater(
      expectOpens(tester, _storyCase(page)),
      throwsA(_failureWith('off center by')),
    );
  });

  testWidgets('the frame check fails on a Playground with two frames', (
    tester,
  ) async {
    final page = Component(
      name: 'Framed',
      path: CatalogSection.display.label,
      stories: [
        _StubStory(
          StoryNames.playground,
          (_) => const Column(
            children: [
              PlaygroundFrame(child: SizedBox()),
              PlaygroundFrame(child: SizedBox()),
            ],
          ),
        ),
      ],
    );

    await expectLater(
      expectOpens(tester, _storyCase(page)),
      throwsA(_failureWith('does not draw exactly one frame')),
    );
  });

  testWidgets('the frame check fails when a chip stretches itself', (
    tester,
  ) async {
    final page = Component(
      name: 'Counter',
      path: CatalogFolder.badgesAndTags,
      stories: [
        _StubStory(
          StoryNames.playground,
          (_) => const PlaygroundFrame(child: SizedBox(width: 30, height: 30)),
        ),
      ],
    );

    await expectLater(
      expectOpens(tester, _storyCase(page)),
      throwsA(_failureWith('chip height')),
    );
  });

  testWidgets('the frame check passes a Playground centered at its size', (
    tester,
  ) async {
    final page = _framedPlayground(
      CatalogSection.display.label,
      const PlaygroundFrame(child: SizedBox(width: 10, height: 10)),
    );

    await expectOpens(tester, _storyCase(page));
  });

  testWidgets('passes on a story that renders', (tester) async {
    await expectOpens(
      tester,
      _storyCase(_component('Plain', (_) => const Text('hello'))),
    );
  });

  testWidgets('reports a picture that is still loading at the wait bound', (
    tester,
  ) async {
    final component = _component(
      'Never loads',
      (_) => Image(image: _NeverImage()),
    );

    await expectLater(
      expectOpens(tester, _storyCase(component)),
      throwsA(_failureWith('pictures still loading')),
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

  testWidgets('the Thai pass passes a scene whose only Thai is a semantics '
      'label', (tester) async {
    final page = _exampleScenes({'Mute': (_) => _labelled('ปิดเสียง')});

    await expectOpens(tester, _exampleCase(page, 'in Thai'));
  });

  testWidgets('the English pass fails a scene whose only Thai is a semantics '
      'label', (tester) async {
    final page = _exampleScenes({'Mute': (_) => _labelled('ปิดเสียง')});

    await expectLater(
      expectOpens(
        tester,
        _exampleCase(page, 'in English, dark, right to left'),
      ),
      throwsA(
        isA<TestFailure>().having(
          (e) => e.message,
          'message',
          contains('the English scene shows Thai text'),
        ),
      ),
    );
  });

  testWidgets('the language passes ignore a Thai label drawn outside the '
      'scene', (tester) async {
    final page = _exampleScenes({
      'Mute': (_) => SizedBox(
        width: 100,
        height: 40,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Text('Mute'),
            Positioned(top: 200, child: _labelled('ปิดเสียง')),
          ],
        ),
      ),
    });

    await expectOpens(
      tester,
      _exampleCase(page, 'in English, dark, right to left'),
    );
    await expectLater(
      expectOpens(tester, _exampleCase(page, 'in Thai')),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('the scene copy holds a label in the scene\'s right and bottom '
      'half at a device pixel ratio of 3', (tester) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: KeyedSubtree(
            key: exampleSceneKey,
            child: SizedBox(
              width: 600,
              height: 400,
              child: Stack(
                children: [
                  Positioned(left: 400, top: 300, child: _labelled('ปิดเสียง')),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final copy = readSceneCopy(tester, find.byKey(exampleSceneKey));
    handle.dispose();
    expect(copy, ['ปิดเสียง']);
  });

  // An overlay component's Example draws in an overlay entry over the scene,
  // so a label whose center lies over the scene counts as its copy.
  testWidgets('the scene copy holds a label an overlay entry draws over the '
      'scene and none it draws beside it', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (_) => Align(
                alignment: Alignment.topLeft,
                child: KeyedSubtree(
                  key: exampleSceneKey,
                  child: const SizedBox(
                    width: 600,
                    height: 400,
                    child: Text('Mute'),
                  ),
                ),
              ),
            ),
            OverlayEntry(
              builder: (_) =>
                  Positioned(left: 280, top: 180, child: _labelled('ปิดเสียง')),
            ),
            OverlayEntry(
              builder: (_) => Positioned(
                left: 700,
                top: 500,
                child: _labelled('เปิดเสียง'),
              ),
            ),
          ],
        ),
      ),
    );

    final copy = readSceneCopy(tester, find.byKey(exampleSceneKey));
    handle.dispose();
    expect(copy, contains('ปิดเสียง'));
    expect(copy, isNot(contains('เปิดเสียง')));
  });
}
