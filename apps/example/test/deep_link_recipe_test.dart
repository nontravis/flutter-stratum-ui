import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
// ignore: implementation_imports
import 'package:flutter_stratum_ui/src/components/common/deep_link/route_link_keeper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart' show GoRouter;
// The splash loads widget settings over `shared_preferences`, which needs a
// fake platform here (precedent: flutter_stratum_ui's own test/flutter_test_config.dart).
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stratum_ui_example/deep_link_recipe.dart';

/// Pushes [location] the way the platform does, over `flutter/navigation`.
Future<void> _pushLink(WidgetTester tester, String location) async {
  const codec = JSONMethodCodec();
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    codec.encodeMethodCall(
      MethodCall('pushRouteInformation', {'location': location, 'state': null}),
    ),
    (_) {},
  );
}

/// Pumps up to 500 rounds of a short real delay then a frame, returning as
/// soon as [finder] finds something: the splash preload and the replay of a
/// kept link both need the real event loop.
Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 500; i++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  fail('never showed: $finder');
}

Finder _page(String name) => find.byKey(ValueKey('page:$name'));

void main() {
  late ValueNotifier<bool> signedIn;
  late GoRouter router;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    signedIn = ValueNotifier(false);
    router = buildDeepLinkRouter(signedIn);
  });

  tearDown(() {
    // The keeper is a process-wide singleton and the example has no other
    // way to release its holds between tests.
    // ignore: invalid_use_of_internal_member
    RouteLinkKeeper.instance.resetForTest();
    router.dispose();
    signedIn.dispose();
  });

  Future<void> start(WidgetTester tester) =>
      tester.pumpWidget(DeepLinkRecipeApp(router: router, signedIn: signedIn));

  testWidgets('a link to a page opens that page after the splash', (
    tester,
  ) async {
    await start(tester);
    await _pushLink(tester, '/item/7');
    expect(_page('item'), findsNothing);

    await _pumpUntil(tester, _page('item'));
    await tester.pumpAndSettle();

    expect(find.text('Item 7'), findsOneWidget);
    expect(_page('home'), findsNothing);
  });

  testWidgets('a link behind sign-in opens sign-in, then the linked page after '
      'signing in', (tester) async {
    await start(tester);
    await _pushLink(tester, '/account');

    await _pumpUntil(tester, _page('sign-in'));
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.toString(),
      contains('from=%2Faccount'),
    );

    signedIn.value = true;
    await tester.pumpAndSettle();

    expect(_page('account'), findsOneWidget);
    expect(_page('sign-in'), findsNothing);
  });

  Future<void> signInFrom(WidgetTester tester, String from) async {
    await start(tester);
    await _pumpUntil(tester, _page('home'));
    router.go(
      Uri(path: '/sign-in', queryParameters: {'from': from}).toString(),
    );
    await tester.pumpAndSettle();
    expect(_page('sign-in'), findsOneWidget);

    signedIn.value = true;
    await tester.pumpAndSettle();
  }

  for (final from in [
    '/..//evil.example/item/7',
    '/./%2F%2Fevil.example',
    '//evil.example/item/7',
    '/%5Cevil.example',
    r'/\evil.example/item/7',
    'https://evil.example/x',
    '/sign-in?from=/account',
  ]) {
    testWidgets('signing in with from=$from goes home, not off the app', (
      tester,
    ) async {
      await signInFrom(tester, from);

      expect(_page('home'), findsOneWidget);
    });
  }

  for (final (from, page) in [
    ('/item/7', 'item'),
    ('/account?tab=1', 'account'),
  ]) {
    testWidgets('signing in with from=$from returns to that page', (
      tester,
    ) async {
      await signInFrom(tester, from);

      expect(_page(page), findsOneWidget);
    });
  }

  testWidgets('a link under the protected path opens sign-in too', (
    tester,
  ) async {
    await start(tester);
    await _pushLink(tester, '/account/orders');

    await _pumpUntil(tester, _page('sign-in'));
  });

  testWidgets('the router outlives a rebuild of the app builder', (
    tester,
  ) async {
    await start(tester);
    await _pumpUntil(tester, _page('home'));
    await tester.pumpAndSettle();
    router.go('/item/7');
    await tester.pumpAndSettle();
    expect(_page('item'), findsOneWidget);
    MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().routerConfig, same(router));
    expect(app().theme, isNotNull);
    final before = app().themeMode;

    await tester.tap(find.byKey(const ValueKey('switchThemeMode')));
    await tester.pumpAndSettle();

    expect(app().themeMode, isNot(before));
    expect(app().routerConfig, same(router));
    expect(_page('item'), findsOneWidget);
    expect(find.text('Item 7'), findsOneWidget);
  });

  testWidgets('the recipe lists the platform settings and site files', (
    tester,
  ) async {
    await start(tester);
    await _pumpUntil(tester, _page('home'));
    await tester.pumpAndSettle();

    for (final text in [
      '<intent-filter android:autoVerify="true">',
      'android.intent.action.VIEW',
      'android.intent.category.DEFAULT',
      'android.intent.category.BROWSABLE',
      'android:scheme="https"',
      'applinks:',
      'usePathUrlStrategy()',
      '/.well-known/assetlinks.json',
      '/.well-known/apple-app-site-association',
    ]) {
      expect(find.textContaining(text), findsWidgets, reason: text);
    }
  });
}
