import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_logo_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../message_look_helpers.dart';
import 'painted_art_helpers.dart';

const _title = 'No files yet';
const _description = 'Files you add show up here.';

const List<StratumEmptyStateSectionAccent> _accents =
    StratumEmptyStateSectionAccent.values;
const List<WidgetSize> _sizes = [
  WidgetSize.large,
  WidgetSize.medium,
  WidgetSize.small,
];

/// The accents whose text the Flutter guideline reads under the 4.5:1 bar in
/// each bundled theme, by the theme's name: the Figma colors, kept as drawn.
/// The guideline misses the same pairs in the light themes, where the faint
/// text sits on white; the measured test below covers every theme.
const Map<String, Set<StratumEmptyStateSectionAccent>> _figmaContrastGaps = {
  'dark': {StratumEmptyStateSectionAccent.light},
};

const _contrastBar = 4.5;

/// The WCAG contrast ratio of [text] drawn over [background].
double _contrastOf(Color text, Color background) {
  final drawn = Color.alphaBlend(text, background).computeLuminance();
  final page = background.computeLuminance();
  final (light, dark) = drawn > page ? (drawn, page) : (page, drawn);
  return (light + 0.05) / (dark + 0.05);
}

/// The text color [accent] draws in [theme].
Color _textColorIn(
  StratumThemeData theme,
  StratumEmptyStateSectionAccent accent,
) {
  final text = theme.color.text.defaults;
  return switch (accent) {
    StratumEmptyStateSectionAccent.light => text.tertiary,
    StratumEmptyStateSectionAccent.medium => text.secondary,
    StratumEmptyStateSectionAccent.strong => text.primary,
  };
}

Finder get _subject => find.byType(StratumEmptyStateSection);
Finder get _magnifier => find.byIcon(PhosphorIconsRegular.magnifyingGlass);
Finder get _stateIcon => find.byType(StateIcon);
Finder get _logo => find.byWidgetPredicate(
  (widget) =>
      widget is StratumArtworkImage &&
      widget.artwork == StratumLogoMarks.stratumLogo,
);

/// The semantics nodes directly under [node], in reading order.
List<SemanticsNode> _childrenOf(SemanticsNode node) {
  final children = <SemanticsNode>[];
  node.visitChildren((child) {
    children.add(child);
    return true;
  });
  return children;
}

Widget _section({
  String description = _description,
  StratumEmptyStateSectionAccent accent = StratumEmptyStateSectionAccent.strong,
  WidgetSize? size,
  bool center = false,
  ThemeMode? themeMode,
  double? customWidth,
  double? customHeight,
  Widget? brandMark,
  StratumStateKind stateKind = StratumStateKind.positive,
}) => StratumEmptyStateSection(
  title: _title,
  description: description,
  accent: accent,
  size: size,
  center: center,
  themeMode: themeMode,
  customWidth: customWidth,
  customHeight: customHeight,
  brandMark: brandMark,
  stateKind: stateKind,
);

/// The text and icon colors one accent draws, from [fakeTheme].
({Color text, Color? icon}) _expectedColors(
  StratumEmptyStateSectionAccent accent,
) {
  final c = fakeTheme.color;
  return switch (accent) {
    StratumEmptyStateSectionAccent.light => (
      text: c.text.defaults.tertiary,
      icon: c.icon.defaults.tertiary,
    ),
    StratumEmptyStateSectionAccent.medium => (
      text: c.text.defaults.secondary,
      icon: null,
    ),
    StratumEmptyStateSectionAccent.strong => (
      text: c.text.defaults.primary,
      icon: null,
    ),
  };
}

enum _Graphic { magnifier, logo, stateIcon }

Finder _finderOf(_Graphic graphic) => switch (graphic) {
  _Graphic.magnifier => _magnifier,
  _Graphic.logo => _logo,
  _Graphic.stateIcon => _stateIcon,
};

/// What the graphic of [accent] at [size] is: the magnifier, the logo, or the
/// state icon.
_Graphic _graphicKind(StratumEmptyStateSectionAccent accent, WidgetSize size) =>
    switch (accent) {
      StratumEmptyStateSectionAccent.light => _Graphic.magnifier,
      StratumEmptyStateSectionAccent.medium => _Graphic.logo,
      StratumEmptyStateSectionAccent.strong =>
        size == WidgetSize.small ? _Graphic.logo : _Graphic.stateIcon,
    };

/// A section layout and the parent width that makes it; [isBeside] marks the
/// width that holds the graphic before the text at every size.
class _Layout {
  const new(
    this.name, {
    required this.center,
    required this.width,
    this.isBeside = false,
  });

  final String name;
  final bool center;
  final double width;
  final bool isBeside;
}

const List<_Layout> _layouts = [
  _Layout('beside', center: false, width: 400, isBeside: true),
  _Layout('narrow', center: false, width: 320),
  _Layout('centered', center: true, width: 320),
];

Finder _graphicOf(StratumEmptyStateSectionAccent accent, WidgetSize size) =>
    _finderOf(_graphicKind(accent, size));

double _iconSide(StratumEmptyStateSectionAccent accent, WidgetSize size) =>
    switch (size) {
      WidgetSize.large => 40,
      WidgetSize.medium =>
        accent == StratumEmptyStateSectionAccent.strong ? 40 : 32,
      _ => 32,
    };

double _gap(StratumEmptyStateSectionAccent accent, WidgetSize size) =>
    switch (size) {
      WidgetSize.small => 6,
      _ when accent == StratumEmptyStateSectionAccent.strong => 24,
      WidgetSize.large => 16,
      _ => 12,
    };

/// The least width of [size].
double _leastWidth(WidgetSize size) => size == WidgetSize.large ? 280 : 216;

StratumTextStyle _titleRecipe(
  StratumEmptyStateSectionAccent accent,
  WidgetSize size,
) => switch (size) {
  WidgetSize.large => StratumTextStyle.header.s18,
  WidgetSize.medium when accent == StratumEmptyStateSectionAccent.light =>
    StratumTextStyle.body.s14.semiBold,
  WidgetSize.medium => StratumTextStyle.body.s16.semiBold,
  _ => StratumTextStyle.body.s12.semiBold,
};

StratumTextStyle _descriptionRecipe(WidgetSize size) => size == WidgetSize.large
    ? StratumTextStyle.paragraph.s14.regular
    : StratumTextStyle.body.s12.regular;

void main() {
  group('look', () {
    for (final accent in _accents) {
      testWidgets('draws the colors of each accent: ${accent.name}', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_section(accent: accent)));

        final expected = _expectedColors(accent);
        expect(textStyleOf(tester, _title).color, isSameColorAs(expected.text));
        expect(
          textStyleOf(tester, _description).color,
          isSameColorAs(expected.text),
        );
        final icon = expected.icon;
        if (icon != null) {
          expect(iconColorOf(tester), isSameColorAs(icon));
        }
      });
    }

    testWidgets('draws the state icon of the strong accent: a square, an '
        'outside ring, and an inverse check', (tester) async {
      await tester.pumpWidget(themedHost(_section()));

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

    testWidgets('draws the brand kind state icon when no kind is set: the '
        'logo in the brand color', (tester) async {
      final pixels = await pixelsOnPage(
        tester,
        themedHost(
          const StratumEmptyStateSection(
            title: _title,
            description: _description,
          ),
        ),
      );

      expect(
        pixels.strongestIn(tester.getRect(_logo)),
        isPaintedAs(fakeTheme.color.icon.color.brand),
      );
    });

    for (final accent in _accents) {
      for (final size in _sizes) {
        testWidgets('draws each size step: ${accent.name} ${size.name}', (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(_section(accent: accent, size: size)),
          );

          final graphic = tester.getRect(_graphicOf(accent, size));
          final title = tester.getRect(find.text(_title));
          final description = tester.getRect(find.text(_description));
          final inset = accent == StratumEmptyStateSectionAccent.light ? 0 : 2;
          expect(graphic.size, Size.square(_iconSide(accent, size)));
          expect(title.left - inset - graphic.right, _gap(accent, size));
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

    for (final (size, minWidth) in [
      (WidgetSize.large, 280.0),
      (WidgetSize.medium, 216.0),
      (WidgetSize.small, 216.0),
    ]) {
      testWidgets('draws the least width of each size: ${size.name}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_section(size: size, customWidth: 100)),
        );

        expect(tester.getSize(_subject).width, minWidth);
      });
    }

    for (final accent in _accents) {
      for (final size in _sizes) {
        testWidgets('wraps the text under the graphic at the least width: '
            '${accent.name} ${size.name}', (tester) async {
          final width = _leastWidth(size);
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: width,
                child: _section(accent: accent, size: size),
              ),
            ),
          );

          final graphic = tester.getRect(_graphicOf(accent, size));
          final title = tester.getRect(find.text(_title));
          final inset = accent == StratumEmptyStateSectionAccent.light ? 0 : 2;
          expect(title.top - graphic.bottom, _gap(accent, size));
          expect(title.width, width - 2 * inset);
          expect(graphic.left, tester.getRect(_subject).left);
        });
      }
    }

    for (final layout in _layouts) {
      testWidgets("takes its parent's width and adds height for longer text: "
          '${layout.name}', (tester) async {
        final width = layout.width;
        Widget inParent(String description) => themedHost(
          SizedBox(
            width: width,
            child: _section(description: description, center: layout.center),
          ),
        );

        await tester.pumpWidget(inParent(_description));
        final short = tester.getSize(_subject);
        await tester.pumpWidget(inParent(_description * 6));
        final long = tester.getSize(_subject);

        expect(short.width, width);
        expect(long.width, width);
        expect(long.height, greaterThan(short.height));
        await tester.pumpWidget(inParent(_description));
        final graphic = tester.getRect(
          _graphicOf(StratumEmptyStateSectionAccent.strong, WidgetSize.large),
        );
        final title = tester.getRect(find.text(_title));
        if (layout.isBeside) expect(title.left, greaterThan(graphic.right));
      });
    }

    testWidgets('a custom height is a minimum: it raises the section above '
        'its content, and longer text grows it past the height', (
      tester,
    ) async {
      Widget section({double? height, String description = _description}) =>
          themedHost(
            SizedBox(
              width: 320,
              child: _section(
                size: WidgetSize.small,
                customHeight: height,
                description: description,
              ),
            ),
          );

      await tester.pumpWidget(section());
      final content = tester.getSize(_subject).height;
      await tester.pumpWidget(section(height: content + 80));
      expect(tester.getSize(_subject).height, content + 80);

      await tester.pumpWidget(
        section(height: content + 80, description: _description * 12),
      );
      expect(tester.getSize(_subject).height, greaterThan(content + 80));
    });

    testWidgets('draws the centered layout: the icon above the text, both '
        'centered', (tester) async {
      await tester.pumpWidget(themedHost(_section(center: true)));

      final box = tester.getRect(_subject);
      final graphic = tester.getRect(_stateIcon);
      final title = tester.getRect(find.text(_title));
      expect(graphic.center.dx, box.center.dx);
      expect(title.center.dx, box.center.dx);
      expect(title.top - graphic.bottom, 24);
      expect(
        tester.widget<Text>(find.text(_title)).textAlign,
        TextAlign.center,
      );
      expect(
        tester.widget<Text>(find.text(_description)).textAlign,
        TextAlign.center,
      );
    });

    testWidgets('draws the start layout: the icon before the text, both at '
        'the start edge', (tester) async {
      await tester.pumpWidget(
        themedHost(SizedBox(width: 400, child: _section())),
      );

      final box = tester.getRect(_subject);
      final graphic = tester.getRect(_stateIcon);
      expect(graphic.left, box.left);
      expect(graphic.top, box.top);
      expect(tester.getRect(find.text(_title)).top, box.top);
      expect(tester.widget<Text>(find.text(_title)).textAlign, TextAlign.start);
    });

    testWidgets('mirrors under right-to-left text: the icon sits at the '
        'right edge', (tester) async {
      await tester.pumpWidget(
        themedHost(_section(), textDirection: TextDirection.rtl),
      );

      expect(tester.getRect(_stateIcon).right, tester.getRect(_subject).right);
    });
  });

  group('graphic', () {
    for (final accent in _accents) {
      for (final size in _sizes) {
        testWidgets('draws the graphic of each accent and size: '
            '${accent.name} ${size.name}', (tester) async {
          await tester.pumpWidget(
            themedHost(_section(accent: accent, size: size)),
          );

          for (final graphic in _Graphic.values) {
            expect(
              _finderOf(graphic),
              graphic == _graphicKind(accent, size)
                  ? findsOneWidget
                  : findsNothing,
              reason: graphic.name,
            );
          }
        });
      }
    }
  });

  group('logo part', () {
    final themeWithLogo = fakeTheme.copyWith(
      assets: StratumAssetTokens.fromMap({
        'logo': const StratumThemeAsset(
          kind: StratumAssetKind.svg,
          path: 'themes/app/logo.svg',
        ),
      }),
    );
    const mark = SizedBox.square(key: ValueKey('brand-mark'), dimension: 24);
    final places = [
      for (final size in _sizes) (StratumEmptyStateSectionAccent.medium, size),
      (StratumEmptyStateSectionAccent.strong, WidgetSize.small),
    ];

    for (final (accent, size) in places) {
      testWidgets("shows the theme's logo in the standalone logo part, else "
          'the Figma Logo, and a passed mark wins: ${accent.name} '
          '${size.name}', (tester) async {
        await tester.pumpWidget(
          themedHost(_section(accent: accent, size: size)),
        );
        expect(_logo, findsOneWidget);

        await tester.pumpWidget(
          themedHost(
            _section(accent: accent, size: size),
            theme: themeWithLogo,
          ),
        );
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(find.byType(StratumThemeAssetView), findsOneWidget);

        await tester.pumpWidget(
          themedHost(
            _section(accent: accent, size: size, brandMark: mark),
            theme: themeWithLogo,
          ),
        );
        expect(find.byKey(const ValueKey('brand-mark')), findsOneWidget);
        expect(find.byType(StratumThemeAssetView), findsNothing);
        expect(_logo, findsNothing);
      });
    }

    for (final (accent, size, color) in [
      (
        StratumEmptyStateSectionAccent.strong,
        WidgetSize.small,
        fakeTheme.color.icon.color.brand,
      ),
      (
        StratumEmptyStateSectionAccent.medium,
        WidgetSize.medium,
        fakeTheme.color.icon.defaults.secondary,
      ),
    ]) {
      testWidgets('draws the standalone placeholder logo in the full '
          "accent's token: ${accent.name}", (tester) async {
        final pixels = await pixelsOnPage(
          tester,
          themedHost(_section(accent: accent, size: size)),
        );

        expect(pixels.strongestIn(tester.getRect(_logo)), isPaintedAs(color));
      });
    }

    testWidgets("keeps the theme's logo and a passed mark untinted in the "
        'standalone logo part', (tester) async {
      const accent = StratumEmptyStateSectionAccent.medium;
      await tester.pumpWidget(
        themedHost(_section(accent: accent), theme: themeWithLogo),
      );
      expect(
        find.ancestor(
          of: find.byType(SvgPicture),
          matching: find.byType(ColorFiltered),
        ),
        findsNothing,
      );

      await tester.pumpWidget(
        themedHost(
          _section(accent: accent, brandMark: mark),
          theme: themeWithLogo,
        ),
      );
      expect(
        find.ancestor(
          of: find.byKey(const ValueKey('brand-mark')),
          matching: find.byType(ColorFiltered),
        ),
        findsNothing,
      );
    });

    testWidgets('keeps the logo, not a state icon, wherever the state icon '
        'does not show', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _section(
            accent: StratumEmptyStateSectionAccent.medium,
            stateKind: StratumStateKind.negative,
          ),
        ),
      );

      expect(_stateIcon, findsNothing);
      expect(_logo, findsOneWidget);
    });
  });

  group('StratumEmptyStateSection accessibility gate', () {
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
            'light' => accent != StratumEmptyStateSectionAccent.strong,
            'dark' => accent == StratumEmptyStateSectionAccent.light,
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

    for (final accent in _accents) {
      for (final size in _sizes) {
        for (final kind in StratumStateKind.values) {
          testWidgets('screen reader: the title is a heading, then the '
              'description, graphic hidden: ${accent.name} ${size.name} '
              '${kind.name}', (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              themedHost(
                _section(
                  accent: accent,
                  size: size,
                  stateKind: kind,
                  brandMark: const Icon(
                    PhosphorIconsRegular.heart,
                    semanticLabel: 'Brand mark',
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
            expect(find.bySemanticsLabel('Brand mark'), findsNothing);
            expect(find.bySemanticsLabel('Stratum logo'), findsNothing);
            handle.dispose();
          });
        }
      }
    }

    testWidgets('text scale: twice the text size wraps the text and shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_section(size: WidgetSize.small)),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    for (final size in _sizes) {
      for (final layout in _layouts) {
        testWidgets('text scale: a long description at twice the text size '
            'shows no overflow: ${size.name} '
            '${layout.name}', (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: themedHost(
                SingleChildScrollView(
                  child: SizedBox(
                    width: layout.width,
                    child: _section(
                      size: size,
                      center: layout.center,
                      description: _description * 6,
                    ),
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          if (layout.isBeside) {
            final graphic = tester.getRect(
              _graphicOf(StratumEmptyStateSectionAccent.strong, size),
            );
            final title = tester.getRect(find.text(_title));
            // Beside the large icon the text column wraps so far that the
            // row would stand taller than the stack, so it stacks.
            if (size == WidgetSize.large) {
              expect(title.top, greaterThan(graphic.bottom));
            } else {
              expect(title.left, greaterThan(graphic.right));
            }
          }
        });
      }
    }

    for (final size in _sizes) {
      testWidgets('wraps the text under the graphic at text scale 2 with no '
          'overflow: ${size.name}', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SingleChildScrollView(
                child: SizedBox(
                  width: _leastWidth(size),
                  child: _section(size: size),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final graphic = tester.getRect(
          _graphicOf(StratumEmptyStateSectionAccent.strong, size),
        );
        expect(
          tester.getRect(find.text(_title)).top,
          greaterThan(graphic.bottom),
        );
      });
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
                  customHeight: 120,
                  description: _description * 6,
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, greaterThan(120));
    });

    testWidgets('color-only meaning: the state icon draws a check under high '
        'contrast', (tester) async {
      await tester.pumpWidget(highContrastHost(_section()));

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
    'StratumEmptyStateSection a11y gate, set colors win over the theme',
    () {
      const title = Color(0xFF111111);
      const description = Color(0xFF222222);
      const icon = Color(0xFF333333);
      final themed = _expectedColors(StratumEmptyStateSectionAccent.light);

      Widget section(StratumEmptyStateSectionCustomStyle style) => themedHost(
        StratumEmptyStateSection(
          title: _title,
          description: _description,
          accent: StratumEmptyStateSectionAccent.light,
          customStyle: style,
        ),
      );

      testWidgets('custom style: a set title color shows and the description '
          'and icon keep the theme look', (tester) async {
        await tester.pumpWidget(
          section(const StratumEmptyStateSectionCustomStyle(titleColor: title)),
        );

        expect(textStyleOf(tester, _title).color, isSameColorAs(title));
        expect(
          textStyleOf(tester, _description).color,
          isSameColorAs(themed.text),
        );
        expect(iconColorOf(tester), isSameColorAs(themed.icon!));
      });

      testWidgets('custom style: a description and an icon color each show and '
          'the title keeps the theme look', (tester) async {
        await tester.pumpWidget(
          section(
            const StratumEmptyStateSectionCustomStyle(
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
