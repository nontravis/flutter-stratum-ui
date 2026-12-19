import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';

const _normal = Duration(milliseconds: 400);
const _firstKey = Key('first-body');
const _secondKey = Key('second-body');
const _thirdKey = Key('third-body');
const _firstHeight = 300.0;
const _secondHeight = 80.0;
const _phone = Size(390, 844);
const _surfaceWidth = 360.0;

ModalPage _second({double height = _secondHeight, bool scrollBody = true}) =>
    ModalPage(
      title: 'Second',
      scrollBody: scrollBody,
      body: SizedBox(key: _secondKey, width: double.infinity, height: height),
    );

ModalPage _third() => const ModalPage(
  title: 'Third',
  body: SizedBox(key: _thirdKey, width: double.infinity, height: 60),
);

/// An inline modal layout whose first page hands its [ModalPages] out.
Widget _inline(
  void Function(ModalPages pages) onPages, {
  TextDirection textDirection = TextDirection.ltr,
  bool disableAnimations = false,
  ValueNotifier<double>? firstHeight,
}) {
  final host = themedHost(
    ModalPageHeaderScope(
      builder: buildModalPageHeader,
      child: ModalLayout(
        type: ModalLayoutType.modal,
        customStyle: const ModalLayoutStyle(
          surface: WidgetStyle(width: _surfaceWidth),
        ),
        body: Builder(
          builder: (context) {
            onPages(ModalPages.of(context));
            return ValueListenableBuilder<double>(
              valueListenable: firstHeight ?? ValueNotifier(_firstHeight),
              builder: (_, height, _) => SizedBox(
                key: _firstKey,
                width: double.infinity,
                height: height,
              ),
            );
          },
        ),
      ),
    ),
    theme: motionTheme(normal: _normal),
    textDirection: textDirection,
  );
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: host,
  );
}

void _push(ModalPages pages) => unawaited(pages.push<Object?>(_second()));

double _left(WidgetTester tester, Key key) =>
    tester.getTopLeft(find.byKey(key)).dx;

double _width(WidgetTester tester, Key key) =>
    tester.getSize(find.byKey(key)).width;

double _surfaceHeight(WidgetTester tester) =>
    tester.getSize(find.byType(ModalLayout)).height;

void main() {
  testWidgets('a push slides the new page in from the end edge while the '
      'page before slides out to the start edge', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_inline((p) => pages = p));
    final rest = _left(tester, _firstKey);
    final width = _width(tester, _firstKey);

    _push(pages);
    await tester.pump();
    await tester.pump(_normal ~/ 2);

    final incoming = _left(tester, _secondKey) - rest;
    final outgoing = _left(tester, _firstKey) - rest;
    expect(incoming, inExclusiveRange(0, width));
    expect(outgoing, inExclusiveRange(-width, 0));

    await tester.pumpAndSettle();
    expect(_left(tester, _secondKey), rest);
    expect(find.byKey(_firstKey), findsNothing);
  });

  testWidgets('right-to-left text mirrors the slide of a push', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(
      _inline((p) => pages = p, textDirection: TextDirection.rtl),
    );
    final rest = _left(tester, _firstKey);
    final width = _width(tester, _firstKey);

    _push(pages);
    await tester.pump();
    await tester.pump(_normal ~/ 2);

    expect(_left(tester, _secondKey) - rest, inExclusiveRange(-width, 0));
    expect(_left(tester, _firstKey) - rest, inExclusiveRange(0, width));
  });

  testWidgets('a pop slides the page back: the page below returns from the '
      'start edge while the popped page leaves to the end edge', (
    tester,
  ) async {
    late ModalPages pages;
    await tester.pumpWidget(_inline((p) => pages = p));
    final rest = _left(tester, _firstKey);
    final width = _width(tester, _firstKey);
    _push(pages);
    await tester.pumpAndSettle();

    pages.pop<Object?>();
    await tester.pump();
    await tester.pump(_normal ~/ 2);

    expect(_left(tester, _firstKey) - rest, inExclusiveRange(-width, 0));
    expect(_left(tester, _secondKey) - rest, inExclusiveRange(0, width));

    await tester.pumpAndSettle();
    expect(find.byKey(_secondKey), findsNothing);
    expect(_left(tester, _firstKey), rest);
  });

  testWidgets('the surface height animates between the two page heights over '
      'the same duration', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_inline((p) => pages = p));
    final before = _surfaceHeight(tester);

    _push(pages);
    await tester.pump();
    await tester.pump(_normal ~/ 2);
    final mid = _surfaceHeight(tester);
    await tester.pumpAndSettle();
    final after = _surfaceHeight(tester);

    expect(after, lessThan(before));
    expect(mid, inExclusiveRange(after, before));
  });

  testWidgets('reduced motion fades the page in with no slide and sizes the '
      'surface to the new page at the next frame', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_inline((p) => pages = p, disableAnimations: true));
    final rest = _left(tester, _firstKey);

    _push(pages);
    await tester.pump();
    await tester.pump(_normal ~/ 4);

    for (final slide in tester.widgetList<SlideTransition>(
      find.byType(SlideTransition),
    )) {
      expect(slide.position.value, Offset.zero);
    }
    expect(_left(tester, _secondKey), rest);
    final fade = tester.widget<FadeTransition>(
      find.ancestor(
        of: find.byKey(_secondKey),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    final next = _surfaceHeight(tester);

    await tester.pumpAndSettle();
    expect(next, _surfaceHeight(tester));
  });

  testWidgets('right-to-left text mirrors the slide of a pop', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(
      _inline((p) => pages = p, textDirection: TextDirection.rtl),
    );
    final rest = _left(tester, _firstKey);
    final width = _width(tester, _firstKey);
    _push(pages);
    await tester.pumpAndSettle();

    pages.pop<Object?>();
    await tester.pump();
    await tester.pump(_normal ~/ 2);

    expect(_left(tester, _firstKey) - rest, inExclusiveRange(0, width));
    expect(_left(tester, _secondKey) - rest, inExclusiveRange(-width, 0));
  });

  testWidgets('a page pushed and popped before the next frame never shows '
      'and leaves no height animation behind', (tester) async {
    late ModalPages pages;
    final height = ValueNotifier<double>(_firstHeight);
    addTearDown(height.dispose);
    await tester.pumpWidget(_inline((p) => pages = p, firstHeight: height));

    _push(pages);
    pages.pop<Object?>();
    await tester.pumpAndSettle();

    expect(find.byKey(_secondKey, skipOffstage: false), findsNothing);
    height.value = _firstHeight + 100;
    await tester.pump();
    final next = _surfaceHeight(tester);
    await tester.pumpAndSettle();
    expect(next, _surfaceHeight(tester));
  });

  testWidgets('a height change inside a page shows its new height on the '
      'same frame', (tester) async {
    final height = ValueNotifier<double>(_firstHeight);
    addTearDown(height.dispose);
    await tester.pumpWidget(_inline((_) {}, firstHeight: height));
    final before = _surfaceHeight(tester);

    height.value = _firstHeight + 100;
    await tester.pump();

    expect(_surfaceHeight(tester), before + 100);
  });

  testWidgets('a child height change in the middle of a switch reaches the '
      'new height within the switch duration', (tester) async {
    late ModalPages pages;
    final height = ValueNotifier<double>(_secondHeight);
    addTearDown(height.dispose);
    await tester.pumpWidget(_inline((p) => pages = p));

    unawaited(
      pages.push<Object?>(
        ModalPage(
          title: 'Second',
          body: ValueListenableBuilder<double>(
            valueListenable: height,
            builder: (_, value, _) => SizedBox(
              key: _secondKey,
              width: double.infinity,
              height: value,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(_normal ~/ 2);
    height.value = _secondHeight + 120;
    await tester.pump();
    await tester.pump(_normal ~/ 2);

    final atEnd = _surfaceHeight(tester);
    await tester.pumpAndSettle();
    expect(atEnd, _surfaceHeight(tester));
  });

  testWidgets('a page that never showed stays out of the slide: two pops '
      'before a build leave the covered page at rest', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_inline((p) => pages = p));
    _push(pages);
    await tester.pumpAndSettle();
    unawaited(pages.push<Object?>(_third()));
    await tester.pumpAndSettle();

    pages
      ..pop<Object?>()
      ..pop<Object?>();
    await tester.pump();
    await tester.pump(_normal ~/ 2);

    expect(find.byKey(_secondKey, skipOffstage: false), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byKey(_firstKey), findsOneWidget);
  });

  testWidgets('a page that never showed stays out of the slide: two pushes '
      'before a frame leave the first of them at rest', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_inline((p) => pages = p));
    final rest = _left(tester, _firstKey);

    _push(pages);
    unawaited(pages.push<Object?>(_third()));
    await tester.pump();
    await tester.pump(_normal ~/ 2);

    expect(find.byKey(_secondKey), findsNothing);
    expect(_left(tester, _thirdKey) - rest, greaterThan(0));

    await tester.pumpAndSettle();
    expect(_left(tester, _thirdKey), rest);
  });

  testWidgets('each page paints in a layer of its own, so a slide repaints '
      'only the pages that move', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ModalPageMotion(
          placement: ModalPagePlacement.shown,
          entering: false,
          duration: _normal,
          curve: Curves.linear,
          reduced: false,
          onSettled: () {},
          onGone: () {},
          child: const SizedBox(key: _firstKey, height: 10),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(ModalPageMotion),
        matching: find.byType(RepaintBoundary),
      ),
      findsOneWidget,
    );
  });

  group('sheet', () {
    Widget app() => StratumThemeApplication(
      themes: StratumThemeSet(light: motionTheme(normal: _normal)),
      themeMode: ThemeMode.light,
      child: ModalPageHeaderScope(
        builder: buildModalPageHeader,
        child: WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: const SizedBox.expand(),
        ),
      ),
    );

    Future<ModalPages> open(WidgetTester tester) async {
      tester.view
        ..physicalSize = _phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      late ModalPages pages;
      unawaited(
        showModalLayout<void>(
          tester.element(find.byType(SizedBox)),
          type: ModalLayoutType.bottomSheet,
          builder: (_) => ModalLayout(
            body: Builder(
              builder: (context) {
                pages = ModalPages.of(context);
                return const SizedBox(
                  key: _firstKey,
                  width: double.infinity,
                  height: _firstHeight,
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return pages;
    }

    testWidgets('a sheet dragged to half then switched settles at full', (
      tester,
    ) async {
      final pages = await open(tester);
      final full = tester.getRect(find.byType(ModalLayout)).bottom;
      await tester.drag(find.byKey(_firstKey), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(ModalLayout)).bottom,
        greaterThan(full + 1),
      );

      _push(pages);
      await tester.pumpAndSettle();

      expect(find.byKey(_secondKey), findsOneWidget);
      expect(tester.getRect(find.byType(ModalLayout)).bottom, closeTo(full, 1));
    });

    testWidgets('a page taller than the room scrolls its body and keeps its '
        'header on screen', (tester) async {
      final pages = await open(tester);

      unawaited(pages.push<Object?>(_second(height: 3000)));
      await tester.pumpAndSettle();

      final scrollable = find.descendant(
        of: find.byType(ModalLayout),
        matching: find.byType(Scrollable),
      );
      expect(scrollable, findsOneWidget);
      final header = tester.getRect(find.byType(StratumBackButton));
      expect(header.top, greaterThanOrEqualTo(0));
      expect(header.bottom, lessThanOrEqualTo(_phone.height));
    });
  });
}
