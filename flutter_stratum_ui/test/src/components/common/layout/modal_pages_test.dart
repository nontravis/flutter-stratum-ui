import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';

const _pageTopKey = Key('page-top');
const _pageTabKey = Key('page-tab');
const _pageBodyKey = Key('page-body');
const _firstTopKey = Key('first-top');
const _touchAndDesktop = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.macOS,
});

/// The page the body button pushes, in the same sheet.
ModalPage _filters({bool scrollBody = true, Widget? body}) => ModalPage(
  title: 'Filters',
  top: const SizedBox(key: _pageTopKey, height: 40, child: Text('page top')),
  tab: const SizedBox(key: _pageTabKey, height: 30, child: Text('page tab')),
  body:
      body ??
      const SizedBox(key: _pageBodyKey, height: 50, child: Text('page body')),
  scrollBody: scrollBody,
);

/// Hands the [ModalPages] its context sees to [onPages], and draws a plain
/// first page body.
class _Opener extends StatelessWidget {
  const new({required this.onPages, this.child = const Text('first body')});

  final void Function(ModalPages pages) onPages;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    onPages(ModalPages.of(context));
    return child;
  }
}

/// [child] under the header scope `StratumApplication` provides.
Widget _harness(Widget child) => themedHost(
  ModalPageHeaderScope(builder: buildModalPageHeader, child: child),
);

/// An inline modal layout whose first page hands its [ModalPages] out.
Widget _layout(
  void Function(ModalPages pages) onPages, {
  Key? key,
  Widget? top = const SizedBox(
    key: _firstTopKey,
    height: 20,
    child: Text('first top'),
  ),
  Widget body = const Text('first body'),
  ModalLayoutCustomStyle? customStyle,
}) => ModalLayout(
  key: key,
  style: ModalLayoutStyle.modal,
  top: top,
  body: _Opener(onPages: onPages, child: body),
  customStyle: customStyle,
);

/// A probe whose own State holds a text and a scroll offset, so only a page
/// that stays mounted keeps them.
class _Probe extends StatefulWidget {
  const new({super.key});

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  final TextEditingController text = TextEditingController();
  final ScrollController scroll = ScrollController();
  final FocusNode focus = FocusNode();

  @override
  void dispose() {
    text.dispose();
    scroll.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 40,
          child: EditableText(
            controller: text,
            focusNode: focus,
            style: const TextStyle(fontSize: 14),
            cursorColor: const Color(0xFF000000),
            backgroundCursorColor: const Color(0xFF000000),
          ),
        ),
        SizedBox(
          height: 80,
          child: ListView(
            controller: scroll,
            children: [
              for (var i = 0; i < 20; i++)
                SizedBox(height: 40, child: Text('row $i')),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _push(
  WidgetTester tester,
  ModalPages pages,
  ModalPage page, {
  void Function(Object? result)? onResult,
}) async {
  unawaited(pages.push<Object?>(page).then(onResult ?? (_) {}));
  await tester.pumpAndSettle();
}

/// Reads the stack in `initState`, as `Navigator.of` allows.
class _InitReader extends StatefulWidget {
  const new({required this.onPages});

  final void Function(ModalPages pages) onPages;

  @override
  State<_InitReader> createState() => _InitReaderState();
}

class _InitReaderState extends State<_InitReader> {
  @override
  void initState() {
    super.initState();
    widget.onPages(ModalPages.of(context));
  }

  @override
  Widget build(BuildContext context) => const Text('first body');
}

void main() {
  testWidgets('a pushed page shows its title, top, tab, and body in order '
      'under one surface', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_harness(_layout((p) => pages = p)));
    expect(find.byKey(_firstTopKey), findsOneWidget);

    await _push(tester, pages, _filters());

    expect(find.byKey(_firstTopKey), findsNothing);
    expect(find.text('first body'), findsNothing);
    expect(find.byType(ModalLayout), findsOneWidget);
    final header = tester.getRect(find.byType(ModalPageHeader));
    final top = tester.getRect(find.byKey(_pageTopKey));
    final tab = tester.getRect(find.byKey(_pageTabKey));
    final body = tester.getRect(find.byKey(_pageBodyKey));
    expect(
      tester.getRect(find.text('Filters')).center.dy,
      tester.getRect(find.byType(StratumBackButton)).center.dy,
    );
    expect(top.top, header.bottom);
    expect(tab.top, top.bottom);
    expect(body.top, tab.bottom);
  });

  testWidgets('a page body scrolls by default and takes no scroll wrapper '
      'with scrollBody false', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_harness(_layout((p) => pages = p)));
    final wrapper = find.ancestor(
      of: find.byKey(_pageBodyKey),
      matching: find.byType(SingleChildScrollView),
    );

    await _push(tester, pages, _filters());
    expect(wrapper, findsOneWidget);

    pages.pop<Object?>();
    await tester.pump();
    await _push(tester, pages, _filters(scrollBody: false));
    expect(wrapper, findsNothing);
  });

  testWidgets('the header holds a Back button with no previous title and a '
      'one-line ellipsis title, 64 px high with its row 12 from the top', (
    tester,
  ) async {
    late ModalPages pages;
    await tester.pumpWidget(_harness(_layout((p) => pages = p)));
    await _push(tester, pages, _filters());

    final back = tester.widget<StratumBackButton>(
      find.descendant(
        of: find.byType(ModalPageHeader),
        matching: find.byType(StratumBackButton),
      ),
    );
    expect(back.previousTitle, isNull);
    final title = tester.widget<Text>(find.text('Filters'));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    final header = tester.getRect(find.byType(ModalPageHeader));
    expect(header.height, 64);
    final box = tester.renderObject<RenderBox>(find.byType(StratumBackButton));
    expect(
      box.localToGlobal(Offset.zero).dy + drawnRectOf(box).top - header.top,
      12,
    );
    expect(tester.getSize(find.byType(StratumBackButton)), const Size(40, 40));
  }, variant: _touchAndDesktop);

  for (final width in [380, 1600]) {
    for (final direction in TextDirection.values) {
      for (final scale in [1, 2]) {
        testWidgets('the page header keeps its look on a $width px window '
            'with ${direction.name} text at $scale text scale', (tester) async {
          tester.view.physicalSize = Size(width.toDouble(), 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          tester.platformDispatcher.textScaleFactorTestValue = scale.toDouble();
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          late ModalPages pages;
          await tester.pumpWidget(
            themedHost(
              ModalPageHeaderScope(
                builder: buildModalPageHeader,
                child: _layout((p) => pages = p),
              ),
              textDirection: direction,
            ),
          );
          await _push(tester, pages, _filters());

          // The header is the sheet less 20 px each side. The title runs from
          // 58 over the 138.3 px "Filters" measures per text scale, and the
          // narrow sheet cuts it 18 px before the header's end.
          final headerWidth = width == 380 ? 340.0 : 400.0;
          final headerHeight = scale == 1 ? 64.0 : 72.0;
          final backTop = scale == 1 ? 12.0 : 16.0;
          final titleRight = scale == 1
              ? 196.3
              : width == 380
              ? 322.0
              : 334.6;
          final ltrBack = Rect.fromLTWH(8, backTop, 40, 40);
          final ltrTitle = scale == 1
              ? Rect.fromLTRB(58, 18, titleRight, 46)
              : Rect.fromLTRB(58, 12, titleRight, 60);
          Matcher drawnAt(Rect ltr) => rectMoreOrLessEquals(
            direction == TextDirection.ltr
                ? ltr
                : Rect.fromLTRB(
                    headerWidth - ltr.right,
                    ltr.top,
                    headerWidth - ltr.left,
                    ltr.bottom,
                  ),
            epsilon: 0.1,
          );

          final header = tester.getRect(find.byType(ModalPageHeader));
          expect(header.size, Size(headerWidth, headerHeight));
          final box = tester.renderObject<RenderBox>(
            find.byType(StratumBackButton),
          );
          expect(
            drawnRectOf(box)
                .shift(box.localToGlobal(Offset.zero) - header.topLeft),
            drawnAt(ltrBack),
          );
          expect(
            tester.getRect(find.text('Filters')).shift(-header.topLeft),
            drawnAt(ltrTitle),
          );
          final style = tester
              .renderObject<RenderParagraph>(find.text('Filters'))
              .text
              .style!;
          expect(style.fontSize, 20);
          expect(style.fontWeight, FontWeight.w600);
          expect(style.color, const Color(0xFF000001));
          final bar = tester.widget<ContainerLayout>(
            find.descendant(
              of: find.byType(ModalPageHeader),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is ContainerLayout && widget.style?.minHeight == 64,
              ),
            ),
          );
          expect(bar.style!.backgroundColor, const Color(0xFFFFFFFF));
          expect(bar.style!.border, isNull);
        });
      }
    }
  }

  testWidgets('page header renders the title bar at mobile size on a desktop '
      'window', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late ModalPages pages;
    await tester.pumpWidget(_harness(_layout((p) => pages = p)));
    await _push(tester, pages, _filters());

    final bar = tester.widget<StratumTitleTopNavigation>(
      find.descendant(
        of: find.byType(ModalPageHeader),
        matching: find.byType(StratumTitleTopNavigation),
      ),
    );
    expect(bar.windowSize, WindowSize.mobile);
    final back = tester.getRect(find.byType(StratumBackButton));
    final title = tester.getRect(find.text('Filters'));
    expect(back.right, lessThanOrEqualTo(title.left));
    expect(
      tester.getSize(find.byType(ModalPageHeader)).height,
      greaterThanOrEqualTo(64),
    );
  });

  testWidgets('pop completes the push with its result and the Back button '
      'completes it with null', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_harness(_layout((p) => pages = p)));
    Object? popped = 'unset';
    await _push(tester, pages, _filters(), onResult: (r) => popped = r);
    pages.pop<String>('x');
    await tester.pumpAndSettle();
    expect(popped, 'x');
    expect(find.text('Filters'), findsNothing);

    Object? backed = 'unset';
    await _push(tester, pages, _filters(), onResult: (r) => backed = r);
    await tester.tap(find.byType(StratumBackButton));
    await tester.pumpAndSettle();
    expect(backed, isNull);
    expect(find.text('first body'), findsOneWidget);
  });

  testWidgets('the first page keeps its field text and scroll offset after '
      'a pop', (tester) async {
    late ModalPages pages;
    final probe = GlobalKey<_ProbeState>();
    await tester.pumpWidget(
      _harness(_layout((p) => pages = p, body: _Probe(key: probe))),
    );
    await tester.enterText(find.byType(EditableText), 'abc');
    probe.currentState!.scroll.jumpTo(60);
    await tester.pump();

    await _push(tester, pages, _filters());
    pages.pop<Object?>();
    await tester.pump();

    expect(probe.currentState!.text.text, 'abc');
    expect(probe.currentState!.scroll.offset, 60);
  });

  testWidgets('inline, Esc with focus inside pops one page and the system '
      'back leaves the stack to the page around it', (tester) async {
    late ModalPages pages;
    var heard = 0;
    final inside = FocusNode();
    addTearDown(inside.dispose);
    await tester.pumpWidget(
      _harness(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) => heard++,
            child: _layout((p) => pages = p),
          ),
        ),
      ),
    );
    await _push(
      tester,
      pages,
      _filters(
        body: Focus(focusNode: inside, child: const Text('page body')),
      ),
    );
    inside.requestFocus();
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(heard, 1);
    expect(find.text('Filters'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsNothing);
    expect(find.text('first body'), findsOneWidget);
  });

  testWidgets('a page past the first draws its top slot in the page top '
      'style, with the header inset by its padding', (tester) async {
    late ModalPages pages;
    const inset = 20.0;
    const pageTopPadding = EdgeInsets.only(left: inset);
    await tester.pumpWidget(
      _harness(
        _layout(
          (p) => pages = p,
          top: null,
          customStyle: const ModalLayoutCustomStyle(
            top: WidgetStyle(padding: EdgeInsets.only(left: 7)),
            pageTop: WidgetStyle(padding: pageTopPadding),
          ),
        ),
      ),
    );
    await _push(tester, pages, _filters());

    final slot = find.byWidgetPredicate(
      (widget) =>
          widget is ContainerLayout && widget.style?.padding == pageTopPadding,
    );
    expect(slot, findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(ModalPageHeader)).dx,
      tester.getTopLeft(slot).dx + inset,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ContainerLayout &&
            widget.style?.padding == const EdgeInsets.only(left: 7),
      ),
      findsNothing,
    );
  });

  testWidgets('inline, a parent rebuild keeps the pushed page and a new key '
      'shows the first page', (tester) async {
    late ModalPages pages;
    late StateSetter rebuild;
    var generation = 0;
    var ticks = 0;
    await tester.pumpWidget(
      _harness(
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return _layout((p) => pages = p, key: ValueKey(generation));
          },
        ),
      ),
    );
    Object? result = 'unset';
    await _push(tester, pages, _filters(), onResult: (r) => result = r);

    rebuild(() => ticks++);
    await tester.pump();
    expect(find.text('Filters'), findsOneWidget);

    rebuild(() => generation++);
    await tester.pump();
    expect(find.text('Filters'), findsNothing);
    expect(find.text('first body'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('a held ModalPages that pushes after its layout left the tree '
      'gets a future completed with null', (tester) async {
    late ModalPages pages;
    await tester.pumpWidget(_harness(_layout((p) => pages = p)));
    await tester.pumpWidget(_harness(const SizedBox()));

    Object? result = 'unset';
    await _push(tester, pages, _filters(), onResult: (r) => result = r);

    expect(tester.takeException(), isNull);
    expect(result, isNull);
  });

  testWidgets('only the shown page takes the route primary scroll '
      'controller', (tester) async {
    late ModalPages pages;
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _harness(
        SizedBox(
          height: 300,
          child: PrimaryScrollController(
            controller: controller,
            child: ModalLayoutScope(
              style: ModalLayoutStyle.modal,
              onDismiss: () {},
              child: _layout((p) => pages = p),
            ),
          ),
        ),
      ),
    );
    expect(controller.positions, hasLength(1));
    expect(controller.position.maxScrollExtent, 0);

    await _push(
      tester,
      pages,
      _filters(body: const SizedBox(height: 1000, child: Text('tall'))),
    );

    expect(controller.positions, hasLength(1));
    expect(controller.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('ModalPages.of works from initState, as Navigator.of does', (
    tester,
  ) async {
    late ModalPages pages;
    await tester.pumpWidget(
      _harness(
        ModalLayout(
          style: ModalLayoutStyle.modal,
          body: _InitReader(onPages: (p) => pages = p),
        ),
      ),
    );

    await _push(tester, pages, _filters());
    expect(find.text('Filters'), findsOneWidget);
  });

  testWidgets('a parent rebuild that flips the height between bounded and '
      'unbounded keeps the pushed page', (tester) async {
    late ModalPages pages;
    Widget app({required bool bounded}) => _harness(
      OverflowBox(
        maxHeight: bounded ? 600 : double.infinity,
        child: _layout((p) => pages = p),
      ),
    );
    await tester.pumpWidget(app(bounded: true));
    Object? result = 'unset';
    await _push(tester, pages, _filters(), onResult: (r) => result = r);

    await tester.pumpWidget(app(bounded: false));
    await tester.pumpAndSettle();

    expect(find.text('Filters'), findsOneWidget);
    expect(result, 'unset');
    expect(pages.canPop, isTrue);
  });
}
