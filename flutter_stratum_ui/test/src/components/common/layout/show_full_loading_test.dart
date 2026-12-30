import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/loading_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_full_loading.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/show_alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_stratum_theme.dart';
import '../fakes/toast_surface.dart';

const _delay = Duration(milliseconds: 300);
const _minimum = Duration(milliseconds: 500);

/// The page a test opens the loading from: a button, a field, and counters.
class _Probe {
  final field = FocusNode();
  int taps = 0;
  int keys = 0;
  int scrolls = 0;
}

late BuildContext _context;

Widget _page(_Probe probe) => Scaffold(
  body: Builder(
    builder: (context) {
      _context = context;
      return Column(
        children: [
          TextField(focusNode: probe.field),
          TextButton(onPressed: () => probe.taps++, child: const Text('Pay')),
          Expanded(
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (_) {
                probe.scrolls++;
                return false;
              },
              child: ListView(
                children: [for (var i = 0; i < 40; i++) Text('Row $i')],
              ),
            ),
          ),
        ],
      );
    },
  ),
);

Future<_Probe> _pumpApp(
  WidgetTester tester, {
  Widget Function(_Probe probe)? home,
  bool reduceMotion = false,
}) async {
  final probe = _Probe();
  addTearDown(probe.field.dispose);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyK): () => probe.keys++,
          const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
              probe.keys++,
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              probe.keys++,
        },
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: StratumToastHost(child: child!),
          ),
        ),
      ),
      home: home?.call(probe) ?? _page(probe),
    ),
  );
  return probe;
}

/// Replaces every page, so each open layer is removed and never popped. The
/// new page takes over as the caller of later calls.
void _removeAllPages() => Navigator.of(_context).pushAndRemoveUntil(
  MaterialPageRoute<void>(
    builder: (context) {
      _context = context;
      return const Scaffold(body: Text('Signed out'));
    },
  ),
  (_) => false,
);

/// What the future of one call has done.
class _Outcome<T> {
  new(Future<T> future) {
    unawaited(
      future.then(
        (value) {
          this.value = value;
          isDone = true;
        },
        onError: (Object error, StackTrace stack) {
          this.error = error;
          this.stack = stack;
          isDone = true;
        },
      ),
    );
  }

  T? value;
  Object? error;
  StackTrace? stack;
  bool isDone = false;
}

_Outcome<T> _show<T>(
  Completer<T> task, {
  String? label,
  bool showLabel = true,
  bool inverse = false,
  bool useRootNavigator = true,
}) => _Outcome(
  showFullLoading<T>(
    _context,
    task: task.future,
    label: label,
    showLabel: showLabel,
    inverse: inverse,
    useRootNavigator: useRootNavigator,
  ),
);

Finder get _spinner => find.byType(StratumSpinnerIndeterminate);

/// How opaque the layer that draws [label] is.
double _opacityOf(WidgetTester tester, String label) => tester
    .widget<FadeTransition>(
      find
          .ancestor(of: find.text(label), matching: find.byType(FadeTransition))
          .first,
    )
    .opacity
    .value;

/// Passes the wait before the look, then lets the layer build and fade in.
Future<void> _appear(WidgetTester tester) async {
  await tester.pump(_delay);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

/// Passes the minimum and every fade.
Future<void> _leave(WidgetTester tester) async {
  await tester.pump(_minimum);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('returns the value of the task and uncovers the app', (
    tester,
  ) async {
    final probe = await _pumpApp(tester);
    final task = Completer<String>();
    final outcome = _show(task);
    await _appear(tester);

    task.complete('paid');
    await _leave(tester);

    expect(outcome.value, 'paid');
    expect(_spinner, findsNothing);
    await tester.tap(find.text('Pay'));
    expect(probe.taps, 1);
  });

  testWidgets('throws the error of the task with its stack trace, once', (
    tester,
  ) async {
    await _pumpApp(tester);
    final task = Completer<void>();
    final outcome = _show(task);
    await _appear(tester);
    final error = StateError('no');
    final stack = StackTrace.current;

    task.completeError(error, stack);
    await _leave(tester);

    expect(outcome.error, same(error));
    expect(outcome.stack.toString(), stack.toString());
    expect(tester.takeException(), isNull);
  });

  testWidgets('refuses a tap, a key, Esc, and system back from the first '
      'frame, and takes them again after', (tester) async {
    final probe = await _pumpApp(tester);
    final task = Completer<void>();
    final outcome = _show(task);
    await tester.pump();

    await tester.tap(find.text('Pay'), warnIfMissed: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.binding.handlePopRoute();
    await _appear(tester);

    expect(probe.taps, 0);
    expect(probe.keys, 0);
    expect(_spinner, findsOneWidget);
    expect(outcome.isDone, isFalse);

    task.complete();
    await _leave(tester);
    await tester.tap(find.text('Pay'));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    expect(probe.taps, 1);
    expect(probe.keys, 1);
  });

  testWidgets('stops a drag that is under way', (tester) async {
    final probe = await _pumpApp(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await gesture.moveBy(const Offset(0, -50));
    await tester.pump();
    final before = probe.scrolls;
    final task = Completer<void>();
    _show(task);
    await tester.pump();

    await gesture.moveBy(const Offset(0, -100));
    await tester.pump();

    expect(before, greaterThan(0));
    expect(probe.scrolls, before);
    await gesture.up();
    task.complete();
    await _leave(tester);
  });

  testWidgets('draws and speaks nothing for 300 ms', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpApp(tester);
    final task = Completer<void>();
    _show(task);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 299));

    expect(_spinner, findsNothing);
    expect(find.bySemanticsLabel('Loading'), findsNothing);
    expect(find.semantics.byLabel('Pay'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();

    expect(_spinner, findsOneWidget);
    expect(find.text('Loading'), findsOneWidget);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    task.complete();
    await _leave(tester);
    handle.dispose();
  });

  testWidgets('a task that ends before the look draws nothing and leaves no '
      'timer', (tester) async {
    final probe = await _pumpApp(tester);
    probe.field.requestFocus();
    await tester.pump();
    final task = Completer<int>();
    final outcome = _show(task);
    await tester.pump(const Duration(milliseconds: 200));

    task.complete(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(outcome.value, 1);
    expect(_spinner, findsNothing);
    expect(find.byType(LoadingLayer), findsNothing);
    expect(probe.field.hasPrimaryFocus, isTrue);
  });

  testWidgets('a task that ended before the call gives its value at once', (
    tester,
  ) async {
    await _pumpApp(tester);
    final outcome = _Outcome(
      showFullLoading(_context, task: Future.syncValue(7)),
    );
    await tester.pump();

    expect(outcome.value, 7);
    expect(_spinner, findsNothing);
  });

  testWidgets('a look that shows stays 500 ms', (tester) async {
    await _pumpApp(tester);
    final task = Completer<void>();
    final outcome = _show(task);
    await tester.pump(_delay);
    await tester.pump();
    task.complete();
    await tester.pump(const Duration(milliseconds: 499));

    expect(outcome.isDone, isFalse);
    expect(_spinner, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1));

    expect(outcome.isDone, isTrue);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(_spinner, findsNothing);
  });

  testWidgets('gives focus back to the field that held it', (tester) async {
    final probe = await _pumpApp(tester);
    probe.field.requestFocus();
    await tester.pump();
    final task = Completer<void>();
    _show(task);
    await tester.pump();
    await tester.pump();

    expect(probe.field.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);

    await _appear(tester);
    task.complete();
    await _leave(tester);

    expect(probe.field.hasPrimaryFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('a custom label is drawn and spoken, and a hidden label is '
      'only spoken', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpApp(tester);
    final first = Completer<void>();
    _show(first, label: 'Paying');
    await _appear(tester);

    expect(find.text('Paying'), findsOneWidget);
    expect(find.bySemanticsLabel('Paying'), findsOneWidget);
    first.complete();
    await _leave(tester);

    final second = Completer<void>();
    _show(second, label: 'Saving', showLabel: false);
    await _appear(tester);

    expect(find.text('Saving'), findsNothing);
    expect(find.bySemanticsLabel('Saving'), findsOneWidget);
    second.complete();
    await _leave(tester);
    handle.dispose();
  });

  testWidgets('inverse takes the light wash', (tester) async {
    await _pumpApp(tester);
    final task = Completer<void>();
    _show(task, inverse: true);
    await _appear(tester);

    final layer = tester.widget<LoadingLayer>(find.byType(LoadingLayer));
    expect(layer.inverse, isTrue);
    expect(
      layer.wash,
      LoadingLayer.washOf(
        tester.element(find.byType(LoadingLayer)).theme,
        inverse: true,
      ),
    );
    task.complete();
    await _leave(tester);
  });

  for (final olderEndsFirst in [true, false]) {
    testWidgets('of two calls only the newest draws, with the '
        '${olderEndsFirst ? 'older' : 'newest'} ending first', (tester) async {
      final probe = await _pumpApp(tester);
      final older = Completer<String>();
      final newer = Completer<String>();
      final olderOutcome = _show(older, label: 'Older');
      await _appear(tester);
      final newerOutcome = _show(newer, label: 'Newer');
      await _appear(tester);

      expect(find.text('Newer'), findsOneWidget);
      expect(find.text('Older'), findsNothing);
      expect(_spinner, findsOneWidget);

      (olderEndsFirst ? older : newer).complete('first');
      await _leave(tester);

      expect((olderEndsFirst ? olderOutcome : newerOutcome).value, 'first');
      expect((olderEndsFirst ? newerOutcome : olderOutcome).isDone, isFalse);
      expect(find.text(olderEndsFirst ? 'Newer' : 'Older'), findsOneWidget);
      await tester.tap(find.text('Pay'), warnIfMissed: false);
      expect(probe.taps, 0);

      (olderEndsFirst ? newer : older).complete('second');
      await _leave(tester);

      expect((olderEndsFirst ? newerOutcome : olderOutcome).value, 'second');
      expect(_spinner, findsNothing);
    });
  }

  testWidgets('an older layer stays until the newer call has waited 300 ms', (
    tester,
  ) async {
    await _pumpApp(tester);
    final older = Completer<void>();
    final newer = Completer<void>();
    _show(older, label: 'Older');
    await _appear(tester);
    _show(newer, label: 'Newer');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 299));

    expect(find.text('Older'), findsOneWidget);
    expect(find.text('Newer'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Older'), findsNothing);
    expect(find.text('Newer'), findsOneWidget);
    older.complete();
    newer.complete();
    await _leave(tester);
  });

  testWidgets('a second task that ends inside 300 ms leaves the layer as it '
      'is', (tester) async {
    await _pumpApp(tester);
    final older = Completer<void>();
    final newer = Completer<void>();
    _show(older, label: 'Older');
    await _appear(tester);
    final layer = tester.state(find.byType(LoadingLayer));
    final outcome = _show(newer, label: 'Newer');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(_opacityOf(tester, 'Older'), 1);
    newer.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(outcome.isDone, isTrue);
    expect(tester.state(find.byType(LoadingLayer)), same(layer));
    expect(find.text('Older'), findsOneWidget);
    expect(find.text('Newer'), findsNothing);
    older.complete();
    await _leave(tester);
  });

  testWidgets('the drawn layer stays after its task ends until the waiting '
      'call is due', (tester) async {
    await _pumpApp(tester);
    final older = Completer<void>();
    final newer = Completer<void>();
    final outcome = _show(older, label: 'Older');
    await _appear(tester);
    await tester.pump(_minimum);
    _show(newer, label: 'Newer');
    await tester.pump();

    older.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 299));

    expect(outcome.isDone, isTrue);
    expect(_opacityOf(tester, 'Older'), 1);
    expect(find.text('Newer'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Older'), findsNothing);
    expect(find.text('Newer'), findsOneWidget);
    newer.complete();
    await _leave(tester);
    expect(_spinner, findsNothing);
  });

  testWidgets('a call made while the layer serves its 500 ms keeps one layer '
      'in view, and the older call still returns on time', (tester) async {
    await _pumpApp(tester);
    final older = Completer<void>();
    final newer = Completer<void>();
    final outcome = _show(older, label: 'Older');
    await tester.pump(_delay);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    older.complete();
    await tester.pump(const Duration(milliseconds: 200));
    _show(newer, label: 'Newer');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(outcome.isDone, isTrue);
    await tester.pump(const Duration(milliseconds: 99));
    expect(_opacityOf(tester, 'Older'), 1);
    expect(find.text('Newer'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();

    expect(find.text('Newer'), findsOneWidget);
    newer.complete();
    await _leave(tester);
    expect(_spinner, findsNothing);
  });

  testWidgets('a waiting call that ends before it is due takes the held layer '
      'with it, unseen', (tester) async {
    final probe = await _pumpApp(tester);
    probe.field.requestFocus();
    await tester.pump();
    final older = Completer<void>();
    final newer = Completer<void>();
    _show(older, label: 'Older');
    await _appear(tester);
    await tester.pump(_minimum);
    final outcome = _show(newer, label: 'Newer');
    await tester.pump();
    older.complete();
    await tester.pump(const Duration(milliseconds: 100));

    newer.complete();
    await tester.pump();

    expect(outcome.isDone, isTrue);
    expect(find.text('Newer'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(LoadingLayer), findsNothing);
    expect(probe.field.hasPrimaryFocus, isTrue);
  });

  testWidgets('a covered call still returns no sooner than 500 ms after its '
      'first draw', (tester) async {
    await _pumpApp(tester);
    final older = Completer<void>();
    final newer = Completer<void>();
    final outcome = _show(older);
    await tester.pump(_delay);
    await tester.pump();
    _show(newer);
    await tester.pump();

    older.complete();
    await tester.pump(const Duration(milliseconds: 499));
    expect(outcome.isDone, isFalse);

    await tester.pump(const Duration(milliseconds: 1));
    expect(outcome.isDone, isTrue);
    newer.complete();
    await _leave(tester);
  });

  testWidgets('calls on two navigators each draw their own layer', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      home: (probe) => Navigator(
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => _page(probe)),
      ),
    );
    final root = Completer<void>();
    final nested = Completer<void>();
    final context = _context;
    _show(root, label: 'Root');
    await _appear(tester);
    _context = context;
    _show(nested, label: 'Nested', useRootNavigator: false);
    await _appear(tester);

    expect(find.text('Root'), findsOneWidget);
    expect(find.text('Nested'), findsOneWidget);
    nested.complete();
    root.complete();
    await _leave(tester);
  });

  testWidgets('a task that ends under a dialog removes only its own layer', (
    tester,
  ) async {
    await _pumpApp(tester);
    final task = Completer<int>();
    final outcome = _show(task);
    await _appear(tester);
    showDialog<void>(
      context: _context,
      builder: (_) => const Text('Session ended'),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    task.complete(1);
    await _leave(tester);

    expect(outcome.value, 1);
    expect(find.text('Session ended'), findsOneWidget);
    expect(find.byType(LoadingLayer), findsNothing);
  });

  testWidgets('a layer the app pops returns the value at once, and pops '
      'nothing else', (tester) async {
    await _pumpApp(tester);
    final task = Completer<int>();
    final outcome = _show(task);
    await _appear(tester);

    task.complete(1);
    await tester.pump();
    expect(outcome.isDone, isFalse);
    Navigator.of(_context).pop();
    await tester.pump();

    expect(outcome.value, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pay'), findsOneWidget);
  });

  testWidgets('a layer goes with the page the app removes under it', (
    tester,
  ) async {
    final pages = ValueNotifier(['home', 'pay']);
    addTearDown(pages.dispose);
    await _pumpApp(
      tester,
      home: (probe) => ValueListenableBuilder(
        valueListenable: pages,
        builder: (context, names, _) => Navigator(
          pages: [
            for (final name in names)
              MaterialPage<void>(
                key: ValueKey(name),
                child: name == names.first ? const Text('Home') : _page(probe),
              ),
          ],
          onDidRemovePage: (_) {},
        ),
      ),
    );
    final task = Completer<int>();
    final outcome = _show(task, useRootNavigator: false);
    await _appear(tester);

    pages.value = ['home'];
    await tester.pumpAndSettle();

    expect(find.byType(LoadingLayer), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(outcome.isDone, isFalse);

    task.complete(1);
    await tester.pump();

    expect(outcome.value, 1);
  });

  for (final fails in [false, true]) {
    testWidgets('a call whose layer the app removed still gives the '
        '${fails ? 'error' : 'value'} of its task', (tester) async {
      await _pumpApp(tester);
      final task = Completer<int>();
      final outcome = _show(task);
      await _appear(tester);
      _removeAllPages();
      await tester.pumpAndSettle();
      final error = StateError('no');

      fails ? task.completeError(error) : task.complete(1);
      await _leave(tester);

      expect(outcome.value, fails ? null : 1);
      expect(outcome.error, fails ? same(error) : isNull);
    });
  }

  testWidgets('the end of a call whose layer the app removed draws no waiting '
      'call early', (tester) async {
    await _pumpApp(tester);
    final removed = Completer<void>();
    final waiting = Completer<void>();
    final outcome = _show(removed, label: 'Removed');
    await _appear(tester);
    _removeAllPages();
    await tester.pumpAndSettle();
    _show(waiting, label: 'Waiting');
    await tester.pump();

    removed.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 299));

    expect(outcome.isDone, isTrue);
    expect(outcome.error, isNull);
    expect(find.text('Waiting'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text('Waiting'), findsOneWidget);
    waiting.complete();
    await _leave(tester);
  });

  testWidgets('the older layer comes back when the newer call ends under a '
      'dialog', (tester) async {
    await _pumpApp(tester);
    final older = Completer<void>();
    final newer = Completer<void>();
    _show(older, label: 'Older');
    await _appear(tester);
    _show(newer, label: 'Newer');
    await _appear(tester);
    showDialog<void>(
      context: _context,
      builder: (_) => const Text('Session ended'),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    newer.complete();
    await _leave(tester);

    expect(find.text('Newer'), findsNothing);
    expect(_opacityOf(tester, 'Older'), 1);
    older.complete();
    await _leave(tester);
    expect(find.byType(LoadingLayer), findsNothing);
    expect(find.text('Session ended'), findsOneWidget);
  });

  testWidgets('a layer covers an open modal', (tester) async {
    await _pumpApp(tester);
    var taps = 0;
    unawaited(
      showCenterModal<void>(
        _context,
        builder: (_) => ModalLayout(
          body: TextButton(
            onPressed: () => taps++,
            child: const Text('Inside'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final task = Completer<void>();
    _show(task);
    await _appear(tester);

    await tester.tap(find.text('Inside'), warnIfMissed: false);

    expect(taps, 0);
    task.complete();
    await _leave(tester);
    await tester.tap(find.text('Inside'));
    expect(taps, 1);
  });

  testWidgets('a toast above the layer still takes a tap', (tester) async {
    await _pumpApp(tester);
    var undone = 0;
    final task = Completer<void>();
    _show(task);
    await _appear(tester);
    _context.showToast(
      message: 'Saved',
      primaryButton: StratumButton(label: 'Undo', onPressed: () => undone++),
    );
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(seconds: 1));

    expect(undone, 1);
    task.complete();
    await _leave(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  for (final nested in [false, true]) {
    testWidgets('a call that draws nothing moves no showing toast, over a '
        'page on ${nested ? 'a nested' : 'its own'} navigator', (tester) async {
      Widget page(BuildContext context) => PageLayout(
        body: Builder(
          builder: (context) {
            _context = context;
            return const SizedBox.expand();
          },
        ),
        footer: const SizedBox(height: 60, child: Text('footer')),
      );
      await _pumpApp(
        tester,
        home: (_) => nested
            ? Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(builder: page),
              )
            : Builder(builder: page),
      );
      _context.showToast(
        message: 'Saved',
        placement: const StratumToastPlacement.float(
          StratumToastCorner.bottomStart,
        ),
      );
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final before = tester.getRect(toastSurface('Saved'));
      final task = Completer<void>();
      final next = Completer<void>();
      final context = _context;
      unawaited(
        showFullLoading(context, task: task.future).then((_) {
          if (context.mounted) {
            return showFullLoading(context, task: next.future);
          }
        }),
      );

      for (var frame = 0; frame < 2; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.getRect(toastSurface('Saved')), before);
      }
      task.complete();
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.getRect(toastSurface('Saved')), before);
      }
      next.complete();
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.getRect(toastSurface('Saved')), before);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }

  for (final alert in [false, true]) {
    testWidgets('the notice shortcut reaches a toast above a loading '
        '${alert ? 'alert' : 'layer'}, and no key reaches the app', (
      tester,
    ) async {
      final probe = await _pumpApp(tester);
      var undone = 0;
      final task = Completer<void>();
      if (alert) {
        unawaited(
          showAlertModal<void>(
            _context,
            builder: (_) => StratumAlertModal(
              title: 'Delete this file?',
              description: 'You cannot undo this.',
              loading: true,
              primaryButton: StratumButton(label: 'Delete', onPressed: () {}),
            ),
          ),
        );
      } else {
        _show(task);
      }
      await _appear(tester);
      _context.showToast(
        message: 'Saved',
        primaryButton: StratumButton(label: 'Undo', onPressed: () => undone++),
      );
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(undone, 1);
      expect(probe.keys, 0);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }

  testWidgets('tabbing out of a toast reached over the layer presses nothing '
      'under it', (tester) async {
    final probe = await _pumpApp(tester);
    final task = Completer<void>();
    _show(task);
    await _appear(tester);
    _context.showToast(
      message: 'Saved',
      primaryButton: StratumButton(label: 'Undo', onPressed: () {}),
    );
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    for (final backward in [false, true]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      await tester.pump();
      if (backward) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      for (var press = 0; press < 5; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      if (backward) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      }
    }

    expect(probe.keys, 0);
    expect(probe.taps, 0);
    task.complete();
    await _leave(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the layer reads the theme of the caller', (tester) async {
    final theme = fakeStratumTheme(hover: const Color(0x33123456));
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: StratumThemeApplication(
          themes: StratumThemeSet(light: theme),
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) {
              _context = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    final task = Completer<void>();
    _show(task);
    await _appear(tester);

    final seen = StratumThemeApplication.of(
      tester.element(find.byType(LoadingLayer)),
    );
    expect(tester.takeException(), isNull);
    expect(seen, same(theme));
    task.complete();
    await _leave(tester);
  });

  testWidgets('useRootNavigator false covers the nearest navigator only', (
    tester,
  ) async {
    var outside = 0;
    await _pumpApp(
      tester,
      home: (probe) => Column(
        children: [
          TextButton(onPressed: () => outside++, child: const Text('Outside')),
          Expanded(
            child: Navigator(
              onGenerateRoute: (_) =>
                  MaterialPageRoute<void>(builder: (_) => _page(probe)),
            ),
          ),
        ],
      ),
    );
    final task = Completer<void>();
    _show(task, useRootNavigator: false);
    await _appear(tester);

    await tester.tap(find.text('Outside'));
    await tester.tap(find.text('Pay'), warnIfMissed: false);

    expect(outside, 1);
    expect(
      tester.getRect(find.byType(LoadingLayer)),
      tester.getRect(find.byType(Navigator).last),
    );
    task.complete();
    await _leave(tester);
  });

  testWidgets('reduced motion still fades the layer in and keeps the spinner '
      'still', (tester) async {
    await _pumpApp(tester, reduceMotion: true);
    final task = Completer<void>();
    _show(task);
    await _appear(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(_spinner, findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    task.complete();
    await _leave(tester);
  });
}
