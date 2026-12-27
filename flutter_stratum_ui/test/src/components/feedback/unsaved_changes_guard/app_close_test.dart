// Its own test binding cannot share a process with the binding of another test
// file; the annotation makes the gate run this file alone.
@TestOn('vm')
library;

import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/leave_requests.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _appWindow = MethodChannel('stratum_ui/app_window');

final TestVariant<TargetPlatform> _macOS = TargetPlatformVariant.only(
  TargetPlatform.macOS,
);
final TestVariant<TargetPlatform> _windows = TargetPlatformVariant.only(
  TargetPlatform.windows,
);
final TestVariant<TargetPlatform> _linux = TargetPlatformVariant.only(
  TargetPlatform.linux,
);
final TestVariant<TargetPlatform> _desktops = TargetPlatformVariant.desktop();

final Finder _alert = find.byType(StratumAlertModal);

/// The test binding of Flutter drops an exit call; this one hands it to the
/// [_Desktop] of the test.
class _ExitingBinding extends AutomatedTestWidgetsFlutterBinding {
  _Desktop? desktop;

  @override
  Future<AppExitResponse> exitApplication(
    AppExitType exitType, [
    int exitCode = 0,
  ]) => desktop!.exit(exitType);
}

late final _ExitingBinding _binding;

/// The desktop around the app: asks it before it closes, and answers its exit
/// calls, as the engine of [defaultTargetPlatform] does.
class _Desktop {
  new(this._tester) {
    final messenger = _tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, _onPlatformCall)
      ..setMockMethodCallHandler(_appWindow, _onWindowCall);
    _binding.desktop = this;
    addTearDown(() {
      _binding.desktop = null;
      messenger
        ..setMockMethodCallHandler(SystemChannels.platform, null)
        ..setMockMethodCallHandler(_appWindow, null);
    });
  }

  final WidgetTester _tester;

  bool hasOpenWindow = true;
  bool isAppClosed = false;
  final List<AppExitType> exitCalls = [];
  int popCalls = 0;
  int questionsHeard = 0;

  /// Closes the last window, or quits on macOS, and gives the app's answer.
  Future<AppExitResponse> close() async {
    final response = await _tester.binding.handleRequestAppExit();
    if (response == AppExitResponse.exit) isAppClosed = true;
    return response;
  }

  /// Asks the app too, as a cancelable exit does. Windows answers before it
  /// asks, macOS after.
  Future<AppExitResponse> exit(AppExitType type) async {
    exitCalls.add(type);
    if (defaultTargetPlatform != TargetPlatform.windows) return close();
    unawaited(Future.microtask(close));
    return AppExitResponse.cancel;
  }

  Future<Object?> _onPlatformCall(MethodCall call) async {
    switch (call.method) {
      case 'SystemNavigator.pop':
        popCalls++;
        // Linux quits with no question, and Windows does not know the call.
        if (defaultTargetPlatform == TargetPlatform.macOS) {
          unawaited(close());
        } else if (defaultTargetPlatform == TargetPlatform.linux) {
          isAppClosed = true;
        }
    }
    return null;
  }

  Future<Object?> _onWindowCall(MethodCall call) async {
    switch (call.method) {
      case 'hasOpenWindow':
        return hasOpenWindow;
      case 'closeQuestionAsked':
        questionsHeard++;
    }
    return null;
  }
}

/// Another part of the app, which refuses to close while [refuses].
class _OtherPart with WidgetsBindingObserver {
  new() {
    WidgetsBinding.instance.addObserver(this);
    addTearDown(() => WidgetsBinding.instance.removeObserver(this));
  }

  bool refuses = true;

  @override
  Future<AppExitResponse> didRequestAppExit() async =>
      refuses ? AppExitResponse.cancel : AppExitResponse.exit;
}

UnsavedChangesController _controller({bool unsaved = true}) {
  final controller = UnsavedChangesController(hasUnsavedChanges: unsaved);
  addTearDown(controller.dispose);
  return controller;
}

Widget _page(UnsavedChangesController controller) => Scaffold(
  body: UnsavedChangesGuard(controller: controller, child: const Text('form')),
);

Future<void> _pumpApp(WidgetTester tester, Widget home, {Key? key}) =>
    tester.pumpWidget(
      MaterialApp(
        key: key,
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: defaultThemeSet.light),
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: home,
      ),
    );

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

/// Pushes a guarded page over what shows.
Future<void> _push(
  WidgetTester tester,
  UnsavedChangesController controller,
) async {
  _navigator(tester)
      .push(MaterialPageRoute<void>(builder: (_) => _page(controller)));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await _navigator(tester).maybePop();
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Closes the app and gives its answer once the alert, if any, shows.
Future<AppExitResponse> _close(WidgetTester tester, _Desktop desktop) async {
  final response = await desktop.close();
  await tester.pumpAndSettle();
  return response;
}

void main() {
  // Before the first testWidgets, which makes the default binding.
  _binding = _ExitingBinding();
  setUp(LeaveRequests.resetForTesting);

  testWidgets(
    'closing with unsaved changes answers cancel and opens one alert',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()));

      expect(await _close(tester, desktop), AppExitResponse.cancel);

      expect(_alert, findsOneWidget);
      expect(find.text('Leave without saving?'), findsOneWidget);
    },
    variant: _desktops,
  );

  testWidgets('with nothing unsaved the app closes with no alert', (
    tester,
  ) async {
    final desktop = _Desktop(tester);
    final changes = _controller();
    await _pumpApp(tester, _page(changes));

    changes.hasUnsavedChanges = false;

    expect(await _close(tester, desktop), AppExitResponse.exit);
    expect(_alert, findsNothing);
    expect(desktop.questionsHeard, 0);
  }, variant: _desktops);

  testWidgets('Stay keeps the app: no exit is asked for', (tester) async {
    final desktop = _Desktop(tester);
    await _pumpApp(tester, _page(_controller()));

    await _close(tester, desktop);
    await _choose(tester, 'Stay');

    expect(_alert, findsNothing);
    expect(desktop.exitCalls, isEmpty);
    expect(desktop.popCalls, 0);
    expect(await _close(tester, desktop), AppExitResponse.cancel);
    expect(_alert, findsOneWidget);
  }, variant: _desktops);

  testWidgets(
    'Leave asks for one exit, and that request is let through',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()));

      await _close(tester, desktop);
      await _choose(tester, 'Leave');

      expect(desktop.exitCalls, [AppExitType.cancelable]);
      expect(desktop.isAppClosed, isTrue);
      expect(_alert, findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  testWidgets('on Linux Leave quits with no exit call', (tester) async {
    final desktop = _Desktop(tester);
    await _pumpApp(tester, _page(_controller()));

    await _close(tester, desktop);
    await _choose(tester, 'Leave');

    expect(desktop.exitCalls, isEmpty);
    expect(desktop.popCalls, 1);
    expect(desktop.isAppClosed, isTrue);
  }, variant: _linux);

  testWidgets('the app quits only once the alert finished closing', (
    tester,
  ) async {
    final desktop = _Desktop(tester);
    await _pumpApp(tester, _page(_controller()));

    await _close(tester, desktop);
    await tester.tap(find.text('Leave'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(_alert, findsOneWidget);
    expect(desktop.isAppClosed, isFalse);
    await tester.pumpAndSettle();
    expect(desktop.isAppClosed, isTrue);
  }, variant: _linux);

  testWidgets(
    'a granted exit that another part of the app refuses asks again next time',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()));
      final other = _OtherPart();

      await _close(tester, desktop);
      await _choose(tester, 'Leave');
      expect(desktop.isAppClosed, isFalse);

      expect(await _close(tester, desktop), AppExitResponse.cancel);
      expect(_alert, findsOneWidget);
      other.refuses = false;
      await _choose(tester, 'Leave');
      expect(desktop.isAppClosed, isTrue);
    },
    variant: _desktops,
  );

  testWidgets('on macOS the plugin hears of each close whose question waits', (
    tester,
  ) async {
    final desktop = _Desktop(tester);
    await _pumpApp(tester, _page(_controller()));

    await _close(tester, desktop);
    expect(desktop.questionsHeard, 1);

    // The window may have been minimized again since.
    await _close(tester, desktop);
    expect(desktop.questionsHeard, 2);
    expect(_alert, findsOneWidget);
  }, variant: _macOS);

  testWidgets(
    'a close asked for while the app is hidden shows its alert once the '
    'window shows',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()));
      await tester.pumpAndSettle();
      final binding = tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      // The last frame, scheduled before the app was hidden.
      await tester.pump();

      expect(await _close(tester, desktop), AppExitResponse.cancel);
      expect(_alert, findsNothing);

      binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(_alert, findsOneWidget);
    },
    variant: _windows,
  );

  testWidgets(
    'closing twice while the alert shows opens one alert and asks for one exit',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()));

      final both = await Future.wait([desktop.close(), desktop.close()]);
      await tester.pumpAndSettle();
      expect(both, everyElement(AppExitResponse.cancel));
      expect(await _close(tester, desktop), AppExitResponse.cancel);
      expect(_alert, findsOneWidget);

      await _choose(tester, 'Leave');
      expect(desktop.exitCalls.length + desktop.popCalls, 1);
      expect(desktop.isAppClosed, isTrue);
    },
    variant: _desktops,
  );

  testWidgets(
    'a close while an answered alert still closes answers cancel and opens '
    'nothing',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, const Text('home'));
      await _push(tester, _controller());

      // The page's own back opened this alert, not a close of the app.
      await _back(tester);
      await tester.tap(find.text('Stay'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(_alert, findsOneWidget);

      expect(await _close(tester, desktop), AppExitResponse.cancel);
      expect(_alert, findsNothing);
      expect(await _close(tester, desktop), AppExitResponse.cancel);
      expect(_alert, findsOneWidget);
    },
    variant: _windows,
  );

  testWidgets("closing while the page's own alert shows shares its answer", (
    tester,
  ) async {
    final desktop = _Desktop(tester);
    await _pumpApp(tester, const Text('home'));
    await _push(tester, _controller());

    await _back(tester);
    expect(await _close(tester, desktop), AppExitResponse.cancel);
    expect(_alert, findsOneWidget);
    await _choose(tester, 'Leave');

    expect(_alert, findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(desktop.exitCalls, [AppExitType.cancelable]);
    expect(desktop.isAppClosed, isTrue);
  }, variant: _windows);

  testWidgets('two guards with unsaved changes show one alert', (tester) async {
    final desktop = _Desktop(tester);
    await _pumpApp(tester, _page(_controller()));
    await _push(tester, _controller());

    await _close(tester, desktop);
    expect(_alert, findsOneWidget);
    await _choose(tester, 'Leave');

    expect(_alert, findsNothing);
    expect(desktop.isAppClosed, isTrue);
  }, variant: _windows);

  testWidgets(
    'an alert taken down with its navigator does not keep the app open',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()), key: const ValueKey(1));
      await _close(tester, desktop);

      await _pumpApp(tester, _page(_controller()), key: const ValueKey(2));
      await tester.pumpAndSettle();
      expect(_alert, findsNothing);

      await _close(tester, desktop);
      expect(_alert, findsOneWidget);
      await _choose(tester, 'Leave');
      expect(desktop.isAppClosed, isTrue);
    },
    variant: _windows,
  );

  testWidgets(
    'closing while an alert waits opens no other, though its page saved since',
    (tester) async {
      final desktop = _Desktop(tester);
      final onTop = _controller();
      await _pumpApp(tester, _page(_controller()));
      await _push(tester, onTop);
      await _back(tester);
      expect(_alert, findsOneWidget);

      onTop.hasUnsavedChanges = false;

      expect(await _close(tester, desktop), AppExitResponse.cancel);
      expect(_alert, findsOneWidget);
      await _choose(tester, 'Leave');
      expect(_alert, findsNothing);
      expect(desktop.isAppClosed, isTrue);
    },
    variant: _windows,
  );

  testWidgets(
    'an alert whose navigator goes before it was ever drawn does not keep the '
    'app open',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()), key: const ValueKey(1));
      await tester.pumpAndSettle();
      final binding = tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      // The last frame, scheduled before the app was hidden.
      await tester.pump();
      await _close(tester, desktop);

      await _pumpApp(tester, _page(_controller()), key: const ValueKey(2));
      binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(_alert, findsNothing);

      await _close(tester, desktop);
      expect(_alert, findsOneWidget);
      await _choose(tester, 'Leave');
      expect(desktop.isAppClosed, isTrue);
    },
    variant: _windows,
  );

  testWidgets(
    'on macOS a Leave from the first page closes the app with no second alert',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()));

      await _back(tester);
      await _choose(tester, 'Leave');

      expect(desktop.popCalls, 1);
      expect(_alert, findsNothing);
      expect(desktop.isAppClosed, isTrue);
    },
    variant: _macOS,
  );

  testWidgets(
    'on Windows a Leave from the first page, which closes nothing, keeps the '
    'question for the next close',
    (tester) async {
      final desktop = _Desktop(tester);
      await _pumpApp(tester, _page(_controller()));

      await _back(tester);
      await _choose(tester, 'Leave');
      expect(desktop.isAppClosed, isFalse);

      expect(await _close(tester, desktop), AppExitResponse.cancel);
      expect(_alert, findsOneWidget);
    },
    variant: _windows,
  );

  testWidgets(
    'on macOS a Leave left unused does not cover changes made later',
    (tester) async {
      final desktop = _Desktop(tester);
      final changes = _controller();
      await _pumpApp(tester, _page(changes));
      _OtherPart();

      // Saved while the alert closes, so the guard is not asked for the exit.
      await _close(tester, desktop);
      await tester.tap(find.text('Leave'));
      await tester.pump();
      changes.hasUnsavedChanges = false;
      await tester.pumpAndSettle();
      expect(desktop.isAppClosed, isFalse);

      changes.hasUnsavedChanges = true;
      await _close(tester, desktop);
      expect(_alert, findsOneWidget);
    },
    variant: _macOS,
  );

  testWidgets('on macOS with no open window the app closes with no alert', (
    tester,
  ) async {
    final desktop = _Desktop(tester)..hasOpenWindow = false;
    await _pumpApp(tester, _page(_controller()));

    expect(await _close(tester, desktop), AppExitResponse.exit);
    expect(_alert, findsNothing);
  }, variant: _macOS);

  testWidgets('on macOS with a missing plugin the alert asks', (tester) async {
    final desktop = _Desktop(tester);
    // An empty reply is what a channel with no plugin gives.
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      _appWindow.name,
      (_) async => null,
    );
    await _pumpApp(tester, _page(_controller()));

    expect(await _close(tester, desktop), AppExitResponse.cancel);
    expect(_alert, findsOneWidget);
  }, variant: _macOS);
}
