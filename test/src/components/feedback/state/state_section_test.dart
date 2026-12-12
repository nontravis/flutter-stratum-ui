import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsNode;
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../message_look_helpers.dart';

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
  'highContrastLight': {
    StratumStateSectionAccent.light,
    StratumStateSectionAccent.medium,
  },
  'highContrastDark': {StratumStateSectionAccent.light},
};

const _contrastBar = 4.5;
const _darkThemes = {'dark', 'highContrastDark'};
const ValueKey<String> _illustrationKey = ValueKey('illustration');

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

/// Reports the icon color its ancestors hand down.
class _IconColorProbe extends StatelessWidget {
  const new({required this.onColor}) : super(key: _illustrationKey);

  final ValueChanged<Color?> onColor;

  @override
  Widget build(BuildContext context) {
    onColor(IconTheme.of(context).color);
    return const SizedBox.expand();
  }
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
    (StratumStateSectionType.icon, StratumStateSectionAccent.medium) =>
      c.icon.defaults.secondary,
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
          Color? illustrationColor;
          await tester.pumpWidget(
            themedHost(
              _section(
                type: type,
                accent: accent,
                illustration: _IconColorProbe(
                  onColor: (color) => illustrationColor = color,
                ),
              ),
            ),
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
          if (type == StratumStateSectionType.illustration) {
            expect(illustrationColor, isSameColorAs(graphic!));
          } else if (graphic != null) {
            expect(iconColorOf(tester), isSameColorAs(graphic));
          }
        });
      }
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
        isSameColorAs(c.background.subtle.positive),
        isSameColorAs(c.icon.color.positive),
      ]);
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

    testWidgets('lays the graphic beside the text when not centered: both at '
        'the start edge', (tester) async {
      await tester.pumpWidget(themedHost(_section()));

      final box = tester.getRect(_subject);
      expect(tester.getRect(_illustration).left, box.left);
      expect(tester.getRect(_illustration).top, box.top);
      expect(tester.getRect(find.text(_title)).top, box.top);
      expect(tester.widget<Text>(find.text(_title)).textAlign, TextAlign.start);
    });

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
        'themes, the medium accent draw the Figma colors under the bar', (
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
          final isGap =
              accent == StratumStateSectionAccent.light ||
              (accent == StratumStateSectionAccent.medium &&
                  !_darkThemes.contains(theme.name));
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
