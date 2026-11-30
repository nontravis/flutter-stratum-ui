import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/callback_report.dart';
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/knob_probe.dart';

const _stage = Size(390, 844);

/// Test-only story args with no knobs.
class _Args extends StoryArgs<SizedBox> {
  const _Args();

  @override
  List<Arg?> get list => const [];
}

/// Records the constraints its parent hands it.
class _ConstraintsProbe extends StatelessWidget {
  const _ConstraintsProbe({required this.onConstraints});

  final ValueChanged<BoxConstraints> onConstraints;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      onConstraints(constraints);
      return const SizedBox(width: 100, height: 40);
    },
  );
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = _stage;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    probeApp(
      child: SizedBox.fromSize(size: _stage, child: child),
    ),
  );
}

void main() {
  testWidgets('a framed component keeps its own size in the middle of the '
      'stage', (tester) async {
    const key = Key('component');
    await _pump(
      tester,
      const PlaygroundFrame(child: SizedBox(key: key, width: 100, height: 40)),
    );

    expect(tester.getSize(find.byKey(key)), const Size(100, 40));
    expect(tester.getCenter(find.byKey(key)), _stage.center(Offset.zero));
  });

  testWidgets('a filling setup hands the component the whole stage', (
    tester,
  ) async {
    BoxConstraints? seen;
    await _pump(
      tester,
      Builder(
        builder: (context) => fillingPlaygroundSetup(
          context,
          _ConstraintsProbe(onConstraints: (c) => seen = c),
          const _Args(),
        ),
      ),
    );

    expect(seen, BoxConstraints.tight(_stage));
  });

  testWidgets('a framed component stays put when the report line shows', (
    tester,
  ) async {
    const key = Key('component');
    await _pump(
      tester,
      Builder(
        builder: (context) => playgroundSetup(
          context,
          Builder(
            builder: (inner) => GestureDetector(
              key: key,
              behavior: HitTestBehavior.opaque,
              onTap: reportCallback(inner, 'onPressed'),
              child: const SizedBox(width: 100, height: 40),
            ),
          ),
          const _Args(),
        ),
      ),
    );
    final before = tester.getCenter(find.byKey(key));

    await tester.tap(find.byKey(key));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    expect(tester.getCenter(find.byKey(key)), before);
  });

  testWidgets('a framed component still reports its callbacks', (tester) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => playgroundSetup(
          context,
          Builder(
            builder: (inner) => GestureDetector(
              key: probePressKey,
              behavior: HitTestBehavior.opaque,
              onTap: reportCallback(inner, 'onPressed'),
              child: const SizedBox(width: 100, height: 40),
            ),
          ),
          const _Args(),
        ),
      ),
    );
    expect(find.text('onPressed called'), findsNothing);

    await tester.tap(find.byKey(probePressKey));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
  });
}
