import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _title = 'Leave without saving?';

final Finder _alert = find.byType(StratumAlertModal);

UnsavedChangesController _controller({bool unsaved = true}) {
  final controller = UnsavedChangesController(hasUnsavedChanges: unsaved);
  addTearDown(controller.dispose);
  return controller;
}

Widget _themed(BuildContext context, Widget? child) => StratumThemeApplication(
  themes: StratumThemeSet(light: defaultThemeSet.light),
  themeMode: ThemeMode.light,
  child: child!,
);

Widget _guarded(
  UnsavedChangesController controller, {
  Widget child = const Text('form'),
}) => UnsavedChangesGuard(controller: controller, child: child);

/// A `home` page at `/` with the guarded one at `/form` over it, whose leave
/// check is [onExit], by default the controller's.
Future<GoRouter> _pumpRouter(
  WidgetTester tester,
  UnsavedChangesController controller, {
  Widget? page,
  ExitCallback? onExit,
}) async {
  final router = GoRouter(
    initialLocation: '/form',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('home')),
        routes: [
          GoRoute(
            path: 'form',
            onExit: onExit ?? (_, _) => controller.confirmLeave(),
            builder: (_, _) => Scaffold(body: page ?? _guarded(controller)),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(routerConfig: router, builder: _themed),
  );
  await tester.pumpAndSettle();
  return router;
}

/// A `form` page under `home` and a `next` page over it, both guarded by
/// [controller] and checked by it. While [isNextGuarded] is false, `next`
/// holds no guard.
Future<GoRouter> _pumpTwoPages(
  WidgetTester tester,
  UnsavedChangesController controller, {
  ValueListenable<bool>? isNextGuarded,
}) async {
  Widget next(BuildContext context, bool isGuarded, Widget? _) => isGuarded
      ? _guarded(controller, child: const Text('next'))
      : const Text('next');
  final router = GoRouter(
    initialLocation: '/form/next',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('home')),
        routes: [
          GoRoute(
            path: 'form',
            onExit: (_, _) => controller.confirmLeave(),
            builder: (_, _) => Scaffold(body: _guarded(controller)),
            routes: [
              GoRoute(
                path: 'next',
                onExit: (_, _) => controller.confirmLeave(),
                builder: (_, _) => Scaffold(
                  body: ValueListenableBuilder(
                    valueListenable:
                        isNextGuarded ?? const AlwaysStoppedAnimation(true),
                    builder: next,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(routerConfig: router, builder: _themed),
  );
  await tester.pumpAndSettle();
  return router;
}

String _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path;

/// Sends [call] the way the platform does, over `flutter/navigation`.
Future<void> _platform(WidgetTester tester, MethodCall call) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(call),
    (_) {},
  );
  await tester.pumpAndSettle();
}

/// Opens a modal guarded by [controller] on the root navigator, over the page.
Future<void> _openGuardedModal(
  WidgetTester tester,
  UnsavedChangesController controller,
) async {
  unawaited(
    showCenterModal<void>(
      tester.element(find.text('form')),
      builder: (_) => ModalLayout(
        body: _guarded(controller, child: const Text('modal form')),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with nothing unsaved the router leaves at once', (tester) async {
    final router = await _pumpRouter(tester, _controller(unsaved: false));

    router.go('/');
    await tester.pumpAndSettle();

    expect(_alert, findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets("the router's own move opens the alert, and Leave completes it", (
    tester,
  ) async {
    final router = await _pumpRouter(tester, _controller());

    router.go('/');
    await tester.pumpAndSettle();

    expect(find.text(_title), findsOneWidget);
    expect(find.text('form'), findsOneWidget);
    await _tap(tester, 'Leave');
    expect(_alert, findsNothing);
    expect(find.text('form'), findsNothing);
    expect(_location(router), '/');
  });

  testWidgets('Stay keeps the page and its location', (tester) async {
    final router = await _pumpRouter(tester, _controller());

    router.go('/');
    await tester.pumpAndSettle();
    await _tap(tester, 'Stay');

    expect(_alert, findsNothing);
    expect(find.text('form'), findsOneWidget);
    expect(_location(router), '/form');
  });

  testWidgets('a back press, then Leave, asks once though the router checks '
      'too', (tester) async {
    final controller = _controller();
    var checks = 0;
    final router = await _pumpRouter(
      tester,
      controller,
      onExit: (_, _) {
        checks++;
        return controller.confirmLeave();
      },
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_alert, findsOneWidget);
    await _tap(tester, 'Leave');

    expect(checks, 1);
    expect(_alert, findsNothing);
    expect(_location(router), '/');
  });

  testWidgets('a second way out while the alert shows opens no second alert, '
      'and both get the one answer', (tester) async {
    final controller = _controller();
    await _pumpRouter(tester, controller);

    final first = controller.confirmLeave();
    final second = controller.confirmLeave();
    await tester.pumpAndSettle();

    expect(second, same(first));
    expect(_alert, findsOneWidget);
    await _tap(tester, 'Stay');
    expect(await first, isFalse);
  });

  testWidgets('after Leave, a router that keeps the page asks again the next '
      'time', (tester) async {
    final controller = _controller();
    final router = await _pumpRouter(
      tester,
      controller,
      onExit: (_, _) async {
        await controller.confirmLeave();
        return false;
      },
    );

    router.go('/');
    await tester.pumpAndSettle();
    await _tap(tester, 'Leave');
    expect(find.text('form'), findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();

    expect(_alert, findsOneWidget);
  });

  testWidgets("a parent route's check of the same move asks no second time", (
    tester,
  ) async {
    final controller = _controller();
    final router = GoRouter(
      initialLocation: '/account/form',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: '/account',
          onExit: (_, _) => controller.confirmLeave(),
          builder: (_, _) => const Scaffold(body: Text('account')),
          routes: [
            GoRoute(
              path: 'form',
              onExit: (_, _) => controller.confirmLeave(),
              builder: (_, _) => Scaffold(body: _guarded(controller)),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, builder: _themed),
    );
    await tester.pumpAndSettle();

    router.go('/');
    await tester.pumpAndSettle();
    await _tap(tester, 'Leave');

    expect(_alert, findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets("changes saved in the same turn as the router's move ask "
      'nothing', (tester) async {
    final controller = _controller();
    final router = await _pumpRouter(tester, controller);

    controller.hasUnsavedChanges = false;
    router.go('/');
    await tester.pumpAndSettle();

    expect(_alert, findsNothing);
    expect(_location(router), '/');
  });

  testWidgets('a browser back press under a router asks through the leave '
      'check', (tester) async {
    final router = await _pumpRouter(tester, _controller());

    await _platform(
      tester,
      const MethodCall('pushRouteInformation', {
        'location': '/',
        'state': null,
      }),
    );

    expect(_alert, findsOneWidget);
    await _tap(tester, 'Leave');
    expect(_location(router), '/');
    expect(find.text('form'), findsNothing);
  });

  testWidgets('a browser back press with no router asks through the page', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        builder: _themed,
        home: const Scaffold(body: Text('home')),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(body: _guarded(_controller())),
      ),
    );
    await tester.pumpAndSettle();

    await _platform(tester, const MethodCall('popRoute'));

    expect(_alert, findsOneWidget);
    expect(find.text('form'), findsOneWidget);
  });

  testWidgets("the app's own pop with changes still unsaved asks through the "
      'leave check', (tester) async {
    final router = await _pumpRouter(tester, _controller());

    Navigator.of(tester.element(find.text('form'))).pop();
    await tester.pumpAndSettle();

    expect(_alert, findsOneWidget);
    await _tap(tester, 'Leave');
    expect(_location(router), '/');
  });

  testWidgets('with no guard on the page the router leaves', (tester) async {
    final router = await _pumpRouter(
      tester,
      _controller(),
      page: const Text('form'),
    );

    router.go('/');
    await tester.pumpAndSettle();

    expect(_alert, findsNothing);
    expect(_location(router), '/');
  });

  testWidgets('with two guards on one page, asking for either one opens one '
      'alert', (tester) async {
    final first = _controller();
    final second = _controller();
    await _pumpRouter(
      tester,
      first,
      page: Column(
        children: [
          _guarded(first),
          _guarded(second, child: const Text('more')),
        ],
      ),
    );

    final answers = (first.confirmLeave(), second.confirmLeave());
    await tester.pumpAndSettle();

    expect(answers.$2, same(answers.$1));
    expect(_alert, findsOneWidget);
  });

  testWidgets('two guards of one controller on two pages ask once, and a '
      "parent route's check asks no second time", (tester) async {
    final controller = _controller();
    final router = await _pumpTwoPages(tester, controller);

    final answers = [controller.confirmLeave(), controller.confirmLeave()];
    await tester.pumpAndSettle();
    expect(answers.last, same(answers.first));
    expect(_alert, findsOneWidget);
    await _tap(tester, 'Stay');

    router.go('/');
    await tester.pumpAndSettle();
    expect(_alert, findsOneWidget);
    await _tap(tester, 'Leave');

    expect(_alert, findsNothing);
    expect(_location(router), '/');
  });

  testWidgets('a back press on two pages of one controller, then Leave, asks '
      'once, and the page left behind asks again', (tester) async {
    final router = await _pumpTwoPages(tester, _controller());

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await _tap(tester, 'Leave');

    expect(_alert, findsNothing);
    expect(_location(router), '/form');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_alert, findsOneWidget);
  });

  testWidgets('a Leave the app made moot pops nothing, though another page '
      'holds a guard of the same controller', (tester) async {
    final isNextGuarded = ValueNotifier(true);
    addTearDown(isNextGuarded.dispose);
    final router = await _pumpTwoPages(
      tester,
      _controller(),
      isNextGuarded: isNextGuarded,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    isNextGuarded.value = false;
    await tester.pumpAndSettle();

    expect(_location(router), '/form/next');
  });

  testWidgets('changes saved while the alert shows make the next check leave '
      'at once', (tester) async {
    final controller = _controller();
    await _pumpRouter(tester, controller);
    final first = controller.confirmLeave();
    await tester.pumpAndSettle();

    controller.hasUnsavedChanges = false;

    bool? second;
    unawaited(controller.confirmLeave().then((leave) => second = leave));
    await tester.pump();

    expect(second, isTrue);
    expect(_alert, findsOneWidget);
    await _tap(tester, 'Stay');
    expect(await first, isFalse);
  });

  for (final isInnerFirst in [true, false]) {
    testWidgets("a router's check of a guard around a nested navigator and of "
        'one inside it, ${isInnerFirst ? 'inner' : 'outer'} first, asks once', (
      tester,
    ) async {
      final outer = _controller();
      final inner = _controller();
      final asked = isInnerFirst ? [inner, outer] : [outer, inner];
      final router = await _pumpRouter(
        tester,
        outer,
        onExit: (_, _) async =>
            await asked.first.confirmLeave() && await asked.last.confirmLeave(),
        page: _guarded(
          outer,
          child: Navigator(
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => _guarded(inner)),
          ),
        ),
      );

      router.go('/');
      await tester.pumpAndSettle();
      await _tap(tester, 'Leave');

      expect(_alert, findsNothing);
      expect(_location(router), '/');
    });
  }

  testWidgets("a router's check of a page while the alert of a modal over it "
      'shows opens no second alert, and Leave answers both', (tester) async {
    final page = _controller();
    final modal = _controller();
    final router = await _pumpRouter(tester, page);
    await _openGuardedModal(tester, modal);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_alert, findsOneWidget);

    router.go('/');
    await tester.pumpAndSettle();
    expect(_alert, findsOneWidget);
    await _tap(tester, 'Leave');

    expect(tester.takeException(), isNull);
    expect(_alert, findsNothing);
    expect(find.byType(ModalLayout), findsNothing);
    expect(_location(router), '/');
  });

  testWidgets("a router's check of a modal, then of the page under it, asks "
      'once', (tester) async {
    final page = _controller();
    final modal = _controller();
    final router = await _pumpRouter(
      tester,
      page,
      onExit: (_, _) async =>
          await modal.confirmLeave() && await page.confirmLeave(),
    );
    await _openGuardedModal(tester, modal);

    router.go('/');
    await tester.pumpAndSettle();
    await _tap(tester, 'Leave');

    expect(_alert, findsNothing);
    expect(_location(router), '/');
  });

  testWidgets("a router's check that joins the alert of an inner page's back "
      'asks no second time for the page around', (tester) async {
    final outer = _controller();
    final inner = _controller();
    final nested = GlobalKey<NavigatorState>();
    final router = await _pumpRouter(
      tester,
      outer,
      onExit: (_, _) async =>
          await inner.confirmLeave() && await outer.confirmLeave(),
      page: _guarded(
        outer,
        child: Navigator(
          key: nested,
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const Text('first')),
        ),
      ),
    );
    nested.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => _guarded(inner)),
    );
    await tester.pumpAndSettle();
    nested.currentState!.maybePop();
    await tester.pumpAndSettle();

    router.go('/');
    await tester.pumpAndSettle();
    expect(_alert, findsOneWidget);
    await _tap(tester, 'Leave');

    expect(_alert, findsNothing);
    expect(_location(router), '/');
  });

  testWidgets('a guard that takes the place of another on one controller '
      'answers for it', (tester) async {
    final controller = _controller();
    Future<void> pump(Key key) => tester.pumpWidget(
      MaterialApp(
        builder: _themed,
        home: Scaffold(
          body: KeyedSubtree(key: key, child: _guarded(controller)),
        ),
      ),
    );

    await pump(const ValueKey('old'));
    await pump(const ValueKey('new'));
    await tester.pumpAndSettle();
    final answer = controller.confirmLeave();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_alert, findsOneWidget);
    await _tap(tester, 'Stay');
    expect(await answer, isFalse);
  });
}
