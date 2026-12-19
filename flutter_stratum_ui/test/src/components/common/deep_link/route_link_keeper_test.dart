import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/deep_link/route_link_keeper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'route_link_test_support.dart';

Widget _app(GoRouter router) =>
    WidgetsApp.router(routerConfig: router, color: const Color(0xFF000000));

class _EchoParser extends RouteInformationParser<RouteInformation> {
  @override
  Future<RouteInformation> parseRouteInformation(
    RouteInformation routeInformation,
  ) => Future.syncValue(routeInformation);
}

class _EchoDelegate extends RouterDelegate<RouteInformation>
    with ChangeNotifier {
  new(this._onRoute);

  final void Function(RouteInformation) _onRoute;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();

  @override
  Future<void> setNewRoutePath(RouteInformation configuration) async =>
      _onRoute(configuration);

  @override
  Future<bool> popRoute() async => false;
}

void main() {
  tearDown(RouteLinkKeeper.instance.resetForTest);

  testWidgets('claims a pushed link while a hold stands and reports it '
      'handled', (tester) async {
    final keeper = RouteLinkKeeper.instance..hold();

    final handled = await pushLink(tester, '/item/7');

    expect(handled, isTrue);
    expect(keeper.isKeeping, isTrue);
    expect(keeper.kept?.uri.toString(), '/item/7');
  });

  testWidgets('leaves a link alone once its hold is released', (tester) async {
    final keeper = RouteLinkKeeper.instance;
    await keeper.hold().release(handOver: false);

    final handled = await pushLink(tester, '/item/7');

    expect(handled, isFalse);
    expect(keeper.kept, isNull);
  });

  testWidgets('a link pushed with no hold reaches the router at once', (
    tester,
  ) async {
    final keeper = RouteLinkKeeper.instance;
    await keeper.hold().release(handOver: false);
    final router = linkRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));

    await pushLink(tester, '/item/9');
    await tester.pumpAndSettle();

    expect(find.text('item 9'), findsOneWidget);
    expect(keeper.kept, isNull);
  });

  testWidgets('keeps only the last of two links', (tester) async {
    final keeper = RouteLinkKeeper.instance..hold();

    await pushLink(tester, '/item/7');
    await pushLink(tester, '/item/8');

    expect(keeper.kept?.uri.toString(), '/item/8');
  });

  testWidgets('keeps the link until the last of two holds is released', (
    tester,
  ) async {
    final keeper = RouteLinkKeeper.instance;
    final first = keeper.hold();
    final second = keeper.hold();
    await pushLink(tester, '/item/7');

    await first.release(handOver: false);

    expect(keeper.isKeeping, isTrue);
    expect(keeper.kept?.uri.toString(), '/item/7');

    await second.release(handOver: false);

    expect(keeper.isKeeping, isFalse);
  });

  testWidgets('drops the kept link when the last hold releases without a '
      'handover', (tester) async {
    final keeper = RouteLinkKeeper.instance;
    final hold = keeper.hold();
    await pushLink(tester, '/item/7');

    await hold.release(handOver: false);

    expect(keeper.kept, isNull);
    expect(await pushLink(tester, '/item/8'), isFalse);
  });

  testWidgets('a second release of the same hold does nothing', (tester) async {
    final keeper = RouteLinkKeeper.instance;
    final first = keeper.hold();
    keeper.hold();
    await first.release(handOver: false);

    await first.release(handOver: false);

    expect(keeper.isKeeping, isTrue);
  });

  group('hands the kept link to the routes', () {
    testWidgets('one handover after two overlapping holds release', (
      tester,
    ) async {
      final landed = <String>[];
      final router = linkRouter(onItem: landed.add);
      addTearDown(router.dispose);
      final keeper = RouteLinkKeeper.instance;
      final first = keeper.hold();
      final second = keeper.hold();
      await tester.pumpWidget(_app(router));
      await pushLink(tester, '/item/7');

      unawaited(first.release(handOver: true));
      unawaited(second.release(handOver: true));
      await tester.pump();
      await settleHandover(tester);

      expect(find.text('item 7'), findsOneWidget);
      expect(landed, ['7']);
      expect(keeper.kept, isNull);
    });

    testWidgets('hands over only the last of three links pushed while hidden', (
      tester,
    ) async {
      final landed = <String>[];
      final router = linkRouter(onItem: landed.add);
      addTearDown(router.dispose);
      final hold = RouteLinkKeeper.instance.hold();
      await tester.pumpWidget(_app(router));
      await pushLink(tester, '/item/1');
      await pushLink(tester, '/item/2');
      await pushLink(tester, '/item/3');

      unawaited(hold.release(handOver: true));
      await tester.pump();
      await settleHandover(tester);

      expect(find.text('item 3'), findsOneWidget);
      expect(landed, ['3']);
    });

    testWidgets('a link that reaches the routes before the replay frame '
        'wins over the kept one', (tester) async {
      final landed = <String>[];
      final router = linkRouter(onItem: landed.add);
      addTearDown(router.dispose);
      final hold = RouteLinkKeeper.instance.hold();
      await tester.pumpWidget(_app(router));
      await pushLink(tester, '/item/1');

      unawaited(hold.release(handOver: true));
      await pushLink(tester, '/item/5');
      await tester.pump();
      await settleHandover(tester);

      expect(find.text('item 5'), findsOneWidget);
      expect(landed, isNot(contains('1')));
    });

    testWidgets('a link kept by a new hold survives an older handover still '
        'waiting for its frame', (tester) async {
      final landed = <String>[];
      final router = linkRouter(onItem: landed.add);
      addTearDown(router.dispose);
      final keeper = RouteLinkKeeper.instance;
      final first = keeper.hold();
      await tester.pumpWidget(_app(router));
      await pushLink(tester, '/item/1');
      unawaited(first.release(handOver: true));
      final second = keeper.hold();
      await pushLink(tester, '/item/2');

      await tester.pump();
      await settleHandover(tester);
      unawaited(second.release(handOver: true));
      await tester.pump();
      await settleHandover(tester);

      expect(find.text('item 2'), findsOneWidget);
      expect(landed, isNot(contains('1')));
    });

    testWidgets('the release future completes after the frame that builds '
        "the router's response", (tester) async {
      final router = linkRouter();
      addTearDown(router.dispose);
      final hold = RouteLinkKeeper.instance.hold();
      await tester.pumpWidget(_app(router));
      await pushLink(tester, '/item/7');
      bool? shownAtCompletion;
      unawaited(
        hold.release(handOver: true).then((_) {
          shownAtCompletion = find.text('item 7').evaluate().isNotEmpty;
        }),
      );

      await tester.pump();
      expect(shownAtCompletion, isNull);
      await settleHandover(tester);

      expect(shownAtCompletion, isTrue);
    });

    testWidgets('the pending handover is the replay a release started, and is '
        'null before and after it', (tester) async {
      final router = linkRouter();
      addTearDown(router.dispose);
      final keeper = RouteLinkKeeper.instance;
      final hold = keeper.hold();
      await tester.pumpWidget(_app(router));
      await pushLink(tester, '/item/7');
      expect(keeper.pendingHandover, isNull);

      final released = hold.release(handOver: true);

      expect(keeper.pendingHandover, same(released));
      await tester.pump();
      await settleHandover(tester);
      expect(keeper.pendingHandover, isNull);
    });

    testWidgets('a release that drops the link leaves no pending handover', (
      tester,
    ) async {
      final keeper = RouteLinkKeeper.instance;
      final hold = keeper.hold();
      await pushLink(tester, '/item/7');

      await hold.release(handOver: false);

      expect(keeper.pendingHandover, isNull);
    });

    testWidgets('a link with special characters and a state reaches the router '
        'as a direct push does', (tester) async {
      const location = '/item/%E0%B8%81%E0%B8%82?q=a%26b&r=1#top';
      const state = {'k': 'v'};
      final received = <RouteInformation>[];
      final keeper = RouteLinkKeeper.instance;
      await keeper.hold().release(handOver: false);
      await tester.pumpWidget(
        WidgetsApp.router(
          routeInformationParser: _EchoParser(),
          routerDelegate: _EchoDelegate(received.add),
          color: const Color(0xFF000000),
        ),
      );
      await pushLink(tester, location, state: state);
      received.clear();

      final hold = keeper.hold();
      await pushLink(tester, location, state: state);
      unawaited(hold.release(handOver: true));
      await tester.pump();
      await settleHandover(tester);

      expect(received, hasLength(1));
      expect(received.single.uri, Uri.parse(location));
      expect(received.single.state, state);
    });

    testWidgets('a handover schedules the frame that replays the link when '
        'nothing else draws', (tester) async {
      final hold = RouteLinkKeeper.instance.hold();
      await pushLink(tester, '/item/7');
      expect(tester.binding.hasScheduledFrame, isFalse);

      unawaited(hold.release(handOver: true));

      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('a hold released without a link schedules no frame', (
      tester,
    ) async {
      final hold = RouteLinkKeeper.instance.hold();

      unawaited(hold.release(handOver: true));

      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('leaves an unmatched link to the app', () {
    const link = '/nowhere';

    List<String> shownTexts(WidgetTester tester) => tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? text.textSpan?.toPlainText() ?? '')
        .toList();

    /// Mounts [app], then delivers [link] through the keeper's handover or as
    /// a direct platform push, and returns what the app reported meanwhile.
    Future<List<String>> deliver(
      WidgetTester tester,
      Widget app, {
      required bool byHandover,
    }) async {
      final reported = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (details) =>
          reported.add(details.exceptionAsString());
      try {
        final hold = byHandover ? RouteLinkKeeper.instance.hold() : null;
        await tester.pumpWidget(app);
        await pushLink(tester, link);
        if (hold != null) unawaited(hold.release(handOver: true));
        await tester.pump();
        await settleHandover(tester);
      } finally {
        FlutterError.onError = previous;
      }
      return reported;
    }

    testWidgets("a handed-over link that matches no route shows the router's "
        'own error page', (tester) async {
      final handedRouter = linkRouter();
      addTearDown(handedRouter.dispose);
      final handedErrors = await deliver(
        tester,
        _app(handedRouter),
        byHandover: true,
      );
      final handed = shownTexts(tester);
      await tester.pumpWidget(const SizedBox());
      RouteLinkKeeper.instance.resetForTest();

      final pushedRouter = linkRouter();
      addTearDown(pushedRouter.dispose);
      final pushedErrors = await deliver(
        tester,
        _app(pushedRouter),
        byHandover: false,
      );
      final pushed = shownTexts(tester);

      expect(handed, isNot(contains('home')));
      expect(handed, pushed);
      expect(handedErrors, pushedErrors);
    });

    Widget plainApp({RouteFactory? onUnknownRoute}) => WidgetsApp(
      color: const Color(0xFF000000),
      home: const Text('home', textDirection: TextDirection.ltr),
      pageRouteBuilder: _pageRoute,
      onUnknownRoute: onUnknownRoute,
    );

    testWidgets('a handover to an app with no router has the same outcome as a '
        'direct push', (tester) async {
      final handed = await deliver(tester, plainApp(), byHandover: true);
      await tester.pumpWidget(const SizedBox());
      RouteLinkKeeper.instance.resetForTest();

      final pushed = await deliver(tester, plainApp(), byHandover: false);

      expect(handed, isNotEmpty);
      expect(handed.first, contains('Could not find a generator for route'));
      expect(handed, pushed);
    });

    testWidgets('a handover to an app with onUnknownRoute shows the page a '
        'direct push shows', (tester) async {
      Route<void> unknown(RouteSettings settings) => _pageRoute(
        settings,
        (_) =>
            Text('unknown ${settings.name}', textDirection: TextDirection.ltr),
      );
      final handedErrors = await deliver(
        tester,
        plainApp(onUnknownRoute: unknown),
        byHandover: true,
      );
      final handed = shownTexts(tester);
      await tester.pumpWidget(const SizedBox());
      RouteLinkKeeper.instance.resetForTest();

      final pushedErrors = await deliver(
        tester,
        plainApp(onUnknownRoute: unknown),
        byHandover: false,
      );
      final pushed = shownTexts(tester);

      expect(handed, contains('unknown $link'));
      expect(handed, pushed);
      expect(handedErrors, pushedErrors);
    });
  });
}

PageRoute<T> _pageRoute<T>(RouteSettings settings, WidgetBuilder builder) =>
    PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    );
