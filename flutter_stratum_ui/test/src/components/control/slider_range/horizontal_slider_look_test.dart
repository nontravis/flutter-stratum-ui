import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_horizontal_slider_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/horizontal_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_marks.dart';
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

StratumHorizontalSlider _slider({
  WidgetSize? size,
  StratumSliderMinMaxPosition position = StratumSliderMinMaxPosition.bottom,
  String? helperText = 'Hint',
  List<String>? tickLabels,
  double? customHeight,
  StratumHorizontalSliderCustomStyle? customStyle,
  StratumSliderMetrics? metrics,
}) => StratumHorizontalSlider(
  label: 'Volume',
  helperText: helperText,
  minLabel: '0',
  maxLabel: '100',
  minMaxPosition: position,
  tickLabels: tickLabels,
  value: 50,
  size: size,
  customHeight: customHeight,
  onChanged: (_) {},
  customStyle: customStyle,
  metrics: metrics,
);

StratumHorizontalSlider _range({
  StratumHorizontalSliderCustomStyle? customStyle,
  StratumSliderMetrics? metrics,
}) => StratumHorizontalSlider.range(
  label: 'Price',
  minLabel: '0',
  maxLabel: '100',
  minMaxPosition: StratumSliderMinMaxPosition.bottom,
  startValue: 20,
  endValue: 80,
  onChanged: (_) {},
  customStyle: customStyle,
  metrics: metrics,
);

/// Pumps [child] on a phone screen, so no window size adds to the type scale,
/// 280 px wide unless [width] is null, which bounds no width.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  StratumThemeData? theme,
  double? width = 280,
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    themedHost(
      ColoredBox(
        color: (theme ?? fakeTheme).color.background.defaults.normal,
        child: HitOnlyRegion(
          child: width == null
              ? UnconstrainedBox(child: child)
              : SizedBox(width: width, child: child),
        ),
      ),
      theme: theme,
    ),
  );
  await tester.pumpAndSettle();
}

TextStyle _textStyle(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

SliderMarks _marks(WidgetTester tester) =>
    tester.widget<SliderMarks>(find.byType(SliderMarks));

/// The colors the tick lines are painted in.
Set<Color> _tickColors(WidgetTester tester) {
  final marks = tester.renderObject<RenderBox>(find.byType(SliderMarks));
  final canvas = TestRecordingCanvas();
  marks.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  return {
    for (final RecordedInvocation(:invocation) in canvas.invocations)
      if (invocation.memberName == #drawRect)
        (invocation.positionalArguments[1] as Paint).color,
  };
}

Iterable<Decoration> _decorations(WidgetTester tester, Key key) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: find.byKey(key), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration);

Color _color(WidgetTester tester, Key key) =>
    _decorations(tester, key).whereType<StyleDecoration>().single.color!;

Color _ringColor(WidgetTester tester) =>
    (_decorations(tester, _endHandle).whereType<BoxDecoration>().single.border!
            as Border)
        .top
        .color;

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

/// The WCAG contrast ratio of [ink] laid over [page].
double _contrast(Color ink, Color page) {
  final a = Color.alphaBlend(ink, page).computeLuminance();
  final b = page.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

/// The label and boundary labels of [theme] under the text bar, each with its
/// ratio. The helper and the tick labels keep their design colors.
Future<List<String>> _lowTexts(
  WidgetTester tester,
  StratumThemeData theme,
) async {
  await _pump(tester, _slider(helperText: null), theme: theme);
  final page = theme.color.background.defaults.normal;
  return [
    for (final text in ['Volume', '0', '100'])
      if (_contrast(_textStyle(tester, text).color!, page) case final ratio
          when ratio < 4.5)
        '$text ${ratio.toStringAsFixed(2)}:1',
  ];
}

/// The helper and the tick labels' colors under [theme], as the slider draws
/// them.
Future<Map<String, Color>> _quietColors(
  WidgetTester tester,
  StratumThemeData theme,
) async {
  await _pump(
    tester,
    _slider(tickLabels: const ['Quiet', 'Loud']),
    theme: theme,
  );
  return {
    'helper': _textStyle(tester, 'Hint').color!,
    'tick labels': _marks(tester).labelStyle.color!,
  };
}

void main() {
  group('StratumHorizontalSlider look', () {
    testWidgets('each size and position is as high as the design', (
      tester,
    ) async {
      const left = StratumSliderMinMaxPosition.leftRight;
      const none = StratumSliderMinMaxPosition.none;
      const top = StratumSliderMinMaxPosition.top;
      const bottom = StratumSliderMinMaxPosition.bottom;
      const large = WidgetSize.large;
      const medium = WidgetSize.medium;
      const small = WidgetSize.small;
      final missed = <String>[];
      for (final (size, position, height) in const [
        (large, left, 96.0),
        (large, none, 88.0),
        (large, top, 118.0),
        (large, bottom, 112.0),
        (medium, left, 92.0),
        (medium, none, 84.0),
        (medium, top, 114.0),
        (medium, bottom, 108.0),
        (small, left, 80.0),
        (small, none, 74.0),
        (small, top, 96.0),
        (small, bottom, 90.0),
      ]) {
        await _pump(tester, _slider(size: size, position: position));

        final actual = tester
            .getSize(find.byType(StratumHorizontalSlider))
            .height;
        if ((actual - height).abs() > 1) {
          missed.add('$size $position: design $height, drawn $actual');
        }
      }
      expect(missed, isEmpty);
    });

    testWidgets('each part takes its text style and color', (tester) async {
      final color = fakeTheme.color;
      for (final (size, fontSize) in const [
        (WidgetSize.large, 14.0),
        (WidgetSize.medium, 14.0),
        (WidgetSize.small, 12.0),
      ]) {
        await _pump(tester, _slider(size: size));

        void expectStyle(
          TextStyle style,
          double fontSize,
          FontWeight weight,
          Color ink,
          String part,
        ) {
          expect(style.fontSize, fontSize, reason: '$size $part');
          expect(style.fontWeight, weight, reason: '$size $part');
          expect(style.color, isSameColorAs(ink), reason: '$size $part');
        }

        final primary = color.text.defaults.primary;
        expectStyle(
          _textStyle(tester, 'Volume'),
          fontSize,
          FontWeight.w600,
          primary,
          'label',
        );
        for (final text in ['0', '100']) {
          expectStyle(
            _textStyle(tester, text),
            fontSize,
            FontWeight.w400,
            primary,
            'boundary $text',
          );
        }
        expectStyle(
          _textStyle(tester, 'Hint'),
          12,
          FontWeight.w400,
          color.text.defaults.secondary,
          'helper',
        );
        expectStyle(
          _marks(tester).labelStyle,
          12,
          FontWeight.w400,
          color.text.defaults.tertiary,
          'tick label',
        );
        expect(_tickColors(tester), {
          isSameColorAs(color.icon.defaults.tertiary),
        }, reason: '$size ticks');
      }
    });

    testWidgets(
      'a custom thickness moves the handle and the texts to one step',
      (tester) async {
        await _pump(tester, _slider(customHeight: 6));

        expect(tester.getSize(find.byKey(_rail)).height, 6);
        expect(tester.getSize(find.byKey(_endHandle)), const Size.square(16));
        expect(_textStyle(tester, 'Volume').fontSize, 14);

        await _pump(tester, _slider(customHeight: 3));

        expect(tester.getSize(find.byKey(_endHandle)), const Size.square(12));
        expect(_textStyle(tester, 'Volume').fontSize, 12);
      },
    );

    testWidgets("metrics replace the step's lengths and text styles for one "
        'slider', (tester) async {
      final metrics = StratumSliderMetrics.of(WidgetSize.large).copyWith(
        thickness: 6,
        trackLength: 200,
        handle: 30,
        marksGap: 11,
        sideTrackBottomInset: 13,
        sideLabelGap: 21,
        rowLabelGap: 31,
        helperInset: 9,
        labelStyle: StratumTextStyle.body.s18.regular,
        boundaryLabelStyle: StratumTextStyle.body.s16.semiBold,
        helperStyle: StratumTextStyle.body.s10.semiBold,
        markStyle: StratumTextStyle.body.s14.regular,
      );
      Widget slider(StratumSliderMinMaxPosition position) =>
          _slider(size: WidgetSize.small, position: position, metrics: metrics);
      final rail = find.byKey(_rail);

      await _pump(
        tester,
        slider(StratumSliderMinMaxPosition.bottom),
        width: null,
      );

      expect(tester.getSize(rail), const Size(200, 6));
      expect(tester.getSize(find.byKey(_endHandle)), const Size.square(30));
      expect(_textStyle(tester, 'Volume').fontSize, 18);
      expect(_textStyle(tester, 'Volume').fontWeight, FontWeight.w400);
      expect(_textStyle(tester, '0').fontSize, 16);
      expect(_textStyle(tester, '0').fontWeight, FontWeight.w600);
      expect(_textStyle(tester, 'Hint').fontSize, 10);
      expect(_textStyle(tester, 'Hint').fontWeight, FontWeight.w600);
      expect(_marks(tester).labelStyle.fontSize, 14);
      expect(
        _rect(tester, rail).top -
            _rect(tester, find.byType(SliderMarks)).bottom,
        11,
      );
      // Two equal shares of the track, the row gap between them.
      expect(tester.getSize(find.text('0')).width, (200 - 31) / 2);

      await _pump(tester, slider(StratumSliderMinMaxPosition.none));
      expect(
        _rect(tester, find.text('Hint')).top - _rect(tester, rail).bottom,
        // The frame's own gap, then the helper inset.
        tester.element(rail).theme.space.xs3 + 9,
      );

      await _pump(tester, slider(StratumSliderMinMaxPosition.leftRight));
      final min = _rect(tester, find.text('0'));
      expect(_rect(tester, rail).left - min.right, 21);
      expect(min.bottom - _rect(tester, rail).bottom, 13);
    });

    test('the label gap and the helper inset of the frame go by position', () {
      final metrics = StratumSliderMetrics.of(WidgetSize.large).copyWith(
        sideTrackBottomInset: 13,
        sideLabelGap: 21,
        rowLabelGap: 31,
        helperInset: 9,
      );
      for (final (position, labelGap, helperInset) in const [
        (StratumSliderMinMaxPosition.leftRight, 21.0, 9.0),
        (StratumSliderMinMaxPosition.none, 31.0, 9.0),
        (StratumSliderMinMaxPosition.top, 31.0, 9.0),
        (StratumSliderMinMaxPosition.bottom, 31.0, 0.0),
      ]) {
        final lengths = sliderFrameLengths(metrics, gap: 5, position: position);

        expect(lengths.boundaryGap, labelGap, reason: '$position');
        expect(lengths.helperInset, helperInset, reason: '$position');
        // The frame applies it at left and right alone.
        expect(lengths.sideTrackBottomInset, 13, reason: '$position');
      }
    });

    testWidgets(
      'a range takes the custom colors on both handles and its texts',
      (tester) async {
        await _pump(
          tester,
          _range(
            customStyle: const StratumHorizontalSliderCustomStyle(
              fill: _custom,
              handle: _custom,
              label: _custom,
              marks: _custom,
            ),
          ),
        );

        for (final part in [_fill, _startHandle, _endHandle]) {
          expect(_color(tester, part), isSameColorAs(_custom), reason: '$part');
        }
        expect(_textStyle(tester, 'Price').color, isSameColorAs(_custom));
        expect(_tickColors(tester), {isSameColorAs(_custom)});
      },
    );

    testWidgets('a range takes the lengths and text styles of its metrics', (
      tester,
    ) async {
      final metrics = StratumSliderMetrics.of(WidgetSize.small).copyWith(
        handle: 30,
        rangeHandle: 14,
        rowLabelGap: 31,
        labelStyle: StratumTextStyle.body.s18.regular,
      );

      await _pump(tester, _range(metrics: metrics));

      for (final part in [_startHandle, _endHandle]) {
        expect(tester.getSize(find.byKey(part)), const Size(14, 30));
      }
      expect(_textStyle(tester, 'Price').fontSize, 18);
      expect(tester.getSize(find.text('0')).width, (280 - 31) / 2);
    });

    testWidgets('contrast and labels: the label and boundary labels read, and '
        'each tap target is named', (tester) async {
      final semantics = tester.ensureSemantics();

      final low = await _lowTexts(tester, defaultThemeSet.light);

      expect(low, isEmpty);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // The guideline skips a node with no tap action, as a slider's is.
      expect(tester.semantics.find(find.byKey(_endHandle)).label, 'Volume');
      semantics.dispose();
    });

    testWidgets('contrast in every theme: the label and boundary labels pass '
        'the text bar, as the helper and tick labels do in the high-contrast '
        'themes, while light and dark keep their design colors', (
      tester,
    ) async {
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
        final page = theme.color.background.defaults.normal;
        final colors = await _quietColors(tester, theme);
        for (final MapEntry(key: text, value: color) in colors.entries) {
          final ratio = _contrast(color, page);
          if (ratio < 4.5) {
            low.add('$name: $text ${ratio.toStringAsFixed(2)}:1');
          }
        }
      }
      expect(low, isEmpty);

      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        final colors = await _quietColors(tester, theme);
        expect(
          colors['helper'],
          isSameColorAs(theme.color.text.defaults.secondary),
        );
        expect(
          colors['tick labels'],
          isSameColorAs(theme.color.text.defaults.tertiary),
        );
      }
    });

    testWidgets('theme look: the track, texts, and marks follow the theme', (
      tester,
    ) async {
      final looks = <List<Color>>[];
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        await _pump(tester, _slider(), theme: theme);
        looks.add([
          _textStyle(tester, 'Volume').color!,
          _textStyle(tester, '0').color!,
          _textStyle(tester, 'Hint').color!,
          _marks(tester).labelStyle.color!,
          _tickColors(tester).single,
          _color(tester, _fill),
          _color(tester, _endHandle),
        ]);
      }

      final (light, dark) = (looks.first, looks.last);
      for (var i = 0; i < light.length; i++) {
        expect(dark[i], isNot(light[i]), reason: 'part $i');
      }
    });

    testWidgets('custom style: a label color paints the label alone', (
      tester,
    ) async {
      await _pump(
        tester,
        _slider(
          customStyle: const StratumHorizontalSliderCustomStyle(label: _custom),
        ),
      );

      expect(_textStyle(tester, 'Volume').color, isSameColorAs(_custom));
      expect(
        _textStyle(tester, '0').color,
        isSameColorAs(fakeTheme.color.text.defaults.primary),
      );
    });

    testWidgets('custom style: a boundary label color paints both ends alone', (
      tester,
    ) async {
      await _pump(
        tester,
        _slider(
          customStyle: const StratumHorizontalSliderCustomStyle(
            boundaryLabel: _custom,
          ),
        ),
      );

      for (final text in ['0', '100']) {
        expect(_textStyle(tester, text).color, isSameColorAs(_custom));
      }
      expect(
        _textStyle(tester, 'Volume').color,
        isSameColorAs(fakeTheme.color.text.defaults.primary),
      );
    });

    testWidgets('custom style: a helper color paints the helper alone', (
      tester,
    ) async {
      await _pump(
        tester,
        _slider(
          customStyle: const StratumHorizontalSliderCustomStyle(
            helper: _custom,
          ),
        ),
      );

      expect(_textStyle(tester, 'Hint').color, isSameColorAs(_custom));
      expect(
        _textStyle(tester, 'Volume').color,
        isSameColorAs(fakeTheme.color.text.defaults.primary),
      );
    });

    testWidgets(
      'custom style: a marks color paints the ticks and tick labels',
      (tester) async {
        const style = StratumHorizontalSliderCustomStyle(marks: _custom);

        await _pump(tester, _slider(customStyle: style));
        expect(_tickColors(tester), {isSameColorAs(_custom)});

        await _pump(
          tester,
          _slider(tickLabels: ['A', 'B'], customStyle: style),
        );
        expect(_marks(tester).labelStyle.color, isSameColorAs(_custom));
        expect(
          _textStyle(tester, 'Hint').color,
          isSameColorAs(fakeTheme.color.text.defaults.secondary),
        );
      },
    );

    testWidgets('custom style: the track colors reach the rail, fill, handle, '
        'and ring', (tester) async {
      final color = fakeTheme.color;
      final normal = [
        color.background.defaults.surfaceStrong,
        color.button.primary.normal,
        color.button.primary.normal,
        color.background.defaults.normal,
      ];
      for (final (index, style) in const [
        StratumHorizontalSliderCustomStyle(rail: _custom),
        StratumHorizontalSliderCustomStyle(fill: _custom),
        StratumHorizontalSliderCustomStyle(handle: _custom),
        StratumHorizontalSliderCustomStyle(handleRing: _custom),
      ].indexed) {
        await _pump(tester, _slider(customStyle: style));

        final drawn = [
          _color(tester, _rail),
          _color(tester, _fill),
          _color(tester, _endHandle),
          _ringColor(tester),
        ];
        for (var part = 0; part < drawn.length; part++) {
          expect(
            drawn[part],
            isSameColorAs(part == index ? _custom : normal[part]),
            reason: 'field $index, part $part',
          );
        }
      }
    });
  });
}
