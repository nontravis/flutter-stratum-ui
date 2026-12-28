import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/avatar_body.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

typedef _Avatar = Widget Function({
  String? name,
  StratumAvatarStyle style,
  WidgetSize? size,
  double? customSize,
  StratumBadgeColor? statusRingColor,
  ColorEnum? statusDotColor,
  String? statusLabel,
  int? badgeCount,
  String? badgeLabel,
  bool decorative,
  StratumChipStyle? customStyle,
  bool disabled,
  VoidCallback? onPressed,
});

Widget _circle({
  String? name = 'Jane Cooper',
  StratumAvatarStyle style = StratumAvatarStyle.subtle,
  StratumBadgeColor? color,
  WidgetSize? size,
  double? customSize,
  StratumBadgeColor? statusRingColor,
  ColorEnum? statusDotColor,
  String? statusLabel,
  int? badgeCount,
  String? badgeLabel,
  bool decorative = false,
  StratumChipStyle? customStyle,
  bool disabled = false,
  VoidCallback? onPressed,
}) => decorative
    ? StratumCircleAvatar.decorative(
        name: name,
        style: style,
        color: color,
        size: size,
        customSize: customSize,
        statusRingColor: statusRingColor,
        statusDotColor: statusDotColor,
        statusLabel: statusLabel,
        badgeCount: badgeCount,
        badgeLabel: badgeLabel,
        customStyle: customStyle,
        disabled: disabled,
      )
    : StratumCircleAvatar(
        name: name,
        style: style,
        color: color,
        size: size,
        customSize: customSize,
        statusRingColor: statusRingColor,
        statusDotColor: statusDotColor,
        statusLabel: statusLabel,
        badgeCount: badgeCount,
        badgeLabel: badgeLabel,
        customStyle: customStyle,
        disabled: disabled,
        onPressed: onPressed,
      );

Widget _squared({
  String? name = 'Jane Cooper',
  StratumAvatarStyle style = StratumAvatarStyle.subtle,
  WidgetSize? size,
  double? customSize,
  StratumBadgeColor? statusRingColor,
  ColorEnum? statusDotColor,
  String? statusLabel,
  int? badgeCount,
  String? badgeLabel,
  bool decorative = false,
  StratumChipStyle? customStyle,
  bool disabled = false,
  VoidCallback? onPressed,
}) => decorative
    ? StratumSquaredAvatar.decorative(
        name: name,
        style: style,
        size: size,
        customSize: customSize,
        statusRingColor: statusRingColor,
        statusDotColor: statusDotColor,
        statusLabel: statusLabel,
        badgeCount: badgeCount,
        badgeLabel: badgeLabel,
        customStyle: customStyle,
        disabled: disabled,
      )
    : StratumSquaredAvatar(
        name: name,
        style: style,
        size: size,
        customSize: customSize,
        statusRingColor: statusRingColor,
        statusDotColor: statusDotColor,
        statusLabel: statusLabel,
        badgeCount: badgeCount,
        badgeLabel: badgeLabel,
        customStyle: customStyle,
        disabled: disabled,
        onPressed: onPressed,
      );

const _shapes = <(String, _Avatar)>[('circle', _circle), ('squared', _squared)];

const _accessible = Color(0xFF102030);

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// The four bundled themes, by name.
List<(String, StratumThemeData)> get _bundledThemes => [
  ('light', defaultThemeSet.light),
  ('dark', defaultThemeSet.dark!),
  ('high-contrast light', defaultThemeSet.highContrastLight!),
  ('high-contrast dark', defaultThemeSet.highContrastDark!),
];

/// The contrast of the initials against the box fill, both laid on the page
/// background of [theme].
double _initialsContrast(
  WidgetTester tester,
  StratumThemeData theme, {
  Color? surface,
}) {
  final page = surface ?? theme.color.background.defaults.normal;
  final fill = Color.alphaBlend(_boxStyle(tester).backgroundColor!, page);
  final text = tester.widget<Text>(find.text('JC')).style!.color!;
  return _contrast(Color.alphaBlend(text, fill), fill);
}

StratumThemeData get _light => defaultThemeSet.light;

Finder get _subject => find.byWidgetPredicate(
  (widget) => widget is StratumCircleAvatar || widget is StratumSquaredAvatar,
);

Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

WidgetStyle _boxStyle(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_box).style!;

/// [child] on the page background of [theme], else the light theme.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? _light;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

Widget _localized(Widget child, Locale locale) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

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

void _noop() {}

/// The six sizes Figma draws, with the side of each box.
const Map<WidgetSize, double> _sides = {
  WidgetSize.tiny: 16.0,
  WidgetSize.small: 24.0,
  WidgetSize.medium: 32.0,
  WidgetSize.large: 48.0,
  WidgetSize.huge: 64.0,
  WidgetSize.extraHuge: 96.0,
};

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// Whether the primary focus sits inside a widget of type [T].
bool _focusIsIn<T extends Widget>() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<T>() !=
    null;

/// The color of the ring the avatar of type [T] paints, the last `drawDRRect`
/// under its focus border, or null when it paints none.
Color? _ringOf<T extends Widget>(WidgetTester tester) {
  Color? color;
  expect(
    tester.renderObject(
      find.descendant(
        of: find.byType(T),
        matching: find.byType(StratumFocusBorder),
      ),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// Whether the avatar box fills [color] over an area, as the overlay does.
bool _fillsWith(WidgetTester tester, Color color) {
  var found = false;
  expect(
    tester.renderObject(_box),
    paints..everything((method, arguments) {
      if (method != #drawRRect && method != #drawRect) return true;
      final paint = arguments.whereType<Paint>().single;
      if (paint.style == PaintingStyle.fill &&
          isSameColorAs(color).matches(paint.color, <Object?, Object?>{})) {
        found = true;
      }
      return true;
    }),
  );
  return found;
}

/// The WCAG contrast ratio of [a] against [b].
double _contrast(Color a, Color b) {
  final (lighter, darker) = a.computeLuminance() > b.computeLuminance()
      ? (a, b)
      : (b, a);
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

void main() {
  group('StratumCircleAvatar and StratumSquaredAvatar accessibility gate', () {
    for (final (shape, avatar) in _shapes) {
      for (final (status, count, label) in [
        (null, null, 'Jane Cooper'),
        ('online', null, 'Jane Cooper, online'),
        (null, 6, 'Jane Cooper, 6 new'),
        ('online', 6, 'Jane Cooper, online, 6 new'),
      ]) {
        testWidgets('screen reader: a $shape avatar reads "$label" as one '
            'image', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              avatar(
                statusRingColor: status == null
                    ? null
                    : StratumBadgeColor.green,
                statusLabel: status,
                badgeCount: count,
              ),
            ),
          );
          expect(
            tester.getSemantics(find.bySemanticsLabel(label)),
            matchesSemantics(label: label, isImage: true),
          );
          expect(find.bySemanticsLabel('JC'), findsNothing);
          handle.dispose();
        });
      }
    }

    for (final (shape, avatar) in _shapes) {
      for (final (status, count, label) in [
        (null, null, 'Jane Cooper'),
        ('online', 6, 'Jane Cooper, online, 6 new'),
      ]) {
        testWidgets('screen reader: a pressable $shape avatar reads "$label" '
            'as one button', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              avatar(
                size: WidgetSize.large,
                statusDotColor: status == null ? null : ColorEnum.green,
                statusLabel: status,
                badgeCount: count,
                onPressed: _noop,
              ),
            ),
          );
          expect(
            tester.getSemantics(find.bySemanticsLabel(label)),
            matchesSemantics(
              label: label,
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              isFocusable: true,
              hasTapAction: true,
              hasFocusAction: true,
            ),
          );
          expect(tester.semantics.simulatedAccessibilityTraversal(), [
            isSemantics(label: label),
          ]);
          handle.dispose();
        });
      }
    }

    testWidgets('contrast and labels: a pressable avatar is a labeled tap '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(_pageHost(avatar(onPressed: _noop)));
        await expectLater(
          tester,
          meetsGuideline(labeledTapTargetGuideline),
          reason: shape,
        );
      }
      handle.dispose();
    });

    testWidgets('contrast and labels: a pressable avatar with no name is a '
        'labeled tap target', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        for (final name in <String?>[null, '  ']) {
          await tester.pumpWidget(
            _pageHost(avatar(name: name, onPressed: _noop)),
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: '$shape with name "$name"',
          );
        }
      }
      handle.dispose();
    });

    for (final (shape, avatar) in _shapes) {
      for (final (locale, word, count) in [
        (const Locale('en'), 'Avatar', '6 new'),
        (const Locale('th'), 'รูปโปรไฟล์', '6 รายการใหม่'),
      ]) {
        for (final (status, withCount, label) in [
          (null, false, word),
          ('online', true, '$word, online, $count'),
        ]) {
          for (final name in <String?>[null, '  ']) {
            testWidgets('screen reader: a pressable $shape avatar with name '
                '"$name" reads "$label" as one button in '
                '${locale.languageCode}', (tester) async {
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                _localized(
                  themedHost(
                    avatar(
                      name: name,
                      size: WidgetSize.large,
                      statusDotColor: status == null ? null : ColorEnum.green,
                      statusLabel: status,
                      badgeCount: withCount ? 6 : null,
                      onPressed: _noop,
                    ),
                  ),
                  locale,
                ),
              );
              expect(
                tester.getSemantics(find.bySemanticsLabel(label)),
                matchesSemantics(
                  label: label,
                  isButton: true,
                  hasEnabledState: true,
                  isEnabled: true,
                  isFocusable: true,
                  hasTapAction: true,
                  hasFocusAction: true,
                ),
              );
              expect(tester.takeException(), isNull);
              handle.dispose();
            });
          }
        }
      }

      testWidgets('screen reader: the name a pressable $shape avatar is '
          'given replaces the built-in label', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            avatar(name: 'Acme', statusLabel: 'online', onPressed: _noop),
          ),
        );
        expect(find.bySemanticsLabel('Acme'), findsNothing);
        expect(find.bySemanticsLabel('Acme, online'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Avatar')), findsNothing);
        handle.dispose();
      });
    }

    testWidgets('keyboard and focus: Tab reaches each pressable avatar in '
        'reading order, and its focus ring shows', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              _circle(onPressed: _noop),
              _squared(name: 'Acme', onPressed: _noop),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final idle = _ringOf<StratumCircleAvatar>(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_focusIsIn<StratumCircleAvatar>(), isTrue);
      final focused = _ringOf<StratumCircleAvatar>(tester);
      expect(focused, isNotNull);
      expect(focused, isNot(isSameColorAs(idle ?? const Color(0x00000000))));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_focusIsIn<StratumSquaredAvatar>(), isTrue);
    });

    testWidgets('pointer and drag: a press completes on a tap alone, and a '
        'press dragged off the box before release runs nothing', (
      tester,
    ) async {
      for (final (shape, avatar) in _shapes) {
        var presses = 0;
        await tester.pumpWidget(
          themedHost(
            avatar(size: WidgetSize.large, onPressed: () => presses++),
          ),
        );
        await tester.tap(_box);
        await tester.pump();
        expect(presses, 1, reason: '$shape tap');

        final box = tester.getRect(_box);
        final gesture = await tester.startGesture(box.center);
        await gesture.moveTo(box.centerRight + const Offset(40, 0));
        await gesture.up();
        await tester.pump();
        expect(presses, 1, reason: '$shape dragged off');
      }
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after a hover the box keeps its rect and the hover overlay '
          '${reduced ? 'shows whole' : 'still fades in'}', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: themedHost(
              _circle(size: WidgetSize.large, onPressed: _noop),
              theme: _light,
            ),
          ),
        );
        final rest = tester.getRect(_box);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(rest.center);
        await tester.pump();

        expect(tester.getRect(_box), rest);
        expect(_fillsWith(tester, _light.color.state.hoverLight), reduced);
      });
    }

    testWidgets("target size: the declared area, a pressable avatar's tap "
        'target is exactly its box at every size, so each platform minimum '
        'flags only the sizes below it', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        for (final MapEntry(key: size, value: side) in _sides.entries) {
          await tester.pumpWidget(
            themedHost(avatar(size: size, onPressed: _noop)),
          );
          final reason = '$shape $size';
          final node = tester.getSemantics(
            find.bySemanticsLabel('Jane Cooper'),
          );
          expect(node.rect.size, Size.square(side), reason: reason);
          // The declared exception: the box is never grown toward the
          // platform minimums, so a guideline fails exactly below its own.
          for (final (guideline, minimum) in [
            (iOSTapTargetGuideline, 44.0),
            (androidTapTargetGuideline, 48.0),
          ]) {
            expect(
              (await guideline.evaluate(tester)).passed,
              side >= minimum,
              reason: '$reason ${guideline.description}',
            );
          }
        }
      }
      handle.dispose();
    });

    testWidgets('target size: at a custom size the declared area, a pressable '
        'avatar meets the 24 px guideline and the iOS and Android checks '
        'stay declared exceptions', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(
          themedHost(avatar(customSize: 40, onPressed: _noop)),
        );
        final node = tester.getSemantics(find.bySemanticsLabel('Jane Cooper'));
        expect(node.rect.size, const Size.square(40), reason: shape);
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
          reason: shape,
        );
        for (final guideline in [
          iOSTapTargetGuideline,
          androidTapTargetGuideline,
        ]) {
          expect(
            (await guideline.evaluate(tester)).passed,
            isFalse,
            reason: '$shape ${guideline.description}',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('screen reader: a decorative disabled avatar '
        'leaves no node and no disabled state', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(
          themedHost(avatar(decorative: true, disabled: true)),
        );
        expect(
          tester.semantics.simulatedAccessibilityTraversal(),
          isEmpty,
          reason: shape,
        );
        expect(
          tester.getSemantics(_subject),
          isSemantics(hasEnabledState: false),
          reason: shape,
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: a disabled avatar with no press action keeps '
        'its name and carries the disabled state', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(themedHost(avatar(disabled: true)));
        expect(
          tester.getSemantics(find.bySemanticsLabel('Jane Cooper')),
          isSemantics(label: 'Jane Cooper', isImage: true, isButton: false),
          reason: shape,
        );
        expect(
          tester.getSemantics(_subject),
          isSemantics(hasEnabledState: true, isEnabled: false),
          reason: shape,
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: an avatar with no name, status, count, or '
        'press action reads the built-in avatar name as one image', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final name in <String?>[null, '   ']) {
        for (final (shape, avatar) in _shapes) {
          await tester.pumpWidget(themedHost(avatar(name: name)));
          expect(
            tester.getSemantics(find.bySemanticsLabel('Avatar')),
            matchesSemantics(label: 'Avatar', isImage: true),
            reason: '$shape "$name"',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('screen reader: a decorative avatar with a status and a '
        'count still adds no node, dot and count included', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(
          themedHost(
            avatar(
              decorative: true,
              statusDotColor: ColorEnum.green,
              statusRingColor: StratumBadgeColor.green,
              statusLabel: 'online',
              badgeCount: 6,
              badgeLabel: '6 unread',
            ),
          ),
        );
        expect(
          tester.semantics.simulatedAccessibilityTraversal(),
          isEmpty,
          reason: shape,
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: a decorative avatar with a ring or a dot and '
        'no status words builds with no assert and adds no node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        for (final (mark, ring, dot)
            in <(String, StratumBadgeColor?, ColorEnum?)>[
              ('ring', StratumBadgeColor.green, null),
              ('dot', null, ColorEnum.green),
            ]) {
          await tester.pumpWidget(
            themedHost(
              avatar(
                decorative: true,
                statusRingColor: ring,
                statusDotColor: dot,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$shape $mark');
          expect(
            tester.semantics.simulatedAccessibilityTraversal(),
            isEmpty,
            reason: '$shape $mark',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('screen reader: a decorative avatar beside a name adds no '
        'node', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(
          themedHost(avatar(decorative: true, name: 'Jane Cooper')),
        );
        expect(
          tester.semantics.simulatedAccessibilityTraversal(),
          isEmpty,
          reason: shape,
        );
      }
      handle.dispose();
    });

    testWidgets('a release build passes an empty name and empty initials '
        'through unchanged', (tester) async {
      final handle = tester.ensureSemantics();
      // AvatarBody skips the constructors' asserts, as a release build does.
      await tester.pumpWidget(
        themedHost(
          AvatarBody(
            shape: AvatarShape.circle,
            step: WidgetSize.large,
            side: 48,
            metrics: StratumAvatarMetrics.of(WidgetSize.large),
            style: StratumAvatarStyle.subtle,
            badgeColor: StratumBadgeColor.brand,
            name: '',
            initials: '',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Avatar'), findsNothing);
      expect(find.byType(Text), findsNothing);
      handle.dispose();
    });

    testWidgets('an empty text prop asserts in debug builds', (tester) async {
      final calls = <String, Widget Function()>{
        'StratumCircleAvatar.name': () => StratumCircleAvatar(name: ''),
        'StratumCircleAvatar.initials': () => StratumCircleAvatar(initials: ''),
        'StratumCircleAvatar.statusLabel': () =>
            StratumCircleAvatar(statusLabel: ''),
        'StratumCircleAvatar.badgeLabel': () =>
            StratumCircleAvatar(badgeLabel: ''),
        'StratumCircleAvatar.decorative name': () =>
            StratumCircleAvatar.decorative(name: ''),
        'StratumCircleAvatar.decorative initials': () =>
            StratumCircleAvatar.decorative(initials: ''),
        'StratumCircleAvatar.decorative statusLabel': () =>
            StratumCircleAvatar.decorative(statusLabel: ''),
        'StratumCircleAvatar.decorative badgeLabel': () =>
            StratumCircleAvatar.decorative(badgeLabel: ''),
        'StratumSquaredAvatar.name': () => StratumSquaredAvatar(name: ''),
        'StratumSquaredAvatar.initials': () =>
            StratumSquaredAvatar(initials: ''),
        'StratumSquaredAvatar.statusLabel': () =>
            StratumSquaredAvatar(statusLabel: ''),
        'StratumSquaredAvatar.badgeLabel': () =>
            StratumSquaredAvatar(badgeLabel: ''),
        'StratumSquaredAvatar.decorative name': () =>
            StratumSquaredAvatar.decorative(name: ''),
        'StratumSquaredAvatar.decorative initials': () =>
            StratumSquaredAvatar.decorative(initials: ''),
        'StratumSquaredAvatar.decorative statusLabel': () =>
            StratumSquaredAvatar.decorative(statusLabel: ''),
        'StratumSquaredAvatar.decorative badgeLabel': () =>
            StratumSquaredAvatar.decorative(badgeLabel: ''),
      };
      for (final MapEntry(:key, :value) in calls.entries) {
        expect(value, throwsAssertionNaming(key), reason: key);
      }
    });

    for (final (locale, phrase) in [
      (const Locale('en'), 'Jane Cooper, 6 new'),
      (const Locale('th'), 'Jane Cooper, 6 รายการใหม่'),
    ]) {
      testWidgets('screen reader: the count reads the built-in phrase in '
          '${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _localized(themedHost(_circle(badgeCount: 6)), locale),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(phrase)),
          matchesSemantics(label: phrase, isImage: true),
        );
        handle.dispose();
      });
    }

    testWidgets('screen reader: badgeLabel replaces the built-in count '
        'phrase', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _localized(
          themedHost(_circle(badgeCount: 6, badgeLabel: '6 unread messages')),
          const Locale('th'),
        ),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Jane Cooper, 6 unread messages'),
        ),
        matchesSemantics(
          label: 'Jane Cooper, 6 unread messages',
          isImage: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a count past the counter max reads in full, '
        'and a negative count reads no phrase', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (count, label) in [
        (1000, 'Jane Cooper, 1000 new'),
        (-3, 'Jane Cooper'),
      ]) {
        await tester.pumpWidget(
          themedHost(_circle(size: WidgetSize.large, badgeCount: count)),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(label: label, isImage: true),
          reason: '$count',
        );
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast the ring and the '
        'dot read their status in words and the count shows its number', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(
          _circle(
            size: WidgetSize.large,
            statusRingColor: StratumBadgeColor.green,
            statusDotColor: ColorEnum.green,
            statusLabel: 'online',
            badgeCount: 6,
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Jane Cooper, online, 6 new'),
        findsOneWidget,
      );
      expect(find.text('6'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('contrast in every theme: the subtle initials of every hue '
        'but gray, the subtle black initials, and the black and white filled '
        'initials hold text contrast against their fill in each bundled '
        'theme', (tester) async {
      for (final (mode, theme) in _bundledThemes) {
        for (final (style, color) in [
          for (final hue in StratumBadgeColor.values)
            if (hue.hue != null && hue != StratumBadgeColor.gray)
              (StratumAvatarStyle.subtle, hue),
          (StratumAvatarStyle.subtle, StratumBadgeColor.black),
          (StratumAvatarStyle.filled, StratumBadgeColor.black),
          (StratumAvatarStyle.filled, StratumBadgeColor.white),
        ]) {
          await tester.pumpWidget(
            _pageHost(
              _circle(style: style, color: color),
              theme: theme,
            ),
          );
          expect(
            _initialsContrast(tester, theme),
            greaterThanOrEqualTo(4.5),
            reason: '$mode ${style.name} ${color.name}',
          );
        }
      }
    });

    testWidgets('contrast in every theme: the subtle white initials hold text '
        'contrast on a dark surface in each bundled theme', (tester) async {
      final surface = defaultThemeSet.dark!.color.background.defaults.normal;
      for (final (mode, theme) in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(
            ColoredBox(
              color: surface,
              child: _circle(color: StratumBadgeColor.white),
            ),
            theme: theme,
          ),
        );
        expect(
          _initialsContrast(tester, theme, surface: surface),
          greaterThanOrEqualTo(4.5),
          reason: mode,
        );
      }
    });

    testWidgets('contrast in every theme: exception, customStyle.labelColor '
        'replaces the filled on-color initials and then passes in each '
        'bundled theme', (tester) async {
      for (final (mode, theme) in _bundledThemes) {
        Widget host({StratumChipStyle? customStyle}) => _pageHost(
          _circle(
            style: StratumAvatarStyle.filled,
            color: StratumBadgeColor.brand,
            customStyle: customStyle,
          ),
          theme: theme,
        );
        await tester.pumpWidget(host());
        expect(
          tester.widget<Text>(find.text('JC')).style!.color,
          isSameColorAs(theme.color.text.defaults.primaryOnColor),
          reason: mode,
        );
        // The app picks, per theme, the label color that passes on the fill.
        final fill = _boxStyle(tester).backgroundColor!;
        final passing = _contrast(_black, fill) > _contrast(_white, fill)
            ? _black
            : _white;
        await tester.pumpWidget(
          host(customStyle: StratumChipStyle(labelColor: passing)),
        );
        expect(
          tester.widget<Text>(find.text('JC')).style!.color,
          isSameColorAs(passing),
          reason: mode,
        );
        expect(
          _initialsContrast(tester, theme),
          greaterThanOrEqualTo(4.5),
          reason: mode,
        );
      }
    });

    testWidgets('contrast in every theme: exception, customStyle.labelColor '
        'replaces the gray subtle initials and then passes in each bundled '
        'theme', (tester) async {
      for (final (mode, theme) in _bundledThemes) {
        Widget host({StratumChipStyle? customStyle}) => _pageHost(
          _circle(color: StratumBadgeColor.gray, customStyle: customStyle),
          theme: theme,
        );
        await tester.pumpWidget(host());
        expect(
          tester.widget<Text>(find.text('JC')).style!.color,
          isSameColorAs(theme.color.text.defaults.secondary),
          reason: mode,
        );
        // The app picks, per theme, the label color that passes on the fill.
        final fill = Color.alphaBlend(
          _boxStyle(tester).backgroundColor!,
          theme.color.background.defaults.normal,
        );
        final passing = _contrast(_black, fill) > _contrast(_white, fill)
            ? _black
            : _white;
        await tester.pumpWidget(
          host(customStyle: StratumChipStyle(labelColor: passing)),
        );
        expect(
          tester.widget<Text>(find.text('JC')).style!.color,
          isSameColorAs(passing),
          reason: mode,
        );
        expect(
          _initialsContrast(tester, theme),
          greaterThanOrEqualTo(4.5),
          reason: mode,
        );
      }
    });

    testWidgets('custom style: a customStyle box fill, initials color, and '
        'icon color each show, and the corner radius keeps the theme '
        'default', (tester) async {
      for (final (shape, avatar) in _shapes) {
        await tester.pumpWidget(
          themedHost(
            avatar(
              size: WidgetSize.large,
              customStyle: const StratumChipStyle(
                box: WidgetStyle(backgroundColor: _accessible),
                labelColor: _black,
              ),
            ),
            theme: _light,
          ),
        );
        final style = _boxStyle(tester);
        expect(style.backgroundColor, isSameColorAs(_accessible));
        expect(
          style.borderRadius,
          BorderRadius.circular(
            // The default theme's radius.full and radius.md.
            shape == 'circle' ? 999 : 10,
          ),
          reason: shape,
        );
        expect(
          tester.widget<Text>(find.text('JC')).style!.color,
          isSameColorAs(_black),
          reason: shape,
        );

        await tester.pumpWidget(
          themedHost(
            avatar(
              name: null,
              customStyle: const StratumChipStyle(iconColor: _accessible),
            ),
            theme: _light,
          ),
        );
        expect(
          tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.person)).color,
          isSameColorAs(_accessible),
          reason: shape,
        );
        expect(
          _boxStyle(tester).backgroundColor,
          isSameColorAs(_light.color.background.subtle.brand),
          reason: shape,
        );
      }
    });
  });
}
