import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/placeholder_page/placeholder_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/placeholder_page.stories.dart';
import 'package:stratum_ui_widgetbook/kit/accessibility_scenarios.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/layout/column_layout.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'catalog_theme.dart';
import 'open_story.dart';

final _playground =
    '${CatalogSection.feedback.label}/Placeholder page/Playground';
const _opener = 'Foundation/Opener/OpenerStory';
const _openKey = Key('open-dialog');
const _dialogKey = Key('dialog-body');

/// Story args of [_OpenerStory].
class _NoArgs extends StoryArgs<_Opener> {
  const _NoArgs();

  @override
  List<Arg?> get list => const [];
}

/// A story whose button opens a dialog, on the root navigator or not.
class _OpenerStory extends Story<_Opener, _NoArgs> {
  _OpenerStory({required bool useRootNavigator})
    : super(
        name: 'OpenerStory',
        args: const _NoArgs(),
        builder: (_, _) => _Opener(useRootNavigator: useRootNavigator),
      );
}

class _Opener extends StatelessWidget {
  const _Opener({required this.useRootNavigator});

  final bool useRootNavigator;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      key: _openKey,
      onPressed: () => unawaited(
        showDialog<void>(
          context: context,
          useRootNavigator: useRootNavigator,
          builder: (_) => const SizedBox(key: _dialogKey),
        ),
      ),
      child: const Text('open'),
    );
  }
}

List<Component> _catalog({required bool useRootNavigator}) => [
  Component(
    name: 'Opener',
    path: 'Foundation',
    stories: [_OpenerStory(useRootNavigator: useRootNavigator)],
  ),
];

/// Story args of [_PlainExampleStory].
class _NoSceneArgs extends StoryArgs<Widget> {
  const _NoSceneArgs();

  @override
  List<Arg?> get list => const [];
}

/// An Example story whose one scene is a bare text: no layout of its own.
class _PlainExampleStory extends Story<Widget, _NoSceneArgs> {
  _PlainExampleStory()
    : super(
        name: 'Example',
        args: const _NoSceneArgs(),
        setup: exampleSetup,
        builder: (_, _) => const SizedBox.shrink(),
        scenarios: [
          ExampleScenario(
            name: _plainScenario,
            scene: (_) => const Text('plain'),
          ),
        ],
      );
}

const _plainScenario = 'Chat - a plain line';

List<Component> _plainCatalog() => [
  Component(name: 'Plain', path: 'Foundation', stories: [_PlainExampleStory()]),
];

/// A story that draws [child] as is.
class _ChildStory extends Story<Widget, _NoSceneArgs> {
  _ChildStory(Widget child)
    : super(
        name: 'ChildStory',
        args: const _NoSceneArgs(),
        builder: (_, _) => child,
      );
}

const _childPath = 'Foundation/Child/ChildStory';

List<Component> _childCatalog(Widget child) => [
  Component(name: 'Child', path: 'Foundation', stories: [_ChildStory(child)]),
];

/// Grows from 0 to 100 wide in half a second, then rests.
class _Growing extends StatelessWidget {
  const _Growing();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 100),
    duration: const Duration(milliseconds: 500),
    builder: (_, width, _) => Align(
      alignment: Alignment.topLeft,
      child: SizedBox(key: _growKey, width: width, height: 10),
    ),
  );
}

const _growKey = Key('growing');

/// Shows [_timerDoneKey] once a zero-length timer fires, with no frame
/// scheduled before it does.
class _AfterTimer extends StatefulWidget {
  const _AfterTimer();

  @override
  State<_AfterTimer> createState() => _AfterTimerState();
}

class _AfterTimerState extends State<_AfterTimer> {
  var _isDone = false;

  @override
  void initState() {
    super.initState();
    Timer(Duration.zero, () {
      if (mounted) setState(() => _isDone = true);
    });
  }

  @override
  Widget build(BuildContext context) =>
      _isDone ? const SizedBox(key: _timerDoneKey) : const SizedBox.shrink();
}

const _timerDoneKey = Key('timer done');

NavigatorState _root(WidgetTester tester) =>
    Navigator.of(tester.element(find.byType(_Opener)), rootNavigator: true);

const _knobPath = 'Foundation/Knob/KnobStory';

/// Story args of [_KnobStory]: one preset knob named `label`.
class _KnobArgs extends StoryArgs<_KnobProbe> {
  _KnobArgs()
    : label = presetKnob<String>('label', [
        Preset('A', (_) => 'A'),
        Preset('B', (_) => 'B'),
        Preset('Throws', (_) => throw StateError('preset Throws')),
        Preset('Root', (_) => 'Root'),
      ]);

  final PresetArg<String> label;

  @override
  List<Arg?> get list => [label];
}

/// A story that shows the picked preset of its `label` knob.
class _KnobStory extends Story<_KnobProbe, _KnobArgs> {
  _KnobStory()
    : super(
        name: 'KnobStory',
        args: _KnobArgs(),
        builder: (context, args) =>
            _KnobProbe(args.label.value.build(context)!),
      );
}

/// Shows [value]; for `Root`, also opens a dialog on the root navigator.
class _KnobProbe extends StatefulWidget {
  const _KnobProbe(this.value);

  final String value;

  @override
  State<_KnobProbe> createState() => _KnobProbeState();
}

class _KnobProbeState extends State<_KnobProbe> {
  @override
  void initState() {
    super.initState();
    if (widget.value != 'Root') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        showDialog<void>(
          context: context,
          useRootNavigator: true,
          builder: (_) => const SizedBox(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Text(widget.value);
}

List<Component> _knobCatalog() => [
  Component(name: 'Knob', path: 'Foundation', stories: [_KnobStory()]),
];

void main() {
  testWidgets('openStory opens a story whose animation loops without '
      'end', (tester) async {
    await openStory<CircularProgressIndicator>(
      tester,
      _childPath,
      catalog: _childCatalog(const CircularProgressIndicator()),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('openStory settles a story whose animation ends', (tester) async {
    await openStory<_Growing>(
      tester,
      _childPath,
      catalog: _childCatalog(const _Growing()),
    );

    expect(tester.getSize(find.byKey(_growKey)).width, 100);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('openStory lets a story\'s timer fire when no frame is '
      'scheduled', (tester) async {
    await openStory<_AfterTimer>(
      tester,
      _childPath,
      catalog: _childCatalog(const _AfterTimer()),
    );

    expect(find.byKey(_timerDoneKey), findsOneWidget);
  });

  testWidgets('openStory fails on a knob the story does '
      'not have', (tester) async {
    await expectLater(
      openStory<StratumPlaceholderPage>(
        tester,
        _playground,
        catalog: [StratumPlaceholderPageComponent],
        knobs: {'titel': 'Title'},
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('openStory fails on a preset value the '
      'knob does not offer', (tester) async {
    await expectLater(
      openStory<StratumPlaceholderPage>(
        tester,
        _playground,
        catalog: [StratumPlaceholderPageComponent],
        knobs: {'title': 'No such preset'},
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('openStory fails on a toolbar addon or '
      'value it does not know', (tester) async {
    await expectLater(
      openStory<StratumPlaceholderPage>(
        tester,
        _playground,
        catalog: [StratumPlaceholderPageComponent],
        toolbar: {
          'no-such-addon': {'name': 'x'},
        },
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('openStory accepts a knob and a toolbar '
      'value that decode', (tester) async {
    await openStory<StratumPlaceholderPage>(
      tester,
      _playground,
      catalog: [StratumPlaceholderPageComponent],
      knobs: {'title': 'Title'},
      toolbar: {
        'locale': {'name': 'th'},
      },
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('openScenario fails on a scenario the story does '
      'not have', (tester) async {
    await expectLater(
      openScenario<StratumPlaceholderPage>(
        tester,
        '${CatalogSection.feedback.label}/Placeholder page/Example',
        'Nope',
        catalog: [StratumPlaceholderPageComponent],
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('openLayoutScenario opens a layout page\'s Example '
      'scenario and finds its widget', (tester) async {
    await openLayoutScenario<ColumnLayout>(
      tester,
      ColumnLayoutComponent,
      'Banking - transfer receipt',
    );

    expect(find.byType(ColumnLayout), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('openScenario fails when the widget shows only outside the '
      'scene, in the frame around it', (tester) async {
    await expectLater(
      openScenario<ColumnLayout>(
        tester,
        'Foundation/Plain/Example',
        _plainScenario,
        catalog: _plainCatalog(),
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('a story that opens a dialog on the root '
      'navigator fails the test', (tester) async {
    await openStory<_Opener>(
      tester,
      _opener,
      catalog: _catalog(useRootNavigator: true),
    );
    final root = _root(tester);

    await tester.tap(find.byKey(_openKey));
    await tester.pumpAndSettle();

    expect(
      tester.takeException(),
      isA<TestFailure>().having(
        (f) => f.message,
        'message',
        allOf(contains(_opener), contains('useRootNavigator: false')),
      ),
    );
    root.pop();
    await tester.pumpAndSettle();
  });

  testWidgets('a story that opens a dialog with '
      'useRootNavigator: false passes the root route guard', (tester) async {
    await openStory<_Opener>(
      tester,
      _opener,
      catalog: _catalog(useRootNavigator: false),
    );

    await tester.tap(find.byKey(_openKey));
    await tester.pumpAndSettle();

    expect(find.byKey(_dialogKey), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pickKnob shows the picked preset', (tester) async {
    await openStory<_KnobProbe>(tester, _knobPath, catalog: _knobCatalog());

    await pickKnob(tester, 'label', 'B');

    expect(
      find.descendant(of: find.byType(_KnobProbe), matching: find.text('B')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('pickKnob fails on a preset the knob does not offer', (
    tester,
  ) async {
    await openStory<_KnobProbe>(tester, _knobPath, catalog: _knobCatalog());

    await expectLater(
      () => pickKnob(tester, 'label', 'No such preset'),
      throwsA(
        isA<TestFailure>().having(
          (f) => f.message,
          'message',
          contains('pickKnob: knob "label"'),
        ),
      ),
    );
  });

  testWidgets('a preset picked in place that throws reports its error', (
    tester,
  ) async {
    await openStory<_KnobProbe>(tester, _knobPath, catalog: _knobCatalog());

    await pickKnob(tester, 'label', 'Throws');

    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets('a preset picked in place that opens a dialog on the root '
      'navigator fails the test', (tester) async {
    await openStory<_KnobProbe>(tester, _knobPath, catalog: _knobCatalog());

    await pickKnob(tester, 'label', 'Root');

    expect(
      tester.takeException(),
      isA<TestFailure>().having(
        (f) => f.message,
        'message',
        allOf(contains(_knobPath), contains('useRootNavigator: false')),
      ),
    );
    Navigator.of(
      tester.element(find.byType(_KnobProbe)),
      rootNavigator: true,
    ).pop();
    await tester.pumpAndSettle();
  });

  testWidgets('openAccessibilityScenario opens the page on a catalog of that '
      'page alone', (tester) async {
    await openAccessibilityScenario<Builder>(
      tester,
      StratumPlaceholderPageComponent,
      StoryNames.accessibilityScenarios.first,
    );

    final state = WidgetbookState.of(
      tester.element(find.byKey(accessibilitySceneKey)),
    );
    expect(state.config.components, [StratumPlaceholderPageComponent]);
  });

  test(
    'loadDefaultThemeSet returns the one set it parsed for the file',
    () async {
      expect(
        identical(await loadDefaultThemeSet(), await loadDefaultThemeSet()),
        isTrue,
      );
    },
  );
}
