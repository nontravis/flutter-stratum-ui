import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/layout/column_layout.stories.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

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

const _plainScenario = 'Chat: a plain line';

List<Component> _plainCatalog() => [
  Component(name: 'Plain', path: 'Foundation', stories: [_PlainExampleStory()]),
];

NavigatorState _root(WidgetTester tester) =>
    Navigator.of(tester.element(find.byType(_Opener)), rootNavigator: true);

void main() {
  testWidgets('openStory fails on a knob the story does '
      'not have', (tester) async {
    await expectLater(
      openStory<StratumPlaceholderPage>(
        tester,
        _playground,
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
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('openLayoutScenario opens a layout page\'s Example '
      'scenario and finds its widget', (tester) async {
    await openLayoutScenario<ColumnLayout>(
      tester,
      ColumnLayoutComponent,
      'Banking: transfer receipt',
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
}
