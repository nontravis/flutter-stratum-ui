import 'package:auto_route/auto_route.dart'
    show AutoRouter, AutoRouterX, NamedRouteDef, PageRouteInfo, RootStackRouter;
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart'
    show GoRoute, GoRouter, GoRouterHelper, RouteBase, ShellRoute;

/// The routers an app may hand the guard's page to.
enum _RouterKind { navigator, goRouter, autoRoute }

/// The home page: a tap opens the guarded one.
class _Home extends StatelessWidget {
  const _Home({required this.open});

  final void Function(BuildContext context) open;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => open(context),
    child: const Center(child: Text('home')),
  );
}

class _Form extends StatelessWidget {
  const _Form({required this.changes});

  final UnsavedChangesController changes;

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
    controller: changes,
    child: const Center(child: Text('form')),
  );
}

/// The shell of a nested stack: the bar sits outside the stack's navigator.
class _Shell extends StatelessWidget {
  const _Shell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(child: child),
      const Text('outside'),
    ],
  );
}

/// The nested stack of a plain [Navigator], which hands it the system back.
class _InnerNavigator extends StatefulWidget {
  const _InnerNavigator({required this.home});

  final Widget home;

  @override
  State<_InnerNavigator> createState() => _InnerNavigatorState();
}

class _InnerNavigatorState extends State<_InnerNavigator> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => NavigatorPopHandler<Object?>(
    onPopWithResult: (result) => _navigator.currentState!.maybePop(result),
    child: Navigator(
      key: _navigator,
      onGenerateRoute: (_) =>
          MaterialPageRoute<void>(builder: (_) => widget.home),
    ),
  );
}

/// An app on [kind] whose home page opens the guarded page. With [nested],
/// both sit in a nested stack.
Widget _host(
  _RouterKind kind, {
  required bool nested,
  required UnsavedChangesController changes,
  required StratumThemeController theme,
}) {
  Widget themed(BuildContext context, Widget? child) =>
      StratumThemeApplication.controlled(
        controller: theme,
        themeMode: ThemeMode.light,
        child: child!,
      );

  switch (kind) {
    case _RouterKind.navigator:
      final home = _Home(
        open: (context) => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => _Form(changes: changes)),
        ),
      );
      return MaterialApp(
        builder: themed,
        home: nested ? _Shell(child: _InnerNavigator(home: home)) : home,
      );
    case _RouterKind.goRouter:
      final routes = <RouteBase>[
        GoRoute(
          path: '/',
          builder: (_, _) => _Home(open: (context) => context.push('/form')),
        ),
        GoRoute(
          path: '/form',
          onExit: (_, _) => changes.confirmLeave(),
          builder: (_, _) => _Form(changes: changes),
        ),
      ];
      final router = GoRouter(
        routes: nested
            ? [
                ShellRoute(
                  builder: (_, _, child) => _Shell(child: child),
                  routes: routes,
                ),
              ]
            : routes,
      );
      addTearDown(router.dispose);
      return MaterialApp.router(routerConfig: router, builder: themed);
    case _RouterKind.autoRoute:
      List<NamedRouteDef> routes(String prefix) => [
        NamedRouteDef(
          name: 'HomeRoute',
          path: '${prefix}home',
          initial: true,
          builder: (_, _) => _Home(
            open: (context) =>
                context.router.push(const PageRouteInfo('FormRoute')),
          ),
        ),
        NamedRouteDef(
          name: 'FormRoute',
          path: '${prefix}form',
          builder: (_, _) => _Form(changes: changes),
        ),
      ];
      final router = RootStackRouter.build(
        routes: nested
            ? [
                NamedRouteDef(
                  name: 'ShellRoute',
                  path: '/',
                  initial: true,
                  builder: (_, _) => _Shell(child: AutoRouter()),
                  children: routes(''),
                ),
              ]
            : routes('/'),
      );
      addTearDown(router.dispose);
      return MaterialApp.router(routerConfig: router.config(), builder: themed);
  }
}

void main() {
  for (final kind in _RouterKind.values) {
    for (final nested in [false, true]) {
      testWidgets('a back press asks, and Leave closes the page, on '
          '${kind.name}${nested ? ' in a nested stack' : ''}', (tester) async {
        final theme = (await tester.runAsync(
          () =>
              StratumThemeController.preload(googleFontsTimeout: Duration.zero),
        ))!;
        final changes = UnsavedChangesController(hasUnsavedChanges: true);
        addTearDown(changes.dispose);
        await tester.pumpWidget(
          _host(kind, nested: nested, changes: changes, theme: theme),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('home'));
        await tester.pumpAndSettle();
        expect(find.text('outside'), nested ? findsOneWidget : findsNothing);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.byType(StratumAlertModal), findsOneWidget);
        expect(find.text('form'), findsOneWidget);
        await tester.tap(find.text('Leave'));
        await tester.pumpAndSettle();
        expect(find.byType(StratumAlertModal), findsNothing);
        expect(find.text('form'), findsNothing);
        expect(find.text('home'), findsOneWidget);
      });
    }
  }
}
