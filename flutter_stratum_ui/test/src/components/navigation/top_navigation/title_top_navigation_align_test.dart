import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'top_navigation_harness.dart';

const _width = 380.0;

const _rowInset = 8.0;

Widget _box(String name, double width) =>
    SizedBox(key: Key(name), width: width, height: 40);

StratumTitleTopNavigation _titled({
  StratumTopNavigationAlign align = StratumTopNavigationAlign.center,
  String title = pageTitle,
  Widget? right,
  WindowSize window = WindowSize.mobile,
}) => StratumTitleTopNavigation(
  windowSize: window,
  fullWidth: true,
  align: align,
  title: title,
  onBack: noop,
  icon: const Icon(Icons.home, key: Key('icon')),
  badge: const StratumBadge(label: 'Beta'),
  infoButton: _box('info', 40),
  actions: StratumTopNavigationActions(
    closeButton: const StratumCloseButton(
      semanticLabel: 'Close',
      onPressed: noop,
    ),
    right: right,
  ),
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

class _Counter extends StatefulWidget {
  const new({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 40);
}

void main() {
  group('StratumTitleTopNavigation align center, title type', () {
    testWidgets('the icon, title, badge, and info control sit together in the '
        'middle of the bar, with back at the start', (tester) async {
      await _pump(tester, _titled());

      final block = _titleBlock(tester, pageTitle);
      expect(block.center.dx, closeTo(_width / 2, layoutTolerance));
      expect(tester.getRect(find.byType(StratumBackButton)).left, _rowInset);
      expect(
        tester.getRect(find.text(pageTitle)).left - _rect(tester, 'icon').right,
        closeTo(12, layoutTolerance),
      );
      expect(
        tester.getRect(find.byType(StratumCloseButton)).right,
        _width - _rowInset,
      );
    });

    testWidgets('a long title is cut only once it fills all the room between '
        'the two sides', (tester) async {
      await _pump(tester, _titled(title: longPageTitle));

      final block = _titleBlock(tester, longPageTitle);
      expect(
        block.left,
        closeTo(
          tester.getRect(find.byType(StratumBackButton)).right,
          layoutTolerance,
        ),
      );
      expect(
        block.right,
        closeTo(
          tester.getRect(find.byType(StratumCloseButton)).left,
          layoutTolerance,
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
                  title: longPageTitle,
                  right: _box('right', rightWidth),
                ),
                width: width,
                textScale: scale,
              );
              widths.add(tester.getSize(find.text(longPageTitle)).width);
              expect(tester.takeException(), isNull);
            }

            expect(
              widths.last,
              closeTo(widths.first, layoutTolerance),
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
            _titled(align: align, title: longPageTitle, right: right),
            width: 320,
          );
          widths.add(tester.getSize(find.text(longPageTitle)).width);
        }

        expect(widths.last, closeTo(widths.first, layoutTolerance));
        final title = tester.getRect(find.text(longPageTitle));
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
        StratumTitleTopNavigation(
          windowSize: WindowSize.mobile,
          align: StratumTopNavigationAlign.center,
          icon: const Icon(Icons.home, key: Key('icon')),
          infoButton: _box('info', 100),
          actions: StratumTopNavigationActions(right: _box('right', 300)),
        ),
      );

      expect(_rect(tester, 'icon').width, 24);
      expect(_rect(tester, 'icon').left, greaterThanOrEqualTo(_rowInset));
      expect(_rect(tester, 'info').width, 100);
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
              child: _titled(title: longPageTitle),
            ),
          ),
        ),
      );

      expect(find.text(longPageTitle), findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(longPageTitle),
      );
      expect(paragraph.maxLines, 1);
      expect(paragraph.overflow, TextOverflow.ellipsis);
      expect(
        tester.getSemantics(find.text(longPageTitle)).flagsCollection.isHeader,
        isTrue,
      );
      expect([
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty) node.label,
      ], containsAllInOrder(['Back', longPageTitle, 'Close']));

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
      final reports = titleReports();
      await _pump(
        tester,
        const StratumTitleTopNavigation(
          windowSize: WindowSize.mobile,
          align: StratumTopNavigationAlign.center,
          title: pageTitle,
          actions: StratumTopNavigationActions(
            sortButton: StratumSortButton(
              semanticLabel: 'Sort',
              onPressed: noop,
            ),
            filterButton: StratumFilterButton(
              semanticLabel: 'Filter',
              onPressed: noop,
            ),
          ),
        ),
      );

      expect(find.byType(StratumSortButton), findsNothing);
      expect(find.byType(StratumFilterButton), findsNothing);
      expect(reports.single, contains('sortButton is not shown'));
      expect(reports.single, contains('filterButton is not shown'));
    });
  });

  testWidgets('a desktop title bar takes the start align with no report', (
    tester,
  ) async {
    for (final position in StratumTopNavigationPosition.values) {
      final reports = titleReports();
      final lefts = <double>[];
      for (final align in StratumTopNavigationAlign.values) {
        await _pump(
          tester,
          StratumTitleTopNavigation(
            windowSize: WindowSize.desktop,
            position: position,
            align: align,
            title: pageTitle,
            onBack: noop,
          ),
          width: 900,
        );
        lefts.add(tester.getTopLeft(find.text(pageTitle)).dx);
      }

      expect(lefts.last, lefts.first, reason: position.name);
      expect(reports, isEmpty, reason: position.name);
    }
  });

  testWidgets('a switch of align and a resize keep the state and focus of the '
      'controls the app passes', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    Widget bar(StratumTopNavigationAlign align, WindowSize window) =>
        StratumTitleTopNavigation(
          windowSize: window,
          align: align,
          title: pageTitle,
          infoButton: const _Counter(key: Key('info')),
          actions: StratumTopNavigationActions(
            right: Focus(focusNode: focus, child: _box('right', 40)),
          ),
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
      final reports = titleReports();
      await _pump(tester, bar(align, window));
      reports.clear();

      expect(tester.state(find.byType(_Counter)), same(info));
      expect(focus.hasPrimaryFocus, isTrue, reason: '$align $window');
    }
  });

  for (final width in const [320.0, 360.0]) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'a centered title takes all the room between the two sides on a '
        '${width.toInt()} px phone with ${direction.name} text',
        (tester) async {
          await _pump(
            tester,
            const StratumTitleTopNavigation(
              windowSize: WindowSize.mobile,
              fullWidth: true,
              align: StratumTopNavigationAlign.center,
              title: longPageTitle,
              onBack: noop,
              actions: StratumTopNavigationActions(
                right: SizedBox(key: Key('right'), width: 40, height: 40),
              ),
            ),
            width: width,
            textDirection: direction,
          );

          final back = tester.getRect(find.byType(StratumBackButton));
          final right = _rect(tester, 'right');
          final title = tester.getRect(find.text(longPageTitle));
          // The title keeps the inset every centered cluster has.
          final inset = StratumTheme.of(
            tester.element(find.text(longPageTitle)),
          ).space.xs;
          final isLtr = direction == TextDirection.ltr;
          expect(
            isLtr ? title.left - back.right : back.left - title.right,
            closeTo(inset, layoutTolerance),
          );
          expect(
            isLtr ? right.left - title.right : title.left - right.right,
            closeTo(inset, layoutTolerance),
          );
          expect(title.width, greaterThan(160));
        },
      );
    }
  }
}
