import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';

/// The default theme's `radius.xs`, `radius.sm`, and `radius.md`.
const double _radiusXs = 6;
const double _radiusSm = 8;
const double _radiusMd = 10;

const IconData _regularGlyph = PhosphorIconsRegular.gear;
const IconData _filledGlyph = PhosphorIconsFill.gear;

const List<StratumIconStyle> _tileStyles = [
  StratumIconStyle.subtle,
  StratumIconStyle.filled,
];

Widget _icon({
  StratumIconStyle style = StratumIconStyle.ghost,
  WidgetSize? size,
  IconData? filled = _filledGlyph,
  StratumIconMetrics? metrics,
}) => StratumIcon.decorative(
  content: StratumIconContent.icon(_regularGlyph, filled: filled),
  style: style,
  size: size,
  metrics: metrics,
);

Finder get _subject => find.byType(StratumIcon);

Icon _glyph(WidgetTester tester) => tester.widget<Icon>(
  find.descendant(of: _subject, matching: find.byType(Icon)),
);

/// The box's fill, from the background decoration it paints.
Color? _fill(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .single
    .color;

/// The box's radius, from the same decoration.
BorderRadiusGeometry? _radius(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .single
    .borderRadius;

/// The box's border, from the foreground decoration it paints.
Border? _border(WidgetTester tester) =>
    tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: _subject,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .single
            .border
        as Border?;

EdgeInsetsGeometry? _padding(WidgetTester tester) => tester
    .widget<Padding>(
      find.descendant(of: _subject, matching: find.byType(Padding)).first,
    )
    .padding;

Widget _emojiIcon(
  String emoji, {
  StratumIconStyle style = StratumIconStyle.ghost,
  WidgetSize? size,
}) => StratumIcon.decorative(
  content: StratumIconContent.emoji(emoji),
  style: style,
  size: size,
);

Widget _avatarIcon({
  StratumIconStyle style = StratumIconStyle.ghost,
  WidgetSize? size,
  String initials = 'TH',
  StratumBadgeColor color = StratumBadgeColor.blue,
}) => StratumIcon.decorative(
  content: StratumIconContent.avatar(initials: initials, color: color),
  style: style,
  size: size,
);

/// The box fill; null when the box paints no background decoration.
Color? _fillOrNull(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .firstOrNull
    ?.color;

/// The box border; null when the box paints no border decoration.
Border? _borderOrNull(WidgetTester tester) =>
    tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: _subject,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .firstOrNull
            ?.border
        as Border?;

Finder get _emojiTextFinder =>
    find.descendant(of: _subject, matching: find.byType(Text));

Text _emojiText(WidgetTester tester) => tester.widget<Text>(_emojiTextFinder);

/// The mirroring transforms in [of]'s subtree: those that scale x by -1.
Iterable<Transform> _mirrors(Finder of) => find
    .descendant(of: of, matching: find.byType(Transform))
    .evaluate()
    .map((element) => element.widget as Transform)
    .where((transform) => transform.transform.storage[0] < 0);

Widget _rtl(Widget child) =>
    themedHost(child, textDirection: TextDirection.rtl);

void main() {
  final colors = fakeTheme.color;

  group('StratumIcon glyph', () {
    for (final size in StratumIconMetrics.drawnSteps) {
      final metrics = StratumIconMetrics.of(size);

      testWidgets(
        'a ghost glyph fills the box at each step in the primary icon token '
        '($size)',
        (tester) async {
          await tester.pumpWidget(themedHost(_icon(size: size)));

          expect(tester.getSize(_subject), Size.square(metrics.side));
          final glyph = _glyph(tester);
          expect(glyph.icon, _regularGlyph);
          expect(glyph.size, metrics.side);
          expect(glyph.color, colors.icon.defaults.primary);
        },
      );

      for (final style in _tileStyles) {
        testWidgets(
          'a subtle or filled glyph draws the filled glyph at the inner '
          'size on the styled box ($size, $style)',
          (tester) async {
            await tester.pumpWidget(
              themedHost(_icon(style: style, size: size)),
            );

            final isFilled = style == StratumIconStyle.filled;
            expect(tester.getSize(_subject), Size.square(metrics.side));
            final glyph = _glyph(tester);
            expect(glyph.icon, _filledGlyph);
            expect(glyph.size, metrics.tileGlyph);
            expect(
              glyph.color,
              isFilled
                  ? colors.icon.defaults.primaryOnColor
                  : colors.text.color.brand,
            );
            expect(
              _fill(tester),
              isFilled
                  ? colors.background.color.brand
                  : colors.background.subtle.brand,
            );
            final border = _border(tester)!;
            expect(border.top.width, 1);
            expect(border.top.color, colors.border.control.shaded);
            expect(
              _radius(tester),
              BorderRadius.circular(switch (size) {
                WidgetSize.small => _radiusXs,
                WidgetSize.medium || WidgetSize.large => _radiusSm,
                _ => _radiusMd,
              }),
            );
            expect(
              _padding(tester),
              EdgeInsetsDirectional.all(metrics.padding),
            );
          },
        );
      }
    }

    testWidgets(
      'a subtle or filled glyph falls back to the icon glyph when filled is '
      'null',
      (tester) async {
        for (final style in _tileStyles) {
          await tester.pumpWidget(
            themedHost(_icon(style: style, filled: null)),
          );

          expect(_glyph(tester).icon, _regularGlyph);
        }
      },
    );

    testWidgets("a null size follows the theme's defaultWidgetSize", (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_icon()));
      expect(tester.getSize(_subject), const Size.square(24));

      final large = fakeTheme.copyWith(
        defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.large),
      );
      await tester.pumpWidget(themedHost(_icon(), theme: large));
      expect(tester.getSize(_subject), const Size.square(32));
    });

    testWidgets(
      'extraTiny and tiny render the small box and extraHuge the huge box',
      (tester) async {
        final drawn = <(double, BorderRadiusGeometry?)>[];
        for (final size in [
          WidgetSize.extraTiny,
          WidgetSize.tiny,
          WidgetSize.extraHuge,
        ]) {
          await tester.pumpWidget(
            themedHost(_icon(style: StratumIconStyle.filled, size: size)),
          );
          drawn.add((tester.getSize(_subject).width, _radius(tester)));
        }

        expect(drawn, [
          (16, BorderRadius.circular(_radiusXs)),
          (16, BorderRadius.circular(_radiusXs)),
          (40, BorderRadius.circular(_radiusMd)),
        ]);
      },
    );

    testWidgets('an own metrics replaces the step lengths', (tester) async {
      final own = StratumIconMetrics.of(WidgetSize.medium)
          .copyWith(side: 30, padding: 6);
      await tester.pumpWidget(
        themedHost(_icon(style: StratumIconStyle.filled, metrics: own)),
      );

      expect(tester.getSize(_subject), const Size.square(30));
      expect(_padding(tester), const EdgeInsetsDirectional.all(6));
    });
  });

  group('StratumIcon emoji', () {
    for (final size in StratumIconMetrics.drawnSteps) {
      final metrics = StratumIconMetrics.of(size);

      testWidgets(
        'an emoji draws in its native palette at the ghost text size of each '
        'step ($size)',
        (tester) async {
          await tester.pumpWidget(themedHost(_emojiIcon('😀', size: size)));

          expect(tester.getSize(_subject), Size.square(metrics.side));
          final text = _emojiText(tester);
          expect(text.data, '😀');
          expect(text.style?.fontSize, metrics.ghostEmoji);
          expect(text.style?.fontWeight, FontWeight.w600);
          expect(text.style?.color, const Color(0xFF000000));
          expect(text.textScaler, TextScaler.noScaling);
          expect(text.textAlign, TextAlign.center);
          expect(text.style?.height, 1);
          expect(text.style?.fontFamily, 'Apple Color Emoji');
          expect(text.style?.fontFamilyFallback, [
            'Noto Color Emoji',
            'Segoe UI Emoji',
          ]);
          expect(_fillOrNull(tester), isNull);
          expect(
            find.descendant(of: _subject, matching: find.byType(Padding)),
            findsNothing,
          );
          expect(_borderOrNull(tester), isNull);
        },
      );

      for (final style in _tileStyles) {
        testWidgets(
          'an emoji on a subtle or filled box draws at the inner text size of '
          'each step ($size, $style)',
          (tester) async {
            await tester.pumpWidget(
              themedHost(_emojiIcon('😀', style: style, size: size)),
            );

            final isFilled = style == StratumIconStyle.filled;
            expect(tester.getSize(_subject), Size.square(metrics.side));
            expect(_emojiText(tester).style?.fontSize, metrics.tileEmoji);
            expect(
              _fill(tester),
              isFilled
                  ? colors.background.color.brand
                  : colors.background.subtle.brand,
            );
            final border = _border(tester)!;
            expect(border.top.width, 1);
            expect(border.top.color, colors.border.control.shaded);
            expect(
              _radius(tester),
              BorderRadius.circular(switch (size) {
                WidgetSize.small => _radiusXs,
                WidgetSize.medium || WidgetSize.large => _radiusSm,
                _ => _radiusMd,
              }),
            );
            expect(
              _padding(tester),
              EdgeInsetsDirectional.all(metrics.padding),
            );
          },
        );
      }
    }

    testWidgets('an emoji wider than the inner box scales down into it with no '
        'exception', (tester) async {
      final metrics = StratumIconMetrics.of(WidgetSize.medium);
      await tester.pumpWidget(
        themedHost(
          _emojiIcon(
            '😀😀😀😀😀😀',
            style: StratumIconStyle.filled,
            size: WidgetSize.medium,
          ),
        ),
      );

      final inner = metrics.side - 2 * metrics.padding;
      final laidOut = tester.getSize(_emojiTextFinder).width;
      final drawn =
          tester.getTopRight(_emojiTextFinder).dx -
          tester.getTopLeft(_emojiTextFinder).dx;
      expect(laidOut, greaterThan(inner));
      expect(drawn, lessThanOrEqualTo(inner + 0.01));
      expect(find.byType(FittedBox), findsOneWidget);
      expect(_emojiText(tester).maxLines, 1);
      expect(_emojiText(tester).softWrap, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a multi-code-point emoji draws with no exception', (
      tester,
    ) async {
      const family = '👨‍👩‍👧‍👦';
      await tester.pumpWidget(themedHost(_emojiIcon(family)));

      expect(_emojiText(tester).data, family);
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumIcon avatar', () {
    StratumSquaredAvatar avatar(WidgetTester tester) =>
        tester.widget<StratumSquaredAvatar>(
          find.descendant(
            of: _subject,
            matching: find.byType(StratumSquaredAvatar),
          ),
        );

    testWidgets(
      'avatar content nests a subtle squared avatar under ghost and subtle',
      (tester) async {
        for (final style in [StratumIconStyle.ghost, StratumIconStyle.subtle]) {
          await tester.pumpWidget(
            themedHost(_avatarIcon(style: style, initials: 'TH')),
          );

          expect(avatar(tester).style, StratumAvatarStyle.subtle);
          expect(avatar(tester).initials, 'TH');
        }
      },
    );

    testWidgets('avatar content nests a filled squared avatar under filled', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_avatarIcon(style: StratumIconStyle.filled)),
      );

      expect(avatar(tester).style, StratumAvatarStyle.filled);
    });

    testWidgets(
      'avatar content color defaults to blue and takes a given badge color',
      (tester) async {
        await tester.pumpWidget(themedHost(_avatarIcon()));
        expect(avatar(tester).badgeColor, StratumBadgeColor.blue);

        await tester.pumpWidget(
          themedHost(_avatarIcon(color: StratumBadgeColor.red)),
        );
        expect(avatar(tester).badgeColor, StratumBadgeColor.red);
      },
    );

    testWidgets('avatar content matches the box side at each step', (
      tester,
    ) async {
      for (final size in StratumIconMetrics.drawnSteps) {
        final side = StratumIconMetrics.of(size).side;
        await tester.pumpWidget(themedHost(_avatarIcon(size: size)));

        expect(tester.getSize(_subject), Size.square(side));
        expect(avatar(tester).metrics?.side, side);
        expect(
          tester.getSize(find.byType(StratumSquaredAvatar)),
          Size.square(side),
        );
      }
    });

    testWidgets(
      'avatar content under subtle and filled paints no box fill, border, or '
      "padding of the tile's own",
      (tester) async {
        for (final style in _tileStyles) {
          await tester.pumpWidget(themedHost(_avatarIcon(style: style)));

          final own = find.descendant(
            of: _subject,
            matching: find.ancestor(
              of: find.byType(StratumSquaredAvatar),
              matching: find.byType(DecoratedBox),
            ),
          );
          for (final box in tester.widgetList<DecoratedBox>(own)) {
            expect(
              box.decoration,
              isNot(
                isA<StyleDecoration>().having(
                  (d) => d.color,
                  'color',
                  isNotNull,
                ),
              ),
            );
            if (box.decoration case final BoxDecoration decoration) {
              expect(decoration.border, isNull);
            }
          }
          expect(
            find.descendant(
              of: _subject,
              matching: find.ancestor(
                of: find.byType(StratumSquaredAvatar),
                matching: find.byType(Padding),
              ),
            ),
            findsNothing,
          );
        }
      },
    );

    testWidgets('avatar content takes the avatar corner radius of each step', (
      tester,
    ) async {
      final radii = <BorderRadiusGeometry?>[];
      for (final size in StratumIconMetrics.drawnSteps) {
        await tester.pumpWidget(themedHost(_avatarIcon(size: size)));
        radii.add(
          tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(StratumSquaredAvatar),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => box.decoration)
              .whereType<StyleDecoration>()
              .first
              .borderRadius,
        );
      }

      expect(radii, [
        BorderRadius.circular(_radiusXs),
        BorderRadius.circular(_radiusSm),
        BorderRadius.circular(_radiusMd),
        BorderRadius.circular(_radiusMd),
      ]);
    });

    testWidgets('avatar content draws the initials Figma draws at each step', (
      tester,
    ) async {
      double initialsSize() => tester
          .widget<Text>(
            find.descendant(
              of: find.byType(StratumSquaredAvatar),
              matching: find.byType(Text),
            ),
          )
          .style!
          .fontSize!;

      final tileSizes = <double>[];
      for (final size in StratumIconMetrics.drawnSteps) {
        await tester.pumpWidget(themedHost(_avatarIcon(size: size)));
        tileSizes.add(initialsSize());
      }

      // The avatar step whose initials style Figma binds to each tile step.
      final avatarSizes = <double>[];
      for (final size in [
        WidgetSize.tiny,
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        await tester.pumpWidget(
          themedHost(
            StratumSquaredAvatar.decorative(initials: 'T', size: size),
          ),
        );
        avatarSizes.add(initialsSize());
      }

      expect(tileSizes, avatarSizes);
      expect(avatarSizes.last, greaterThan(avatarSizes[2]));
    });

    testWidgets('avatar initials at the small step show one grapheme', (
      tester,
    ) async {
      const flag = '\u{1F1F9}\u{1F1ED}';
      for (final size in [
        WidgetSize.small,
        WidgetSize.tiny,
        WidgetSize.extraTiny,
      ]) {
        for (final (given, shown) in [
          ('TH', 'T'),
          (flag, flag),
          ('กี้ส', 'กี้'),
        ]) {
          await tester.pumpWidget(
            themedHost(_avatarIcon(initials: given, size: size)),
          );
          expect(avatar(tester).initials, shown);
        }
      }

      await tester.pumpWidget(
        themedHost(_avatarIcon(initials: 'TH', size: WidgetSize.medium)),
      );
      expect(avatar(tester).initials, 'TH');
    });
  });

  group('StratumIcon avatar code', () {
    test('a release build keeps empty initials as given at the small step', () {
      expect(StratumIcon.smallStepInitials(''), '');
      expect(StratumIcon.smallStepInitials('TH'), 'T');
    });
  });

  group('StratumIcon box side', () {
    final box = find
        .descendant(of: _subject, matching: find.byType(ContainerLayout))
        .first;

    testWidgets(
      'the box keeps its step side in a tight parent and a stretching row',
      (tester) async {
        final side = StratumIconMetrics.of(WidgetSize.medium).side;
        for (final content in [
          const StratumIconContent.icon(_regularGlyph),
          const StratumIconContent.emoji('😀'),
          const StratumIconContent.avatar(initials: 'TH'),
        ]) {
          final icon = StratumIcon.decorative(
            content: content,
            style: StratumIconStyle.subtle,
            size: WidgetSize.medium,
          );
          await tester.pumpWidget(
            themedHost(SizedBox(width: 80, height: 80, child: icon)),
          );
          expect(tester.getSize(box), Size.square(side));

          await tester.pumpWidget(
            themedHost(
              SizedBox(
                height: 80,
                child: RowLayout(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [icon],
                ),
              ),
            ),
          );
          expect(tester.getSize(box), Size.square(side));
        }
      },
    );
  });

  group('StratumIcon custom size', () {
    Finder inner(Type type) =>
        find.descendant(of: _subject, matching: find.byType(type));

    Widget sized(
      StratumIconContent content,
      StratumIconStyle style,
      double side,
    ) => StratumIcon.decorative(
      content: content,
      style: style,
      customSize: side,
    );

    testWidgets(
      'a custom size squares the box and scales the ghost glyph and avatar '
      'with it',
      (tester) async {
        for (final side in [20.0, 36.0]) {
          await tester.pumpWidget(
            themedHost(
              sized(
                const StratumIconContent.icon(_regularGlyph),
                StratumIconStyle.ghost,
                side,
              ),
            ),
          );
          expect(tester.getSize(_subject), Size.square(side));
          expect(_glyph(tester).size, side);

          await tester.pumpWidget(
            themedHost(
              sized(
                const StratumIconContent.avatar(initials: 'TH'),
                StratumIconStyle.subtle,
                side,
              ),
            ),
          );
          expect(tester.getSize(_subject), Size.square(side));
          expect(
            tester.getSize(inner(StratumSquaredAvatar)),
            Size.square(side),
          );
        }
      },
    );

    testWidgets(
      'a custom size draws the subtle or filled glyph and the emoji at the '
      'largest step that fits, centered',
      (tester) async {
        final cases = [
          (36.0, StratumIconMetrics.of(WidgetSize.large)),
          (20.0, StratumIconMetrics.of(WidgetSize.small)),
          (10.0, StratumIconMetrics.of(WidgetSize.small)),
        ];
        for (final (side, step) in cases) {
          await tester.pumpWidget(
            themedHost(
              sized(
                const StratumIconContent.icon(
                  _regularGlyph,
                  filled: _filledGlyph,
                ),
                StratumIconStyle.filled,
                side,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$side');
          expect(tester.getSize(_subject), Size.square(side));
          expect(_glyph(tester).size, step.tileGlyph, reason: '$side');
          expect(
            tester.getCenter(find.byType(Icon)),
            tester.getCenter(_subject),
          );

          await tester.pumpWidget(
            themedHost(
              sized(
                const StratumIconContent.emoji('😀'),
                StratumIconStyle.ghost,
                side,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$side');
          expect(_emojiText(tester).style?.fontSize, step.ghostEmoji);
          expect(
            tester.getCenter(find.byType(Text)),
            tester.getCenter(_subject),
          );
        }
      },
    );
    testWidgets('a custom size wins over the size step', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumIcon.decorative(
            content: StratumIconContent.icon(
              _regularGlyph,
              filled: _filledGlyph,
            ),
            style: StratumIconStyle.filled,
            size: WidgetSize.huge,
            customSize: 20,
          ),
        ),
      );

      final small = StratumIconMetrics.of(WidgetSize.small);
      expect(
        tester.getSize(find.byType(ContainerLayout).first),
        const Size.square(20),
      );
      expect(_glyph(tester).size, small.tileGlyph);
      expect(_padding(tester), EdgeInsetsDirectional.all(small.padding));
    });

    testWidgets('a custom size wins over an own metrics side', (tester) async {
      final own = StratumIconMetrics.of(WidgetSize.small)
          .copyWith(tileGlyph: 10);
      await tester.pumpWidget(
        themedHost(
          StratumIcon.decorative(
            content: const StratumIconContent.icon(
              _regularGlyph,
              filled: _filledGlyph,
            ),
            style: StratumIconStyle.filled,
            customSize: 36,
            metrics: own,
          ),
        ),
      );

      expect(tester.getSize(_subject), const Size.square(36));
      expect(_glyph(tester).size, 10);
    });

    testWidgets(
      'a tile emoji at a custom size takes the largest step tile emoji',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            sized(
              const StratumIconContent.emoji('😀'),
              StratumIconStyle.filled,
              36,
            ),
          ),
        );

        expect(
          _emojiText(tester).style?.fontSize,
          StratumIconMetrics.of(WidgetSize.large).tileEmoji,
        );
      },
    );

    testWidgets(
      'an avatar at a small custom size shows one grapheme and draws at 10 '
      'with no exception',
      (tester) async {
        for (final side in [20.0, 10.0]) {
          await tester.pumpWidget(
            themedHost(
              sized(
                const StratumIconContent.avatar(initials: 'TH'),
                StratumIconStyle.subtle,
                side,
              ),
            ),
          );

          expect(tester.takeException(), isNull, reason: '$side');
          expect(
            tester
                .widget<StratumSquaredAvatar>(inner(StratumSquaredAvatar))
                .initials,
            'T',
          );
        }
      },
    );
  });

  group('StratumIcon right-to-left', () {
    testWidgets(
      'under right-to-left text a direction-matching glyph is drawn flipped '
      'and a plain one is not',
      (tester) async {
        for (final style in StratumIconStyle.values) {
          await tester.pumpWidget(
            _rtl(
              StratumIcon.decorative(
                content: const StratumIconContent.icon(
                  PhosphorIconsRegular.arrowLeft,
                ),
                style: style,
              ),
            ),
          );

          final glyph = find.descendant(
            of: _subject,
            matching: find.byType(Icon),
          );
          expect(_mirrors(glyph), hasLength(1), reason: '${style.name} arrow');
          // The tile around the glyph never flips; only the glyph does.
          expect(_mirrors(_subject), hasLength(1), reason: style.name);

          await tester.pumpWidget(
            _rtl(
              StratumIcon.decorative(
                content: const StratumIconContent.icon(
                  PhosphorIconsRegular.bell,
                ),
                style: style,
              ),
            ),
          );

          expect(_mirrors(_subject), isEmpty, reason: '${style.name} bell');
        }
      },
    );

    testWidgets('a direction-matching glyph is not flipped under left-to-right '
        'text', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumIcon.decorative(
            content: StratumIconContent.icon(PhosphorIconsRegular.arrowLeft),
          ),
        ),
      );

      expect(_mirrors(_subject), isEmpty);
    });

    testWidgets(
      'under right-to-left text an emoji and an avatar draw unflipped',
      (tester) async {
        for (final style in StratumIconStyle.values) {
          await tester.pumpWidget(_rtl(_emojiIcon('🎉', style: style)));
          expect(_mirrors(_subject), isEmpty, reason: 'emoji ${style.name}');

          await tester.pumpWidget(_rtl(_avatarIcon(style: style)));
          expect(_mirrors(_subject), isEmpty, reason: 'avatar ${style.name}');
        }
      },
    );
  });
}
