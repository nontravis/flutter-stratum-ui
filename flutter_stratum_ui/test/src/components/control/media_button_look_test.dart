import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/card_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_app_store.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_brand_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/brand_button/stratum_social_brand.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_button/stratum_split_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/vertical_button/stratum_vertical_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/app_store_button/app_store_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/social_button/social_button.dart';
import 'package:flutter_stratum_ui/src/components/control/split_button/split_button.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/vertical_button/vertical_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';
import '../common/fakes/media_ground_pictures.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _red = Color(0xFFFF0000);

/// Dark enough for the strong look, light enough to show how strong it is.
const _darkGray = Color(0xFF3C3C3C);

/// The lightest gray the faint look is checked over.
const _midGray = Color(0xFF808080);

const _shot = Key('shot');
const _groundSide = 240.0;

/// The default theme's corner radius of a medium icon button.
const _cornerRadius = 10.0;
const _fast = Duration(milliseconds: 100);
const _frame = Duration(milliseconds: 16);

StratumThemeData get _light => defaultThemeSet.light;

/// A glyph that draws nothing, so every pixel of a button is what lies behind
/// its glyph.
const _blank = IconData(0x20);

const _glyph = IconData(0x41);

/// The text of a field that shows its clear button.
final _filled = TextEditingController(text: 'A');

/// [child] in the middle of a ground on [picture], or on the bare picture.
Widget _scene(
  Widget child, {
  required Widget picture,
  StratumThemeData? theme,
  bool onGround = true,
  bool reducedMotion = false,
  ThemeMode? mode,
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
}) {
  final stage = RepaintBoundary(
    key: _shot,
    child: SizedBox.square(
      dimension: _groundSide,
      child: onGround
          ? MediaGround(
              media: picture,
              child: Center(child: child),
            )
          : Stack(
              children: [
                Positioned.fill(child: picture),
                Center(child: child),
              ],
            ),
    ),
  );
  if (mode != null) {
    return StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: mode,
      highContrast: highContrast,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: stage),
      ),
    );
  }
  return themedHost(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQueryData(disableAnimations: reducedMotion),
        child: stage,
      ),
    ),
    theme: theme ?? _light,
  );
}

Future<void> _settle(WidgetTester tester) async {
  await settleMediaGround(tester);
  await tester.pumpAndSettle();
}

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  required Widget picture,
  StratumThemeData? theme,
  bool onGround = true,
  ThemeMode? mode,
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
}) async {
  await tester.pumpWidget(
    _scene(
      child,
      picture: picture,
      theme: theme,
      onGround: onGround,
      mode: mode,
      highContrast: highContrast,
    ),
  );
  await _settle(tester);
}

/// The pixels of the scene as drawn.
class _Shot {
  const new(this.bytes, this.width, this.origin);

  final ByteData bytes;
  final int width;
  final Offset origin;

  Color at(Offset global) {
    final local = global - origin;
    final offset = (local.dy.floor() * width + local.dx.floor()) * 4;
    return Color.fromARGB(
      255,
      bytes.getUint8(offset),
      bytes.getUint8(offset + 1),
      bytes.getUint8(offset + 2),
    );
  }

  /// Each pixel of [box] that lies inside its corners of [radius].
  Iterable<Color> inside(Rect box, double radius) sync* {
    final corners = RRect.fromRectAndRadius(
      box,
      Radius.circular(radius),
    ).deflate(1.5);
    for (var y = box.top + 0.5; y < box.bottom; y++) {
      for (var x = box.left + 0.5; x < box.right; x++) {
        if (corners.contains(Offset(x, y))) yield at(Offset(x, y));
      }
    }
  }
}

Future<_Shot> _capture(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final (bytes, width) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    final width = image.width;
    image.dispose();
    return (bytes!, width);
  }))!;
  return _Shot(bytes, width, tester.getTopLeft(find.byKey(_shot)));
}

/// The box [button] paints its fill in, the first one by default.
Rect _box(WidgetTester tester, Finder button, {int part = 0}) => tester.getRect(
  find.descendant(of: button, matching: find.byType(DecoratedBox)).at(part),
);

/// The gray level of a pixel in the fill, clear of the border and the glyph.
Future<int> _fill(WidgetTester tester, Finder button) async {
  final box = _box(tester, button);
  final shot = await _capture(tester);
  return (shot.at(Offset(box.left + 4, box.center.dy)).r * 255).round();
}

Future<bool> _draws(WidgetTester tester, Finder button, Color color) async {
  final box = _box(tester, button);
  return (await _capture(tester)).inside(box, 0).contains(color);
}

/// The best contrast a drawn pixel of [text] has against the fill of [within]
/// beside it.
Future<double> _textContrast(
  WidgetTester tester,
  Finder within,
  String text,
) async {
  final glyphs = tester.getRect(
    find.descendant(of: within, matching: find.text(text)),
  );
  final shot = await _capture(tester);
  final fill = shot
      .at(Offset(glyphs.left - 2, glyphs.center.dy))
      .computeLuminance();
  return shot
      .inside(glyphs, 0)
      .map((pixel) => _ratio(pixel.computeLuminance(), fill))
      .reduce((a, b) => a > b ? a : b);
}

double _ratio(double a, double b) =>
    a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);

Color _glyphColor(WidgetTester tester) =>
    tester.widget<Icon>(find.byType(Icon)).color!;

Color _textColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

/// A mouse resting on [button], removed when the test ends.
Future<void> _hover(WidgetTester tester, Finder button) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(button));
  await tester.pumpAndSettle();
}

Future<void> _hold(WidgetTester tester, Finder button) async {
  final finger = await tester.startGesture(tester.getCenter(button));
  addTearDown(finger.up);
  await tester.pump(kPressTimeout);
  await tester.pumpAndSettle();
}

/// The bytes of the scene, to hold a ground against no ground.
Future<Uint8List> _pixels(WidgetTester tester) async =>
    (await _capture(tester)).bytes.buffer.asUint8List();

/// [child] draws the same pixels on a ground as on the bare picture.
Future<void> _expectKeepsItsLook(
  WidgetTester tester,
  Widget child, {
  StratumThemeData? theme,
  Color color = _darkGray,
}) async {
  final picture = solidPicture(color);
  await _show(tester, child, picture: picture, theme: theme, onGround: false);
  final off = await _pixels(tester);
  await tester.pumpWidget(const SizedBox());
  await _show(tester, child, picture: picture, theme: theme);

  expect(await _pixels(tester), off);
}

Widget _icon({
  IconData icon = _glyph,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  StratumIconButtonCustomStyle? customStyle,
  bool disabled = false,
  bool loading = false,
}) => StratumIconButton(
  icon: icon,
  semanticLabel: 'Like',
  style: style,
  disabled: disabled,
  loading: loading,
  customStyle: customStyle,
  onPressed: () {},
);

Widget _split({bool loading = false}) => StratumSplitButton(
  label: 'Save',
  menuLabel: 'More',
  style: StratumButtonStyle.ghost,
  loading: loading,
  onPressed: () {},
  onMenuPressed: () {},
);

Widget _social({bool loading = false}) => StratumSocialButton(
  brand: StratumSocialBrand.google,
  style: StratumBrandButtonStyle.shaded,
  loading: loading,
  onPressed: () {},
);

Widget _text(StratumButtonStyle style, {bool loading = false}) => StratumButton(
  label: 'Save',
  style: style,
  loading: loading,
  onPressed: () {},
);

Widget _vertical({bool loading = false}) => StratumVerticalButton(
  icon: _glyph,
  label: 'Save',
  style: StratumButtonStyle.ghost,
  loading: loading,
  onPressed: () {},
);

/// The buttons with no opaque fill, one through each frame.
final _faintButtons = <String, (Widget Function(), Type)>{
  'a ghost icon button': (_icon, StratumIconButton),
  'a modal close button': (
    () => StratumModalCloseButton(
      semanticLabel: 'Close',
      showEscHint: false,
      onPressed: () {},
    ),
    StratumModalCloseButton,
  ),
  'a shaded button': (() => _text(StratumButtonStyle.shaded), StratumButton),
  'a ghost split button': (_split, StratumSplitButton),
  'a ghost vertical button': (_vertical, StratumVerticalButton),
  'a shaded social button': (_social, StratumSocialButton),
};

/// The four bundled themes, as an app picks them.
const List<(String, ThemeMode, StratumHighContrastMode)> _appThemes = [
  ('light', ThemeMode.light, StratumHighContrastMode.off),
  ('dark', ThemeMode.dark, StratumHighContrastMode.off),
  ('high contrast light', ThemeMode.light, StratumHighContrastMode.on),
  ('high contrast dark', ThemeMode.dark, StratumHighContrastMode.on),
];

/// The buttons that draw a label or a caret on the ground's fill.
final _labelledButtons = <String, (Widget Function(), Type)>{
  'a text button': (() => _text(StratumButtonStyle.ghost), StratumButton),
  'a split button': (_split, StratumSplitButton),
  'a vertical button': (_vertical, StratumVerticalButton),
  'a social button': (_social, StratumSocialButton),
};

/// The lowest contrast of [color] against the fill along the top and bottom of
/// [box], lines no content reaches.
double _worstOnFill(_Shot shot, Rect box, Color color) {
  final luminance = color.computeLuminance();
  var worst = double.infinity;
  for (final y in [box.top + 2.5, box.bottom - 2.5]) {
    for (var x = box.left + _cornerRadius; x < box.right - _cornerRadius; x++) {
      final ratio = _ratio(luminance, shot.at(Offset(x, y)).computeLuminance());
      if (ratio < worst) worst = ratio;
    }
  }
  return worst;
}

/// The colors of the text, icons, and caret that [button] draws.
Set<Color> _contentColors(WidgetTester tester, Finder button) => {
  for (final paragraph in tester.renderObjectList<RenderParagraph>(
    find.descendant(of: button, matching: find.byType(RichText)),
  ))
    paragraph.text.style!.color!,
  for (final caret in tester.widgetList<StratumCaret>(
    find.descendant(of: button, matching: find.byType(StratumCaret)),
  ))
    caret.customColor!,
};

Widget _badged() => StratumButton(
  label: 'Save',
  badgeText: 'New',
  style: StratumButtonStyle.outline,
  customStyle: const StratumButtonCustomStyle(background: Color(0x00000000)),
  onPressed: () {},
);

/// The package default with the light plate fill at 0.7.
StratumThemeData _darkerPlate() => StratumThemeSet.fromConfig(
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
            'opacity:\n  light:\n    media-plate: 0.7',
      ),
    ],
  ),
).light;

/// The light theme with [colors] over its color set.
StratumThemeData _recolored(Map<String, Color> colors) => _light.copyWith(
  color: StratumColorTokens.fromMap({
    ...defaultThemeConfig.color.light,
    ...colors,
  }),
);

void main() {
  for (final MapEntry(key: name, value: (button, type))
      in _faintButtons.entries) {
    testWidgets('$name off a ground rebuilds nothing when tickers go off and '
        'come back', (tester) async {
      final ticks = ValueNotifier(true);
      addTearDown(ticks.dispose);
      await tester.pumpWidget(
        ValueListenableBuilder(
          valueListenable: ticks,
          child: _scene(
            button(),
            picture: solidPicture(_white),
            onGround: false,
          ),
          builder: (_, ticks, child) =>
              TickerMode(enabled: ticks, child: child!),
        ),
      );
      await tester.pumpAndSettle();
      final inside = {
        ...find
            .descendant(
              of: find.byType(type),
              matching: find.bySubtype<Widget>(skipOffstage: false),
              matchRoot: true,
              skipOffstage: false,
            )
            .evaluate(),
      };
      expect(inside, isNotEmpty);
      final rebuilt = <Type>[];
      debugOnRebuildDirtyWidget = (element, _) {
        if (inside.contains(element)) rebuilt.add(element.widget.runtimeType);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);

      for (final isOn in [false, true]) {
        ticks.value = isOn;
        await tester.pumpAndSettle(_frame);
      }
      debugOnRebuildDirtyWidget = null;

      expect(rebuilt, isEmpty);
    });

    testWidgets('a button with no opaque fill takes the look: $name on white', (
      tester,
    ) async {
      final finder = find.byType(type);
      await _show(tester, button(), picture: solidPicture(_white));

      expect(await _fill(tester, finder), 245);
      expect(await _draws(tester, finder, _black), isTrue);
      await _hover(tester, finder);
      expect(await _fill(tester, finder), closeTo(240, 1));
      await _hold(tester, finder);
      expect(await _fill(tester, finder), closeTo(235, 1));
    });

    testWidgets('a button with no opaque fill takes the look: $name on black', (
      tester,
    ) async {
      final finder = find.byType(type);
      await _show(tester, button(), picture: solidPicture(_black));

      expect(await _draws(tester, finder, _white), isTrue);
    });

    testWidgets('a button with no opaque fill takes the look: $name darkens a '
        'dark picture', (tester) async {
      final finder = find.byType(type);
      await _show(tester, button(), picture: solidPicture(_darkGray));

      expect(await _fill(tester, finder), closeTo(24, 1));
      await _hover(tester, finder);
      expect(await _fill(tester, finder), closeTo(18, 1));
      await _hold(tester, finder);
      expect(await _fill(tester, finder), closeTo(12, 1));
    });
  }

  testWidgets('a button with no opaque fill takes the look: an opaque shaded '
      'fill too', (tester) async {
    await _show(
      tester,
      _icon(style: StratumButtonStyle.shaded),
      picture: solidPicture(_white),
      theme: _recolored({'button.shaded.normal': _red}),
    );

    expect(await _fill(tester, find.byType(StratumIconButton)), 245);
  });

  testWidgets('a button with an opaque fill keeps its look: brand filled', (
    tester,
  ) async {
    await _expectKeepsItsLook(
      tester,
      _icon(style: StratumButtonStyle.filledBrand),
    );
  });

  testWidgets('a button with an opaque fill keeps its look: light outline', (
    tester,
  ) async {
    await _expectKeepsItsLook(tester, _text(StratumButtonStyle.outline));
  });

  testWidgets('a button with an opaque fill keeps its look: the overflow '
      'button of an avatar group', (tester) async {
    await _expectKeepsItsLook(
      tester,
      StratumAvatarGroup(
        members: const [
          StratumAvatarGroupMember(initials: 'AB'),
          StratumAvatarGroupMember(initials: 'CD'),
        ],
        total: 9,
        maxAvatars: 1,
        onPressed: () {},
      ),
    );
  });

  for (final style in StratumAppStoreBadgeStyle.values) {
    testWidgets('a button with an opaque fill keeps its look: an app store '
        'button, ${style.name}', (tester) async {
      await _expectKeepsItsLook(
        tester,
        StratumAppStoreButton(
          store: StratumAppStore.appStore,
          style: style,
          onPressed: () {},
        ),
      );
    });
  }

  testWidgets('a button with an opaque fill keeps its look: an avatar row '
      'that is one button', (tester) async {
    await _expectKeepsItsLook(
      tester,
      StratumAvatarGroup(
        members: const [
          StratumAvatarGroupMember(initials: 'AB'),
          StratumAvatarGroupMember(initials: 'CD'),
        ],
        onPressed: () {},
      ),
    );
  });

  for (final variant in ['filled', 'outline']) {
    testWidgets("a badge's close button keeps its look: $variant", (
      tester,
    ) async {
      await _expectKeepsItsLook(
        tester,
        StratumBadge(
          label: 'New',
          variant: variant == 'filled'
              ? StratumBadgeVariant.filled
              : StratumBadgeVariant.outline,
          removeLabel: 'Remove',
          onRemove: () {},
        ),
      );
    });
  }

  testWidgets('a ghost button on a card in a ground keeps its look', (
    tester,
  ) async {
    await _show(
      tester,
      CardLayout(body: _icon()),
      picture: solidPicture(_darkGray),
    );

    expect(_glyphColor(tester), _light.color.icon.defaults.primary);
  });

  group("a color of the button's own style wins", () {
    testWidgets('a translucent background alone', (tester) async {
      await _show(
        tester,
        _icon(
          customStyle: const StratumIconButtonCustomStyle(
            background: Color(0x80FF0000),
          ),
        ),
        picture: solidPicture(_black),
      );

      expect(await _fill(tester, find.byType(StratumIconButton)), 128);
      expect(_glyphColor(tester), _white);
    });

    testWidgets('the foreground alone', (tester) async {
      await _show(
        tester,
        _icon(
          customStyle: const StratumIconButtonCustomStyle(foreground: _red),
        ),
        picture: solidPicture(_darkGray),
      );

      expect(_glyphColor(tester), _red);
      expect(
        await _fill(tester, find.byType(StratumIconButton)),
        closeTo(24, 1),
      );
    });

    testWidgets('both on a text button', (tester) async {
      await _show(
        tester,
        StratumButton(
          label: 'Save',
          style: StratumButtonStyle.ghost,
          customStyle: const StratumButtonCustomStyle(
            background: _white,
            foreground: _red,
          ),
          onPressed: () {},
        ),
        picture: solidPicture(_black),
      );

      expect(_textColor(tester, 'Save'), _red);
      expect(await _fill(tester, find.byType(StratumButton)), 255);
    });
  });

  for (final MapEntry(key: name, value: button)
      in <String, Widget Function({required bool loading})>{
        'an icon button': ({required loading}) => _icon(
          loading: loading,
          customStyle: const StratumIconButtonCustomStyle(background: _white),
        ),
        'a text button': ({required loading}) => StratumButton(
          label: 'Save',
          badgeText: 'New',
          style: StratumButtonStyle.shaded,
          loading: loading,
          customStyle: const StratumButtonCustomStyle(background: _white),
          onPressed: () {},
        ),
        'a split button': ({required loading}) => StratumSplitButton(
          label: 'Save',
          menuLabel: 'More',
          badgeText: 'New',
          style: StratumButtonStyle.ghost,
          loading: loading,
          customStyle: const StratumSplitButtonCustomStyle(background: _white),
          onPressed: () {},
          onMenuPressed: () {},
        ),
        'a vertical button': ({required loading}) => StratumVerticalButton(
          icon: _glyph,
          label: 'Save',
          style: StratumButtonStyle.ghost,
          loading: loading,
          customStyle: const StratumVerticalButtonCustomStyle(
            background: _white,
          ),
          onPressed: () {},
        ),
        'a social button': ({required loading}) => StratumSocialButton(
          brand: StratumSocialBrand.google,
          style: StratumBrandButtonStyle.shaded,
          loading: loading,
          customStyle: const StratumBrandButtonCustomStyle(background: _white),
          onPressed: () {},
        ),
      }.entries) {
    testWidgets('a button whose own background is opaque keeps its look: '
        '$name', (tester) async {
      await _expectKeepsItsLook(tester, button(loading: false), color: _black);
    });

    testWidgets('a button whose own background is opaque keeps its busy mark: '
        '$name', (tester) async {
      Future<Color?> arc({required bool onGround}) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _scene(
            button(loading: true),
            picture: solidPicture(_black),
            onGround: onGround,
          ),
        );
        await settleMediaGround(tester);
        return tester
            .widget<StratumSpinnerIndeterminate>(
              find.byType(StratumSpinnerIndeterminate),
            )
            .customStyle
            ?.foregroundColor;
      }

      expect(await arc(onGround: true), await arc(onGround: false));
    });
  }

  for (final MapEntry(key: name, value: field)
      in <String, Widget Function(StratumFieldStyle style)>{
        'a dropdown': (style) => StratumDropdown<String>(
          options: const [StratumDropdownOption(value: 'a', label: 'A')],
          value: 'a',
          semanticLabel: 'Pick',
          isClearable: true,
          style: style,
          onChanged: (_) {},
        ),
        'a combobox': (style) => StratumCombobox<String>(
          optionsBuilder: (_) => const ['A'],
          value: 'A',
          label: 'Pick',
          style: style,
          onCleared: () {},
        ),
        'a text input': (style) => StratumTextInput(
          controller: _filled,
          isClearable: true,
          rightItem: StratumTextInputRightItem.icon(
            icon: _glyph,
            semanticLabel: 'Scan',
            onPressed: () {},
          ),
          style: style,
        ),
      }.entries) {
    for (final style in StratumFieldStyle.values) {
      for (final (picture, color) in [('white', _white), ('black', _black)]) {
        testWidgets('the buttons in $name keep their look: ${style.name} on a '
            '$picture picture', (tester) async {
          await _expectKeepsItsLook(
            tester,
            SizedBox(width: 200, child: field(style)),
            color: color,
          );

          expect(find.byType(ClearButton), findsOneWidget);
        });
      }
    }
  }

  testWidgets('the look wins over an app-wide default color: theme colors', (
    tester,
  ) async {
    await _show(
      tester,
      _text(StratumButtonStyle.ghost),
      picture: solidPicture(_black),
      theme: _recolored({
        'icon.default.primary': _red,
        'text.default.primary': _red,
      }),
    );

    expect(_textColor(tester, 'Save'), _white);
  });

  testWidgets(
    'the look wins over an app-wide default color: a bar of buttons',
    (tester) async {
      await _show(
        tester,
        ButtonBarScope(
          tapTargetSize: TapTargetSize.platform,
          iconForeground: _red,
          child: _icon(),
        ),
        picture: solidPicture(_black),
      );

      expect(_glyphColor(tester), _white);
    },
  );

  for (final (name, button) in <(String, Widget Function())>[
    ('a ghost button', _icon),
    ('a ghost text button', () => _text(StratumButtonStyle.ghost)),
    ('a ghost split button', _split),
    ('a ghost vertical button', _vertical),
    (
      'a modal close button',
      () => StratumModalCloseButton(
        semanticLabel: 'Close',
        showEscHint: false,
        onPressed: () {},
      ),
    ),
    ('a shaded button', () => _text(StratumButtonStyle.shaded)),
  ]) {
    testWidgets('$name blurs on a ground as it does off one', (tester) async {
      Future<(int, int)> blurs({required bool onGround}) async {
        final target = button();
        await _show(
          tester,
          target,
          picture: solidPicture(_darkGray),
          onGround: onGround,
        );
        final filters = find.byType(BackdropFilter);
        final rest = filters.evaluate().length;
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(find.byType(target.runtimeType)));
        await tester.pumpAndSettle();
        final hovered = filters.evaluate().length;
        await mouse.removePointer();
        await tester.pumpWidget(const SizedBox());
        return (rest, hovered);
      }

      final off = await blurs(onGround: false);

      expect(await blurs(onGround: true), off);
    });
  }

  testWidgets('a split button takes one look across a split picture', (
    tester,
  ) async {
    await _show(
      tester,
      _split(),
      picture: RotatedBox(
        quarterTurns: 1,
        child: splitPicture(top: _white, bottom: _darkGray),
      ),
    );

    final main = _box(tester, find.byType(StratumSplitButton));
    final menu = tester.getRect(
      find
          .ancestor(
            of: find.byType(StratumCaret),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final shot = await _capture(tester);
    // The dark half lies at the start: both parts fill black at 60 percent.
    expect(
      (shot.at(Offset(main.left + 4, main.center.dy)).r * 255).round(),
      24,
    );
    expect(
      (shot.at(Offset(menu.right - 4, menu.center.dy)).r * 255).round(),
      102,
    );
    expect(_textColor(tester, 'Save'), _white);
  });

  testWidgets('a checkbox, a toggle, and a dropdown keep their look', (
    tester,
  ) async {
    for (final control in [
      StratumCheckbox(value: true, semanticLabel: 'Agree', onChanged: (_) {}),
      StratumToggle(value: false, semanticLabel: 'Wifi', onChanged: (_) {}),
      const StratumTextDropdown<String>(
        options: [StratumDropdownOption(value: 'a', label: 'A')],
        semanticLabel: 'Pick',
      ),
    ]) {
      await _expectKeepsItsLook(tester, control);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a disabled button keeps the look at the disabled opacity', (
    tester,
  ) async {
    await _show(
      tester,
      _icon(disabled: true),
      picture: solidPicture(_darkGray),
    );

    final opacity = _light.opacity.disabled;
    expect(
      await _fill(tester, find.byType(StratumIconButton)),
      closeTo(60 - 36 * opacity, 2),
    );
    expect(_glyphColor(tester), _white);
  });

  testWidgets("a busy button shows the look's color", (tester) async {
    for (final button in [
      _icon(loading: true),
      _text(StratumButtonStyle.ghost, loading: true),
      _split(loading: true),
      _vertical(loading: true),
      _social(loading: true),
    ]) {
      await tester.pumpWidget(_scene(button, picture: solidPicture(_black)));
      // The spinner never rests, and the first reading waits for no rest.
      await settleMediaGround(tester);
      await tester.pump(_fast);

      expect(
        tester
            .widget<StratumSpinnerIndeterminate>(
              find.byType(StratumSpinnerIndeterminate),
            )
            .customStyle
            ?.foregroundColor,
        _white,
        reason: '${button.runtimeType}',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets("theme look: a theme's darker plate shows in light mode", (
    tester,
  ) async {
    await _show(
      tester,
      _icon(),
      picture: solidPicture(_darkGray),
      theme: _darkerPlate(),
    );

    expect(await _fill(tester, find.byType(StratumIconButton)), closeTo(18, 1));
  });

  for (final reducedMotion in [false, true]) {
    testWidgets(
      reducedMotion
          ? 'reduced motion: a change of look jumps'
          : 'a change of look fades fill and glyph together',
      (tester) async {
        final theme = motionTheme(theme: _light, fast: _fast);
        Widget scene(Color color) => _scene(
          _icon(),
          picture: solidPicture(color),
          theme: theme,
          reducedMotion: reducedMotion,
        );
        final button = find.byType(StratumIconButton);
        await tester.pumpWidget(scene(_darkGray));
        await _settle(tester);
        await outlastLastReading(tester);
        await tester.pumpWidget(scene(_white));
        await tester.pump();
        await settleMediaGround(tester);

        if (!reducedMotion) {
          await tester.pump(_fast ~/ 2);
          expect(await _fill(tester, button), inExclusiveRange(110, 235));
          expect(_glyphColor(tester).r, inExclusiveRange(0.2, 0.8));
          await tester.pump(_fast ~/ 2);
        }

        expect(await _fill(tester, button), 245);
        expect(_glyphColor(tester), _black);
      },
    );
  }

  testWidgets('a theme whose shaded colors are those of the outline style '
      'keeps an outline button its look', (tester) async {
    await _expectKeepsItsLook(
      tester,
      _text(StratumButtonStyle.outline),
      theme: _recolored({
        'button.shaded.normal': _light.color.background.control.input,
        'border.control.shaded': _light.color.border.defaults.normal,
      }),
    );
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final (name, ground) in [('white', _white), ('black', _black)]) {
      testWidgets(
        'a badge and a shortcut inside a button stay readable: $name picture, '
        '${mode.name} theme',
        (tester) async {
          final save = StratumKeyboardShortcut(
            id: 'save',
            keys: const [StratumKey.character('K')],
            onInvoked: () {},
          );
          for (final button in [
            StratumButton(
              label: 'Save',
              badgeText: 'New',
              style: StratumButtonStyle.ghost,
              shortcut: save,
              onPressed: () {},
            ),
            StratumSplitButton(
              label: 'Save',
              menuLabel: 'More',
              badgeText: 'New',
              style: StratumButtonStyle.ghost,
              onPressed: () {},
              onMenuPressed: () {},
            ),
          ]) {
            await _show(
              tester,
              ShortcutSetup(
                hintVisibility: StratumShortcutHintVisibility.always,
                overrides: const {},
                child: StratumShortcutScope(shortcuts: [save], child: button),
              ),
              picture: solidPicture(ground),
              mode: mode,
            );

            expect(
              await _textContrast(tester, find.byType(StratumBadge), 'New'),
              greaterThanOrEqualTo(4.5),
              reason: 'badge of ${button.runtimeType}',
            );
            // Black content keeps the cap as the light theme draws it, whose
            // gray glyph is under 4.5:1 on a white page too.
            if (button is StratumButton && ground == _white) {
              expect(
                _textColor(tester, 'K'),
                _light.color.text.defaults.secondary,
              );
            } else if (button is StratumButton) {
              expect(
                await _textContrast(
                  tester,
                  find.byType(StratumShortcutGroup),
                  'K',
                ),
                greaterThanOrEqualTo(4.5),
                reason: 'shortcut',
              );
            }
            await tester.pumpWidget(const SizedBox());
          }
        },
        // Shortcut caps show on a desktop platform.
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }

  testWidgets('a badge inside a button stays readable on the strong look over '
      'white', (tester) async {
    // A ground not read in time is strong, the worst case for white content.
    await tester.pumpWidget(
      _scene(
        StratumButton(
          label: 'Save',
          badgeText: 'New',
          style: StratumButtonStyle.ghost,
          onPressed: () {},
        ),
        picture: solidPicture(_white),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(_fast);

    expect(
      await _textContrast(tester, find.byType(StratumBadge), 'New'),
      greaterThanOrEqualTo(4.5),
    );
    await settleMediaGround(tester);
  });

  testWidgets(
    "a mid-tone foreground of the button's own style leaves the badge "
    'and the caps readable on the strong look',
    (tester) async {
      final save = StratumKeyboardShortcut(
        id: 'save',
        keys: const [StratumKey.character('K')],
        onInvoked: () {},
      );
      for (final button in [
        StratumButton(
          label: 'Save',
          badgeText: 'New',
          style: StratumButtonStyle.ghost,
          customStyle: const StratumButtonCustomStyle(foreground: _red),
          shortcut: save,
          onPressed: () {},
        ),
        StratumSplitButton(
          label: 'Save',
          menuLabel: 'More',
          badgeText: 'New',
          style: StratumButtonStyle.ghost,
          customStyle: const StratumSplitButtonCustomStyle(foreground: _red),
          onPressed: () {},
          onMenuPressed: () {},
        ),
      ]) {
        await _show(
          tester,
          ShortcutSetup(
            hintVisibility: StratumShortcutHintVisibility.always,
            overrides: const {},
            child: StratumShortcutScope(shortcuts: [save], child: button),
          ),
          picture: solidPicture(_black),
        );

        expect(
          await _textContrast(tester, find.byType(StratumBadge), 'New'),
          greaterThanOrEqualTo(4.5),
          reason: 'badge of ${button.runtimeType}',
        );
        if (button is StratumButton) {
          expect(
            await _textContrast(tester, find.byType(StratumShortcutGroup), 'K'),
            greaterThanOrEqualTo(4.5),
            reason: 'shortcut',
          );
        }
        await tester.pumpWidget(const SizedBox());
      }
      // Shortcut caps show on a desktop platform.
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    "a badge and the caps on a caller's own fill look as they do off a ground",
    (tester) async {
      final save = StratumKeyboardShortcut(
        id: 'save',
        keys: const [StratumKey.character('K')],
        onInvoked: () {},
      );
      for (final button in [
        StratumButton(
          label: 'Save',
          badgeText: 'New',
          style: StratumButtonStyle.ghost,
          customStyle: const StratumButtonCustomStyle(
            background: _white,
            foreground: _black,
          ),
          shortcut: save,
          onPressed: () {},
        ),
        StratumSplitButton(
          label: 'Save',
          menuLabel: 'More',
          badgeText: 'New',
          style: StratumButtonStyle.ghost,
          customStyle: const StratumSplitButtonCustomStyle(
            background: _white,
            foreground: _black,
          ),
          onPressed: () {},
          onMenuPressed: () {},
        ),
      ]) {
        final setup = ShortcutSetup(
          hintVisibility: StratumShortcutHintVisibility.always,
          overrides: const {},
          child: StratumShortcutScope(shortcuts: [save], child: button),
        );
        final colors = <bool, List<Color>>{};
        for (final onGround in [false, true]) {
          await _show(
            tester,
            setup,
            picture: solidPicture(_black),
            onGround: onGround,
          );
          colors[onGround] = [
            _textColor(tester, 'New'),
            if (button is StratumButton) _textColor(tester, 'K'),
          ];
          expect(
            await _textContrast(tester, find.byType(StratumBadge), 'New'),
            greaterThanOrEqualTo(4.5),
            reason: 'badge of ${button.runtimeType}, on a ground: $onGround',
          );
          await tester.pumpWidget(const SizedBox());
        }

        expect(colors[true], colors[false], reason: '${button.runtimeType}');
      }
      // Shortcut caps show on a desktop platform.
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets("a badge's app-wide text color stays on a button on a ground", (
    tester,
  ) async {
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        componentPartDefaults: (_) => {
          StratumBadge: const StratumChipStyle(labelColor: _red),
        },
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox.square(
            dimension: _groundSide,
            child: MediaGround(
              media: solidPicture(_black),
              child: Center(
                child: StratumButton(
                  label: 'Save',
                  badgeText: 'New',
                  style: StratumButtonStyle.ghost,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);

    expect(_textColor(tester, 'New'), _red);
  });

  testWidgets('a busy mark fades with the look', (tester) async {
    final theme = motionTheme(theme: _light, fast: _fast);
    for (final button in <Widget Function({bool loading})>[
      _icon,
      ({bool loading = false}) =>
          _text(StratumButtonStyle.ghost, loading: loading),
      _split,
      _vertical,
      _social,
    ]) {
      Widget scene(Color color, {required bool loading}) => _scene(
        button(loading: loading),
        picture: solidPicture(color),
        theme: theme,
      );
      Color arc() => tester
          .widget<StratumSpinnerIndeterminate>(
            find.byType(StratumSpinnerIndeterminate),
          )
          .customStyle!
          .foregroundColor!;
      // Read before it turns busy: a spinner keeps a later reading away.
      await tester.pumpWidget(scene(_white, loading: false));
      await _settle(tester);
      await tester.pumpWidget(scene(_white, loading: true));
      await tester.pump(_fast);
      expect(arc(), _black);

      await tester.pumpWidget(scene(_darkGray, loading: true));
      await tester.pump();
      await tester.pump(_fast ~/ 2);
      expect(arc().r, inExclusiveRange(0.2, 0.8));
      await tester.pump(_fast);
      expect(arc(), _white);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets("a busy bar takes the look's content color, its track too", (
    tester,
  ) async {
    final share = _light.color.border.defaults.onColor.a;
    for (final button in [
      StratumIconButton(
        icon: _glyph,
        semanticLabel: 'Like',
        style: StratumButtonStyle.ghost,
        loading: true,
        progress: 0.5,
        onPressed: () {},
      ),
      StratumButton(
        label: 'Save',
        style: StratumButtonStyle.ghost,
        loading: true,
        progress: 0.5,
        onPressed: () {},
      ),
      StratumSplitButton(
        label: 'Save',
        menuLabel: 'More',
        style: StratumButtonStyle.ghost,
        loading: true,
        progress: 0.5,
        onPressed: () {},
        onMenuPressed: () {},
      ),
      StratumVerticalButton(
        icon: _glyph,
        label: 'Save',
        style: StratumButtonStyle.ghost,
        loading: true,
        progress: 0.5,
        onPressed: () {},
      ),
    ]) {
      await _show(tester, button, picture: solidPicture(_black));

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.color, _white, reason: '${button.runtimeType}');
      expect(
        bar.backgroundColor,
        _white.withValues(alpha: share),
        reason: '${button.runtimeType}',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets("a split button's divider shows on the look's fill", (
    tester,
  ) async {
    for (final color in [_white, _black]) {
      await _show(tester, _split(), picture: solidPicture(color));

      final divider = tester.getRect(
        find.descendant(
          of: find.byType(StratumSplitButton),
          matching: find.byWidgetPredicate(
            (widget) => widget is SizedBox && widget.width == 1,
          ),
        ),
      );
      final shot = await _capture(tester);
      final line = shot.at(divider.centerLeft).r;
      final fill = shot.at(divider.centerLeft - const Offset(3, 0)).r;
      final content = _textColor(tester, 'Save').r;
      // The line straddles two pixel columns, so one holds most of its share.
      final share = _light.color.border.defaults.onColor.a;
      expect(
        (line - fill) / (content - fill),
        inInclusiveRange(share / 2, share),
        reason: '$color',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  final themes = {
    'light': defaultThemeSet.light,
    'dark': defaultThemeSet.dark!,
    'high contrast light': defaultThemeSet.highContrastLight!,
    'high contrast dark': defaultThemeSet.highContrastDark!,
  };
  final pictures = <String, Widget Function()>{
    'white': () => solidPicture(_white),
    'black': () => solidPicture(_black),
    'gray': () => solidPicture(_midGray),
    'split': () => splitPicture(top: _white, bottom: _black),
    'checkerboard': () => checkerPicture(cell: 8),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    testWidgets('contrast in every theme: $name', (tester) async {
      final button = find.byType(StratumIconButton);
      Future<void> expectReadable(String state) async {
        final glyph = _glyphColor(tester).computeLuminance();
        final shot = await _capture(tester);
        final worst = shot
            .inside(_box(tester, button), _cornerRadius)
            .map((pixel) => _ratio(glyph, pixel.computeLuminance()))
            .reduce((a, b) => a < b ? a : b);
        expect(worst, greaterThanOrEqualTo(4.5), reason: state);
      }

      for (final MapEntry(key: kind, value: picture) in pictures.entries) {
        await _show(
          tester,
          _icon(icon: _blank),
          picture: picture(),
          theme: theme,
        );
        await expectReadable('$kind at rest');
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(button));
        await tester.pumpAndSettle();
        await expectReadable('$kind on hover');
        await mouse.down(tester.getCenter(button));
        await tester.pump(kPressTimeout);
        await tester.pumpAndSettle();
        await expectReadable('$kind on press');
        await mouse.up();
        await mouse.removePointer();
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  for (final MapEntry(key: name, value: (button, _))
      in _labelledButtons.entries) {
    testWidgets('contrast and labels: $name on a picture', (tester) async {
      final handle = tester.ensureSemantics();
      for (final color in [_white, _black]) {
        await _show(tester, button(), picture: solidPicture(color));

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await tester.pumpWidget(const SizedBox());
      }
      handle.dispose();
    });
  }

  for (final MapEntry(key: name, value: (button, type))
      in _labelledButtons.entries) {
    for (final (themeName, mode, highContrast) in _appThemes) {
      testWidgets('contrast in every theme: $name on a picture, $themeName', (
        tester,
      ) async {
        final finder = find.byType(type);
        for (final MapEntry(key: kind, value: picture) in pictures.entries) {
          void expectReadable(_Shot shot, String state) {
            final colors = _contentColors(tester, finder);
            expect(colors, isNotEmpty);
            for (final color in colors) {
              expect(
                _worstOnFill(shot, _box(tester, finder), color),
                greaterThanOrEqualTo(4.5),
                reason: '$kind $state, $color',
              );
            }
          }

          await _show(
            tester,
            button(),
            picture: picture(),
            mode: mode,
            highContrast: highContrast,
          );
          expectReadable(await _capture(tester), 'at rest');
          await _hold(tester, finder);
          expectReadable(await _capture(tester), 'on press');
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }

  for (final (themeName, mode, highContrast) in _appThemes) {
    testWidgets('contrast in every theme: a badge in a button on a picture, '
        '$themeName', (tester) async {
      for (final button in [
        StratumButton(
          label: 'Save',
          badgeText: 'New',
          style: StratumButtonStyle.ghost,
          onPressed: () {},
        ),
        StratumSplitButton(
          label: 'Save',
          menuLabel: 'More',
          badgeText: 'New',
          style: StratumButtonStyle.ghost,
          onPressed: () {},
          onMenuPressed: () {},
        ),
      ]) {
        for (final kind in ['white', 'black', 'gray']) {
          await _show(
            tester,
            button,
            picture: pictures[kind]!(),
            mode: mode,
            highContrast: highContrast,
          );

          expect(
            await _textContrast(tester, find.byType(StratumBadge), 'New'),
            greaterThanOrEqualTo(4.5),
            reason: '$kind, ${button.runtimeType}',
          );
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  }

  testWidgets("a badge's app-wide fill keeps the badge's label color on a "
      'button on a picture', (tester) async {
    final colors = <bool, Color>{};
    for (final onGround in [false, true]) {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          componentPartDefaults: (_) => {
            StratumBadge: const StratumChipStyle(
              box: WidgetStyle(backgroundColor: _black),
            ),
          },
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox.square(
              dimension: _groundSide,
              child: onGround
                  ? MediaGround(
                      media: solidPicture(_white),
                      child: Center(child: _badged()),
                    )
                  : Center(child: _badged()),
            ),
          ),
        ),
      );
      await _settle(tester);
      colors[onGround] = _textColor(tester, 'New');
      await tester.pumpWidget(const SizedBox());
    }

    expect(colors[true], colors[false]);
  });
}
