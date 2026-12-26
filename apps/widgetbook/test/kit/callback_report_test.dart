import 'package:material_ui/material_ui.dart';
import 'package:stratum_ui_widgetbook/kit/callback_report.dart';
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/knob_probe.dart';

/// Test-only story args whose one value tells two [playgroundSetup] keys
/// apart.
class _Args extends StoryArgs<KnobProbe> {
  _Args(bool on) : _on = BoolArg(on, name: 'on');

  final BoolArg _on;

  @override
  List<Arg?> get list => [_on];
}

/// A probe wired to report its callbacks, built under [playgroundSetup].
Widget _story(BuildContext context, _Args args) => playgroundSetup(
  context,
  Builder(
    builder: (inner) => KnobProbe(
      onPressed: reportCallback(inner, 'onPressed'),
      onChanged: reportValue<String>(inner, 'onChanged'),
    ),
  ),
  args,
);

void main() {
  testWidgets('a tap reports onPressed called', (tester) async {
    await tester.pumpWidget(
      probeApp(
        child: Builder(builder: (context) => _story(context, _Args(true))),
      ),
    );
    expect(find.byType(CallbackReport), findsOneWidget);
    expect(find.textContaining('called'), findsNothing);

    await tester.tap(find.byKey(probePressKey));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
  });

  testWidgets('a change callback reports by its name', (tester) async {
    await tester.pumpWidget(
      probeApp(
        child: Builder(builder: (context) => _story(context, _Args(true))),
      ),
    );

    await tester.tap(find.byKey(probeChangeKey));
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    expect(find.text('onPressed called'), findsNothing);
  });

  for (final pinned in const [false, true]) {
    testWidgets('one tap that calls two callbacks shows both in call order, '
        'and the next tap replaces them, ${pinned ? '' : 'not '}pinned', (
      tester,
    ) async {
      await tester.pumpWidget(
        probeApp(
          child: SizedBox(
            height: 300,
            child: CallbackReport(
              pinned: pinned,
              child: Builder(
                builder: (inner) {
                  final pressed = reportCallback(inner, 'onPressed');
                  final changed = reportValue<bool>(inner, 'onChanged');
                  return Column(
                    children: [
                      TextButton(
                        onPressed: () {
                          changed(true);
                          pressed();
                          changed(false);
                        },
                        child: const Text('both'),
                      ),
                      TextButton(
                        onPressed: reportCallback(inner, 'onClose'),
                        child: const Text('close'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('both'));
      await tester.pump();

      expect(find.text('onChanged called'), findsOneWidget);
      expect(find.text('onPressed called'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('onChanged called')).dy,
        lessThan(tester.getTopLeft(find.text('onPressed called')).dy),
      );

      await tester.tap(find.text('close'));
      await tester.pump();

      expect(find.text('onClose called'), findsOneWidget);
      expect(find.textContaining('called'), findsOneWidget);
    });
  }

  testWidgets("playgroundSetup still resets the story's state "
      'on a knob change', (tester) async {
    Widget app(_Args args) =>
        probeApp(child: Builder(builder: (context) => _story(context, args)));

    await tester.pumpWidget(app(_Args(true)));
    await tester.tap(find.byKey(probeBumpKey));
    await tester.tap(find.byKey(probePressKey));
    await tester.pump();
    expect(find.text('count 1'), findsOneWidget);
    expect(find.text('onPressed called'), findsOneWidget);

    await tester.pumpWidget(app(_Args(false)));

    expect(find.text('count 0'), findsOneWidget);
    expect(find.text('onPressed called'), findsOneWidget);
  });

  testWidgets('a callback made before a knob change still reports '
      'after it', (tester) async {
    late VoidCallback made;
    Widget app(_Args args) => probeApp(
      child: Builder(
        builder: (context) => playgroundSetup(
          context,
          Builder(
            builder: (inner) {
              made = reportCallback(inner, 'onPressed');
              return const SizedBox.shrink();
            },
          ),
          args,
        ),
      ),
    );

    await tester.pumpWidget(app(_Args(true)));
    final before = made;
    await tester.pumpWidget(app(_Args(false)));

    before();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('onPressed called'), findsOneWidget);
  });

  testWidgets('reporting without playgroundSetup fails loudly', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      probeApp(
        child: Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(
      () => CallbackReport.report(context, 'onPressed'),
      throwsAssertionError,
    );
  });

  testWidgets('the report passes a bounded height to a story '
      'that needs one', (tester) async {
    await tester.pumpWidget(
      probeApp(
        child: SizedBox(
          height: 300,
          child: Builder(
            builder: (context) =>
                CallbackReport(child: ListView(children: const [Text('row')])),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('the report lays out under an unbounded '
      'height', (tester) async {
    await tester.pumpWidget(
      probeApp(
        child: SingleChildScrollView(
          child: Builder(
            builder: (context) => const CallbackReport(child: Text('row')),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('row'), findsOneWidget);
  });

  testWidgets('the report gives a narrow scene the stage\'s full '
      'width', (tester) async {
    await tester.pumpWidget(
      probeApp(
        child: SizedBox(
          width: 400,
          height: 300,
          child: Builder(
            builder: (context) => const CallbackReport(
              child: SizedBox(key: Key('scene'), height: 20, child: Text('a')),
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('scene'))).width, 400);
    expect(tester.getSize(find.byKey(const Key('scene'))).height, 20);
  });
}
