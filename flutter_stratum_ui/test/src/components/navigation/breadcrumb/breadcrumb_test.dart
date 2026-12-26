import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_section.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/stratum_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';
import '../../common/fakes/semantics_probes.dart';

const _items = [
  StratumBreadcrumbItem(label: 'Home'),
  StratumBreadcrumbItem(label: 'Shop'),
  StratumBreadcrumbItem(label: 'Shoes'),
];

Widget _widget({
  WidgetSize? size,
  double? customHeight,
  StratumBreadcrumbSeparator separator =
      const StratumBreadcrumbSeparator.arrow(),
  StratumBreadcrumbMetrics? metrics,
}) => StratumBreadcrumb(
  items: _items,
  size: size,
  customHeight: customHeight,
  separator: separator,
  metrics: metrics,
);

Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

StratumTheme _tokens(WidgetTester tester, Finder at) =>
    StratumTheme.of(tester.element(at));

/// The padding, radius, and text style the design gives each step.
({EdgeInsetsDirectional padding, double radius, StratumTextStyle text}) _look(
  StratumTheme theme,
  WidgetSize step,
) => switch (step) {
  WidgetSize.large => (
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: theme.space.xs,
      vertical: theme.space.xs3,
    ),
    radius: theme.radius.md,
    text: StratumTextStyle.body.s14,
  ),
  WidgetSize.medium => (
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: theme.space.xs2,
      vertical: theme.space.xs4,
    ),
    radius: theme.radius.sm,
    text: StratumTextStyle.body.s14,
  ),
  _ => (
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: theme.space.xs3,
      vertical: theme.space.xs4,
    ),
    radius: theme.radius.xs,
    text: StratumTextStyle.body.s12,
  ),
};

/// The style of the face a part paints, the second box under it: the first is
/// the tap surface's.
WidgetStyle _styleOf(WidgetTester tester, Finder part) => tester
    .widget<ContainerLayout>(
      find.descendant(of: part, matching: find.byType(ContainerLayout)).at(1),
    )
    .style!;

/// The face a part paints, the second box under it.
Finder _faceOf(Finder part) =>
    find.descendant(of: part, matching: find.byType(ContainerLayout)).at(1);

/// The size of the face a part paints, which the tap size's padding leaves
/// alone.
Size _paintedSize(WidgetTester tester, Finder part) =>
    tester.getSize(_faceOf(part));

Finder get _sections => find.byType(BreadcrumbSection);

/// How far the breadcrumb's row can scroll; 0 while it fits.
double _maxScrollExtent(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable))
    .position
    .maxScrollExtent;

const List<WidgetSize> _stepsOf = [
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
];

void main() {
  labelMergesIntoParentTest(
    subject: 'a plain section',
    label: 'Home',
    part: BreadcrumbSection(
      label: 'Home',
      step: WidgetSize.medium,
      metrics: StratumBreadcrumbMetrics.of(WidgetSize.medium),
    ),
  );

  fillMotionTests(
    subject: 'a section link',
    build: (theme) => _pageHost(
      StratumBreadcrumb(
        items: [
          StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
          const StratumBreadcrumbItem(label: 'Shop'),
        ],
      ),
      theme: theme,
    ),
    part: _sections.first,
    hoverFill: (tester) =>
        _tokens(tester, _sections.first).color.state.hoverLight,
    pressFill: (tester) =>
        _tokens(tester, _sections.first).color.state.pressLight,
  );

  testWidgets('an empty item list takes no space and adds no semantics '
      'node', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      final baseline = await semanticsNodeCountBeside(
        tester,
        const SizedBox.shrink(),
      );

      final withEmpty = await semanticsNodeCountBeside(
        tester,
        const StratumBreadcrumb(items: []),
      );

      expect(tester.getSize(find.byType(StratumBreadcrumb)), Size.zero);
      expect(withEmpty, baseline);
    } finally {
      handle.dispose();
    }
  });

  group('section links at each size', () {
    for (final (step, height) in [
      (WidgetSize.small, 24.0),
      (WidgetSize.medium, 32.0),
      (WidgetSize.large, 36.0),
    ]) {
      testWidgets('a ${step.name} section link keeps its height, padding, '
          'radius, and text style', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: step)));

        final theme = _tokens(tester, _sections.first);
        final expected = _look(theme, step);
        for (var index = 0; index < _items.length; index++) {
          final part = _sections.at(index);
          final style = _styleOf(tester, part);
          expect(_paintedSize(tester, part).height, height);
          expect(style.padding, expected.padding);
          expect(style.borderRadius, BorderRadius.circular(expected.radius));
          final text = tester.widget<Text>(
            find.descendant(of: part, matching: find.byType(Text)),
          );
          expect(
            text.style!.fontSize,
            expected.text.build(tester.element(part)).fontSize,
          );
          expect(
            text.style!.color,
            index == _items.length - 1
                ? theme.color.transparent.p100Inverse
                : theme.color.text.defaults.primary,
          );
        }
      });

      testWidgets('a ${step.name} section link puts its gap between the '
          'icon and the label', (tester) async {
        final metrics = StratumBreadcrumbMetrics.of(step);
        await tester.pumpWidget(
          themedHost(
            BreadcrumbSection(
              label: 'Home',
              step: step,
              metrics: metrics,
              icon: const SizedBox(key: Key('icon')),
            ),
          ),
        );

        final iconRight = tester.getRect(find.byKey(const Key('icon'))).right;
        final labelLeft = tester.getRect(find.text('Home')).left;
        expect(labelLeft - iconRight, metrics.gap);
        expect(
          tester.getSize(find.byKey(const Key('icon'))).width,
          metrics.icon,
        );
      });
    }

    testWidgets('a section link left-pads by the start inset and mirrors in '
        'right-to-left text', (tester) async {
      Widget host(TextDirection direction) =>
          themedHost(_widget(size: WidgetSize.large), textDirection: direction);
      await tester.pumpWidget(host(TextDirection.ltr));
      final part = _sections.first;
      final inset = _look(
        _tokens(tester, part),
        WidgetSize.large,
      ).padding.start;
      expect(
        tester.getRect(find.text('Home')).left - tester.getRect(part).left,
        inset,
      );

      await tester.pumpWidget(host(TextDirection.rtl));
      expect(
        tester.getRect(part).right - tester.getRect(find.text('Home')).right,
        inset,
      );
    });

    testWidgets('a hovered section link fills with the hover color and a '
        'pressed one with the press color', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final theme = _tokens(tester, _sections.first);
      WidgetStyle styleOf(FullWidgetState state) => BreadcrumbSection.styleOf(
        theme,
        step: WidgetSize.medium,
        metrics: StratumBreadcrumbMetrics.of(WidgetSize.medium),
        state: state,
      );

      expect(styleOf(FullWidgetState.normal).backgroundColor, isNull);
      expect(styleOf(FullWidgetState.disabled).backgroundColor, isNull);
      expect(
        styleOf(FullWidgetState.hovered).backgroundColor,
        theme.color.state.hoverLight,
      );
      expect(
        styleOf(FullWidgetState.pressed).backgroundColor,
        theme.color.state.pressLight,
      );
    });
  });

  group('separators', () {
    testWidgets('an arrow separator draws a caret between sections, one fewer '
        'than the sections', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));

      expect(
        find.byType(BreadcrumbSeparator),
        findsNWidgets(_items.length - 1),
      );
      expect(find.byIcon(PhosphorIconsRegular.caretRight), findsNWidgets(2));
    });

    for (final (step, kind, box, caret) in [
      (WidgetSize.small, const StratumBreadcrumbSeparator.arrow(), 16.0, 16.0),
      (WidgetSize.medium, const StratumBreadcrumbSeparator.arrow(), 16.0, 16.0),
      (WidgetSize.large, const StratumBreadcrumbSeparator.arrow(), 16.0, 16.0),
      (WidgetSize.small, const StratumBreadcrumbSeparator.slash(), 8.0, null),
      (WidgetSize.medium, const StratumBreadcrumbSeparator.slash(), 8.0, null),
      (WidgetSize.large, const StratumBreadcrumbSeparator.slash(), 8.0, null),
    ]) {
      testWidgets('a ${kind.runtimeType} separator box at the ${step.name} '
          'size is ${box}px wide and its caret ${caret ?? 'none'}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(size: step, separator: kind)),
        );

        final size = tester.getSize(find.byType(BreadcrumbSeparator).first);
        expect(size.width, box);
        expect(size.height, step == WidgetSize.small ? 16 : 24);
        if (caret != null) {
          expect(
            tester.getSize(find.byIcon(PhosphorIconsRegular.caretRight).first),
            Size.square(caret),
          );
        }
      });
    }

    for (final (step, kind, mark) in [
      for (final step in _stepsOf) ...[
        (step, const StratumBreadcrumbSeparator.slash(), '/'),
        (step, const StratumBreadcrumbSeparator.text('•'), '•'),
      ],
    ]) {
      testWidgets('a "$mark" mark at the ${step.name} size is centered on its '
          'box and the label, and clips nothing', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(size: step, separator: kind),
            theme: _tallLineTheme(),
          ),
        );

        final box = find.byType(BreadcrumbSeparator).first;
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(mark).first,
        );
        final line = paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: mark.length),
            )
            .first;
        final lineCenter =
            paragraph.localToGlobal(Offset.zero).dy +
            (line.top + line.bottom) / 2;
        expect(lineCenter, closeTo(tester.getCenter(box).dy, 0.01));
        expect(
          tester.getCenter(box).dy,
          closeTo(tester.getCenter(find.text('Home')).dy, 0.01),
        );
        expect(
          find.descendant(of: box, matching: find.byType(ClipRect)),
          findsNothing,
        );
      });
    }

    testWidgets('a slash separator draws a slash in the text separator style', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(separator: const StratumBreadcrumbSeparator.slash()),
        ),
      );

      expect(find.text('/'), findsNWidgets(2));
      expect(
        tester.widget<Text>(find.text('/').first).style!.color,
        _tokens(tester, _sections.first).color.icon.defaults.tertiary,
      );
      expect(find.byIcon(PhosphorIconsRegular.caretRight), findsNothing);
    });

    testWidgets('a text separator draws the caller mark in the tertiary icon '
        'color at a quarter opacity and the regular 14 style', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(separator: const StratumBreadcrumbSeparator.text('•')),
        ),
      );

      final theme = _tokens(tester, _sections.first);
      final style = tester.widget<Text>(find.text('•').first).style!;
      expect(find.text('•'), findsNWidgets(2));
      expect(
        style.fontSize,
        StratumTextStyle.body.s14
            .build(tester.element(find.text('•').first))
            .fontSize,
      );
      expect(style.color, theme.color.icon.defaults.tertiary);
      expect(tester.getSize(find.byType(BreadcrumbSeparator).first).height, 24);
    });

    test('an empty text separator mark throws naming the prop', () {
      expect(
        () => StratumBreadcrumbSeparator.text(''),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            'StratumBreadcrumbSeparator.mark must not be empty',
          ),
        ),
      );
    });
  });

  group('sizing', () {
    testWidgets('metrics replace the height of the step for this breadcrumb', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            size: WidgetSize.medium,
            metrics: StratumBreadcrumbMetrics.of(WidgetSize.medium)
                .copyWith(height: 40),
          ),
        ),
      );

      for (var index = 0; index < _items.length; index++) {
        expect(_paintedSize(tester, _sections.at(index)).height, 40);
      }
    });

    testWidgets('a custom height between two steps draws each section link at '
        'that height with the text and padding of the step below', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(customHeight: 34)));

      final expected = _look(
        _tokens(tester, _sections.first),
        WidgetSize.medium,
      );
      for (var index = 0; index < _items.length; index++) {
        final part = _sections.at(index);
        expect(_paintedSize(tester, part).height, moreOrLessEquals(34));
        expect(_styleOf(tester, part).padding, expected.padding);
        final text = tester.widget<Text>(
          find.descendant(of: part, matching: find.byType(Text)),
        );
        expect(
          text.style!.fontSize,
          expected.text.build(tester.element(part)).fontSize,
        );
      }
    });

    testWidgets('metrics sit below a custom height', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            customHeight: 34,
            metrics: StratumBreadcrumbMetrics.of(WidgetSize.small)
                .copyWith(height: 40),
          ),
        ),
      );

      expect(
        _paintedSize(tester, _sections.first).height,
        moreOrLessEquals(34),
      );
    });
  });

  group('StratumBreadcrumb accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_widget()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(_pageHost(_widget(), theme: theme));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    for (final step in _stepsOf) {
      testWidgets('text scale: at twice the text size the ${step.name} link '
          'grows past its step height, the icon box and the separator keep '
          'their size, and nothing overflows', (tester) async {
        Widget breadcrumb(double scale, StratumBreadcrumbSeparator separator) =>
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: themedHost(
                StratumBreadcrumb(
                  items: const [
                    StratumBreadcrumbItem(
                      label: 'Home',
                      icon: Icon(PhosphorIconsRegular.x, key: Key('icon')),
                    ),
                    StratumBreadcrumbItem(label: 'Shop'),
                  ],
                  size: step,
                  separator: separator,
                ),
              ),
            );
        Size face() => tester.getSize(
          find
              .descendant(
                of: _sections.first,
                matching: find.byType(ContainerLayout),
              )
              .at(1),
        );

        await tester.pumpWidget(
          breadcrumb(1, const StratumBreadcrumbSeparator.arrow()),
        );
        final plain = face();
        final separator = tester.getSize(find.byType(BreadcrumbSeparator));
        await tester.pumpWidget(
          breadcrumb(2, const StratumBreadcrumbSeparator.arrow()),
        );

        expect(tester.takeException(), isNull);
        expect(face().height, greaterThan(plain.height));
        expect(
          tester.getSize(find.byKey(const Key('icon'))),
          Size.square(StratumBreadcrumbMetrics.of(step).icon),
        );
        expect(
          tester.getSize(find.byType(BreadcrumbSeparator)).height,
          separator.height,
        );

        await tester.pumpWidget(
          breadcrumb(2, const StratumBreadcrumbSeparator.slash()),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('text scale: at twice the text size a custom height link '
        'holds its label and nothing overflows', (tester) async {
      Widget breadcrumb(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(_widget(customHeight: 34)),
      );

      await tester.pumpWidget(breadcrumb(2));

      expect(tester.takeException(), isNull);
      for (var index = 0; index < _items.length; index++) {
        final part = _sections.at(index);
        final label = find.descendant(of: part, matching: find.byType(Text));
        expect(
          _paintedSize(tester, part).height,
          greaterThanOrEqualTo(tester.getSize(label).height),
        );
      }
    });

    testWidgets('text scale: at twice the text size a custom width keeps its '
        'width, fits the labels to it, and nothing overflows', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            const StratumBreadcrumb(
              customWidth: 300,
              items: [
                StratumBreadcrumbItem(label: 'Home'),
                StratumBreadcrumbItem(label: 'Quarterly financial reports'),
                StratumBreadcrumbItem(label: 'Current'),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumBreadcrumb)).width, 300);
      for (var index = 0; index < 3; index++) {
        final part = _sections.at(index);
        final label = find.descendant(of: part, matching: find.byType(Text));
        expect(
          _paintedSize(tester, part).height,
          greaterThanOrEqualTo(tester.getSize(label).height),
        );
      }
    });

    testWidgets('theme look: the label color follows the theme', (
      tester,
    ) async {
      Color labelColor() =>
          tester.widget<Text>(find.text('Home')).style!.color!;

      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = labelColor();
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();

      expect(labelColor(), isNot(isSameColorAs(light)));
    });
  });

  group('item icons and the disabled flag', () {
    const icon = Icon(PhosphorIconsRegular.x, key: Key('icon'));

    Widget breadcrumb(
      List<StratumBreadcrumbItem> items, {
      WidgetSize? size,
      StratumBreadcrumbMetrics? metrics,
    }) => themedHost(
      StratumBreadcrumb(items: items, size: size, metrics: metrics),
    );

    for (final step in _stepsOf) {
      testWidgets('an item icon draws at the ${step.name} box', (tester) async {
        await tester.pumpWidget(
          breadcrumb(const [
            StratumBreadcrumbItem(label: 'Home', icon: icon),
          ], size: step),
        );

        expect(
          tester.getSize(find.byKey(const Key('icon'))),
          Size.square(StratumBreadcrumbMetrics.of(step).icon),
        );
      });
    }

    testWidgets('an enabled item icon takes the idle icon color at full '
        'opacity', (tester) async {
      await tester.pumpWidget(
        breadcrumb(const [StratumBreadcrumbItem(label: 'Home', icon: icon)]),
      );

      final theme = _tokens(tester, find.byKey(const Key('icon')));
      expect(
        glyphColor(tester, find.byKey(const Key('icon'))),
        theme.color.icon.defaults.primary,
      );
      expect(paintedOpacity(tester, find.byKey(const Key('icon'))), 1);
    });

    testWidgets('a disabled item icon keeps the idle icon color '
        'at half opacity', (tester) async {
      await tester.pumpWidget(
        breadcrumb(const [
          StratumBreadcrumbItem(label: 'Home', icon: icon, disabled: true),
          StratumBreadcrumbItem(label: 'Shop'),
        ]),
      );

      final theme = _tokens(tester, find.byKey(const Key('icon')));
      expect(
        glyphColor(tester, find.byKey(const Key('icon'))),
        theme.color.icon.defaults.primary,
      );
      expect(paintedOpacity(tester, find.byKey(const Key('icon'))), 0.5);
    });

    testWidgets('a gap override of the breadcrumb sits between an item icon '
        'and its label, and draws only with an icon', (tester) async {
      final metrics = StratumBreadcrumbMetrics.of(WidgetSize.medium)
          .copyWith(gap: 13);
      await tester.pumpWidget(
        breadcrumb(
          const [StratumBreadcrumbItem(label: 'Home', icon: icon)],
          size: WidgetSize.medium,
          metrics: metrics,
        ),
      );
      final withIcon =
          tester.getRect(find.text('Home')).left -
          tester.getRect(find.byKey(const Key('icon'))).right;
      expect(withIcon, 13);

      await tester.pumpWidget(
        breadcrumb(
          const [StratumBreadcrumbItem(label: 'Home')],
          size: WidgetSize.medium,
          metrics: metrics,
        ),
      );
      final section = find.ancestor(
        of: find.text('Home'),
        matching: find.byType(BreadcrumbSection),
      );
      final padding = _look(
        _tokens(tester, section),
        WidgetSize.medium,
      ).padding;
      expect(
        _paintedSize(tester, section).width,
        tester.getSize(find.text('Home')).width + padding.horizontal,
      );
    });
  });

  group('navigation region and links', () {
    Widget localized(Widget child, {Locale locale = const Locale('en')}) =>
        themedHost(
          Localizations(
            locale: locale,
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: child,
          ),
        );

    SemanticsNode regionOf(WidgetTester tester) => find.semantics
        .byPredicate(
          (node) => node.getSemanticsData().role == SemanticsRole.navigation,
        )
        .evaluate()
        .single;

    Widget linked({
      String? semanticsLabel,
      VoidCallback? onHome,
      bool disabledShop = false,
    }) => StratumBreadcrumb(
      semanticsLabel: semanticsLabel,
      items: [
        StratumBreadcrumbItem(label: 'Home', onPressed: onHome),
        StratumBreadcrumbItem(
          label: 'Shop',
          onPressed: () {},
          disabled: disabledShop,
        ),
        const StratumBreadcrumbItem(label: 'Shoes'),
      ],
    );

    testWidgets('screen reader: the row is one navigation region and each '
        'section is one link that reads its full label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(localized(linked(onHome: () {})));

      final region = regionOf(tester);

      expect(
        region,
        matchesSemantics(
          label: 'Breadcrumb',
          scopesRoute: false,
          children: [
            // The scroll view the row sits in, idle while the row fits.
            matchesSemantics(
              hasImplicitScrolling: true,
              children: [
                matchesSemantics(
                  label: 'Home',
                  isLink: true,
                  hasTapAction: true,
                  hasFocusAction: true,
                  isEnabled: true,
                  hasEnabledState: true,
                  isFocusable: true,
                ),
                matchesSemantics(
                  label: 'Shop',
                  isLink: true,
                  hasTapAction: true,
                  hasFocusAction: true,
                  isEnabled: true,
                  hasEnabledState: true,
                  isFocusable: true,
                ),
                matchesSemantics(label: 'Shoes, current page'),
              ],
            ),
          ],
        ),
      );
      expect(region.getSemanticsData().role, SemanticsRole.navigation);
      handle.dispose();
    });

    testWidgets('screen reader: a disabled section is a link that reads '
        'disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(localized(linked(disabledShop: true)));

      final shop = tester.getSemantics(find.text('Shop'));

      expect(shop.getSemanticsData().flagsCollection.isLink, isTrue);
      expect(
        shop.getSemanticsData().flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      handle.dispose();
    });

    testWidgets('screen reader: a separator adds no semantics node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        localized(
          const StratumBreadcrumb(
            items: [
              StratumBreadcrumbItem(label: 'Home'),
              StratumBreadcrumbItem(label: 'Shop'),
            ],
          ),
        ),
      );
      final withArrow = semanticsNodeCount(tester);

      await tester.pumpWidget(
        localized(
          const StratumBreadcrumb(
            items: [
              StratumBreadcrumbItem(label: 'Home'),
              StratumBreadcrumbItem(label: 'Shop'),
            ],
            separator: StratumBreadcrumbSeparator.text('>'),
          ),
        ),
      );

      expect(semanticsNodeCount(tester), withArrow);
      expect(find.bySemanticsLabel('>'), findsNothing);
      expect(find.bySemanticsLabel('/'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: activating a link calls the item onPressed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(localized(linked(onHome: () => pressed++)));

      tester.semantics.tap(find.semantics.byLabel('Home'));
      await tester.pump();

      expect(pressed, 1);
      handle.dispose();
    });

    testWidgets('a disabled section with an onPressed never calls it on a '
        'tap', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _pageHost(
          StratumBreadcrumb(
            items: [
              StratumBreadcrumbItem(
                label: 'Home',
                onPressed: () => pressed++,
                disabled: true,
              ),
              const StratumBreadcrumbItem(label: 'Shop'),
            ],
          ),
        ),
      );

      await tester.tap(_sections.first);
      await tester.pump();

      expect(pressed, 0);
    });

    testWidgets('a hovered or pressed section link with an onPressed adds '
        'no overlay of the tap surface over its own fill', (tester) async {
      await tester.pumpWidget(_pageHost(linked(onHome: () {})));
      Iterable<DecoratedBox> overlays() => tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: _sections.first,
              matching: find.byType(DecoratedBox),
            ),
          )
          .where(
            (box) =>
                box.position == DecorationPosition.foreground &&
                box.decoration is BoxDecoration &&
                (box.decoration as BoxDecoration).color != null,
          );

      await hoverOver(tester, _sections.first);
      await tester.pumpAndSettle();
      expect(overlays(), isEmpty);

      final gesture = await tester.startGesture(
        tester.getCenter(_sections.first),
      );
      await tester.pumpAndSettle();

      expect(overlays(), isEmpty);
      expect(
        paintedFill(tester, _sections.first),
        _tokens(tester, _sections.first).color.state.pressLight,
      );
      await gesture.up();
    });

    testWidgets('the region reads the built-in label in English and Thai', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(localized(linked()));
      expect(regionOf(tester).label, 'Breadcrumb');

      await tester.pumpWidget(localized(linked(), locale: const Locale('th')));

      expect(regionOf(tester).label, 'เส้นทางนำทาง');
      handle.dispose();
    });

    testWidgets('the region reads the caller label in both locales', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final locale in const [Locale('en'), Locale('th')]) {
        await tester.pumpWidget(
          localized(linked(semanticsLabel: 'You are here'), locale: locale),
        );

        expect(regionOf(tester).label, 'You are here');
      }
      handle.dispose();
    });

    test('an empty semanticsLabel asserts and names the prop', () {
      expect(
        () => StratumBreadcrumb(items: _items, semanticsLabel: ''),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            'StratumBreadcrumb.semanticsLabel must not be empty; pass null '
                'for the built-in label.',
          ),
        ),
      );
    });

    testWidgets('the row is as wide as its content inside a wide parent', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 800,
            child: Align(alignment: Alignment.topLeft, child: _widget()),
          ),
        ),
      );

      final first = tester.getRect(_sections.first);
      final last = tester.getRect(_sections.last);

      expect(
        tester.getSize(find.byType(StratumBreadcrumb)).width,
        moreOrLessEquals(last.right - first.left),
      );
      expect(
        tester.getSize(find.byType(StratumBreadcrumb)).width,
        lessThan(800),
      );
    });
  });

  group('current page section', () {
    Widget localized(Widget child, {Locale locale = const Locale('en')}) =>
        themedHost(
          Localizations(
            locale: locale,
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: child,
          ),
        );

    Widget trail({
      VoidCallback? onLast,
      String? currentPageLabel,
      bool single = false,
    }) => FocusScope(
      child: FocusTraversalGroup(
        child: StratumBreadcrumb(
          currentPageLabel: currentPageLabel,
          items: [
            if (!single) StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
            StratumBreadcrumbItem(label: 'Shoes', onPressed: onLast),
          ],
        ),
      ),
    );

    /// Moves focus one step on, inside the scope [trail] sits in.
    void tab(WidgetTester tester) =>
        FocusScope.of(tester.element(_sections.first)).nextFocus();

    bool focusIsIn(Finder part) {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null) return false;
      return find
          .descendant(
            of: part,
            matching: find.byElementPredicate((element) => element == focused),
          )
          .evaluate()
          .isNotEmpty;
    }

    testWidgets('the last section draws no tap surface and ignores a tap '
        'though its item has an onPressed', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(_pageHost(trail(onLast: () => pressed++)));

      await tester.tap(_sections.last);
      await tester.pump();

      expect(pressed, 0);
      expect(
        find.descendant(
          of: _sections.last,
          matching: find.byType(StratumInkWell),
        ),
        findsNothing,
      );
    });

    testWidgets('the last section is no link and takes no Tab stop while '
        'an earlier section is both', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(trail(onLast: () {})));

      final flags = tester
          .getSemantics(find.text('Shoes'))
          .getSemanticsData()
          .flagsCollection;
      expect(flags.isLink, isFalse);
      expect(
        tester
            .getSemantics(find.text('Home'))
            .getSemanticsData()
            .flagsCollection
            .isLink,
        isTrue,
      );

      tab(tester);
      await tester.pump();
      expect(focusIsIn(_sections.first), isTrue);
      tab(tester);
      await tester.pump();
      expect(focusIsIn(_sections.last), isFalse);
      handle.dispose();
    });

    testWidgets('a one-item breadcrumb draws that item as the current '
        'section with no link flag and no Tab stop', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(trail(single: true, onLast: () {})));

      expect(
        tester
            .getSemantics(find.text('Shoes'))
            .getSemanticsData()
            .flagsCollection
            .isLink,
        isFalse,
      );
      expect(
        tester.getSemantics(find.text('Shoes')).label,
        endsWith('current page'),
      );
      tab(tester);
      await tester.pump();
      expect(focusIsIn(_sections.first), isFalse);
      handle.dispose();
    });

    for (final (locale, marker) in const [
      (Locale('en'), 'current page'),
      (Locale('th'), 'หน้าปัจจุบัน'),
    ]) {
      testWidgets('screen reader: the last section label ends with the '
          'built-in marker in ${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(localized(trail(), locale: locale));

        final label = tester.getSemantics(find.text('Shoes')).label;

        expect(label, startsWith('Shoes'));
        expect(label, endsWith(marker));
        expect(tester.getSemantics(find.text('Home')).label, 'Home');
        handle.dispose();
      });

      testWidgets('screen reader: the last section label ends with '
          'currentPageLabel in ${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          localized(trail(currentPageLabel: 'you are here'), locale: locale),
        );

        expect(
          tester.getSemantics(find.text('Shoes')).label,
          endsWith('you are here'),
        );
        handle.dispose();
      });
    }

    test('an empty currentPageLabel asserts and names the prop', () {
      expect(
        () => StratumBreadcrumb(items: _items, currentPageLabel: ''),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            'StratumBreadcrumb.currentPageLabel must not be empty; pass null '
                'for the built-in marker.',
          ),
        ),
      );
    });

    testWidgets('the current section reads a stronger text color than a link: '
        'the full-strength ink against the plain text token', (tester) async {
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final theme = _tokens(tester, _sections.first);
      Color? colorOf(String label) =>
          tester.widget<Text>(find.text(label)).style!.color;

      expect(colorOf('Shoes'), theme.color.transparent.p100Inverse);
      expect(colorOf('Shop'), theme.color.text.defaults.primary);
      expect(
        colorOf('Shoes'),
        isNot(isSameColorAs(theme.color.text.defaults.primary)),
      );
    });

    for (final (name, mode, contrastMode) in const [
      ('light', ThemeMode.light, StratumHighContrastMode.off),
      ('dark', ThemeMode.dark, StratumHighContrastMode.off),
      ('high contrast', ThemeMode.light, StratumHighContrastMode.on),
    ]) {
      testWidgets('contrast and labels: the current section text against '
          'its page reaches 4.5:1 in the $name theme', (tester) async {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            highContrast: contrastMode,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (context) => ColoredBox(
                  color: StratumTheme.of(context)
                      .color
                      .background
                      .defaults
                      .normal,
                  child: Center(child: trail()),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final page = _tokens(
          tester,
          _sections.last,
        ).color.background.defaults.normal;
        final text = tester.widget<Text>(find.text('Shoes')).style!.color!;

        expect(
          contrastRatio(Color.alphaBlend(text, page), page),
          greaterThanOrEqualTo(4.5),
        );
      });
    }

    testWidgets('a disabled last item is not dimmed and reads no disabled '
        'state, since it is the page shown', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          const StratumBreadcrumb(
            items: [
              StratumBreadcrumbItem(label: 'Home'),
              StratumBreadcrumbItem(label: 'Shoes', disabled: true),
            ],
          ),
        ),
      );

      expect(paintedOpacity(tester, find.text('Shoes')), 1);
      expect(
        tester
            .getSemantics(find.text('Shoes'))
            .getSemanticsData()
            .flagsCollection
            .isEnabled,
        isNot(Tristate.isFalse),
      );
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast the current '
        'section differs by its missing link flag and hover look', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: trail(onLast: () {})),
          ),
        ),
      );
      final hover = _tokens(tester, _sections.first).color.state.hoverLight;

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_sections.first));
      await tester.pumpAndSettle();
      expect(paintedFill(tester, _sections.first), hover);

      await mouse.moveTo(tester.getCenter(_sections.last));
      await tester.pumpAndSettle();
      expect(paintedFill(tester, _sections.last), isNull);
      expect(
        tester
            .getSemantics(find.text('Shoes'))
            .getSemanticsData()
            .flagsCollection
            .isLink,
        isFalse,
      );
      handle.dispose();
    });
  });

  group('keyboard and pointer reach', () {
    Widget trail({
      VoidCallback? onHome,
      VoidCallback? onShop,
      VoidCallback? onShoes,
    }) => Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: _pageHost(
            StratumBreadcrumb(
              items: [
                StratumBreadcrumbItem(
                  label: 'Home',
                  onPressed: onHome ?? () {},
                ),
                StratumBreadcrumbItem(
                  label: 'Shop',
                  onPressed: onShop ?? () {},
                ),
                StratumBreadcrumbItem(
                  label: 'Shoes',
                  onPressed: onShoes ?? () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Finder ringOf(Finder part) =>
        find.descendant(of: part, matching: find.byType(StratumFocusBorder));

    /// The colors of the rings [part] paints, in paint order: what a user sees,
    /// never the border's state field.
    List<Color> paintedRings(WidgetTester tester, Finder part) {
      final colors = <Color>[];
      expect(
        tester.renderObject(
          find
              .descendant(of: ringOf(part), matching: find.byType(DecoratedBox))
              .first,
        ),
        paints..everything((method, arguments) {
          if (method == #drawDRRect) {
            colors.add((arguments[2] as Paint).color);
          }
          return true;
        }),
      );
      return colors;
    }

    bool ringShows(WidgetTester tester, Finder part) =>
        paintedRings(tester, part).any((color) => color.a > 0);

    Future<void> tab(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }

    testWidgets('keyboard and focus: Tab reaches the first link and its '
        'focus look changes from idle', (tester) async {
      await tester.pumpWidget(trail());
      final first = _sections.first;
      expect(ringShows(tester, first), isFalse);

      await tab(tester);

      expect(ringShows(tester, first), isTrue);
      expect(paintedRings(tester, first), hasLength(1));
    });

    testWidgets('keyboard and focus: Tab moves through the links in order '
        'and skips the current section', (tester) async {
      await tester.pumpWidget(trail());
      final home = _sections.at(0);
      final shop = _sections.at(1);
      final shoes = _sections.at(2);

      await tab(tester);
      expect(ringShows(tester, home), isTrue);
      await tab(tester);
      expect(ringShows(tester, home), isFalse);
      expect(ringShows(tester, shop), isTrue);
      await tab(tester);

      expect(ringOf(shoes), findsNothing);
      expect(ringShows(tester, shop), isFalse);
      expect(ringShows(tester, home), isTrue);
    });

    testWidgets('keyboard and focus: Enter and Space each call the focused '
        'link onPressed', (tester) async {
      var home = 0;
      var shop = 0;
      await tester.pumpWidget(
        trail(onHome: () => home++, onShop: () => shop++),
      );

      await tab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect((home, shop), (1, 0));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect((home, shop), (2, 0));

      await tab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect((home, shop), (2, 1));
    });

    testWidgets('pointer and drag: a tap on a link calls its onPressed and a '
        'drag that ends off the link does not', (tester) async {
      var home = 0;
      await tester.pumpWidget(trail(onHome: () => home++));

      await tester.tap(_sections.first);
      await tester.pump();
      expect(home, 1);

      final gesture = await tester.startGesture(
        tester.getCenter(_sections.first),
      );
      await gesture.moveBy(const Offset(0, 200));
      await gesture.up();
      await tester.pump();

      expect(home, 1);
    });
  });

  group('a disabled section', () {
    Widget trail({VoidCallback? onShop, VoidCallback? onWare}) => Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: _pageHost(
            StratumBreadcrumb(
              items: [
                StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
                StratumBreadcrumbItem(
                  label: 'Shop',
                  onPressed: onShop ?? () {},
                  disabled: true,
                ),
                StratumBreadcrumbItem(
                  label: 'Ware',
                  onPressed: onWare ?? () {},
                ),
                const StratumBreadcrumbItem(label: 'Shoes'),
              ],
            ),
          ),
        ),
      ),
    );

    testWidgets('a disabled section is skipped by Tab and never takes the '
        'focus ring', (tester) async {
      await tester.pumpWidget(trail());
      FullWidgetState ringOf(int index) => tester
          .widget<StratumFocusBorder>(
            find.descendant(
              of: _sections.at(index),
              matching: find.byType(StratumFocusBorder),
            ),
          )
          .state;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(ringOf(0), FullWidgetState.focused);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(ringOf(2), FullWidgetState.focused);
      expect(ringOf(1), isNot(FullWidgetState.focused));
    });

    testWidgets('a disabled section ignores Enter and a tap', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(trail(onShop: () => pressed++));

      await tester.tap(_sections.at(1));
      await tester.pump();
      // Ask for focus from inside the section; a disabled one must not take it.
      Focus.of(tester.element(find.text('Shop'))).requestFocus();
      await tester.pump();
      final held = FocusManager.instance.primaryFocus?.context;
      expect(
        find.descendant(
          of: _sections.at(1),
          matching: find.byElementPredicate((element) => element == held),
        ),
        findsNothing,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(pressed, 0);
    });

    testWidgets('a disabled section keeps the link text color at half '
        'opacity', (tester) async {
      await tester.pumpWidget(trail());

      final theme = _tokens(tester, find.text('Shop'));
      expect(
        glyphColor(tester, find.text('Shop')),
        theme.color.text.defaults.primary,
      );
      final dim = BreadcrumbSection.styleOf(
        theme,
        step: WidgetSize.medium,
        metrics: StratumBreadcrumbMetrics.of(WidgetSize.medium),
        state: FullWidgetState.disabled,
      ).opacity;
      expect(paintedOpacity(tester, find.text('Shop')), dim);
      expect(paintedOpacity(tester, find.text('Ware')), 1);
    });

    testWidgets('screen reader: a disabled section reads as a disabled link '
        'with no tap action and no focus', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(trail());

      expect(
        tester.getSemantics(find.text('Shop')),
        matchesSemantics(
          label: 'Shop',
          isLink: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a disabled section with no action reads as '
        'disabled, with no link flag, tap action, or focus', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          const StratumBreadcrumb(
            items: [
              StratumBreadcrumbItem(label: 'Home'),
              StratumBreadcrumbItem(label: 'Projects', disabled: true),
              StratumBreadcrumbItem(label: 'Settings'),
            ],
          ),
        ),
      );

      expect(
        tester.getSemantics(find.text('Projects')),
        matchesSemantics(
          label: 'Projects',
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a disabled icon-only section with no action '
        'keeps its own name and reads as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          const StratumBreadcrumb(
            items: [
              StratumBreadcrumbItem(label: 'Home'),
              StratumBreadcrumbItem(
                icon: Icon(PhosphorIconsRegular.house),
                semanticLabel: 'Projects',
                disabled: true,
              ),
              StratumBreadcrumbItem(label: 'Settings'),
            ],
          ),
        ),
      );

      expect(
        tester.getSemantics(_sections.at(1)),
        matchesSemantics(
          label: 'Projects',
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      expect(find.bySemanticsLabel('Projects'), findsOneWidget);
      handle.dispose();
    });
  });

  group('no dropdown and no overflow section', () {
    testWidgets('a six-section breadcrumb draws every section, no caret '
        'chevron, and no ellipsis section', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumBreadcrumb(
            items: [
              for (final label in ['A', 'B', 'C', 'D', 'E', 'F'])
                StratumBreadcrumbItem(label: label, onPressed: () {}),
            ],
          ),
        ),
      );

      expect(_sections, findsNWidgets(6));
      expect(find.byType(StratumCaret), findsNothing);
      expect(find.text('…'), findsNothing);
      expect(find.text('...'), findsNothing);
    });
  });

  group('right-to-left text', () {
    Widget host(
      TextDirection direction, {
      StratumBreadcrumbSeparator separator =
          const StratumBreadcrumbSeparator.arrow(),
    }) => themedHost(_widget(separator: separator), textDirection: direction);

    /// Whether a glyph under [at] is drawn mirrored left to right.
    bool mirrored(WidgetTester tester, Finder at) => tester
        .widgetList<Transform>(
          find.descendant(of: at, matching: find.byType(Transform)),
        )
        .any((flip) => flip.transform.storage[0] < 0);

    testWidgets('the first section sits right of the second', (tester) async {
      await tester.pumpWidget(host(TextDirection.rtl));

      expect(
        tester.getRect(find.text('Home')).left,
        greaterThan(tester.getRect(find.text('Shop')).right),
      );
    });

    testWidgets('the arrow separator is mirrored and the same arrow is not '
        'in left-to-right text', (tester) async {
      final arrow = find.byType(Icon);
      await tester.pumpWidget(host(TextDirection.ltr));
      expect(mirrored(tester, arrow.first), isFalse);

      await tester.pumpWidget(host(TextDirection.rtl));

      expect(mirrored(tester, arrow.first), isTrue);
    });

    testWidgets('the slash and a text separator mark are never mirrored', (
      tester,
    ) async {
      for (final separator in const [
        StratumBreadcrumbSeparator.slash(),
        StratumBreadcrumbSeparator.text('>'),
      ]) {
        await tester.pumpWidget(host(TextDirection.rtl, separator: separator));

        expect(
          mirrored(tester, find.byType(BreadcrumbSeparator).first),
          isFalse,
        );
      }
    });
  });

  group('a parent narrower than the row', () {
    const names = [
      'Home',
      'Documentation',
      'Components',
      'Buttons',
      'Primary button',
    ];
    const hostKey = Key('host');

    Widget narrow(double width, {double scale = 1, List<int>? taps}) =>
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: themedHost(
                  SizedBox(
                    key: hostKey,
                    width: width,
                    child: StratumBreadcrumb(
                      items: [
                        for (final (index, name) in names.indexed)
                          StratumBreadcrumbItem(
                            label: name,
                            onPressed: index == names.length - 1
                                ? null
                                : () => taps?.add(index),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

    double ellipsisWidth(WidgetTester tester, Finder text) {
      final painter = TextPainter(
        text: TextSpan(text: '…', style: tester.widget<Text>(text).style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(tester.element(text)),
      )..layout();
      addTearDown(painter.dispose);
      return painter.width;
    }

    bool ellipsized(WidgetTester tester, String name) =>
        tester.renderObject<RenderParagraph>(find.text(name)).didExceedMaxLines;

    double labelWidth(WidgetTester tester, String name) =>
        tester.getSize(find.text(name)).width;

    final middles = names.sublist(1, names.length - 1);

    testWidgets('each middle label takes at least the ellipsis width and '
        'ends in an ellipsis while the row still fits without scrolling', (
      tester,
    ) async {
      await tester.pumpWidget(narrow(600));

      expect(tester.takeException(), isNull);
      expect(_maxScrollExtent(tester), 0);
      expect(
        tester.getSize(find.byType(StratumBreadcrumb)).width,
        lessThanOrEqualTo(600),
      );
      for (final name in middles) {
        expect(ellipsized(tester, name), isTrue, reason: name);
        expect(
          labelWidth(tester, name),
          greaterThanOrEqualTo(ellipsisWidth(tester, find.text(name))),
          reason: name,
        );
      }
      expect(ellipsized(tester, names.first), isFalse);
      expect(ellipsized(tester, names.last), isFalse);
    });

    testWidgets('every earlier section still taps once scrolled into view', (
      tester,
    ) async {
      final taps = <int>[];
      await tester.pumpWidget(narrow(200, taps: taps));

      for (var index = 0; index < names.length - 1; index++) {
        await tester.ensureVisible(_sections.at(index));
        await tester.pumpAndSettle();
        await tester.tap(_sections.at(index));
      }

      expect(taps, [0, 1, 2, 3]);
    });

    testWidgets('each link reads its full label even when its text shows an '
        'ellipsis', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(narrow(200));

        for (final (index, name) in names.indexed.take(names.length - 1)) {
          expect(tester.getSemantics(_sections.at(index)).label, name);
        }
      } finally {
        handle.dispose();
      }
    });

    testWidgets('a drag scrolls the hidden last section into view', (
      tester,
    ) async {
      await tester.pumpWidget(narrow(200));
      final host = tester.getRect(find.byKey(hostKey));
      expect(tester.getRect(_sections.last).right, greaterThan(host.right));

      await tester.drag(find.byType(StratumBreadcrumb), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(_sections.last).right,
        lessThanOrEqualTo(host.right + 0.5),
      );
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
      testWidgets('on ${platform.name} Tab reaches each link once and a '
          'focus move scrolls a hidden link into view', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          await tester.pumpWidget(narrow(200, taps: []));
          final host = tester.getRect(find.byKey(hostKey));

          for (var index = 0; index < names.length - 1; index++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pumpAndSettle();
            final focused = FocusManager.instance.primaryFocus!.context!
                .findAncestorWidgetOfExactType<BreadcrumbSection>();
            expect(focused?.label, names[index]);
          }

          final rect = tester.getRect(_sections.at(names.length - 2));
          expect(rect.right, lessThanOrEqualTo(host.right + 0.5));
          expect(rect.left, greaterThanOrEqualTo(host.left - 0.5));
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }

    testWidgets('the row clips to the parent only while it scrolls', (
      tester,
    ) async {
      RenderBox box() =>
          tester.renderObject<RenderBox>(find.byType(BreadcrumbFitBox));

      await tester.pumpWidget(narrow(200));
      expect(box(), paints..clipRect(rect: Offset.zero & box().size));

      await tester.pumpWidget(narrow(800));
      expect(box(), isNot(paints..clipRect(rect: Offset.zero & box().size)));
    });

    testWidgets('a focused link keeps focus when the parent width crosses the '
        'scroll threshold and back', (tester) async {
      await tester.pumpWidget(narrow(800));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      String? focusedLabel() => FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<BreadcrumbSection>()
          ?.label;
      expect(focusedLabel(), names.first);

      await tester.pumpWidget(narrow(200));
      await tester.pumpAndSettle();
      expect(focusedLabel(), names.first);

      await tester.pumpWidget(narrow(800));
      await tester.pumpAndSettle();
      expect(focusedLabel(), names.first);
    });

    testWidgets('icons and a slash separator count toward the fit, so a row '
        'shrunk to fit neither overflows nor scrolls', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            key: hostKey,
            width: 600,
            child: StratumBreadcrumb(
              separator: const StratumBreadcrumbSeparator.slash(),
              items: [
                for (final name in names)
                  StratumBreadcrumbItem(
                    label: name,
                    icon: const Icon(PhosphorIconsRegular.x),
                  ),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_maxScrollExtent(tester), 0);
      expect(
        tester.getSize(find.byType(StratumBreadcrumb)).width,
        lessThanOrEqualTo(600),
      );
      expect(ellipsized(tester, names[1]), isTrue);
    });

    testWidgets('a parent with no bound keeps every natural width and the row '
        'never scrolls', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumBreadcrumb(
                items: [
                  for (final name in names.take(3))
                    StratumBreadcrumbItem(label: name),
                ],
              ),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_maxScrollExtent(tester), 0);
      for (final name in names.take(3)) {
        expect(ellipsized(tester, name), isFalse, reason: name);
      }
    });
  });

  group('inside a parent that asks for intrinsic sizes', () {
    Widget host(Widget parent) =>
        themedHost(Align(alignment: Alignment.topLeft, child: parent));

    testWidgets('IntrinsicHeight lays the breadcrumb out at its natural '
        'size', (tester) async {
      await tester.pumpWidget(host(_widget()));
      final natural = tester.getSize(find.byType(StratumBreadcrumb));

      await tester.pumpWidget(host(IntrinsicHeight(child: _widget())));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumBreadcrumb)), natural);
    });

    testWidgets('IntrinsicWidth lays the breadcrumb out at its natural '
        'size', (tester) async {
      await tester.pumpWidget(host(_widget()));
      final natural = tester.getSize(find.byType(StratumBreadcrumb));

      await tester.pumpWidget(host(IntrinsicWidth(child: _widget())));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StratumBreadcrumb)), natural);
    });

    testWidgets('a Table with an intrinsic column lays the breadcrumb out '
        'without an exception', (tester) async {
      await tester.pumpWidget(
        host(
          Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            children: [
              TableRow(children: [_widget()]),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(BreadcrumbSection), findsNWidgets(3));
    });
  });
  group('StratumBreadcrumb tap target', () {
    Widget links({WidgetSize? size}) => _pageHost(
      StratumBreadcrumb(
        size: size,
        items: [
          StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
          StratumBreadcrumbItem(label: 'Shop', onPressed: () {}),
          const StratumBreadcrumbItem(label: 'Shoes'),
        ],
      ),
    );

    testWidgets('target size: every link meets the platform tap sizes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(links());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'target size: a link takes the tap size of its platform and paints at '
      'its own size',
      (tester) async {
        final handle = tester.ensureSemantics();
        final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
        for (final (step, painted) in [
          (WidgetSize.small, 24.0),
          (WidgetSize.medium, 32.0),
          (WidgetSize.large, 36.0),
        ]) {
          await tester.pumpWidget(links(size: step));
          await tester.pumpAndSettle();
          await expectLater(
            tester,
            meetsGuideline(MinimumTapTargetGuideline(size: minimum, link: '')),
          );
          for (var index = 0; index < 2; index++) {
            final link = _sections.at(index);
            final node = tester.getSemantics(link).rect.size;
            expect(node.width, greaterThanOrEqualTo(minimum.width));
            expect(node.height, greaterThanOrEqualTo(minimum.height));
            expect(
              tester.getSize(link).height,
              greaterThanOrEqualTo(minimum.height),
            );
            expect(_paintedSize(tester, link).height, painted);
            expect(tester.getCenter(_faceOf(link)), tester.getCenter(link));
          }
        }
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('a tap in the padding around a link reaches the link', (
      tester,
    ) async {
      final taps = <String>[];
      await tester.pumpWidget(
        _pageHost(
          StratumBreadcrumb(
            size: WidgetSize.small,
            items: [
              StratumBreadcrumbItem(
                label: 'Home',
                onPressed: () => taps.add('Home'),
              ),
              const StratumBreadcrumbItem(label: 'Shop'),
            ],
          ),
        ),
      );

      final link = tester.getRect(_sections.first);
      final face = tester.getRect(_faceOf(_sections.first));
      expect(link.top, lessThan(face.top));
      await tester.tapAt(Offset(face.center.dx, link.top + 1));

      expect(taps, ['Home']);
    });
  });

  testWidgets('a custom width sets the width of the breadcrumb and the row '
      'fits its labels to it', (tester) async {
    await tester.pumpWidget(
      themedHost(
        const StratumBreadcrumb(
          customWidth: 300,
          items: [
            StratumBreadcrumbItem(label: 'Home'),
            StratumBreadcrumbItem(label: 'Quarterly financial reports'),
            StratumBreadcrumbItem(label: 'Current'),
          ],
        ),
      ),
    );

    expect(tester.getSize(find.byType(StratumBreadcrumb)).width, 300);
    expect(_maxScrollExtent(tester), 0);
    expect(
      tester
          .renderObject<RenderParagraph>(
            find.text('Quarterly financial reports'),
          )
          .didExceedMaxLines,
      isTrue,
    );
  });

  group('StratumBreadcrumb tap target in a shrinking row', () {
    testWidgets('a short middle link keeps the tap size while the row '
        'shrinks its longer labels', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 520,
            child: StratumBreadcrumb(
              size: WidgetSize.small,
              items: [
                StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
                StratumBreadcrumbItem(label: 'Docs', onPressed: () {}),
                StratumBreadcrumbItem(
                  label: 'Quarterly financial reports archive',
                  onPressed: () {},
                ),
                StratumBreadcrumbItem(
                  label: 'Regional sales summaries',
                  onPressed: () {},
                ),
                const StratumBreadcrumbItem(label: 'Current'),
              ],
            ),
          ),
        ),
      );

      expect(_maxScrollExtent(tester), 0);
      for (var index = 0; index < 4; index++) {
        expect(
          tester.getSize(_sections.at(index)).width,
          greaterThanOrEqualTo(TapTargetSize.currentMinimum.width),
          reason: 'link $index',
        );
      }
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });

  group('StratumBreadcrumb fit box', () {
    Widget bar(double width) => themedHost(
      SizedBox(
        width: width,
        child: StratumBreadcrumb(
          items: [
            StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
            StratumBreadcrumbItem(
              label: 'Documents and settings',
              onPressed: () {},
            ),
            StratumBreadcrumbItem(
              label: 'Projects of the year',
              onPressed: () {},
            ),
            const StratumBreadcrumbItem(label: 'Reports'),
          ],
        ),
      ),
    );

    testWidgets('the clip layer is released once the row fits again', (
      tester,
    ) async {
      await tester.pumpWidget(bar(200));
      final box = tester.renderObject<RenderBreadcrumbFitBox>(
        find.byType(BreadcrumbFitBox),
      );
      expect(box.holdsClipLayer, isTrue);

      await tester.pumpWidget(bar(900));

      expect(box.holdsClipLayer, isFalse);
    });

    testWidgets('a dry layout fits the labels to the constraints it is given, '
        'not to the width of the last layout', (tester) async {
      await tester.pumpWidget(bar(200));
      final row = tester.renderObject<RenderBreadcrumbFitRow>(
        find.byType(BreadcrumbFitRow),
      );
      final natural = row.getMaxIntrinsicWidth(double.infinity);
      expect(row.size.width, lessThan(natural));

      expect(row.getDryLayout(const BoxConstraints()).width, natural);
      final dry = row.getDryLayout(const BoxConstraints(maxWidth: 420)).width;

      await tester.pumpWidget(bar(420));

      expect(dry, lessThan(natural));
      expect(row.size.width, closeTo(dry, 0.5));
    });
  });
  group('Bold Text and the fit of the labels', () {
    setUpAll(_loadRealFont);

    const names = ['Home', 'Documentation', 'Components', 'Buttons', 'Primary'];

    Widget bar({double? width, bool bold = false}) => MediaQuery(
      data: MediaQueryData(boldText: bold),
      child: themedHost(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: StratumBreadcrumb(
              items: [
                for (final name in names)
                  StratumBreadcrumbItem(label: name, onPressed: () {}),
              ],
            ),
          ),
        ),
        theme: _realFontTheme(),
      ),
    );

    testWidgets('a width that fits the labels at their regular weight but '
        'not in bold shrinks the middle labels instead of scrolling', (
      tester,
    ) async {
      await tester.pumpWidget(bar());
      final regular = tester.getSize(find.byType(StratumBreadcrumb)).width;
      await tester.pumpWidget(bar(bold: true));
      final bold = tester.getSize(find.byType(StratumBreadcrumb)).width;
      expect(bold, greaterThan(regular + 1), reason: 'bold is wider here');

      await tester.pumpWidget(bar(width: regular + 1, bold: true));

      expect(tester.takeException(), isNull);
      expect(_maxScrollExtent(tester), 0);
      for (final name in names.sublist(1, names.length - 1)) {
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(name))
              .didExceedMaxLines,
          isTrue,
          reason: name,
        );
      }
    });
  });

  group('a section with no onPressed', () {
    testWidgets('is plain text: no link role, no hover fill, and no Tab '
        'stop', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          FocusScope(
            autofocus: true,
            child: FocusTraversalGroup(
              child: StratumBreadcrumb(
                items: [
                  const StratumBreadcrumbItem(label: 'Home'),
                  StratumBreadcrumbItem(label: 'Shop', onPressed: () {}),
                  const StratumBreadcrumbItem(label: 'Shoes'),
                ],
              ),
            ),
          ),
        ),
      );
      bool isLink(String label) => tester
          .getSemantics(find.text(label))
          .getSemanticsData()
          .flagsCollection
          .isLink;
      expect(isLink('Home'), isFalse);
      expect(isLink('Shop'), isTrue);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_sections.first));
      await tester.pumpAndSettle();
      expect(paintedFill(tester, _sections.first), isNull);

      FocusScope.of(tester.element(_sections.first)).nextFocus();
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        find.descendant(
          of: _sections.at(1),
          matching: find.byWidget(focused!.widget),
        ),
        findsOneWidget,
        reason: 'the first Tab stop is the section that has an action',
      );
      handle.dispose();
    });
  });
  group('mouse cursor', () {
    testWidgets('mouse cursor: a section link shows the click cursor, a '
        'disabled link the forbidden cursor, and a plain section and the '
        'current page none of its own', (tester) async {
      await tester.pumpWidget(
        _pageHost(
          withCursorSentinel(
            StratumBreadcrumb(
              items: [
                StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
                StratumBreadcrumbItem(
                  label: 'Shop',
                  onPressed: () {},
                  disabled: true,
                ),
                const StratumBreadcrumbItem(label: 'Ware'),
                const StratumBreadcrumbItem(label: 'Shoes'),
              ],
            ),
          ),
        ),
      );

      Future<MouseCursor> cursorOver(int section) =>
          cursorAt(tester, tester.getCenter(_sections.at(section)));

      expect(await cursorOver(0), SystemMouseCursors.click, reason: 'link');
      expect(
        await cursorOver(1),
        SystemMouseCursors.forbidden,
        reason: 'disabled link',
      );
      expect(await cursorOver(2), sentinelCursor, reason: 'plain');
      expect(await cursorOver(3), sentinelCursor, reason: 'current');
    });

    testWidgets('mouse cursor: with a trail that ends at a parent the last '
        'section shows the click cursor, and forbidden when disabled', (
      tester,
    ) async {
      Future<MouseCursor> lastCursor({required bool disabled}) async {
        await tester.pumpWidget(
          _pageHost(
            withCursorSentinel(
              StratumBreadcrumb(
                endsAtParent: true,
                items: [
                  StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
                  StratumBreadcrumbItem(
                    label: 'Shop',
                    onPressed: () {},
                    disabled: disabled,
                  ),
                ],
              ),
            ),
          ),
        );
        return cursorAt(tester, tester.getCenter(_sections.last));
      }

      expect(await lastCursor(disabled: false), SystemMouseCursors.click);
      expect(await lastCursor(disabled: true), SystemMouseCursors.forbidden);
    });
  });
  group('a cut section label', () {
    final cut = List.filled(15, 'Waterproof').join(' ');
    const hostWidth = 260.0;

    Widget trail({
      bool linkIsDisabled = false,
      VoidCallback? onPressed,
      VoidCallback? onLast,
    }) => Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: _pageHost(
            SizedBox(
              width: hostWidth,
              child: StratumBreadcrumb(
                items: [
                  StratumBreadcrumbItem(
                    label: cut,
                    onPressed: onPressed ?? () {},
                    disabled: linkIsDisabled,
                  ),
                  StratumBreadcrumbItem(label: cut, onPressed: onLast),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    Finder labelOf(Finder section) =>
        find.descendant(of: section, matching: find.byType(StratumText));

    final bubble = find.descendant(
      of: find.byType(StratumSimpleTooltip),
      matching: find.text(cut),
    );

    Future<TestGesture> rest(WidgetTester tester, Finder section) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(labelOf(section)));
      await tester.pump(tooltipHoverDelay);
      await tester.pumpAndSettle();
      return mouse;
    }

    Future<void> closeBubble(WidgetTester tester) async {
      await tester.pump(tooltipTouchHold);
      await tester.pumpAndSettle();
    }

    testWidgets('a cut link label shows its full text after a pointer rest', (
      tester,
    ) async {
      await tester.pumpWidget(trail());
      await tester.pump();
      expect(bubble, findsNothing);

      await rest(tester, _sections.first);

      expect(bubble, findsOneWidget);
    });

    testWidgets('pointer and drag: a long press on a cut link opens its '
        'tooltip and never runs the link, while a tap still does', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(trail(onPressed: () => pressed++));
      await tester.pump();

      await tester.longPress(labelOf(_sections.first));
      await tester.pump();
      expect(bubble, findsOneWidget);
      expect(pressed, 0);
      await closeBubble(tester);

      await tester.tap(labelOf(_sections.first));
      await tester.pump();
      expect(pressed, 1);
    });

    testWidgets(
      'a cut current-page label opens on a rest and on a long press',
      (tester) async {
        await tester.pumpWidget(trail());
        await tester.pump();
        final mouse = await rest(tester, _sections.last);
        expect(bubble, findsOneWidget);

        await mouse.moveTo(const Offset(5, 5));
        await tester.pump(tooltipLeaveDelay * 3);
        await tester.pumpAndSettle();
        expect(bubble, findsNothing);

        await tester.longPress(labelOf(_sections.last));
        await tester.pump();
        expect(bubble, findsOneWidget);
        await closeBubble(tester);
      },
    );

    testWidgets('a cut current page keeps its plain-text interaction', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(trail(onLast: () => pressed++));
      await tester.pump();
      final last = _sections.last;

      final mouse = await rest(tester, last);
      expect(paintedFill(tester, last), isNull);
      await mouse.down(tester.getCenter(labelOf(last)));
      await tester.pump();
      expect(paintedFill(tester, last), isNull);
      await mouse.up();
      await tester.pump();

      expect(pressed, 0);
      expect(
        find.descendant(of: last, matching: find.byType(StratumInkWell)),
        findsNothing,
      );
      expect(
        find.descendant(of: last, matching: find.byType(TooltipHostFocus)),
        findsNothing,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        find.descendant(
          of: last,
          matching: find.byWidget(
            FocusManager.instance.primaryFocus!.context!.widget,
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('keyboard and focus: tabbing onto a cut link opens its '
        'tooltip at once', (tester) async {
      await tester.pumpWidget(trail());
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();

      expect(bubble, findsOneWidget);
    });

    testWidgets('keyboard and focus: a pointer press on a cut link opens '
        'nothing through its focus', (tester) async {
      await tester.pumpWidget(trail());
      await tester.pump();
      final first = _sections.first;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final center = tester.getCenter(labelOf(first));

      await mouse.moveTo(center);
      await tester.pump();
      await mouse.down(center);
      Focus.of(tester.element(labelOf(first))).requestFocus();
      await tester.pump();
      await mouse.up();
      await tester.pump();
      await tester.pump();

      expect(
        find.descendant(
          of: first,
          matching: find.byWidget(
            FocusManager.instance.primaryFocus!.context!.widget,
          ),
        ),
        findsOneWidget,
      );
      expect(bubble, findsNothing);
      await tester.pump(tooltipHoverDelay);
      await tester.pumpAndSettle();
    });

    testWidgets("a disabled section's cut label opens on a rest and on a "
        'long press, and takes no tap or Tab stop', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        trail(linkIsDisabled: true, onPressed: () => pressed++),
      );
      await tester.pump();
      final first = _sections.first;
      final mouse = await rest(tester, first);
      expect(bubble, findsOneWidget);

      await mouse.moveTo(const Offset(5, 5));
      await tester.pump(tooltipLeaveDelay * 3);
      await tester.pumpAndSettle();
      await tester.longPress(labelOf(first));
      await tester.pump();
      expect(bubble, findsOneWidget);
      await closeBubble(tester);

      await tester.tap(first);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();

      expect(pressed, 0);
      expect(bubble, findsNothing);
      expect(
        find.descendant(
          of: first,
          matching: find.byWidget(
            FocusManager.instance.primaryFocus!.context!.widget,
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('screen reader: a cut link and a cut current page read as '
        'before', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(trail());
      await tester.pump();

      final link = tester.getSemantics(_sections.first).getSemanticsData();
      final current = tester.getSemantics(_sections.last).getSemanticsData();
      expect(link.label, cut);
      expect(link.flagsCollection.isLink, isTrue);
      expect(current.label, startsWith('$cut, '));
      expect(current.flagsCollection.isLink, isFalse);

      await rest(tester, _sections.first);
      expect(bubble, findsOneWidget);
      expect(
        tester.getSemantics(_sections.first).getSemanticsData().label,
        cut,
      );
      expect(find.bySemanticsLabel(cut), findsOneWidget);
      handle.dispose();
    });
  });

  group('an icon-only section', () {
    const icon = Icon(PhosphorIconsRegular.x, key: Key('icon'));

    Widget breadcrumb(
      List<StratumBreadcrumbItem> items, {
      WidgetSize? size,
      Locale locale = const Locale('en'),
      StratumBreadcrumbSeparator separator =
          const StratumBreadcrumbSeparator.arrow(),
    }) => themedHost(
      Localizations(
        locale: locale,
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: StratumBreadcrumb(
          items: items,
          size: size,
          separator: separator,
        ),
      ),
    );

    for (final step in _stepsOf) {
      testWidgets('draws no label text and is the inset, the icon, and the '
          'inset wide at the ${step.name} size', (tester) async {
        await tester.pumpWidget(
          breadcrumb([
            StratumBreadcrumbItem(
              icon: icon,
              semanticLabel: 'Home',
              onPressed: () {},
            ),
            const StratumBreadcrumbItem(label: 'Shoes'),
          ], size: step),
        );

        final first = _sections.first;
        final theme = _tokens(tester, first);
        expect(
          find.descendant(of: first, matching: find.byType(Text)),
          findsNothing,
        );
        expect(
          _paintedSize(tester, first).width,
          _look(theme, step).padding.horizontal +
              StratumBreadcrumbMetrics.of(step).icon,
        );
      });
    }

    testWidgets('reads its semantic label as the link', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        breadcrumb([
          StratumBreadcrumbItem(
            icon: icon,
            semanticLabel: 'Home',
            onPressed: () {},
          ),
          const StratumBreadcrumbItem(label: 'Shoes'),
        ]),
      );

      final data = tester.getSemantics(_sections.first).getSemanticsData();
      expect(data.label, 'Home');
      expect(data.flagsCollection.isLink, isTrue);
      handle.dispose();
    });

    testWidgets('with no onPressed and not last, reads its semantic label as '
        'plain text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        breadcrumb([
          const StratumBreadcrumbItem(icon: icon, semanticLabel: 'Home'),
          const StratumBreadcrumbItem(label: 'Shoes'),
        ]),
      );

      final data = tester.getSemantics(_sections.first).getSemanticsData();
      expect(data.label, 'Home');
      expect(data.flagsCollection.isLink, isFalse);
      handle.dispose();
    });

    testWidgets('with an empty label draws and reads as one with no label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        breadcrumb([
          StratumBreadcrumbItem(
            label: '',
            icon: icon,
            semanticLabel: 'Home',
            onPressed: () {},
          ),
          const StratumBreadcrumbItem(label: 'Shoes'),
        ]),
      );

      final first = _sections.first;
      expect(
        find.descendant(of: first, matching: find.byType(Text)),
        findsNothing,
      );
      expect(
        _paintedSize(tester, first).width,
        _look(_tokens(tester, first), WidgetSize.medium).padding.horizontal +
            StratumBreadcrumbMetrics.of(WidgetSize.medium).icon,
      );
      expect(tester.getSemantics(first).getSemanticsData().label, 'Home');
      handle.dispose();
    });

    for (final (locale, marker) in const [
      (Locale('en'), 'current page'),
      (Locale('th'), 'หน้าปัจจุบัน'),
    ]) {
      testWidgets('as the last section, draws the icon alone and reads its '
          'semantic label and the marker in ${locale.languageCode}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          breadcrumb([
            const StratumBreadcrumbItem(label: 'Shop'),
            const StratumBreadcrumbItem(icon: icon, semanticLabel: 'Home'),
          ], locale: locale),
        );

        expect(
          find.descendant(of: _sections.last, matching: find.byType(Text)),
          findsNothing,
        );
        expect(find.byKey(const Key('icon')), findsOneWidget);
        final data = tester.getSemantics(_sections.last).getSemanticsData();
        expect(data.label, 'Home, $marker');
        expect(data.flagsCollection.isLink, isFalse);
        handle.dispose();
      });
    }
  });

  group('a trail that ends at a parent', () {
    Widget trail({
      VoidCallback? onLast,
      bool lastDisabled = false,
      bool endsAtParent = true,
      StratumBreadcrumbItem? last,
    }) => Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: _pageHost(
            Localizations(
              locale: const Locale('en'),
              delegates: const [DefaultWidgetsLocalizations.delegate],
              child: StratumBreadcrumb(
                endsAtParent: endsAtParent,
                items: [
                  StratumBreadcrumbItem(label: 'Home', onPressed: () {}),
                  last ??
                      StratumBreadcrumbItem(
                        label: 'Shop',
                        onPressed: onLast,
                        disabled: lastDisabled,
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    Future<void> tab(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }

    bool focusIsIn(Finder part) {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null) return false;
      return find
          .descendant(
            of: part,
            matching: find.byElementPredicate((element) => element == focused),
          )
          .evaluate()
          .isNotEmpty;
    }

    testWidgets('keyboard and focus: Tab reaches the last section after the '
        'first and Enter runs its onPressed', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(trail(onLast: () => pressed++));

      await tab(tester);
      expect(focusIsIn(_sections.first), isTrue);
      await tab(tester);
      expect(focusIsIn(_sections.last), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(pressed, 1);
    });

    testWidgets('pointer and drag: a tap on the last section calls its '
        'onPressed', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(trail(onLast: () => pressed++));

      await tester.tap(_sections.last);
      await tester.pump();

      expect(pressed, 1);
    });

    testWidgets('the last section takes the hover and press fills of a '
        'link', (tester) async {
      await tester.pumpWidget(trail(onLast: () {}));
      final theme = _tokens(tester, _sections.last);

      await hoverOver(tester, _sections.last);
      await tester.pumpAndSettle();
      expect(paintedFill(tester, _sections.last), theme.color.state.hoverLight);

      final gesture = await tester.startGesture(
        tester.getCenter(_sections.last),
      );
      await tester.pumpAndSettle();
      expect(paintedFill(tester, _sections.last), theme.color.state.pressLight);
      await gesture.up();
    });

    testWidgets('screen reader: the last section is a link with no current '
        'page marker', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(trail(onLast: () {}));

      expect(
        tester.getSemantics(find.text('Shop')),
        matchesSemantics(
          label: 'Shop',
          isLink: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a disabled last section reads as a disabled '
        'link', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(trail(onLast: () {}, lastDisabled: true));

      final flags = tester
          .getSemantics(find.text('Shop'))
          .getSemanticsData()
          .flagsCollection;

      expect(flags.isLink, isTrue);
      expect(flags.isEnabled, Tristate.isFalse);
      expect(paintedOpacity(tester, find.text('Shop')), 0.5);
      handle.dispose();
    });

    testWidgets('screen reader: an icon-only last section is a link named by '
        'its semanticLabel', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        trail(
          last: StratumBreadcrumbItem(
            icon: const Icon(PhosphorIconsRegular.house),
            semanticLabel: 'Shop',
            onPressed: () {},
          ),
        ),
      );

      final data = tester.getSemantics(_sections.last).getSemanticsData();

      expect(data.label, 'Shop');
      expect(data.flagsCollection.isLink, isTrue);
      handle.dispose();
    });

    testWidgets('a narrow row floors the last section at the tap target '
        'width only with the option set', (tester) async {
      Future<double> lastWidth({required bool endsAtParent}) async {
        await tester.pumpWidget(
          _pageHost(
            SizedBox(
              width: 120,
              child: StratumBreadcrumb(
                endsAtParent: endsAtParent,
                metrics: StratumBreadcrumbMetrics.of(WidgetSize.medium)
                    .copyWith(minEnds: 0),
                items: [
                  StratumBreadcrumbItem(
                    label: 'Documentation',
                    onPressed: () {},
                  ),
                  StratumBreadcrumbItem(label: 'Components', onPressed: () {}),
                  StratumBreadcrumbItem(
                    label: 'Primary button',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        return tester.getSize(_sections.last).width;
      }

      expect(
        await lastWidth(endsAtParent: true),
        greaterThanOrEqualTo(TapTargetSize.currentMinimum.width),
      );
      expect(
        await lastWidth(endsAtParent: false),
        lessThan(TapTargetSize.currentMinimum.width),
      );
    });

    testWidgets('a last section with no onPressed reads as plain text with '
        'no marker and no Tab stop', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(trail());

      final data = tester.getSemantics(find.text('Shop')).getSemanticsData();
      expect(data.label, 'Shop');
      expect(data.flagsCollection.isLink, isFalse);
      await tab(tester);
      await tab(tester);
      expect(focusIsIn(_sections.last), isFalse);
      handle.dispose();
    });

    testWidgets('with the option off the last section stays the current '
        'page', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        trail(onLast: () => pressed++, endsAtParent: false),
      );

      await tester.tap(_sections.last);
      await tester.pump();

      expect(pressed, 0);
      expect(
        find.descendant(
          of: _sections.last,
          matching: find.byType(StratumInkWell),
        ),
        findsNothing,
      );
    });
  });

  testWidgets('a breadcrumb that scrolls sideways draws no scrollbar on '
      'desktop', (tester) async {
    await tester.pumpWidget(
      Theme(
        data: ThemeData(platform: defaultTargetPlatform),
        child: themedHost(
          SizedBox(
            width: 80,
            child: StratumBreadcrumb(
              items: [
                for (var i = 0; i < 8; i++)
                  StratumBreadcrumbItem(label: 'Section $i', onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final view = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(view.position.maxScrollExtent, greaterThan(0));
    expect(find.byType(StratumScrollbar), findsNothing);
    expect(find.byType(Scrollbar), findsNothing);
  }, variant: TargetPlatformVariant.desktop());
}

/// A family the SDK's Roboto Regular and Black register under: unlike the
/// test font, its glyphs differ in width and its bold is wider.
const _realFamily = 'BreadcrumbUnevenGlyphs';

/// Loads [_realFamily] from the Roboto files every Flutter SDK caches.
Future<void> _loadRealFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) fail('FLUTTER_ROOT is unset; run under flutter test.');
  final loader = FontLoader(_realFamily);
  for (final face in ['Regular', 'Black']) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/Roboto-$face.ttf',
    );
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

/// The fake theme with every type drawn in [_realFamily] at weight 400.
StratumThemeData _realFontTheme() {
  const type = '{ weight: 400, sizes: { s12: { spaceHeight: 4 } } }';
  final document = loadYaml('''
typography:
  fonts:
    uneven: { family: $_realFamily }
  families:
    default:
      header: uneven
      paragraph: uneven
      body: uneven
      table: uneven
      number: uneven
      code: uneven
      mono: uneven
  types:
    header: $type
    paragraph: $type
    number: $type
    code: $type
    body: $type
''') as YamlMap;
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(document['typography'] as YamlMap),
  );
}

/// The fake theme whose body 14 and 12 lines are 24 px high, as the default
/// theme draws them, taller than the 16 px small separator box.
StratumThemeData _tallLineTheme() {
  const type =
      '{ weight: 400, sizes: { s14: { spaceHeight: 10 }, '
      's12: { spaceHeight: 12 } } }';
  final document = loadYaml('''
typography:
  fonts:
    plain: { family: Roboto }
  families:
    default:
      header: plain
      paragraph: plain
      body: plain
      table: plain
      number: plain
      code: plain
      mono: plain
  types:
    header: $type
    paragraph: $type
    number: $type
    code: $type
    body: $type
''') as YamlMap;
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(document['typography'] as YamlMap),
  );
}
