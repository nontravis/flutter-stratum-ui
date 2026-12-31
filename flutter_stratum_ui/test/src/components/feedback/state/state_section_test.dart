import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsNode;
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_art_cache.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/remote/remote_fakes.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';
import '../message_look_helpers.dart';
import 'painted_art_helpers.dart';

const _title = 'Nothing found';
const _description = 'Try another word or clear the filter.';

const List<StratumStateSectionAccent> _accents =
    StratumStateSectionAccent.values;
const List<StratumStateSectionType> _types = StratumStateSectionType.values;
const List<WidgetSize> _sizes = [
  WidgetSize.large,
  WidgetSize.medium,
  WidgetSize.small,
];

/// The accents whose text the Flutter guideline reads under the 4.5:1 bar in
/// each bundled theme, by the theme's name: the Figma colors, kept as drawn.
/// The measured test below reads the same pairs from the token values.
const Map<String, Set<StratumStateSectionAccent>> _figmaContrastGaps = {
  'light': {StratumStateSectionAccent.light, StratumStateSectionAccent.medium},
  'dark': {StratumStateSectionAccent.light},
};

const _contrastBar = 4.5;
const ValueKey<String> _illustrationKey = ValueKey('illustration');

const _artKey = 'art.svg';
const _artSize = Size(64, 48);

/// Role colors that each carry their own alpha, as a theme's text-based ink
/// does.
const _artRoles = StratumIllustrationRoles(
  ink: Color(0xCC112233),
  accent: Color(0x99D81B60),
  fill: Color(0x66E3F2FD),
);

/// A 64 by 48 art: an ink block with a second ink block over its top right,
/// then an accent band and a fill band.
const _artSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 48" width="64" height="48">
  <rect width="32" height="48" fill="#000000"/>
  <rect x="16" width="16" height="24" fill="#000000"/>
  <rect x="32" width="16" height="48" fill="#FF00FF"/>
  <rect x="48" width="16" height="48" fill="#00FFFF"/>
</svg>''';

/// One point inside each part of [_artSvg], in its 64 by 48 units, by name.
const Map<String, Offset> _artParts = {
  'ink': Offset(8, 36),
  'ink over ink': Offset(24, 12),
  'accent': Offset(40, 24),
  'fill': Offset(56, 24),
};

/// Serves [_artSvg] under [_artKey] and nothing else.
class _ArtBundle extends RemoteFakeBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      key == _artKey ? _artSvg : super.loadString(key, cache: cache);
}

/// Hosts [child] in a theme whose `done` illustration is the test art, with
/// the art parsed ahead.
Future<Widget> _artHost(WidgetTester tester, Widget child) async {
  final bundle = _ArtBundle();
  await tester.runAsync(
    () => IllustrationArtCache.prepare(bundle, [
      (key: _artKey, roles: _artRoles),
    ]),
  );
  addTearDown(IllustrationArtCache.reset);
  return DefaultAssetBundle(
    bundle: bundle,
    child: themedHost(
      child,
      theme: fakeTheme.copyWith(
        illustrationRoles: _artRoles,
        illustrationFiles: {
          StratumIllustrationName.done.key:
              const StratumIllustrationFile.single(_artKey),
        },
      ),
    ),
  );
}

/// The WCAG contrast ratio of [text] drawn over [background].
double _contrastOf(Color text, Color background) {
  final drawn = Color.alphaBlend(text, background).computeLuminance();
  final page = background.computeLuminance();
  final (light, dark) = drawn > page ? (drawn, page) : (page, drawn);
  return (light + 0.05) / (dark + 0.05);
}

/// The text color [accent] draws in [theme].
Color _textColorIn(StratumThemeData theme, StratumStateSectionAccent accent) {
  final text = theme.color.text.defaults;
  return switch (accent) {
    StratumStateSectionAccent.light => text.tertiary,
    StratumStateSectionAccent.medium => text.secondary,
    StratumStateSectionAccent.strong => text.primary,
  };
}

/// The semantics nodes directly under [node], in reading order.
List<SemanticsNode> _childrenOf(SemanticsNode node) {
  final children = <SemanticsNode>[];
  node.visitChildren((child) {
    children.add(child);
    return true;
  });
  return children;
}

/// The layer opacity Figma draws the illustration vector at, over its color.
const double _vectorOpacity = 0.95;

/// Expects every part of the drawn [_artSvg] to paint [token] at the vector's
/// layer opacity.
void _expectArtIn(WidgetTester tester, RenderedPixels pixels, Color token) {
  final drawn = token.withValues(alpha: token.a * _vectorOpacity);
  final art = tester.getRect(
    find.descendant(
      of: find.byType(StratumIllustration),
      matching: find.byType(CustomPaint),
    ),
  );
  for (final MapEntry(key: part, value: point) in _artParts.entries) {
    final at =
        art.topLeft +
        Offset(
          point.dx / _artSize.width * art.width,
          point.dy / _artSize.height * art.height,
        );
    expect(pixels.colorAt(at), isPaintedAs(drawn), reason: part);
  }
}

/// The filter of the nearest [ColorFiltered] above [of], or null when none sits
/// inside the section.
ColorFilter? _tintOf(WidgetTester tester, Finder of) {
  final tint = find.ancestor(
    of: of,
    matching: find.byType(ColorFiltered),
    matchRoot: false,
  );
  final inside = find.descendant(of: _subject, matching: tint);
  if (inside.evaluate().isEmpty) return null;
  return tester.widget<ColorFiltered>(inside.first).colorFilter;
}

Finder get _subject => find.byType(StratumStateSection);
Finder get _illustration => find.byKey(_illustrationKey);
Finder get _magnifier => find.byIcon(PhosphorIconsRegular.magnifyingGlass);
Finder get _stateIcon => find.byType(StateIcon);

Widget _section({
  StratumStateSectionType type = StratumStateSectionType.illustration,
  StratumStateSectionAccent accent = StratumStateSectionAccent.strong,
  WidgetSize? size,
  bool center = false,
  ThemeMode? themeMode,
  double? customWidth,
  double? customHeight,
  String title = _title,
  String description = _description,
  Widget? illustration = const SizedBox.expand(key: _illustrationKey),
  StratumStateKind stateKind = StratumStateKind.positive,
}) => StratumStateSection(
  title: title,
  description: description,
  illustration: illustration,
  type: type,
  accent: accent,
  size: size,
  center: center,
  themeMode: themeMode,
  customWidth: customWidth,
  customHeight: customHeight,
  stateKind: stateKind,
);

/// The text color and the graphic color [type] and [accent] draw at a size
/// other than small, from [fakeTheme]; null when the graphic is the state
/// icon.
({Color text, Color? graphic}) _expectedColors(
  StratumStateSectionType type,
  StratumStateSectionAccent accent, {
  bool small = false,
}) {
  final c = fakeTheme.color;
  final text = switch (accent) {
    StratumStateSectionAccent.light => c.text.defaults.tertiary,
    StratumStateSectionAccent.medium => c.text.defaults.secondary,
    StratumStateSectionAccent.strong => c.text.defaults.primary,
  };
  final graphic = switch ((type, accent)) {
    (_, StratumStateSectionAccent.light) => c.icon.defaults.tertiary,
    (_, StratumStateSectionAccent.medium) => c.icon.defaults.secondary,
    (StratumStateSectionType.icon, StratumStateSectionAccent.strong) =>
      small ? c.icon.defaults.primary : null,
    _ => c.icon.defaults.primary,
  };
  return (text: text, graphic: graphic);
}

/// The side of the icon graphic.
double _iconSide(StratumStateSectionAccent accent, WidgetSize size) =>
    switch (size) {
      WidgetSize.large => 40,
      WidgetSize.medium => accent == StratumStateSectionAccent.strong ? 40 : 32,
      _ => 32,
    };

/// The box of the illustration.
Size _illustrationBox(WidgetSize size) => switch (size) {
  WidgetSize.large => const Size(256, 194),
  WidgetSize.medium => const Size(128, 97),
  _ => const Size(80, 61),
};

double _gap(
  StratumStateSectionType type,
  StratumStateSectionAccent accent,
  WidgetSize size,
) {
  if (size == WidgetSize.small) {
    return type == StratumStateSectionType.illustration &&
            accent == StratumStateSectionAccent.strong
        ? 4
        : 6;
  }
  final large = size == WidgetSize.large;
  if (accent != StratumStateSectionAccent.strong) return large ? 16 : 12;
  if (type == StratumStateSectionType.icon) return 24;
  return large ? 20 : 8;
}

StratumTextStyle _titleRecipe(
  StratumStateSectionAccent accent,
  WidgetSize size,
) => switch (size) {
  WidgetSize.large => StratumTextStyle.header.s18,
  WidgetSize.medium when accent == StratumStateSectionAccent.light =>
    StratumTextStyle.body.s14.semiBold,
  WidgetSize.medium => StratumTextStyle.body.s16.semiBold,
  _ => StratumTextStyle.body.s12.semiBold,
};

StratumTextStyle _descriptionRecipe(WidgetSize size) => size == WidgetSize.large
    ? StratumTextStyle.paragraph.s14.regular
    : StratumTextStyle.body.s12.regular;

/// The space the text keeps at each side.
double _textInset(
  StratumStateSectionType type,
  StratumStateSectionAccent accent,
  WidgetSize size,
  bool center,
) {
  if (accent == StratumStateSectionAccent.light) return 0;
  final bare =
      type == StratumStateSectionType.icon &&
      accent == StratumStateSectionAccent.medium &&
      size == WidgetSize.small &&
      !center;
  return bare ? 0 : 2;
}

/// The least width of [size].
double _leastWidth(WidgetSize size) => size == WidgetSize.large ? 280 : 216;

/// Whether a centered section of [type] and [accent] seats its graphic beside
/// its text once both fit.
bool _seatsBeside(
  StratumStateSectionType type,
  StratumStateSectionAccent accent,
) =>
    type == StratumStateSectionType.illustration &&
    accent == StratumStateSectionAccent.strong;

/// The least width at which a centered strong illustration sits beside its
/// text: the illustration, the gap, and the least width of [size].
double _besideWidth(WidgetSize size) =>
    _illustrationBox(size).width +
    _gap(
      StratumStateSectionType.illustration,
      StratumStateSectionAccent.strong,
      size,
    ) +
    _leastWidth(size);

/// The graphic [type], [accent], and [size] draw, as a finder.
Finder _graphicOf(
  StratumStateSectionType type,
  StratumStateSectionAccent accent,
  WidgetSize size,
) {
  if (type == StratumStateSectionType.illustration) return _illustration;
  final strong = accent == StratumStateSectionAccent.strong;
  return strong && size != WidgetSize.small ? _stateIcon : _magnifier;
}

void main() {
  group('look', () {
    testWidgets(
      'shows the illustration for the illustration type and the state icon '
      'for the icon type: the other graphic has no element',
      (tester) async {
        await tester.pumpWidget(themedHost(_section()));

        expect(_illustration, findsOneWidget);
        expect(_stateIcon, findsNothing);
        expect(_magnifier, findsNothing);

        await tester.pumpWidget(
          themedHost(_section(type: StratumStateSectionType.icon)),
        );

        expect(_stateIcon, findsOneWidget);
        expect(_illustration, findsNothing);
      },
    );

    testWidgets('shows no graphic for the illustration type without an '
        'illustration', (tester) async {
      await tester.pumpWidget(themedHost(_section(illustration: null)));

      expect(_stateIcon, findsNothing);
      expect(_magnifier, findsNothing);
      final box = tester.getRect(_subject);
      expect(tester.getRect(find.text(_title)).left - 2, box.left);
    });

    for (final type in _types) {
      for (final accent in _accents) {
        testWidgets('draws the colors of each accent: ${type.name} '
            '${accent.name}', (tester) async {
          await tester.pumpWidget(
            themedHost(_section(type: type, accent: accent)),
          );

          final expected = _expectedColors(type, accent);
          expect(
            textStyleOf(tester, _title).color,
            isSameColorAs(expected.text),
          );
          expect(
            textStyleOf(tester, _description).color,
            isSameColorAs(expected.text),
          );
          final graphic = expected.graphic;
          if (type == StratumStateSectionType.icon && graphic != null) {
            expect(iconColorOf(tester), isSameColorAs(graphic));
          }
        });
      }
    }

    for (final accent in _accents) {
      testWidgets("draws the illustration in the accent's icon token at the "
          "vector's opacity: ${accent.name}", (tester) async {
        final pixels = await pixelsOnPage(
          tester,
          await _artHost(
            tester,
            _section(
              accent: accent,
              size: WidgetSize.medium,
              illustration: const StratumIllustration.decorative(
                StratumIllustrationName.done,
              ),
            ),
          ),
        );

        final token = _expectedColors(
          StratumStateSectionType.illustration,
          accent,
        ).graphic!;
        _expectArtIn(tester, pixels, token);
      });
    }

    testWidgets(
      "draws an illustration wrapped in another widget in the accent's "
      "icon token at the vector's opacity",
      (tester) async {
        const accent = StratumStateSectionAccent.strong;
        final pixels = await pixelsOnPage(
          tester,
          await _artHost(
            tester,
            _section(
              accent: accent,
              size: WidgetSize.medium,
              illustration: const Padding(
                padding: EdgeInsets.all(4),
                child: StratumIllustration.decorative(
                  StratumIllustrationName.done,
                ),
              ),
            ),
          ),
        );

        final token = _expectedColors(
          StratumStateSectionType.illustration,
          accent,
        ).graphic!;
        _expectArtIn(tester, pixels, token);
      },
    );

    testWidgets("a custom icon color wins over the accent's tint", (
      tester,
    ) async {
      const icon = Color(0x80336699);
      final pixels = await pixelsOnPage(
        tester,
        await _artHost(
          tester,
          const StratumStateSection(
            title: _title,
            description: _description,
            accent: StratumStateSectionAccent.light,
            illustration: StratumIllustration.decorative(
              StratumIllustrationName.done,
            ),
            customStyle: StratumStateSectionCustomStyle(iconColor: icon),
          ),
        ),
      );

      _expectArtIn(tester, pixels, icon);
    });

    for (final accent in _accents) {
      testWidgets("keeps the colors of a Developer's own illustration widget: "
          '${accent.name}', (tester) async {
        const own = Color(0xFFAA5500);
        await tester.pumpWidget(
          themedHost(
            _section(
              accent: accent,
              illustration: const ColoredBox(key: _illustrationKey, color: own),
            ),
          ),
        );

        expect(_tintOf(tester, _illustration), isNull);
        expect(
          tester.widget<ColoredBox>(_illustration).color,
          isSameColorAs(own),
        );
      });
    }

    testWidgets('draws the strong small icon in the primary icon color', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _section(type: StratumStateSectionType.icon, size: WidgetSize.small),
        ),
      );

      final expected = _expectedColors(
        StratumStateSectionType.icon,
        StratumStateSectionAccent.strong,
        small: true,
      );
      expect(_stateIcon, findsNothing);
      expect(iconColorOf(tester), isSameColorAs(expected.graphic!));
    });

    testWidgets('draws the state icon of the strong icon type: a square, an '
        'outside ring, and an inverse check', (tester) async {
      await tester.pumpWidget(
        themedHost(_section(type: StratumStateSectionType.icon)),
      );

      final c = fakeTheme.color;
      expect(fillColors(tester, _stateIcon), [
        isSameColorAs(c.icon.color.positive),
      ]);
      expect(
        borderRings(tester, _stateIcon).single.color,
        isSameColorAs(c.background.subtle.positive),
      );
      expect(
        iconColorOf(tester),
        isSameColorAs(c.icon.defaults.primaryInverse),
      );
      expect(
        find.descendant(
          of: _stateIcon,
          matching: find.byIcon(PhosphorIconsFill.checkFat),
        ),
        findsOneWidget,
      );
      expect(tester.getSize(_stateIcon), const Size.square(StateIcon.side));
    });

    for (final type in _types) {
      for (final accent in _accents) {
        for (final size in _sizes) {
          testWidgets('sizes the parts per size: ${type.name} ${accent.name} '
              '${size.name}', (tester) async {
            await tester.pumpWidget(
              themedHost(_section(type: type, accent: accent, size: size)),
            );

            final graphic = tester.getRect(_graphicOf(type, accent, size));
            final title = tester.getRect(find.text(_title));
            final description = tester.getRect(find.text(_description));
            final inset = _textInset(type, accent, size, false);
            expect(
              graphic.size,
              type == StratumStateSectionType.illustration
                  ? _illustrationBox(size)
                  : Size.square(_iconSide(accent, size)),
            );
            expect(
              title.left - inset - graphic.right,
              _gap(type, accent, size),
            );
            expect(
              description.top - title.bottom,
              size == WidgetSize.large ? 6 : 4,
            );
            final context = tester.element(_subject);
            for (final (text, recipe) in [
              (_title, _titleRecipe(accent, size)),
              (_description, _descriptionRecipe(size)),
            ]) {
              final drawn = textStyleOf(tester, text);
              final expected = recipe.build(context);
              expect(drawn.fontSize, expected.fontSize, reason: text);
              expect(drawn.fontWeight, expected.fontWeight, reason: text);
              expect(drawn.fontFamily, expected.fontFamily, reason: text);
            }
          });
        }
      }
    }

    for (final type in _types) {
      for (final accent in _accents) {
        for (final size in _sizes) {
          if (_seatsBeside(type, accent)) continue;
          testWidgets('stacks the graphic above the text when centered: '
              '${type.name} ${accent.name} ${size.name}', (tester) async {
            await tester.pumpWidget(
              themedHost(
                _section(
                  type: type,
                  accent: accent,
                  size: size,
                  center: true,
                  customWidth: 400,
                ),
              ),
            );

            final box = tester.getRect(_subject);
            final graphic = tester.getRect(_graphicOf(type, accent, size));
            final title = tester.getRect(find.text(_title));
            expect(graphic.center.dx, box.center.dx);
            expect(title.center.dx, box.center.dx);
            expect(title.top - graphic.bottom, _gap(type, accent, size));
            expect(
              tester.widget<Text>(find.text(_title)).textAlign,
              TextAlign.center,
            );
            expect(
              tester.widget<Text>(find.text(_description)).textAlign,
              TextAlign.center,
            );
          });
        }
      }
    }

    testWidgets('fills the content width with the illustration box when '
        'centered', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _section(center: true, size: WidgetSize.large, customWidth: 400),
        ),
      );

      expect(tester.getSize(_illustration).width, 400);
      expect(
        tester.getSize(_illustration).height,
        _illustrationBox(WidgetSize.large).height,
      );
    });

    for (final size in _sizes) {
      testWidgets('sets a centered strong illustration beside its text once '
          'both fit: ${size.name}', (tester) async {
        Widget section(double width) => themedHost(
          SizedBox(
            width: width,
            child: _section(
              size: size,
              center: true,
              illustration: SizedBox(
                key: _illustrationKey,
                width: _illustrationBox(size).width,
              ),
            ),
          ),
        );
        final gap = _gap(
          StratumStateSectionType.illustration,
          StratumStateSectionAccent.strong,
          size,
        );
        final inset = _textInset(
          StratumStateSectionType.illustration,
          StratumStateSectionAccent.strong,
          size,
          true,
        );

        await tester.pumpWidget(section(600));
        final box = tester.getRect(_subject);
        final graphic = tester.getRect(_illustration);
        final title = tester.getRect(find.text(_title));
        final slot = (600 - gap) / 2;
        expect(graphic.width, _illustrationBox(size).width);
        expect(graphic.center.dx - box.left, slot / 2);
        expect(graphic.center.dy, box.center.dy);
        expect(title.left - inset - box.left, slot + gap);
        expect(title.width, 600 - gap - slot - 2 * inset);
        expect(
          tester.widget<Text>(find.text(_title)).textAlign,
          TextAlign.center,
        );

        await tester.pumpWidget(section(_besideWidth(size)));
        expect(
          tester.getRect(find.text(_title)).top,
          lessThan(tester.getRect(_illustration).bottom),
        );

        await tester.pumpWidget(section(_besideWidth(size) - 1));
        expect(
          tester.getRect(find.text(_title)).top -
              tester.getRect(_illustration).bottom,
          gap,
        );
      });

      testWidgets('stacks a centered strong illustration at its least width: '
          '${size.name}', (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: _leastWidth(size),
              child: _section(size: size, center: true),
            ),
          ),
        );

        final box = tester.getRect(_subject);
        final graphic = tester.getRect(_illustration);
        final title = tester.getRect(find.text(_title));
        expect(graphic.center.dx, box.center.dx);
        expect(title.center.dx, box.center.dx);
        expect(
          title.top - graphic.bottom,
          _gap(
            StratumStateSectionType.illustration,
            StratumStateSectionAccent.strong,
            size,
          ),
        );
      });
    }

    for (final (name, artwork) in [
      (
        'built on a LayoutBuilder',
        LayoutBuilder(
          key: _illustrationKey,
          builder: (context, constraints) => const SizedBox.expand(),
        ),
      ),
      ('wider than its box', const SizedBox(key: _illustrationKey, width: 400)),
    ]) {
      testWidgets('sizes a centered strong illustration by its box, never by '
          'its artwork: $name', (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 600,
              child: _section(
                size: WidgetSize.large,
                center: true,
                illustration: artwork,
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final title = tester.getRect(find.text(_title));
        expect(title.top, lessThan(tester.getRect(_illustration).bottom));
        expect(title.left - 2 - tester.getRect(_subject).left, 310);
      });
    }

    for (final width in [600.0, 280.0]) {
      testWidgets('answers intrinsic height for a centered strong illustration '
          'inside IntrinsicHeight: $width', (tester) async {
        Widget section({required bool intrinsic}) {
          final child = _section(
            size: WidgetSize.large,
            center: true,
            illustration: LayoutBuilder(
              key: _illustrationKey,
              builder: (context, constraints) => const SizedBox.expand(),
            ),
          );
          return themedHost(
            SizedBox(
              width: width,
              child: intrinsic ? IntrinsicHeight(child: child) : child,
            ),
          );
        }

        await tester.pumpWidget(section(intrinsic: false));
        final plain = tester.getSize(_subject).height;
        await tester.pumpWidget(section(intrinsic: true));

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).height, plain);
      });
    }

    testWidgets('lays the graphic beside the text when not centered: both at '
        'the start edge', (tester) async {
      await tester.pumpWidget(
        themedHost(SizedBox(width: 600, child: _section())),
      );

      final box = tester.getRect(_subject);
      expect(tester.getRect(_illustration).left, box.left);
      expect(tester.widget<Text>(find.text(_title)).textAlign, TextAlign.start);
    });

    for (final (size, length, description) in [
      (WidgetSize.large, 'short', _description),
      (WidgetSize.medium, 'long', _description * 8),
    ]) {
      testWidgets(
        'centers an illustration and the text on each other beside each '
        'other: ${size.name}, $length text',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: 600,
                child: _section(size: size, description: description),
              ),
            ),
          );

          final row = tester.getRect(_subject);
          final graphic = tester.getRect(_illustration);
          final text = tester
              .getRect(find.text(_title))
              .expandToInclude(tester.getRect(find.text(description)));
          expect(graphic.top - row.top, (row.height - graphic.height) / 2);
          expect(text.top - row.top, (row.height - text.height) / 2);
          expect(graphic.top == row.top || text.top == row.top, isTrue);
        },
      );
    }

    for (final (type, size) in [
      (StratumStateSectionType.illustration, WidgetSize.small),
      (StratumStateSectionType.icon, WidgetSize.large),
    ]) {
      testWidgets(
        'keeps the graphic and the text at the top beside each other: '
        '${type.name} ${size.name}',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: 600,
                child: _section(type: type, size: size),
              ),
            ),
          );

          final top = tester.getRect(_subject).top;
          expect(
            tester
                .getRect(
                  _graphicOf(type, StratumStateSectionAccent.strong, size),
                )
                .top,
            top,
          );
          expect(tester.getRect(find.text(_title)).top, top);
        },
      );
    }

    for (final (size, minWidth) in [
      (WidgetSize.large, 280.0),
      (WidgetSize.medium, 216.0),
      (WidgetSize.small, 216.0),
    ]) {
      testWidgets('draws the least width of each size: ${size.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _section(
              type: StratumStateSectionType.icon,
              size: size,
              customWidth: 100,
            ),
          ),
        );

        expect(tester.getSize(_subject).width, minWidth);
      });
    }

    for (final type in _types) {
      for (final accent in _accents) {
        for (final size in _sizes) {
          testWidgets('wraps the text under the graphic at the least width: '
              '${type.name} ${accent.name} ${size.name}', (tester) async {
            final width = _leastWidth(size);
            await tester.pumpWidget(
              themedHost(
                SizedBox(
                  width: width,
                  child: _section(type: type, accent: accent, size: size),
                ),
              ),
            );

            final graphic = tester.getRect(_graphicOf(type, accent, size));
            final title = tester.getRect(find.text(_title));
            final inset = _textInset(type, accent, size, false);
            expect(graphic.top, tester.getRect(_subject).top);
            expect(title.top - graphic.bottom, _gap(type, accent, size));
            expect(title.width, width - 2 * inset);
            expect(graphic.left, tester.getRect(_subject).left);
          });
        }
      }
    }

    testWidgets("takes its parent's width and adds height for longer text", (
      tester,
    ) async {
      Widget inParent(String description) => themedHost(
        SizedBox(
          width: 320,
          child: _section(
            type: StratumStateSectionType.icon,
            description: description,
          ),
        ),
      );

      await tester.pumpWidget(inParent(_description));
      final short = tester.getSize(_subject);
      await tester.pumpWidget(inParent(_description * 3));
      final long = tester.getSize(_subject);

      expect(short.width, 320);
      expect(long.width, 320);
      expect(long.height, greaterThan(short.height));
    });

    testWidgets('a custom height is a minimum: it raises the section above '
        'its content, and longer text grows it past the height', (
      tester,
    ) async {
      Widget section({double? height, String description = _description}) =>
          themedHost(
            SizedBox(
              width: 320,
              child: _section(
                type: StratumStateSectionType.icon,
                size: WidgetSize.small,
                customHeight: height,
                description: description,
              ),
            ),
          );

      await tester.pumpWidget(section());
      final content = tester.getSize(_subject).height;
      await tester.pumpWidget(section(height: 150));
      expect(tester.getSize(_subject).height, 150);
      await tester.pumpWidget(section(height: content - 20));
      expect(tester.getSize(_subject).height, content);
      await tester.pumpWidget(
        section(height: 150, description: _description * 12),
      );
      expect(tester.getSize(_subject).height, greaterThan(150));
    });

    testWidgets('mirrors under right-to-left text: the graphic sits at the '
        'right edge and the title starts at the right', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: _section(type: StratumStateSectionType.icon),
          ),
          textDirection: TextDirection.rtl,
        ),
      );

      expect(tester.getRect(_stateIcon).right, tester.getRect(_subject).right);
      final title = tester.renderObject<RenderParagraph>(find.text(_title));
      final glyphs = title.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: _title.length),
      );
      expect(glyphs.last.right, closeTo(title.size.width, 0.5));
    });
  });

  group('state section buttons', () {
    testWidgets('a tiny section, which draws the small step, keeps small '
        'buttons', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        themedHost(
          StratumStateSection(
            title: _title,
            description: _description,
            size: WidgetSize.tiny,
            actions: StratumStateButtons(
              primary: StratumFeedbackAction(label: 'Retry', onPressed: () {}),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(StratumButton)).height, 32);
    });
  });

  group('state kind', () {
    for (final type in _types) {
      for (final accent in _accents) {
        for (final size in _sizes) {
          final shows =
              type == StratumStateSectionType.icon &&
              accent == StratumStateSectionAccent.strong &&
              size != WidgetSize.small;
          testWidgets('draws the kind only where the state icon shows: '
              '${type.name} ${accent.name} ${size.name}', (tester) async {
            await tester.pumpWidget(
              themedHost(
                _section(
                  type: type,
                  accent: accent,
                  size: size,
                  stateKind: StratumStateKind.negative,
                ),
              ),
            );

            expect(
              find.byIcon(PhosphorIconsFill.warning),
              shows ? findsOneWidget : findsNothing,
            );
            expect(_stateIcon, shows ? findsOneWidget : findsNothing);
          });
        }
      }
    }
  });

  group('StratumStateSection accessibility gate', () {
    testWidgets('contrast and labels: labeled tap targets pass', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final accent in _accents) {
        await tester.pumpWidget(pageHost(_section(accent: accent)));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) => expectContrastInBundledThemes(
        tester,
        variants: _accents,
        build: (accent) => _section(accent: accent),
        figmaGaps: _figmaContrastGaps,
      ),
    );

    testWidgets('contrast in every theme: the light accent and, in the light '
        'theme, the medium accent draw the Figma colors under the bar', (
      tester,
    ) async {
      for (final theme in bundledThemes) {
        final page = theme.data.color.background.defaults.normal;
        for (final accent in _accents) {
          await tester.pumpWidget(
            pageHost(_section(accent: accent), theme: theme.data),
          );

          final drawn = textStyleOf(tester, _title).color!;
          expect(drawn, isSameColorAs(_textColorIn(theme.data, accent)));
          final isGap = switch (theme.name) {
            'light' => accent != StratumStateSectionAccent.strong,
            'dark' => accent == StratumStateSectionAccent.light,
            _ => false,
          };
          expect(
            _contrastOf(drawn, page),
            isGap ? lessThan(_contrastBar) : greaterThanOrEqualTo(_contrastBar),
            reason: '${theme.name}: ${accent.name}',
          );
        }
      }
    });

    for (final (type, accent) in [
      (StratumStateSectionType.illustration, StratumStateSectionAccent.strong),
      (StratumStateSectionType.icon, StratumStateSectionAccent.strong),
      (StratumStateSectionType.icon, StratumStateSectionAccent.light),
    ]) {
      testWidgets('screen reader: the title reads as a heading before the '
          'description in one group, and no node reads for the graphic: '
          '${type.name} ${accent.name}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _section(
              type: type,
              accent: accent,
              illustration: const Icon(
                PhosphorIconsRegular.heart,
                semanticLabel: 'Illustration',
              ),
            ),
          ),
        );

        final root = tester
            .binding
            .renderViews
            .single
            .owner!
            .semanticsOwner!
            .rootSemanticsNode!;
        final groups = _childrenOf(root);
        expect(groups, hasLength(1));
        final nodes = _childrenOf(groups.single);
        expect(nodes, hasLength(2));
        expect(nodes[0], matchesSemantics(label: _title, isHeader: true));
        expect(nodes[1], matchesSemantics(label: _description));
        expect(find.bySemanticsLabel('Illustration'), findsNothing);
        handle.dispose();
      });
    }

    for (final type in _types) {
      for (final size in _sizes) {
        testWidgets('text scale: twice the text size wraps a long description '
            'and the graphic box keeps its size: ${type.name} ${size.name}', (
          tester,
        ) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: themedHost(
                SingleChildScrollView(
                  child: SizedBox(
                    width: 320,
                    child: _section(
                      type: type,
                      size: size,
                      title: 'A',
                      description: _description * 4,
                    ),
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(tester.getSize(_subject).width, 320);
          final graphic = tester.getSize(
            _graphicOf(type, StratumStateSectionAccent.strong, size),
          );
          expect(
            graphic,
            type == StratumStateSectionType.illustration
                ? _illustrationBox(size)
                : Size.square(
                    _iconSide(StratumStateSectionAccent.strong, size),
                  ),
          );
        });
      }
    }

    for (final type in _types) {
      for (final size in _sizes) {
        testWidgets('wraps the text under the graphic at text scale 2 with no '
            'overflow: ${type.name} ${size.name}', (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: themedHost(
                SingleChildScrollView(
                  child: SizedBox(
                    width: _leastWidth(size),
                    child: _section(type: type, size: size),
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final graphic = tester.getRect(
            _graphicOf(type, StratumStateSectionAccent.strong, size),
          );
          expect(
            tester.getRect(find.text(_title)).top,
            greaterThan(graphic.bottom),
          );
        });
      }
    }

    for (final size in [WidgetSize.small, WidgetSize.large]) {
      testWidgets('text scale: twice the text size stacks a centered strong '
          'illustration and its text when beside it they would stand taller: '
          '${size.name}', (tester) async {
        void noop() {}
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SingleChildScrollView(
                child: SizedBox(
                  width: 600,
                  child: StratumStateSection(
                    title: _title,
                    description: '$_description ' * 3,
                    illustration: const SizedBox.expand(key: _illustrationKey),
                    size: size,
                    center: true,
                    actions: StratumStateActions.buttons(
                      primary: StratumFeedbackAction(
                        label: 'Retry',
                        onPressed: noop,
                      ),
                      secondary: StratumFeedbackAction(
                        label: 'Back',
                        onPressed: noop,
                      ),
                      tertiary: StratumFeedbackAction(
                        label: 'Help',
                        onPressed: noop,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.text(_title)).top,
          greaterThan(tester.getRect(_illustration).bottom),
        );
      });
    }

    testWidgets('lays out a slot that sizes itself by its width beside the '
        'graphic', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 600,
            child: StratumStateSection(
              title: _title,
              description: _description,
              illustration: const SizedBox.expand(key: _illustrationKey),
              center: false,
              actions: StratumStateActions.slot(
                LayoutBuilder(
                  builder: (context, constraints) =>
                      SizedBox(width: constraints.maxWidth, height: 20),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.text(_title)).left,
        greaterThan(tester.getRect(_illustration).right),
      );
    });

    testWidgets('text scale: twice the text size at a custom width wraps the '
        'description and grows the height with no overflow', (tester) async {
      Widget at(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(
          SingleChildScrollView(
            child: _section(customWidth: 300, description: _description * 4),
          ),
        ),
      );

      await tester.pumpWidget(at(1));
      final normal = tester.getSize(_subject);
      await tester.pumpWidget(at(2));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).width, 300);
      expect(tester.getSize(_subject).height, greaterThan(normal.height));
    });

    testWidgets('text scale: twice the text size at a custom height grows the '
        'height past it with no overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            SingleChildScrollView(
              child: SizedBox(
                width: 320,
                child: _section(
                  customHeight: 200,
                  description: _description * 6,
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, greaterThan(200));
    });

    testWidgets('color-only meaning: the state icon draws a check under high '
        'contrast', (tester) async {
      await tester.pumpWidget(
        highContrastHost(_section(type: StratumStateSectionType.icon)),
      );

      expect(
        find.descendant(
          of: _stateIcon,
          matching: find.byIcon(PhosphorIconsFill.checkFat),
        ),
        findsOneWidget,
      );
    });

    testWidgets("theme look: themeMode picks the widget's own theme", (
      tester,
    ) async {
      await tester.pumpWidget(
        defaultSetHost(
          _section(themeMode: ThemeMode.dark),
          themeMode: ThemeMode.light,
        ),
      );

      expect(
        textStyleOf(tester, _title).color,
        isSameColorAs(darkTheme.color.text.defaults.primary),
      );
    });

    testWidgets('theme look: the text color follows the theme', (tester) async {
      await tester.pumpWidget(
        pageHost(_section(), theme: defaultThemeSet.light),
      );
      final light = textStyleOf(tester, _title).color!;
      await tester.pumpWidget(
        pageHost(_section(), theme: defaultThemeSet.dark),
      );

      expect(textStyleOf(tester, _title).color, isNot(isSameColorAs(light)));
    });
  });

  group(
    'StratumStateSection accessibility gate, set colors win over the theme',
    () {
      const title = Color(0xFF111111);
      const description = Color(0xFF222222);
      const icon = Color(0xFF333333);
      final themed = _expectedColors(
        StratumStateSectionType.icon,
        StratumStateSectionAccent.light,
      );

      Widget section(StratumStateSectionCustomStyle style) => themedHost(
        StratumStateSection(
          title: _title,
          description: _description,
          type: StratumStateSectionType.icon,
          accent: StratumStateSectionAccent.light,
          customStyle: style,
        ),
      );

      testWidgets('custom style: a set title color shows and the description '
          'and icon keep the theme look', (tester) async {
        await tester.pumpWidget(
          section(const StratumStateSectionCustomStyle(titleColor: title)),
        );

        expect(textStyleOf(tester, _title).color, isSameColorAs(title));
        expect(
          textStyleOf(tester, _description).color,
          isSameColorAs(themed.text),
        );
        expect(iconColorOf(tester), isSameColorAs(themed.graphic!));
      });

      testWidgets('custom style: a description and an icon color each show and '
          'the title keeps the theme look', (tester) async {
        await tester.pumpWidget(
          section(
            const StratumStateSectionCustomStyle(
              descriptionColor: description,
              iconColor: icon,
            ),
          ),
        );

        expect(textStyleOf(tester, _title).color, isSameColorAs(themed.text));
        expect(
          textStyleOf(tester, _description).color,
          isSameColorAs(description),
        );
        expect(iconColorOf(tester), isSameColorAs(icon));
      });
    },
  );
}
