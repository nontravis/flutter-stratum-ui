import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/card_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ring_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_app_store.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_social_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/ink_well/stratum_ink_well_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/app_store_button/app_store_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/control/social_button/social_button.dart';
import 'package:flutter_stratum_ui/src/components/control/split_button/split_button.dart';
import 'package:flutter_stratum_ui/src/components/control/vertical_button/vertical_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/avatar_overflow_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/fake_stratum_theme.dart';
import '../fakes/media_ground_pictures.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _red = Color(0xFFFF0000);
const _green = Color(0xFF00FF00);

const _shot = Key('shot');
const _groundSide = 240.0;

/// The default theme's width of an outside ring and the gap before it.
const _width = 3.0;
const _gap = 2.0;

Widget _icon({StratumButtonStyle style = StratumButtonStyle.ghost}) =>
    StratumIconButton(
      icon: const IconData(0x41),
      semanticLabel: 'Like',
      style: style,
      onPressed: () {},
    );

/// One button of each frame, an opaque brand fill among them.
final _buttons = <String, Widget Function()>{
  'an icon button': _icon,
  'a brand filled icon button': () =>
      _icon(style: StratumButtonStyle.filledBrand),
  'a text button': () => StratumButton(label: 'Save', onPressed: () {}),
  'a split button': () => StratumSplitButton(
    label: 'Save',
    menuLabel: 'More',
    onPressed: () {},
    onMenuPressed: () {},
  ),
  'a vertical button': () => StratumVerticalButton(
    icon: const IconData(0x41),
    label: 'Save',
    onPressed: () {},
  ),
  'a brand button': () => StratumSocialButton(
    brand: StratumSocialBrand.google,
    style: StratumBrandButtonStyle.filled,
    onPressed: () {},
  ),
  'an app store button': () =>
      StratumAppStoreButton(store: StratumAppStore.appStore, onPressed: () {}),
  "an avatar group's overflow button": () => StratumAvatarOverflowButton(
    hiddenCount: 7,
    size: WidgetSize.large,
    onPressed: () {},
  ),
  'an avatar row that is one button': () => StratumAvatarGroup(
    members: const [
      StratumAvatarGroupMember(initials: 'AB'),
      StratumAvatarGroupMember(initials: 'CD'),
    ],
    size: WidgetSize.small,
    onPressed: () {},
  ),
};

/// A tappable card, which is no button.
Widget _card() =>
    StratumInkWell(onTap: () {}, child: const SizedBox(width: 60, height: 40));

/// [child] on a ground on a red picture, or on the bare one, at a whole pixel
/// so every stroke lands on whole pixels.
Widget _scene(Widget child, {bool onGround = true, StratumThemeData? theme}) {
  final picture = solidPicture(_red);
  final placed = Align(
    alignment: Alignment.topLeft,
    child: Padding(padding: const EdgeInsets.all(40), child: child),
  );
  return themedHost(
    theme: theme ?? defaultThemeSet.light,
    RepaintBoundary(
      key: _shot,
      child: SizedBox.square(
        dimension: _groundSide,
        child: onGround
            ? MediaGround(media: picture, child: placed)
            : Stack(
                children: [
                  Positioned.fill(child: picture),
                  placed,
                ],
              ),
      ),
    ),
  );
}

/// Shows [scene] and moves keyboard focus to its first ring.
Future<void> _focus(WidgetTester tester, Widget scene) async {
  await tester.pumpWidget(scene);
  await settleMediaGround(tester);
  await tester.pumpAndSettle();
  await _focusRing(tester);
}

/// Moves keyboard focus to the ring at [part].
Future<void> _focusRing(WidgetTester tester, {int part = 0}) async {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  final ring = find.byType(StratumFocusBorder).at(part);
  Focus.of(tester.element(ring)).requestFocus();
  await tester.pumpAndSettle();
}

/// Reads the drawn color of the pixel at a global position.
Future<Color Function(Offset global)> _drawn(WidgetTester tester) async {
  final origin = tester.getTopLeft(find.byKey(_shot));
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final (ByteData bytes, int width) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    final width = image.width;
    image.dispose();
    return (bytes!, width);
  }))!;
  Color colorAt(Offset global) {
    final local = global - origin;
    final offset = (local.dy.floor() * width + local.dx.floor()) * 4;
    return Color.fromARGB(
      255,
      bytes.getUint8(offset),
      bytes.getUint8(offset + 1),
      bytes.getUint8(offset + 2),
    );
  }

  return colorAt;
}

/// The colors on a line leftward from the box of the ring at [part], one a
/// pixel, the first beside the box.
Future<List<Color>> _strokes(
  WidgetTester tester, {
  int part = 0,
  required int length,
}) async {
  final box = tester.getRect(find.byType(StratumFocusBorder).at(part));
  final colorAt = await _drawn(tester);
  return [
    for (var step = 0; step < length; step++)
      colorAt(Offset(box.left - step - 0.5, box.center.dy)),
  ];
}

/// The colors all the way round the one round box with a ring, [distance]
/// outside its edge.
Future<List<Color>> _ringAt(WidgetTester tester, double distance) async {
  const samples = 72;
  final box = tester.getRect(find.byType(StratumFocusBorder));
  final colorAt = await _drawn(tester);
  return [
    for (var i = 0; i < samples; i++)
      colorAt(
        box.center +
            Offset.fromDirection(
              2 * math.pi * i / samples,
              box.width / 2 + distance,
            ),
      ),
  ];
}

/// An avatar group whose last members its "+N" button stands for.
Widget _overflowing(WidgetSize size) => StratumAvatarGroup(
  members: const [
    StratumAvatarGroupMember(initials: 'AB'),
    StratumAvatarGroupMember(initials: 'CD'),
    StratumAvatarGroupMember(initials: 'EF'),
  ],
  maxAvatars: 1,
  size: size,
  onPressed: () {},
);

/// The gap on the picture, then [first] and [second] touching, then the
/// picture again.
List<Color> _lines(
  Color first,
  Color second, {
  double width = _width,
  double gap = _gap,
}) => [
  for (var i = 0; i < gap; i++) _red,
  for (var i = 0; i < width; i++) first,
  for (var i = 0; i < width; i++) second,
  _red,
];

Future<void> _expectLines(
  WidgetTester tester,
  List<Color> lines, {
  int part = 0,
}) async {
  expect(await _strokes(tester, part: part, length: lines.length), [
    for (final line in lines) _near(line),
  ]);
}

/// [color] as a round box draws it, whose edge blends a little.
Matcher _near(Color color) => isA<Color>()
    .having((c) => c.r, 'red', closeTo(color.r, 0.05))
    .having((c) => c.g, 'green', closeTo(color.g, 0.05))
    .having((c) => c.b, 'blue', closeTo(color.b, 0.05));

/// The app-wide ring styles of [parts] around [child].
Widget _appWide(Map<Type, Object> parts, Widget child) =>
    StratumComponentDefaults(styles: const {}, parts: parts, child: child);

const _appStyle = StratumFocusBorderStyle(
  color: WidgetStatePropertyAll(_green),
  width: WidgetStatePropertyAll(4.0),
  gap: WidgetStatePropertyAll(1.0),
  secondRing: WidgetStatePropertyAll((color: _green, width: 1.0)),
);

/// The package default with a green outside ring, 4 wide after a gap of 1.
StratumThemeData _greenRingTheme() => StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: const StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: defaultThemeSource,
    ),
    layers: const [
      StratumThemeSource(
        id: 'app',
        folder: 'themes/app',
        yaml:
            r'$schema: stratum-theme/v2.11.0'
            '\n'
            'focus:\n  light:\n    outside:\n      color: "#00FF00"\n'
            '      width: 4\n      gap: 1',
      ),
    ],
  ),
).light;

void main() {
  for (final MapEntry(key: name, value: button) in _buttons.entries) {
    testWidgets('keyboard and focus: a button on a picture shows a white and a '
        'black line: $name', (tester) async {
      await _focus(tester, _scene(button()));

      await _expectLines(tester, _lines(_white, _black));
    });
  }

  for (final size in [WidgetSize.medium, WidgetSize.large]) {
    testWidgets('keyboard and focus: the overflow button of a ${size.name} '
        'avatar group on a picture shows both lines whole', (tester) async {
      await _focus(tester, _scene(_overflowing(size)));

      expect(
        await _ringAt(tester, _gap + _width / 2),
        everyElement(_near(_white)),
      );
      expect(
        await _ringAt(tester, _gap + _width * 1.5),
        everyElement(_near(_black)),
      );
    });

    testWidgets('keyboard and focus: the overflow button of a ${size.name} '
        "avatar group off a picture shows the theme's ring", (tester) async {
      await _focus(tester, _scene(_overflowing(size), onGround: false));

      final ring = defaultThemeSet.light.focus.outsideColor;
      expect(
        await _ringAt(tester, _gap + _width / 2),
        everyElement(_near(ring)),
      );
      expect(
        await _ringAt(tester, _gap + _width * 1.5),
        everyElement(isNot(_near(_black))),
      );
    });
  }

  group("a lower focus style changes neither line's color", () {
    testWidgets('the theme', (tester) async {
      await _focus(tester, _scene(_icon(), theme: _greenRingTheme()));

      await _expectLines(tester, _lines(_white, _black, width: 4, gap: 1));
    });

    for (final MapEntry(key: level, value: parts)
        in <String, Map<Type, Object>>{
          'every ring': {StratumFocusBorder: _appStyle},
          'every tap surface': {
            StratumInkWell: const StratumInkWellStyle(focus: _appStyle),
          },
        }.entries) {
      testWidgets('the app-wide style of $level', (tester) async {
        await _focus(tester, _scene(_appWide(parts, _icon())));

        await _expectLines(tester, _lines(_white, _black, width: 4, gap: 1));
      });
    }
  });

  testWidgets("a button's own focus color wins", (tester) async {
    await _focus(
      tester,
      _scene(
        MediaRingScope(
          child: StratumInkWell(
            onTap: () {},
            customStyle: const StratumInkWellStyle(
              focus: StratumFocusBorderStyle(
                color: WidgetStatePropertyAll(_green),
              ),
            ),
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      ),
    );

    await _expectLines(tester, _lines(_green, _black));
  });

  test('one of the two lines holds 3:1 against any picture', () {
    final white = mediaRingStyle.color!.resolve(const {})!;
    final black = mediaRingStyle.secondRing!.resolve(const {})!.color;
    final pictures = [
      for (var gray = 0; gray < 256; gray++)
        Color.fromARGB(255, gray, gray, gray),
      _red,
      _green,
      const Color(0xFF0000FF),
      const Color(0xFFFFFF00),
      const Color(0xFF00FFFF),
      const Color(0xFFFF00FF),
    ];

    for (final picture in pictures) {
      expect(
        contrastRatio(white, picture) >= 3 ||
            contrastRatio(black, picture) >= 3,
        isTrue,
        reason: '$picture',
      );
    }
  });

  group('keeps its ring:', () {
    /// The default theme's one blue ring, and no line after it.
    Future<void> expectThemeRing(WidgetTester tester, {int part = 0}) async {
      final blue = defaultThemeSet.light.focus.outsideColor;
      final strokes = await _strokes(tester, part: part, length: 8);
      expect(strokes.sublist(2, 5), [blue, blue, blue]);
      expect(strokes.sublist(5), isNot(contains(_black)));
    }

    testWidgets('a tappable card on a picture', (tester) async {
      await _focus(tester, _scene(_card()));

      await expectThemeRing(tester);
    });

    testWidgets('a button off a picture', (tester) async {
      await _focus(tester, _scene(_icon(), onGround: false));

      await expectThemeRing(tester);
    });

    testWidgets('a button in a menu opened from the picture', (tester) async {
      await tester.pumpWidget(
        themedHost(
          theme: defaultThemeSet.light,
          RepaintBoundary(
            key: _shot,
            // The menu opens here, inside the shot.
            child: Overlay.wrap(
              child: MediaGround(
                media: solidPicture(_red),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: StratumPopupMenu(
                    triggerLabel: 'More',
                    useRootNavigator: false,
                    items: [
                      StratumMenuItem.slot(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: _icon(),
                        ),
                      ),
                    ],
                    child: const SizedBox.square(dimension: 40),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await settleMediaGround(tester);
      await tester.tapAt(tester.getCenter(find.bySemanticsLabel('More')));
      await tester.pumpAndSettle();
      final part = find
          .byType(StratumFocusBorder)
          .evaluate()
          .toList()
          .indexOf(
            find
                .ancestor(
                  of: find.byType(Icon),
                  matching: find.byType(StratumFocusBorder),
                )
                .evaluate()
                .first,
          );
      await _focusRing(tester, part: part);

      await expectThemeRing(tester, part: part);
    });

    testWidgets('a button on a card in a ground', (tester) async {
      await _focus(
        tester,
        _scene(
          CardLayout(
            body: Padding(padding: const EdgeInsets.all(16), child: _icon()),
          ),
        ),
      );

      await expectThemeRing(tester);
    });
  });
}
