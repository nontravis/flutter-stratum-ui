import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _phone = Size(400, 844);
const _wide = Size(1000, 800);

const _title = 'Leave without saving?';
const _description = 'Your changes will be lost.';

final _navigator = GlobalKey<NavigatorState>();

UnsavedChangesController _controller({bool unsaved = true}) {
  final controller = UnsavedChangesController(hasUnsavedChanges: unsaved);
  addTearDown(controller.dispose);
  return controller;
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Widget home = const Text('home'),
  Size size = _wide,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: _navigator,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('th')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: StratumThemeApplication(
          themes: StratumThemeSet(light: defaultThemeSet.light),
          themeMode: ThemeMode.light,
          child: ModalPageHeaderScope(
            builder: buildModalPageHeader,
            child: child!,
          ),
        ),
      ),
      home: Scaffold(body: home),
    ),
  );
}

Widget _guarded(UnsavedChangesController controller, {Widget? child}) =>
    UnsavedChangesGuard(
      controller: controller,
      child: child ?? const TextField(),
    );

Route<String> _page(Widget body) =>
    MaterialPageRoute<String>(builder: (_) => Scaffold(body: body));

/// Pushes a `middle` page and the guarded page over it, so a second pop
/// would show as `home`.
Future<Future<String?>> _pushGuarded(
  WidgetTester tester,
  UnsavedChangesController controller, {
  Route<String>? route,
}) async {
  _navigator.currentState!.push(_page(const Text('middle')));
  await tester.pumpAndSettle();
  final result = _navigator.currentState!.push(
    route ?? _page(_guarded(controller)),
  );
  await tester.pumpAndSettle();
  return result;
}

Future<void> _back(
  WidgetTester tester, [
  NavigatorState? navigator,
  String? result,
]) async {
  await (navigator ?? _navigator.currentState!).maybePop(result);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// The page stands, and one alert asks.
void _expectAsked() {
  expect(find.byType(UnsavedChangesGuard), findsOneWidget);
  expect(find.byType(StratumAlertModal), findsOneWidget);
  expect(find.text(_title), findsOneWidget);
}

/// The guarded page closed, and no more than it.
void _expectOnMiddle() {
  expect(find.byType(UnsavedChangesGuard), findsNothing);
  expect(find.byType(StratumAlertModal), findsNothing);
  expect(find.text('middle'), findsOneWidget);
}

StratumButton _button(WidgetTester tester, String label) =>
    tester.widget<StratumButton>(find.widgetWithText(StratumButton, label));

/// Counts the app's asks to close itself.
List<MethodCall> _platformPops(WidgetTester tester) {
  final calls = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemNavigator.pop') calls.add(call);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

/// A page holding its own navigator, whose pages are `nested` and, over it,
/// those the caller pushes.
Widget _nested(GlobalKey<NavigatorState> key, Widget first) =>
    Navigator(key: key, onGenerateRoute: (_) => _page(first));

/// Runs [body] and gives the errors it and its later work leave uncaught.
List<Object> _errorsOf(Future<void> Function() body) {
  final errors = <Object>[];
  runZonedGuarded(() => unawaited(body()), (error, _) => errors.add(error));
  return errors;
}

/// A page route of an app that throws once, on a read of its pop disposition.
class _ThrowingRoute extends MaterialPageRoute<String> {
  new(Widget body) : super(builder: (_) => Scaffold(body: body));

  /// Counts down on each read, and the read that ends it throws; 0 is off.
  int readsUntilThrow = 0;

  @override
  RoutePopDisposition get popDisposition {
    if (readsUntilThrow > 0 && --readsUntilThrow == 0) throw StateError('app');
    return super.popDisposition;
  }
}

void main() {
  test('the controller tells its listeners only of a change', () {
    final controller = _controller(unsaved: false);
    var notices = 0;
    controller
      ..addListener(() => notices++)
      ..hasUnsavedChanges = false
      ..hasUnsavedChanges = true
      ..hasUnsavedChanges = true;

    expect(controller.hasUnsavedChanges, isTrue);
    expect(notices, 1);
  });

  testWidgets('the page back button keeps the page and opens one alert', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _pushGuarded(tester, _controller());

    await _back(tester);

    _expectAsked();
  });

  testWidgets('the system back button keeps the page and opens one alert', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _pushGuarded(tester, _controller());

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    _expectAsked();
  });

  for (final (name, size, attempt) in <(String, Size, _Attempt)>[
    ('Esc', _wide, (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
    (
      "the modal's close button",
      _wide,
      (tester) => tester.tap(find.bySemanticsLabel('Close')),
    ),
    (
      'a drag down on a bottom sheet',
      _phone,
      (tester) => tester.drag(find.text('form'), const Offset(0, 700)),
    ),
    ('a tap outside', _wide, (tester) => tester.tapAt(const Offset(5, 5))),
  ]) {
    testWidgets('$name in a modal around the guard keeps the modal and opens '
        'one alert', (tester) async {
      await _pumpApp(tester, size: size);
      unawaited(
        showAutoModal<void>(
          tester.element(find.text('home')),
          builder: (_) => ModalLayout(
            body: _guarded(
              _controller(),
              child: const SizedBox(height: 300, child: Text('form')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final shown = tester.getTopLeft(find.text('form'));
      await attempt(tester);
      await tester.pumpAndSettle();
      _expectAsked();

      await _choose(tester, 'Stay');
      expect(tester.getTopLeft(find.text('form')), shown);

      await attempt(tester);
      await tester.pumpAndSettle();
      await _choose(tester, 'Leave');

      expect(find.text('form'), findsNothing);
      expect(find.byType(ModalLayout), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });
  }

  testWidgets('with nothing unsaved the page closes with no alert', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _pushGuarded(tester, _controller(unsaved: false));

    await _back(tester);

    _expectOnMiddle();
  });

  for (final (prop, build) in <(String, UnsavedChangesGuard Function())>[
    ('title', () => _withText(title: '')),
    ('description', () => _withText(description: '')),
    ('leaveLabel', () => _withText(leaveLabel: '')),
    ('stayLabel', () => _withText(stayLabel: '')),
  ]) {
    test('an empty $prop fails an assertion that names it', () {
      expect(build, throwsAssertionNaming('UnsavedChangesGuard.$prop'));
    });
  }

  testWidgets('Leave closes the alert and the page, and hands on the pop '
      'result', (tester) async {
    await _pumpApp(tester);
    final result = await _pushGuarded(tester, _controller());
    await _back(tester, null, 'draft');

    await _choose(tester, 'Leave');

    _expectOnMiddle();
    expect(await result, 'draft');
  });

  testWidgets('Leave on the first page of the app goes on to the platform', (
    tester,
  ) async {
    final pops = _platformPops(tester);
    await _pumpApp(tester, home: _guarded(_controller()));
    await _back(tester);
    expect(pops, isEmpty);

    await _choose(tester, 'Leave');

    expect(pops, hasLength(1));
  });

  testWidgets(
    'a platform that never answers the ask to leave the app: the next '
    'back asks again',
    (tester) async {
      await _pumpApp(tester, home: _guarded(_controller()));
      final never = Completer<void>();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') await never.future;
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _back(tester);
      await _choose(tester, 'Leave');

      await _back(tester);

      _expectAsked();
    },
  );

  testWidgets('Leave on the first page of a nested navigator goes on to the '
      'navigator around it', (tester) async {
    final nested = GlobalKey<NavigatorState>();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      _controller(),
      route: _page(_nested(nested, _guarded(_controller()))),
    );
    await _back(tester, nested.currentState);
    _expectAsked();

    await _choose(tester, 'Leave');

    _expectOnMiddle();
  });

  for (final (name, dismiss) in <(String, _Attempt)>[
    ('Stay', (tester) => tester.tap(find.text('Stay'))),
    ('Esc', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
    ('back', (tester) => tester.binding.handlePopRoute()),
    (
      'the close button',
      (tester) => tester.tap(find.bySemanticsLabel('Close')),
    ),
  ]) {
    testWidgets('$name keeps the page with its text', (tester) async {
      await _pumpApp(tester);
      await _pushGuarded(tester, _controller());
      await tester.enterText(find.byType(TextField), 'typed');
      final field = FocusManager.instance.primaryFocus;
      await _back(tester);

      await dismiss(tester);
      await tester.pumpAndSettle();

      expect(find.byType(StratumAlertModal), findsNothing);
      expect(find.text('typed'), findsOneWidget);
      expect(FocusManager.instance.primaryFocus, same(field));
    });
  }

  for (final (locale, texts) in [
    (const Locale('en'), [_title, _description, 'Leave', 'Stay']),
    (
      const Locale('th'),
      ['ออกโดยไม่บันทึกไหม', 'ข้อมูลที่แก้ไว้จะหายไป', 'ออก', 'อยู่ต่อ'],
    ),
  ]) {
    testWidgets('the alert reads the built-in texts in '
        '${locale.languageCode}', (tester) async {
      await _pumpApp(tester, locale: locale);
      await _pushGuarded(tester, _controller());

      await _back(tester);

      for (final text in texts) {
        expect(find.text(text), findsOneWidget);
      }
    });
  }

  testWidgets('a language change while the alert shows changes its built-in '
      'texts', (tester) async {
    await _pumpApp(tester);
    await _pushGuarded(tester, _controller());
    await _back(tester);

    await _pumpApp(tester, locale: const Locale('th'));
    await tester.pumpAndSettle();

    for (final text in ['ออกโดยไม่บันทึกไหม', 'ออก', 'อยู่ต่อ']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('a guard with no navigator above it fails at once and says where '
      'to put it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => _guarded(_controller(), child: child),
        home: const Text('home'),
      ),
    );

    expect(tester.takeException(), isAssertionNaming('Put it inside a page'));
  });

  for (final (prop, replaced) in [
    ('title', _title),
    ('description', _description),
    ('leaveLabel', 'Leave'),
    ('stayLabel', 'Stay'),
  ]) {
    testWidgets('a passed $prop replaces its own built-in text only', (
      tester,
    ) async {
      const passed = 'Passed text';
      final controller = _controller();
      await _pumpApp(tester);
      await _pushGuarded(
        tester,
        controller,
        route: _page(
          UnsavedChangesGuard(
            controller: controller,
            title: prop == 'title' ? passed : null,
            description: prop == 'description' ? passed : null,
            leaveLabel: prop == 'leaveLabel' ? passed : null,
            stayLabel: prop == 'stayLabel' ? passed : null,
            child: const TextField(),
          ),
        ),
      );

      await _back(tester);

      expect(find.text(passed), findsOneWidget);
      expect(find.text(replaced), findsNothing);
      for (final kept in [_title, _description, 'Leave', 'Stay']) {
        if (kept != replaced) expect(find.text(kept), findsOneWidget);
      }
    });
  }

  testWidgets(
    'keyboard and focus: the alert starts on the stay button, and the '
    'leave button is destructive',
    (tester) async {
      await _pumpApp(tester);
      await _pushGuarded(tester, _controller());

      await _back(tester);

      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumButton>()
            ?.label,
        'Stay',
      );
      expect(_button(tester, 'Leave').style, StratumButtonStyle.destructive);
    },
  );

  for (final unsaved in [true, false]) {
    final outcome = unsaved
        ? 'moves nothing and opens no alert'
        : 'moves the page with nothing unsaved';
    testWidgets('an edge swipe on iOS $outcome', (tester) async {
      final controller = _controller(unsaved: unsaved);
      await _pumpApp(tester);
      await _pushGuarded(
        tester,
        controller,
        route: CupertinoPageRoute<String>(
          builder: (_) => Scaffold(body: _guarded(controller)),
        ),
      );
      final start = tester.getTopLeft(find.byType(UnsavedChangesGuard));

      final swipe = await tester.startGesture(const Offset(5, 400));
      await swipe.moveBy(const Offset(300, 0));
      await tester.pump();

      expect(
        tester.getTopLeft(find.byType(UnsavedChangesGuard)),
        unsaved ? start : isNot(start),
      );
      await swipe.up();
      await tester.pumpAndSettle();
      expect(find.byType(StratumAlertModal), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('Navigator.pop from the app closes the page with no alert', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _pushGuarded(tester, _controller());

    _navigator.currentState!.pop();
    await tester.pumpAndSettle();

    _expectOnMiddle();
  });

  testWidgets('changes saved in the same turn as the back press close the '
      'page with no alert', (tester) async {
    final controller = _controller();
    await _pumpApp(tester);
    await _pushGuarded(tester, controller);

    controller.hasUnsavedChanges = false;
    await _back(tester);

    _expectOnMiddle();
  });

  testWidgets('changes saved while the alert shows: Leave still closes the '
      'page once', (tester) async {
    final controller = _controller();
    await _pumpApp(tester);
    await _pushGuarded(tester, controller);
    await _back(tester);

    controller.hasUnsavedChanges = false;
    await tester.pump();
    await _choose(tester, 'Leave');

    _expectOnMiddle();
  });

  testWidgets('the page removed while the alert shows: Leave pops no other '
      'page', (tester) async {
    final controller = _controller();
    final route = _page(_guarded(controller));
    await _pumpApp(tester);
    await _pushGuarded(tester, controller, route: route);
    await _back(tester);

    _navigator.currentState!.removeRoute(route);
    await tester.pumpAndSettle();
    await _choose(tester, 'Leave');

    _expectOnMiddle();
  });

  testWidgets('a page pushed over the guard while the alert shows: Leave pops '
      'no other page', (tester) async {
    final nested = GlobalKey<NavigatorState>();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      _controller(),
      route: _page(_nested(nested, _guarded(_controller()))),
    );
    await _back(tester, nested.currentState);

    nested.currentState!.push(_page(const Text('over')));
    await tester.pumpAndSettle();
    await _choose(tester, 'Leave');

    expect(find.text('over'), findsOneWidget);
    expect(find.byType(StratumAlertModal), findsNothing);
  });

  testWidgets('a second attempt while the alert shows opens no second alert, '
      'and Leave pops one page', (tester) async {
    final nested = GlobalKey<NavigatorState>();
    final controller = _controller();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      controller,
      route: _page(_nested(nested, const Text('nested'))),
    );
    nested.currentState!.push(_page(_guarded(controller)));
    await tester.pumpAndSettle();

    await _back(tester, nested.currentState);
    await _back(tester, nested.currentState);
    expect(find.byType(StratumAlertModal), findsOneWidget);
    await _choose(tester, 'Leave');

    expect(find.text('nested'), findsOneWidget);
    expect(find.byType(UnsavedChangesGuard), findsNothing);
  });

  testWidgets('a double press on Leave pops one page', (tester) async {
    await _pumpApp(tester);
    await _pushGuarded(tester, _controller());
    await _back(tester);

    // A second tap never lands: the pop absorbs pointers until the next frame.
    _button(tester, 'Leave').onPressed!();
    _button(tester, 'Leave').onPressed!();
    await tester.pumpAndSettle();

    _expectOnMiddle();
  });

  testWidgets('a page something else keeps after Leave asks again on the next '
      'way out', (tester) async {
    final blocked = ValueNotifier(false);
    addTearDown(blocked.dispose);
    final controller = _controller();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      controller,
      route: _page(
        ValueListenableBuilder(
          valueListenable: blocked,
          builder: (_, isBlocked, child) =>
              PopScope<Object?>(canPop: !isBlocked, child: child!),
          child: _guarded(controller),
        ),
      ),
    );
    await _back(tester);
    blocked.value = true;
    await tester.pump();
    await _choose(tester, 'Leave');
    expect(find.byType(UnsavedChangesGuard), findsOneWidget);
    expect(find.byType(StratumAlertModal), findsNothing);
    blocked.value = false;
    await tester.pump();

    await _back(tester);

    _expectAsked();
  });

  testWidgets('an app callback that throws during Leave: the app gets the '
      'error, and the next back asks again', (tester) async {
    final blocked = ValueNotifier(false);
    addTearDown(blocked.dispose);
    final controller = _controller();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      controller,
      route: _page(
        ValueListenableBuilder(
          valueListenable: blocked,
          builder: (_, isBlocked, child) => PopScope<Object?>(
            canPop: !isBlocked,
            onPopInvokedWithResult: (_, _) =>
                isBlocked ? throw StateError('app') : null,
            child: child!,
          ),
          child: _guarded(controller),
        ),
      ),
    );
    final errors = _errorsOf(_navigator.currentState!.maybePop);
    await tester.pumpAndSettle();
    blocked.value = true;
    await tester.pump();
    await _choose(tester, 'Leave');
    expect(errors, [isStateError]);
    blocked.value = false;
    await tester.pumpAndSettle();

    await _back(tester);

    _expectAsked();
  });

  testWidgets('a route that throws as the guard reads it: the app gets the '
      'error, and the next back asks', (tester) async {
    final route = _ThrowingRoute(_guarded(_controller()));
    await _pumpApp(tester);
    await _pushGuarded(tester, _controller(), route: route);

    // The navigator reads the route first, then the guard does.
    route.readsUntilThrow = 2;
    final errors = _errorsOf(_navigator.currentState!.maybePop);
    await tester.pumpAndSettle();
    expect(errors, [isStateError]);
    expect(find.byType(StratumAlertModal), findsNothing);

    await _back(tester);

    _expectAsked();
  });

  testWidgets('two guards on one page open one alert, and Leave closes the '
      'page', (tester) async {
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      _controller(),
      route: _page(
        Column(
          children: [
            _guarded(_controller(), child: const Text('first')),
            _guarded(_controller(), child: const Text('second')),
          ],
        ),
      ),
    );

    await _back(tester);
    expect(find.byType(StratumAlertModal), findsOneWidget);
    await _choose(tester, 'Leave');

    expect(find.byType(StratumAlertModal), findsNothing);
    expect(find.text('middle'), findsOneWidget);
  });

  for (final (name, innerUnsaved, asked) in [
    ('the deepest guard with unsaved changes', true, 'inner'),
    (
      'the guard that has unsaved changes, not a saved one below it',
      false,
      'outer',
    ),
  ]) {
    testWidgets('the alert reads the text of $name', (tester) async {
      final outer = _controller();
      await _pumpApp(tester);
      await _pushGuarded(
        tester,
        outer,
        route: _page(
          UnsavedChangesGuard(
            controller: outer,
            title: 'outer',
            child: UnsavedChangesGuard(
              controller: _controller(unsaved: innerUnsaved),
              title: 'inner',
              child: const TextField(),
            ),
          ),
        ),
      );

      await _back(tester);

      expect(find.byType(StratumAlertModal), findsOneWidget);
      expect(find.text(asked), findsOneWidget);
    });
  }

  testWidgets('Leave under a NavigatorPopHandler closes the page around the '
      'nested navigator', (tester) async {
    final nested = GlobalKey<NavigatorState>();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      _controller(),
      route: _page(_handled(nested, _guarded(_controller()))),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _expectAsked();

    await _choose(tester, 'Leave');

    _expectOnMiddle();
  });

  testWidgets('Leave passes a guard met on the way out with no second alert', (
    tester,
  ) async {
    final nested = GlobalKey<NavigatorState>();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      _controller(),
      route: _page(
        _guarded(
          _controller(),
          child: _handled(nested, _guarded(_controller())),
        ),
      ),
    );
    await _back(tester, nested.currentState);

    await _choose(tester, 'Leave');

    _expectOnMiddle();
  });

  testWidgets('a Leave an outer page refuses asks again on the next way out', (
    tester,
  ) async {
    final nested = GlobalKey<NavigatorState>();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      _controller(),
      route: _page(
        PopScope<Object?>(
          canPop: false,
          child: _nested(nested, _guarded(_controller())),
        ),
      ),
    );
    await _back(tester, nested.currentState);
    await _choose(tester, 'Leave');
    expect(find.byType(StratumAlertModal), findsNothing);

    await _back(tester, nested.currentState);

    _expectAsked();
  });

  testWidgets('a Leave an outer page refuses asks again while an animation '
      'runs without end', (tester) async {
    final nested = GlobalKey<NavigatorState>();
    Future<void> run() async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await _pumpApp(tester);
    _navigator.currentState!.push(
      _page(
        PopScope<Object?>(
          canPop: false,
          child: Column(
            children: [
              const CircularProgressIndicator(),
              Expanded(child: _nested(nested, _guarded(_controller()))),
            ],
          ),
        ),
      ),
    );
    await run();
    nested.currentState!.maybePop();
    await run();
    await tester.tap(find.text('Leave'));
    await run();

    nested.currentState!.maybePop();
    await run();

    _expectAsked();
  });

  for (final guards in [1, 2]) {
    testWidgets('back closes an open drawer with no alert, and the next back '
        'asks, under $guards guard(s)', (tester) async {
      final controller = _controller();
      final scaffold = GlobalKey<ScaffoldState>();
      Widget page = Scaffold(
        key: scaffold,
        drawer: const Drawer(child: Text('drawer')),
        body: const TextField(),
      );
      for (var i = 0; i < guards; i++) {
        page = _guarded(controller, child: page);
      }
      await _pumpApp(tester);
      await _pushGuarded(tester, controller, route: _page(page));
      scaffold.currentState!.openDrawer();
      await tester.pumpAndSettle();

      await _back(tester);
      expect(find.text('drawer'), findsNothing);
      expect(find.byType(StratumAlertModal), findsNothing);

      await _back(tester);
      expect(find.byType(StratumAlertModal), findsOneWidget);
    });
  }

  for (final answer in ['Stay', 'Leave']) {
    testWidgets('a guard around a NavigatorPopHandler and one inside it open '
        'one alert on system back, and $answer answers both', (tester) async {
      final nested = GlobalKey<NavigatorState>();
      await _pumpApp(tester);
      await _pushGuarded(
        tester,
        _controller(),
        route: _page(
          _guarded(
            _controller(),
            child: _handled(nested, _guarded(_controller())),
          ),
        ),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(StratumAlertModal), findsOneWidget);
      await _choose(tester, answer);

      expect(find.byType(StratumAlertModal), findsNothing);
      expect(
        find.byType(UnsavedChangesGuard),
        answer == 'Stay' ? findsNWidgets(2) : findsNothing,
      );
    });
  }

  testWidgets('system back that only leaves an inner page asks nothing', (
    tester,
  ) async {
    final nested = GlobalKey<NavigatorState>();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      _controller(),
      route: _page(
        _guarded(_controller(), child: _handled(nested, const Text('first'))),
      ),
    );
    nested.currentState!.push(_page(const Text('second')));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(StratumAlertModal), findsNothing);
    expect(find.text('second'), findsNothing);
    expect(find.text('first'), findsOneWidget);
  });

  for (final inside in [true, false]) {
    testWidgets('back closes an open popover ${inside ? 'inside' : 'beside'} '
        'the guard with no alert, and the next back asks', (tester) async {
      final popover = StratumOverlayController();
      addTearDown(popover.dispose);
      final trigger = StratumPopoverContainer(
        triggerLabel: 'More',
        controller: popover,
        popover: const StratumPopover(
          type: StratumPopoverType.compact,
          content: Text('popover'),
        ),
        child: const SizedBox.square(dimension: 48),
      );
      await _pumpApp(tester);
      await _pushGuarded(
        tester,
        _controller(),
        route: _page(
          Column(
            children: [
              if (!inside) trigger,
              _guarded(_controller(), child: inside ? trigger : null),
            ],
          ),
        ),
      );
      popover.open();
      await tester.pumpAndSettle();

      await _back(tester);
      expect(find.text('popover'), findsNothing);
      expect(find.byType(StratumAlertModal), findsNothing);

      await _back(tester);
      _expectAsked();
    });
  }

  testWidgets('a page an app PopScope already keeps asks nothing', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      _controller(),
      route: _page(
        PopScope<Object?>(canPop: false, child: _guarded(_controller())),
      ),
    );

    await _back(tester);

    expect(find.byType(StratumAlertModal), findsNothing);
    expect(find.byType(UnsavedChangesGuard), findsOneWidget);
  });

  testWidgets('changes made in the same turn as the back press ask', (
    tester,
  ) async {
    final controller = _controller(unsaved: false);
    await _pumpApp(tester);
    await _pushGuarded(tester, controller);

    controller.hasUnsavedChanges = true;
    await _back(tester);

    _expectAsked();
  });

  testWidgets('a change with no rebuild schedules the frame that tells the '
      'system about back', (tester) async {
    final controller = _controller(unsaved: false);
    await _pumpApp(tester);
    await _pushGuarded(tester, controller);
    expect(tester.binding.hasScheduledFrame, isFalse);

    controller.hasUnsavedChanges = true;

    expect(tester.binding.hasScheduledFrame, isTrue);
  });

  testWidgets(
    'back on the second page of a modal around the guard still asks',
    (tester) async {
      late BuildContext inModal;
      await _pumpApp(tester);
      unawaited(
        showAutoModal<void>(
          tester.element(find.text('home')),
          builder: (_) => ModalLayout(
            body: Builder(
              builder: (context) {
                inModal = context;
                return const Text('first');
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      unawaited(
        ModalPages.of(inModal).push<void>(
          ModalPage(
            title: 'Second',
            body: _guarded(_controller(), child: const Text('second')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(StratumAlertModal), findsOneWidget);
    },
  );

  for (final outer in [true, false]) {
    testWidgets('Leave closes the page around a NavigatorPopHandler while an '
        'animation without end runs, ${outer ? 'with' : 'without'} a guard '
        'around it', (tester) async {
      final nested = GlobalKey<NavigatorState>();
      final handled = _handled(
        nested,
        _guarded(_controller(), child: const CircularProgressIndicator()),
      );
      Future<void> run() async {
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await _pumpApp(tester);
      _navigator.currentState!.push(_page(const Text('middle')));
      _navigator.currentState!.push(
        _page(outer ? _guarded(_controller(), child: handled) : handled),
      );
      await run();
      await tester.binding.handlePopRoute();
      await run();
      expect(find.byType(StratumAlertModal), findsOneWidget);

      await tester.tap(find.text('Leave'));
      await run();

      _expectOnMiddle();
    });
  }

  testWidgets('the guard removed right after Leave: the page stays', (
    tester,
  ) async {
    final guarded = ValueNotifier(true);
    addTearDown(guarded.dispose);
    final controller = _controller();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      controller,
      route: _page(
        ValueListenableBuilder(
          valueListenable: guarded,
          builder: (_, show, _) =>
              show ? _guarded(controller) : const Text('unguarded'),
        ),
      ),
    );
    await _back(tester);

    _button(tester, 'Leave').onPressed!();
    guarded.value = false;
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('unguarded'), findsOneWidget);
  });

  testWidgets('the guard removed while Leave waits for the page around: no '
      'page pops', (tester) async {
    final nested = GlobalKey<NavigatorState>();
    final guarded = ValueNotifier(true);
    addTearDown(guarded.dispose);
    final controller = _controller();
    await _pumpApp(tester);
    await _pushGuarded(
      tester,
      controller,
      route: _page(
        _handled(
          nested,
          ValueListenableBuilder(
            valueListenable: guarded,
            builder: (_, show, _) =>
                show ? _guarded(controller) : const Text('unguarded'),
          ),
        ),
      ),
    );
    await _back(tester, nested.currentState);

    _button(tester, 'Leave').onPressed!();
    // The alert's answer, then the frame that opens the guard's scope.
    await tester.pump();
    guarded.value = false;
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('unguarded'), findsOneWidget);
  });

  group('UnsavedChangesGuard accessibility gate', () {
    testWidgets("screen reader: the child's node reads unchanged under the "
        'guard', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(
        tester,
        home: _guarded(
          _controller(),
          child: Semantics(
            container: true,
            label: 'Field',
            child: const SizedBox(width: 40, height: 20),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Field')),
        matchesSemantics(label: 'Field'),
      );
      handle.dispose();
    });

    testWidgets('text scale: the alert shows twice the text size with no '
        'overflow', (tester) async {
      await _pumpApp(tester, size: _phone, textScale: 2);
      await _pushGuarded(tester, _controller());

      await _back(tester);

      _expectAsked();
      expect(tester.takeException(), isNull);
    });

    testWidgets('labels: every target of the alert has a label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, size: _phone);
      await _pushGuarded(tester, _controller());

      await _back(tester);

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('pointer and drag: a tap on the back button, then on Leave, '
        'closes the page', (tester) async {
      await _pumpApp(tester);
      await _pushGuarded(
        tester,
        _controller(),
        route: _page(_guarded(_controller(), child: const BackButton())),
      );

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _choose(tester, 'Leave');

      _expectOnMiddle();
    });

    testWidgets('target size: every target of the alert meets the platform '
        'size', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, size: _phone);
      await _pushGuarded(tester, _controller());

      await _back(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });
  });
}

/// [_nested] with the system back routed into it, as an app does.
Widget _handled(GlobalKey<NavigatorState> key, Widget first) =>
    NavigatorPopHandler<Object?>(
      onPopWithResult: (result) => key.currentState!.maybePop(result),
      child: _nested(key, first),
    );

/// A way out, tried on the pumped tree.
typedef _Attempt = Future<void> Function(WidgetTester tester);

UnsavedChangesGuard _withText({
  String? title,
  String? description,
  String? leaveLabel,
  String? stayLabel,
}) => UnsavedChangesGuard(
  controller: _controller(),
  title: title,
  description: description,
  leaveLabel: leaveLabel,
  stayLabel: stayLabel,
  child: const SizedBox(),
);
