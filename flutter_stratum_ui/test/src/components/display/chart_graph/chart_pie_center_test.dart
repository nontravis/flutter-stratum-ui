import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';

const _icon = Icon(Icons.restaurant);

/// 100 in all: the slices start at 0, 180, and 288 degrees, clockwise from
/// three o'clock.
const _slices = [
  StratumPieSlice(label: 'Food', value: 50, color: ColorEnum.blue, icon: _icon),
  StratumPieSlice(label: 'Travel', value: 30, color: ColorEnum.teal),
  StratumPieSlice(label: 'Bills', value: 20, color: ColorEnum.violet),
];

/// The degrees in the middle of each slice.
const _middles = [90.0, 234.0, 324.0];

/// The side of a ring whose hole is 280 px, the design's largest.
const _largeSide = 350.0;

const StratumChartPlace _food = StratumChartPlace.slice(0);
const StratumChartPlace _travel = StratumChartPlace.slice(1);
const StratumChartPlace _bills = StratumChartPlace.slice(2);

const _total = StratumPieCenter(label: 'Total', value: 100);

Widget _pie({
  Key? key,
  List<StratumPieSlice> slices = _slices,
  double side = _largeSide,
  String Function(num value)? formatValue,
  StratumChartController? controller,
  StratumPieDetail detail = StratumPieDetail.center,
  StratumPieCenter center = const StratumPieCenter(),
  StratumChartTooltip? tooltip = const StratumChartTooltip(),
  bool showHover = true,
  bool loading = false,
  ValueChanged<StratumChartHit?>? onHeard,
  ValueChanged<StratumChartHit?>? onPicked,
}) => StratumPieChart(
  key: key,
  slices: slices,
  customSize: side,
  formatValue: formatValue,
  controller: controller,
  detail: detail,
  center: center,
  tooltip: tooltip,
  showHover: showHover,
  loading: loading,
  onHighlightChanged: onHeard,
  onSelectionChanged: onPicked,
);

/// [child] on the one page of an app, with its default keys and focus.
Widget _app(
  Widget child, {
  StratumThemeData? theme,
  double textScale = 1,
  bool reducesMotion = false,
}) => MediaQuery(
  data: MediaQueryData(
    size: const Size(800, 600),
    textScaler: TextScaler.linear(textScale),
    disableAnimations: reducesMotion,
  ),
  child: StratumThemeApplication(
    themes: StratumThemeSet(light: theme ?? fakeTheme),
    themeMode: ThemeMode.light,
    child: WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: Center(child: child),
    ),
  ),
);

final Finder _subject = find.byType(StratumPieChart);
final Finder _card = find.byType(ChartCard);

Finder _inCenter(Finder part) =>
    find.descendant(of: find.byType(ChartPieCenter), matching: part);

/// The lines in the center, top to bottom.
List<String> _lines(WidgetTester tester) {
  final texts = find.byType(Text);
  final lines = [
    for (final element in _inCenter(texts).evaluate())
      (
        (element.renderObject! as RenderBox).localToGlobal(Offset.zero).dy,
        (element.widget as Text).data!,
      ),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, text) in lines) text];
}

/// The font size of [text] with no part the window's width adds.
int _fontSizeOf(WidgetTester tester, String text) =>
    tester.widget<Text>(_inCenter(find.text(text))).style!.fontSize!.floor();

Color _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(_inCenter(find.text(text))).style!.color!;

/// The opacity of [text] in the center's own fade.
double _opacityOf(WidgetTester tester, String text) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: _inCenter(find.text(text)),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

StratumChartController _controller({
  StratumChartPlace? read,
  StratumChartPlace? selected,
}) {
  final controller = StratumChartController(selected: selected)
    ..highlighted = read;
  addTearDown(controller.dispose);
  return controller;
}

/// [app] at rest.
Future<void> _pump(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

/// The point over the middle of the slice at [index].
Offset _over(WidgetTester tester, int index, {Finder? chart}) {
  final ring = tester.getRect(chart ?? _subject);
  return ring.center +
      Offset.fromDirection(
        _middles[index] * math.pi / 180,
        ring.width / 2 * 0.9,
      );
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _rest(WidgetTester tester, TestGesture mouse, Offset at) async {
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Words a value as [length] digits, each as wide as the type is high here.
String Function(num value) _digits(int length) =>
    (value) => '9' * length;

final _themes = <String, StratumThemeData>{
  'light': defaultThemeSet.light,
  'dark': defaultThemeSet.dark!,
  'high contrast light': defaultThemeSet.highContrastLight!,
  'high contrast dark': defaultThemeSet.highContrastDark!,
};

void main() {
  group('the lines', () {
    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets('the value stands in the middle of the ring, whatever stands '
          'around it, in the ${size.name} size', (tester) async {
        for (final (read, showPercent, value) in [
          (_food, true, '50'),
          (_travel, true, '30'),
          (_travel, false, '30'),
          (null, true, '100'),
        ]) {
          await _pump(
            tester,
            _app(
              _pie(
                controller: _controller(read: read),
                center: StratumPieCenter(
                  size: size,
                  value: 100,
                  showPercent: showPercent,
                ),
              ),
            ),
          );
          final off =
              tester.getCenter(_inCenter(find.text(value))) -
              tester.getCenter(_subject);
          expect(off.distance, lessThan(0.5), reason: '$read $showPercent');
        }
      });
    }

    testWidgets("above it the icon in the slice's color and the name, below it "
        'the share', (tester) async {
      await _pump(tester, _app(_pie(controller: _controller(read: _food))));
      expect(_lines(tester), ['Food', '50', '50%']);
      final icon = _inCenter(find.byType(Icon));
      final color = fakeTheme.color.icon.color.blue;
      expect(IconTheme.of(tester.element(icon)).color, color);
      expect(tester.getSize(icon), const Size.square(32));

      final name = tester.getRect(_inCenter(find.text('Food')));
      final value = tester.getRect(_inCenter(find.text('50')));
      final share = tester.getRect(_inCenter(find.text('50%')));
      expect(tester.getRect(icon).bottom, closeTo(name.top - 2, 0.01));
      expect(name.bottom, closeTo(value.top - 2, 0.01));
      expect(share.top, closeTo(value.bottom + 2, 0.01));
    });

    testWidgets('the small size shows the icon and no share', (tester) async {
      await _pump(
        tester,
        _app(_pie(side: 140, controller: _controller(read: _food))),
      );
      expect(_lines(tester), ['Food', '50']);
      expect(
        tester.getSize(_inCenter(find.byType(Icon))),
        const Size.square(16),
      );
    });

    testWidgets('a share under 1 % shows as less than 1 %', (tester) async {
      await _pump(
        tester,
        _app(
          _pie(
            slices: const [
              StratumPieSlice(label: 'A', value: 999, color: ColorEnum.blue),
              StratumPieSlice(label: 'B', value: 1, color: ColorEnum.red),
            ],
            controller: _controller(read: _travel),
          ),
        ),
      );
      expect(_lines(tester), ['B', '1', '<1%']);
    });

    testWidgets('showPercent false hides the share', (tester) async {
      await _pump(
        tester,
        _app(
          _pie(
            controller: _controller(read: _food),
            center: const StratumPieCenter(showPercent: false),
          ),
        ),
      );
      expect(_lines(tester), ['Food', '50']);
    });

    for (final side in [_largeSide, 250.0, 140.0]) {
      testWidgets('a name too long for the hole of a ring of $side px ends in '
          'an ellipsis, clear of the ring', (tester) async {
        final name = 'Food and groceries ' * 4;
        await _pump(
          tester,
          _app(
            _pie(
              side: side,
              slices: [
                _slices.first.copyWith(label: name),
                _slices.last,
              ],
              controller: _controller(read: _food),
            ),
          ),
        );
        final line = _inCenter(find.text(name));
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: line, matching: find.byType(RichText)),
        );
        expect(paragraph.didExceedMaxLines, isTrue);
        final corner = tester.getTopLeft(line) - tester.getCenter(_subject);
        expect(corner.distance, lessThan(side * 0.4));
      });
    }

    testWidgets('new values of the slice show at once', (tester) async {
      final controller = _controller(read: _food);
      await _pump(tester, _app(_pie(controller: controller)));
      await tester.pumpWidget(
        _app(
          _pie(
            slices: [_slices.first.copyWith(value: 150), ..._slices.skip(1)],
            controller: controller,
          ),
        ),
      );
      expect(_lines(tester), ['Food', '150', '75%']);
    });
  });

  group('the size', () {
    testWidgets('follows the hole and the widest value', (tester) async {
      final controller = _controller(read: _food);
      for (final (side, length, fontSize) in [
        (_largeSide, 2, 36),
        (250.0, 2, 24),
        (140.0, 2, 16),
        (_largeSide, 8, 24),
        (_largeSide, 11, 16),
      ]) {
        await _pump(
          tester,
          _app(
            _pie(
              side: side,
              formatValue: _digits(length),
              controller: controller,
            ),
          ),
        );
        expect(
          _fontSizeOf(tester, '9' * length),
          fontSize,
          reason: '$length digits in a ring of $side',
        );
        expect(_card, findsNothing);
      }
    });

    testWidgets('needs room for its own width beside 8 px, and at large text '
        'for the icon and the name over the value', (tester) async {
      late BuildContext context;
      Future<void> pumpAt(double textScale) => tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: themedHost(
            Builder(
              builder: (inner) {
                context = inner;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      WidgetSize? sizeFor(double hole) =>
          pieCenterSizeFor(context, hole: hole, values: ['5']);
      await pumpAt(1);
      expect(sizeFor(240), WidgetSize.large);
      expect(sizeFor(239), WidgetSize.medium);
      expect(sizeFor(176), WidgetSize.medium);
      expect(sizeFor(175), WidgetSize.small);
      expect(sizeFor(98), WidgetSize.small);
      expect(sizeFor(97), isNull);

      await pumpAt(3);
      expect(sizeFor(170), WidgetSize.small);
      expect(sizeFor(160), isNull);
    });

    testWidgets('is the same for every slice and at rest', (tester) async {
      final controller = _controller();
      String word(num value) => value == 50 ? '9' * 8 : '$value';
      await _pump(
        tester,
        _app(_pie(formatValue: word, controller: controller, center: _total)),
      );
      for (final (place, value) in [
        (null, '100'),
        (_food, '9' * 8),
        (_travel, '30'),
        (_bills, '20'),
      ]) {
        controller.highlighted = place;
        await tester.pumpAndSettle();
        expect(_fontSizeOf(tester, value), 24);
      }
    });

    testWidgets('with no size that fits the card shows instead, and nothing '
        'at rest', (tester) async {
      final controller = _controller();
      await _pump(
        tester,
        _app(
          _pie(
            formatValue: _digits(20),
            controller: controller,
            center: _total,
          ),
        ),
      );
      expect(find.byType(ChartPieCenter), findsNothing);
      controller.highlighted = _food;
      await tester.pumpAndSettle();
      expect(find.byType(ChartPieCenter), findsNothing);
      expect(_card, findsOneWidget);
    });

    testWidgets('a set size wins, even where it does not fit', (tester) async {
      for (final (side, size, fontSize) in [
        (_largeSide, WidgetSize.small, 16),
        (100.0, WidgetSize.large, 36),
        (10.0, WidgetSize.large, 36),
      ]) {
        await _pump(
          tester,
          _app(
            _pie(
              side: side,
              formatValue: _digits(6),
              controller: _controller(read: _food),
              center: StratumPieCenter(size: size),
            ),
          ),
        );
        expect(_fontSizeOf(tester, '9' * 6), fontSize);
        expect(_card, findsNothing);
      }
    });

    testWidgets('text scale: twice the text size steps the center down, then '
        'gives way to the card, with no overflow', (tester) async {
      Future<void> show(int length, double textScale) => _pump(
        tester,
        _app(
          _pie(
            side: 250,
            formatValue: _digits(length),
            controller: _controller(read: _food),
          ),
          textScale: textScale,
        ),
      );
      await show(5, 1);
      expect(_fontSizeOf(tester, '9' * 5), 24);
      await show(5, 2);
      expect(_fontSizeOf(tester, '9' * 5), 16);
      expect(_card, findsNothing);

      await show(6, 1);
      expect(_fontSizeOf(tester, '9' * 6), 24);
      await show(6, 2);
      expect(find.byType(ChartPieCenter), findsNothing);
      expect(_card, findsOneWidget);
    });
  });

  group('at rest', () {
    testWidgets(
      'a present chart draws as before at rest: no text and no card',
      (tester) async {
        await _pump(tester, _app(_pie()));
        expect(
          find.descendant(of: _subject, matching: find.byType(Text)),
          findsNothing,
        );
        expect(_card, findsNothing);
      },
    );

    testWidgets("the center shows the app's label and value, worded as the "
        'values are', (tester) async {
      await _pump(
        tester,
        _app(_pie(center: _total, formatValue: (value) => '\$$value')),
      );
      expect(_lines(tester), ['Total', r'$100']);
    });

    testWidgets('a label with no value stands in the middle', (tester) async {
      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        await _pump(
          tester,
          _app(
            _pie(
              center: StratumPieCenter(size: size, label: 'No budget'),
            ),
          ),
        );
        final off =
            tester.getCenter(_inCenter(find.text('No budget'))) -
            tester.getCenter(_subject);
        expect(off.distance, lessThan(0.5), reason: size.name);
      }
    });

    testWidgets('a loading ring and an empty one show nothing', (tester) async {
      for (final (slices, loading) in [
        (_slices, true),
        (const <StratumPieSlice>[], false),
      ]) {
        await tester.pumpWidget(
          _app(_pie(slices: slices, loading: loading, center: _total)),
        );
        expect(find.text('Total'), findsNothing);
      }
    });

    testWidgets('a selected slice shows until another is read', (tester) async {
      await _pump(tester, _app(_pie(center: _total, onPicked: (_) {})));
      final mouse = await _mouse(tester);
      await _rest(tester, mouse, _over(tester, 1));
      await tester.tapAt(_over(tester, 1));
      await tester.pumpAndSettle();
      expect(_lines(tester).first, 'Travel');
      await _rest(tester, mouse, _over(tester, 2));
      expect(_lines(tester), ['Bills', '20', '20%']);
      await _rest(tester, mouse, Offset.zero);
      expect(_lines(tester), ['Travel', '30', '30%']);
    });

    testWidgets('with showHover off a picked slice leaves the center at rest, '
        'and a slice the app sets as read shows in it', (tester) async {
      final controller = _controller();
      await _pump(
        tester,
        _app(
          _pie(
            showHover: false,
            controller: controller,
            center: _total,
            onPicked: (_) {},
          ),
        ),
      );
      await tester.tapAt(_over(tester, 1));
      await tester.pumpAndSettle();
      expect(controller.selected, _travel);
      expect(_lines(tester), ['Total', '100']);

      controller.highlighted = _bills;
      await tester.pumpAndSettle();
      expect(_lines(tester), ['Bills', '20', '20%']);
    });
  });

  group('the slot', () {
    testWidgets('replaces the lines, for each item and at rest, and one that '
        'gives null leaves them', (tester) async {
      final controller = _controller();
      await _pump(
        tester,
        _app(
          _pie(
            controller: controller,
            center: StratumPieCenter(
              label: 'Total',
              value: 100,
              slotBuilder: (_, hit) => hit?.place == _bills
                  ? null
                  : Text('slot ${hit?.label ?? 'at rest'}'),
            ),
          ),
        ),
      );
      expect(_lines(tester), ['slot at rest']);
      controller.highlighted = _food;
      await tester.pumpAndSettle();
      expect(_lines(tester), ['slot Food']);
      expect(
        tester.getCenter(find.text('slot Food')),
        tester.getCenter(_subject),
      );
      controller.highlighted = _bills;
      await tester.pumpAndSettle();
      expect(_lines(tester), ['Bills', '20', '20%']);
    });

    testWidgets('stays where no size of the lines fits', (tester) async {
      await _pump(
        tester,
        _app(
          _pie(
            formatValue: _digits(20),
            controller: _controller(read: _food),
            center: StratumPieCenter(
              slotBuilder: (_, hit) => Text('slot ${hit?.label}'),
            ),
          ),
        ),
      );
      expect(_lines(tester), ['slot Food']);
      expect(_card, findsNothing);
    });

    testWidgets('where no size of the lines fits, the card names a slice the '
        'slot gives null for, and only that one', (tester) async {
      final controller = _controller();
      await _pump(
        tester,
        _app(
          _pie(
            formatValue: _digits(20),
            controller: controller,
            center: StratumPieCenter(
              label: 'Total',
              value: 100,
              slotBuilder: (_, hit) =>
                  hit?.place == _food ? const Text('slot Food') : null,
            ),
          ),
        ),
      );
      expect(_lines(tester), isEmpty);

      for (final (place, lines, card) in [
        (_travel, isEmpty, findsOneWidget),
        (_food, ['slot Food'], findsNothing),
        (_bills, isEmpty, findsOneWidget),
        (null, isEmpty, findsNothing),
      ]) {
        controller.highlighted = place;
        await tester.pumpAndSettle();
        expect(_lines(tester), lines, reason: '$place');
        expect(_card, card, reason: '$place');
      }
    });

    testWidgets('is built only while widgets build, and the card follows from '
        'slice to slice where the lines have no room', (tester) async {
      var callsOutsideBuild = 0;
      final heard = <StratumChartPlace?>[];
      await _pump(
        tester,
        _app(
          _pie(
            formatValue: _digits(20),
            onHeard: (hit) => heard.add(hit?.place),
            center: StratumPieCenter(
              slotBuilder: (context, hit) {
                if (!context.owner!.debugBuilding) callsOutsideBuild++;
                return hit?.place == _food ? const Text('slot Food') : null;
              },
            ),
          ),
        ),
      );
      final mouse = await _mouse(tester);
      Finder onCard(String text) =>
          find.descendant(of: _card, matching: find.text(text));
      await _rest(tester, mouse, _over(tester, 1));
      expect(onCard('Travel'), findsOneWidget);
      await _rest(tester, mouse, _over(tester, 2));
      expect(onCard('Bills'), findsOneWidget);
      await _rest(tester, mouse, _over(tester, 0));
      expect(_card, findsNothing);
      expect(_lines(tester), ['slot Food']);
      await _rest(tester, mouse, _over(tester, 1));
      expect(onCard('Travel'), findsOneWidget);
      await _press(tester, .escape);
      expect(_card, findsNothing);
      expect(heard, [_travel, _bills, _food, _travel, null]);
      expect(callsOutsideBuild, 0);
    });

    testWidgets('takes no tap and no focus', (tester) async {
      var taps = 0;
      final inSlot = FocusNode();
      addTearDown(inSlot.dispose);
      await _pump(
        tester,
        _app(
          _pie(
            controller: _controller(read: _food),
            center: StratumPieCenter(
              slotBuilder: (_, _) => GestureDetector(
                onTap: () => taps++,
                child: Focus(
                  focusNode: inSlot,
                  child: const SizedBox.square(
                    dimension: 80,
                    child: ColoredBox(color: Color(0xFF00FF00)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tapAt(tester.getCenter(_subject));
      await _press(tester, .tab);
      await _press(tester, .tab);
      expect(taps, 0);
      expect(inSlot.hasFocus, isFalse);
    });
  });

  group('the center or the card, never both:', () {
    testWidgets('detail tooltip shows the card and no center', (tester) async {
      final controller = _controller();
      await _pump(
        tester,
        _app(
          _pie(
            detail: StratumPieDetail.tooltip,
            controller: controller,
            center: _total,
          ),
        ),
      );
      expect(find.byType(ChartPieCenter), findsNothing);
      controller.highlighted = _food;
      await tester.pumpAndSettle();
      expect(find.byType(ChartPieCenter), findsNothing);
      expect(_card, findsOneWidget);

      await _pump(tester, _app(_pie(controller: controller)));
      expect(_lines(tester).first, 'Food');
      expect(_card, findsNothing);
    });

    testWidgets('tooltip null with a center that does not fit shows neither', (
      tester,
    ) async {
      await _pump(
        tester,
        _app(
          _pie(
            tooltip: null,
            formatValue: _digits(20),
            controller: _controller(read: _food),
          ),
        ),
      );
      expect(find.byType(ChartPieCenter), findsNothing);
      expect(_card, findsNothing);
    });
  });

  testWidgets('Escape clears a slice under a resting mouse before it closes a '
      'dialog, with the center shown and no card open', (tester) async {
    final heard = <StratumChartPlace?>[];
    const page = Key('page');
    await tester.pumpWidget(_app(const SizedBox(key: page)));
    showGeneralDialog<void>(
      context: tester.element(find.byKey(page)),
      barrierDismissible: true,
      barrierLabel: 'Close',
      pageBuilder: (_, _, _) =>
          Center(child: _pie(onHeard: (hit) => heard.add(hit?.place))),
    ).ignore();
    await tester.pumpAndSettle();
    await _rest(tester, await _mouse(tester), _over(tester, 1));
    expect(_lines(tester).first, 'Travel');
    expect(_card, findsNothing);

    await _press(tester, .escape);
    expect(heard, [_travel, null]);
    expect(_lines(tester), isEmpty);
    expect(_subject, findsOneWidget);

    await _press(tester, .escape);
    expect(_subject, findsNothing);
  });

  testWidgets('two pies on one controller each show their center, and neither '
      'clears the other', (tester) async {
    const first = Key('first');
    final heard = <StratumChartPlace?>[];
    final controller = _controller();
    await _pump(
      tester,
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pie(
              key: first,
              side: 250,
              controller: controller,
              onHeard: (hit) => heard.add(hit?.place),
            ),
            _pie(side: 250, controller: controller),
          ],
        ),
      ),
    );
    final mouse = await _mouse(tester);
    await _rest(tester, mouse, _over(tester, 1, chart: find.byKey(first)));
    expect(_inCenter(find.text('Travel')), findsNWidgets(2));
    expect(heard, [_travel]);

    await _rest(tester, mouse, Offset.zero);
    expect(_inCenter(find.byType(Text)), findsNothing);
    expect(heard, [_travel, null]);
  });

  testWidgets("the center fades on the theme's fast level and jumps from slice "
      'to slice', (tester) async {
    final controller = _controller();
    await _pump(
      tester,
      _app(
        _pie(controller: controller),
        theme: motionTheme(fast: const Duration(milliseconds: 400)),
      ),
    );
    controller.highlighted = _food;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_opacityOf(tester, 'Food'), closeTo(0.5, 0.01));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_opacityOf(tester, 'Food'), 1);

    controller.highlighted = _travel;
    await tester.pump();
    expect(_lines(tester), ['Travel', '30', '30%']);
    expect(_opacityOf(tester, 'Travel'), 1);

    controller.highlighted = null;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_opacityOf(tester, 'Travel'), closeTo(0.5, 0.01));
    await tester.pump(const Duration(milliseconds: 201));
    await tester.pump();
    expect(_lines(tester), isEmpty);
  });

  testWidgets('reduced motion: the center shows and goes after one frame', (
    tester,
  ) async {
    final controller = _controller();
    await _pump(
      tester,
      _app(_pie(controller: controller, center: _total), reducesMotion: true),
    );
    controller.highlighted = _food;
    await tester.pump();
    expect(_lines(tester), ['Food', '50', '50%']);
    expect(_opacityOf(tester, 'Food'), 1);

    controller.highlighted = null;
    await tester.pump();
    expect(_lines(tester), ['Total', '100']);
  });

  testWidgets('screen reader: the center adds no semantics', (tester) async {
    const nodes = ['Food, 50, 50%', 'Travel, 30, 30%', 'Bills, 20, 20%'];
    final controller = _controller();
    await _pump(tester, _app(_pie(controller: controller, center: _total)));
    expect(chartReadingLabel(tester), 'Pie chart');
    expect(chartReadingPoints(tester), nodes);
    expect(find.bySemanticsLabel('Total'), findsNothing);

    controller.highlighted = _food;
    await tester.pumpAndSettle();
    expect(chartReadingPoints(tester), nodes);
    expect(find.bySemanticsLabel('Food'), findsNothing);
  });

  testWidgets('contrast and labels: the text of the center reads on the page', (
    tester,
  ) async {
    final theme = defaultThemeSet.light;
    await _pump(
      tester,
      _app(
        _pie(controller: _controller(read: _food)),
        theme: theme,
      ),
    );
    expect(_lines(tester), hasLength(3));
    expect(
      lowContrastText(
        theme.color.background.defaults.normal,
        within: find.byType(ChartPieCenter),
        // The icon is a glyph too, which needs 3:1 alone.
        except: {...listedTextGaps(theme), theme.color.icon.color.blue},
      ),
      isEmpty,
    );
  });

  test('contrast in every theme: text meets 4.5:1 and the icon 3:1 on the page '
      'but for the pairs listed', () {
    final misses = <String, String>{};
    for (final MapEntry(key: name, value: theme) in _themes.entries) {
      final page = theme.color.background.defaults.normal;
      final texts = theme.color.text.defaults;
      for (final (part, color, least) in [
        ('value', texts.primary, 4.5),
        ('name and share', texts.secondary, 4.5),
        for (final color in ColorEnum.values)
          ('icon ${color.name}', theme.color.icon.color[color]!, 3.0),
      ]) {
        final ratio = contrastRatio(Color.alphaBlend(color, page), page);
        if (ratio < least) misses['$name $part'] = ratio.toStringAsFixed(2);
      }
    }
    expect(misses, _faintPairs);
  });

  testWidgets('color-only meaning: the center names the slice beside the color '
      'of its icon', (tester) async {
    await _pump(
      tester,
      _app(
        _pie(controller: _controller(selected: _food)),
        theme: defaultThemeSet.highContrastLight,
      ),
    );
    expect(_inCenter(find.byType(Icon)), findsOneWidget);
    expect(_lines(tester).first, 'Food');
  });

  testWidgets('theme look: the center takes the colors of the theme', (
    tester,
  ) async {
    for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
      await _pump(
        tester,
        _app(
          _pie(controller: _controller(read: _food)),
          theme: theme,
        ),
      );
      final texts = theme.color.text.defaults;
      expect(_colorOf(tester, 'Food'), texts.secondary);
      expect(_colorOf(tester, '50'), texts.primary);
      expect(_colorOf(tester, '50%'), texts.secondary);
      expect(
        IconTheme.of(tester.element(_inCenter(find.byType(Icon)))).color,
        theme.color.icon.color.blue,
      );
    }
  });

  test('an empty label asserts', () {
    expect(() => StratumPieCenter(label: ''), throwsAssertionError);
  });
}

/// The pairs under their ratio on the page, in the colors the design draws.
const _faintPairs = {'light name and share': '3.98'};
