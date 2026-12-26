import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/themes/behavior/scroll_behavior.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';

const _width = 200.0;
const _height = 100.0;

Widget _list(ScrollBehavior behavior) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: ScrollConfiguration(
      behavior: behavior,
      child: ListView(children: const [SizedBox(height: 2000)]),
    ),
  );
}

final Finder _indicator = find.byWidgetPredicate(
  (widget) =>
      widget is StretchingOverscrollIndicator ||
      widget is GlowingOverscrollIndicator,
);

/// [MaterialScrollBehavior] reads the platform from [Theme].
Widget _host(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
  double height = _height,
  StratumThemeData? theme,
}) {
  return themedHost(
    Theme(
      data: ThemeData(platform: defaultTargetPlatform),
      // The bar never hides, so what it paints tells whether there is one.
      child: StratumComponentDefaults(
        styles: const {},
        parts: const {
          StratumScrollbar: StratumScrollbarStyle(
            visibility: StratumScrollbarVisibility.always,
          ),
        },
        child: SizedBox(width: _width, height: height, child: child),
      ),
    ),
    textDirection: textDirection,
    theme: theme,
  );
}

/// An app's behavior that draws no sideways bar, as Material's does.
class _NoBarBehavior extends MaterialScrollBehavior {
  const new();
}

List<Widget> _boxes(int count) => [
  for (var i = 0; i < count; i++) const SizedBox(width: 80, height: 40),
];

typedef _Sideways = Widget Function(int count);

final Map<String, _Sideways> _sidewaysViews = {
  'scrolling row': (count) =>
      RowLayout(scroll: const Scroll(), children: _boxes(count)),
  'list view': (count) => ListViewLayout.builder(
    scrollDirection: Axis.horizontal,
    itemCount: count,
    itemBuilder: (context, index) => const SizedBox(width: 80, height: 40),
  ),
  'custom scroll view': (count) => CustomScrollViewLayout(
    scrollDirection: Axis.horizontal,
    slivers: [SliverList.list(children: _boxes(count))],
  ),
};

/// The thumbs of the scrollbars in the tree that paint one.
Finder get _thumbs => find.byElementPredicate((element) {
  final widget = element.widget;
  if (widget is! CustomPaint || widget.foregroundPainter is! ScrollbarPainter) {
    return false;
  }
  final pattern = paints
    ..something(
      (method, arguments) => method == #drawRRect || method == #drawRect,
    );
  return (pattern as Matcher).matches(element.renderObject, {});
});

ScrollPosition _position(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position;

void main() {
  group('StratumScrollBehavior', () {
    testWidgets('builds no overscroll indicator', (tester) async {
      await tester.pumpWidget(_list(const StratumScrollBehavior()));

      expect(_indicator, findsNothing);
    });

    testWidgets('control: MaterialScrollBehavior builds one', (tester) async {
      await tester.pumpWidget(_list(const MaterialScrollBehavior()));

      expect(_indicator, findsOneWidget);
    });
  });

  group('a sideways layout scroll view', () {
    for (final MapEntry(key: name, value: build) in _sidewaysViews.entries) {
      for (final direction in TextDirection.values) {
        testWidgets(
          'pointer and drag: a track press pages a sideways $name with no '
          'drag, ${direction.name}',
          (tester) async {
            await tester.pumpWidget(_host(build(10), textDirection: direction));
            await tester.pumpAndSettle();
            expect(find.byType(StratumScrollbar), findsOneWidget);
            expect(_thumbs, findsOneWidget);
            final view = tester.getRect(find.byType(Scrollable));

            await tester.tapAt(
              Offset(
                direction == TextDirection.rtl
                    ? view.left + 30
                    : view.right - 30,
                view.bottom - 4,
              ),
            );
            await tester.pumpAndSettle();

            expect(_position(tester).pixels, _width);
          },
          variant: TargetPlatformVariant.desktop(),
        );
      }

      testWidgets(
        'a sideways $name draws no scrollbar on a touch platform',
        (tester) async {
          await tester.pumpWidget(_host(build(10)));
          await tester.pumpAndSettle();

          expect(find.byType(StratumScrollbar), findsNothing);
          expect(find.byType(Scrollbar), findsNothing);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.fuchsia,
        }),
      );

      testWidgets('a sideways $name whose content fits paints no scrollbar', (
        tester,
      ) async {
        await tester.pumpWidget(_host(build(2)));
        await tester.pumpAndSettle();

        expect(_thumbs, findsNothing);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }

    testWidgets(
      'draws one scrollbar each for a sideways view inside a vertical one',
      (tester) async {
        await tester.pumpWidget(
          _host(
            height: 120,
            ListViewLayout.builder(
              itemCount: 3,
              itemBuilder: (context, index) => SizedBox(
                height: 60,
                child: index == 0 ? _sidewaysViews['list view']!(10) : null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(StratumScrollbar), findsNWidgets(2));
        expect(_thumbs, findsNWidgets(2));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('draws no scrollbar on a page view', (tester) async {
      await tester.pumpWidget(
        _host(const PageViewLayout(children: [SizedBox(), SizedBox()])),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StratumScrollbar), findsNothing);
      expect(find.byType(Scrollbar), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });

  group('a sideways view keeps the choice made for it', () {
    testWidgets('draws no scrollbar with showScrollbar false', (tester) async {
      await tester.pumpWidget(
        _host(
          RowLayout(
            scroll: const Scroll(showScrollbar: false),
            children: _boxes(10),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StratumScrollbar), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("draws no scrollbar under an app's own scrollBehavior that "
        'draws none', (tester) async {
      await tester.pumpWidget(
        _host(
          RowLayout(scroll: const Scroll(), children: _boxes(10)),
          theme: fakeStratumTheme(scrollBehavior: const _NoBarBehavior()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StratumScrollbar), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}
