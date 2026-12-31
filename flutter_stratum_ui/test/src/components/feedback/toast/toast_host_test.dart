import 'package:flutter/foundation.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart' show ToastificationWrapper;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/toast_surface.dart';

// The accessibility checks that draw the notice's look sit in the plain-look
// test file, which owns the look; this file proves the host's placement,
// queue, stack, and lifecycle behavior.

/// A phone-sized test view, logical pixels, reset after the test.
void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The test view's system-bar inset, on both `padding` and `viewPadding`,
/// as a device reports them while no keyboard shows.
void _bars(WidgetTester tester, FakeViewPadding padding) {
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
}

const _phone = Size(390, 844);

void _noop() {}

/// [home] under the theme, a direction, and the toast host above the
/// app's navigator, as `MaterialApp.builder` places it; [builder] replaces
/// the look of every notice when set.
Widget _app(
  Widget home, {
  TextDirection direction = TextDirection.ltr,
  StratumToastBuilder? builder,
}) => MaterialApp(
  builder: (context, child) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: direction,
      child: StratumToastHost(builder: builder, child: child!),
    ),
  ),
  home: Scaffold(body: home),
);

const _solidBottom = StratumToastPlacement.solid(StratumToastEdge.bottom);

/// A button labeled [label] whose tap runs [show] with its context.
Widget _button(String label, void Function(BuildContext) show) => Builder(
  builder: (c) => TextButton(onPressed: () => show(c), child: Text(label)),
);

/// Calls `context.showToast` from `initState`, so a test can prove a
/// build-phase call defers past the build instead of crashing
/// `overlay.insert`.
class _ShowOnMount extends StatefulWidget {
  const new(this.message);

  final String message;

  @override
  State<_ShowOnMount> createState() => _ShowOnMountState();
}

class _ShowOnMountState extends State<_ShowOnMount> {
  @override
  void initState() {
    super.initState();
    // No placement: the host, never this caller, reads the window size for
    // the default, so the call holds in initState too.
    context.showToast(message: widget.message);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The surface box of the notice holding [message].
Finder _fill(String message) => toastSurface(message);

/// A footer tall enough that a grown notice no longer fits under the status
/// bar, and short enough that one of a single line does.
const double _grownFooter = 185;

/// Shows one notice per entry of [messages] in one tap, then settles.
Future<void> _show(
  WidgetTester tester,
  List<String> messages, {
  StratumToastPlacement? placement,
}) async {
  await tester.pumpWidget(
    _app(
      _button('go', (c) {
        for (final message in messages) {
          c.showToast(message: message, placement: placement);
        }
      }),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

const _bottomCenter = StratumToastPlacement.float(
  StratumToastCorner.bottomCenter,
);

/// [_app] laid out in [box] of the window, wherever [box] moves to.
Widget _boxedApp(ValueListenable<Rect> box, Widget home) => MaterialApp(
  builder: (context, child) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: ValueListenableBuilder(
      valueListenable: box,
      child: StratumToastHost(child: child!),
      builder: (_, rect, host) => Stack(
        children: [Positioned.fromRect(rect: rect, child: host!)],
      ),
    ),
  ),
  home: Scaffold(body: home),
);

/// Shows one solid and one floating notice over a page with a footer, its app
/// in [box] of a window of [window], and returns the gaps of each from the
/// box's sides and from the footer.
Future<List<double>> _footerGaps(
  WidgetTester tester, {
  required Size window,
  required Rect box,
}) async {
  _view(tester, window);
  await tester.pumpWidget(
    _boxedApp(
      ValueNotifier(box),
      PageLayout(
        footer: const SizedBox(height: 40, child: Text('Foot')),
        body: _button('go', (c) {
          c
            ..showToast(message: 'Solid', placement: _solidBottom)
            ..showToast(message: 'Float', placement: _bottomCenter);
        }),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
  final footer = tester.getRect(find.text('Foot')).top;
  final gaps = [
    for (final message in ['Solid', 'Float']) ...[
      tester.getRect(_fill(message)).left - box.left,
      box.right - tester.getRect(_fill(message)).right,
      footer - tester.getRect(_fill(message)).bottom,
    ],
  ];
  await tester.pumpWidget(const SizedBox());
  return gaps;
}

void main() {
  test('default placement by window size', () {
    expect(
      defaultToastPlacement(WindowSize.mobile),
      isA<StratumToastFloat>().having(
        (p) => p.corner,
        'corner',
        StratumToastCorner.bottomCenter,
      ),
    );
    expect(
      defaultToastPlacement(WindowSize.tablet),
      isA<StratumToastFloat>().having(
        (p) => p.corner,
        'corner',
        StratumToastCorner.bottomCenter,
      ),
    );
    expect(
      defaultToastPlacement(WindowSize.desktop),
      isA<StratumToastFloat>().having(
        (p) => p.corner,
        'corner',
        StratumToastCorner.bottomStart,
      ),
    );
  });

  testWidgets('a float notice shows in its corner and closes after 4 s', (
    tester,
  ) async {
    _view(tester, _phone);
    await _show(
      tester,
      ['Saved'],
      placement: const StratumToastPlacement.float(
        StratumToastCorner.bottomEnd,
      ),
    );
    expect(find.text('Saved'), findsOneWidget);
    // Exact edge: the float margin `space.lg` (20) off the right
    // edge of the phone view.
    expect(tester.getRect(_fill('Saved')).right, closeTo(390 - 20, 0.5));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('a layer added above the host keeps the state of the app below '
      'it', (tester) async {
    final host = StratumToastHost(
      child: StatefulBuilder(builder: (_, _) => const SizedBox()),
    );
    Widget app(Widget child) => MaterialApp(builder: (_, _) => child);
    await tester.pumpWidget(app(host));
    final before = tester.state(find.byType(StatefulBuilder));

    await tester.pumpWidget(app(Center(child: host)));

    expect(tester.state(find.byType(StatefulBuilder)), same(before));
  });

  testWidgets('no host above throws a FlutterError naming it', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(
      () => context.showToast(message: 'x'),
      throwsA(
        isA<FlutterError>().having(
          (e) => e.message,
          'message',
          contains('StratumToastHost'),
        ),
      ),
    );
  });

  testWidgets('a call from a modal route shows above it', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        _button(
          'open',
          (c) => showAutoModal<void>(
            c,
            builder: (m) => ModalLayout(
              body: _button(
                'notify',
                (b) => b.showToast(message: 'From modal'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    expect(find.text('From modal'), findsOneWidget);
    expect(tester.getRect(find.text('From modal')).hasNaN, isFalse);
    // The notice, not the modal route under it, receives a tap at its
    // center: the overlay entry sits above every route.
    final center = tester.getCenter(find.text('From modal'));
    final target = tester
        .hitTestOnBinding(center)
        .path
        .map((entry) => entry.target)
        .whereType<RenderObject>()
        .first;
    expect(
      find.text('From modal').evaluate().map((e) => e.findRenderObject()),
      contains(target),
    );
  });

  testWidgets("a call with no size takes the theme's default size for the "
      'window, a call with a size wins', (tester) async {
    _view(tester, _phone);
    final sizes = <String, WidgetSize>{};
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(
            light: fakeTheme.copyWith(
              defaultWidgetSize: const StratumByWindowSize.all(
                WidgetSize.small,
              ),
            ),
          ),
          themeMode: ThemeMode.light,
          child: StratumToastHost(
            builder: (context, notice) {
              sizes[notice.message] = notice.size;
              return Text(notice.message);
            },
            child: child!,
          ),
        ),
        home: Scaffold(
          body: Column(
            children: [
              _button('plain', (c) => c.showToast(message: 'plain')),
              _button(
                'sized',
                (c) => c.showToast(message: 'sized', size: WidgetSize.medium),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('plain'));
    await tester.tap(find.text('sized'));
    await tester.pumpAndSettle();
    expect(sizes, {'plain': WidgetSize.small, 'sized': WidgetSize.medium});
  });

  testWidgets('a notice shown over a modal route draws above it when an '
      'earlier notice still shows', (tester) async {
    _view(tester, _phone);
    var acted = 0;
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _button('first', (c) => c.showToast(message: 'Earlier')),
            _button(
              'open',
              (c) => showCenterModal<void>(
                c,
                builder: (m) => ModalLayout(
                  body: _button(
                    'notify',
                    (b) => b.showToast(
                      message: 'Later',
                      primaryButton: StratumButton(
                        label: 'Undo',
                        onPressed: () => acted++,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('first'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    expect(find.text('Earlier'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(acted, 1);
  });

  testWidgets('a notice over a modal route places against the screen edges, '
      "not the covered page's footer or bottom", (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PageLayout(
              body: _button(
                'open',
                (c) => showCenterModal<void>(
                  c,
                  builder: (m) => ModalLayout(
                    body: _button(
                      'notify',
                      (b) =>
                          b.showToast(message: 'Edge', placement: _solidBottom),
                    ),
                  ),
                ),
              ),
              footer: const SizedBox(height: 60, child: Text('footer')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Edge')).bottom, closeTo(_phone.height, 1));
  });

  /// A page with a header and a [footer], under a host, with [placement]'s
  /// notice up.
  Future<void> notifyOnPage(
    WidgetTester tester, {
    required Size window,
    required double footer,
    required StratumToastPlacement placement,
  }) async {
    _view(tester, window);
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: StratumToastHost(child: child!),
        ),
        home: PageLayout(
          header: const SizedBox(height: 60, child: Text('header')),
          body: const Text('body'),
          footer: SizedBox(height: footer, child: const Text('footer')),
        ),
      ),
    );
    await tester.pump();
    tester
        .element(find.text('body'))
        .showToast(message: 'Saved', placement: placement);
    await tester.pumpAndSettle();
  }

  const floatBottom = StratumToastPlacement.float(
    StratumToastCorner.bottomCenter,
  );

  for (final (name, placement, isFloat)
      in <(String, StratumToastPlacement, bool)>[
        ('float', floatBottom, true),
        ('solid', _solidBottom, false),
      ]) {
    double gapOf(WidgetTester tester) =>
        isFloat ? tester.element(_fill('Saved')).theme.space.lg : 0;

    testWidgets('a $name notice with no room between the header and the footer '
        'rests right under the header', (tester) async {
      await notifyOnPage(
        tester,
        window: const Size(740, 360),
        footer: 270,
        placement: placement,
      );

      expect(
        tester.getRect(_fill('Saved')).top,
        closeTo(60 + gapOf(tester), 1),
      );
    });

    for (final (kind, window) in <(String, Size)>[
      ('phone', _phone),
      ('desktop', const Size(1280, 800)),
    ]) {
      testWidgets('a $name notice that fits on a $kind page stays right above '
          'the footer', (tester) async {
        await notifyOnPage(
          tester,
          window: window,
          footer: 100,
          placement: placement,
        );

        expect(
          tester.getRect(_fill('Saved')).bottom,
          window.height - 100 - gapOf(tester),
        );
      });
    }
  }

  /// [page] under a host, at [window], with the system bars of a phone.
  Future<void> pumpUnderHost(
    WidgetTester tester,
    Widget page, {
    required Size window,
    double keyboard = 0,
    double textScale = 1,
    bool reducesMotion = false,
  }) async {
    _view(tester, window);
    _bars(tester, const FakeViewPadding(top: 47, bottom: 34));
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reducesMotion,
          ),
          child: StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: StratumToastHost(child: child!),
          ),
        ),
        home: page,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> showOn(
    WidgetTester tester,
    StratumToastPlacement placement,
  ) async {
    tester
        .element(find.text('body'))
        .showToast(message: 'Saved', placement: placement);
    await tester.pumpAndSettle();
  }

  for (final (name, placement, isFloat)
      in <(String, StratumToastPlacement, bool)>[
        ('float', floatBottom, true),
        ('solid', _solidBottom, false),
      ]) {
    double gapOf(WidgetTester tester) =>
        isFloat ? tester.element(_fill('Saved')).theme.space.lg : 0;

    testWidgets('a $name notice with no room under the header stays above the '
        'keyboard', (tester) async {
      await pumpUnderHost(
        tester,
        const PageLayout(
          header: SizedBox(height: 56, child: Text('header')),
          body: Text('body'),
        ),
        window: const Size(740, 360),
        keyboard: 200,
      );

      await showOn(tester, placement);

      expect(
        tester.getRect(_fill('Saved')).bottom,
        closeTo(360 - 200 - gapOf(tester), 0.01),
      );
    });

    for (final window in const [_phone, Size(1280, 800)]) {
      testWidgets('a $name notice stays above the footer of a short page with '
          'no header, low in a $window window', (tester) async {
        await pumpUnderHost(
          tester,
          const Column(
            children: [
              Expanded(child: SizedBox()),
              SizedBox(
                height: 160,
                child: PageLayout(
                  body: Text('body'),
                  footer: SizedBox(height: 60, child: Text('footer')),
                ),
              ),
            ],
          ),
          window: window,
        );

        await showOn(tester, placement);

        // The footer pads the home indicator under its own 60.
        expect(
          tester.getRect(_fill('Saved')).bottom,
          closeTo(window.height - 60 - 34 - gapOf(tester), 0.01),
        );
      });
    }
  }

  testWidgets('a notice rests under the header of a page around the one that '
      'has the footer', (tester) async {
    await pumpUnderHost(
      tester,
      const PageLayout(
        header: SizedBox(height: 56, child: Text('header')),
        body: PageLayout(
          body: Text('body'),
          footer: SizedBox(height: 180, child: Text('footer')),
        ),
      ),
      window: const Size(740, 360),
    );

    await showOn(tester, floatBottom);

    expect(
      tester.getRect(_fill('Saved')).top,
      closeTo(47 + 56 + tester.element(_fill('Saved')).theme.space.lg, 0.01),
    );
  });

  testWidgets('a notice goes back above the footer once the page drops its '
      'header', (tester) async {
    final hasHeader = ValueNotifier(true);
    addTearDown(hasHeader.dispose);
    await pumpUnderHost(
      tester,
      ValueListenableBuilder(
        valueListenable: hasHeader,
        builder: (context, hasHeader, _) => PageLayout(
          header: hasHeader
              ? const SizedBox(height: 56, child: Text('header'))
              : null,
          body: const Text('body'),
          footer: const SizedBox(height: 180, child: Text('footer')),
        ),
      ),
      window: const Size(740, 360),
    );
    await showOn(tester, floatBottom);

    hasHeader.value = false;
    await tester.pumpAndSettle();

    expect(
      tester.getRect(_fill('Saved')).bottom,
      closeTo(
        360 - 34 - 180 - tester.element(_fill('Saved')).theme.space.lg,
        0.01,
      ),
    );
  });

  testWidgets('a notice goes down to the screen bottom once the page drops its '
      'footer', (tester) async {
    final hasFooter = ValueNotifier(true);
    addTearDown(hasFooter.dispose);
    await pumpUnderHost(
      tester,
      ValueListenableBuilder(
        valueListenable: hasFooter,
        builder: (context, hasFooter, _) => PageLayout(
          header: const SizedBox(height: 56, child: Text('header')),
          body: const Text('body'),
          footer: hasFooter
              ? const SizedBox(height: 180, child: Text('footer'))
              : null,
        ),
      ),
      window: const Size(390, 844),
    );
    await showOn(tester, floatBottom);

    hasFooter.value = false;
    await tester.pumpAndSettle();

    expect(
      tester.getRect(_fill('Saved')).bottom,
      closeTo(844 - 34 - tester.element(_fill('Saved')).theme.space.lg, 0.01),
    );
  });

  /// A page that leaves a notice of one line at the usual text size its place
  /// above the footer, and a taller one none.
  const tightPage = PageLayout(
    header: SizedBox(height: 56, child: Text('header')),
    body: Text('body'),
    footer: SizedBox(height: 100, child: Text('footer')),
  );
  const tightWindow = Size(740, 360);
  const headerEnd = 47.0 + 56;

  testWidgets('text scale: at twice the text size a notice that no longer fits '
      'above the footer rests whole under the header', (tester) async {
    const message = 'Saved in files';
    Future<Rect> noticeAt(double textScale) async {
      await pumpUnderHost(
        tester,
        tightPage,
        window: tightWindow,
        textScale: textScale,
      );
      tester
          .element(find.text('body'))
          .showToast(message: message, placement: floatBottom);
      await tester.pumpAndSettle();
      return tester.getRect(_fill(message));
    }

    final usual = await noticeAt(1);
    final gap = tester.element(_fill(message)).theme.space.lg;
    expect(usual.bottom, closeTo(tightWindow.height - 34 - 100 - gap, 0.01));
    await tester.pumpWidget(const SizedBox());

    final doubled = await noticeAt(2);
    expect(doubled.top, closeTo(headerEnd + gap, 0.01));
    expect(doubled.bottom, greaterThan(usual.bottom));
    expect(doubled.bottom, lessThanOrEqualTo(tightWindow.height));
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion: a notice that grows past its room goes under '
      'the header with no place between', (tester) async {
    await pumpUnderHost(
      tester,
      tightPage,
      window: tightWindow,
      reducesMotion: true,
    );
    final notice = tester
        .element(find.text('body'))
        .showToast(message: 'Saved', placement: floatBottom);
    await tester.pumpAndSettle();
    final before = tester.getRect(_fill('Saved')).bottom;
    final gap = tester.element(_fill('Saved')).theme.space.lg;
    expect(before, closeTo(tightWindow.height - 34 - 100 - gap, 0.01));

    const grown = 'Saved\nto the\nlibrary';
    notice.update(message: grown);
    final places = <double>{};
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final rect = tester.getRect(_fill(grown));
      if ((rect.bottom - before).abs() > 0.01) places.add(rect.top);
    }

    expect(places, [closeTo(headerEnd + gap, 0.01)]);
  });

  testWidgets('a notice that grows after its screen corners were drawn is '
      'placed again', (tester) async {
    _view(tester, const Size(740, 360));
    _bars(tester, const FakeViewPadding(top: 47));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) {
          final data = MediaQuery.of(context);
          // `copyWith` takes no corner radii.
          return MediaQuery(
            data: MediaQueryData(
              size: data.size,
              padding: data.padding,
              viewPadding: data.viewPadding,
              displayCornerRadii: BorderRadius.circular(55),
            ),
            child: StratumThemeApplication(
              themes: StratumThemeSet(light: fakeTheme),
              themeMode: ThemeMode.light,
              child: StratumToastHost(child: child!),
            ),
          );
        },
        // The page sees no inset, so its header ends above the status bar
        // that the host sees.
        home: Builder(
          builder: (context) => MediaQuery.removeViewPadding(
            context: context,
            removeTop: true,
            child: const PageLayout(
              header: SizedBox(height: 20, child: Text('header')),
              body: Text('body'),
              footer: SizedBox(height: _grownFooter, child: Text('footer')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final notice = tester
        .element(find.text('body'))
        .showToast(message: 'Saved', placement: floatBottom);
    await tester.pumpAndSettle();

    notice.update(message: 'Saved\nto the\nlibrary');
    await tester.pump();
    await tester.pumpAndSettle();

    final look = toastSurface('Saved\nto the\nlibrary');
    expect(
      tester.getRect(look).top,
      closeTo(47 + tester.element(look).theme.space.lg, 0.01),
    );
  });

  Future<void> pumpHostInPage(WidgetTester tester, Widget child) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: StratumToastHost(child: child),
      ),
    );
    await tester.pump();
  }

  Navigator navigatorOf(String body) => Navigator(
    onDidRemovePage: (_) {},
    pages: [
      MaterialPage<void>(
        child: PageLayout(
          body: Text(body),
          footer: const SizedBox(height: 100, child: Text('footer')),
        ),
      ),
    ],
  );

  Future<void> showSaved(
    WidgetTester tester,
    String body, {
    StratumToastCorner corner = StratumToastCorner.bottomCenter,
    String message = 'Saved',
  }) async {
    tester
        .element(find.text(body))
        .showToast(
          message: message,
          placement: StratumToastPlacement.float(corner),
        );
    await tester.pumpAndSettle();
  }

  testWidgets('a host inside a page rests a notice above the footer of the '
      'page it wraps', (tester) async {
    await pumpHostInPage(tester, navigatorOf('body'));

    await showSaved(tester, 'body');

    expect(
      tester.getRect(_fill('Saved')).bottom,
      lessThan(_phone.height - 100),
    );
  });

  testWidgets(
    'a host inside a page rests a later notice above the footer too, once '
    'the spoken text of the first stands beside the page',
    (tester) async {
      await pumpHostInPage(tester, navigatorOf('body'));
      await showSaved(
        tester,
        'body',
        corner: StratumToastCorner.topCenter,
        message: 'First',
      );

      await showSaved(tester, 'body');

      expect(
        tester.getRect(_fill('Saved')).bottom,
        lessThan(_phone.height - 100),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('a host inside a page shows a notice while the first of its '
      'tabs is hidden', (tester) async {
    await pumpHostInPage(
      tester,
      IndexedStack(
        index: 1,
        children: [navigatorOf('tab one'), navigatorOf('tab two')],
      ),
    );

    await showSaved(tester, 'tab two');

    expect(find.text('Saved').hitTestable(), findsOneWidget);
  });

  testWidgets('a modal layout route in a nested navigator leaves the page '
      'around that navigator uncovered, so a notice sits above its footer', (
    tester,
  ) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        PageLayout(
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => PageLayout(
                body: _button(
                  'open',
                  (c) => showCenterModal<void>(
                    c,
                    useRootNavigator: false,
                    builder: (m) => ModalLayout(
                      body: _button(
                        'notify',
                        (b) => b.showToast(
                          message: 'Shell',
                          placement: _solidBottom,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          footer: const SizedBox(height: 60, child: Text('footer')),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    final footerTop = tester.getRect(find.text('footer')).top;
    expect(tester.getRect(_fill('Shell')).bottom, closeTo(footerTop, 1));
  });

  testWidgets('a back that only drops a local history entry of a modal layout '
      'route keeps a notice against the screen edges', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PageLayout(
              body: _button(
                'open',
                (c) => showCenterModal<void>(
                  c,
                  builder: (m) => ModalLayout(
                    body: Column(
                      children: [
                        _button(
                          'search',
                          (b) =>
                              ModalRoute.of(b)!
                                  .addLocalHistoryEntry(LocalHistoryEntry()),
                        ),
                        _button('back', (b) => Navigator.of(b).pop()),
                        _button(
                          'notify',
                          (b) => b.showToast(
                            message: 'Edge',
                            placement: _solidBottom,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              footer: const SizedBox(height: 60, child: Text('footer')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('search'));
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(find.text('notify'), findsOneWidget);

    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Edge')).bottom, closeTo(_phone.height, 1));
  });

  testWidgets('a notice already showing moves to the screen edge while a modal '
      'layout route covers its page, and back after it closes', (tester) async {
    _view(tester, _phone);
    late PageAreasController areas;
    await tester.pumpWidget(
      _app(
        Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PageLayout(
              body: Column(
                children: [
                  _button('show', (c) {
                    areas = PageAreasRegistry.controllerOf(c)!;
                    c.showToast(message: 'Early', placement: _solidBottom);
                  }),
                  _button(
                    'open',
                    (c) => showCenterModal<void>(
                      c,
                      builder: (m) => ModalLayout(
                        body: _button('close', (b) => Navigator.of(b).pop()),
                      ),
                    ),
                  ),
                ],
              ),
              footer: const SizedBox(height: 60, child: Text('footer')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    final footerTop = tester.getRect(find.text('footer')).top;
    expect(tester.getRect(_fill('Early')).bottom, closeTo(footerTop, 1));
    final before = areas.version.value;
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    // The route's own wake-up, not a rebuild the covered page may cause.
    expect(areas.version.value, greaterThan(before));
    expect(tester.getRect(_fill('Early')).bottom, closeTo(_phone.height, 1));
    final opened = areas.version.value;
    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(areas.version.value, greaterThan(opened));
    expect(tester.getRect(_fill('Early')).bottom, closeTo(footerTop, 1));
  });

  testWidgets('a modal layout route over a nested page rebuilds no slot the '
      'developer passed, and a notice still moves to the screen edge and '
      'back', (tester) async {
    _view(tester, _phone);
    var bodyBuilds = 0;
    var footerBuilds = 0;
    await tester.pumpWidget(
      _app(
        Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PageLayout(
              body: Builder(
                builder: (c) {
                  bodyBuilds++;
                  return Column(
                    children: [
                      _button(
                        'show',
                        (c) => c.showToast(
                          message: 'Early',
                          placement: _solidBottom,
                        ),
                      ),
                      _button(
                        'open',
                        (c) => showCenterModal<void>(
                          c,
                          builder: (m) => ModalLayout(
                            body: _button(
                              'close',
                              (b) => Navigator.of(b).pop(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              footer: Builder(
                builder: (_) {
                  footerBuilds++;
                  return const SizedBox(height: 60, child: Text('footer'));
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    final footerTop = tester.getRect(find.text('footer')).top;
    final (body, footer) = (bodyBuilds, footerBuilds);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Early')).bottom, closeTo(_phone.height, 1));
    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Early')).bottom, closeTo(footerTop, 1));
    expect((bodyBuilds, footerBuilds), (body, footer));
  });

  testWidgets('a page pushed from inside an open modal layout route places a '
      'notice against its own footer', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        _button(
          'open',
          (c) => showCenterModal<void>(
            c,
            builder: (m) => ModalLayout(
              body: _button(
                'push',
                (b) => Navigator.of(b, rootNavigator: true).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PageLayout(
                      body: _button(
                        'notify',
                        (n) => n.showToast(
                          message: 'Own',
                          placement: _solidBottom,
                        ),
                      ),
                      footer: const SizedBox(height: 60, child: Text('footer')),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('push'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    final footerTop = tester.getRect(find.text('footer')).top;
    expect(tester.getRect(_fill('Own')).bottom, closeTo(footerTop, 1));
  });

  testWidgets('a page inside the upper of two stacked modal layout routes '
      'places a notice against its own footer', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        _button(
          'open',
          (c) => showCenterModal<void>(
            c,
            builder: (m) => ModalLayout(
              body: _button(
                'open upper',
                (b) => showCenterModal<void>(
                  b,
                  builder: (u) => ModalLayout(
                    body: SizedBox(
                      height: 200,
                      child: PageLayout(
                        body: _button(
                          'notify',
                          (n) => n.showToast(
                            message: 'Own',
                            placement: _solidBottom,
                          ),
                        ),
                        footer: const SizedBox(
                          height: 60,
                          child: Text('footer'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open upper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    final footerTop = tester.getRect(find.text('footer')).top;
    expect(tester.getRect(_fill('Own')).bottom, closeTo(footerTop, 1));
  });

  testWidgets('a dialog above an open modal layout route leaves a notice '
      'against the screen edge', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PageLayout(
              body: _button(
                'open',
                (c) => showCenterModal<void>(
                  c,
                  builder: (m) => ModalLayout(
                    body: _button(
                      'dialog',
                      (b) => showDialog<void>(
                        context: b,
                        builder: (_) => _button(
                          'notify',
                          (n) => n.showToast(
                            message: 'Edge',
                            placement: _solidBottom,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              footer: const SizedBox(height: 60, child: Text('footer')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('dialog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Edge')).bottom, closeTo(_phone.height, 1));
  });

  testWidgets('a full page pushed from inside a modal layout route holds the '
      'notice at its footer, and the pop returns it to the screen edge', (
    tester,
  ) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PageLayout(
              body: _button(
                'open',
                (c) => showCenterModal<void>(
                  c,
                  builder: (m) => ModalLayout(
                    body: Column(
                      children: [
                        _button(
                          'notify',
                          (n) => n.showToast(
                            message: 'Moves',
                            placement: _solidBottom,
                          ),
                        ),
                        _button(
                          'push',
                          (b) => Navigator.of(b, rootNavigator: true).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PageLayout(
                                body: _button(
                                  'back',
                                  (n) => Navigator.of(n).pop(),
                                ),
                                footer: const SizedBox(
                                  height: 60,
                                  child: Text('inner footer'),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              footer: const SizedBox(height: 60, child: Text('footer')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('notify'));
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Moves')).bottom, closeTo(_phone.height, 1));
    await tester.tap(find.text('push'));
    await tester.pumpAndSettle();
    final innerTop = tester.getRect(find.text('inner footer')).top;
    expect(tester.getRect(_fill('Moves')).bottom, closeTo(innerTop, 1));
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Moves')).bottom, closeTo(_phone.height, 1));
  });

  testWidgets('a sheet layout route tells the registry when it opens and '
      'closes', (tester) async {
    _view(tester, _phone);
    late PageAreasController areas;
    await tester.pumpWidget(
      _app(
        _button('open', (c) {
          areas = PageAreasRegistry.controllerOf(c)!;
          unawaited(
            showSheetModal<void>(
              c,
              builder: (m) => ModalLayout(
                body: _button('close', (b) => Navigator.of(b).pop()),
              ),
            ),
          );
        }),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final opened = areas.version.value;
    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(areas.version.value, greaterThan(opened));
  });

  testWidgets('a second solid notice waits for the first', (tester) async {
    _view(tester, _phone);
    await _show(tester, [
      'one',
      'two',
    ], placement: const StratumToastPlacement.solid(StratumToastEdge.bottom));
    expect(find.text('one'), findsOneWidget);
    expect(find.text('two'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('two'), findsOneWidget);
  });

  testWidgets('a corner stacks 3; a 4th drops the oldest', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          for (final m in ['a', 'b', 'c', 'd']) {
            c.showToast(message: m);
          }
        }),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    for (final m in ['b', 'c', 'd']) {
      expect(find.text(m), findsOneWidget);
    }
  });

  testWidgets('the newest bottom-corner notice sits nearest the edge', (
    tester,
  ) async {
    _view(tester, _phone);
    await _show(tester, ['old', 'new']);
    final oldBottom = tester.getRect(find.text('old')).bottom;
    final newBottom = tester.getRect(find.text('new')).bottom;
    // The newest lands closest to the anchored bottom edge.
    expect(newBottom, greaterThan(oldBottom));
  });

  testWidgets('a solid top notice runs under the status bar, its text below', (
    tester,
  ) async {
    _view(tester, _phone);
    _bars(tester, const FakeViewPadding(top: 44));
    await _show(tester, [
      'Top',
    ], placement: const StratumToastPlacement.solid(StratumToastEdge.top));
    expect(tester.getRect(find.text('Top')).top, greaterThanOrEqualTo(44));
    expect(tester.getRect(_fill('Top')).top, 0);
    expect(tester.getRect(_fill('Top')).width, 390);
  });

  testWidgets('a bottom notice rides above the keyboard', (tester) async {
    _view(tester, _phone);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await _show(tester, ['Up']);
    expect(
      tester.getRect(find.text('Up')).bottom,
      lessThanOrEqualTo(844 - 300),
    );
  });

  testWidgets('RTL puts bottom start on the right', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        _button(
          'go',
          (c) => c.showToast(
            message: 'Start',
            placement: const StratumToastPlacement.float(
              StratumToastCorner.bottomStart,
            ),
          ),
        ),
        direction: TextDirection.rtl,
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    // Exact edge: bottom start under RTL is the bottom right
    // corner, the float margin off the right edge.
    expect(tester.getRect(_fill('Start')).right, closeTo(390 - 20, 0.5));
    expect(tester.getRect(_fill('Start')).left, closeTo(20, 0.5));
  });

  testWidgets('a remounted host shows again at the same corner', (
    tester,
  ) async {
    _view(tester, _phone);
    await _show(
      tester,
      ['first'],
      placement: const StratumToastPlacement.float(
        StratumToastCorner.bottomEnd,
      ),
    );
    expect(find.text('first'), findsOneWidget);
    // Unmount the tree, then remount a fresh host; the process-wide
    // managers the host cleared on dispose must not swallow the notice.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await _show(
      tester,
      ['second'],
      placement: const StratumToastPlacement.float(
        StratumToastCorner.bottomEnd,
      ),
    );
    expect(find.text('second'), findsOneWidget);
    // Green teardown proves no timer outlived the first host.
  });

  testWidgets('the host builds no second wrapper above an app one', (
    tester,
  ) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      ToastificationWrapper(
        child: _app(_button('go', (c) => c.showToast(message: 'W'))),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('W'), findsOneWidget);
    expect(
      find.byType(ToastificationWrapper),
      findsOneWidget,
      reason: 'the host must reuse the app wrapper, not assert on a second',
    );
  });

  testWidgets('under an app wrapper above the app, a '
      'customStyle with .at() overrides resolves for the window size', (
    tester,
  ) async {
    _view(tester, const Size(1300, 800));
    const black = Color(0xFF000000);
    await tester.pumpWidget(
      ToastificationWrapper(
        child: _app(
          _button(
            'go',
            (c) => c.showToast(
              message: 'W',
              customStyle: const WidgetStyle(backgroundColor: Color(0xFFFFFFFF))
                  .at(desktop: const WidgetStyle(backgroundColor: black)),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(toastSurfaceStyle(tester, 'W').backgroundColor, black);
  });

  testWidgets('a solid bottom notice rides above the keyboard', (tester) async {
    _view(tester, _phone);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await _show(tester, [
      'Up solid',
    ], placement: const StratumToastPlacement.solid(StratumToastEdge.bottom));
    expect(
      tester.getRect(_fill('Up solid')).bottom,
      lessThanOrEqualTo(844 - 300),
    );
  });

  testWidgets('a float notice width follows a window widened while it shows', (
    tester,
  ) async {
    // A narrow first show freezes a small cap (320 = 360 - 2*lg) if the
    // width lives in toastification's config; widening past the token's
    // own cap (430 = 480 - 2*lg) must still grow the rendered width, or
    // the viewport-clamped frozen value would mask a narrower resize.
    _view(tester, const Size(360, 844));
    await _show(
      tester,
      ['Wide'],
      placement: const StratumToastPlacement.float(
        StratumToastCorner.bottomCenter,
      ),
    );
    final narrowWidth = tester.getRect(_fill('Wide')).width;
    _view(tester, const Size(800, 844));
    await tester.pump();
    expect(tester.getRect(_fill('Wide')).width, greaterThan(narrowWidth));
  });

  testWidgets('a float notice in an app laid out narrower than its window is '
      'as wide as in a window of that width', (tester) async {
    const placement = StratumToastPlacement.float(StratumToastCorner.bottomEnd);
    _view(tester, const Size(400, 844));
    await _show(tester, ['Narrow'], placement: placement);
    final inWindow = tester.getRect(_fill('Narrow'));
    await tester.pumpWidget(const SizedBox());

    _view(tester, const Size(1600, 844));
    await tester.binding.setSurfaceSize(const Size(400, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _show(tester, ['Narrow'], placement: placement);
    expect(tester.getRect(_fill('Narrow')), inWindow);
  });

  testWidgets('a solid notice in an app laid out shorter than its window '
      'sits directly above the page footer', (tester) async {
    _view(tester, const Size(400, 900));
    await tester.binding.setSurfaceSize(const Size(400, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(
        PageLayout(
          footer: const SizedBox(height: 40, child: Text('Foot')),
          body: _button('go', (c) {
            c.showToast(message: 'Above', placement: _solidBottom);
          }),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_fill('Above')).bottom,
      tester.getRect(find.text('Foot')).top,
    );
  });

  testWidgets('a notice in an app box away from the window origin keeps the '
      'place above the footer it has in a window of that size', (tester) async {
    const size = Size(400, 600);
    final inWindow = await _footerGaps(
      tester,
      window: size,
      box: Offset.zero & size,
    );
    final inBox = await _footerGaps(
      tester,
      window: const Size(1600, 900),
      box: const Offset(600, 150) & size,
    );
    expect(inBox, inWindow);
  });

  testWidgets('a notice in a desktop app box away from the window origin '
      'centers in the page body', (tester) async {
    _view(tester, const Size(2200, 1200));
    await tester.pumpWidget(
      _boxedApp(
        ValueNotifier(const Offset(400, 200) & const Size(1400, 800)),
        PageLayout(
          left: const SizedBox(width: 200),
          body: SizedBox.expand(
            key: const Key('page-body'),
            child: _button('go', (c) {
              c.showToast(message: 'Middle', placement: _bottomCenter);
            }),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    final body = tester.getRect(find.byKey(const Key('page-body')));
    final notice = tester.getRect(_fill('Middle'));
    expect(notice.center.dx, body.center.dx);
    expect(notice.bottom, lessThanOrEqualTo(body.bottom));
  });

  testWidgets('a notice with no room above the footer rests right under the '
      'header of an app box away from the window origin', (tester) async {
    _view(tester, const Size(1600, 900));
    const box = Rect.fromLTWH(600, 150, 740, 360);
    await tester.pumpWidget(
      _boxedApp(
        ValueNotifier(box),
        PageLayout(
          header: const SizedBox(height: 60, child: Text('header')),
          footer: const SizedBox(height: 270, child: Text('footer')),
          body: _button('go', (c) {
            c
              ..showToast(message: 'Solid', placement: _solidBottom)
              ..showToast(message: 'Float', placement: _bottomCenter);
          }),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    final lg = tester.element(_fill('Float')).theme.space.lg;
    expect(tester.getRect(_fill('Solid')).top, closeTo(box.top + 60, 1));
    expect(tester.getRect(_fill('Float')).top, closeTo(box.top + 60 + lg, 1));
  });

  testWidgets('a host asked for its intrinsic height throws nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const Center(
          child: IntrinsicHeight(
            child: StratumToastHost(child: SizedBox(width: 100, height: 100)),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a notice beside a fixed column takes the width the app has '
      'left', (tester) async {
    _view(tester, const Size(300, 844));
    await _show(tester, ['Beside'], placement: _bottomCenter);
    final alone = tester.getRect(_fill('Beside'));
    await tester.pumpWidget(const SizedBox());

    _view(tester, const Size(900, 844));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: StratumToastHost(
            child: Row(
              children: [
                const SizedBox(width: 600),
                Expanded(child: child!),
              ],
            ),
          ),
        ),
        home: Scaffold(
          body: _button('go', (c) {
            c.showToast(message: 'Beside', placement: _bottomCenter);
          }),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Beside')), alone.shift(const Offset(600, 0)));
  });

  testWidgets('a showing notice follows its app box as it moves, above the '
      'footer', (tester) async {
    _view(tester, const Size(1600, 900));
    final box = ValueNotifier(const Offset(100, 50) & const Size(400, 600));
    await tester.pumpWidget(
      _boxedApp(
        box,
        PageLayout(
          footer: const SizedBox(height: 40, child: Text('Foot')),
          body: _button('go', (c) {
            c.showToast(message: 'Moved', placement: _bottomCenter);
          }),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    final before = tester.getRect(_fill('Moved'));
    expect(before.bottom, tester.getRect(find.text('Foot')).top - 20);
    box.value = box.value.shift(const Offset(500, 200));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_fill('Moved')),
      before.shift(const Offset(500, 200)),
    );
  });

  testWidgets('a notice in an app drawn at half size keeps the distance above '
      'the footer it has unscaled', (tester) async {
    _view(tester, const Size(400, 600));
    Future<List<double>> gaps(double scale) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: Transform.scale(
              scale: scale,
              child: StratumToastHost(child: child!),
            ),
          ),
          home: Scaffold(
            body: PageLayout(
              footer: const SizedBox(height: 40, child: Text('Foot')),
              body: _button('go', (c) {
                c
                  ..showToast(message: 'Solid', placement: _solidBottom)
                  ..showToast(message: 'Float', placement: _bottomCenter);
              }),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      final footer = tester.getRect(find.text('Foot')).top;
      final result = [
        for (final message in ['Solid', 'Float'])
          (footer - tester.getRect(_fill(message)).bottom) / scale,
      ];
      await tester.pumpWidget(const SizedBox());
      return result;
    }

    final unscaled = await gaps(1);
    final scaled = await gaps(0.5);
    expect(scaled, [for (final gap in unscaled) closeTo(gap, 0.01)]);
  });

  group('in an app drawn scaled', () {
    const window = Size(740, 360);

    /// A host drawn at [scale] from its top left corner over a page with a
    /// header, and a footer of [footer].
    Widget scaledApp(ValueListenable<double> scale, double footer) =>
        MaterialApp(
          builder: (context, child) => StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: ValueListenableBuilder(
              valueListenable: scale,
              child: StratumToastHost(child: child!),
              builder: (_, scale, host) => Transform.scale(
                scale: scale,
                alignment: Alignment.topLeft,
                child: host,
              ),
            ),
          ),
          home: PageLayout(
            header: const SizedBox(height: 90, child: Text('header')),
            body: const Text('body'),
            footer: SizedBox(height: footer, child: const Text('footer')),
          ),
        );

    /// The notice's top in the app's own pixels.
    double topAt(WidgetTester tester, double scale) =>
        tester.getRect(_fill('Saved')).top / scale;

    Future<double> topOver(
      WidgetTester tester, {
      required double scale,
      required double footer,
    }) async {
      _view(tester, window);
      await tester.pumpWidget(scaledApp(ValueNotifier(scale), footer));
      await showOn(tester, floatBottom);
      final top = topAt(tester, scale);
      await tester.pumpWidget(const SizedBox());
      return top;
    }

    for (final (scale, footer) in [(0.5, 120.0), (1.5, 180.0)]) {
      testWidgets('at $scale times a notice keeps the place between the header '
          'and a footer of $footer it has unscaled', (tester) async {
        final unscaled = await topOver(tester, scale: 1, footer: footer);

        expect(
          await topOver(tester, scale: scale, footer: footer),
          closeTo(unscaled, 0.01),
        );
      });
    }

    testWidgets('a notice keeps its place as the scale changes', (
      tester,
    ) async {
      _view(tester, window);
      final scale = ValueNotifier(1.0);
      addTearDown(scale.dispose);
      await tester.pumpWidget(scaledApp(scale, 120));
      await showOn(tester, floatBottom);
      final unscaled = topAt(tester, 1);

      scale.value = 0.5;
      await tester.pumpAndSettle();

      expect(topAt(tester, 0.5), closeTo(unscaled, 0.01));
    });
  });

  testWidgets('a notice in an app box that ends above the window bottom rides '
      'above the keyboard only by what the keyboard covers of it', (
    tester,
  ) async {
    _view(tester, const Size(400, 900));
    await tester.pumpWidget(
      _boxedApp(
        ValueNotifier(Offset.zero & const Size(400, 600)),
        _button('go', (c) {
          c
            ..showToast(message: 'Solid', placement: _solidBottom)
            ..showToast(message: 'Float', placement: _bottomCenter);
        }),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 400);
    await tester.pumpAndSettle();
    expect(tester.getRect(_fill('Solid')).bottom, 500);
    expect(tester.getRect(_fill('Float')).bottom, 480);
  });

  testWidgets('a notice of a host nested above a page stays above its '
      'footer', (tester) async {
    _view(tester, const Size(400, 600));
    await tester.pumpWidget(
      _app(
        StratumToastHost(
          child: PageLayout(
            footer: const SizedBox(height: 40, child: Text('Foot')),
            body: _button('go', (c) {
              c.showToast(message: 'Nested', placement: _bottomCenter);
            }),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_fill('Nested')).bottom,
      tester.getRect(find.text('Foot')).top - 20,
    );
  });

  testWidgets('a notice of the outer host stays above the footer of a page '
      'under a nested host', (tester) async {
    _view(tester, const Size(400, 600));
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _button('go', (c) {
              c.showToast(message: 'Outer', placement: _bottomCenter);
            }),
            const Expanded(
              child: StratumToastHost(
                child: PageLayout(
                  footer: SizedBox(height: 40, child: Text('Foot')),
                  body: SizedBox(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_fill('Outer')).bottom,
      tester.getRect(find.text('Foot')).top - 20,
    );
  });

  testWidgets('a nested host dispose does not freeze the outer host', (
    tester,
  ) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _button('outer', (c) => c.showToast(message: 'Outer')),
            StratumToastHost(
              child: _button('inner', (c) => c.showToast(message: 'Inner')),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('outer'));
    await tester.pumpAndSettle();
    expect(find.text('Outer'), findsOneWidget);
    // Unmount the inner host only; the outer host and its notice stay.
    await tester.pumpWidget(
      _app(_button('outer', (c) => c.showToast(message: 'Outer'))),
    );
    await tester.pump();
    expect(find.text('Outer'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Outer'), findsNothing);
  });

  testWidgets('a nested host disposed with a float notice open leaves no '
      'error when the notice timer fires', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        StratumToastHost(
          child: _button('inner', (c) => c.showToast(message: 'Inner')),
        ),
      ),
    );
    await tester.tap(find.text('inner'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Inner'), findsOneWidget);
    await tester.pumpWidget(_app(const SizedBox()));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a showToast call from initState defers past the build phase', (
    tester,
  ) async {
    _view(tester, _phone);
    await tester.pumpWidget(_app(const _ShowOnMount('OnMount')));
    await tester.pumpAndSettle();
    expect(find.text('OnMount'), findsOneWidget);
  });

  testWidgets('three solid notices show one after another in call order', (
    tester,
  ) async {
    _view(tester, _phone);
    await _show(tester, [
      'one',
      'two',
      'three',
    ], placement: const StratumToastPlacement.solid(StratumToastEdge.bottom));
    expect(find.text('one'), findsOneWidget);
    expect(find.text('two'), findsNothing);
    expect(find.text('three'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsOneWidget);
    expect(find.text('three'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('two'), findsNothing);
    expect(find.text('three'), findsOneWidget);
  });

  testWidgets('the newest top-corner notice sits nearest the edge', (
    tester,
  ) async {
    _view(tester, _phone);
    await _show(
      tester,
      ['old', 'new'],
      placement: const StratumToastPlacement.float(
        StratumToastCorner.topCenter,
      ),
    );
    final oldTop = tester.getRect(find.text('old')).top;
    final newTop = tester.getRect(find.text('new')).top;
    // Mirrored: at a top corner, the newest lands nearest the edge.
    expect(newTop, lessThan(oldTop));
  });

  testWidgets('a manual close runs the same bookkeeping as the timer, so '
      'a queued solid notice can show', (tester) async {
    _view(tester, _phone);
    final handle = tester.ensureSemantics();
    const solidBottom = StratumToastPlacement.solid(StratumToastEdge.bottom);
    await tester.pumpWidget(
      _app(
        ColumnLayout(
          children: [
            _button(
              'go',
              (c) => c.showToast(message: 'one', placement: solidBottom),
            ),
            _button(
              'go2',
              (c) => c.showToast(message: 'two', placement: solidBottom),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    // A manual close (the close button) must run the same bookkeeping
    // the timer close does, clearing `_solidShowing`, or a queued and a
    // freshly-called solid notice both wait behind it forever.
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsNothing);
    await tester.tap(find.text('go2'));
    await tester.pumpAndSettle();
    expect(find.text('two'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a manual close frees its corner, so a later show needs no '
      'extra eviction', (tester) async {
    _view(tester, _phone);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        ColumnLayout(
          children: [
            _button('go', (c) {
              for (final m in ['a', 'b', 'c']) {
                c.showToast(message: m);
              }
            }),
            _button('go2', (c) => c.showToast(message: 'd')),
          ],
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    for (final m in ['a', 'b', 'c']) {
      expect(find.text(m), findsOneWidget);
    }
    // Manually close the newest ('c'); a stale entry left behind in the
    // corner's own list would still read 3 live and wrongly evict the
    // oldest ('a') once a 4th notice lands, though only 2 are live.
    await tester.tap(
      find.descendant(
        of: find
            .ancestor(
              of: find.text('c'),
              matching: find.byType(StratumToastPlainLook),
            )
            .first,
        matching: find.bySemanticsLabel('Close'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('c'), findsNothing);
    await tester.tap(find.text('go2'));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsOneWidget);
    expect(find.text('b'), findsOneWidget);
    expect(find.text('d'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a bare showToast with no gesture still reaches a '
      'float corner with live entries', (tester) async {
    _view(tester, _phone);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          for (final m in ['a', 'b', 'c']) {
            c.showToast(message: m);
          }
        }),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    for (final m in ['a', 'b', 'c']) {
      expect(find.text(m), findsOneWidget);
    }
    // No tap, no setState: an async callback's own call, on a
    // float corner that already holds 3 live entries.
    final context = tester.element(find.text('go'));
    unawaited(Future<void>.microtask(() => context.showToast(message: 'd')));
    await tester.pumpAndSettle();
    for (final m in ['b', 'c', 'd']) {
      expect(find.text(m), findsOneWidget);
    }
    expect(find.text('a'), findsNothing);
    handle.dispose();
  });

  testWidgets('a bare showToast with no gesture, from a Future callback, '
      'lands on a corner that already has a live entry', (tester) async {
    _view(tester, _phone);
    late BuildContext ctx;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    ctx.showToast(message: 'first');
    await tester.pumpAndSettle();
    expect(find.text('first'), findsOneWidget);
    // No tap, no setState: an async callback's own call (an await then
    // show, a timer, a stream event all reach this same path), on a
    // corner whose overlay entry already exists, must still flush
    // toastification's post-frame insert.
    unawaited(Future<void>.microtask(() => ctx.showToast(message: 'second')));
    await tester.pumpAndSettle();
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets('a 4th show at one corner leaves another untouched', (
    tester,
  ) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          for (final m in ['a', 'b', 'c', 'd']) {
            c.showToast(
              message: m,
              placement: const StratumToastPlacement.float(
                StratumToastCorner.bottomCenter,
              ),
            );
          }
          c.showToast(
            message: 'top',
            placement: const StratumToastPlacement.float(
              StratumToastCorner.topCenter,
            ),
          );
        }),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    for (final m in ['b', 'c', 'd']) {
      expect(find.text(m), findsOneWidget);
    }
    expect(find.text('top'), findsOneWidget);
  });

  testWidgets('a manual close shows the queued solid '
      'notice even when the 50 ms overlay teardown lands between its frames', (
    tester,
  ) async {
    _view(tester, _phone);
    final handle = tester.ensureSemantics();
    await _show(tester, ['one', 'two'], placement: _solidBottom);
    expect(find.text('one'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close'));
    // Frame by frame, never 100 ms steps: toastification tears an emptied
    // overlay entry down 50 ms after the close, between the two frames a
    // reused entry needs for its post-frame add.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('under reduced motion a timer close shows '
      'the queued solid notice, stepped frame by frame', (tester) async {
    _view(tester, _phone);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          for (final m in ['one', 'two']) {
            c.showToast(message: m, placement: _solidBottom);
          }
        }),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump();
    expect(find.text('one'), findsOneWidget);
    // The close timer fires at the end of this step; under reduced motion
    // the overlay teardown follows 50 ms later.
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsOneWidget);
  });

  testWidgets('a second close of one notice '
      'never shows two solid notices at once', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          for (final m in ['one', 'two', 'three']) {
            c.showToast(message: m, placement: _solidBottom);
          }
        }),
        // An app look that closes twice, as a late async call can.
        builder: (context, notice) => TextButton(
          onPressed: () {
            notice
              ..close()
              ..close();
          },
          child: Text(notice.message),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    await tester.tap(find.text('one'));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsOneWidget);
    expect(find.text('three'), findsNothing);
  });

  testWidgets('a show from a post-frame callback '
      'requests the frame that lands it', (tester) async {
    _view(tester, _phone);
    late BuildContext ctx;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    // An idle screen: one frame runs, and its post-frame callback shows.
    tester.binding
      ..addPostFrameCallback((_) => ctx.showToast(message: 'PostFrame'))
      ..scheduleFrame();
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('PostFrame'), findsOneWidget);
  });

  testWidgets('the default placement leaves the caller '
      'independent of the window size', (tester) async {
    _view(tester, _phone);
    var builds = 0;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (c) {
            builds++;
            return TextButton(
              onPressed: () => c.showToast(message: 'Default'),
              child: const Text('go'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Default'), findsOneWidget);
    final before = builds;
    // Phone to desktop crosses two breakpoints.
    _view(tester, const Size(1400, 900));
    await tester.pumpAndSettle();
    expect(builds, before);
  });

  testWidgets('a keyboard change rebuilds no host builder '
      'while a float notice shows', (tester) async {
    _view(tester, _phone);
    await _show(tester, ['Float']);
    var hostRebuilds = 0;
    debugOnRebuildDirtyWidget = (element, builtOnce) {
      if ('${element.widget.key}'.contains('StratumToastHost.solid')) {
        hostRebuilds++;
      }
    };
    try {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();
    } finally {
      debugOnRebuildDirtyWidget = null;
    }
    expect(hostRebuilds, 0);
  });

  testWidgets('a second root host beside the first fails in debug, since '
      'toastification keeps one wrapper and its managers per process', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ToastificationWrapper(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              Expanded(child: StratumToastHost(child: SizedBox())),
              Expanded(child: StratumToastHost(child: SizedBox())),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.takeException(),
      isA<FlutterError>().having(
        (e) => e.message,
        'message',
        contains('one root StratumToastHost'),
      ),
    );
  });

  testWidgets('an app builder look takes the width cap '
      'and the corner of every float placement', (tester) async {
    const window = Size(1400, 900);
    _view(tester, window);
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          for (final corner in StratumToastCorner.values) {
            c.showToast(
              message: corner.name,
              placement: StratumToastPlacement.float(corner),
            );
          }
        }),
        // A look with no width of its own: the host alone places it.
        builder: (context, notice) => SizedBox(
          key: ValueKey(notice.message),
          height: 40,
          child: Text(notice.message),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    final theme = tester.element(find.text('go')).theme;
    final lg = theme.space.lg;
    for (final corner in StratumToastCorner.values) {
      final name = corner.name;
      final look = tester.getRect(find.byKey(ValueKey(name)));
      expect(
        look.width,
        closeTo(theme.layouts.maxWidthMobile, 0.5),
        reason: name,
      );
      final x = switch (corner) {
        StratumToastCorner.topStart ||
        StratumToastCorner.bottomStart => look.left - lg,
        StratumToastCorner.topCenter ||
        StratumToastCorner.bottomCenter => look.center.dx - window.width / 2,
        StratumToastCorner.topEnd ||
        StratumToastCorner.bottomEnd => window.width - lg - look.right,
      };
      expect(x, closeTo(0, 0.5), reason: name);
      final y = name.startsWith('top')
          ? look.top - lg
          : window.height - lg - look.bottom;
      expect(y, closeTo(0, 0.5), reason: name);
    }
  });

  testWidgets('a bottom float above the keyboard counts the home indicator '
      'once', (tester) async {
    _view(tester, _phone);
    // The keyboard covers the home indicator: the inset stays in
    // viewPadding while padding drops to zero.
    tester.view.viewPadding = const FakeViewPadding(bottom: 34);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await _show(tester, ['Once']);
    final lg = tester.element(find.text('Once')).theme.space.lg;
    expect(
      tester.getRect(_fill('Once')).bottom,
      closeTo(_phone.height - 300 - lg, 0.5),
    );
  });

  testWidgets('keyboard and focus: the host shortcut moves focus into the '
      'newest notice that holds a focusable control, past a newer one whose '
      'only slot is inert', (tester) async {
    _view(tester, _phone);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        _button('go', (c) {
          c
            ..showToast(
              message: 'First',
              primaryButton: const StratumButton(
                label: 'Undo',
                onPressed: _noop,
              ),
            )
            ..showToast(
              message: 'Second',
              showCloseable: false,
              primaryButton: const StratumButton(label: 'Later'),
            );
        }),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Undo'))
          .flagsCollection
          .isFocused,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('keyboard and focus: with no open notice holding a focusable '
      'control the host shortcut is not handled and the key reaches an outer '
      'handler', (tester) async {
    _view(tester, _phone);
    final handle = tester.ensureSemantics();
    final field = FocusNode(debugLabel: 'field');
    addTearDown(field.dispose);
    var reached = 0;
    await tester.pumpWidget(
      Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.f8) {
            reached++;
          }
          return KeyEventResult.ignored;
        },
        child: _app(
          Column(
            children: [
              Focus(
                focusNode: field,
                child: const SizedBox.square(dimension: 1),
              ),
              _button(
                'quiet',
                (c) => c.showToast(
                  message: 'Quiet',
                  showCloseable: false,
                  primaryButton: const StratumButton(label: 'Later'),
                ),
              ),
              _button(
                'live',
                (c) => c.showToast(
                  message: 'Live',
                  primaryButton: const StratumButton(
                    label: 'Undo',
                    onPressed: _noop,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('quiet'));
    await tester.pumpAndSettle();
    field.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pump();
    expect(reached, 1);
    expect(FocusManager.instance.primaryFocus, field);
    // The host's action is disabled, not enabled and ignoring the key.
    final page = tester.element(find.text('quiet'));
    final hostShortcuts = tester.widget<Shortcuts>(
      find
          .descendant(
            of: find.byType(StratumToastHost),
            matching: find.byType(Shortcuts),
          )
          .first,
    );
    final intent = hostShortcuts.shortcuts.entries
        .firstWhere(
          (entry) =>
              entry.key is SingleActivator &&
              (entry.key as SingleActivator).trigger == LogicalKeyboardKey.f8,
        )
        .value;
    expect(
      Actions.find<Intent>(page, intent: intent).isEnabled(intent),
      isFalse,
    );

    // Once a notice holds a control the same key is the host's, and never
    // reaches the outer handler.
    await tester.tap(find.text('live'));
    await tester.pumpAndSettle();
    field.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.f8);
    await tester.pumpAndSettle();
    expect(reached, 1);
    expect(
      Actions.find<Intent>(page, intent: intent).isEnabled(intent),
      isTrue,
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Undo'))
          .flagsCollection
          .isFocused,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('keyboard and focus: Tab passes a notice with show closeable '
      'off and no active slot', (tester) async {
    _view(tester, _phone);
    final field = FocusNode(debugLabel: 'field');
    addTearDown(field.dispose);
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            Focus(focusNode: field, child: const SizedBox.square(dimension: 1)),
            _button('go', (c) {
              c
                ..showToast(
                  message: 'Live',
                  primaryButton: const StratumButton(
                    label: 'Undo',
                    onPressed: _noop,
                  ),
                )
                ..showToast(
                  message: 'Quiet',
                  showCloseable: false,
                  primaryButton: const StratumButton(label: 'Later'),
                );
            }),
          ],
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    field.requestFocus();
    await tester.pump();
    // The notices Tab entered: the one holding a control is reached, so a
    // Tab that skipped every notice fails here, and the quiet one never is.
    final entered = <String>{};
    for (var press = 0; press < 8; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final look = FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<StratumToastPlainLook>();
      if (look != null) entered.add(look.notice.message);
    }
    expect(entered, {'Live'});
  });

  testWidgets('a notice with show closeable off and no active slot closes '
      'after 4 seconds while a screen reader runs', (tester) async {
    _view(tester, _phone);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(accessibleNavigation: true),
          child: StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: StratumToastHost(child: child!),
          ),
        ),
        home: Scaffold(
          body: _button(
            'go',
            (c) => c.showToast(
              message: 'Quiet',
              showCloseable: false,
              primaryButton: const StratumButton(label: 'Later'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Quiet'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Quiet'), findsNothing);
  });

  group('an empty text asserts in debug builds', () {
    testWidgets('an empty closeButtonLabel asserts in debug builds', (
      tester,
    ) async {
      var label = 'Close';
      label = '';
      expect(
        () =>
            StratumToastHost(closeButtonLabel: label, child: const SizedBox()),
        throwsAssertionNaming('StratumToastHost.closeButtonLabel'),
      );
    });

    testWidgets('an empty focusShortcutHint asserts in debug builds', (
      tester,
    ) async {
      var hint = 'Press F8';
      hint = '';
      expect(
        () =>
            StratumToastHost(focusShortcutHint: hint, child: const SizedBox()),
        throwsAssertionNaming('StratumToastHost.focusShortcutHint'),
      );
    });

    testWidgets('an empty kindLabels name asserts in debug builds', (
      tester,
    ) async {
      var name = 'Success';
      name = '';
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: StratumToastHost(
              kindLabels: {FeedbackState.positive: name},
              child: child!,
            ),
          ),
          home: const Scaffold(body: SizedBox()),
        ),
      );
      expect(
        tester.takeException(),
        isAssertionNaming('StratumToastHost.kindLabels'),
      );
    });
  });
}
