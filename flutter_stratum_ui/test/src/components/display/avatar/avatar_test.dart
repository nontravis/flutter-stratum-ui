import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_body.dart'
    show AvatarStateScope;
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_type.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart' show Skeletonizer;

import '../../../themes/guarded_picture_fixtures.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

typedef _Avatar = Widget Function({
  String? name,
  String? initials,
  ImageProvider? image,
  StratumAvatarStyle style,
  StratumBadgeColor? color,
  WidgetSize? size,
  double? customSize,
  StratumBadgeColor? statusRingColor,
  ColorEnum? statusDotColor,
  String? statusLabel,
  int? badgeCount,
  FullWidgetState state,
  bool disabled,
  VoidCallback? onPressed,
  StratumAvatarMetrics? metrics,
  StratumCounterMetrics? counterMetrics,
  StratumMediaMetrics? imageMetrics,
  StratumChipStyle? customStyle,
});

Widget _circle({
  String? name = 'Jane Cooper',
  String? initials,
  ImageProvider? image,
  StratumAvatarStyle style = StratumAvatarStyle.subtle,
  StratumBadgeColor? color,
  WidgetSize? size,
  double? customSize,
  StratumBadgeColor? statusRingColor,
  ColorEnum? statusDotColor,
  String? statusLabel,
  int? badgeCount,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
  StratumAvatarMetrics? metrics,
  StratumCounterMetrics? counterMetrics,
  StratumMediaMetrics? imageMetrics,
  StratumChipStyle? customStyle,
}) => StratumCircleAvatar(
  name: name,
  initials: initials,
  image: image,
  style: style,
  color: color,
  size: size,
  customSize: customSize,
  statusRingColor: statusRingColor,
  statusDotColor: statusDotColor,
  statusLabel: statusLabel,
  badgeCount: badgeCount,
  state: state,
  disabled: disabled,
  onPressed: onPressed,
  metrics: metrics,
  counterMetrics: counterMetrics,
  imageMetrics: imageMetrics,
  customStyle: customStyle,
);

Widget _squared({
  String? name = 'Jane Cooper',
  String? initials,
  ImageProvider? image,
  StratumAvatarStyle style = StratumAvatarStyle.subtle,
  StratumBadgeColor? color,
  WidgetSize? size,
  double? customSize,
  StratumBadgeColor? statusRingColor,
  ColorEnum? statusDotColor,
  String? statusLabel,
  int? badgeCount,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
  StratumAvatarMetrics? metrics,
  StratumCounterMetrics? counterMetrics,
  StratumMediaMetrics? imageMetrics,
  StratumChipStyle? customStyle,
}) => StratumSquaredAvatar(
  name: name,
  initials: initials,
  image: image,
  style: style,
  color: color,
  size: size,
  customSize: customSize,
  statusRingColor: statusRingColor,
  statusDotColor: statusDotColor,
  statusLabel: statusLabel,
  badgeCount: badgeCount,
  state: state,
  disabled: disabled,
  onPressed: onPressed,
  metrics: metrics,
  counterMetrics: counterMetrics,
  imageMetrics: imageMetrics,
  customStyle: customStyle,
);

const _shapes = <(String, _Avatar)>[('circle', _circle), ('squared', _squared)];

/// The six sizes Figma draws, with the side of each box.
const Map<WidgetSize, double> _sides = {
  WidgetSize.tiny: 16.0,
  WidgetSize.small: 24.0,
  WidgetSize.medium: 32.0,
  WidgetSize.large: 48.0,
  WidgetSize.huge: 64.0,
  WidgetSize.extraHuge: 96.0,
};

StratumThemeData get _light => defaultThemeSet.light;
StratumColorTokens get _tokens => _light.color;

Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(child, theme: theme ?? _light, textDirection: textDirection);

Finder get _subject => find.byWidgetPredicate(
  (widget) => widget is StratumCircleAvatar || widget is StratumSquaredAvatar,
);

Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

WidgetStyle _boxStyle(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_box).style!;

Color? _borderColor(WidgetTester tester) => _boxStyle(tester).border!.top.color;

TextStyle _textStyle(WidgetTester tester, String shown) =>
    tester.widget<Text>(find.text(shown)).style!;

Finder get _personIcon => find.byIcon(PhosphorIconsRegular.person);

Finder get _spinner => find.byType(StratumSpinnerIndeterminate);

Finder get _failedIcon => find.byIcon(PhosphorIconsFill.image);

/// The opacity the shown picture paints at.
double _pictureOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.byType(RawImage),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

/// The ring's stroke, its gap outside the box, and the squared ring's inner
/// radius, per size, as the Figma ring frames draw them.
///
/// The inner radius is the subtle look's, which the default avatar draws.
const Map<WidgetSize, (double, double, double)> _rings = {
  WidgetSize.extraHuge: (2, 2, 12),
  WidgetSize.huge: (2, 2, 12),
  WidgetSize.large: (2, 2, 12),
  WidgetSize.medium: (1, 2, 12),
  WidgetSize.small: (1, 1, 10),
  WidgetSize.tiny: (1, 1, 8),
};

/// The status dot's side per size, which the badge dot shares below `large`.
const Map<WidgetSize, double> _dots = {
  WidgetSize.extraHuge: 12,
  WidgetSize.huge: 12,
  WidgetSize.large: 12,
  WidgetSize.medium: 8,
  WidgetSize.small: 6,
  WidgetSize.tiny: 4,
};

const double _cutOut = 2;

/// The default theme's `radius.full`, which rounds a circle.
const double _radiusFull = 999;

/// The default theme's radius of a squared box per size: `radius.xs`, `sm`,
/// and `md`.
const Map<WidgetSize, double> _squaredRadii = {
  WidgetSize.extraHuge: 10,
  WidgetSize.huge: 10,
  WidgetSize.large: 10,
  WidgetSize.medium: 10,
  WidgetSize.small: 8,
  WidgetSize.tiny: 6,
};

/// The default theme's inner radius of a squared ring per look and size:
/// `radius.sm`, `md`, and `lg`.
const Map<StratumAvatarStyle, Map<WidgetSize, double>> _ringRadii = {
  StratumAvatarStyle.image: {
    WidgetSize.extraHuge: 12,
    WidgetSize.huge: 12,
    WidgetSize.large: 12,
    WidgetSize.medium: 12,
    WidgetSize.small: 10,
    WidgetSize.tiny: 8,
  },
  StratumAvatarStyle.subtle: {
    WidgetSize.extraHuge: 12,
    WidgetSize.huge: 12,
    WidgetSize.large: 12,
    WidgetSize.medium: 12,
    WidgetSize.small: 10,
    WidgetSize.tiny: 8,
  },
  StratumAvatarStyle.filled: {
    WidgetSize.extraHuge: 12,
    WidgetSize.huge: 12,
    WidgetSize.large: 12,
    WidgetSize.medium: 12,
    WidgetSize.small: 10,
    WidgetSize.tiny: 8,
  },
};

/// How far a circle's status dot sits in from the box's bottom end corner per
/// size, so it rests on the circle at 45 degrees; a squared dot sits on the
/// corner.
const Map<WidgetSize, double> _circleDotInsets = {
  WidgetSize.extraHuge: 8,
  WidgetSize.huge: 3,
  WidgetSize.large: 1,
  WidgetSize.medium: 1,
  WidgetSize.small: 1,
  WidgetSize.tiny: 0,
};

/// The same for a circle's count badge at the top end corner.
const Map<WidgetSize, double> _circleBadgeInsets = {
  WidgetSize.extraHuge: 6,
  WidgetSize.huge: 1,
  WidgetSize.large: -1,
  WidgetSize.medium: 1,
  WidgetSize.small: 1,
  WidgetSize.tiny: 0,
};

/// Checks that [mark]'s center lies on the circle of [box] within 1 px.
void _expectOnCircle(Rect mark, Rect box, {required String reason}) {
  final distance = (mark.center - box.center).distance;
  expect(distance, closeTo(box.width / 2, 1), reason: reason);
}

Finder get _ring => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is AvatarRingPainter,
  ),
);

Finder get _statusDots =>
    find.descendant(of: _subject, matching: find.byType(StratumStatusDot));

Finder get _counter =>
    find.descendant(of: _subject, matching: find.byType(StratumCounter));

/// The white ring around [mark] that parts it from the avatar.
ContainerLayout _cutOutOf(WidgetTester tester, Finder mark) =>
    tester.widget<ContainerLayout>(
      find.ancestor(of: mark, matching: find.byType(ContainerLayout)).first,
    );

Finder _dotOf(ColorEnum color) => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is StratumStatusDot && widget.color == color,
  ),
);

/// What [recipe] resolves to under the light theme.
Future<TextStyle> _resolved(
  WidgetTester tester,
  StratumTextStyle recipe,
) async {
  late TextStyle style;
  await tester.pumpWidget(
    _host(
      Builder(
        builder: (context) {
          style = recipe.build(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return style;
}

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child, {StratumThemeData? theme}) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
  theme: theme,
);

/// Whether a node inside an avatar holds the primary focus.
bool get _avatarHasFocus {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  return focused.findAncestorWidgetOfExactType<StratumCircleAvatar>() != null ||
      focused.findAncestorWidgetOfExactType<StratumSquaredAvatar>() != null;
}

/// How far the shown focus ring's inner edge sits outside the avatar box, as
/// painted.
double _focusRingOutset(WidgetTester tester) {
  RRect? inner;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) inner = arguments[1] as RRect;
      return true;
    }),
  );
  return (inner!.width - tester.getSize(_box).width) / 2;
}

/// The colors the avatar box fills as whole areas, the overlay included, in
/// paint order; a rounded border paints as a ring, which this skips.
List<Color> _fills(WidgetTester tester) {
  final fills = <Color>[];
  expect(
    tester.renderObject(_box),
    paints..everything((method, arguments) {
      if (method != #drawRRect && method != #drawRect) return true;
      final paint = arguments.whereType<Paint>().single;
      if (paint.style == PaintingStyle.fill) fills.add(paint.color);
      return true;
    }),
  );
  return fills;
}

bool _paintsColor(WidgetTester tester, Color color) => _fills(tester)
    .any((fill) => isSameColorAs(color).matches(fill, <Object?, Object?>{}));

/// Every hover and press color of the theme, any of which an overlay could
/// paint.
List<Color> _stateColors(StratumColorStateTokens s) => [
  s.hover,
  s.hoverLight,
  s.hoverStrong,
  s.hoverReverse,
  s.hoverReverseLight,
  s.hoverReverseStrong,
  s.hoverDestructive,
  s.press,
  s.pressLight,
  s.pressStrong,
  s.pressReverse,
  s.pressReverseLight,
  s.pressReverseStrong,
  s.pressDestructive,
];

/// Checks that the box paints [expected] and no other hover or press color;
/// a state color equal to the box's own fill is skipped, since the fill
/// paints it at rest.
void _expectOverlay(
  WidgetTester tester,
  StratumThemeData theme,
  Color? expected, {
  required String reason,
}) {
  final fill = _boxStyle(tester).backgroundColor;
  for (final color in _stateColors(theme.color.state)) {
    if (fill != null &&
        isSameColorAs(fill).matches(color, <Object?, Object?>{})) {
      continue;
    }
    final isExpected =
        expected != null &&
        isSameColorAs(expected).matches(color, <Object?, Object?>{});
    expect(_paintsColor(tester, color), isExpected, reason: '$reason $color');
  }
}

/// The overlay's painted color of [token]'s hue, or null when none paints.
Color? _overlayOfHue(WidgetTester tester, Color token) {
  bool sameHue(Color fill) =>
      (fill.r - token.r).abs() < 0.01 &&
      (fill.g - token.g).abs() < 0.01 &&
      (fill.b - token.b).abs() < 0.01;
  return _fills(tester).where(sameHue).lastOrNull;
}

/// A mouse resting over [at].
Future<TestGesture> _hoverAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  return mouse;
}

/// Taps 1 px inside the middle of each edge of [box], then 1 px outside it,
/// and returns how many of the inside and the outside taps [presses] counted.
Future<(int, int)> _tapsAcrossEdges(
  WidgetTester tester,
  Rect box,
  int Function() presses,
) async {
  final inside = [
    Offset(box.left + 1, box.center.dy),
    Offset(box.right - 1, box.center.dy),
    Offset(box.center.dx, box.top + 1),
    Offset(box.center.dx, box.bottom - 1),
  ];
  final outside = [
    Offset(box.left - 1, box.center.dy),
    Offset(box.right + 1, box.center.dy),
    Offset(box.center.dx, box.top - 1),
    Offset(box.center.dx, box.bottom + 1),
  ];
  final start = presses();
  for (final at in inside) {
    await tester.tapAt(at);
    await tester.pump();
  }
  final afterInside = presses();
  for (final at in outside) {
    await tester.tapAt(at);
    await tester.pump();
  }
  return (afterInside - start, presses() - afterInside);
}

void main() {
  group('StratumCircleAvatar and StratumSquaredAvatar accessibility gate', () {
    testWidgets('text scale: at twice the text size the initials keep their '
        'size and nothing overflows', (tester) async {
      final view = MediaQueryData.fromView(tester.view);
      Widget scaled(Widget avatar, double scale) => MediaQuery(
        data: view.copyWith(textScaler: TextScaler.linear(scale)),
        child: _host(avatar),
      );
      for (final (_, avatar) in _shapes) {
        for (final size in _sides.keys) {
          await tester.pumpWidget(scaled(avatar(size: size), 1));
          final shown = size == WidgetSize.tiny ? 'J' : 'JC';
          final unscaled = tester.getSize(find.text(shown));
          await tester.pumpWidget(scaled(avatar(size: size), 2));
          expect(tester.takeException(), isNull);
          expect(tester.getSize(find.text(shown)), unscaled, reason: '$size');
          expect(tester.getSize(_box), Size.square(_sides[size]!));
        }
      }
    });

    testWidgets('theme look: the fill and the initials follow the theme', (
      tester,
    ) async {
      final dark = defaultThemeSet.dark!;
      final light = _light.color;
      expect(
        dark.color.background.subtle.brand,
        isNot(isSameColorAs(light.background.subtle.brand)),
      );
      for (final theme in [_light, dark]) {
        await tester.pumpWidget(_host(_circle(), theme: theme));
        expect(
          _boxStyle(tester).backgroundColor,
          isSameColorAs(theme.color.background.subtle.brand),
        );
        expect(
          _textStyle(tester, 'JC').color,
          isSameColorAs(theme.color.text.color.brand),
        );
      }
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame after '
          'the picture arrives it ${reduced ? 'shows whole' : 'still fades '
                    'in'}', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        final picture = PendingPicture();
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: _host(
              _circle(image: picture, style: StratumAvatarStyle.image),
            ),
          ),
        );
        picture.arrive(await pictureOf(tester));
        await tester.pump();

        expect(_pictureOpacity(tester), reduced ? 1 : lessThan(1));
        expect(find.text('JC'), reduced ? findsNothing : findsOneWidget);
      });
    }
  });

  group('shape and parameters', () {
    testWidgets('both avatars take the same parameters and differ only in '
        'the corner radius', (tester) async {
      for (final size in _sides.keys) {
        await tester.pumpWidget(_host(_circle(size: size)));
        final circle = _boxStyle(tester);
        final circleText = _textStyle(
          tester,
          size == WidgetSize.tiny ? 'J' : 'JC',
        );
        await tester.pumpWidget(_host(_squared(size: size)));
        final squared = _boxStyle(tester);

        expect(
          circle.copyWith(borderRadius: null),
          squared.copyWith(borderRadius: null),
          reason: '$size',
        );
        expect(
          _textStyle(tester, size == WidgetSize.tiny ? 'J' : 'JC'),
          circleText,
        );
        expect(circle.borderRadius, BorderRadius.circular(_radiusFull));
        expect(
          squared.borderRadius,
          BorderRadius.circular(_squaredRadii[size]!),
          reason: '$size',
        );
      }
    });

    for (final (shape, avatar) in _shapes) {
      testWidgets('a $shape box takes its side in a tight 200 px parent and '
          'in an unbounded row, and a null size is the 32 px medium', (
        tester,
      ) async {
        final sizes = <WidgetSize?, double>{..._sides, null: 32};
        for (final MapEntry(key: size, value: side) in sizes.entries) {
          await tester.pumpWidget(
            _host(SizedBox.square(dimension: 200, child: avatar(size: size))),
          );
          expect(tester.getSize(_box), Size.square(side), reason: '$size');
          await tester.pumpWidget(
            _host(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [avatar(size: size)],
              ),
            ),
          );
          expect(tester.getSize(_box), Size.square(side), reason: '$size');
        }
      });
    }
  });

  group('look', () {
    testWidgets('each style draws its face: the picture, or the initials on '
        'the tint or on the solid fill', (tester) async {
      final picture = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(
        _host(_circle(image: picture, style: StratumAvatarStyle.image)),
      );
      expect(find.byType(RawImage), findsOneWidget);
      expect(find.text('JC'), findsNothing);

      for (final (style, fill) in [
        (StratumAvatarStyle.subtle, _tokens.background.subtle.brand),
        (StratumAvatarStyle.filled, _tokens.background.color.brand),
      ]) {
        await tester.pumpWidget(_host(_circle(image: picture, style: style)));
        expect(find.text('JC'), findsOneWidget, reason: style.name);
        expect(find.byType(StratumImage), findsNothing, reason: style.name);
        expect(_boxStyle(tester).backgroundColor, isSameColorAs(fill));
      }
    });

    testWidgets('no color draws brand, and gray, black, and a hue '
        'each draw their own fill, text, border, and text shadow', (
      tester,
    ) async {
      final c = _tokens;
      final shadow = _light.shadow.text;
      const subtle = StratumAvatarStyle.subtle;
      const filled = StratumAvatarStyle.filled;
      for (final (style, color, fill, text, border, shadows) in [
        (
          subtle,
          null,
          c.background.subtle.brand,
          c.text.color.brand,
          c.border.control.shaded,
          null,
        ),
        (
          subtle,
          StratumBadgeColor.gray,
          c.background.subtle.gray,
          c.text.defaults.secondary,
          c.border.control.shaded,
          null,
        ),
        (
          subtle,
          StratumBadgeColor.black,
          c.button.shaded.normal,
          c.text.defaults.primary,
          c.border.control.shaded,
          null,
        ),
        (
          filled,
          StratumBadgeColor.gray,
          c.background.color.gray,
          c.text.defaults.primaryOnColor,
          c.border.control.solid,
          shadow,
        ),
        (
          filled,
          StratumBadgeColor.indigo,
          c.background.color.indigo,
          c.text.defaults.primaryOnColor,
          c.border.control.solid,
          shadow,
        ),
        (
          filled,
          StratumBadgeColor.black,
          c.background.defaults.normalInverse,
          c.text.defaults.primaryInverse,
          c.border.control.solid,
          null,
        ),
      ]) {
        final reason = '${style.name} ${color?.name}';
        await tester.pumpWidget(_host(_circle(style: style, color: color)));
        expect(
          _boxStyle(tester).backgroundColor,
          isSameColorAs(fill),
          reason: reason,
        );
        expect(_borderColor(tester), isSameColorAs(border), reason: reason);
        final initials = _textStyle(tester, 'JC');
        expect(initials.color, isSameColorAs(text), reason: reason);
        expect(initials.shadows, shadows, reason: reason);
      }
    });

    testWidgets('white draws a 10% white tint with white text, or a white fill '
        'with 80% primary text, for dark or colored surfaces', (tester) async {
      final c = _tokens;
      for (final (style, fill, text, border) in [
        (
          StratumAvatarStyle.subtle,
          c.background.subtle.white,
          c.text.defaults.primaryOnColor,
          c.border.control.shadedOnColor,
        ),
        (
          StratumAvatarStyle.filled,
          c.background.defaults.normal,
          c.text.defaults.primary,
          c.border.control.solid,
        ),
      ]) {
        await tester.pumpWidget(
          _host(_circle(style: style, color: StratumBadgeColor.white)),
        );
        expect(_boxStyle(tester).backgroundColor, isSameColorAs(fill));
        expect(_borderColor(tester), isSameColorAs(border));
        final initials = _textStyle(tester, 'JC');
        expect(initials.color, isSameColorAs(text), reason: style.name);
        expect(initials.shadows, isNull, reason: style.name);
      }
    });

    testWidgets('a shown picture draws the same box and the same surface '
        'behind it whatever the color', (tester) async {
      final picture = ReadyPicture(await pictureOf(tester));
      final looks = <WidgetStyle>[];
      final surfaces = <Color?>{};
      for (final color in [
        StratumBadgeColor.brand,
        StratumBadgeColor.red,
        StratumBadgeColor.white,
      ]) {
        await tester.pumpWidget(
          _host(
            _circle(
              image: picture,
              style: StratumAvatarStyle.image,
              color: color,
            ),
          ),
        );
        expect(find.byType(RawImage), findsOneWidget);
        looks.add(_boxStyle(tester));
        surfaces.addAll(
          tester
              .widgetList<ContainerLayout>(
                find.descendant(
                  of: find.byType(StratumImage),
                  matching: find.byType(ContainerLayout),
                ),
              )
              .map((box) => box.style?.backgroundColor)
              .nonNulls,
        );
      }
      expect(looks.toSet(), hasLength(1));
      expect(surfaces, hasLength(1));
      expect(
        _borderColor(tester),
        isSameColorAs(_tokens.border.control.shaded),
      );
    });

    testWidgets('each size draws its initials in its text type and size', (
      tester,
    ) async {
      for (final (size, type, fontSize) in [
        (WidgetSize.extraHuge, FontType.header, 36.0),
        (WidgetSize.huge, FontType.header, 24.0),
        (WidgetSize.large, FontType.header, 18.0),
        (WidgetSize.medium, FontType.body, 14.0),
        (WidgetSize.small, FontType.body, 10.0),
        (WidgetSize.tiny, FontType.body, 10.0),
      ]) {
        final expected = await _resolved(
          tester,
          StratumTextStyle.type(type).size(fontSize).semiBold,
        );
        await tester.pumpWidget(_host(_squared(size: size)));
        final shown = _textStyle(tester, size == WidgetSize.tiny ? 'J' : 'JC');
        expect(shown.fontSize, expected.fontSize, reason: '$size');
        expect(shown.fontFamily, expected.fontFamily, reason: '$size');
        expect(shown.fontWeight, FontWeight.w600, reason: '$size');
      }
    });

    testWidgets('tiny and smaller show one letter of the name, small and up '
        'two', (tester) async {
      for (final size in WidgetSize.values) {
        await tester.pumpWidget(_host(_circle(size: size)));
        final shown = size <= WidgetSize.tiny ? 'J' : 'JC';
        expect(find.text(shown), findsOneWidget, reason: '$size');
      }
    });

    testWidgets('given initials replace the ones taken from the name', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_circle(initials: 'AC')));
      expect(find.text('AC'), findsOneWidget);
      expect(find.text('JC'), findsNothing);
    });

    testWidgets('right to left keeps the initials in their script order', (
      tester,
    ) async {
      for (final (name, shown) in [
        ('Jane Cooper', 'JC'),
        ('เอกชัย ไชยา', 'อช'),
      ]) {
        await tester.pumpWidget(
          _host(_circle(name: name), textDirection: TextDirection.rtl),
        );
        expect(find.text(shown), findsOneWidget, reason: name);
      }
    });
  });

  group('status ring', () {
    for (final (shape, avatar) in _shapes) {
      testWidgets('a $shape ring strokes its width at its gap outside the '
          'box in the outline of the box, and the box keeps its side', (
        tester,
      ) async {
        for (final MapEntry(key: size, value: (width, gap, squaredRadius))
            in _rings.entries) {
          await tester.pumpWidget(
            _host(
              avatar(
                size: size,
                statusRingColor: StratumBadgeColor.green,
                statusLabel: 'online',
              ),
            ),
          );
          final side = _sides[size]!;
          final band = Rect.fromLTWH(0, 0, side, side).inflate(gap + width / 2);
          final radius = shape == 'circle'
              ? band.width / 2
              : squaredRadius + width / 2;
          expect(
            tester.renderObject(_ring),
            paints..rrect(
              rrect: RRect.fromRectAndRadius(band, Radius.circular(radius)),
              color: _tokens.border.color.positive,
              strokeWidth: width,
              style: PaintingStyle.stroke,
            ),
            reason: '$size',
          );
          expect(tester.getSize(_box), Size.square(side), reason: '$size');
          expect(tester.getSize(_subject), Size.square(side), reason: '$size');
        }
      });
    }

    testWidgets('the ring takes the border color of its hue, black, or '
        'white', (tester) async {
      final border = _tokens.border.color;
      for (final (color, painted) in [
        (StratumBadgeColor.brand, border.brand),
        (StratumBadgeColor.red, border.negative),
        (StratumBadgeColor.black, border.black),
        (StratumBadgeColor.white, border.white),
      ]) {
        await tester.pumpWidget(
          _host(_circle(statusRingColor: color, statusLabel: 'busy')),
        );
        expect(
          tester.renderObject(_ring),
          paints..rrect(color: painted),
          reason: color.name,
        );
      }
    });

    testWidgets('no ring color draws no ring', (tester) async {
      await tester.pumpWidget(_host(_circle()));
      expect(_ring, findsNothing);
    });
  });

  group('status dot', () {
    for (final (direction, corner, inward) in [
      (TextDirection.ltr, (Rect r) => r.bottomRight, const Offset(-1, -1)),
      (TextDirection.rtl, (Rect r) => r.bottomLeft, const Offset(1, -1)),
    ]) {
      testWidgets('the status dot takes its side per size at the bottom end '
          'in ${direction.name}, on the circle at 45 degrees or on the '
          'squared corner, in a page-colored cut-out', (tester) async {
        for (final (shape, avatar) in _shapes) {
          for (final MapEntry(key: size, value: side) in _dots.entries) {
            await tester.pumpWidget(
              _host(
                avatar(
                  size: size,
                  statusDotColor: ColorEnum.green,
                  statusLabel: 'online',
                ),
                textDirection: direction,
              ),
            );
            final reason = '$shape $size';
            final dot = _dotOf(ColorEnum.green);
            final box = tester.getRect(_box);
            final inset = shape == 'circle' ? _circleDotInsets[size]! : 0.0;
            expect(tester.getSize(dot), Size.square(side), reason: reason);
            expect(
              corner(tester.getRect(dot)),
              corner(box) + inward * inset,
              reason: reason,
            );
            if (shape == 'circle') {
              _expectOnCircle(tester.getRect(dot), box, reason: reason);
            }
            final cutOut = _cutOutOf(tester, dot);
            expect(
              cutOut.style!.backgroundColor,
              isSameColorAs(_tokens.background.defaults.normal),
            );
            expect(
              tester.getSize(find.byWidget(cutOut)),
              Size.square(side + 2 * _cutOut),
              reason: reason,
            );
          }
        }
      });
    }

    testWidgets('no dot color draws no status dot', (tester) async {
      await tester.pumpWidget(_host(_circle()));
      expect(_statusDots, findsNothing);
    });
  });

  group('count badge', () {
    for (final (direction, corner, inward) in [
      (TextDirection.ltr, (Rect r) => r.topRight, const Offset(-1, 1)),
      (TextDirection.rtl, (Rect r) => r.topLeft, const Offset(1, 1)),
    ]) {
      testWidgets('a count above zero shows a small red counter from large '
          'up and a red dot below, at the top end in ${direction.name}, on '
          'the circle at 45 degrees or on the squared corner, in a white '
          'cut-out', (tester) async {
        for (final (shape, avatar) in _shapes) {
          for (final MapEntry(key: size, value: side) in _dots.entries) {
            await tester.pumpWidget(
              _host(
                avatar(size: size, badgeCount: 6),
                textDirection: direction,
              ),
            );
            final reason = '$shape $size';
            final big = switch (size) {
              WidgetSize.large ||
              WidgetSize.huge ||
              WidgetSize.extraHuge => true,
              _ => false,
            };
            final Finder mark;
            if (big) {
              mark = _counter;
              final counter = tester.widget<StratumCounter>(mark);
              expect(counter.count, 6);
              expect(counter.badgeColor, StratumBadgeColor.red);
              expect(counter.size, WidgetSize.small);
              expect(_statusDots, findsNothing, reason: reason);
            } else {
              mark = _dotOf(ColorEnum.red);
              expect(tester.getSize(mark), Size.square(side), reason: reason);
              expect(_counter, findsNothing, reason: reason);
            }
            final box = tester.getRect(_box);
            final inset = shape == 'circle' ? _circleBadgeInsets[size]! : 0.0;
            expect(
              corner(tester.getRect(mark)),
              corner(box) + inward * inset,
              reason: reason,
            );
            if (shape == 'circle') {
              _expectOnCircle(tester.getRect(mark), box, reason: reason);
            }
            expect(
              _cutOutOf(tester, mark).style!.backgroundColor,
              isSameColorAs(_tokens.background.defaults.normal),
              reason: reason,
            );
          }
        }
      });
    }

    testWidgets('a null, zero, or negative count shows no badge', (
      tester,
    ) async {
      for (final count in [null, 0, -3]) {
        for (final size in [WidgetSize.large, WidgetSize.small]) {
          await tester.pumpWidget(
            _host(_circle(size: size, badgeCount: count)),
          );
          expect(_counter, findsNothing, reason: '$count $size');
          expect(_statusDots, findsNothing, reason: '$count $size');
          expect(find.text('$count'), findsNothing, reason: '$count $size');
        }
      }
    });

    testWidgets('a count past the counter max shows its capped text while '
        'the box keeps its side', (tester) async {
      await tester.pumpWidget(
        _host(_circle(size: WidgetSize.large, badgeCount: 1000)),
      );
      expect(find.text('99+'), findsOneWidget);
      expect(tester.getSize(_box), const Size.square(48));
      expect(tester.getSize(_subject), const Size.square(48));
    });
  });

  group('status without words', () {
    for (final (words, label) in [('no', null), ('a blank', '  ')]) {
      for (final (shape, avatar) in <(String, Widget Function())>[
        (
          'circle ring',
          () => StratumCircleAvatar(
            statusRingColor: StratumBadgeColor.green,
            statusLabel: label,
          ),
        ),
        (
          'circle dot',
          () => StratumCircleAvatar(
            statusDotColor: ColorEnum.green,
            statusLabel: label,
          ),
        ),
        (
          'squared ring',
          () => StratumSquaredAvatar(
            statusRingColor: StratumBadgeColor.green,
            statusLabel: label,
          ),
        ),
        (
          'squared dot',
          () => StratumSquaredAvatar(
            statusDotColor: ColorEnum.green,
            statusLabel: label,
          ),
        ),
      ]) {
        testWidgets('a $shape with $words statusLabel fails its assert', (
          tester,
        ) async {
          await tester.pumpWidget(_host(avatar()));
          expect(
            tester.takeException(),
            isA<AssertionError>().having(
              (error) => '${error.message}',
              'message',
              contains('statusLabel'),
            ),
          );
        });
      }
    }
  });

  group('a pressable avatar with no name', () {
    for (final shape in ['circle', 'squared']) {
      for (final name in <String?>[null, '  ']) {
        testWidgets('a $shape with name "$name" builds without an assert and '
            'takes its tap', (tester) async {
          var presses = 0;
          void press() => presses++;
          await tester.pumpWidget(
            _host(
              shape == 'circle'
                  ? _circle(name: name, onPressed: press)
                  : _squared(name: name, onPressed: press),
            ),
          );
          expect(tester.takeException(), isNull);
          await tester.tap(_subject);
          expect(presses, 1);
        });
      }
    }
  });

  group('picture states', () {
    testWidgets('a loading or failed picture shows the initials, never a '
        'spinner, skeleton, or error icon', (tester) async {
      for (final picture in <ImageProvider>[
        PendingPicture(),
        const BrokenPicture(),
      ]) {
        await tester.pumpWidget(
          _host(_circle(image: picture, style: StratumAvatarStyle.image)),
        );
        await tester.pump();
        final reason = '${picture.runtimeType}';
        expect(find.text('JC'), findsOneWidget, reason: reason);
        expect(_spinner, findsNothing, reason: reason);
        expect(find.byType(SkeletonShape), findsNothing, reason: reason);
        expect(_failedIcon, findsNothing, reason: reason);
      }
    });

    testWidgets('a picture over the decode budget is never decoded and the '
        'avatar keeps its initials', (tester) async {
      var grants = 0;

      await tester.pumpWidget(
        _host(
          _circle(
            image: overBudgetPicture(onGranted: () => grants++),
            style: StratumAvatarStyle.image,
          ),
        ),
      );
      await letPicturesLoad(tester);

      expect(grants, 0);
      expect(find.text('JC'), findsOneWidget);
    });

    testWidgets('the initials take the tint of the color while the picture '
        'loads', (tester) async {
      await tester.pumpWidget(
        _host(
          _circle(
            image: PendingPicture(),
            style: StratumAvatarStyle.image,
            color: StratumBadgeColor.red,
          ),
        ),
      );
      expect(
        _textStyle(tester, 'JC').color,
        isSameColorAs(_tokens.text.color.negative),
      );
      final face = tester.widget<ContainerLayout>(
        find
            .ancestor(
              of: find.text('JC'),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );
      expect(
        face.style!.backgroundColor,
        isSameColorAs(_tokens.background.subtle.negative),
      );
    });

    testWidgets('a null or blank name with no picture shows the person '
        'icon in the tint', (tester) async {
      for (final style in StratumAvatarStyle.values) {
        for (final name in [null, '   ']) {
          await tester.pumpWidget(_host(_circle(name: name, style: style)));
          final reason = '${style.name} "$name"';
          expect(_personIcon, findsOneWidget, reason: reason);
          expect(find.byType(Text), findsNothing, reason: reason);
          expect(_spinner, findsNothing, reason: reason);
          expect(_failedIcon, findsNothing, reason: reason);
          expect(
            tester.widget<Icon>(_personIcon).color,
            isSameColorAs(_tokens.text.color.brand),
            reason: reason,
          );
          expect(
            _boxStyle(tester).backgroundColor,
            isSameColorAs(_tokens.background.subtle.brand),
            reason: reason,
          );
        }
      }
    });

    testWidgets('the picture replaces the initials once it arrives', (
      tester,
    ) async {
      final picture = PendingPicture();
      await tester.pumpWidget(
        _host(_circle(image: picture, style: StratumAvatarStyle.image)),
      );
      expect(find.text('JC'), findsOneWidget);
      picture.arrive(await pictureOf(tester));
      await tester.pumpAndSettle();
      expect(find.text('JC'), findsNothing);
      expect(_pictureOpacity(tester), 1);
    });

    testWidgets('a recycled row shows the new initials at once and never the '
        'old picture under the new name', (tester) async {
      final pictureA = ReadyPicture(await pictureOf(tester));
      await tester.pumpWidget(
        _host(
          _circle(
            name: 'Jane Cooper',
            image: pictureA,
            style: StratumAvatarStyle.image,
          ),
        ),
      );
      expect(find.byType(RawImage), findsOneWidget);

      await tester.pumpWidget(
        _host(
          _circle(
            name: 'Ken Adams',
            image: PendingPicture(),
            style: StratumAvatarStyle.image,
          ),
        ),
      );
      expect(find.text('KA'), findsOneWidget);
      final shown = tester
          .widgetList<RawImage>(find.byType(RawImage))
          .where((raw) => raw.image != null);
      expect(shown, isEmpty);
    });

    for (final (shape, avatar) in _shapes) {
      testWidgets('in skeleton mode a $shape box in every style, with or '
          'without a picture, is one skeleton shape in its outline', (
        tester,
      ) async {
        final picture = ReadyPicture(await pictureOf(tester));
        for (final style in StratumAvatarStyle.values) {
          for (final image in [null, picture]) {
            for (final MapEntry(key: size, value: side) in _sides.entries) {
              await tester.pumpWidget(
                _host(
                  SkeletonModeScope(
                    child: Skeletonizer(
                      child: avatar(image: image, style: style, size: size),
                    ),
                  ),
                ),
              );
              final reason = '${style.name} ${image != null} $size';
              final shapes = find.byType(SkeletonShape);
              expect(shapes, findsOneWidget, reason: reason);
              expect(tester.getSize(shapes), Size.square(side), reason: reason);
              expect(
                tester.widget<SkeletonShape>(shapes).radius,
                shape == 'circle' ? _radiusFull : _squaredRadii[size],
                reason: reason,
              );
              expect(find.byType(Text), findsNothing, reason: reason);
              expect(find.byType(Icon), findsNothing, reason: reason);
              expect(find.byType(StratumImage), findsNothing, reason: reason);
            }
          }
        }
      });
    }

    testWidgets('in skeleton mode a pressable avatar reads as one image and '
        'takes no tap', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        var presses = 0;
        await tester.pumpWidget(
          _host(
            SkeletonModeScope(
              child: Skeletonizer(
                child: avatar(
                  size: WidgetSize.large,
                  onPressed: () => presses++,
                ),
              ),
            ),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Jane Cooper')),
          isSemantics(label: 'Jane Cooper', isImage: true, isButton: false),
          reason: shape,
        );
        expect(find.byType(StratumInkWell), findsNothing, reason: shape);
        await tester.tap(find.byType(SkeletonShape), warnIfMissed: false);
        await tester.pump();
        expect(presses, 0, reason: shape);
      }
      handle.dispose();
    });

    for (final size in [WidgetSize.large, WidgetSize.small]) {
      testWidgets('in skeleton mode an avatar at ${size.name} with a ring, a '
          'dot, and a count draws only its skeleton shape at its side', (
        tester,
      ) async {
        for (final (_, avatar) in _shapes) {
          await tester.pumpWidget(
            _host(
              SkeletonModeScope(
                child: Skeletonizer(
                  child: avatar(
                    size: size,
                    statusRingColor: StratumBadgeColor.green,
                    statusDotColor: ColorEnum.green,
                    statusLabel: 'online',
                    badgeCount: 6,
                  ),
                ),
              ),
            ),
          );
          expect(find.byType(SkeletonShape), findsOneWidget);
          expect(_ring, findsNothing);
          expect(_statusDots, findsNothing);
          expect(_counter, findsNothing);
          expect(tester.getSize(_subject), Size.square(_sides[size]!));
        }
      });
    }
  });

  group('pressing', () {
    testWidgets('with no onPressed the avatar takes no focus, and a hover or a '
        'press draws no overlay', (tester) async {
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(_keyboardHost(avatar()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_avatarHasFocus, isFalse, reason: shape);

        final center = tester.getCenter(_box);
        final mouse = await _hoverAt(tester, center);
        await tester.pumpAndSettle();
        _expectOverlay(tester, _light, null, reason: '$shape hover');
        await mouse.down(center);
        await tester.pumpAndSettle();
        _expectOverlay(tester, _light, null, reason: '$shape press');
        await mouse.up();
        await mouse.removePointer();
      }
    });

    for (final (row, style, color, hover, press)
        in <
          (
            String,
            StratumAvatarStyle,
            StratumBadgeColor?,
            Color Function(StratumColorStateTokens),
            Color Function(StratumColorStateTokens),
          )
        >[
          (
            'filled brand',
            StratumAvatarStyle.filled,
            StratumBadgeColor.brand,
            (s) => s.hover,
            (s) => s.press,
          ),
          (
            'filled white',
            StratumAvatarStyle.filled,
            StratumBadgeColor.white,
            (s) => s.hover,
            (s) => s.press,
          ),
          (
            'subtle brand',
            StratumAvatarStyle.subtle,
            StratumBadgeColor.brand,
            (s) => s.hoverLight,
            (s) => s.pressLight,
          ),
          (
            'subtle white',
            StratumAvatarStyle.subtle,
            StratumBadgeColor.white,
            (s) => s.hoverReverseLight,
            (s) => s.pressReverseLight,
          ),
          (
            'image',
            StratumAvatarStyle.image,
            null,
            (s) => s.hoverLight,
            (s) => s.pressLight,
          ),
        ]) {
      testWidgets('a pressable $row avatar draws its own hover overlay on '
          'hover and its own press overlay on press, in light and dark', (
        tester,
      ) async {
        final picture = ReadyPicture(await pictureOf(tester));
        for (final theme in [_light, defaultThemeSet.dark!]) {
          final states = theme.color.state;
          final reason = '$row ${theme == _light ? 'light' : 'dark'}';
          await tester.pumpWidget(
            _host(
              _circle(
                style: style,
                color: color,
                image: picture,
                size: WidgetSize.large,
                onPressed: () {},
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          _expectOverlay(tester, theme, null, reason: '$reason rest');

          final center = tester.getCenter(_box);
          final mouse = await _hoverAt(tester, center);
          await tester.pumpAndSettle();
          _expectOverlay(tester, theme, hover(states), reason: '$reason hover');

          await mouse.down(center);
          await tester.pumpAndSettle();
          _expectOverlay(tester, theme, press(states), reason: '$reason press');
          await mouse.up();
          await mouse.removePointer();
          await tester.pumpAndSettle();
        }
      });
    }

    testWidgets('the hover overlay fades in over the theme fast level', (
      tester,
    ) async {
      final fast = _light.animation.fast.duration!;
      final target = _tokens.state.hoverLight;
      await tester.pumpWidget(
        _host(_circle(size: WidgetSize.large, onPressed: () {})),
      );
      await _hoverAt(tester, tester.getCenter(_box));
      await tester.pump();
      await tester.pump(fast ~/ 2);
      final midway = _overlayOfHue(tester, target)!;
      expect(midway.a, greaterThan(0));
      expect(midway.a, lessThan(target.a));

      await tester.pump(fast ~/ 2 + const Duration(milliseconds: 1));
      expect(_overlayOfHue(tester, target), isSameColorAs(target));
    });

    testWidgets('a hovered or pressed state draws its overlay only with '
        'onPressed', (tester) async {
      for (final (state, color) in [
        (FullWidgetState.hovered, _tokens.state.hoverLight),
        (FullWidgetState.pressed, _tokens.state.pressLight),
      ]) {
        await tester.pumpWidget(_host(_circle(state: state, onPressed: () {})));
        _expectOverlay(tester, _light, color, reason: state.name);
        await tester.pumpWidget(_host(_circle(state: state)));
        _expectOverlay(tester, _light, null, reason: '${state.name} inert');
      }
    });

    testWidgets('an inert avatar draws the state a scope above hands it, and '
        'a pressable one keeps its own', (tester) async {
      for (final (state, color) in [
        (FullWidgetState.hovered, _tokens.state.hoverLight),
        (FullWidgetState.pressed, _tokens.state.pressLight),
      ]) {
        await tester.pumpWidget(
          _host(AvatarStateScope(state: state, child: _circle())),
        );
        _expectOverlay(tester, _light, color, reason: '${state.name} inert');
        await tester.pumpWidget(
          _host(
            AvatarStateScope(
              state: state,
              child: _circle(onPressed: () {}),
            ),
          ),
        );
        _expectOverlay(tester, _light, null, reason: '${state.name} pressable');
      }
    });

    testWidgets('keyboard focus draws a focus ring in the shape of the box', (
      tester,
    ) async {
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(
          _keyboardHost(avatar(size: WidgetSize.large, onPressed: () {})),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_avatarHasFocus, isTrue, reason: shape);
        final ring = tester.widget<StratumFocusBorder>(
          find.descendant(
            of: _subject,
            matching: find.byType(StratumFocusBorder),
          ),
        );
        expect(ring.state, FullWidgetState.focused, reason: shape);
        expect(
          ring.borderRadius,
          _boxStyle(tester).borderRadius,
          reason: shape,
        );
      }
    });

    for (final (shape, avatar) in _shapes) {
      testWidgets('keyboard focus draws a $shape focus ring past the status '
          'ring by the theme gap, so both rings show', (tester) async {
        final themeGap = _light.focus.outsideGap;
        for (final MapEntry(key: size, value: (width, gap, _))
            in _rings.entries) {
          for (final hasRing in [false, true]) {
            await tester.pumpWidget(
              _keyboardHost(
                avatar(
                  size: size,
                  statusRingColor: hasRing ? StratumBadgeColor.green : null,
                  statusLabel: hasRing ? 'online' : null,
                  onPressed: () {},
                ),
              ),
            );
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pumpAndSettle();
            expect(
              _focusRingOutset(tester),
              themeGap + (hasRing ? gap + width : 0),
              reason: '$size ${hasRing ? 'with' : 'without'} a status ring',
            );
          }
        }
      });
    }

    testWidgets('a tap, Enter, and Space each run onPressed once', (
      tester,
    ) async {
      for (final (shape, avatar) in _shapes) {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(avatar(onPressed: () => presses++)),
        );
        await tester.tap(_box);
        await tester.pump();
        expect(presses, 1, reason: '$shape tap');
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(presses, 2, reason: '$shape Enter');
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(presses, 3, reason: '$shape Space');
      }
    });

    for (final (shape, avatar) in _shapes) {
      testWidgets(
        'a pressable $shape avatar lays out, reads, and takes taps across '
        'exactly its box at every size',
        variant: TargetPlatformVariant.all(),
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final MapEntry(key: size, value: side) in _sides.entries) {
            var presses = 0;
            await tester.pumpWidget(
              _host(avatar(size: size, onPressed: () => presses++)),
            );
            final reason = '$size';
            expect(tester.getSize(_subject), Size.square(side), reason: reason);
            expect(
              tester.getSemantics(find.bySemanticsLabel('Jane Cooper')).rect,
              Offset.zero & Size.square(side),
              reason: reason,
            );
            final (inside, outside) = await _tapsAcrossEdges(
              tester,
              tester.getRect(_box),
              () => presses,
            );
            expect(inside, 4, reason: reason);
            expect(outside, 0, reason: reason);
          }
          handle.dispose();
        },
      );
    }

    testWidgets('two pressable tiny avatars side by side each take only the '
        'taps inside their own box, and a tap just outside a lone avatar '
        'reaches none', (tester) async {
      var first = 0;
      var second = 0;
      await tester.pumpWidget(
        _host(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _circle(size: WidgetSize.tiny, onPressed: () => first++),
              _squared(size: WidgetSize.tiny, onPressed: () => second++),
            ],
          ),
        ),
      );
      final left = tester.getRect(_subject.first);
      final right = tester.getRect(_subject.last);
      expect(left.right, right.left);

      await tester.tapAt(Offset(left.right - 1, left.center.dy));
      await tester.pump();
      expect((first, second), (1, 0));
      await tester.tapAt(Offset(right.left + 1, right.center.dy));
      await tester.pump();
      expect((first, second), (1, 1));

      var lone = 0;
      await tester.pumpWidget(
        _host(_circle(size: WidgetSize.tiny, onPressed: () => lone++)),
      );
      final (_, outside) = await _tapsAcrossEdges(
        tester,
        tester.getRect(_box),
        () => lone,
      );
      expect(outside, 0);
    });

    testWidgets('a tap on the status dot or the count badge presses the '
        'avatar', (tester) async {
      for (final (shape, avatar) in _shapes) {
        var presses = 0;
        await tester.pumpWidget(
          _host(
            avatar(
              size: WidgetSize.large,
              statusDotColor: ColorEnum.green,
              statusLabel: 'online',
              badgeCount: 6,
              onPressed: () => presses++,
            ),
          ),
        );
        await tester.tapAt(tester.getCenter(_statusDots));
        await tester.pump();
        expect(presses, 1, reason: '$shape dot');
        await tester.tapAt(tester.getCenter(_counter));
        await tester.pump();
        expect(presses, 2, reason: '$shape badge');
      }
    });

    testWidgets('a count badge that comes and goes keeps the focus and the '
        'shown picture of a focused pressable avatar', (tester) async {
      final picture = ReadyPicture(await pictureOf(tester));
      for (final (shape, avatar) in _shapes) {
        Widget withCount(int count) => _keyboardHost(
          avatar(
            size: WidgetSize.large,
            image: picture,
            style: StratumAvatarStyle.image,
            badgeCount: count,
            onPressed: () {},
          ),
        );
        await tester.pumpWidget(withCount(0));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_avatarHasFocus, isTrue, reason: shape);
        final shown = tester.element(find.byType(RawImage));

        for (final count in [1, 0]) {
          await tester.pumpWidget(withCount(count));
          await tester.pump();
          final reason = '$shape count $count';
          expect(_avatarHasFocus, isTrue, reason: reason);
          expect(
            tester.element(find.byType(RawImage)),
            same(shown),
            reason: reason,
          );
          expect(_pictureOpacity(tester), 1, reason: reason);
        }
      }
    });

    testWidgets('a disabled avatar draws at half opacity, runs nothing on a '
        'tap or a key, and reads as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(avatar(disabled: true, onPressed: () => presses++)),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<AnimatedOpacity>(
                find
                    .descendant(
                      of: _subject,
                      matching: find.byType(AnimatedOpacity),
                    )
                    .first,
              )
              .opacity,
          0.5,
          reason: shape,
        );
        await tester.tap(_box, warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(presses, 0, reason: shape);
        expect(_avatarHasFocus, isFalse, reason: shape);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Jane Cooper')),
          isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
          reason: shape,
        );
      }
      handle.dispose();
    });
  });

  group('custom size', () {
    Future<TextStyle> initialsOf(
      WidgetTester tester,
      Widget avatar,
      String shown,
    ) async {
      await tester.pumpWidget(_host(avatar));
      return _textStyle(tester, shown);
    }

    for (final (shape, avatar) in _shapes) {
      for (final style in [
        StratumAvatarStyle.subtle,
        StratumAvatarStyle.filled,
      ]) {
        testWidgets(
          "custom size draws the box and takes the lower step's parts: "
          '$shape ${style.name}',
          (tester) async {
            final medium = await initialsOf(
              tester,
              avatar(style: style, size: WidgetSize.medium),
              'JC',
            );
            final tiny = await initialsOf(
              tester,
              avatar(style: style, size: WidgetSize.tiny),
              'J',
            );

            await tester.pumpWidget(
              _host(avatar(style: style, customSize: 40)),
            );
            expect(tester.getSize(_box), const Size.square(40));
            expect(_textStyle(tester, 'JC'), medium);

            const step = WidgetSize.medium;
            final metrics = StratumAvatarMetrics.of(step);
            await tester.pumpWidget(
              _host(avatar(style: style, name: null, customSize: 40)),
            );
            expect(tester.widget<Icon>(_personIcon).size, metrics.icon);

            await tester.pumpWidget(
              _host(
                avatar(
                  style: style,
                  customSize: 40,
                  statusRingColor: StratumBadgeColor.green,
                  statusDotColor: ColorEnum.green,
                  statusLabel: 'online',
                ),
              ),
            );
            final ringWidth = metrics.ringWidth;
            final band = const Rect.fromLTWH(
              0,
              0,
              40,
              40,
            ).inflate(metrics.ringGap + ringWidth / 2);
            expect(
              tester.renderObject(_ring),
              paints..rrect(
                rrect: RRect.fromRectAndRadius(
                  band,
                  Radius.circular(
                    shape == 'circle'
                        ? band.width / 2
                        : _ringRadii[style]![step]! + ringWidth / 2,
                  ),
                ),
                color: _tokens.border.color.positive,
                strokeWidth: ringWidth,
                style: PaintingStyle.stroke,
              ),
            );
            final dot = _dotOf(ColorEnum.green);
            final dotSide = metrics.statusDot;
            expect(tester.getSize(dot), Size.square(dotSide));
            expect(
              tester.getSize(find.byWidget(_cutOutOf(tester, dot))),
              Size.square(dotSide + 2 * metrics.cutOut),
            );

            await tester.pumpWidget(
              _host(avatar(style: style, customSize: 40)),
            );
            if (shape == 'squared') {
              expect(
                _boxStyle(tester).borderRadius,
                BorderRadius.circular(_squaredRadii[step]!),
              );
            }

            await tester.pumpWidget(
              _host(avatar(style: style, customSize: 20)),
            );
            expect(tester.getSize(_box), const Size.square(20));
            expect(find.text('JC'), findsNothing);
            expect(_textStyle(tester, 'J'), tiny);

            await tester.pumpWidget(
              _host(avatar(style: style, customSize: 10)),
            );
            expect(tester.getSize(_box), const Size.square(10));
            expect(_textStyle(tester, 'J'), tiny);

            final extraHuge = await initialsOf(
              tester,
              avatar(style: style, size: WidgetSize.extraHuge),
              'JC',
            );
            await tester.pumpWidget(
              _host(avatar(style: style, customSize: 140)),
            );
            expect(tester.getSize(_box), const Size.square(140));
            expect(_textStyle(tester, 'JC'), extraHuge);

            await tester.pumpWidget(
              _host(avatar(style: style, customSize: 56, badgeCount: 6)),
            );
            expect(_counter, findsOneWidget);
            await tester.pumpWidget(
              _host(avatar(style: style, customSize: 40, badgeCount: 6)),
            );
            expect(_counter, findsNothing);
            expect(_dotOf(ColorEnum.red), findsOneWidget);
          },
        );
      }

      testWidgets(
        'custom size keeps the box when the picture arrives after the first '
        'frame: $shape',
        (tester) async {
          final picture = PendingPicture();
          await tester.pumpWidget(
            _host(
              avatar(
                image: picture,
                style: StratumAvatarStyle.image,
                customSize: 40,
              ),
            ),
          );
          expect(tester.getSize(_box), const Size.square(40));
          picture.arrive(await pictureOf(tester));
          await tester.pumpAndSettle();
          expect(find.text('JC'), findsNothing);
          expect(tester.getSize(_box), const Size.square(40));
          expect(tester.getSize(find.byType(RawImage)), const Size.square(40));
        },
      );

      testWidgets('custom size draws the skeleton shape at the custom box: '
          '$shape', (tester) async {
        await tester.pumpWidget(
          _host(
            SkeletonModeScope(
              child: Skeletonizer(child: avatar(customSize: 40)),
            ),
          ),
        );
        expect(
          tester.getSize(find.byType(SkeletonShape)),
          const Size.square(40),
        );
        expect(tester.getSize(_subject), const Size.square(40));
      });

      if (shape == 'circle') {
        testWidgets("custom size rests a circle's dot and count mark on the "
            'circle of the custom box', (tester) async {
          for (final custom in [40.0, 56.0, 70.0]) {
            await tester.pumpWidget(
              _host(
                avatar(
                  customSize: custom,
                  statusDotColor: ColorEnum.green,
                  statusLabel: 'online',
                  badgeCount: 6,
                ),
              ),
            );
            final box = tester.getRect(_box);
            final badge = custom >= 48 ? _counter : _dotOf(ColorEnum.red);
            for (final mark in [_dotOf(ColorEnum.green), badge]) {
              _expectOnCircle(tester.getRect(mark), box, reason: '$custom');
            }
          }
        });
      }

      for (final side in [56.0, 24.0]) {
        testWidgets("custom style: an instance style's box side wins over "
            'customSize, larger or smaller: $shape ${side.toInt()}', (
          tester,
        ) async {
          final style = StratumChipStyle(
            box: WidgetStyle(width: side, height: side),
          );
          await tester.pumpWidget(
            _host(
              shape == 'circle'
                  ? StratumCircleAvatar(
                      name: 'Jane Cooper',
                      customSize: 40,
                      customStyle: style,
                    )
                  : StratumSquaredAvatar(
                      name: 'Jane Cooper',
                      customSize: 40,
                      customStyle: style,
                    ),
            ),
          );

          expect(tester.getSize(_box), Size.square(side));
        });
      }

      testWidgets('text scale: at twice the text size the initials of a '
          "custom box keep their step's size and the box stays fixed: $shape", (
        tester,
      ) async {
        final view = MediaQueryData.fromView(tester.view);
        Widget scaled(double scale) => MediaQuery(
          data: view.copyWith(textScaler: TextScaler.linear(scale)),
          child: _host(avatar(customSize: 40)),
        );
        await tester.pumpWidget(scaled(1));
        final unscaled = tester.getSize(find.text('JC'));
        await tester.pumpWidget(scaled(2));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.text('JC')), unscaled);
        expect(tester.getSize(_box), const Size.square(40));
      });

      for (final custom in [20.0, 40.0]) {
        testWidgets(
          "a custom-size avatar's hit area is its custom box: $shape "
          '${custom.toInt()}',
          variant: const TargetPlatformVariant({
            TargetPlatform.android,
            TargetPlatform.iOS,
          }),
          (tester) async {
            var presses = 0;
            await tester.pumpWidget(
              _host(avatar(customSize: custom, onPressed: () => presses++)),
            );
            final box = tester.getRect(_box);
            expect(box.size, Size.square(custom));

            await tester.tapAt(box.centerRight + const Offset(4, 0));
            await tester.pump();
            expect(presses, 0);

            await tester.tapAt(box.center);
            await tester.pump();
            expect(presses, 1);
          },
        );
      }
    }
  });
  group('metrics', () {
    final shapes = <String, _Avatar>{'circle': _circle, 'squared': _squared};
    final medium = StratumAvatarMetrics.of(WidgetSize.medium);

    AvatarRingPainter painter(WidgetTester tester) =>
        tester.widget<CustomPaint>(_ring).painter! as AvatarRingPainter;

    for (final MapEntry(key: shape, value: avatar) in shapes.entries) {
      testWidgets('$shape metrics draw their ring width, gap, icon, and dot '
          'while a sibling with none keeps the step', (tester) async {
        final custom = medium.copyWith(
          ringWidth: 4,
          ringGap: 5,
          icon: 20,
          statusDot: 10,
        );
        await tester.pumpWidget(
          _host(
            Column(
              children: [
                avatar(
                  name: null,
                  statusRingColor: StratumBadgeColor.green,
                  statusDotColor: ColorEnum.green,
                  statusLabel: 'online',
                  metrics: custom,
                ),
                avatar(
                  name: null,
                  statusRingColor: StratumBadgeColor.green,
                  statusDotColor: ColorEnum.green,
                  statusLabel: 'online',
                ),
              ],
            ),
          ),
        );
        final painters = tester
            .widgetList<CustomPaint>(_ring)
            .map((paint) => paint.painter! as AvatarRingPainter)
            .toList();
        expect(painters.first.width, 4);
        expect(painters.first.gap, 5);
        expect(painters.last.width, medium.ringWidth);
        expect(painters.last.gap, medium.ringGap);
        final icons = tester.widgetList<Icon>(_personIcon).toList();
        expect(icons.first.size, 20);
        expect(icons.last.size, medium.icon);
        expect(tester.getSize(_statusDots.first), const Size.square(10));
        expect(tester.getSize(_statusDots.last), Size.square(medium.statusDot));
      });

      testWidgets('$shape metrics set the box side, and a custom size and a '
          'custom style win over it', (tester) async {
        final custom = medium.copyWith(side: 40);
        await tester.pumpWidget(_host(avatar(metrics: custom)));
        expect(tester.getSize(_box), const Size.square(40));

        await tester.pumpWidget(_host(avatar(metrics: custom, customSize: 50)));
        expect(tester.getSize(_box), const Size.square(50));

        await tester.pumpWidget(
          _host(
            avatar(
              metrics: custom,
              customStyle: const StratumChipStyle(
                box: WidgetStyle(width: 60, height: 60),
              ),
            ),
          ),
        );
        expect(tester.getSize(_box), const Size.square(60));
      });

      testWidgets('$shape metrics move the dot and the count with the box '
          'inset', (tester) async {
        final custom = StratumAvatarMetrics.of(WidgetSize.large)
            .copyWith(circleDotInset: 6, circleBadgeInset: 7);
        await tester.pumpWidget(
          _host(
            avatar(
              size: WidgetSize.large,
              statusDotColor: ColorEnum.green,
              statusLabel: 'online',
              badgeCount: 4,
              metrics: custom,
            ),
          ),
        );
        final box = tester.getRect(_box);
        final dot = tester.getRect(_dotOf(ColorEnum.green));
        expect(
          box.right - dot.right,
          shape == 'circle' ? 6.0 : 0.0,
          reason: shape,
        );
        final count = tester.getRect(_counter);
        expect(
          box.right - count.right,
          shape == 'circle' ? 7.0 : 0.0,
          reason: shape,
        );
        expect(
          count.top - box.top,
          shape == 'circle' ? 7.0 : 0.0,
          reason: shape,
        );
      });

      testWidgets('$shape draws a corner counter from large up with the '
          'forwarded counter metrics, and a sibling with none keeps its '
          'step', (tester) async {
        final custom = StratumCounterMetrics.of(WidgetSize.small)
            .copyWith(height: 24);
        await tester.pumpWidget(
          _host(
            Column(
              children: [
                avatar(
                  size: WidgetSize.large,
                  badgeCount: 6,
                  counterMetrics: custom,
                ),
                avatar(size: WidgetSize.large, badgeCount: 6),
              ],
            ),
          ),
        );
        expect(tester.getSize(_counter.first).height, 24);
        expect(
          tester.getSize(_counter.last).height,
          StratumCounterMetrics.of(WidgetSize.small).height,
        );
      });

      testWidgets('$shape below large draws a dot for the count, so the '
          'counter metrics draw nothing', (tester) async {
        final custom = StratumCounterMetrics.of(WidgetSize.small)
            .copyWith(height: 24);
        await tester.pumpWidget(
          _host(
            avatar(
              size: WidgetSize.medium,
              badgeCount: 6,
              counterMetrics: custom,
            ),
          ),
        );
        expect(_counter, findsNothing);
        expect(
          tester.getSize(find.byType(StratumStatusDot)),
          Size.square(medium.statusDot),
        );
      });

      testWidgets('$shape passes the image metrics to the inner image, and '
          'a sibling with none passes null', (tester) async {
        final picture = ReadyPicture(await pictureOf(tester));
        final custom = StratumMediaMetrics.of(WidgetSize.medium)
            .copyWith(iconSize: 30);
        await tester.pumpWidget(
          _host(
            Column(
              children: [
                avatar(
                  image: picture,
                  style: StratumAvatarStyle.image,
                  imageMetrics: custom,
                ),
                avatar(image: picture, style: StratumAvatarStyle.image),
              ],
            ),
          ),
        );
        final images = tester
            .widgetList<StratumImage>(
              find.descendant(
                of: _subject,
                matching: find.byType(StratumImage),
              ),
            )
            .toList();
        expect(images.first.metrics, custom);
        expect(images.last.metrics, isNull);
      });
    }

    testWidgets("a circle's radius takes the theme's radius.full token", (
      tester,
    ) async {
      final themed = _light.copyWith(
        radius: {
          ..._light.radius,
          'full': const StratumByWindowSize.all(StratumDimension.fixed(3)),
        },
      );
      await tester.pumpWidget(_host(_circle(), theme: themed));
      expect(_boxStyle(tester).borderRadius, BorderRadius.circular(3));
    });

    for (final MapEntry(key: size, value: token) in {
      WidgetSize.tiny: 'xs',
      WidgetSize.small: 'sm',
      WidgetSize.medium: 'md',
      WidgetSize.large: 'md',
      WidgetSize.huge: 'md',
      WidgetSize.extraHuge: 'md',
    }.entries) {
      testWidgets("a squared ${size.name} radius takes the theme's "
          'radius.$token token', (tester) async {
        final themed = _light.copyWith(
          radius: {
            ..._light.radius,
            token: const StratumByWindowSize.all(StratumDimension.fixed(3)),
          },
        );
        await tester.pumpWidget(_host(_squared(size: size), theme: themed));
        expect(_boxStyle(tester).borderRadius, BorderRadius.circular(3));
      });
    }

    final ringTokens = <StratumAvatarStyle, Map<WidgetSize, String>>{
      StratumAvatarStyle.image: {
        WidgetSize.tiny: 'sm',
        WidgetSize.small: 'md',
        WidgetSize.medium: 'lg',
        WidgetSize.large: 'lg',
        WidgetSize.huge: 'lg',
        WidgetSize.extraHuge: 'lg',
      },
      StratumAvatarStyle.subtle: {
        WidgetSize.tiny: 'sm',
        WidgetSize.small: 'md',
        WidgetSize.medium: 'lg',
        WidgetSize.large: 'lg',
        WidgetSize.huge: 'lg',
        WidgetSize.extraHuge: 'lg',
      },
      StratumAvatarStyle.filled: {
        WidgetSize.tiny: 'sm',
        WidgetSize.small: 'md',
        WidgetSize.medium: 'lg',
        WidgetSize.large: 'lg',
        WidgetSize.huge: 'lg',
        WidgetSize.extraHuge: 'lg',
      },
    };
    for (final MapEntry(key: style, value: tokens) in ringTokens.entries) {
      for (final MapEntry(key: size, value: token) in tokens.entries) {
        testWidgets("a squared ${style.name} ${size.name} ring's inner radius "
            'takes the theme radius.$token token', (tester) async {
          final themed = _light.copyWith(
            radius: {
              ..._light.radius,
              token: const StratumByWindowSize.all(StratumDimension.fixed(3)),
            },
          );
          await tester.pumpWidget(
            _host(
              _squared(
                size: size,
                style: style,
                statusRingColor: StratumBadgeColor.green,
                statusLabel: 'online',
              ),
              theme: themed,
            ),
          );
          expect(painter(tester).innerRadius, 3);
        });
      }
    }
  });

  group('pressable avatar', () {
    for (final (shape, avatar) in _shapes) {
      testWidgets(
        'mouse cursor: a mouse on a pressable $shape avatar shows the '
        'enabled tap cursor, the forbidden cursor while disabled',
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);

          await tester.pumpWidget(
            _host(withCursorSentinel(avatar(onPressed: () {}))),
          );
          expect(
            await cursorAt(tester, tester.getCenter(_subject)),
            enabledTapCursor,
          );

          await tester.pumpWidget(
            _host(withCursorSentinel(avatar(disabled: true, onPressed: () {}))),
          );
          await tester.pumpAndSettle();
          expect(
            await cursorAt(tester, tester.getCenter(_subject)),
            SystemMouseCursors.forbidden,
          );
        },
      );
    }
  });
}
