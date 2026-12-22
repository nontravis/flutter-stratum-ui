import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_registry.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';
import '../../components/display/media/fake_picture.dart';

const _tag = 'item';
const _transition = Duration(milliseconds: 300);
const _red = ColoredBox(color: Color(0xFFFF0000));

final Finder _flight = find.byType(SharedElementFlightView);

Widget _app(GlobalKey<NavigatorState> navigator, Widget home) => WidgetsApp(
  color: const Color(0xFF000000),
  navigatorKey: navigator,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: _transition,
    reverseTransitionDuration: _transition,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: child!),
  ),
  home: home,
);

Widget _page(
  Widget child, {
  Alignment alignment = Alignment.topLeft,
  Size size = const Size(60, 40),
}) => Align(
  alignment: alignment,
  child: SizedBox.fromSize(size: size, child: child),
);

PageRoute<void> _route(Widget page) => PageRouteBuilder<void>(
  transitionDuration: _transition,
  reverseTransitionDuration: _transition,
  pageBuilder: (context, _, _) => page,
);

SharedElementState _element(WidgetTester tester) =>
    tester.state<SharedElementState>(find.byType(SharedElement));

/// Runs [body] with `debugPrint` captured into the returned list.
Future<List<String>> _captureWarnings(Future<void> Function() body) async {
  final lines = <String>[];
  final original = debugPrint;
  debugPrint = (message, {wrapWidth}) {
    if (message != null) lines.add(message);
  };
  try {
    await body();
  } finally {
    debugPrint = original;
  }
  return lines;
}

/// How far along the flight is: 0 at the source, 1 at the destination.
double _progress(WidgetTester tester) => tester
    .widget<SharedElementFlightView>(find.byType(SharedElementFlightView))
    .progress
    .value;

void main() {
  late GlobalKey<NavigatorState> navigator;

  setUp(() {
    SharedElementRegistry.instance.reset();
    navigator = GlobalKey<NavigatorState>();
  });

  testWidgets('lerps clip corners and crop between both sides', (tester) async {
    await tester.pumpWidget(
      _app(
        navigator,
        _page(
          const SharedElement(
            tag: _tag,
            borderRadius: BorderRadius.all(Radius.circular(8)),
            fit: BoxFit.scaleDown,
            child: _red,
          ),
        ),
      ),
    );
    final source = _element(tester);
    final route = _route(
      _page(
        const SharedElement(
          tag: _tag,
          borderRadius: BorderRadius.all(Radius.circular(20)),
          fit: BoxFit.fitHeight,
          child: _red,
        ),
        alignment: Alignment.bottomRight,
        size: const Size(120, 90),
      ),
    );

    navigator.currentState!.push(route);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    final progress = _progress(tester);
    expect(progress, inExclusiveRange(0, 1));
    final clip = tester.widget<ClipRRect>(
      find.descendant(of: _flight, matching: find.byType(ClipRRect)),
    );
    final radius = clip.borderRadius.resolve(TextDirection.ltr).topLeft.x;
    expect(radius, closeTo(8 + 12 * progress, 0.01));

    final destination = tester
        .stateList<SharedElementState>(find.byType(SharedElement))
        .firstWhere((element) => element != source);
    final path = SharedElementFlightPath.between(
      opener: const Rect.fromLTWH(0, 0, 100, 100),
      openerFit: source.fit,
      openerAlignment: Alignment.center,
      openerCorners: source.borderRadius,
      viewer: const Rect.fromLTWH(0, 0, 100, 100),
      viewerFit: destination.fit,
      viewerCorners: destination.borderRadius,
      pictureSize: const Size(200, 100),
    );
    // Scaling down fits the 200 by 100 picture's width into 100; fitting the
    // height fills 100 high, so the picture is 200 wide.
    expect(path.pictureAt(0).width, 100);
    expect(path.pictureAt(1).width, 200);
    expect(path.pictureAt(progress).width, closeTo(100 + 100 * progress, 0.01));
  });

  testWidgets('keeps the source hidden until the flight ends', (tester) async {
    await tester.pumpWidget(
      _app(
        navigator,
        _page(
          const SharedElement(
            tag: _tag,
            borderRadius: BorderRadius.zero,
            fit: BoxFit.cover,
            child: _red,
          ),
        ),
      ),
    );
    final source = _element(tester);

    navigator.currentState!.push(
      _route(
        _page(
          const SharedElement(
            tag: _tag,
            borderRadius: BorderRadius.all(Radius.circular(20)),
            fit: BoxFit.contain,
            child: _red,
          ),
          alignment: Alignment.bottomRight,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(_flight, findsOneWidget);
    expect(source.isHidden, isTrue);

    await tester.pumpAndSettle();

    expect(_flight, findsNothing);
    expect(source.isHidden, isFalse);
  });

  group('takes the radius and fit from a wrapped', () {
    Future<SharedElementState> mount(WidgetTester tester, Widget child) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox.square(
                dimension: 80,
                child: SharedElement(tag: _tag, child: child),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return _element(tester);
    }

    StratumTheme themeOf(WidgetTester tester, Type type) =>
        StratumTheme.of(tester.element(find.byType(type)));

    testWidgets('StratumImage', (tester) async {
      final element = await mount(
        tester,
        StratumImage(
          image: ReadyPicture(await pictureOf(tester, width: 80, height: 80)),
          semanticLabel: 'Beach',
        ),
      );

      expect(
        element.borderRadius,
        BorderRadius.circular(themeOf(tester, StratumImage).radius.md),
      );
      expect(element.fit, BoxFit.cover);
    });

    testWidgets('StratumVideo', (tester) async {
      final element = await mount(
        tester,
        StratumVideo(
          semanticLabel: 'Tour',
          poster: ReadyPicture(await pictureOf(tester, width: 80, height: 80)),
        ),
      );

      expect(
        element.borderRadius,
        BorderRadius.circular(themeOf(tester, StratumVideo).radius.md),
      );
      expect(element.fit, BoxFit.cover);
    });

    testWidgets('StratumCircleAvatar', (tester) async {
      final element = await mount(
        tester,
        const StratumCircleAvatar(name: 'Jane Cooper'),
      );

      expect(
        element.borderRadius,
        BorderRadius.circular(themeOf(tester, StratumCircleAvatar).radius.full),
      );
      expect(element.fit, BoxFit.cover);
    });

    testWidgets('StratumSquaredAvatar', (tester) async {
      final element = await mount(
        tester,
        const StratumSquaredAvatar(name: 'Jane Cooper'),
      );

      final full = themeOf(tester, StratumSquaredAvatar).radius.full;
      expect(element.borderRadius.topLeft.x, inExclusiveRange(0, full));
      expect(element.fit, BoxFit.cover);
    });
  });

  testWidgets('defaults a plain child to zero radius and BoxFit.cover', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(navigator, _page(const SharedElement(tag: _tag, child: _red))),
    );

    expect(_element(tester).borderRadius, BorderRadius.zero);
    expect(_element(tester).fit, BoxFit.cover);
  });

  testWidgets('prints one debug warning naming the tag and each missing '
      'value', (tester) async {
    final both = await _captureWarnings(() async {
      await tester.pumpWidget(
        _app(navigator, _page(const SharedElement(tag: _tag, child: _red))),
      );
      await tester.pump();
    });
    final fitOnly = await _captureWarnings(() async {
      await tester.pumpWidget(
        _app(
          navigator,
          _page(
            const SharedElement(
              key: ValueKey('other'),
              tag: 'other',
              borderRadius: BorderRadius.zero,
              child: _red,
            ),
          ),
        ),
      );
      await tester.pump();
    });

    expect(both, hasLength(1));
    expect(both.single, contains(_tag));
    expect(both.single, contains('borderRadius and fit'));
    expect(fitOnly, hasLength(1));
    expect(fitOnly.single, contains('other'));
    expect(fitOnly.single, contains('missing fit;'));
  });

  testWidgets('prints no warning for a wrapped Stratum picture component', (
    tester,
  ) async {
    final picture = ReadyPicture(
      await pictureOf(tester, width: 60, height: 40),
    );

    final lines = await _captureWarnings(() async {
      await tester.pumpWidget(
        _app(
          navigator,
          _page(
            SharedElement(
              tag: _tag,
              child: StratumImage(image: picture, semanticLabel: 'Beach'),
            ),
          ),
        ),
      );
      await tester.pump();
    });

    expect(lines, isEmpty);
  });

  group('picks one look per value', () {
    Widget host(Widget child) => StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: SizedBox.square(dimension: 80, child: child)),
      ),
    );

    testWidgets('the outermost picture component wins over one it holds', (
      tester,
    ) async {
      final poster = ReadyPicture(
        await pictureOf(tester, width: 80, height: 80),
      );
      await tester.pumpWidget(
        host(
          SharedElement(
            tag: _tag,
            child: StratumVideo(
              semanticLabel: 'Tour',
              poster: poster,
              child: const StratumCircleAvatar(name: 'Jane Cooper'),
            ),
          ),
        ),
      );
      await tester.pump();

      final theme = StratumTheme.of(tester.element(find.byType(StratumVideo)));
      expect(
        _element(tester).borderRadius,
        BorderRadius.circular(theme.radius.md),
      );
    });

    testWidgets('the wrapper radius wins over a picture component it holds, '
        'with no warning for it', (tester) async {
      final lines = await _captureWarnings(() async {
        await tester.pumpWidget(
          host(
            const SharedElement(
              tag: _tag,
              borderRadius: BorderRadius.all(Radius.circular(12)),
              child: StratumCircleAvatar(name: 'Jane Cooper'),
            ),
          ),
        );
        await tester.pump();
      });

      expect(_element(tester).borderRadius, BorderRadius.circular(12));
      expect(lines, isEmpty);
    });
  });

  testWidgets('shrinks a circle to the clip before it morphs to a small '
      'radius', (tester) async {
    await tester.pumpWidget(
      _app(
        navigator,
        _page(
          const SharedElement(
            tag: _tag,
            borderRadius: BorderRadius.all(Radius.circular(999)),
            fit: BoxFit.cover,
            child: _red,
          ),
          size: const Size(40, 40),
        ),
      ),
    );
    final route = _route(
      _page(
        const SharedElement(
          tag: _tag,
          borderRadius: BorderRadius.all(Radius.circular(8)),
          fit: BoxFit.cover,
          child: _red,
        ),
        alignment: Alignment.bottomRight,
        size: const Size(120, 90),
      ),
    );

    navigator.currentState!.push(route);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    final progress = _progress(tester);
    final clip = tester.widget<ClipRRect>(
      find.descendant(of: _flight, matching: find.byType(ClipRRect)),
    );
    final radius = clip.borderRadius.resolve(TextDirection.ltr).topLeft.x;
    expect(radius, closeTo(20 + (8 - 20) * progress, 0.01));
  });
}
