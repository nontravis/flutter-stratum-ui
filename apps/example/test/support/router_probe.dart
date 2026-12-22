import 'package:auto_route/auto_route.dart'
    show
        AutoRoutePage,
        AutoRouter,
        AutoRouterX,
        NamedRouteDef,
        PageRouteInfo,
        RootStackRouter,
        RouteType;
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:go_router/go_router.dart' show GoRoute, GoRouter, ShellRoute;

/// The routers the package works under.
enum RouterKind { navigator, goRouter, autoRoute }

/// The tag the home page's element shares with every page it opens.
const _tag = 'item';

/// A host of [kind] whose home page opens a page with a transition, a
/// container transform page, and an overlay. With [nested], the pages sit in
/// a nested stack beside a bar that stays outside it.
Widget routerProbe(
  RouterKind kind, {
  required bool nested,
  required StratumThemeController theme,
}) {
  final key = ValueKey('${kind.name}-$nested');
  return switch (kind) {
    RouterKind.navigator => _NavigatorProbe(
      key: key,
      nested: nested,
      theme: theme,
    ),
    RouterKind.goRouter => _GoRouterProbe(
      key: key,
      nested: nested,
      theme: theme,
    ),
    RouterKind.autoRoute => _AutoRouteProbe(
      key: key,
      nested: nested,
      theme: theme,
    ),
  };
}

Widget _themed(StratumThemeController theme, Widget child) =>
    StratumThemeApplication.controlled(
      controller: theme,
      themeMode: ThemeMode.light,
      child: child,
    );

/// The box a tagged element shows in.
Widget _element(String name, Alignment alignment, Size size) => Align(
  alignment: alignment,
  child: SizedBox.fromSize(
    size: size,
    child: SharedElement(
      tag: _tag,
      borderRadius: BorderRadius.zero,
      fit: BoxFit.cover,
      child: ColoredBox(key: ValueKey(name), color: const Color(0xFFFF0000)),
    ),
  ),
);

class _Button extends StatelessWidget {
  const _Button({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: const SizedBox(width: 120, height: 48),
  );
}

/// The page that opens the others: it holds the source element.
class _Home extends StatelessWidget {
  const _Home({
    required this.openTransition,
    required this.openContainer,
    this.openContainerRoute,
  });

  final void Function(BuildContext context) openTransition;
  final void Function(BuildContext context) openContainer;

  /// Opens the container transform by a hand-pushed route; null shows no
  /// button for it.
  final void Function(BuildContext context)? openContainerRoute;

  @override
  Widget build(BuildContext context) => ColoredBox(
    key: const ValueKey('home'),
    color: const Color(0xFFFFFFFF),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 80,
          child: _element('homeItem', Alignment.topLeft, const Size(80, 60)),
        ),
        _Button(
          key: const ValueKey('openTransition'),
          onTap: () => openTransition(context),
        ),
        _Button(
          key: const ValueKey('openContainer'),
          onTap: () => openContainer(context),
        ),
        if (openContainerRoute case final openRoute?)
          _Button(
            key: const ValueKey('openContainerRoute'),
            onTap: () => openRoute(context),
          ),
        _Button(
          key: const ValueKey('openOverlay'),
          onTap: () => showAutoModal<void>(
            context,
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(key: ValueKey('overlayBody'), height: 40),
                _Button(
                  key: const ValueKey('closeOverlay'),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// A page that holds the destination element and a back button.
class _Destination extends StatelessWidget {
  const _Destination({
    required this.pageKey,
    required this.itemName,
    required this.back,
  });

  final String pageKey;
  final String itemName;
  final void Function(BuildContext context) back;

  @override
  Widget build(BuildContext context) => ColoredBox(
    key: ValueKey(pageKey),
    color: const Color(0xFFFFFFFF),
    child: Stack(
      children: [
        _element(itemName, Alignment.bottomRight, const Size(160, 120)),
        _Button(key: const ValueKey('back'), onTap: () => back(context)),
      ],
    ),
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
      const SizedBox(key: ValueKey('outside'), height: 40),
    ],
  );
}

class _NavigatorProbe extends StatelessWidget {
  const _NavigatorProbe({super.key, required this.nested, required this.theme});

  final bool nested;
  final StratumThemeController theme;

  @override
  Widget build(BuildContext context) => MaterialApp(
    builder: (context, root) =>
        _themed(theme, nested ? root! : const _PagesNavigator()),
    home: nested ? const _Shell(child: _PagesNavigator()) : null,
  );
}

/// A navigator that takes its pages from a list, and also pushes a route
/// by hand.
class _PagesNavigator extends StatefulWidget {
  const _PagesNavigator();

  @override
  State<_PagesNavigator> createState() => _PagesNavigatorState();
}

class _PagesNavigatorState extends State<_PagesNavigator> {
  late final List<Page<void>> _pages = [
    MaterialPage<void>(
      key: const ValueKey('homePage'),
      child: _Home(
        openTransition: (context) => Navigator.of(context).push(
          PageTransition<void>(
            type: ScreenTransitionType.fade,
            child: _Destination(
              pageKey: 'transitionPage',
              itemName: 'transitionItem',
              back: (context) => Navigator.of(context).pop(),
            ),
          ),
        ),
        openContainer: (_) => setState(
          () => _pages.add(
            ContainerTransformPage<void>(
              key: const ValueKey('containerPage'),
              sourceTag: _tag,
              child: _Destination(
                pageKey: 'containerPage',
                itemName: 'containerItem',
                back: (context) => Navigator.of(context).pop(),
              ),
            ),
          ),
        ),
        openContainerRoute: (context) => Navigator.of(context).push(
          ContainerTransformRoute<void>(
            sourceTag: _tag,
            builder: (_) => _Destination(
              pageKey: 'containerRoutePage',
              itemName: 'containerRouteItem',
              back: (context) => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) => Navigator(
    pages: List.of(_pages),
    onDidRemovePage: (page) => setState(() => _pages.remove(page)),
  );
}

class _GoRouterProbe extends StatefulWidget {
  const _GoRouterProbe({super.key, required this.nested, required this.theme});

  final bool nested;
  final StratumThemeController theme;

  @override
  State<_GoRouterProbe> createState() => _GoRouterProbeState();
}

class _GoRouterProbeState extends State<_GoRouterProbe> {
  late final GoRouter _router = GoRouter(
    routes: widget.nested
        ? [
            ShellRoute(
              builder: (context, state, child) => _Shell(child: child),
              routes: _routes,
            ),
          ]
        : _routes,
  );

  List<GoRoute> get _routes => [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => MaterialPage<void>(
        key: state.pageKey,
        child: _Home(
          openTransition: (context) => GoRouter.of(context).push('/transition'),
          openContainer: (context) => GoRouter.of(context).push('/container'),
        ),
      ),
    ),
    GoRoute(
      path: '/transition',
      pageBuilder: (context, state) => StratumTransitionPage<void>(
        key: state.pageKey,
        type: ScreenTransitionType.fade,
        child: _Destination(
          pageKey: 'transitionPage',
          itemName: 'transitionItem',
          back: (context) => GoRouter.of(context).pop(),
        ),
      ),
    ),
    GoRoute(
      path: '/container',
      pageBuilder: (context, state) => ContainerTransformPage<void>(
        key: state.pageKey,
        sourceTag: _tag,
        child: _Destination(
          pageKey: 'containerPage',
          itemName: 'containerItem',
          back: (context) => GoRouter.of(context).pop(),
        ),
      ),
    ),
  ];

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    routerConfig: _router,
    builder: (context, child) => _themed(widget.theme, child!),
  );
}

class _AutoRouteProbe extends StatefulWidget {
  const _AutoRouteProbe({super.key, required this.nested, required this.theme});

  final bool nested;
  final StratumThemeController theme;

  @override
  State<_AutoRouteProbe> createState() => _AutoRouteProbeState();
}

class _AutoRouteProbeState extends State<_AutoRouteProbe> {
  /// Routes with no code generation: a [NamedRouteDef] builds each page, and
  /// a custom route type builds each route.
  late final RootStackRouter _router = RootStackRouter.build(
    routes: widget.nested
        ? [
            NamedRouteDef(
              name: 'ShellRoute',
              path: '/',
              initial: true,
              builder: (context, data) => _Shell(child: AutoRouter()),
              children: _routes(''),
            ),
          ]
        : _routes('/'),
  );

  List<NamedRouteDef> _routes(String prefix) => [
    NamedRouteDef(
      name: 'HomeRoute',
      path: '${prefix}home',
      initial: true,
      builder: (context, data) => _Home(
        openTransition: (context) =>
            context.router.push(const PageRouteInfo('TransitionRoute')),
        openContainer: (context) =>
            context.router.push(const PageRouteInfo('ContainerRoute')),
      ),
    ),
    NamedRouteDef(
      name: 'TransitionRoute',
      path: '${prefix}transition',
      type: RouteType.custom(
        customRouteBuilder: <T>(context, child, AutoRoutePage<T> page) =>
            PageTransition<T>(
              type: ScreenTransitionType.fade,
              child: child,
              settings: page,
            ),
      ),
      builder: (context, data) => _Destination(
        pageKey: 'transitionPage',
        itemName: 'transitionItem',
        back: (context) => context.router.maybePop(),
      ),
    ),
    NamedRouteDef(
      name: 'ContainerRoute',
      path: '${prefix}container',
      type: RouteType.custom(
        customRouteBuilder: <T>(context, child, AutoRoutePage<T> page) =>
            ContainerTransformRoute<T>(
              builder: (_) => child,
              sourceTag: _tag,
              settings: page,
            ),
      ),
      builder: (context, data) => _Destination(
        pageKey: 'containerPage',
        itemName: 'containerItem',
        back: (context) => context.router.maybePop(),
      ),
    ),
  ];

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    routerConfig: _router.config(),
    builder: (context, child) => _themed(widget.theme, child!),
  );
}
