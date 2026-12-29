import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart'
    show PaintingContext, RenderBox, RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_rows.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart' show cursorAt, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/windows_arrow_finder.dart';

const _parentWidth = 300.0;
const _tolerance = 0.5;
const _sameRow = 2.0;

Finder get _rows => find.byType(TagRows);

Finder get _tags => find.byType(StratumTag);

/// The field's box, which the target host wraps.
Finder get _box => find.byType(FieldTargetHost);

Finder get _input => find.descendant(
  of: find.byType(StratumTagInput),
  matching: find.byType(EditableText),
);

Finder get _scrollable =>
    find.descendant(of: _rows, matching: find.byType(Scrollable)).first;

double _offset(WidgetTester tester) =>
    tester.state<ScrollableState>(_scrollable).position.pixels;

double _extent(WidgetTester tester) =>
    tester.state<ScrollableState>(_scrollable).position.maxScrollExtent;

double _rowsHeight(WidgetTester tester) => tester.getSize(_rows).height;

/// The padding the rows scroll with, resolved for left to right text.
EdgeInsets _padding(WidgetTester tester) =>
    tester.widget<TagRows>(_rows).padding.resolve(TextDirection.ltr);

/// The values `tag00`, `tag01`, ... , [count] of them.
List<String> _values(int count) => [
  for (var i = 0; i < count; i++) 'tag${i.toString().padLeft(2, '0')}',
];

Widget _host(
  Widget child, {
  double width = _parentWidth,
  double scale = 1,
  bool reduceMotion = false,
  ScrollController? page,
  double? pageHeight,
  TextDirection textDirection = TextDirection.ltr,
  bool desktop = false,
  TargetPlatform platform = TargetPlatform.macOS,
  StratumScrollbarStyle scrollbar = const StratumScrollbarStyle(),
}) {
  final field = SizedBox(
    width: width,
    child: StratumComponentDefaults(
      styles: const {},
      parts: {StratumScrollbar: scrollbar},
      child: child,
    ),
  );
  final media = MediaQuery(
    data: MediaQueryData(
      textScaler: TextScaler.linear(scale),
      disableAnimations: reduceMotion,
    ),
    child: page == null
        ? field
        : SizedBox(
            width: width,
            height: pageHeight,
            child: SingleChildScrollView(controller: page, child: field),
          ),
  );
  return themedHost(
    textDirection: textDirection,
    DefaultTextEditingShortcuts(
      child: desktop
          ? ScrollConfiguration(
              behavior: const MaterialScrollBehavior(),
              child: Theme(
                data: ThemeData(platform: platform),
                child: media,
              ),
            )
          : media,
    ),
  );
}

Widget _field({
  List<String> value = const [],
  int? maxLines,
  FocusNode? focusNode,
  WidgetSize? size,
  double scale = 1,
  bool reduceMotion = false,
  ScrollController? page,
  double? pageHeight,
  FocusNode? before,
  FocusNode? after,
  double width = _parentWidth,
  TextDirection textDirection = TextDirection.ltr,
  bool desktop = false,
  StratumScrollbarStyle scrollbar = const StratumScrollbarStyle(),
}) => _host(
  scrollbar: scrollbar,
  textDirection: textDirection,
  desktop: desktop,
  width: width,
  scale: scale,
  reduceMotion: reduceMotion,
  page: page,
  pageHeight: pageHeight,
  Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (before != null)
        Focus(focusNode: before, child: const SizedBox(width: 10, height: 10)),
      if (maxLines == null)
        StratumTagInput(
          label: 'Emails',
          value: value,
          focusNode: focusNode,
          size: size,
          onChanged: (_) {},
        )
      else
        StratumTagInput(
          label: 'Emails',
          value: value,
          focusNode: focusNode,
          size: size,
          maxLines: maxLines,
          onChanged: (_) {},
        ),
      if (after != null)
        Focus(focusNode: after, child: const SizedBox(width: 10, height: 10)),
    ],
  ),
);

/// The rect of every tag, in tree order, from one search of the tree: a
/// `getRect(_tags.at(i))` per tag searches all of it again each time.
List<Rect> _tagRects() => [
  for (final box in _tags.evaluate().map(
    (tag) => tag.renderObject! as RenderBox,
  ))
    MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size),
];

/// The rows the tags and the input stand on, each as its top and bottom,
/// top to bottom.
List<({double top, double bottom})> _runs(WidgetTester tester) {
  final rects = [..._tagRects(), tester.getRect(_input)]
    ..sort((a, b) => a.center.dy.compareTo(b.center.dy));
  final runs = <({double top, double bottom})>[];
  for (final rect in rects) {
    final last = runs.isEmpty ? null : runs.last;
    if (last != null && rect.top < last.bottom - _sameRow) {
      runs[runs.length - 1] = (
        top: last.top < rect.top ? last.top : rect.top,
        bottom: last.bottom > rect.bottom ? last.bottom : rect.bottom,
      );
    } else {
      runs.add((top: rect.top, bottom: rect.bottom));
    }
  }
  return runs;
}

Future<void> _pump(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump();
}

void main() {
  group('StratumTagInput rows', () {
    testWidgets('typing slot: tags that leave less room than the slot stay on '
        'one row unfocused, and the slot wraps to its own row while focused', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await _pump(
        tester,
        _field(value: _values(2), size: WidgetSize.large, focusNode: node),
      );
      expect(_runs(tester).length, 1);

      node.requestFocus();
      await tester.pumpAndSettle();
      expect(_runs(tester).length, 2);

      node.unfocus();
      await tester.pumpAndSettle();
      expect(_runs(tester).length, 1);
    });

    testWidgets('typing slot: an empty unfocused field keeps the slot at its '
        'least width on the one row', (tester) async {
      await _pump(tester, _field(size: WidgetSize.large));

      expect(tester.getSize(_input).width, greaterThanOrEqualTo(64));
      expect(_runs(tester).length, 1);
    });

    testWidgets('typing slot: unfocused typed text takes only the width its '
        'text needs, so it stays on the tags row where the slot would wrap', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await _pump(
        tester,
        _field(value: _values(2), size: WidgetSize.large, focusNode: node),
      );
      node.requestFocus();
      await tester.pumpAndSettle();
      await tester.enterText(_input, 'a');
      await tester.pump();
      final focusedWidth = tester.getSize(_input).width;

      node.unfocus();
      await tester.pumpAndSettle();

      expect(tester.getSize(_input).width, lessThan(focusedWidth));
      expect(_runs(tester).length, 1);
    });

    testWidgets('box grows one row at a time up to the row limit', (
      tester,
    ) async {
      final heightOfRows = <int, double>{};
      for (var count = 0; count <= 40; count += 2) {
        await _pump(tester, _field(value: _values(count)));
        final rows = _runs(tester).length;
        final shown = rows < 3 ? rows : 3;
        final height = _rowsHeight(tester);
        final known = heightOfRows[shown];
        if (known != null) expect(height, closeTo(known, _tolerance));
        heightOfRows[shown] = height;
        expect(_runs(tester).length, greaterThanOrEqualTo(1));
      }
      expect(heightOfRows.keys, containsAll([1, 2, 3]));
      final [one, two, three] = [
        for (final r in [1, 2, 3]) heightOfRows[r]!,
      ];
      expect(one, lessThan(two));
      expect(two, lessThan(three));
    });

    testWidgets('row limit below one asserts', (tester) async {
      expect(
        () => StratumTagInput(label: 'Emails', maxLines: 0),
        throwsAssertionError,
      );
    });

    testWidgets('row limit of two stops the box at two rows', (tester) async {
      await _pump(tester, _field(value: _values(40), maxLines: 2));
      final runs = _runs(tester);
      expect(runs.length, greaterThan(2));
      expect(
        _rowsHeight(tester),
        closeTo(
          runs[1].bottom - runs.first.top + _padding(tester).vertical,
          _tolerance,
        ),
      );
    });

    testWidgets('row limit of one stops the box at one row', (tester) async {
      await _pump(tester, _field(value: _values(40), maxLines: 1));
      final runs = _runs(tester);
      expect(runs.length, greaterThan(1));
      expect(
        _rowsHeight(tester),
        closeTo(
          runs.first.bottom - runs.first.top + _padding(tester).vertical,
          _tolerance,
        ),
      );
    });

    testWidgets('right to left: a short tag then a long tag still hold the '
        'row limit', (tester) async {
      final long = 'w' * 120;
      final value = [
        for (var i = 0; i < 6; i++) ...['s$i', '$long$i'],
      ];
      await _pump(
        tester,
        _field(value: value, textDirection: TextDirection.rtl),
      );
      final runs = _runs(tester);
      expect(runs.length, greaterThan(3));
      expect(
        _rowsHeight(tester),
        closeTo(
          runs[2].bottom - runs.first.top + _padding(tester).vertical,
          _tolerance,
        ),
      );
    });

    testWidgets('a dry layout and the intrinsic height keep the row limit '
        'too', (tester) async {
      await _pump(tester, _field(value: _values(40)));
      final box = tester.renderObject<RenderBox>(_rows);
      final size = tester.getSize(_rows);
      expect(
        box.getDryLayout(BoxConstraints(maxWidth: size.width)).height,
        closeTo(size.height, _tolerance),
      );
      expect(
        box.getMaxIntrinsicHeight(size.width),
        closeTo(size.height, _tolerance),
      );
    });

    testWidgets('at text scale 2 the box still holds the row limit before '
        'scrolling', (tester) async {
      await _pump(tester, _field(value: _values(40)));
      final unscaled = _rowsHeight(tester);
      await _pump(tester, _field(value: _values(40), scale: 2));
      final runs = _runs(tester);
      expect(runs.length, greaterThan(3));
      expect(_rowsHeight(tester), greaterThan(unscaled));
      expect(
        _rowsHeight(tester),
        closeTo(
          runs[2].bottom - runs.first.top + _padding(tester).vertical,
          _tolerance,
        ),
      );
      expect(_extent(tester), greaterThan(0));
    });

    testWidgets('past the limit the box keeps its height, rows scroll, and '
        'no count tag draws', (tester) async {
      await _pump(tester, _field(value: _values(40)));
      final runs = _runs(tester);
      expect(runs.length, greaterThan(3));
      expect(
        _rowsHeight(tester),
        closeTo(
          runs[2].bottom - runs.first.top + _padding(tester).vertical,
          _tolerance,
        ),
      );
      expect(_extent(tester), greaterThan(0));
      expect(_tags, findsNWidgets(40));
      expect(find.textContaining('+'), findsNothing);
    });

    testWidgets('three hundred tags keep the capped height with no overflow '
        'error', (tester) async {
      await _pump(tester, _field(value: _values(300)));
      final runs = _runs(tester);
      expect(tester.takeException(), isNull);
      expect(
        _rowsHeight(tester),
        closeTo(
          runs[2].bottom - runs.first.top + _padding(tester).vertical,
          _tolerance,
        ),
      );
      expect(_extent(tester), greaterThan(0));
    });

    testWidgets('wheel scrolls the rows without focus', (tester) async {
      await _pump(tester, _field(value: _values(40)));
      expect(_offset(tester), 0);
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(tester.getCenter(_rows)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 30)));
      await tester.pump();
      expect(_offset(tester), 30);
    });

    testWidgets('trackpad pan scrolls the rows without focus and leaves the '
        'page still', (tester) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await _pump(
        tester,
        _field(value: _values(40), page: page, pageHeight: 120),
      );
      final center = tester.getCenter(_rows);
      final pointer = TestPointer(1, PointerDeviceKind.trackpad);
      await tester.sendEventToBinding(pointer.panZoomStart(center));
      for (var i = 1; i <= 6; i++) {
        await tester.sendEventToBinding(
          pointer.panZoomUpdate(center, pan: Offset(0, -10.0 * i)),
        );
        await tester.pump();
      }
      await tester.sendEventToBinding(pointer.panZoomEnd());
      await tester.pump();
      expect(_offset(tester), greaterThan(0));
      expect(page.offset, 0);
    });

    testWidgets('drag scrolls the page without focus and the rows with focus', (
      tester,
    ) async {
      final page = ScrollController();
      final focusNode = FocusNode();
      addTearDown(page.dispose);
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        _field(
          value: _values(40),
          focusNode: focusNode,
          page: page,
          pageHeight: 120,
        ),
      );
      expect(focusNode.hasFocus, isFalse);

      await tester.drag(_rows, const Offset(0, -60), warnIfMissed: false);
      await tester.pump();
      expect(page.offset, greaterThan(0));
      expect(_offset(tester), 0);

      focusNode.requestFocus();
      await tester.pumpAndSettle();
      page.jumpTo(0);
      tester.state<ScrollableState>(_scrollable).position.jumpTo(0);
      await tester.pump();
      await tester.drag(_rows, const Offset(0, -60), warnIfMissed: false);
      await tester.pump();
      expect(_offset(tester), greaterThan(0));
      expect(page.offset, 0);
    });

    for (final count in [2, 40]) {
      testWidgets('scroll area takes no Tab stop with $count tags', (
        tester,
      ) async {
        final before = FocusNode();
        final after = FocusNode();
        addTearDown(before.dispose);
        addTearDown(after.dispose);
        await _pump(
          tester,
          _field(value: _values(count), before: before, after: after),
        );
        final input = tester.widget<EditableText>(_input).focusNode;
        final stops = FocusScope.of(tester.element(_rows)).traversalDescendants;
        expect(stops.toSet(), {before, input, after});

        before.requestFocus();
        await tester.pump();
        FocusManager.instance.primaryFocus!.nextFocus();
        await tester.pump();
        expect(input.hasPrimaryFocus, isTrue);
        FocusManager.instance.primaryFocus!.nextFocus();
        await tester.pump();
        expect(after.hasPrimaryFocus, isTrue);

        FocusManager.instance.primaryFocus!.previousFocus();
        await tester.pump();
        expect(input.hasPrimaryFocus, isTrue);
        FocusManager.instance.primaryFocus!.previousFocus();
        await tester.pump();
        expect(before.hasPrimaryFocus, isTrue);
      });
    }

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion typing scrolls '
          'the caret row into view, ${reduced ? 'jumping' : 'gliding'}', (
        tester,
      ) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await _pump(
          tester,
          _field(value: _values(40), focusNode: focusNode, reduceMotion: app),
        );
        focusNode.requestFocus();
        await tester.pump();
        tester.state<ScrollableState>(_scrollable).position.jumpTo(0);
        await tester.pump();
        expect(_offset(tester), 0);

        await tester.enterText(_input, 'a');
        await tester.pump();
        if (reduced) {
          expect(_offset(tester), closeTo(_extent(tester), _tolerance));
        } else {
          expect(_offset(tester), lessThan(_extent(tester)));
          await tester.pumpAndSettle();
          expect(_offset(tester), closeTo(_extent(tester), _tolerance));
        }
      });
    }

    testWidgets('a row limit that changes while the rows are scrolled keeps '
        'the box at the new limit', (tester) async {
      await _pump(tester, _field(value: _values(100), maxLines: 3));
      tester
          .state<ScrollableState>(_scrollable)
          .position
          .jumpTo(_extent(tester));
      await tester.pump();

      for (final limit in [1, 8, 2]) {
        await _pump(tester, _field(value: _values(100), maxLines: limit));
        final runs = _runs(tester);
        expect(tester.takeException(), isNull);
        expect(
          _rowsHeight(tester),
          closeTo(
            runs[limit - 1].bottom - runs.first.top + _padding(tester).vertical,
            _tolerance,
          ),
        );
      }
    });

    for (final direction in TextDirection.values) {
      testWidgets('odd scripts at text scale 2 build in every width without '
          'an exception: ${direction.name}', (tester) async {
        final scripts = [
          '\u0E2A\u0E27\u0E31\u0E2A\u0E14\u0E35\u0E04\u0E23\u0E31\u0E1A',
          '\u0645\u0631\u062D\u0628\u0627 \u0628\u0627\u0644\u0639\u0627',
          '\u05E9\u05DC\u05D5\u05DD \u05E2\u05D5\u05DC\u05DD',
          '\u{1F468}\u200D\u{1F469}\u200D\u{1F467}\u200D\u{1F466}',
          'Z\u0334\u0327\u035Ea\u0337l\u0338g\u0336o',
          'w' * 120,
        ];
        for (final width in [60.0, 150.0, 320.0]) {
          await _pump(
            tester,
            _field(
              value: scripts,
              width: width,
              scale: 2,
              textDirection: direction,
            ),
          );
          await tester.showKeyboard(_input);
          await tester.enterText(_input, scripts.join(' '));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        }
      });
    }

    for (final (name, text) in [
      ('words', 'word ' * 400),
      ('one unbroken run', 'x' * 2000),
    ]) {
      for (final count in [2, 40]) {
        testWidgets('typed text with no separator keeps the box at the row '
            'limit and the caret in view: $name after $count tags', (
          tester,
        ) async {
          await _pump(tester, _field(value: _values(40)));
          final limit = _rowsHeight(tester);
          await _pump(
            tester,
            _field(value: _values(count), reduceMotion: true),
          );
          // Focus first: the typing slot takes its room only while focused.
          await tester.showKeyboard(_input);
          await tester.pumpAndSettle();
          final before = _rowsHeight(tester);

          await tester.enterText(_input, text);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(_rowsHeight(tester), closeTo(before, _tolerance));
          expect(_rowsHeight(tester), lessThanOrEqualTo(limit + _tolerance));
          expect(_extent(tester), greaterThan(0));
          final editable = tester.state<EditableTextState>(_input);
          final caret = MatrixUtils.transformRect(
            editable.renderEditable.getTransformTo(null),
            editable.renderEditable.getLocalRectForCaret(
              editable.widget.controller.selection.extent,
            ),
          );
          final rows = tester.getRect(_rows);
          expect(caret.top, greaterThanOrEqualTo(rows.top - _tolerance));
          expect(caret.bottom, lessThanOrEqualTo(rows.bottom + _tolerance));
        });
      }
    }

    testWidgets('a selected tag scrolls into view', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        _field(value: _values(40), focusNode: focusNode, reduceMotion: true),
      );
      focusNode.requestFocus();
      await tester.pump();
      tester.state<ScrollableState>(_scrollable).position.jumpTo(0);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      final rows = tester.getRect(_rows);
      final last = tester.getRect(_tags.last);
      expect(last.top, greaterThanOrEqualTo(rows.top - _tolerance));
      expect(last.bottom, lessThanOrEqualTo(rows.bottom + _tolerance));
    });

    testWidgets("small field's tag rows stand 8 px apart", (tester) async {
      await _pump(tester, _field(value: _values(14), size: WidgetSize.small));
      final runs = _runs(tester);
      expect(runs.length, greaterThanOrEqualTo(2));
      expect(runs[1].top - runs[0].bottom, closeTo(8, _tolerance));
      final tag = tester.getRect(_tags.first);
      expect(tag.height, closeTo(16, _tolerance));
      expect(runs[1].top - runs[0].top, closeTo(24, _tolerance));
    });

    testWidgets('a long tag keeps one line with an ellipsis and reads its '
        'full value', (tester) async {
      final handle = tester.ensureSemantics();
      final long = '${'a' * 20}@${'longdomain' * 8}.example.com';
      await _pump(tester, _field(value: [long, 'b']));
      final tag = _tags.first;
      final text = find.descendant(of: tag, matching: find.byType(Text));
      expect(tester.takeException(), isNull);
      final paragraph = tester.renderObject<RenderParagraph>(text.first);
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(tester.getSize(tag).width, lessThanOrEqualTo(_parentWidth));
      expect(tester.getSize(_tags.first).height, lessThan(30));
      expect(find.bySemanticsLabel(long), findsWidgets);
      handle.dispose();
    });
  });

  group('StratumTagInput scrollbar and focus', () {
    for (final (look, platform) in const [
      (StratumScrollbarLook.macOs, TargetPlatform.macOS),
      (StratumScrollbarLook.windows, TargetPlatform.windows),
    ]) {
      testWidgets(
        'pointer and drag: a mouse on the ${look.name} bar of a focused field '
        'scrolls and keeps focus, selection, and value',
        (tester) async {
          final focusNode = FocusNode();
          addTearDown(focusNode.dispose);
          await tester.pumpWidget(
            TapRegionSurface(
              child: ColoredBox(
                color: const Color(0x00000000),
                child: _host(
                  desktop: true,
                  platform: platform,
                  scrollbar: StratumScrollbarStyle(
                    look: look,
                    visibility: StratumScrollbarVisibility.always,
                  ),
                  StratumTagInput(
                    label: 'Emails',
                    value: _values(40),
                    maxLines: 6,
                    focusNode: focusNode,
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          );
          await tester.enterText(_input, 'draft');
          final controller = tester.widget<EditableText>(_input).controller;
          const selection = TextSelection(baseOffset: 0, extentOffset: 4);
          controller.selection = selection;
          await tester.pumpAndSettle();
          Future<void> press(Offset at, {Offset by = Offset.zero}) async {
            tester.state<ScrollableState>(_scrollable).position.jumpTo(0);
            await tester.pumpAndSettle();
            final mouse = await tester.startGesture(
              at,
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump(const Duration(milliseconds: 200));
            // The first move passes the drag slop; the second one drags.
            await mouse.moveBy(by);
            await mouse.moveBy(by);
            await mouse.up();
            await mouse.removePointer();
            await tester.pumpAndSettle();

            expect(focusNode.hasFocus, isTrue);
            expect(controller.selection, selection);
            expect(controller.text, 'draft');
            expect(_offset(tester), greaterThan(0));
          }

          final rows = tester.getRect(_rows);
          final metrics = StratumScrollbarMetrics.of(look);
          final x = rows.right - metrics.barThickness / 2;
          final end = metrics.mainPadding + metrics.buttonLength;

          await press(Offset(x, rows.bottom - end - 2));
          await press(Offset(x, rows.top + end + 4), by: const Offset(0, 20));
          if (metrics.buttonLength > 0) {
            await press(Offset(x, rows.bottom - metrics.buttonLength / 2));
          }

          await tester.tapAt(const Offset(1, 1), kind: PointerDeviceKind.mouse);
          await tester.pumpAndSettle();
          expect(focusNode.hasFocus, isFalse);
        },
        variant: TargetPlatformVariant.only(platform),
      );

      testWidgets(
        'pointer and drag: a mouse on the ${look.name} bar of an unfocused '
        'field scrolls the rows and takes no focus',
        (tester) async {
          final focusNode = FocusNode();
          addTearDown(focusNode.dispose);
          await tester.pumpWidget(
            _host(
              desktop: true,
              platform: platform,
              scrollbar: StratumScrollbarStyle(
                look: look,
                visibility: StratumScrollbarVisibility.always,
              ),
              StratumTagInput(
                label: 'Emails',
                value: _values(40),
                maxLines: 6,
                focusNode: focusNode,
                onChanged: (_) {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          tester.state<ScrollableState>(_scrollable).position.jumpTo(0);
          await tester.pumpAndSettle();
          final rows = tester.getRect(_rows);
          final metrics = StratumScrollbarMetrics.of(look);
          final end = metrics.mainPadding + metrics.buttonLength;

          await tester.tapAt(
            Offset(
              rows.right - metrics.barThickness / 2,
              rows.bottom - end - 2,
            ),
            kind: PointerDeviceKind.mouse,
          );
          await tester.pumpAndSettle();

          expect(_offset(tester), greaterThan(0));
          expect(focusNode.hasFocus, isFalse);
        },
        variant: TargetPlatformVariant.only(platform),
      );
    }
  });

  group('StratumTagInput room around the rows', () {
    /// A field taller than its one row, which leaves room around it.
    Widget tallField({FocusNode? focusNode}) => _host(
      desktop: true,
      StratumTagInput(
        label: 'Emails',
        customHeight: 80,
        focusNode: focusNode,
        onChanged: (_) {},
      ),
    );

    testWidgets('a click above or below the rows focuses the field', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(tester, tallField(focusNode: focusNode));
      final rows = tester.getRect(_rows);

      for (final y in [rows.top - 2, rows.bottom + 2]) {
        focusNode.unfocus();
        await tester.pumpAndSettle();
        await tester.tapAt(
          Offset(rows.center.dx, y),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();

        expect(focusNode.hasFocus, isTrue);
      }
    });

    testWidgets('a double click across the top edge of the rows selects the '
        'typed word', (tester) async {
      await _pump(tester, tallField());
      await tester.enterText(_input, 'draft');
      await tester.pumpAndSettle();
      final edge = Offset(
        tester.getRect(_input).left + 5,
        tester.getRect(_rows).top,
      );

      await tester.tapAt(
        edge - const Offset(0, 1),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(
        edge + const Offset(0, 1),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<EditableText>(_input).controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
    });
  });

  group('StratumTagInput disabled scrollbar', () {
    /// The colors with some opacity that the rows' scrollbar painter draws,
    /// thumb, track, and track edge, apart from what the rows paint under it.
    List<Color> barInk(WidgetTester tester) {
      final bar = find
          .descendant(
            of: _rows,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.foregroundPainter is ScrollbarPainter,
            ),
          )
          .first;
      final painter = tester.widget<CustomPaint>(bar).foregroundPainter!;
      final size = tester.getSize(bar);
      final ink = <Color>[];
      final pattern = paints
        ..something((method, arguments) {
          for (final paint in arguments.whereType<Paint>()) {
            if (paint.color.a > 0) ink.add(paint.color);
          }
          return false;
        });
      (pattern as Matcher).matches(
        (PaintingContext context, Offset offset) =>
            painter.paint(context.canvas, size),
        {},
      );
      return ink;
    }

    testWidgets('disabled: an app-wide Windows look paints no scrollbar part, '
        'which an enabled field paints', (tester) async {
      Future<void> pumpField({required bool disabled}) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          _host(
            scrollbar: const StratumScrollbarStyle(
              look: StratumScrollbarLook.windows,
              visibility: StratumScrollbarVisibility.always,
            ),
            StratumTagInput(
              label: 'Emails',
              value: _values(40),
              disabled: disabled,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpField(disabled: false);
      expect(barInk(tester), isNotEmpty);
      expect(windowsArrowPainters, findsNWidgets(2));

      await pumpField(disabled: true);
      expect(barInk(tester), isEmpty);
      expect(windowsArrowPainters, findsNothing);
    });

    for (final look in StratumScrollbarLook.values) {
      testWidgets('mouse cursor: where the ${look.name} bar was, a disabled '
          'field shows the forbidden cursor and a press or a drag moves '
          'nothing', (tester) async {
        final value = _values(40);
        Widget host({required bool disabled}) => withCursorSentinel(
          _host(
            desktop: true,
            scrollbar: StratumScrollbarStyle(
              look: look,
              visibility: StratumScrollbarVisibility.always,
            ),
            StratumTagInput(
              label: 'Emails',
              value: value,
              maxLines: 6,
              disabled: disabled,
              onChanged: (_) {},
            ),
          ),
        );
        Future<void> press(Offset at, {Offset by = Offset.zero}) async {
          final mouse = await tester.startGesture(
            at,
            kind: PointerDeviceKind.mouse,
          );
          await tester.pump(const Duration(milliseconds: 200));
          // The first move passes the drag slop; the second one drags.
          await mouse.moveBy(by);
          await mouse.moveBy(by);
          await mouse.up();
          await mouse.removePointer();
          await tester.pumpAndSettle();
        }

        await tester.pumpWidget(host(disabled: false));
        await tester.pumpAndSettle();
        final rows = tester.getRect(_rows);
        final metrics = StratumScrollbarMetrics.of(look);
        final x = rows.right - metrics.barThickness / 2;
        final end = metrics.mainPadding + metrics.buttonLength;
        final thumb = Offset(x, rows.top + end + 4);
        final strip = [
          thumb,
          Offset(x, rows.bottom - end - 2),
          if (metrics.buttonLength > 0) ...[
            Offset(x, rows.top + metrics.buttonLength / 2),
            Offset(x, rows.bottom - metrics.buttonLength / 2),
          ],
        ];
        for (final at in strip) {
          expect(await cursorAt(tester, at), SystemMouseCursors.basic);
        }
        await press(thumb, by: const Offset(0, 20));
        expect(_offset(tester), greaterThan(0));
        tester.state<ScrollableState>(_scrollable).position.jumpTo(0);

        await tester.pumpWidget(host(disabled: true));
        await tester.pumpAndSettle();
        for (final at in strip) {
          expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
          await press(at);
        }
        await press(thumb, by: const Offset(0, 20));

        expect(_offset(tester), 0);
      });
    }
  });

  group('StratumTagInput scrolled padding', () {
    /// Forty tags and one that fills a whole row, so the end of a full row is
    /// where a scrollbar would cover a tag.
    List<String> many() => [..._values(40), 'w' * 120];

    Future<void> scrollTo(WidgetTester tester, double offset) async {
      tester.state<ScrollableState>(_scrollable).position.jumpTo(offset);
      await tester.pump();
    }

    testWidgets('padding scrolls away: at the top the first row sits one '
        'padding below the box edge, at the end the last row one padding '
        'above it', (tester) async {
      await _pump(tester, _field(value: many(), desktop: true));
      final padding = _padding(tester);
      expect(padding.vertical, greaterThan(0));
      final rows = tester.getRect(_rows);

      expect(
        _runs(tester).first.top - rows.top,
        closeTo(padding.top, _tolerance),
      );

      await scrollTo(tester, _extent(tester));

      expect(
        rows.bottom - _runs(tester).last.bottom,
        closeTo(padding.bottom, _tolerance),
      );
    });

    testWidgets('the rows clip at the box edge, an outline border drawn '
        'outside leaving no fixed padding band', (tester) async {
      await _pump(tester, _field(value: many(), desktop: true));
      final box = tester.getRect(_box);
      final rows = tester.getRect(_rows);
      const border = 0.0;

      expect(rows.top - box.top, closeTo(border, _tolerance));
      expect(box.bottom - rows.bottom, closeTo(border, _tolerance));

      await scrollTo(tester, 10);

      final cut = _tagRects().where(
        (tag) => tag.top < rows.top && tag.bottom > rows.top,
      );
      expect(cut, isNotEmpty, reason: 'a tag runs under the box inner edge');
    });

    Future<Rect> showThumb(WidgetTester tester) async {
      unawaited(
        tester
            .state<ScrollableState>(_scrollable)
            .position
            .animateTo(
              200,
              duration: const Duration(milliseconds: 100),
              curve: Curves.linear,
            ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 150));

      final bar = find
          .descendant(
            of: _rows,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.foregroundPainter is ScrollbarPainter,
            ),
          )
          .first;
      // The bar paints over the rows, so its thumb is the last rounded rect.
      RRect? thumb;
      final pattern = paints
        ..everything((method, arguments) {
          if (method == #drawRRect && (arguments[1] as Paint).color.a > 0) {
            thumb = arguments[0] as RRect;
          }
          return true;
        });
      expect(
        (pattern as Matcher).matches(tester.renderObject(bar), {}),
        isTrue,
      );
      expect(thumb, isNotNull, reason: 'the bar shows a thumb after a scroll');
      return thumb!.outerRect.shift(tester.getTopLeft(bar));
    }

    for (final look in StratumScrollbarLook.values) {
      testWidgets('the ${look.name} scrollbar draws at the box edge and covers '
          'no tag', (tester) async {
        await _pump(
          tester,
          _field(
            value: many(),
            desktop: true,
            scrollbar: StratumScrollbarStyle(look: look),
          ),
        );
        final rows = tester.getRect(_rows);
        final strip = Rect.fromLTRB(
          rows.right - StratumScrollbarMetrics.of(look).barThickness,
          rows.top,
          rows.right,
          rows.bottom,
        );
        final thumbRect = await showThumb(tester);

        expect(
          strip.inflate(0.01).expandToInclude(thumbRect),
          strip.inflate(0.01),
          reason: 'the thumb stays in the strip at the end edge',
        );
        for (final (i, tag) in _tagRects().indexed) {
          expect(tag.overlaps(strip), isFalse, reason: 'tag $i under the bar');
          expect(tag.overlaps(thumbRect), isFalse);
        }
      });
    }

    for (final (look, size) in [
      for (final look in StratumScrollbarLook.values)
        for (final size in [
          WidgetSize.large,
          WidgetSize.medium,
          WidgetSize.small,
        ])
          (look, size),
    ]) {
      testWidgets('a press near the end of a row-wide tag removes it beside a '
          'shown ${look.name} bar at ${size.name}', (tester) async {
        final value = ['w' * 120, ..._values(40)];
        List<String>? changed;
        await _pump(
          tester,
          _host(
            scrollbar: StratumScrollbarStyle(
              look: look,
              visibility: StratumScrollbarVisibility.always,
            ),
            StratumTagInput(
              label: 'Emails',
              value: value,
              size: size,
              onChanged: (next) => changed = next,
            ),
          ),
        );
        final tag = tester.getRect(_tags.first);

        await tester.tapAt(tag.centerRight - const Offset(6, 0));
        await tester.pumpAndSettle();

        expect(changed, value.skip(1));
      });

      for (final direction in TextDirection.values) {
        testWidgets('the ${look.name} bar meets the box end edge with no right '
            'item and short tags that leave each row short of the width at '
            '${size.name} $direction', (tester) async {
          await _pump(
            tester,
            _field(
              value: _values(40),
              desktop: true,
              size: size,
              textDirection: direction,
              scrollbar: StratumScrollbarStyle(look: look),
            ),
          );
          final box = tester.getRect(_box);
          const border = 0.0;
          final thumbRect = await showThumb(tester);
          // The thumb stands the bar's cross padding in from the bar's edge.
          final gap = StratumScrollbarMetrics.of(look).crossPadding;

          if (direction == TextDirection.ltr) {
            expect(
              thumbRect.right + gap,
              closeTo(box.right - border, _tolerance),
            );
          } else {
            expect(
              thumbRect.left - gap,
              closeTo(box.left + border, _tolerance),
            );
          }
          for (final tag in _tagRects()) {
            expect(tag.overlaps(thumbRect), isFalse);
          }
        });
      }
    }
  });
}
