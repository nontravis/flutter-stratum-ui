# Deep Links

Stratum adds no router and no link handler: the app's router receives every link. The full example, with the router,
the sign-in redirect, and the platform settings listed, is `apps/example/lib/deep_link_recipe.dart` in the
`flutter_stratum_ui` repository. The examples below use go_router; any router that reads the platform route works the
same way.

## Build the router outside appBuilder

Create the router once, in a field or a top-level `final`, never inside `appBuilder`. `appBuilder` runs again on a
theme switch, a window-size change, a text-scale change, a locale change, and a Google font face that registers after
the app starts, and a router built there restarts at its first location each time, so the link the app opened on is
lost.

```dart
final router = GoRouter(
  refreshListenable: auth,
  redirect: redirectToSignIn,
  routes: routes,
);

StratumApplication(
  appBuilder: (context, stratum) => MaterialApp.router(
    theme: stratum.theme,
    darkTheme: stratum.darkTheme,
    themeMode: stratum.themeMode,
    builder: stratum.builder,
    routerConfig: router,
  ),
)
```

A link that arrives while the splash, the update gate, or a maintenance screen shows opens after it clears.

## Sign-in redirect with `from`

A link to a page behind sign-in opens the sign-in page, then the linked page after sign-in. Carry the linked location
in a `from` query parameter.

```dart
String? redirectToSignIn(BuildContext context, GoRouterState state) {
  if (auth.isSignedIn || state.matchedLocation == '/sign-in') return null;
  return '/sign-in?from=${Uri.encodeComponent(state.uri.toString())}';
}

// The sign-in route passes `from` to its page:
GoRoute(
  path: '/sign-in',
  builder: (context, state) => SignInPage(from: state.uri.queryParameters['from']),
),

// In SignInPage, after sign-in succeeds:
context.go(returnLocation(widget.from) ?? '/');

/// The location a sign-in may return to: a path on this app, never another
/// host and never the sign-in page itself; null for anything else. It checks
/// the exact string the router receives, since parsing removes dot segments
/// and re-serializing can turn `/..//host/x` into `//host/x`, and a segment
/// that decodes to a slash or backslash names no page here.
String? returnLocation(String? from) {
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
      uri.path == '/sign-in') {
    return null;
  }
  return target;
}
```

`redirect` returns `null` to stay and a location to move. List `auth` as `refreshListenable` so a sign-out re-runs
it. The redirect only shapes the screens: the backend must authorize every request.

## Platform settings and site files

Each platform needs its own opt-in, and the domain must serve the matching site file.

- **Android** — in `android/app/src/main/AndroidManifest.xml`, inside the main `<activity>`, add an intent filter with
  `android:autoVerify="true"`, the `VIEW` action, the `DEFAULT` and `BROWSABLE` categories, and a `<data>` line with
  `android:scheme="https"` and `android:host="<your domain>"`.
- **iOS** — in the Runner target's Signing & Capabilities, add the Associated Domains capability with
  `applinks:<your domain>`.
- **Web** — call `usePathUrlStrategy()` from `package:flutter_web_plugins/url_strategy.dart` before `runApp`, so a link
  reads `/orders/7` and not `/#/orders/7`; the host must serve `index.html` for every path.
- **Site files** — serve both over HTTPS from the domain, with no redirect:
  `/.well-known/assetlinks.json` (the package name and signing certificate fingerprint of the Android app) and
  `/.well-known/apple-app-site-association` (the iOS app ID and its paths, no file extension).

## Route links through the framework

A link that is a route needs no code: the platform hands it to Flutter, which pushes it as a route name, and the
router matches it as it matches a tap on a `context.go`. Write no stream listener to navigate, and call no
`router.go` from a link callback; two paths to the same page open it twice.

## Links that are not routes

Use the `app_links` package only for a link that is not a page, such as a payment-return link or a one-time token that
the app consumes and then navigates itself. Create `AppLinks()` once, early, and listen to `uriLinkStream`, which
delivers the cold-start link and later ones.

On iOS, `app_links` leaves the framework's link handler in place by default (`defaultUrlHandling` is `never`, which
always forwards the event), so a link still reaches the router as a route; keep that default. A link the stream
handles and the router also matches runs both: filter such a link in the listener, or give the router a route, or
a top-level `redirect`, that sends it to a safe location with the token stripped. A link with no route reaches
go_router's error page, which prints the whole location, token included, and on web leaves it in the address bar
and the history.

A link that carries a token must arrive over a verified `https` link (App Links with `autoVerify`, or Universal
Links), never a custom scheme: any app can claim a custom scheme. Make the token single-use and short-lived, and
check it on the backend.

## iOS cold start from a link

On iOS, a cold start from a link can lose the link. When the app holds its first frame for more than 3 s, the
platform gives up waiting and drops the link; the engine logs `Timeout waiting for first frame when launching a URL.`
The package keeps nothing, since the drop happens before Flutter can receive the link. `StratumApplication`,
`StratumSplashScreen`, and `StratumThemePreloader` hold the first frame while the start theme loads, and the Google
font wait bounds that hold. Its default is 3 s, which alone reaches the limit: set `googleFontsTimeout` under 3 s
(for example 2 s) in each of them you use.
