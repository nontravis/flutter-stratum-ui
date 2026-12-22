// A deep link recipe on go_router: a link opens its page after the splash, a
// link behind sign-in carries `from` through sign-in, and the router lives
// outside the Stratum app builder. Run it on any device or browser:
//
//   flutter run -d <device> -t lib/deep_link_recipe.dart
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:go_router/go_router.dart'
    show GoRoute, GoRouter, GoRouterHelper, GoRouterState;
import 'package:stratum_ui_example/font_licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerGoogleFontLicenses();
  runApp(await loadDeepLinkRecipe());
}

/// The deep link recipe, on a router built once, here: a router made inside
/// the app builder would restart at its first page on every rebuild and lose
/// the link it opened.
Future<Widget> loadDeepLinkRecipe() async {
  final signedIn = ValueNotifier(false);
  return DeepLinkRecipeApp(
    router: buildDeepLinkRouter(signedIn),
    signedIn: signedIn,
    ownsRouter: true,
  );
}

const _accountPath = '/account';
const _signInPath = '/sign-in';

/// Whether [location] is [path] or a page under it.
bool _isUnder(String path, String location) =>
    location == path || location.startsWith('$path/');

/// The location a sign-in may return to: a path on this app, never another
/// host and never the sign-in page itself; null for anything else. It checks
/// the exact string the router receives, since parsing removes dot segments
/// and re-serializing can turn `/..//host/x` into `//host/x`, and a segment
/// that decodes to a slash or backslash names no page here. The router's
/// guard only shapes the screens: the backend must still authorize every
/// request.
String? _returnLocation(String? from) {
  if (from == null) return null;
  final target = Uri.tryParse(from)?.toString();
  final uri = target == null ? null : Uri.tryParse(target);
  if (target == null ||
      uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      !target.startsWith('/') ||
      target.startsWith('//') ||
      uri.pathSegments.any((s) => s.contains('/') || s.contains(r'\')) ||
      uri.path == _signInPath) {
    return null;
  }
  return target;
}

/// A router of `/`, `/item/:id`, `/account` (behind sign-in), and
/// `/sign-in`; it re-checks its redirect each time [signedIn] changes.
GoRouter buildDeepLinkRouter(ValueNotifier<bool> signedIn) => GoRouter(
  refreshListenable: signedIn,
  redirect: (context, state) {
    if (_isUnder(_accountPath, state.matchedLocation) && !signedIn.value) {
      return Uri(
        path: _signInPath,
        queryParameters: {'from': state.uri.toString()},
      ).toString();
    }
    if (state.matchedLocation == _signInPath && signedIn.value) {
      return _returnLocation(state.uri.queryParameters['from']) ?? '/';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) =>
          _page(state, 'home', 'Deep link recipe', const _HomeBody()),
    ),
    GoRoute(
      path: '/item/:id',
      pageBuilder: (context, state) => _page(
        state,
        'item',
        'Item ${state.pathParameters['id']}',
        const _BackToHome(),
      ),
    ),
    GoRoute(
      path: _accountPath,
      pageBuilder: (context, state) =>
          _page(state, 'account', 'Account', const _BackToHome()),
    ),
    GoRoute(
      path: _signInPath,
      pageBuilder: (context, state) =>
          _page(state, 'sign-in', 'Sign in', _SignInBody(signedIn: signedIn)),
    ),
  ],
);

Page<void> _page(GoRouterState state, String name, String title, Widget body) =>
    MaterialPage<void>(
      key: state.pageKey,
      child: Scaffold(
        key: ValueKey('page:$name'),
        appBar: AppBar(title: Text(title)),
        body: body,
      ),
    );

/// The recipe: the splash, then the Stratum app around [router].
///
/// The splash holds a link the platform pushes while it shows and hands it
/// to [router] once the app is up.
class DeepLinkRecipeApp extends StatefulWidget {
  const DeepLinkRecipeApp({
    super.key,
    required this.router,
    required this.signedIn,
    this.ownsRouter = false,
  });

  /// Built by the caller, outside the Stratum app builder.
  final GoRouter router;

  /// Whether the user is signed in; the router listens to the same notifier.
  final ValueNotifier<bool> signedIn;

  /// Whether the app disposes [router] and [signedIn] when it leaves the
  /// tree; the recipe's own loader builds them, so it sets this.
  final bool ownsRouter;

  @override
  State<DeepLinkRecipeApp> createState() => _DeepLinkRecipeAppState();
}

class _DeepLinkRecipeAppState extends State<DeepLinkRecipeApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void dispose() {
    if (widget.ownsRouter) {
      widget.router.dispose();
      widget.signedIn.dispose();
    }
    super.dispose();
  }

  void _switchThemeMode() => setState(
    () => _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light,
  );

  @override
  Widget build(BuildContext context) {
    return StratumSplashScreen<void>(
      themeMode: _themeMode,
      postload: (context, controller) async {},
      builder: (context, state) => switch (state) {
        StratumSplashLoadingTheme() ||
        StratumSplashLoadingApp() => const ColoredBox(color: Color(0xFFFFFFFF)),
        // The state carries `error` and `stackTrace`: report them to your
        // own logger, and show the user a fixed message.
        StratumSplashFailed(:final retry) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'The recipe could not start.',
                textDirection: TextDirection.ltr,
              ),
              FilledButton(onPressed: retry, child: const Text('Try again')),
            ],
          ),
        ),
        StratumSplashDone(:final controller) => StratumApplication(
          controller: controller,
          themeMode: _themeMode,
          appBuilder: (context, stratum) => MaterialApp.router(
            title: 'Stratum deep link recipe',
            routerConfig: widget.router,
            theme: stratum.theme,
            darkTheme: stratum.darkTheme,
            themeMode: stratum.themeMode,
            builder: (context, child) => stratum.builder(
              context,
              _ThemeModeSwitch(onSwitch: _switchThemeMode, child: child!),
            ),
          ),
        ),
      },
    );
  }
}

/// Lets a page under the app switch the theme mode, which rebuilds the app
/// builder.
class _ThemeModeSwitch extends InheritedWidget {
  const _ThemeModeSwitch({required this.onSwitch, required super.child});

  final VoidCallback onSwitch;

  static VoidCallback of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ThemeModeSwitch>()!.onSwitch;

  @override
  bool updateShouldNotify(_ThemeModeSwitch oldWidget) => false;
}

/// The platform settings and site files a Developer copies into their own
/// project; the example's native projects name no host, so none carries them.
const _androidFilter =
    '<intent-filter android:autoVerify="true">\n'
    '  <action android:name="android.intent.action.VIEW" />\n'
    '  <category android:name="android.intent.category.DEFAULT" />\n'
    '  <category android:name="android.intent.category.BROWSABLE" />\n'
    '  <data android:scheme="https" android:host="example.com" />\n'
    '</intent-filter>';

const _iosDomain = 'applinks:example.com';

const _webStrategy = 'usePathUrlStrategy()';

const _siteFiles =
    '/.well-known/assetlinks.json\n'
    '/.well-known/apple-app-site-association';

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      style: const WidgetStyle(padding: EdgeInsets.all(24)),
      scroll: const Scroll(),
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: 16,
      children: [
        const Text('Open a link from the platform while the splash shows.'),
        const _SwitchThemeModeButton(),
        const Text('Android, in AndroidManifest.xml, inside the activity:'),
        const SelectableText(_androidFilter),
        const Text('iOS, an Associated Domains entry in the app target:'),
        const SelectableText(_iosDomain),
        const Text('Web, before runApp, in main():'),
        const SelectableText(_webStrategy),
        const Text('Site files, served over https from the host:'),
        const SelectableText(_siteFiles),
      ],
    );
  }
}

class _SwitchThemeModeButton extends StatelessWidget {
  const _SwitchThemeModeButton();

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const ValueKey('switchThemeMode'),
      onPressed: _ThemeModeSwitch.of(context),
      child: const Text('Switch theme mode'),
    );
  }
}

class _BackToHome extends StatelessWidget {
  const _BackToHome();

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      style: const WidgetStyle(padding: EdgeInsets.all(24)),
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: 16,
      children: [
        FilledButton(
          onPressed: () => context.go('/'),
          child: const Text('Home'),
        ),
        const _SwitchThemeModeButton(),
      ],
    );
  }
}

class _SignInBody extends StatelessWidget {
  const _SignInBody({required this.signedIn});

  final ValueNotifier<bool> signedIn;

  @override
  Widget build(BuildContext context) {
    return ColumnLayout(
      style: const WidgetStyle(padding: EdgeInsets.all(24)),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton(
          onPressed: () => signedIn.value = true,
          child: const Text('Sign in now'),
        ),
      ],
    );
  }
}
