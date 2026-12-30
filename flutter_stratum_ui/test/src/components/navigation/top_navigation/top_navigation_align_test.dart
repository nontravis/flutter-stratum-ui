import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _width = 380.0;
const _rowInset = 8.0;
const _reportPrefix = 'StratumTopNavigation: ';
const _title = 'Settings';
const _longTitle = 'A very long page title for the settings area of the app';
const _tolerance = 0.01;

void _noop() {}

Widget _box(String name, double width) =>
    SizedBox(key: Key(name), width: width, height: 40);

StratumTopNavigation _base({
  StratumTopNavigationAlign align = StratumTopNavigationAlign.center,
  double left = 40,
  double center = 100,
  double right = 120,
  bool fullWidth = true,
}) => StratumTopNavigation(
  windowSize: WindowSize.mobile,
  fullWidth: fullWidth,
  align: align,
  left: _box('left', left),
  center: _box('center', center),
  right: _box('right', right),
);

StratumTopNavigation _titled({
  StratumTopNavigationAlign align = StratumTopNavigationAlign.center,
  String title = _title,
  Widget? right,
  WindowSize window = WindowSize.mobile,
}) => StratumTopNavigation(
  windowSize: window,
  type: StratumTopNavigationType.title,
  fullWidth: true,
  align: align,
  title: title,
  onBack: _noop,
  icon: const Icon(Icons.home, key: Key('icon')),
  badge: const StratumBadge(label: 'Beta'),
  infoButton: _box('info', 40),
  closeButton: const StratumCloseButton(
    semanticLabel: 'Close',
    onPressed: _noop,
  ),
  right: right,
);

Future<void> _pump(
  WidgetTester tester,
  Widget bar, {
  double width = _width,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: themedHost(bar, textDirection: textDirection),
    ),
  );
}

Rect _rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(Key(key)));

/// The icon frame start to the end of the padding after the info control.
Rect _titleBlock(WidgetTester tester, String title) {
  final icon = _rect(tester, 'icon');
  final info = _rect(tester, 'info');
  return Rect.fromLTRB(icon.left - 6, 0, info.right + 10, 0);
}

List<String> _captureReports() {
  final reports = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    if (message.startsWith(_reportPrefix)) {
      reports.add(message);
    } else {
      previous?.call(details);
    }
  };
  addTearDown(() => FlutterError.onError = previous);
  return reports;
}

void main() {
  group('StratumTopNavigation align center, base type', () {
    testWidgets('the center sits in the middle of the bar at its own width, '
        'whatever the two sides hold', (tester) async {
      for (final fullWidth in [true, false]) {
        await _pump(tester, _base(fullWidth: fullWidth));

        expect(
          _rect(tester, 'center').center.dx,
          closeTo(_width / 2, _tolerance),
        );
        expect(_rect(tester, 'center').width, 100);
        expect(_rect(tester, 'left').left, _rowInset);
        expect(_rect(tester, 'right').right, _width - _rowInset);
      }
    });

    testWidgets('a center the wider side reaches into moves off just enough '
        'to clear it', (tester) async {
      await _pump(tester, _base(right: 200));

      expect(_rect(tester, 'center').width, 100);
      expect(_rect(tester, 'center').right, _rect(tester, 'right').left);

      await _pump(tester, _base(left: 200, right: 40));

      expect(_rect(tester, 'center').left, _rect(tester, 'left').right);
    });

    testWidgets('with no place left the parts give up room as they do at the '
        'start align', (tester) async {
      for (final (left, center, right) in [
        (100.0, 200.0, 120.0),
        (200.0, 100.0, 220.0),
        (300.0, 100.0, 220.0),
      ]) {
        final widths = <List<double>>[];
        for (final align in StratumTopNavigationAlign.values) {
          await _pump(
            tester,
            _base(align: align, left: left, center: center, right: right),
          );
          widths.add([
            for (final key in ['left', 'right']) _rect(tester, key).width,
          ]);
        }

        expect(widths.last, widths.first, reason: '$left $center $right');
      }
    });
  });

  group('StratumTopNavigation align center, title type', () {
    testWidgets('the icon, title, badge, and info control sit together in the '
        'middle of the bar, with back at the start', (tester) async {
      await _pump(tester, _titled());

      final block = _titleBlock(tester, _title);
      expect(block.center.dx, closeTo(_width / 2, _tolerance));
      expect(tester.getRect(find.byType(StratumBackButton)).left, _rowInset);
      expect(
        tester.getRect(find.text(_title)).left - _rect(tester, 'icon').right,
        closeTo(12, _tolerance),
      );
      expect(
        tester.getRect(find.byType(StratumCloseButton)).right,
        _width - _rowInset,
      );
    });

    testWidgets('a long title is cut only once it fills all the room between '
        'the two sides', (tester) async {
      await _pump(tester, _titled(title: _longTitle));

      final block = _titleBlock(tester, _longTitle);
      expect(
        block.left,
        closeTo(
          tester.getRect(find.byType(StratumBackButton)).right,
          _tolerance,
        ),
      );
      expect(
        block.right,
        closeTo(
          tester.getRect(find.byType(StratumCloseButton)).left,
          _tolerance,
        ),
      );
    });

    testWidgets('the title keeps the width and floor it has at the start '
        'align, down to a 320 px phone at double text size', (tester) async {
      for (final width in [320.0, 380.0, 420.0]) {
        for (final scale in [1.0, 2.0]) {
          for (final rightWidth in [0.0, 120.0]) {
            final widths = <double>[];
            for (final align in StratumTopNavigationAlign.values) {
              await _pump(
                tester,
                _titled(
                  align: align,
                  title: _longTitle,
                  right: _box('right', rightWidth),
                ),
                width: width,
                textScale: scale,
              );
              widths.add(tester.getSize(find.text(_longTitle)).width);
              expect(tester.takeException(), isNull);
            }

            expect(
              widths.last,
              closeTo(widths.first, _tolerance),
              reason: '$width x$scale right $rightWidth',
            );
          }
        }
      }
    });

    testWidgets('a right slot wider than the row leaves the title its floor, '
        'and a right slot that can shrink does so first', (tester) async {
      for (final right in [
        _box('right', 320),
        const Text('Right slot caption words that wrap', key: Key('right')),
      ]) {
        final widths = <double>[];
        for (final align in StratumTopNavigationAlign.values) {
          await _pump(
            tester,
            _titled(align: align, title: _longTitle, right: right),
            width: 320,
          );
          widths.add(tester.getSize(find.text(_longTitle)).width);
        }

        expect(widths.last, closeTo(widths.first, _tolerance));
        final title = tester.getRect(find.text(_longTitle));
        expect(
          title.left,
          greaterThanOrEqualTo(
            tester.getRect(find.byType(StratumBackButton)).right,
          ),
        );
        expect(title.right, lessThanOrEqualTo(_rect(tester, 'right').left));
      }
    });

    testWidgets('a centered bar with no title shrinks the right slot first and '
        'keeps the icon whole', (tester) async {
      await _pump(
        tester,
        StratumTopNavigation(
          windowSize: WindowSize.mobile,
          type: StratumTopNavigationType.title,
          align: StratumTopNavigationAlign.center,
          icon: const Icon(Icons.home, key: Key('icon')),
          infoButton: _box('info', 100),
          right: _box('right', 300),
        ),
      );

      expect(_rect(tester, 'icon').width, 24);
      expect(_rect(tester, 'icon').left, greaterThanOrEqualTo(_rowInset));
      expect(
        _rect(tester, 'info').right,
        lessThanOrEqualTo(_rect(tester, 'right').left),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the one title stays a heading of one line with an ellipsis, '
        'and reads and takes focus between back and close', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: _titled(title: _longTitle),
            ),
          ),
        ),
      );

      expect(find.text(_longTitle), findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(_longTitle),
      );
      expect(paragraph.maxLines, 1);
      expect(paragraph.overflow, TextOverflow.ellipsis);
      expect(
        tester.getSemantics(find.text(_longTitle)).flagsCollection.isHeader,
        isTrue,
      );
      expect([
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty) node.label,
      ], containsAllInOrder(['Back', _longTitle, 'Close']));

      final stops = <Type>[];
      for (var stop = 0; stop < 2; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final context = FocusManager.instance.primaryFocus!.context!;
        stops.add(
          context.findAncestorWidgetOfExactType<StratumCloseButton>() == null
              ? StratumBackButton
              : StratumCloseButton,
        );
      }
      expect(stops, [StratumBackButton, StratumCloseButton]);
      semantics.dispose();
    });

    testWidgets('right to left swaps the sides and keeps the title block in '
        'the middle', (tester) async {
      await _pump(tester, _titled(), textDirection: TextDirection.rtl);

      expect(
        tester.getRect(find.byType(StratumBackButton)).right,
        _width - _rowInset,
      );
      expect(tester.getRect(find.byType(StratumCloseButton)).left, _rowInset);
      final icon = _rect(tester, 'icon');
      final info = _rect(tester, 'info');
      expect((icon.right + 6 + info.left - 10) / 2, _width / 2);
    });

    testWidgets('draws no sort or filter button and names both', (
      tester,
    ) async {
      final reports = _captureReports();
      await _pump(
        tester,
        const StratumTopNavigation(
          windowSize: WindowSize.mobile,
          type: StratumTopNavigationType.title,
          align: StratumTopNavigationAlign.center,
          title: _title,
          sortButton: StratumSortButton(
            semanticLabel: 'Sort',
            onPressed: _noop,
          ),
          filterButton: StratumFilterButton(
            semanticLabel: 'Filter',
            onPressed: _noop,
          ),
        ),
      );

      expect(find.byType(StratumSortButton), findsNothing);
      expect(find.byType(StratumFilterButton), findsNothing);
      expect(reports.single, contains('sortButton is not drawn'));
      expect(reports.single, contains('filterButton is not drawn'));
    });
  });

  testWidgets('a look with no drawn center align takes the start align and '
      'names the combination', (tester) async {
    for (final (window, type, position, name) in [
      (
        WindowSize.desktop,
        StratumTopNavigationType.title,
        StratumTopNavigationPosition.normal,
        'desktop title',
      ),
      (
        WindowSize.desktop,
        StratumTopNavigationType.title,
        StratumTopNavigationPosition.rightSide,
        'desktop title at the right side',
      ),
      (
        WindowSize.mobile,
        StratumTopNavigationType.brand,
        StratumTopNavigationPosition.normal,
        'mobile brand',
      ),
      (
        WindowSize.mobile,
        StratumTopNavigationType.search,
        StratumTopNavigationPosition.normal,
        'mobile search',
      ),
    ]) {
      final reports = _captureReports();
      final lefts = <double>[];
      for (final align in StratumTopNavigationAlign.values) {
        await _pump(
          tester,
          StratumTopNavigation(
            windowSize: window,
            type: type,
            position: position,
            align: align,
            title: type == StratumTopNavigationType.search ? null : _title,
            onBack: type == StratumTopNavigationType.brand ? null : _noop,
          ),
          width: 900,
        );
        lefts.add(
          type == StratumTopNavigationType.search
              ? 0
              : tester.getTopLeft(find.text(_title)).dx,
        );
      }

      expect(lefts.last, lefts.first, reason: name);
      expect(reports.where((report) => report.contains('align center')), [
        contains('A $name bar with align center is not drawn'),
      ], reason: name);
    }
  });

  testWidgets('a switch of align and a resize keep the state and focus of the '
      'controls the app passes', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    Widget bar(StratumTopNavigationAlign align, WindowSize window) =>
        StratumTopNavigation(
          windowSize: window,
          type: StratumTopNavigationType.title,
          align: align,
          title: _title,
          infoButton: const _Counter(key: Key('info')),
          right: Focus(focusNode: focus, child: _box('right', 40)),
        );
    await _pump(
      tester,
      bar(StratumTopNavigationAlign.start, WindowSize.mobile),
    );
    final info = tester.state(find.byType(_Counter));
    focus.requestFocus();
    await tester.pump();

    for (final (align, window) in [
      (StratumTopNavigationAlign.center, WindowSize.mobile),
      (StratumTopNavigationAlign.center, WindowSize.desktop),
      (StratumTopNavigationAlign.center, WindowSize.mobile),
      (StratumTopNavigationAlign.start, WindowSize.mobile),
    ]) {
      final reports = _captureReports();
      await _pump(tester, bar(align, window));
      reports.clear();

      expect(tester.state(find.byType(_Counter)), same(info));
      expect(focus.hasPrimaryFocus, isTrue, reason: '$align $window');
    }
  });
}

class _Counter extends StatefulWidget {
  const new({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 40);
}
