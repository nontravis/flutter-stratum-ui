import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/assertion_matchers.dart';
import '../fakes/fake_stratum_theme.dart';

const _children = [
  SizedBox(key: ValueKey(0), height: 40),
  SizedBox(key: ValueKey(1), height: 40),
  SizedBox(key: ValueKey(2), height: 40),
];

int get _childCount => 3;

Widget _sized(Widget child) {
  return SizedBox(width: 200, height: 300, child: child);
}

/// [MaterialScrollBehavior] reads the platform from [Theme], and the
/// fallback theme keeps the platform of the first test, so desktop cases
/// set it here.
Widget _macOSTheme(Widget child) {
  return Theme(
    data: ThemeData(platform: TargetPlatform.macOS),
    child: child,
  );
}

void main() {
  group('CustomScrollViewLayout', () {
    testWidgets('builds children in one SliverList and counts them', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_sized(const CustomScrollViewLayout(children: _children))),
      );

      expect(find.byType(SliverList), findsOneWidget);
      expect(find.byKey(const ValueKey(2)), findsOneWidget);
      final view = tester.widget<CustomScrollView>(
        find.byType(CustomScrollView),
      );
      expect(view.semanticChildCount, 3);
      expect(find.byType(AnimatedStyledBox), findsNothing);
    });

    testWidgets('turns style padding into a SliverPadding', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _sized(
            const CustomScrollViewLayout(
              style: WidgetStyle(padding: EdgeInsets.all(16)),
              children: _children,
            ),
          ),
        ),
      );

      final padding = tester.widget<SliverPadding>(find.byType(SliverPadding));
      expect(padding.padding, const EdgeInsets.all(16));
      final box = tester.widget<AnimatedStyledBox>(
        find.byType(AnimatedStyledBox),
      );
      expect(box.style?.padding, isNull);
    });

    testWidgets('passes slivers through', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _sized(
            const CustomScrollViewLayout(
              slivers: [SliverToBoxAdapter(child: SizedBox(height: 40))],
            ),
          ),
        ),
      );

      expect(find.byType(SliverToBoxAdapter), findsOneWidget);
      final view = tester.widget<CustomScrollView>(
        find.byType(CustomScrollView),
      );
      expect(view.semanticChildCount, isNull);
    });

    testWidgets('counts the items of its slivers for a screen reader', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _sized(
            const CustomScrollViewLayout(
              semanticChildCount: 7,
              slivers: [SliverToBoxAdapter(child: SizedBox(height: 40))],
            ),
          ),
        ),
      );

      final view = tester.widget<CustomScrollView>(
        find.byType(CustomScrollView),
      );
      expect(view.semanticChildCount, 7);
    });

    test('asserts that children take no semanticChildCount', () {
      expect(
        () => CustomScrollViewLayout(
          semanticChildCount: _childCount,
          children: _children,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('asserts that slivers take no style padding', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _sized(
            const CustomScrollViewLayout(
              style: WidgetStyle(padding: EdgeInsets.all(16)),
              slivers: [SliverToBoxAdapter(child: SizedBox(height: 40))],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('asserts that slivers take no style padding '
        'from an .at() override at the window size', (tester) async {
      tester.view
        ..physicalSize = const Size(1300, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WindowSizeScope(
          child: themedHost(
            _sized(
              CustomScrollViewLayout(
                style: const WidgetStyle().at(
                  desktop: const WidgetStyle(padding: EdgeInsets.all(16)),
                ),
                slivers: const [
                  SliverToBoxAdapter(child: SizedBox(height: 40)),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isAssertionError);
    });

    test('an empty semanticsLabel asserts in debug builds', () {
      expect(
        () => CustomScrollViewLayout(semanticsLabel: '', children: const []),
        throwsAssertionNaming('CustomScrollViewLayout.semanticsLabel'),
      );
    });

    test('asserts exactly one of slivers and children', () {
      expect(CustomScrollViewLayout.new, throwsAssertionError);
      expect(
        () => CustomScrollViewLayout(slivers: const [], children: const []),
        throwsAssertionError,
      );
    });

    testWidgets('hides the scrollbar when showScrollbar is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _macOSTheme(
            _sized(
              const CustomScrollViewLayout(
                showScrollbar: false,
                children: _children,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Scrollbar), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('draws the Stratum scrollbar by default', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _macOSTheme(
            _sized(const CustomScrollViewLayout(children: _children)),
          ),
        ),
      );

      expect(find.byType(StratumScrollbar), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}
