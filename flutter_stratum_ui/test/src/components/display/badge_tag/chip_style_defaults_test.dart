import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_indicator.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _appFill = Color(0xFF112233);
const _appLabel = Color(0xFFAA0000);
const _ownFill = Color(0xFF445566);

final _chips = <(Type, Widget Function(StratumChipStyle? style))>[
  (StratumBadge, (style) => StratumBadge(label: 'Text', customStyle: style)),
  (StratumCounter, (style) => StratumCounter(count: 3, customStyle: style)),
  (StratumTag, (style) => StratumTag(label: 'Text', customStyle: style)),
  (
    StratumStatusIndicator,
    (style) => StratumStatusIndicator(label: 'Text', customStyle: style),
  ),
];

/// Each component whose box height an app-wide default can set, with a
/// builder that takes the instance `customHeight` and `customStyle` height.
final _heights =
    <(Type, Widget Function(double? customHeight, double? height))>[
      (
        StratumBadge,
        (customHeight, height) => StratumBadge(
          label: 'Text',
          customHeight: customHeight,
          customStyle: _heightStyle(height),
        ),
      ),
      (
        StratumTag,
        (customHeight, height) => StratumTag(
          label: 'Text',
          customHeight: customHeight,
          customStyle: _heightStyle(height),
        ),
      ),
      (
        StratumStatusIndicator,
        (customHeight, height) => StratumStatusIndicator(
          label: 'Text',
          customHeight: customHeight,
          customStyle: _heightStyle(height),
        ),
      ),
      (
        StratumCounter,
        (customHeight, height) => StratumCounter(
          count: 3,
          customHeight: customHeight,
          customStyle: _heightStyle(height),
        ),
      ),
      (
        StratumShortcut,
        (customHeight, height) => StratumShortcut(
          keyboardKey: const StratumKey.command(),
          customHeight: customHeight,
          customStyle: height == null ? null : WidgetStyle(height: height),
        ),
      ),
    ];

StratumChipStyle? _heightStyle(double? height) =>
    height == null ? null : StratumChipStyle(box: WidgetStyle(height: height));

Widget _heightHost(Type type, Widget child, {required double? appHeight}) {
  if (appHeight == null) return themedHost(child);
  return themedHost(
    StratumComponentDefaults(
      styles: type == StratumShortcut
          ? {type: WidgetStyle(height: appHeight)}
          : const {},
      parts: type == StratumShortcut
          ? const {}
          : {type: StratumChipStyle(box: WidgetStyle(height: appHeight))},
      child: child,
    ),
  );
}

/// Each chip with a builder that takes the instance `customWidth` and
/// `customStyle` width.
final _widths = <(Type, Widget Function(double? customWidth, double? width))>[
  (
    StratumBadge,
    (customWidth, width) => StratumBadge(
      label: 'Text',
      customWidth: customWidth,
      customStyle: _widthStyle(width),
    ),
  ),
  (
    StratumTag,
    (customWidth, width) => StratumTag(
      label: 'Text',
      customWidth: customWidth,
      customStyle: _widthStyle(width),
    ),
  ),
  (
    StratumStatusIndicator,
    (customWidth, width) => StratumStatusIndicator(
      label: 'Text',
      customWidth: customWidth,
      customStyle: _widthStyle(width),
    ),
  ),
  (
    StratumCounter,
    (customWidth, width) => StratumCounter(
      count: 3,
      customWidth: customWidth,
      customStyle: _widthStyle(width),
    ),
  ),
];

StratumChipStyle? _widthStyle(double? width) =>
    width == null ? null : StratumChipStyle(box: WidgetStyle(width: width));

Widget _widthHost(Type type, Widget child, {required double? appWidth}) {
  if (appWidth == null) return themedHost(child);
  return themedHost(
    StratumComponentDefaults(
      styles: const {},
      parts: {type: StratumChipStyle(box: WidgetStyle(width: appWidth))},
      child: child,
    ),
  );
}

Widget _host(Widget chip, {Map<Type, Object> parts = const {}}) => themedHost(
  StratumComponentDefaults(styles: const {}, parts: parts, child: chip),
);

Color? _fill(WidgetTester tester, Type type) => tester
    .widget<ContainerLayout>(
      find
          .descendant(
            of: find.byType(type),
            matching: find.byType(ContainerLayout),
          )
          .first,
    )
    .style
    ?.backgroundColor;

Color? _labelColor(WidgetTester tester, Type type) => tester
    .widget<Text>(
      find.descendant(of: find.byType(type), matching: find.byType(Text)).first,
    )
    .style
    ?.color;

void main() {
  group('the chip components read the app-wide chip style', () {
    for (final (type, build) in _chips) {
      testWidgets('$type: the app-wide style reaches it and its own '
          'customStyle wins field by field', (tester) async {
        const appWide = StratumChipStyle(
          box: WidgetStyle(backgroundColor: _appFill),
          labelColor: _appLabel,
        );
        await tester.pumpWidget(_host(build(null), parts: {type: appWide}));
        expect(_fill(tester, type), isSameColorAs(_appFill));
        expect(_labelColor(tester, type), isSameColorAs(_appLabel));

        await tester.pumpWidget(
          _host(
            build(
              const StratumChipStyle(
                box: WidgetStyle(backgroundColor: _ownFill),
              ),
            ),
            parts: {type: appWide},
          ),
        );
        expect(_fill(tester, type), isSameColorAs(_ownFill));
        expect(_labelColor(tester, type), isSameColorAs(_appLabel));
      });

      testWidgets('$type: a WidgetStyle registered under it in the styles '
          'map throws', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumComponentDefaults(
              styles: {type: const WidgetStyle(backgroundColor: _appFill)},
              child: build(null),
            ),
          ),
        );
        expect(tester.takeException(), isA<FlutterError>());
      });
    }
  });

  group('the box height of a sized component, strongest first', () {
    for (final (type, build) in _heights) {
      testWidgets('$type: its customStyle height, then its customHeight, then '
          'the app-wide default height', (tester) async {
        Future<double> heightOf(
          double? customHeight,
          double? styleHeight, {
          double? appHeight,
        }) async {
          await tester.pumpWidget(
            _heightHost(
              type,
              build(customHeight, styleHeight),
              appHeight: appHeight,
            ),
          );
          await tester.pumpAndSettle();
          return tester.getSize(find.byType(type)).height;
        }

        expect(
          await heightOf(null, null, appHeight: 60),
          greaterThanOrEqualTo(60),
          reason: 'app',
        );
        expect(
          await heightOf(40, null, appHeight: 60),
          40,
          reason: 'customHeight over app',
        );
        // The shortcut's raised cap adds its depth under the styled height,
        // so the height drawn with no app-wide default is the one to match.
        expect(
          await heightOf(40, 50, appHeight: 60),
          await heightOf(40, 50),
          reason: 'customStyle over customHeight and the app-wide default',
        );
        expect(await heightOf(40, 50), greaterThanOrEqualTo(50));
      });
    }
  });

  group('the box width of a chip, strongest first', () {
    for (final (type, build) in _widths) {
      testWidgets('$type: its customStyle width, then its customWidth, then '
          'the app-wide default width', (tester) async {
        Future<double> widthOf(
          double? customWidth,
          double? styleWidth, {
          double? appWidth,
        }) async {
          await tester.pumpWidget(
            _widthHost(
              type,
              build(customWidth, styleWidth),
              appWidth: appWidth,
            ),
          );
          await tester.pumpAndSettle();
          return tester.getSize(find.byType(type)).width;
        }

        expect(await widthOf(null, null, appWidth: 150), 150, reason: 'app');
        expect(
          await widthOf(100, null, appWidth: 150),
          100,
          reason: 'customWidth over app',
        );
        expect(
          await widthOf(100, 80, appWidth: 150),
          80,
          reason: 'customStyle over customWidth and the app-wide default',
        );
      });
    }
  });

  group('a responsive customStyle height', () {
    const mobile = Size(400, 800);
    const watch = Size(250, 250);
    final style = StratumChipStyle(
      box: const WidgetStyle().at(mobile: const WidgetStyle(height: 20)),
    );
    final subjects = <(Type, Widget)>[
      (
        StratumBadge,
        StratumBadge(label: 'Text', customHeight: 30, customStyle: style),
      ),
      (
        StratumCounter,
        StratumCounter(count: 3, customHeight: 30, customStyle: style),
      ),
    ];
    for (final (type, subject) in subjects) {
      for (final (window, expected) in [(mobile, 20.0), (watch, 30.0)]) {
        testWidgets('$type: ${window.width.toInt()} px wide draws $expected', (
          tester,
        ) async {
          tester.view
            ..physicalSize = window
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(themedHost(subject));
          await tester.pumpAndSettle();
          expect(tester.getSize(find.byType(type)).height, expected);
        });
      }
    }
  });
}
