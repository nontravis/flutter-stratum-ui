// A shared element transitions recipe on go_router: a grid of tagged cards
// flies into its detail page, and a button grows into a create page that a
// drag pulls closed. The pages sit in a ShellRoute, beside a bar that stays
// outside its navigator. Run it on any device or browser:
//
//   flutter run -d <device> -t lib/shared_transitions/go_router_recipe.dart
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:go_router/go_router.dart'
    show GoRoute, GoRouter, GoRouterHelper, GoRouterState, ShellRoute;
import 'package:stratum_ui_example/font_licenses.dart';
import 'package:stratum_ui_example/transition_demo.dart'
    show loadTransitionDemoTheme;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerGoogleFontLicenses();
  runApp(await loadGoRouterSharedTransitions());
}

/// The recipe, with the theme it loads.
Future<Widget> loadGoRouterSharedTransitions() async =>
    GoRouterSharedTransitionsApp(themes: await loadTransitionDemoTheme());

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

class GoRouterSharedTransitionsApp extends StatefulWidget {
  const GoRouterSharedTransitionsApp({super.key, required this.themes});

  final StratumThemeSet themes;

  @override
  State<GoRouterSharedTransitionsApp> createState() =>
      _GoRouterSharedTransitionsAppState();
}

class _GoRouterSharedTransitionsAppState
    extends State<GoRouterSharedTransitionsApp> {
  /// Every route builds its page in a `pageBuilder`: go_router's own default
  /// page shows no transition under Flutter's MaterialApp.
  late final GoRouter _router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) => _Shell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => MaterialPage<void>(
              key: state.pageKey,
              child: const _ListPage(),
            ),
          ),
          GoRoute(
            path: '/item/:index',
            pageBuilder: (context, state) =>
                _detail(state, int.parse(state.pathParameters['index']!)),
          ),
          GoRoute(
            path: '/new',
            // A container transform fits only when the new page is the same
            // thing opened up: a button that opens its own create page does.
            // It never fits a peer page, a plain button, a dialog, or a sheet.
            pageBuilder: (context, state) => ContainerTransformPage<void>(
              key: state.pageKey,
              sourceTag: _tagCompose,
              dragToClose: DragToCloseDirection.down,
              child: const _CreatePage(),
            ),
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Stratum shared transitions on go_router',
      routerConfig: _router,
      builder: (context, child) => StratumThemeApplication(
        themes: widget.themes,
        themeMode: ThemeMode.light,
        child: child!,
      ),
    );
  }
}

/// The flight rides the page's own transition, so a fade keeps the page quiet
/// while the card flies.
Page<void> _detail(GoRouterState state, int index) =>
    StratumTransitionPage<void>(
      key: state.pageKey,
      type: ScreenTransitionType.fade,
      child: _DetailPage(index: index),
    );

/// A bar outside the shell's navigator: it holds still while the pages move.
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
      onTap: () => context.push('/item/$index'),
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
      onTap: () => context.push('/new'),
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
