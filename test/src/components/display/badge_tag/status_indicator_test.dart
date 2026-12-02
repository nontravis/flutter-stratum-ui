import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Online';
const _longLabel = 'Alpha beta gamma delta epsilon zeta eta theta';
const _accessible = Color(0xFF102030);

Finder get _subject => find.byType(StratumStatusIndicator);
Finder get _row => find.byType(ChipRow);
Finder get _dot => find.byType(StratumStatusDot);

StratumThemeData get _light => defaultThemeSet.light;
StratumColorTokens get _tokens => _light.color;

Widget _indicator({
  String label = _label,
  StratumStatusIndicatorVariant? variant,
  ColorEnum color = ColorEnum.green,
  StratumDotPosition dotPosition = StratumDotPosition.start,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  int? maxLines,
  StratumChipStyle? customStyle,
}) => StratumStatusIndicator(
  label: label,
  variant: variant ?? StratumStatusIndicatorVariant.outline,
  color: color,
  dotPosition: dotPosition,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  maxLines: maxLines,
  customStyle: customStyle,
);

/// [child] on the page background of [theme], else the light theme: text
/// contrast reads against the surface an app paints behind the indicator.
Widget _pageHost(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final data = theme ?? _light;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
    textDirection: textDirection,
  );
}

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

Iterable<StratumThemeData> get _bundledThemes => [
  defaultThemeSet.light,
  defaultThemeSet.dark,
  defaultThemeSet.highContrastLight,
  defaultThemeSet.highContrastDark,
].nonNulls;

Widget _scaled(Widget child, {double scale = 2}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: _pageHost(child),
);

TextStyle _labelStyle(WidgetTester tester, [String label = _label]) =>
    tester.widget<Text>(find.text(label)).style!;

RenderParagraph _paragraph(WidgetTester tester, [String label = _label]) =>
    tester.renderObject<RenderParagraph>(find.text(label));

/// How many lines [label] draws in: the distinct tops of its glyph boxes.
int _lineCount(WidgetTester tester, String label) => _paragraph(tester, label)
    .getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: label.length),
    )
    .map((box) => box.top.round())
    .toSet()
    .length;

/// Matches a list of painted colors that holds [color].
Matcher _has(Color color) => anyElement(isSameColorAs(color));

/// The visible colors the indicator paints with [method], in paint order.
List<Color> _painted(WidgetTester tester, Symbol method) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_row),
    paints..everything((called, arguments) {
      if (called == method) {
        colors.addAll(arguments.whereType<Paint>().map((paint) => paint.color));
      }
      return true;
    }),
  );
  return colors.where((color) => color.a > 0).toList();
}

List<Color> _fills(WidgetTester tester) => _painted(tester, #drawRRect);

List<Color> _borders(WidgetTester tester) => _painted(tester, #drawDRRect);

void main() {
  group('StratumStatusIndicator accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labels pass in every '
        'variant', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final variant in StratumStatusIndicatorVariant.values)
                _indicator(variant: variant),
            ],
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast and labels: customStyle.labelColor replaces the '
        'label color', (tester) async {
      await tester.pumpWidget(
        _pageHost(
          _indicator(
            customStyle: const StratumChipStyle(labelColor: _accessible),
          ),
        ),
      );
      expect(_labelStyle(tester).color, isSameColorAs(_accessible));
    });

    testWidgets('contrast in every theme: the looks keep text contrast and '
        'the label paints the primary text color in each bundled theme', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final variant in StratumStatusIndicatorVariant.values)
                  _indicator(variant: variant),
              ],
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        for (final label in tester.widgetList<Text>(find.text(_label))) {
          expect(
            label.style!.color,
            isSameColorAs(theme.color.text.defaults.primary),
          );
        }
      }
      handle.dispose();
    });

    testWidgets('text scale: at twice the text size an unset maxLines label '
        'wraps with every word and no overflow, and maxLines 1 keeps one '
        'line', (tester) async {
      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _indicator(label: 'A'))),
      );
      final oneLine = _paragraph(tester, 'A').size.height;

      await tester.pumpWidget(
        _scaled(SizedBox(width: 160, child: _indicator(label: _longLabel))),
      );
      final wrapped = _paragraph(tester, _longLabel);
      expect(tester.takeException(), isNull);
      expect(wrapped.didExceedMaxLines, isFalse);
      expect(wrapped.size.height, greaterThan(oneLine * 1.5));

      await tester.pumpWidget(
        _scaled(
          SizedBox(
            width: 160,
            child: _indicator(label: _longLabel, maxLines: 1),
          ),
        ),
      );
      final limited = _paragraph(tester, _longLabel);
      expect(tester.takeException(), isNull);
      expect(limited.didExceedMaxLines, isTrue);
      expect(limited.size.height, oneLine);
    });

    testWidgets('text scale: at the unscaled size a long label ends in an '
        'ellipsis on one line', (tester) async {
      await tester.pumpWidget(
        _pageHost(SizedBox(width: 120, child: _indicator(label: _longLabel))),
      );
      expect(_paragraph(tester, _longLabel).didExceedMaxLines, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('screen reader: reads the label and leaves the dot out', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_indicator()));
      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('.')), findsOneWidget);
      expect(tester.getSemantics(find.text(_label)).label, _label);
      handle.dispose();
    });

    testWidgets('color-only meaning: the label names the status under every '
        'hue and under high contrast', (tester) async {
      for (final hue in ColorEnum.values) {
        await tester.pumpWidget(_pageHost(_indicator(color: hue)));
        expect(find.text(_label), findsOneWidget, reason: hue.name);
      }
      await tester.pumpWidget(_highContrastHost(_indicator()));
      await tester.pumpAndSettle();
      expect(find.text(_label), findsOneWidget);
      expect(_dot, findsOneWidget);
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(
        _pageHost(_indicator(), theme: defaultThemeSet.light),
      );
      final light = _fills(tester).first;
      await tester.pumpWidget(
        _pageHost(_indicator(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester).first, isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: a box fill shows and the label keeps the theme '
        'default', (tester) async {
      const magenta = Color(0xFFFF00FF);
      await tester.pumpWidget(_pageHost(_indicator()));
      final themedLabel = _labelStyle(tester).color!;
      await tester.pumpWidget(
        _pageHost(
          _indicator(
            customStyle: const StratumChipStyle(
              box: WidgetStyle(backgroundColor: magenta),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester), _has(magenta));
      expect(_labelStyle(tester).color, isSameColorAs(themedLabel));
    });
  });

  group('StratumStatusIndicator', () {
    testWidgets('the outline look paints the input fill and the normal '
        'border, and the ghost look paints neither', (tester) async {
      await tester.pumpWidget(_pageHost(_indicator()));
      expect(_fills(tester), _has(_tokens.background.control.input));
      expect(_borders(tester), _has(_tokens.border.defaults.normal));

      await tester.pumpWidget(
        _pageHost(_indicator(variant: StratumStatusIndicatorVariant.ghost)),
      );
      expect(_fills(tester), isNot(_has(_tokens.background.control.input)));
      expect(_borders(tester), isEmpty);
    });

    testWidgets('an indicator with no variant is the outline look', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(const StratumStatusIndicator(label: _label)),
      );
      expect(_fills(tester), _has(_tokens.background.control.input));
      expect(tester.widget<StratumStatusDot>(_dot).color, ColorEnum.green);
    });

    testWidgets('each size reads its height and label size from the theme '
        'ladder, with a medium weight on small only', (tester) async {
      final ladder = _light.component.statusIndicator;
      for (final size in const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        await tester.pumpWidget(
          themedHost(_indicator(size: size), theme: _light),
        );
        expect(
          tester.getSize(_subject).height,
          ladder.height(size),
          reason: size.name,
        );
        final style = tester.widget<ChipRow>(_row).labelStyle;
        expect(style.customSize, ladder.labelSize(size), reason: size.name);
        expect(
          style.fontWeight,
          size == WidgetSize.small ? FontWeight.w500 : FontWeight.w400,
          reason: size.name,
        );
      }
    });

    for (final fraction in const [0.25, 0.75]) {
      testWidgets('customHeight between two steps ($fraction) sets the height '
          'and keeps the lower step label style and dot side', (tester) async {
        final ladder = _light.component.statusIndicator;
        final lower = ladder.height(WidgetSize.medium);
        final upper = ladder.height(WidgetSize.large);
        final height = lower + (upper - lower) * fraction;
        await tester.pumpWidget(
          themedHost(_indicator(customHeight: height), theme: _light),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).height, height);
        final style = tester.widget<ChipRow>(_row).labelStyle;
        expect(style.customSize, ladder.labelSize(WidgetSize.medium));
        final row = tester.widget<ChipRow>(_row);
        expect(row.gap, ladder.gap(WidgetSize.medium));
        expect(
          row.box.padding,
          SpaceDirectional.insetSymmetric(
            horizontal: ladder.paddingX(WidgetSize.medium),
            vertical: ladder.paddingY(WidgetSize.medium),
          ),
        );
        expect(
          tester.getSize(_dot),
          Size.square(_light.component.statusDot.side(WidgetSize.medium)),
        );
      });
    }

    testWidgets('text scale: at twice the text size a custom height grows '
        'past itself with no overflow', (tester) async {
      final ladder = _light.component.statusIndicator;
      final lower = ladder.height(WidgetSize.medium);
      final height = lower + (ladder.height(WidgetSize.large) - lower) / 2;
      await tester.pumpWidget(
        _scaled(
          SizedBox(
            width: 160,
            child: _indicator(label: _longLabel, customHeight: height),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, greaterThan(height));
    });

    testWidgets('custom style: a box height wins over customHeight', (
      tester,
    ) async {
      final ladder = _light.component.statusIndicator;
      final custom = ladder.height(WidgetSize.large) + 10;
      await tester.pumpWidget(
        themedHost(
          _indicator(
            customHeight: ladder.height(WidgetSize.large),
            customStyle: StratumChipStyle(box: WidgetStyle(height: custom)),
          ),
          theme: _light,
        ),
      );
      expect(tester.getSize(_subject).height, custom);
    });

    testWidgets('each size reads its gap and padding from the theme '
        'ladder', (tester) async {
      final ladder = _light.component.statusIndicator;
      for (final size in const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        await tester.pumpWidget(
          themedHost(
            _indicator(
              size: size,
              variant: StratumStatusIndicatorVariant.ghost,
            ),
            theme: _light,
          ),
        );
        final dot = tester.getRect(_dot);
        final text = tester.getRect(find.text(_label));
        expect(text.left - dot.right, ladder.gap(size), reason: size.name);
        expect(
          dot.left - tester.getRect(_subject).left,
          ladder.paddingX(size),
          reason: size.name,
        );
        expect(
          tester.widget<ChipRow>(_row).box.padding,
          SpaceDirectional.insetSymmetric(
            horizontal: ladder.paddingX(size),
            vertical: ladder.paddingY(size),
          ),
          reason: size.name,
        );
      }
    });

    testWidgets('the corner radius is the theme full radius', (tester) async {
      await tester.pumpWidget(themedHost(_indicator(), theme: _light));
      expect(
        tester.widget<ChipRow>(_row).box.borderRadius,
        BorderRadius.circular(
          StratumTheme.of(tester.element(_subject)).radius.full,
        ),
      );
    });

    testWidgets('color reaches the inner dot', (tester) async {
      for (final hue in ColorEnum.values) {
        await tester.pumpWidget(_pageHost(_indicator(color: hue)));
        expect(tester.widget<StratumStatusDot>(_dot).color, hue);
      }
    });

    testWidgets('dotPosition start puts the dot before the label and end '
        'after it', (tester) async {
      await tester.pumpWidget(_pageHost(_indicator()));
      expect(
        tester.getCenter(_dot).dx,
        lessThan(tester.getCenter(find.text(_label)).dx),
      );
      await tester.pumpWidget(
        _pageHost(_indicator(dotPosition: StratumDotPosition.end)),
      );
      expect(
        tester.getCenter(_dot).dx,
        greaterThan(tester.getCenter(find.text(_label)).dx),
      );
    });

    testWidgets('under right-to-left text dotPosition start puts the dot on '
        'the right and end on the left', (tester) async {
      await tester.pumpWidget(
        _pageHost(_indicator(), textDirection: TextDirection.rtl),
      );
      expect(
        tester.getCenter(_dot).dx,
        greaterThan(tester.getCenter(find.text(_label)).dx),
      );
      await tester.pumpWidget(
        _pageHost(
          _indicator(dotPosition: StratumDotPosition.end),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getCenter(_dot).dx,
        lessThan(tester.getCenter(find.text(_label)).dx),
      );
    });

    testWidgets('an empty label asserts in debug', (tester) async {
      expect(
        () => StratumStatusIndicator(label: ''),
        throwsAssertionNaming('StratumStatusIndicator.label'),
      );
    });

    testWidgets('custom width sets the chip width and centers its label', (
      tester,
    ) async {
      final stepHeight = _light.component.statusIndicator.height(
        WidgetSize.large,
      );
      await tester.pumpWidget(
        themedHost(_indicator(size: WidgetSize.large), theme: _light),
      );
      final stepStyle = _labelStyle(tester);

      await tester.pumpWidget(
        themedHost(
          _indicator(size: WidgetSize.large, customWidth: 300),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'wider than the label');
      expect(tester.getSize(_subject).width, 300);
      final content = Rect.fromPoints(
        tester.getTopLeft(_dot),
        tester.getBottomRight(find.text(_label)),
      );
      expect(content.center.dx, closeTo(tester.getCenter(_subject).dx, 0.5));
      final style = _labelStyle(tester);
      expect(style.fontSize, stepStyle.fontSize);
      expect(style.fontWeight, stepStyle.fontWeight);

      await tester.pumpWidget(
        themedHost(
          _indicator(
            size: WidgetSize.large,
            label: _longLabel,
            customWidth: 60,
          ),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'narrower than the label');
      expect(tester.getSize(_subject).width, 60);
      expect(_lineCount(tester, _longLabel), greaterThanOrEqualTo(2));
      expect(tester.getSize(_subject).height, greaterThan(stepHeight));

      await tester.pumpWidget(
        themedHost(
          _indicator(
            size: WidgetSize.large,
            label: _longLabel,
            customWidth: 80,
            maxLines: 2,
          ),
          theme: _light,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'a line limit');
      final paragraph = _paragraph(tester, _longLabel);
      expect(_lineCount(tester, _longLabel), 2);
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(
        tester.widget<Text>(find.text(_longLabel)).overflow,
        TextOverflow.ellipsis,
      );
    });

    testWidgets('custom width never clips the dot at either end', (
      tester,
    ) async {
      for (final position in StratumDotPosition.values) {
        await tester.pumpWidget(
          themedHost(
            _indicator(customWidth: 10, dotPosition: position),
            theme: _light,
          ),
        );
        expect(tester.takeException(), isNull, reason: position.name);
        final box = tester.getRect(_subject);
        final dot = tester.getRect(_dot);
        final label = tester.getRect(find.text(_label));
        expect(box.width, greaterThan(10), reason: position.name);
        expect(dot.left, greaterThanOrEqualTo(box.left));
        expect(dot.right, lessThanOrEqualTo(box.right));
        expect(label.width, greaterThan(0));
        expect(label.left, greaterThanOrEqualTo(box.left));
        expect(label.right, lessThanOrEqualTo(box.right));
      }
    });
  });
}
