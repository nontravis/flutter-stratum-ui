import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_vertical_slider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_marks.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/vertical_slider.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _rail = Key('slider_track.rail');
const _fill = Key('slider_track.fill');
const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

const _custom = Color(0xFF123456);

StratumVerticalSlider _slider({
  WidgetSize? size,
  bool showTickMark = true,
  List<String>? tickLabels,
  StratumVerticalSliderCustomStyle? customStyle,
  StratumSliderMetrics? metrics,
}) => StratumVerticalSlider(
  value: 50,
  size: size,
  minLabel: 'Low',
  maxLabel: 'High',
  showTickMark: showTickMark,
  tickLabels: tickLabels,
  semanticLabel: 'Volume',
  onChanged: (_) {},
  customStyle: customStyle,
  metrics: metrics,
);

StratumVerticalSlider _range({
  StratumVerticalSliderCustomStyle? customStyle,
  StratumSliderMetrics? metrics,
}) => StratumVerticalSlider.range(
  startValue: 20,
  endValue: 80,
  size: WidgetSize.large,
  semanticLabel: 'Target',
  onChanged: (_) {},
  customStyle: customStyle,
  metrics: metrics,
);

/// [child] on the page color of [theme], so a contrast check reads the colors
/// an app shows.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    themedHost(
      ColoredBox(
        color: (theme ?? fakeTheme).color.background.defaults.normal,
        child: HitOnlyRegion(child: Center(child: child)),
      ),
      theme: theme,
      textDirection: textDirection,
    ),
  );
  await tester.pumpAndSettle();
}

Iterable<Decoration> _decorations(WidgetTester tester, Key key) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: find.byKey(key), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration);

StyleDecoration _style(WidgetTester tester, Key key) =>
    _decorations(tester, key).whereType<StyleDecoration>().single;

Color? _color(WidgetTester tester, Key key) => _style(tester, key).color;

BorderSide _ring(WidgetTester tester, Key key) =>
    (_decorations(tester, key).whereType<BoxDecoration>().single.border!
            as Border)
        .top;

Rect _rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

Size _size(WidgetTester tester, Key key) => tester.getSize(find.byKey(key));

TextStyle _textStyle(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

SliderMarks _marks(WidgetTester tester) =>
    tester.widget<SliderMarks>(find.byType(SliderMarks));

/// The font size the theme gives [style] in the test window.
double? _fontSize(WidgetTester tester, StratumTextStyle style) =>
    style.build(tester.element(find.byType(StratumVerticalSlider))).fontSize;

/// The space between the track and the marks on its right.
double _marksSpace(WidgetTester tester) =>
    tester.getRect(find.byType(SliderMarks)).left -
    tester.getRect(find.byType(SliderTrack)).right;

/// The seven colors the slider draws: the rail, the fill, the handle, its ring,
/// the boundary labels, the tick lines, and the tick labels.
List<Color?> _colors(WidgetTester tester) => [
  _color(tester, _rail),
  _color(tester, _fill),
  _color(tester, _endHandle),
  _ring(tester, _endHandle).color,
  _textStyle(tester, 'High').color,
  _marks(tester).tickColor,
  _marks(tester).labelStyle.color,
];

/// The WCAG contrast ratio of [ink] laid over [page].
double _contrast(Color ink, Color page) {
  final a = Color.alphaBlend(ink, page).computeLuminance();
  final b = page.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

/// The boundary labels of [theme] under the text bar, each with its ratio.
Future<List<String>> _lowTexts(
  WidgetTester tester,
  StratumThemeData theme,
) async {
  await _pump(tester, _slider(), theme: theme);
  final page = theme.color.background.defaults.normal;
  return [
    for (final text in ['High', 'Low'])
      if (_contrast(_textStyle(tester, text).color!, page) case final ratio
          when ratio < 4.5)
        '$text ${ratio.toStringAsFixed(2)}:1',
  ];
}

/// The tick labels' color under [theme], as the slider draws them.
Future<Color> _tickLabelColor(
  WidgetTester tester,
  StratumThemeData theme,
) async {
  await _pump(
    tester,
    _slider(tickLabels: const ['Quiet', 'Loud']),
    theme: theme,
  );
  return _marks(tester).labelStyle.color!;
}

void main() {
  group('StratumVerticalSlider look', () {
    testWidgets('the default height covers the labels and the track', (
      tester,
    ) async {
      for (final (size, track) in const [
        (WidgetSize.large, 216.0),
        (WidgetSize.medium, 216.0),
        (WidgetSize.small, 236.0),
      ]) {
        await _pump(tester, _slider(size: size));

        final top = tester.getRect(find.text('High')).top;
        final bottom = tester.getRect(find.text('Low')).bottom;
        expect(bottom - top, closeTo(280, 1), reason: '$size');
        expect(_size(tester, _rail).height, closeTo(track, 1), reason: '$size');
      }
    });

    testWidgets('each part takes its text style and color', (tester) async {
      final color = fakeTheme.color;
      final small = StratumTextStyle.body.s12.regular;
      for (final (size, textStyle) in [
        (WidgetSize.large, StratumTextStyle.body.s14.regular),
        (WidgetSize.medium, StratumTextStyle.body.s14.regular),
        (WidgetSize.small, small),
      ]) {
        await _pump(
          tester,
          _slider(size: size, tickLabels: const ['0', '100']),
        );

        for (final text in ['High', 'Low']) {
          final style = _textStyle(tester, text);
          expect(
            style.fontSize,
            _fontSize(tester, textStyle),
            reason: '$size $text',
          );
          expect(style.fontWeight, FontWeight.w400, reason: '$size $text');
          expect(
            style.color,
            isSameColorAs(fakeTheme.color.text.defaults.primary),
            reason: '$size $text',
          );
        }
        final marks = _marks(tester);
        expect(
          marks.labelStyle.fontSize,
          _fontSize(tester, small),
          reason: '$size',
        );
        expect(marks.labelStyle.fontWeight, FontWeight.w400, reason: '$size');
        expect(
          marks.labelStyle.color,
          isSameColorAs(color.text.defaults.tertiary),
        );
        expect(marks.tickColor, isSameColorAs(color.icon.defaults.tertiary));
      }
    });

    testWidgets('the marks leave the track centered under its labels', (
      tester,
    ) async {
      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        for (final direction in TextDirection.values) {
          final centers = <double>[];
          for (final showTickMark in [true, false]) {
            await _pump(
              tester,
              _slider(size: size, showTickMark: showTickMark),
              textDirection: direction,
            );
            final center = _rect(tester, _rail).center.dx;
            centers.add(center);
            final reason = '$size $direction ticks: $showTickMark';

            for (final part in [_fill, _endHandle]) {
              expect(
                _rect(tester, part).center.dx,
                closeTo(center, 0.5),
                reason: '$reason $part',
              );
            }
            for (final text in ['High', 'Low']) {
              expect(
                tester.getCenter(find.text(text)).dx,
                closeTo(center, 0.5),
                reason: '$reason $text',
              );
            }
          }

          expect(centers.first, centers.last, reason: '$size $direction');
        }
      }
    });

    testWidgets("metrics replace the step's lengths and text styles for one "
        'slider', (tester) async {
      await _pump(tester, _slider(size: WidgetSize.large));
      expect(_marksSpace(tester), 11);

      final metrics = StratumSliderMetrics.of(WidgetSize.large).copyWith(
        thickness: 6,
        trackLength: 100,
        railRadius: 1,
        handle: 30,
        handleRadius: 5,
        ringWidth: 1,
        verticalMarksGap: 3,
        marksInset: 10,
        boundaryLabelStyle: StratumTextStyle.body.s16.regular,
        markStyle: StratumTextStyle.body.s14.regular,
        step: WidgetSize.small,
      );
      await _pump(tester, _slider(size: WidgetSize.large, metrics: metrics));

      expect(_size(tester, _rail).width, 6);
      expect(_style(tester, _rail).borderRadius, BorderRadius.circular(1));
      expect(_size(tester, _endHandle), const Size.square(30));
      expect(_style(tester, _endHandle).borderRadius, BorderRadius.circular(5));
      expect(_ring(tester, _endHandle).width, 1);
      expect(_marks(tester).handleExtent, 30);
      expect(
        _marks(tester).labelStyle.fontSize,
        _fontSize(tester, StratumTextStyle.body.s14.regular),
      );
      expect(
        _textStyle(tester, 'High').fontSize,
        _fontSize(tester, StratumTextStyle.body.s16.regular),
      );
      expect(_marksSpace(tester), 13);
      // The step of the metrics picks the space between the rows.
      expect(
        _rect(tester, _rail).top - tester.getRect(find.text('High')).bottom,
        tester.element(find.byType(StratumVerticalSlider)).theme.space.xs3,
      );
      // The slider keeps its own height, whatever the track length.
      final top = tester.getRect(find.text('High')).top;
      expect(tester.getRect(find.text('Low')).bottom - top, closeTo(280, 1));
    });

    testWidgets('metrics replace the range handles of one slider', (
      tester,
    ) async {
      final metrics = StratumSliderMetrics.of(WidgetSize.large).copyWith(
        handle: 30,
        rangeHandle: 14,
        rangeRingWidth: 1,
        rangeCornerRadius: 7,
      );
      await _pump(tester, _range(metrics: metrics));

      const radius = Radius.circular(7);
      for (final (handle, corners) in const [
        (_startHandle, BorderRadius.vertical(bottom: radius)),
        (_endHandle, BorderRadius.vertical(top: radius)),
      ]) {
        expect(_size(tester, handle), const Size(30, 14));
        expect(_ring(tester, handle).width, 1);
        expect(_style(tester, handle).borderRadius, corners);
      }
      expect(_marks(tester).handleExtent, 14);
    });

    testWidgets('a custom thickness wins over metrics', (tester) async {
      final metrics = StratumSliderMetrics.of(WidgetSize.large)
          .copyWith(thickness: 6);
      await _pump(
        tester,
        StratumVerticalSlider(
          value: 50,
          customWidth: 5,
          semanticLabel: 'Volume',
          metrics: metrics,
        ),
      );

      expect(_size(tester, _rail).width, 5);
      expect(_size(tester, _endHandle), const Size.square(20));
    });

    testWidgets('contrast and labels: the boundary labels read, and the '
        "handle's node is named, as each tap target is", (tester) async {
      final semantics = tester.ensureSemantics();

      final low = await _lowTexts(tester, defaultThemeSet.light);

      expect(low, isEmpty);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // The guideline skips a node with no tap action, as a slider's is.
      expect(tester.semantics.find(find.byKey(_endHandle)).label, 'Volume');
      semantics.dispose();
    });

    testWidgets('contrast in every theme: the boundary labels pass the text '
        'bar, as the tick labels do in the high-contrast themes, while light '
        'and dark keep their design color', (tester) async {
      final low = <String>[];
      for (final (name, theme) in [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ]) {
        for (final text in await _lowTexts(tester, theme)) {
          low.add('$name: $text');
        }
      }
      for (final (name, theme) in [
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ]) {
        final color = await _tickLabelColor(tester, theme);
        final ratio = _contrast(color, theme.color.background.defaults.normal);
        if (ratio < 4.5) {
          low.add('$name: tick labels ${ratio.toStringAsFixed(2)}:1');
        }
      }
      expect(low, isEmpty);

      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        expect(
          await _tickLabelColor(tester, theme),
          isSameColorAs(theme.color.text.defaults.tertiary),
        );
      }
    });

    testWidgets('theme look: the slider follows the theme', (tester) async {
      final looks = <List<Color?>>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        await _pump(tester, _slider(), theme: theme);
        looks.add(_colors(tester));
      }

      for (var i = 0; i < looks.first.length; i++) {
        expect(looks.last[i], isNot(looks.first[i]), reason: 'color $i');
      }
    });

    testWidgets('custom style: each color paints its own part alone', (
      tester,
    ) async {
      await _pump(tester, _slider());
      final themed = _colors(tester);

      for (final (indexes, style) in const [
        ([0], StratumVerticalSliderCustomStyle(rail: _custom)),
        ([1], StratumVerticalSliderCustomStyle(fill: _custom)),
        ([2], StratumVerticalSliderCustomStyle(handle: _custom)),
        ([3], StratumVerticalSliderCustomStyle(handleRing: _custom)),
        ([4], StratumVerticalSliderCustomStyle(boundaryLabel: _custom)),
        ([5, 6], StratumVerticalSliderCustomStyle(marks: _custom)),
      ]) {
        await _pump(tester, _slider(customStyle: style));

        final expected = [...themed];
        for (final index in indexes) {
          expected[index] = _custom;
        }
        expect(_colors(tester), expected, reason: '$style');
      }
    });

    testWidgets('custom style: handle and ring colors reach both handles of a '
        'range', (tester) async {
      await _pump(
        tester,
        _range(
          customStyle: const StratumVerticalSliderCustomStyle(
            handle: _custom,
            handleRing: _custom,
          ),
        ),
      );

      for (final handle in [_startHandle, _endHandle]) {
        expect(_color(tester, handle), isSameColorAs(_custom));
        expect(_ring(tester, handle).color, isSameColorAs(_custom));
      }
    });
  });
}
