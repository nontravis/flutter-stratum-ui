import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_drawer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart'
    show Scrim;
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';

// Target size: the page draws no target of its own; each slot's children carry
// their own targets.
// Pointer alternative: the page itself takes no gesture; the bottom slot's
// children carry theirs.

const _phone = Size(390, 844);
const _tablet = Size(834, 1112);
const _desktop = Size(1400, 900);
const _bigTablet = Size(834, 1194);

void _view(
  WidgetTester tester,
  Size size, {
  FakeViewPadding padding = FakeViewPadding.zero,
  double keyboard = 0,
}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = padding
    ..viewPadding = padding
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
}

/// A window with a [inset] home indicator the way a device reports it: the
/// view padding keeps the inset and the padding shrinks by the [keyboard].
void _deviceView(
  WidgetTester tester,
  Size size,
  double inset,
  double keyboard,
) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..viewPadding = FakeViewPadding(bottom: inset)
    ..padding = FakeViewPadding(bottom: math.max(0, inset - keyboard))
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
}

/// The slot box around the widget keyed [name].
Rect _boxRect(WidgetTester tester, String name) => tester.getRect(
  find
      .ancestor(
        of: find.byKey(Key(name)),
        matching: find.byType(ContainerLayout),
      )
      .first,
);

Widget _host(Widget page, {TextDirection direction = TextDirection.ltr}) =>
    StratumThemeApplication(
      themes: StratumThemeSet(light: fakeTheme),
      themeMode: ThemeMode.light,
      child: Directionality(
        textDirection: direction,
        child: FocusScope(autofocus: true, child: page),
      ),
    );

/// [page] under the theme and a page-areas registry.
Widget _registryHost(Widget page) => _host(PageAreasRegistry(child: page));

/// The areas the innermost page on stage published; null with none.
PageAreas? _pageAreas(WidgetTester tester) => PageAreasRegistry.controllerOf(
  tester.element(find.byType(PageLayout).first),
)?.current()?.value;

Rect _keyRect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(Key(key)));

/// A box [height] tall that shows [name], found by its key.
Widget _box(String name, double height) =>
    SizedBox(key: Key(name), height: height, child: Text(name));

/// Counts the States it has built, so a remount shows.
class _Probe extends StatefulWidget {
  const new();

  static int built = 0;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    _Probe.built++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

List<String> _semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  visit(owner.rootSemanticsNode!);
  return labels;
}

void main() {
  group('PageLayout bottom floats', () {
    testWidgets('bottom floats over the body, which runs down to the footer', (
      tester,
    ) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const SizedBox.expand(key: Key('body')),
            bottom: _box('bottom', 72),
            footer: _box('footer', 48),
          ),
        ),
      );
      expect(_keyRect(tester, 'footer').top, 796);
      expect(_keyRect(tester, 'body').bottom, 796);
      expect(_keyRect(tester, 'bottom').bottom, 796);
      expect(_keyRect(tester, 'bottom').top, 724);
      expect(_keyRect(tester, 'bottom').top, lessThan(796));
    });

    testWidgets('bottom sits directly above the footer', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const SizedBox.expand(key: Key('body')),
            bottom: _box('bottom', 72),
            footer: _box('footer', 48),
          ),
        ),
      );
      expect(_keyRect(tester, 'bottom').bottom, _keyRect(tester, 'footer').top);
    });

    testWidgets('bottom sits over the body room when body is null', (
      tester,
    ) async {
      _view(tester, _phone);
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      expect(_keyRect(tester, 'bottom'), const Rect.fromLTRB(0, 772, 390, 844));
    });

    testWidgets('turning bottom on keeps the body State and scroll offset', (
      tester,
    ) async {
      _view(tester, _phone);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      Widget page({Widget? bottom}) => _host(
        PageLayout(
          body: Column(
            children: [
              const Expanded(child: _Probe()),
              SizedBox(
                height: 200,
                child: ListView(
                  controller: scroll,
                  children: [for (var i = 0; i < 50; i++) Text('row $i')],
                ),
              ),
            ],
          ),
          bottom: bottom,
        ),
      );
      _Probe.built = 0;
      await tester.pumpWidget(page());
      scroll.jumpTo(100);
      await tester.pump();
      final before = tester.state(find.byType(_Probe));

      await tester.pumpWidget(page(bottom: _box('bottom', 72)));
      expect(tester.state(find.byType(_Probe)), same(before));
      expect(_Probe.built, 1);
      expect(scroll.offset, 100);

      await tester.pumpWidget(page());
      expect(tester.state(find.byType(_Probe)), same(before));
      expect(scroll.offset, 100);
    });

    testWidgets('a tap on the body above bottom reaches the body', (
      tester,
    ) async {
      _view(tester, _phone);
      var bodyTaps = 0;
      var bottomTaps = 0;
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => bodyTaps++,
              child: const SizedBox.expand(),
            ),
            bottom: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => bottomTaps++,
              child: _box('bottom', 72),
            ),
          ),
        ),
      );
      await tester.tapAt(const Offset(195, 300));
      expect((bodyTaps, bottomTaps), (1, 0));
      await tester.tapAt(const Offset(195, 800));
      expect((bodyTaps, bottomTaps), (1, 1));
    });

    testWidgets('the body still hands its children the bottom inset when '
        'bottom floats over it and no footer shows', (tester) async {
      _view(tester, _phone, padding: const FakeViewPadding(bottom: 34));
      double? inset;
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: Builder(
              builder: (context) {
                inset = MediaQuery.paddingOf(context).bottom;
                return const SizedBox.expand();
              },
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      expect(inset, 34);
    });

    testWidgets('the body room clips nothing, so a body shadow outside the '
        'column still paints', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: CustomPaint(
              key: const Key('body'),
              painter: _OutsidePainter(),
              child: const SizedBox.expand(),
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      final room = tester.widget<StackLayout>(
        find
            .ancestor(
              of: find.byKey(const Key('body')),
              matching: find.byType(StackLayout),
            )
            .first,
      );
      expect(room.clipBehavior, Clip.none);
      expect(
        find.byType(PageLayout),
        paints..something(
          (method, arguments) =>
              method == #drawRect &&
              arguments.first == const Rect.fromLTWH(-20, 100, 10, 10),
        ),
      );
    });
  });

  group('PageLayout bottom width and gap by window size', () {
    testWidgets('on a phone bottom spans the center column with no gap', (
      tester,
    ) async {
      _view(tester, _phone);
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      expect(_keyRect(tester, 'bottom'), const Rect.fromLTRB(0, 772, 390, 844));
    });

    testWidgets('on a tablet bottom is 480 px wide, centered, 16 px above '
        'the footer', (tester) async {
      _view(tester, _tablet);
      await tester.pumpWidget(
        _host(
          PageLayout(bottom: _box('bottom', 72), footer: _box('footer', 48)),
        ),
      );
      expect(
        _keyRect(tester, 'bottom'),
        const Rect.fromLTRB(177, 976, 657, 1048),
      );
      expect(_keyRect(tester, 'footer').top, 1064);
    });

    testWidgets('on a tablet bottom is 480 px wide, centered, 16 px above '
        'the keyboard', (tester) async {
      _view(tester, _tablet, keyboard: 300);
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      expect(
        _keyRect(tester, 'bottom'),
        const Rect.fromLTRB(177, 724, 657, 796),
      );
    });

    testWidgets('on a tablet bottom is 480 px wide, centered, 16 px above '
        'the page edge with no inset', (tester) async {
      _view(tester, _tablet);
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      expect(
        _keyRect(tester, 'bottom'),
        const Rect.fromLTRB(177, 1024, 657, 1096),
      );
    });

    testWidgets('a Developer maxWidth under 480 stands and one above it '
        'gives way', (tester) async {
      _view(tester, _tablet);
      Future<Rect> rectWith(double maxWidth) async {
        await tester.pumpWidget(
          _host(
            PageLayout(
              bottom: _box('bottom', 72),
              customStyle: PageLayoutStyle(
                bottom: WidgetStyle(maxWidth: maxWidth),
              ),
            ),
          ),
        );
        return _keyRect(tester, 'bottom');
      }

      expect((await rectWith(300)).width, 300);
      expect((await rectWith(700)).width, 480);
    });

    for (final direction in TextDirection.values) {
      testWidgets('on a desktop page with inline panes bottom centers over '
          'the center column under $direction', (tester) async {
        _view(tester, _desktop);
        await tester.pumpWidget(
          _host(
            PageLayout(
              controller: PageLayoutController(leftWidth: 200, rightWidth: 300),
              left: _box('left', 40),
              right: _box('right', 40),
              bottom: _box('bottom', 72),
            ),
            direction: direction,
          ),
        );
        final rtl = direction == TextDirection.rtl;
        final column = rtl
            ? const Rect.fromLTRB(300, 0, 1200, 900)
            : const Rect.fromLTRB(200, 0, 1100, 900);
        final box = _keyRect(tester, 'bottom');
        expect(box.width, 480);
        expect(box.center.dx, column.center.dx);
        expect(box.bottom, 884);
      });
    }

    testWidgets('on a tablet a center column under 480 px gives bottom its '
        'full width inside the side inset', (tester) async {
      _view(
        tester,
        const Size(700, 1000),
        padding: const FakeViewPadding(left: 24, right: 24),
      );
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: PageLayoutController(leftWidth: 250),
            left: _box('left', 40),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      final box = _keyRect(tester, 'bottom');
      expect((box.left, box.right), (250, 700 - 24));
    });
  });

  group('PageLayout bottom above the footer, keyboard, and page edge', () {
    testWidgets('bottom rides the keyboard when the page resizes for it', (
      tester,
    ) async {
      _view(tester, _phone, keyboard: 300);
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      expect(_keyRect(tester, 'bottom').bottom, 844 - 300);
    });

    testWidgets('bottom keeps its place when the page does not resize for the '
        'keyboard', (tester) async {
      Widget page() => _host(
        PageLayout(resizeToAvoidKeyboard: false, bottom: _box('bottom', 72)),
      );
      _view(tester, _phone);
      await tester.pumpWidget(page());
      final closed = _keyRect(tester, 'bottom');

      _view(tester, _phone, keyboard: 300);
      await tester.pumpWidget(page());
      expect(_keyRect(tester, 'bottom'), closed);
    });

    testWidgets('on a phone bottom at the page edge reaches the screen edge '
        'and pads its content by the inset', (tester) async {
      _deviceView(tester, _phone, 34, 0);
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      expect(_boxRect(tester, 'bottom').bottom, 844);
      expect(_keyRect(tester, 'bottom').bottom, 844 - 34);
    });

    testWidgets('on a tablet bottom at the page edge floats the inset plus '
        '16 px above the edge', (tester) async {
      _deviceView(tester, _bigTablet, 34, 0);
      double? bodyInset;
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: Builder(
              builder: (context) {
                bodyInset = MediaQuery.paddingOf(context).bottom;
                return const SizedBox.expand();
              },
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      expect(_boxRect(tester, 'bottom').bottom, 1194 - 34 - 16);
      expect(_boxRect(tester, 'bottom'), _keyRect(tester, 'bottom'));
      expect(bodyInset, 34);
    });

    testWidgets('on a tablet with safeArea bottom false bottom floats 16 px '
        'above the edge', (tester) async {
      _deviceView(tester, _bigTablet, 34, 0);
      await tester.pumpWidget(
        _host(
          PageLayout(
            safeArea: const PageSafeArea(bottom: false),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      expect(_keyRect(tester, 'bottom').bottom, 1194 - 16);
    });

    testWidgets('on a phone safeArea bottom false leaves bottom unpadded with '
        'its children reading the inset', (tester) async {
      _deviceView(tester, _phone, 34, 0);
      double? inset;
      await tester.pumpWidget(
        _host(
          PageLayout(
            safeArea: const PageSafeArea(bottom: false),
            bottom: Builder(
              builder: (context) {
                inset = MediaQuery.paddingOf(context).bottom;
                return _box('bottom', 72);
              },
            ),
          ),
        ),
      );
      expect(_keyRect(tester, 'bottom').bottom, 844);
      expect(inset, 34);
    });

    for (final (name, size) in [('phone', _phone), ('tablet', _bigTablet)]) {
      testWidgets('a 10 px keyboard moves bottom by at most 10 px and never '
          'toward the edge on a $name', (tester) async {
        Future<Rect> contentAt(double keyboard) async {
          _deviceView(tester, size, 34, keyboard);
          await tester.pumpWidget(
            _host(PageLayout(bottom: _box('bottom', 72))),
          );
          return _keyRect(tester, 'bottom');
        }

        final closed = await contentAt(0);
        final open = await contentAt(10);
        expect(open.bottom, lessThanOrEqualTo(closed.bottom));
        expect(closed.bottom - open.bottom, lessThanOrEqualTo(10));
      });
    }

    testWidgets('on a tablet with an inset bottom sits 16 px above the footer '
        'and adds no inset', (tester) async {
      _deviceView(tester, _bigTablet, 34, 0);
      await tester.pumpWidget(
        _host(
          PageLayout(bottom: _box('bottom', 72), footer: _box('footer', 48)),
        ),
      );
      expect(_keyRect(tester, 'footer').top, 1194 - 34 - 48);
      expect(
        _keyRect(tester, 'bottom').bottom,
        _keyRect(tester, 'footer').top - 16,
      );
    });

    testWidgets('on a tablet with an inset a keyboard taller than the inset '
        'leaves bottom 16 px above the keyboard', (tester) async {
      _deviceView(tester, _bigTablet, 34, 300);
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      expect(_keyRect(tester, 'bottom').bottom, 1194 - 300 - 16);
    });

    testWidgets('bottom shown while the keyboard is open rides the keyboard '
        'once it rests', (tester) async {
      _deviceView(tester, _phone, 34, 300);
      await tester.pumpWidget(_host(const PageLayout()));
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'bottom').bottom, 844 - 300);
    });
  });

  group('PageLayout bottom shows and hides', () {
    final normal = fakeTheme.animation.normal.duration!;
    const rest = Rect.fromLTRB(0, 772, 390, 844);

    double opacityOf(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byKey(const Key('bottom')),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    Rect layoutRect(WidgetTester tester) => tester.getRect(
      find
          .ancestor(
            of: find.byKey(const Key('bottom')),
            matching: find.byType(PageAreasReporter),
          )
          .first,
    );

    testWidgets('bottom slides up and fades in over the normal motion level', (
      tester,
    ) async {
      _view(tester, _phone);
      await tester.pumpWidget(_host(const PageLayout()));
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      await tester.pump();
      await tester.pump(normal ~/ 2);
      expect(_keyRect(tester, 'bottom').top, greaterThan(rest.top));
      expect(opacityOf(tester), inExclusiveRange(0, 1));

      await tester.pump(normal);
      expect(_keyRect(tester, 'bottom'), rest);
      expect(opacityOf(tester), 1);
    });

    testWidgets(
      'bottom slides down and fades out when set to null, then leaves the tree',
      (tester) async {
        _view(tester, _phone);
        await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
        await tester.pumpWidget(_host(const PageLayout()));
        await tester.pump();
        await tester.pump(normal ~/ 2);
        expect(find.byKey(const Key('bottom')), findsOneWidget);
        expect(_keyRect(tester, 'bottom').top, greaterThan(rest.top));
        expect(opacityOf(tester), inExclusiveRange(0, 1));

        await tester.pump(normal);
        expect(find.byKey(const Key('bottom')), findsNothing);
      },
    );

    /// Each way motion is reduced: it returns how a page is wrapped.
    final reducers = <String, Widget Function(Widget) Function(WidgetTester)>{
      'the app turns animations off': (tester) =>
          (page) => MediaQuery(
            data: MediaQueryData.fromView(tester.view)
                .copyWith(disableAnimations: true),
            child: page,
          ),
      'the platform asks for reduced motion': (tester) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        return (page) => page;
      },
    };

    for (final MapEntry(key: how, value: reducer) in reducers.entries) {
      for (final show in [true, false]) {
        testWidgets('reduced motion: when $how, bottom fades '
            '${show ? 'in' : 'out'} with no movement', (tester) async {
          _view(tester, _phone);
          final reduce = reducer(tester);
          Widget page({Widget? bottom}) =>
              _host(reduce(PageLayout(bottom: bottom)));
          final box = _box('bottom', 72);
          await tester.pumpWidget(page(bottom: show ? null : box));
          await tester.pumpWidget(page(bottom: show ? box : null));
          await tester.pump();
          expect(_keyRect(tester, 'bottom'), rest);

          await tester.pump(normal ~/ 4);
          expect(_keyRect(tester, 'bottom'), rest);
          expect(opacityOf(tester), inExclusiveRange(0, 1));
        });
      }
    }

    testWidgets('the bottom top is written once the show motion ends and '
        'cleared once the hide motion ends', (tester) async {
      _view(tester, _phone);
      Widget page({Widget? bottom}) =>
          _registryHost(PageLayout(bottom: bottom));
      await tester.pumpWidget(page());
      await tester.pumpWidget(page(bottom: _box('bottom', 72)));
      await tester.pump();
      await tester.pump(normal ~/ 2);
      expect(_pageAreas(tester)?.bottomTop, isNull);

      await tester.pump(normal);
      await tester.pump();
      expect(_pageAreas(tester)?.bottomTop, rest.top);

      await tester.pumpWidget(page());
      await tester.pump();
      await tester.pump(normal ~/ 2);
      expect(_pageAreas(tester)?.bottomTop, rest.top);

      await tester.pump(normal);
      await tester.pump();
      expect(_pageAreas(tester)?.bottomTop, isNull);
    });

    testWidgets('a bottom present at first build rests at once, '
        'fully shown', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      expect(_keyRect(tester, 'bottom'), rest);
      expect(opacityOf(tester), 1);

      await tester.pump();
      expect(_keyRect(tester, 'bottom'), rest);
      expect(opacityOf(tester), 1);
    });

    testWidgets('bottom set to null leaves no Tab stop or semantics node '
        'while it fades', (tester) async {
      _view(tester, _phone);
      final handle = tester.ensureSemantics();
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _host(
          PageLayout(
            bottom: Focus(focusNode: node, child: _box('bottom', 72)),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);
      expect(_semanticsLabels(tester), contains('bottom'));

      await tester.pumpWidget(_host(const PageLayout()));
      await tester.pump();
      await tester.pump(normal ~/ 2);
      expect(find.byKey(const Key('bottom')), findsOneWidget);
      expect(node.hasFocus, isFalse);
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isFalse);
      expect(_semanticsLabels(tester), isNot(contains('bottom')));
      handle.dispose();
    });

    testWidgets('bottom set to null takes no tap while it fades', (
      tester,
    ) async {
      _view(tester, _phone);
      var taps = 0;
      await tester.pumpWidget(
        _host(
          PageLayout(
            bottom: GestureDetector(
              onTap: () => taps++,
              child: _box('bottom', 72),
            ),
          ),
        ),
      );
      await tester.pumpWidget(_host(const PageLayout()));
      await tester.pump();
      await tester.pump(normal ~/ 4);
      await tester.tapAt(const Offset(195, 800));
      expect(taps, 0);
      await tester.pumpAndSettle();
    });

    testWidgets('bottom shown while the keyboard is open keeps its layout '
        'rect above the keyboard on every motion frame', (tester) async {
      _deviceView(tester, _phone, 34, 300);
      await tester.pumpWidget(_host(const PageLayout()));
      await tester.pumpWidget(_host(PageLayout(bottom: _box('bottom', 72))));
      await tester.pump();
      for (
        var elapsed = 0;
        elapsed <= 2 * normal.inMilliseconds;
        elapsed += 8
      ) {
        expect(layoutRect(tester).bottom, 844 - 300, reason: 'at $elapsed ms');
        await tester.pump(const Duration(milliseconds: 8));
      }
    });
  });

  group('PageLayout bottom end room in the body', () {
    final normal = fakeTheme.animation.normal.duration!;

    /// A body that records the bottom padding it reads in [read].
    Widget probe(List<double> read) => Builder(
      builder: (context) {
        read.add(MediaQuery.paddingOf(context).bottom);
        return const SizedBox.expand();
      },
    );

    const rows = 40;
    const padded = WidgetStyle(padding: EdgeInsets.all(16));

    /// Body row [index], 50 tall, a focus stop.
    Widget row(int index) => Focus(
      child: SizedBox(
        key: Key('item-$index'),
        height: 50,
        child: Text('$index'),
      ),
    );

    final bodies = <String, Widget Function()>{
      'an unpadded ListViewLayout': () => ListViewLayout.builder(
        itemCount: rows,
        itemBuilder: (context, index) => row(index),
      ),
      'a padded ListViewLayout': () => ListViewLayout.builder(
        itemCount: rows,
        itemBuilder: (context, index) => row(index),
        style: padded,
      ),
      'a padded GridViewLayout': () => GridViewLayout.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1,
          mainAxisExtent: 50,
        ),
        itemCount: rows,
        itemBuilder: (context, index) => row(index),
        style: padded,
      ),
      'a CustomScrollViewLayout': () => CustomScrollViewLayout(
        children: [for (var i = 0; i < rows; i++) row(i)],
      ),
      // The list drags its items in an overlay and reads the widget labels.
      'a padded ReorderableListViewLayout': () => Localizations(
        locale: const Locale('en'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (_) => ReorderableListViewLayout.builder(
                itemCount: rows,
                onReorderItem: (from, to) {},
                itemBuilder: (context, index) =>
                    KeyedSubtree(key: ValueKey(index), child: row(index)),
                style: padded,
              ),
            ),
          ],
        ),
      ),
      'a scrolling ColumnLayout': () => ColumnLayout(
        scroll: const Scroll(),
        style: padded,
        children: [for (var i = 0; i < rows; i++) row(i)],
      ),
    };

    for (final MapEntry(key: kind, value: body) in bodies.entries) {
      testWidgets("the body's last item ends above bottom at the scroll end, "
          'and a focus on it while bottom covers it shows it whole, in '
          '$kind', (tester) async {
        _deviceView(tester, _phone, 34, 0);
        await tester.pumpWidget(
          _host(PageLayout(body: body(), bottom: _box('bottom', 72))),
        );
        await tester.pumpAndSettle();
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        const last = 'item-${rows - 1}';
        final barTop = _boxRect(tester, 'bottom').top;
        expect(_keyRect(tester, last).bottom, lessThanOrEqualTo(barTop));

        position.jumpTo(position.maxScrollExtent - 100);
        await tester.pumpAndSettle();
        expect(_keyRect(tester, last).bottom, greaterThan(barTop));
        Focus.of(tester.element(find.byKey(const Key(last)))).requestFocus();
        await tester.pumpAndSettle();
        expect(_keyRect(tester, last).bottom, lessThanOrEqualTo(barTop));
      });
    }

    testWidgets("the body end room follows bottom's height and goes with it", (
      tester,
    ) async {
      _view(tester, _phone);
      final read = <double>[];
      Widget page(double? height) => _host(
        PageLayout(
          body: probe(read),
          bottom: height == null ? null : _box('bottom', height),
        ),
      );
      await tester.pumpWidget(page(72));
      await tester.pumpAndSettle();
      expect(read.last, 72);

      await tester.pumpWidget(page(120));
      await tester.pumpAndSettle();
      expect(read.last, 120);

      await tester.pumpWidget(page(null));
      await tester.pump();
      await tester.pump(normal * 2);
      await tester.pumpAndSettle();
      expect(read.last, 0);
    });

    testWidgets('on a phone the end room counts the home indicator once', (
      tester,
    ) async {
      _deviceView(tester, _phone, 34, 0);
      final read = <double>[];
      await tester.pumpWidget(
        _host(PageLayout(body: probe(read), bottom: _box('bottom', 72))),
      );
      await tester.pumpAndSettle();
      expect(_boxRect(tester, 'bottom').height, 72 + 34);
      expect(read.last, 72 + 34);
    });

    testWidgets('on a tablet the end room is the box height plus 16 px plus '
        'the inset', (tester) async {
      _deviceView(tester, _bigTablet, 34, 0);
      final read = <double>[];
      await tester.pumpWidget(
        _host(PageLayout(body: probe(read), bottom: _box('bottom', 72))),
      );
      await tester.pumpAndSettle();
      expect(read.last, 72 + 16 + 34);
    });

    testWidgets('the end room arrives when the show ends', (tester) async {
      _deviceView(tester, _phone, 34, 0);
      final read = <double>[];
      Widget page({Widget? bottom}) =>
          _host(PageLayout(body: probe(read), bottom: bottom));
      await tester.pumpWidget(page());
      await tester.pumpWidget(page(bottom: _box('bottom', 72)));
      await tester.pump();
      await tester.pump(normal ~/ 2);
      expect(read.last, 34);

      await tester.pumpAndSettle();
      expect(read.last, 72 + 34);
    });

    testWidgets('a zero-duration normal motion shows and hides bottom at '
        'once, setting and clearing the end room and the bottom top', (
      tester,
    ) async {
      _view(tester, _phone);
      final read = <double>[];
      Widget page({Widget? bottom}) => StratumThemeApplication(
        themes: StratumThemeSet(light: motionTheme(normal: Duration.zero)),
        themeMode: ThemeMode.light,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: PageAreasRegistry(
            child: PageLayout(body: probe(read), bottom: bottom),
          ),
        ),
      );
      await tester.pumpWidget(page());
      await tester.pumpWidget(page(bottom: _box('bottom', 72)));
      await tester.pump();
      expect(read.last, 72);
      expect(_pageAreas(tester)?.bottomTop, 844 - 72);

      await tester.pumpWidget(page());
      await tester.pump();
      expect(find.byKey(const Key('bottom')), findsNothing);
      expect(read.last, 0);
      expect(_pageAreas(tester)?.bottomTop, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a window grown from phone to tablet while bottom shows '
        'caps the box at 480 px, 16 px above the inset, and grows the end '
        'room to match', (tester) async {
      _deviceView(tester, _phone, 34, 0);
      final read = <double>[];
      await tester.pumpWidget(
        _host(PageLayout(body: probe(read), bottom: _box('bottom', 72))),
      );
      await tester.pumpAndSettle();
      expect(read.last, 72 + 34);

      _deviceView(tester, _bigTablet, 34, 0);
      await tester.pumpAndSettle();
      final box = _boxRect(tester, 'bottom');
      expect(box.width, 480);
      expect(box.bottom, _bigTablet.height - 34 - 16);
      expect(read.last, 72 + 16 + 34);
    });

    testWidgets('a page built with bottom gives the body its end room after '
        'the first frame', (tester) async {
      _view(tester, _phone);
      final read = <double>[];
      await tester.pumpWidget(
        _host(PageLayout(body: probe(read), bottom: _box('bottom', 72))),
      );
      await tester.pump();
      expect(read.last, 72);
    });

    testWidgets('text scale: a bottom taller than half the body still lets '
        'the last item end above it', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: MediaQueryData.fromView(tester.view)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: PageLayout(
              body: ListViewLayout.builder(
                itemCount: 40,
                itemBuilder: (context, index) =>
                    Text('item', key: Key('item-$index')),
              ),
              bottom: Column(
                key: const Key('bottom'),
                mainAxisSize: MainAxisSize.min,
                children: [for (var i = 0; i < 12; i++) const Text('line')],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'bottom').height, greaterThan(844 / 2));
      await tester.dragFrom(const Offset(195, 40), const Offset(0, -9000));
      await tester.pumpAndSettle();
      expect(
        _keyRect(tester, 'item-39').bottom,
        lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
      );
    });

    for (final (name, size, gap) in [
      ('phone', _phone, 0.0),
      ('tablet', _bigTablet, 16.0),
    ]) {
      for (final safe in [true, false]) {
        final inner = <String, ({PageLayout Function() page, double gap})>{
          'footer': (
            page: () => PageLayout(
              safeArea: PageSafeArea(bottom: safe),
              body: const SizedBox.expand(),
              footer: _box('inner', 48),
            ),
            gap: 0,
          ),
          'footer in a SafeArea': (
            page: () => PageLayout(
              safeArea: PageSafeArea(bottom: safe),
              body: const SizedBox.expand(),
              footer: SafeArea(child: _box('inner', 48)),
            ),
            gap: 0,
          ),
          'bottom': (
            page: () => PageLayout(
              safeArea: PageSafeArea(bottom: safe),
              body: const SizedBox.expand(),
              bottom: _box('inner', 30),
            ),
            gap: gap,
          ),
        };
        for (final MapEntry(key: what, value: variant) in inner.entries) {
          testWidgets('a page nested in the body sits its $what on the outer '
              "bottom's top on a $name with safeArea bottom $safe", (
            tester,
          ) async {
            _deviceView(tester, size, 34, 0);
            await tester.pumpWidget(
              _host(
                PageLayout(body: variant.page(), bottom: _box('bottom', 72)),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              _keyRect(tester, 'inner').bottom,
              _boxRect(tester, 'bottom').top - variant.gap,
            );
          });
        }
      }
    }

    testWidgets('a nested page under a SafeArea reads the room the SafeArea '
        "left, so its footer sits on the outer bottom's top", (tester) async {
      _deviceView(tester, _phone, 34, 0);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: SafeArea(
              child: PageLayout(
                body: const SizedBox.expand(),
                footer: _box('inner', 48),
              ),
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'inner').bottom, _boxRect(tester, 'bottom').top);
    });

    testWidgets('on a tablet adding an empty footer, which leaves the box in '
        'place, drops the end room to the box height plus 16 px', (
      tester,
    ) async {
      _deviceView(tester, _bigTablet, 34, 0);
      final read = <double>[];
      Widget page({Widget? footer}) => _host(
        PageLayout(
          body: probe(read),
          bottom: _box('bottom', 72),
          footer: footer,
        ),
      );
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();
      expect(read.last, 72 + 16 + 34);

      await tester.pumpWidget(page(footer: const SizedBox.shrink()));
      await tester.pumpAndSettle();
      expect(read.last, 72 + 16);
    });
  });

  group('PageLayout snack above the floating bottom', () {
    const snack = SizedBox(key: Key('snack'), width: 100, height: 48);

    testWidgets('snack sits directly above the floating bottom', (
      tester,
    ) async {
      _view(tester, _phone);
      await tester.pumpWidget(_host(const PageLayout(body: Text('b'))));
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const Text('b'),
            bottom: _box('bottom', 72),
            snack: snack,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'snack').bottom, _boxRect(tester, 'bottom').top);
      expect(_keyRect(tester, 'snack').center.dx, 195);
    });

    testWidgets('snack sits directly above the floating bottom on a tablet '
        'above the 480 px box', (tester) async {
      _view(tester, _tablet);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const Text('b'),
            bottom: _box('bottom', 72),
            snack: snack,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_boxRect(tester, 'bottom').width, 480);
      expect(_keyRect(tester, 'snack').bottom, _boxRect(tester, 'bottom').top);
    });

    testWidgets('snack sits directly above the floating bottom on a page '
        'offset from the screen origin', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          ContainerLayout(
            style: const WidgetStyle(
              padding: EdgeInsetsDirectional.only(top: 40, bottom: 60),
            ),
            child: PageLayout(
              body: const Text('b'),
              bottom: _box('bottom', 72),
              snack: snack,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'bottom').bottom, 844 - 60);
      expect(_keyRect(tester, 'snack').bottom, _boxRect(tester, 'bottom').top);
    });

    testWidgets('snack sits directly above the floating bottom on a page '
        "nested in another page's body", (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: _box('header', 56),
            body: PageLayout(
              body: const Text('b'),
              bottom: _box('inner', 40),
              snack: snack,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'inner').bottom, 844);
      expect(_keyRect(tester, 'snack').bottom, _boxRect(tester, 'inner').top);
    });

    testWidgets('snack sits directly above the floating bottom on a page '
        'built with bottom', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const Text('b'),
            bottom: _box('bottom', 72),
            snack: snack,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'snack').bottom, _boxRect(tester, 'bottom').top);
    });

    testWidgets('snack stays directly above the floating bottom on every '
        'frame of the keyboard opening', (tester) async {
      _deviceView(tester, _phone, 34, 0);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const Text('b'),
            bottom: _box('bottom', 72),
            snack: snack,
          ),
        ),
      );
      await tester.pumpAndSettle();
      const frames = 16;
      for (var frame = 1; frame <= frames; frame++) {
        final keyboard = 300 * math.sin(frame / frames * math.pi / 2);
        _deviceView(tester, _phone, 34, keyboard);
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          _keyRect(tester, 'snack').bottom,
          moreOrLessEquals(_boxRect(tester, 'bottom').top),
          reason: 'keyboard at $keyboard',
        );
      }
    });

    testWidgets('a snack wider than the room beside the box stays inside the '
        'page above a box off the page center', (tester) async {
      _view(tester, _desktop);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: PageLayoutController(leftWidth: 400),
            left: _box('left', 40),
            bottom: _box('bottom', 72),
            snack: const SizedBox(key: Key('snack'), width: 1200, height: 48),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final place = _keyRect(tester, 'snack');
      expect(_keyRect(tester, 'bottom').center.dx, 900);
      expect(place.bottom, _boxRect(tester, 'bottom').top);
      expect(place.left, greaterThanOrEqualTo(0));
      expect(place.right, lessThanOrEqualTo(_desktop.width));
    });

    testWidgets('a tap on the snack above the floating bottom reaches it', (
      tester,
    ) async {
      _view(tester, _tablet);
      var taps = 0;
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: const Text('b'),
            bottom: _box('bottom', 72),
            snack: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: snack,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final place = _keyRect(tester, 'snack');
      expect(place.bottom, _boxRect(tester, 'bottom').top);

      await tester.tapAt(place.center);
      expect(taps, 1);
    });

    testWidgets('snack returns to its own place once bottom hides', (
      tester,
    ) async {
      _view(tester, _phone, padding: const FakeViewPadding(bottom: 34));
      Widget page({Widget? bottom}) => _host(
        PageLayout(body: const Text('b'), bottom: bottom, snack: snack),
      );
      await tester.pumpWidget(page(bottom: _box('bottom', 72)));
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'snack').bottom, 844 - 34 - 72);

      await tester.pumpWidget(page());
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'snack').bottom, 844 - 34);
    });
  });

  group('PageLayout bottom keeps a focused body item clear', () {
    // A 50 px row 15 spans 750-800 in the phone, under bottom's top at 772.
    final nodes = <FocusNode>[];

    Widget rows() => ListViewLayout.builder(
      itemCount: 30,
      itemBuilder: (context, index) => Focus(
        focusNode: nodes[index],
        child: Semantics(
          container: true,
          excludeSemantics: true,
          label: 'row $index',
          child: SizedBox(
            key: Key('row-$index'),
            height: 50,
            child: Text('row $index'),
          ),
        ),
      ),
    );

    Future<void> pumpPage(WidgetTester tester) async {
      nodes
        ..clear()
        ..addAll(List.generate(30, (_) => FocusNode()));
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(PageLayout(body: rows(), bottom: _box('bottom', 72))),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'keyboard and focus: Tab to a body item under bottom shows it whole '
      'above bottom',
      (tester) async {
        await pumpPage(tester);
        nodes[14].requestFocus();
        await tester.pumpAndSettle();
        expect(
          _keyRect(tester, 'row-15').bottom,
          greaterThan(_keyRect(tester, 'bottom').top),
        );

        // What the Tab key's shortcut runs.
        expect(nodes[14].nextFocus(), isTrue);
        await tester.pumpAndSettle();

        expect(
          _keyRect(tester, 'row-15').bottom,
          lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
        );
      },
    );

    testWidgets(
      'screen reader: showOnScreen on a body item under bottom shows it whole '
      'above bottom',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpPage(tester);
        expect(
          _keyRect(tester, 'row-15').bottom,
          greaterThan(_keyRect(tester, 'bottom').top),
        );

        tester.semantics.performAction(
          find.semantics.byLabel('row 15'),
          SemanticsAction.showOnScreen,
          checkForAction: false,
        );
        await tester.pumpAndSettle();

        expect(
          _keyRect(tester, 'row-15').bottom,
          lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
        );
        semantics.dispose();
      },
    );

    testWidgets('keyboard and focus: Tab to a body item under bottom while '
        'bottom hides scrolls nothing', (tester) async {
      nodes
        ..clear()
        ..addAll(List.generate(30, (_) => FocusNode()));
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      _view(tester, _phone);
      Widget page({Widget? bottom}) =>
          _host(PageLayout(body: rows(), bottom: bottom));
      await tester.pumpWidget(page(bottom: _box('bottom', 72)));
      await tester.pumpAndSettle();
      nodes[14].requestFocus();
      await tester.pumpAndSettle();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      final before = position.pixels;

      await tester.pumpWidget(page());
      await tester.pump();
      await tester.pump(fakeTheme.animation.normal.duration! ~/ 4);
      expect(find.byKey(const Key('bottom')), findsOneWidget);
      expect(nodes[14].nextFocus(), isTrue);
      // A frame inside the hide motion, where a queued lift would run.
      await tester.pump();
      await tester.pumpAndSettle();

      expect(nodes[15].hasPrimaryFocus, isTrue);
      expect(position.pixels, before);
    });

    testWidgets('keyboard and focus: under a scaled ancestor, Tab to a body '
        'item under bottom shows it whole above bottom', (tester) async {
      nodes
        ..clear()
        ..addAll(List.generate(30, (_) => FocusNode()));
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          Transform.scale(
            scale: 0.5,
            child: PageLayout(body: rows(), bottom: _box('bottom', 72)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      nodes[14].requestFocus();
      await tester.pumpAndSettle();
      expect(
        _keyRect(tester, 'row-15').bottom,
        greaterThan(_keyRect(tester, 'bottom').top),
      );

      expect(nodes[14].nextFocus(), isTrue);
      await tester.pumpAndSettle();

      expect(
        _keyRect(tester, 'row-15').bottom,
        lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
      );
    });

    testWidgets('keyboard and focus: a focus on an item under bottom in a '
        'reversed body list scrolls it up, whole above bottom', (tester) async {
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: ListViewLayout.builder(
              reverse: true,
              itemCount: 30,
              itemBuilder: (context, index) => Focus(
                child: SizedBox(
                  key: Key('row-$index'),
                  height: 50,
                  child: Text('row $index'),
                ),
              ),
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      await tester.pumpAndSettle();
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(30);
      await tester.pumpAndSettle();
      final barTop = _boxRect(tester, 'bottom').top;
      expect(_keyRect(tester, 'row-0').bottom, greaterThan(barTop));

      Focus.of(tester.element(find.byKey(const Key('row-0')))).requestFocus();
      await tester.pumpAndSettle();

      expect(_keyRect(tester, 'row-0').bottom, lessThanOrEqualTo(barTop));
    });

    testWidgets('keyboard and focus: the caret of a text field below the fold '
        'ends above bottom', (tester) async {
      final field = FocusNode();
      final controller = TextEditingController();
      addTearDown(field.dispose);
      addTearDown(controller.dispose);
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: ColumnLayout(
              scroll: const Scroll(),
              children: [
                for (var index = 0; index < 30; index++)
                  SizedBox(
                    key: Key('row-$index'),
                    height: 50,
                    child: index == 18
                        ? EditableText(
                            controller: controller,
                            focusNode: field,
                            style: const TextStyle(fontSize: 16),
                            cursorColor: const Color(0xFF000000),
                            backgroundCursorColor: const Color(0xFF000000),
                          )
                        : Text('row $index'),
                  ),
              ],
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_keyRect(tester, 'row-18').top, greaterThan(844));

      field.requestFocus();
      await tester.pumpAndSettle();

      final editable = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      final caret = editable.getLocalRectForCaret(
        const TextPosition(offset: 0),
      );
      expect(
        editable.localToGlobal(caret.bottomLeft).dy,
        lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
      );
    });

    testWidgets(
      'screen reader: showOnScreen on a row of a scrolling column body shows '
      'it whole above bottom',
      (tester) async {
        final semantics = tester.ensureSemantics();
        _view(tester, _phone);
        await tester.pumpWidget(
          _host(
            PageLayout(
              body: ColumnLayout(
                scroll: const Scroll(),
                children: [
                  for (var index = 0; index < 30; index++)
                    Semantics(
                      container: true,
                      excludeSemantics: true,
                      label: 'row $index',
                      child: SizedBox(
                        key: Key('row-$index'),
                        height: 50,
                        child: Text('row $index'),
                      ),
                    ),
                ],
              ),
              bottom: _box('bottom', 72),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _keyRect(tester, 'row-15').bottom,
          greaterThan(_keyRect(tester, 'bottom').top),
        );

        tester.semantics.performAction(
          find.semantics.byLabel('row 15'),
          SemanticsAction.showOnScreen,
          checkForAction: false,
        );
        await tester.pumpAndSettle();

        expect(
          _keyRect(tester, 'row-15').bottom,
          lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
        );
        semantics.dispose();
      },
    );

    /// A page whose scrolling body holds a text field in row 18, below the
    /// fold, that counts each scroll no finger started in [starts].
    Widget fieldPage(
      FocusNode field,
      TextEditingController controller,
      List<int> starts,
    ) => _host(
      NotificationListener<ScrollStartNotification>(
        onNotification: (note) {
          if (note.dragDetails == null) starts.add(1);
          return false;
        },
        child: PageLayout(
          body: ColumnLayout(
            scroll: const Scroll(),
            children: [
              for (var index = 0; index < 30; index++)
                SizedBox(
                  key: Key('row-$index'),
                  height: 50,
                  child: index == 18
                      ? EditableText(
                          controller: controller,
                          focusNode: field,
                          style: const TextStyle(fontSize: 16),
                          cursorColor: const Color(0xFF000000),
                          backgroundCursorColor: const Color(0xFF000000),
                        )
                      : Text('row $index'),
                ),
            ],
          ),
          bottom: _box('bottom', 72),
        ),
      ),
    );

    testWidgets('keyboard and focus: a drag during the reveal of a text field '
        'is not scrolled against', (tester) async {
      final field = FocusNode();
      final controller = TextEditingController();
      final starts = <int>[];
      addTearDown(field.dispose);
      addTearDown(controller.dispose);
      _view(tester, _phone);
      await tester.pumpWidget(fieldPage(field, controller, starts));
      await tester.pumpAndSettle();

      field.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      final drag = await tester.startGesture(const Offset(200, 300));
      await drag.moveBy(const Offset(0, -20));
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();

      expect(starts, hasLength(1));
    });

    testWidgets('keyboard and focus: focus leaving an item before the lift '
        'runs drops the lift', (tester) async {
      await pumpPage(tester);

      nodes[15].requestFocus();
      await tester.idle();
      nodes[15].unfocus();
      await tester.pumpAndSettle();

      expect(
        _keyRect(tester, 'row-15').bottom,
        greaterThan(_keyRect(tester, 'bottom').top),
      );
    });

    testWidgets('keyboard and focus: a drag that ends before the lift runs '
        'leaves the item where the finger put it', (tester) async {
      await pumpPage(tester);

      nodes[16].requestFocus();
      await tester.idle();
      final drag = await tester.startGesture(const Offset(200, 300));
      await drag.moveBy(const Offset(0, -40));
      await drag.up();
      await tester.pumpAndSettle();

      expect(
        _keyRect(tester, 'row-16').bottom,
        greaterThan(_keyRect(tester, 'bottom').top),
      );
    });

    testWidgets('screen reader: a reveal asked in the frame a focus left '
        'still lifts its row', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPage(tester);

      nodes[15].requestFocus();
      await tester.idle();
      nodes[15].unfocus();
      await tester.idle();
      tester.semantics.performAction(
        find.semantics.byLabel('row 16'),
        SemanticsAction.showOnScreen,
        checkForAction: false,
      );
      await tester.pumpAndSettle();

      expect(
        _keyRect(tester, 'row-16').bottom,
        lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
      );
      semantics.dispose();
    });

    testWidgets('keyboard and focus: a header field of a page nested in a '
        'scrolling body ends above the outer bottom', (tester) async {
      final header = FocusNode();
      addTearDown(header.dispose);
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: ColumnLayout(
              scroll: const Scroll(),
              children: [
                const SizedBox(height: 740),
                SizedBox(
                  height: 400,
                  child: PageLayout(
                    header: Focus(focusNode: header, child: _box('header', 50)),
                    body: const Text('inner body'),
                    bottom: _box('inner', 72),
                  ),
                ),
              ],
            ),
            bottom: _box('outer', 72),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _keyRect(tester, 'header').bottom,
        greaterThan(_keyRect(tester, 'outer').top),
      );

      header.requestFocus();
      await tester.pumpAndSettle();

      expect(
        _keyRect(tester, 'header').bottom,
        lessThanOrEqualTo(_keyRect(tester, 'outer').top),
      );
    });

    testWidgets('keyboard and focus: a chip in a horizontal list under bottom '
        'scrolls the vertical body', (tester) async {
      final chip = FocusNode();
      addTearDown(chip.dispose);
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: ListViewLayout.builder(
              itemCount: 30,
              itemBuilder: (context, index) => SizedBox(
                key: Key('row-$index'),
                height: 50,
                child: index != 15
                    ? Text('row $index')
                    : ListViewLayout.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 5,
                        itemBuilder: (context, item) => Focus(
                          focusNode: item == 0 ? chip : null,
                          child: SizedBox(
                            key: Key('chip-$item'),
                            width: 80,
                            child: Text('chip $item'),
                          ),
                        ),
                      ),
              ),
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _keyRect(tester, 'chip-0').bottom,
        greaterThan(_keyRect(tester, 'bottom').top),
      );

      chip.requestFocus();
      await tester.pumpAndSettle();

      expect(
        _keyRect(tester, 'chip-0').bottom,
        lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
      );
    });

    testWidgets('keyboard and focus: a zero fast duration still shows the item '
        'above bottom', (tester) async {
      _view(tester, _phone);
      nodes
        ..clear()
        ..addAll(List.generate(30, (_) => FocusNode()));
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(light: motionTheme(fast: Duration.zero)),
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: FocusScope(
              autofocus: true,
              child: PageLayout(body: rows(), bottom: _box('bottom', 72)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      nodes[15].requestFocus();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        _keyRect(tester, 'row-15').bottom,
        lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
      );
    });

    testWidgets('keyboard and focus: under reduced motion the body jumps with '
        'no animation frames', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpPage(tester);

      nodes[15].requestFocus();
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(
        _keyRect(tester, 'row-15').bottom,
        lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
      );
    });

    testWidgets('keyboard and focus: a nested page with its own bottom lifts '
        'an item above its bar in one scroll', (tester) async {
      var starts = 0;
      nodes
        ..clear()
        ..addAll(List.generate(30, (_) => FocusNode()));
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          NotificationListener<ScrollStartNotification>(
            onNotification: (_) {
              starts++;
              return false;
            },
            child: PageLayout(
              body: PageLayout(body: rows(), bottom: _box('inner', 72)),
              bottom: _box('outer', 72),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _keyRect(tester, 'row-16').bottom,
        greaterThan(_keyRect(tester, 'inner').top),
      );
      expect(_keyRect(tester, 'inner').bottom, _keyRect(tester, 'outer').top);

      nodes[16].requestFocus();
      await tester.pumpAndSettle();

      expect(_keyRect(tester, 'row-16').bottom, _keyRect(tester, 'inner').top);
      expect(starts, 1);
    });

    testWidgets('keyboard and focus: an item beside a narrow bottom is left '
        'where it is', (tester) async {
      final side = FocusNode();
      addTearDown(side.dispose);
      _view(tester, _tablet);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: ListViewLayout.builder(
              itemCount: 30,
              itemBuilder: (context, index) => SizedBox(
                height: 50,
                child: index != 20
                    ? Text('row $index')
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Focus(
                          focusNode: side,
                          child: const SizedBox(
                            key: Key('side'),
                            width: 100,
                            height: 50,
                            child: Text('side'),
                          ),
                        ),
                      ),
              ),
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final before = _keyRect(tester, 'side');
      final bar = _keyRect(tester, 'bottom');
      expect(before.bottom, greaterThan(bar.top));
      expect(before.right, lessThan(bar.left));

      side.requestFocus();
      await tester.pumpAndSettle();

      expect(_keyRect(tester, 'side'), before);
    });

    testWidgets('screen reader: a reveal asked in the frame another row took '
        'focus lifts both rows above bottom', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPage(tester);

      nodes[15].requestFocus();
      await tester.idle();
      tester.semantics.performAction(
        find.semantics.byLabel('row 16'),
        SemanticsAction.showOnScreen,
        checkForAction: false,
      );
      await tester.pumpAndSettle();

      final bar = _keyRect(tester, 'bottom').top;
      expect(_keyRect(tester, 'row-15').bottom, lessThanOrEqualTo(bar));
      expect(_keyRect(tester, 'row-16').bottom, lessThanOrEqualTo(bar));
      semantics.dispose();
    });

    testWidgets('keyboard and focus: a drag on the body while a focused row '
        'waits for its list to rest drops the lift', (tester) async {
      final row = FocusNode();
      final inner = ScrollController();
      addTearDown(row.dispose);
      addTearDown(inner.dispose);
      _view(tester, _phone);
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: ColumnLayout(
              scroll: const Scroll(),
              children: [
                const SizedBox(height: 400),
                SizedBox(
                  height: 500,
                  child: ListViewLayout.builder(
                    controller: inner,
                    itemCount: 30,
                    itemBuilder: (context, index) => Focus(
                      focusNode: index == 8 ? row : null,
                      child: SizedBox(height: 50, child: Text('inner $index')),
                    ),
                  ),
                ),
                const SizedBox(height: 600),
              ],
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      await tester.pumpAndSettle();

      inner.animateTo(
        10,
        duration: const Duration(milliseconds: 300),
        curve: Curves.linear,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      row.requestFocus();
      await tester.pump();
      final drag = await tester.startGesture(const Offset(200, 100));
      await drag.moveBy(const Offset(0, -40));
      await tester.pump(const Duration(milliseconds: 500));
      await drag.up();
      await tester.pumpAndSettle();

      expect(inner.offset, 10);
    });

    testWidgets('keyboard and focus: a sideways drag in a nested list right '
        'after a focus move still lifts the focused row', (tester) async {
      await pumpPage(tester);
      final chips = ListViewLayout.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 10,
        itemBuilder: (context, index) =>
            SizedBox(width: 80, child: Text('chip $index')),
      );
      await tester.pumpWidget(
        _host(
          PageLayout(
            body: ListViewLayout.builder(
              itemCount: 30,
              itemBuilder: (context, index) => Focus(
                focusNode: nodes[index],
                child: SizedBox(
                  key: Key('row-$index'),
                  height: 50,
                  child: index == 5 ? chips : Text('row $index'),
                ),
              ),
            ),
            bottom: _box('bottom', 72),
          ),
        ),
      );
      await tester.pumpAndSettle();

      nodes[16].requestFocus();
      await tester.idle();
      final drag = await tester.startGesture(const Offset(200, 275));
      await drag.moveBy(const Offset(-40, 0));
      await drag.up();
      await tester.pumpAndSettle();

      expect(
        _keyRect(tester, 'row-16').bottom,
        lessThanOrEqualTo(_keyRect(tester, 'bottom').top),
      );
    });
  });

  group('PageLayout bottom under the scrim and in focus order', () {
    testWidgets('a loading page blocks bottom and Tab skips it', (
      tester,
    ) async {
      _view(tester, _phone);
      final handle = tester.ensureSemantics();
      final node = FocusNode();
      addTearDown(node.dispose);
      var taps = 0;
      Widget page(bool loading) => _host(
        PageLayout(
          loading: loading,
          body: const SizedBox.expand(),
          bottom: GestureDetector(
            onTap: () => taps++,
            child: Focus(focusNode: node, child: _box('bottom', 72)),
          ),
        ),
      );
      await tester.pumpWidget(page(false));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);

      await tester.pumpWidget(page(true));
      await tester.pump(const Duration(milliseconds: 200));
      expect(node.hasFocus, isFalse);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      await tester.tapAt(_keyRect(tester, 'bottom').center);
      expect(taps, 0);
      for (var i = 0; i < 3; i++) {
        FocusManager.instance.primaryFocus?.nextFocus();
        await tester.pump();
        expect(node.hasFocus, isFalse);
      }
      handle.dispose();
    });

    testWidgets("an open drawer's scrim covers bottom", (tester) async {
      _view(tester, _tablet);
      final controller = PageLayoutController();
      addTearDown(controller.dispose);
      var taps = 0;
      final sides = <PageDrawerSide?>[];
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: controller,
            rightAsOverlay: true,
            onDrawerChanged: sides.add,
            right: const Text('right pane'),
            body: const SizedBox.expand(),
            bottom: GestureDetector(
              onTap: () => taps++,
              child: _box('bottom', 72),
            ),
          ),
        ),
      );
      controller.openRight();
      await tester.pumpAndSettle();
      final bottom = _keyRect(tester, 'bottom');
      final scrim = tester.getRect(find.byType(Scrim));
      expect(scrim.contains(bottom.topLeft), isTrue);
      expect(scrim.contains(bottom.bottomRight - const Offset(1, 1)), isTrue);

      await tester.tapAt(bottom.centerLeft + const Offset(20, 0));
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(sides.last, isNull);
    });

    testWidgets('screen reader: bottom reads after body, in either text '
        'direction', (tester) async {
      _view(tester, _phone);
      final handle = tester.ensureSemantics();
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _host(
            PageLayout(
              header: _box('header', 40),
              body: _box('body', 40),
              bottom: _box('bottom', 72),
              footer: _box('footer', 40),
            ),
            direction: direction,
          ),
        );
        final labels = tester.semantics
            .simulatedAccessibilityTraversal()
            .map((node) => node.label)
            .toList();
        expect(labels.indexOf('body'), greaterThanOrEqualTo(0));
        expect(labels.indexOf('bottom'), greaterThan(labels.indexOf('body')));
        expect(labels.indexOf('footer'), greaterThan(labels.indexOf('bottom')));
      }
      handle.dispose();
    });
  });

  group('PageLayout without bottom', () {
    testWidgets('a tablet page with no footer and no bottom lays out in a body '
        'room shorter than the gap and inset', (tester) async {
      _view(tester, _tablet, padding: const FakeViewPadding(bottom: 34));
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: _box('header', 1080),
            body: const SizedBox.expand(key: Key('body')),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_keyRect(tester, 'body').height, 32);
    });

    testWidgets('a page with no bottom keeps every slot rect', (tester) async {
      _view(tester, _desktop);
      await tester.pumpWidget(
        _host(
          PageLayout(
            controller: PageLayoutController(rightWidth: 300),
            header: _box('header', 40),
            right: _box('right', 40),
            body: const SizedBox.expand(key: Key('body')),
            footer: _box('footer', 40),
          ),
        ),
      );
      expect(_keyRect(tester, 'header'), const Rect.fromLTRB(0, 0, 1400, 40));
      expect(_keyRect(tester, 'body'), const Rect.fromLTRB(0, 40, 1100, 860));
      expect(
        _keyRect(tester, 'right'),
        const Rect.fromLTRB(1100, 40, 1400, 860),
      );
      expect(
        _keyRect(tester, 'footer'),
        const Rect.fromLTRB(0, 860, 1400, 900),
      );
    });

    testWidgets('a page with no bottom keeps its semantics nodes', (
      tester,
    ) async {
      _view(tester, _desktop);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          PageLayout(
            header: _box('header', 40),
            body: _box('body', 40),
            footer: _box('footer', 40),
          ),
        ),
      );
      expect(_semanticsLabels(tester), ['', 'header', 'body', 'footer']);
      handle.dispose();
    });
  });
}

class _OutsidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(const Rect.fromLTWH(-20, 100, 10, 10), Paint());
  }

  @override
  bool shouldRepaint(_OutsidePainter oldDelegate) => false;
}
