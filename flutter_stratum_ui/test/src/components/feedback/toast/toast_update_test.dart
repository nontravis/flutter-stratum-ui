import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

// What the host does with a notice whose work still runs. Such a notice draws
// an arc that never stops, so these tests pump by duration, never settle.

void _noop() {}

const _message = 'Uploading';

/// A phone-sized test view, logical pixels, reset after the test.
void _view(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// [home] under the theme and the toast host, whose notices [builder] draws
/// when set.
Widget _app(Widget home, {StratumToastBuilder? builder}) => MaterialApp(
  builder: (context, child) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: StratumToastHost(builder: builder, child: child!),
  ),
  home: Scaffold(body: home),
);

/// A button labeled [label] whose tap runs [show] with its context.
Widget _button(String label, void Function(BuildContext) show) => Builder(
  builder: (c) => TextButton(onPressed: () => show(c), child: Text(label)),
);

/// Runs long enough for any enter, exit, swipe, and resize motion to end.
Future<void> _runMotion(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Taps the `go` button and lets the notice land.
Future<void> _go(WidgetTester tester) async {
  await tester.tap(find.text('go'));
  await _runMotion(tester);
}

/// Requests focus on the node labeled [label] through its semantics `focus`
/// action, since a tap on a notice's control closes it.
void _focusViaSemantics(WidgetTester tester, String label) {
  final id = tester.getSemantics(find.bySemanticsLabel(label)).id;
  tester.binding.renderViews.single.owner!.semanticsOwner!.performAction(
    id,
    SemanticsAction.focus,
  );
}

/// Runs the screen reader's dismiss action on the one node that carries it.
void _dismiss(WidgetTester tester) {
  final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;
  final carriers = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().hasAction(SemanticsAction.dismiss)) {
      carriers.add(node);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(owner.rootSemanticsNode!);
  expect(carriers, hasLength(1), reason: 'one dismiss action per notice');
  owner.performAction(carriers.single.id, SemanticsAction.dismiss);
}

/// Records every `announce` message of [SystemChannels.accessibility].
List<String> _announceRecorder(WidgetTester tester) {
  final announced = <String>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        announced.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return announced;
}

void main() {
  for (final (name, button) in const [
    ('no button', null),
    ('a button', StratumButton(label: 'Cancel', onPressed: _noop)),
  ]) {
    testWidgets('a busy notice stays with no close timer: $name', (
      tester,
    ) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          _button(
            'go',
            (c) => c.showToast(
              message: _message,
              primaryButton: button,
              isBusy: true,
            ),
          ),
        ),
      );
      await _go(tester);

      await tester.pump(const Duration(seconds: 60));
      await _runMotion(tester);

      expect(find.text(_message), findsOneWidget);
    });
  }

  final closePaths = <String, Future<void> Function(WidgetTester)>{
    'dismissAllToasts': (tester) async =>
        tester.element(find.text('go')).dismissAllToasts(),
    'the link': (tester) => tester.tap(find.text('Details')),
    'a button': (tester) => tester.tap(find.text('Cancel')),
    'Esc with focus inside': (tester) async {
      _focusViaSemantics(tester, 'Close');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    },
    'a swipe': (tester) =>
        tester.fling(find.text(_message), const Offset(-300, 0), 1000),
    'the close button': (tester) =>
        tester.tap(find.byType(StratumModalCloseButton)),
    'the dismiss action': (tester) async => _dismiss(tester),
  };
  for (final MapEntry(key: path, value: close) in closePaths.entries) {
    testWidgets('a busy notice closes by each path: $path', (tester) async {
      _view(tester);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _button(
            'go',
            (c) => c.showToast(
              message: _message,
              primaryButton: const StratumButton(
                label: 'Cancel',
                onPressed: _noop,
              ),
              link: const StratumLinkText(
                text: 'Details',
                onPressed: _noop,
                isExternal: false,
              ),
              isBusy: true,
            ),
          ),
        ),
      );
      await _go(tester);

      await close(tester);
      await _runMotion(tester);

      expect(find.text(_message), findsNothing);
      handle.dispose();
    });
  }

  final heldPaths = <String, Future<void> Function(WidgetTester)>{
    'a tap on the close button': (tester) =>
        tester.tap(find.byType(StratumModalCloseButton)),
    'a swipe': (tester) =>
        tester.fling(find.text(_message), const Offset(-300, 0), 1000),
    'Esc after the host shortcut moved focus in': (tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.f8);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    },
  };
  for (final MapEntry(key: path, value: close) in heldPaths.entries) {
    testWidgets('a busy notice with show closeable off can still be removed: '
        '$path', (tester) async {
      _view(tester);
      await tester.pumpWidget(
        _app(
          _button(
            'go',
            (c) => c.showToast(
              message: _message,
              showCloseable: false,
              isBusy: true,
            ),
          ),
        ),
      );
      await _go(tester);

      await close(tester);
      await _runMotion(tester);

      expect(find.text(_message), findsNothing);
    });
  }

  testWidgets("an app's own look receives isBusy", (tester) async {
    _view(tester);
    final seen = <bool>[];
    await tester.pumpWidget(
      _app(
        _button('go', (c) => c.showToast(message: _message, isBusy: true)),
        builder: (context, notice) {
          seen.add(notice.isBusy);
          return Text(notice.message);
        },
      ),
    );

    await _go(tester);

    expect(seen, isNotEmpty);
    expect(seen, everyElement(isTrue));
  });

  testWidgets("an app's own look receives showCloseable true while busy", (
    tester,
  ) async {
    _view(tester);
    final seen = <bool>[];
    await tester.pumpWidget(
      _app(
        _button(
          'go',
          (c) => c.showToast(
            message: _message,
            showCloseable: false,
            isBusy: true,
          ),
        ),
        builder: (context, notice) {
          seen.add(notice.showCloseable);
          return Text(notice.message);
        },
      ),
    );

    await _go(tester);

    expect(seen, isNotEmpty);
    expect(seen, everyElement(isTrue));
  });

  testWidgets('showing a busy notice announces the notice alone', (
    tester,
  ) async {
    _view(tester);
    final announced = _announceRecorder(tester);
    var isBusy = false;
    await tester.pumpWidget(
      _app(
        _button('go', (c) => c.showToast(message: _message, isBusy: isBusy)),
      ),
    );
    await _go(tester);
    tester.element(find.text('go')).dismissAllToasts();
    await _runMotion(tester);
    final plain = [...announced];
    announced.clear();

    isBusy = true;
    await _go(tester);

    expect(plain, hasLength(1));
    expect(announced, plain);
  });

  testWidgets('a busy solid notice leaves with its nested host', (
    tester,
  ) async {
    _view(tester);
    final nested = ValueNotifier(true);
    addTearDown(nested.dispose);
    await tester.pumpWidget(
      _app(
        ValueListenableBuilder(
          valueListenable: nested,
          builder: (_, isMounted, _) => isMounted
              ? StratumToastHost(
                  child: _button(
                    'go',
                    (c) => c.showToast(
                      message: _message,
                      placement: const StratumToastPlacement.solid(
                        StratumToastEdge.top,
                      ),
                      isBusy: true,
                    ),
                  ),
                )
              : const SizedBox(),
        ),
      ),
    );
    await _go(tester);
    expect(find.text(_message), findsOneWidget);

    nested.value = false;
    await tester.pump();
    await tester.pump();

    expect(find.text(_message), findsNothing);
    expect(tester.takeException(), isNull);
    // Lets `toastification` remove its emptied overlay entry.
    await tester.pump(const Duration(seconds: 1));
  });
}
