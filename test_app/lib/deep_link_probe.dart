import 'package:flutter_stratum_ui/flutter_stratum_ui.dart'
    show StratumSplashDone, StratumSplashScreen, StratumSplashState;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How long `postload` holds the first frame before the app takes over.
const deepLinkProbeHold = Duration(seconds: 1);

/// The semantics id of the linked page's text.
const deepLinkProbeItemId = 'deep_link_probe.item';

/// An iOS cold-start probe of a link that arrives while a splash holds the
/// first frame.
///
/// Its own entry, never a fixture: a fixture sits under the test app's
/// navigator, whose observer takes the link before the router does. Build it
/// with `flutter build ios --simulator --debug -t lib/deep_link_probe.dart`
/// and open `stratumtest:///item/7`; the linked page draws `item 7` under
/// [deepLinkProbeItemId]. The empty host keeps the whole URL in its path, which
/// go_router routes on.
void main() {
  runApp(const _DeepLinkProbe());
}

class _DeepLinkProbe extends StatelessWidget {
  const _DeepLinkProbe();

  @override
  Widget build(BuildContext context) {
    return StratumSplashScreen<void>(
      // No wait for Google fonts: the probe must not depend on the network.
      googleFontsTimeout: Duration.zero,
      postload: (context, controller) async {
        await Future<void>.delayed(deepLinkProbeHold);
      },
      builder: (context, state) => _frameOf(state),
    );
  }

  Widget _frameOf(StratumSplashState<void> state) {
    if (state is StratumSplashDone<void>) return _app;
    return const SizedBox.expand();
  }
}

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const Center(child: Text('home')),
    ),
    GoRoute(
      path: '/item/:id',
      builder: (context, state) => Center(
        child: Semantics(
          identifier: deepLinkProbeItemId,
          child: Text('item ${state.pathParameters['id']}'),
        ),
      ),
    ),
  ],
);

final _app = MaterialApp.router(routerConfig: _router);
