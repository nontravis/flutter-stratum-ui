@TestOn('browser')
library;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/leave_requests.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../../common/fakes/fake_stratum_theme.dart';

UnsavedChangesController _controller({bool unsaved = true}) {
  final controller = UnsavedChangesController(hasUnsavedChanges: unsaved);
  addTearDown(controller.dispose);
  return controller;
}

Widget _guarded(UnsavedChangesController controller, {Widget? child}) =>
    UnsavedChangesGuard(
      controller: controller,
      child: child ?? const SizedBox(),
    );

Widget _app(Widget page) => MaterialApp(home: page);

/// Whether the browser would show its own question if the tab closed now.
bool _browserAsks() {
  final event = web.Event('beforeunload', web.EventInit(cancelable: true));
  web.window.dispatchEvent(event);
  return event.defaultPrevented;
}

/// Takes Leave on the app's first page, so the guard asks the platform to leave
/// the app, which a mock takes.
Future<void> _leaveTheApp(WidgetTester tester) async {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      calls.add(call.method);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => StratumThemeApplication(
        themes: StratumThemeSet(light: defaultThemeSet.light),
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Scaffold(body: _guarded(_controller())),
    ),
  );
  await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
  await tester.pumpAndSettle();
  await tester.tap(find.text('Leave'));
  await tester.pumpAndSettle();
  expect(calls, contains('SystemNavigator.pop'));
}

void main() {
  setUp(LeaveRequests.resetForTesting);

  testWidgets('unsaved changes make the browser ask', (tester) async {
    await tester.pumpWidget(_app(_guarded(_controller())));

    expect(_browserAsks(), isTrue);
  });

  testWidgets('with nothing unsaved the browser does not ask', (tester) async {
    await tester.pumpWidget(_app(_guarded(_controller(unsaved: false))));

    expect(_browserAsks(), isFalse);
  });

  testWidgets('saving, and leaving the page, each take the listener off', (
    tester,
  ) async {
    final changes = _controller();
    await tester.pumpWidget(_app(_guarded(changes)));

    changes.hasUnsavedChanges = false;
    expect(_browserAsks(), isFalse);

    changes.hasUnsavedChanges = true;
    expect(_browserAsks(), isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(_browserAsks(), isFalse);
  });

  testWidgets('two guards: the browser asks until both are saved', (
    tester,
  ) async {
    final first = _controller();
    final second = _controller();
    await tester.pumpWidget(_app(_guarded(first, child: _guarded(second))));

    first.hasUnsavedChanges = false;
    expect(_browserAsks(), isTrue);

    second.hasUnsavedChanges = false;
    expect(_browserAsks(), isFalse);
  });

  testWidgets('a new controller decides whether the browser asks', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_guarded(_controller())));

    await tester.pumpWidget(_app(_guarded(_controller(unsaved: false))));
    expect(_browserAsks(), isFalse);

    await tester.pumpWidget(_app(_guarded(_controller())));
    expect(_browserAsks(), isTrue);
  });

  testWidgets('a Leave from the first page lets the tab go with no question', (
    tester,
  ) async {
    await _leaveTheApp(tester);

    expect(_browserAsks(), isFalse);
  });

  testWidgets('a pointer press after a Leave brings the question back', (
    tester,
  ) async {
    await _leaveTheApp(tester);

    web.window.dispatchEvent(web.Event('pointerdown'));

    expect(_browserAsks(), isTrue);
  });

  testWidgets('a key press after a Leave brings the question back', (
    tester,
  ) async {
    await _leaveTheApp(tester);

    web.window.dispatchEvent(web.Event('keydown'));

    expect(_browserAsks(), isTrue);
  });
}
