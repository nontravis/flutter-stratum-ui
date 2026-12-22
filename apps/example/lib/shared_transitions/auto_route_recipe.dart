// A shared element transitions recipe on auto_route: a grid of tagged cards
// flies into its detail page, and a button grows into a create page that a
// drag pulls closed. The pages sit in a nested AutoRouter, beside a bar that
// stays outside it. The routes are built by hand, so the recipe needs no code
// generation. Run it on any device or browser:
//
//   flutter run -d <device> -t lib/shared_transitions/auto_route_recipe.dart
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
import 'package:stratum_ui_example/font_licenses.dart';
import 'package:stratum_ui_example/transition_demo.dart'
    show loadTransitionDemoTheme;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerGoogleFontLicenses();
  runApp(await loadAutoRouteSharedTransitions());
}

/// The recipe, with the theme it loads.
Future<Widget> loadAutoRouteSharedTransitions() async =>
    AutoRouteSharedTransitionsApp(themes: await loadTransitionDemoTheme());

const _tagCompose = 'compose';

/// The tag a card shares with its detail page.
String _tagOf(int index) => 'item-$index';

const _palette = [
  Color(0xFF1B5E20),
  Color(0xFF0D47A1),
  Color(0xFF4A148C),
  Color(0xFF880E4F),
  Color(0xFFBF360C),
  Color(0xFF263238),
];

class AutoRouteSharedTransitionsApp extends StatefulWidget {
  const AutoRouteSharedTransitionsApp({super.key, required this.themes});

  final StratumThemeSet themes;

  @override
  State<AutoRouteSharedTransitionsApp> createState() =>
      _AutoRouteSharedTransitionsAppState();
}

class _AutoRouteSharedTransitionsAppState
    extends State<AutoRouteSharedTransitionsApp> {
  /// A [NamedRouteDef] builds each page, and a custom route type builds each
  /// route.
  late final RootStackRouter _router = RootStackRouter.build(
    routes: [
      NamedRouteDef(
        name: 'ShellRoute',
        path: '/',
        initial: true,
        builder: (context, data) => _Shell(child: AutoRouter()),
        children: [
          NamedRouteDef(
            name: 'ListRoute',
            path: 'list',
            initial: true,
            builder: (context, data) => const _ListPage(),
          ),
          NamedRouteDef(
            name: 'ItemRoute',
            path: 'item/:index',
            // The flight rides the page's own transition, so a fade keeps the
            // page quiet while the card flies.
            type: RouteType.custom(
              customRouteBuilder: <T>(context, child, AutoRoutePage<T> page) =>
                  PageTransition<T>(
                    type: ScreenTransitionType.fade,
                    child: child,
                    settings: page,
                  ),
            ),
            builder: (context, data) =>
                _DetailPage(index: data.params.getInt('index')),
          ),
          NamedRouteDef(
            name: 'NewRoute',
            path: 'new',
            // A container transform fits only when the new page is the same
            // thing opened up: a button that opens its own create page does.
            // It never fits a peer page, a plain button, a dialog, or a sheet.
            type: RouteType.custom(
              customRouteBuilder: <T>(context, child, AutoRoutePage<T> page) =>
                  ContainerTransformRoute<T>(
                    builder: (_) => child,
                    sourceTag: _tagCompose,
                    dragToClose: DragToCloseDirection.down,
                    settings: page,
                  ),
            ),
            builder: (context, data) => const _CreatePage(),
          ),
        ],
      ),
    ],
  );

  /// Built once: a new config on each build would swap the router's
  /// delegates.
  late final _config = _router.config();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Stratum shared transitions on auto_route',
      routerConfig: _config,
      builder: (context, child) => StratumThemeApplication(
        themes: widget.themes,
        themeMode: ThemeMode.light,
        child: child!,
      ),
    );
  }
}

/// A bar outside the nested AutoRouter: it holds still while the pages move.
class _Shell extends StatelessWidget {
  const _Shell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: child),
          const SizedBox(
            key: ValueKey('outside'),
            height: kMinInteractiveDimension,
            child: Center(child: Text('Outside the nested stack')),
          ),
        ],
      ),
    );
  }
}

class _ListPage extends StatelessWidget {
  const _ListPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('recipeList'),
      appBar: AppBar(title: const Text('Items')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (var index = 0; index < _palette.length; index++)
            _Card(index: index),
        ],
      ),
      floatingActionButton: const _ComposeButton(),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    // The tap surface gives the card its button semantics, focus ring, and
    // hover and press look; the tag marks only the picture the flight morphs.
    return StratumInkWell(
      key: ValueKey('item-$index'),
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.router.push(
        PageRouteInfo('ItemRoute', rawPathParams: {'index': index}),
      ),
      child: SharedElement(
        tag: _tagOf(index),
        borderRadius: BorderRadius.circular(16),
        fit: BoxFit.cover,
        child: _Swatch(index: index),
      ),
    );
  }
}

/// The picture a card and its detail page share.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _palette[index],
      child: Center(
        child: Text(
          'Item ${index + 1}',
          style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 20),
        ),
      ),
    );
  }
}

class _DetailPage extends StatelessWidget {
  const _DetailPage({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('detailPage'),
      appBar: AppBar(title: Text('Item ${index + 1}')),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: SharedElement(
              tag: _tagOf(index),
              borderRadius: BorderRadius.zero,
              fit: BoxFit.cover,
              child: _Swatch(index: index),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('The card flew here, and flies back on a pop.'),
          ),
        ],
      ),
    );
  }
}

class _ComposeButton extends StatelessWidget {
  const _ComposeButton();

  @override
  Widget build(BuildContext context) {
    return StratumInkWell(
      key: const ValueKey('compose'),
      borderRadius: BorderRadius.circular(28),
      onTap: () => context.router.push(const PageRouteInfo('NewRoute')),
      child: SharedElement(
        tag: _tagCompose,
        borderRadius: BorderRadius.circular(28),
        fit: BoxFit.cover,
        child: const ColoredBox(
          color: Color(0xFF0D47A1),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(PhosphorIconsRegular.plus, color: Color(0xFFFFFFFF)),
                SizedBox(width: 8),
                Text('New', style: TextStyle(color: Color(0xFFFFFFFF))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreatePage extends StatelessWidget {
  const _CreatePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('createPage'),
      appBar: AppBar(title: const Text('New item')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Drag this page down to close it.'),
      ),
    );
  }
}
