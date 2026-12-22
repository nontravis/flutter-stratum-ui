import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/squared_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const _glyph = StratumIconContent.icon(
  PhosphorIconsRegular.gear,
  filled: PhosphorIconsFill.gear,
);

const List<(String, StratumIconContent)> _contents = [
  ('glyph', _glyph),
  ('emoji', StratumIconContent.emoji('🎉')),
  ('square avatar', StratumIconContent.squareAvatar(initials: 'TH')),
  ('circle avatar', StratumIconContent.circleAvatar(initials: 'TH')),
];

const _custom = Color(0xFF102030);
const _customRadius = BorderRadius.all(Radius.circular(3));

StratumThemeData get _light => defaultThemeSet.light;

Widget _widget({
  StratumIconStyle style = StratumIconStyle.filled,
  StratumIconCustomStyle? customStyle,
}) => StratumIcon(
  content: _glyph,
  label: 'Settings',
  style: style,
  customStyle: customStyle,
);

Finder get _subject => find.byType(StratumIcon);

/// The tile's box, whose nearest semantics node is the tile's own.
Finder get _tileBox =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

Color? _glyphColor(WidgetTester tester) => tester
    .widget<Icon>(find.descendant(of: _subject, matching: find.byType(Icon)))
    .color;

StyleDecoration _background(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .single;

Color _borderColor(WidgetTester tester) =>
    (tester
                .widgetList<DecoratedBox>(
                  find.descendant(
                    of: _subject,
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .map((box) => box.decoration)
                .whereType<BoxDecoration>()
                .single
                .border!
            as Border)
        .top
        .color;

/// The contrast ratio of [a] over [b], both opaque after blending on [page].
double _ratio(Color a, Color b, Color page) {
  final back = Color.alphaBlend(b, page);
  final front = Color.alphaBlend(a, back);
  final lighter = front.computeLuminance() > back.computeLuminance()
      ? front
      : back;
  final darker = identical(lighter, front) ? back : front;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

/// The smallest contrast of a non-text mark, in the WCAG 2.2 ratio.
const double _minMarkContrast = 3;

/// [child] on the page background of [theme], else the light theme.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? _light;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// How many semantics nodes sit below [node].
int _descendants(SemanticsNode node) {
  var count = 0;
  node.visitChildren((child) {
    count += 1 + _descendants(child);
    return true;
  });
  return count;
}

void main() {
  group('StratumIcon accessibility gate', () {
    for (final (name, content) in _contents) {
      testWidgets(
        'screen reader: the $name tile reads as one image named by its label',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              StratumIcon(content: content, label: 'Settings'),
              theme: _light,
            ),
          );

          final node = tester.getSemantics(_tileBox);
          expect(node, matchesSemantics(label: 'Settings', isImage: true));
          expect(_descendants(node), 0);
          handle.dispose();
        },
      );

      testWidgets('screen reader: the decorative $name tile adds no node', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(StratumIcon.decorative(content: content), theme: _light),
        );

        final root = tester.getSemantics(_tileBox);
        expect(root.label, isEmpty);
        expect(_descendants(root), 0);
        handle.dispose();
      });
    }

    for (final (name, content) in _contents) {
      testWidgets(
        "screen reader: the decorative $name form leaves a merged row's label "
        'unchanged',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              MergeSemantics(
                child: Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    StratumIcon.decorative(content: content),
                    const Text('Settings', textDirection: TextDirection.ltr),
                  ],
                ),
              ),
              theme: _light,
            ),
          );

          final node = tester
              .getSemantics(find.byType(MergeSemantics))
              .getSemanticsData();
          expect(node, matchesSemantics(label: 'Settings'));
          handle.dispose();
        },
      );
    }

    testWidgets(
      'screen reader: the main form in a merged row adds its label once and '
      'the image flag to the row node',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            const MergeSemantics(
              child: Row(
                textDirection: TextDirection.ltr,
                children: [
                  StratumIcon(content: _glyph, label: 'Gear'),
                  Text('Settings', textDirection: TextDirection.ltr),
                ],
              ),
            ),
            theme: _light,
          ),
        );

        final node = tester
            .getSemantics(find.byType(MergeSemantics))
            .getSemanticsData();
        expect(node, matchesSemantics(label: 'Settings\nGear', isImage: true));
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a circle avatar with a picture reads as one image named '
      'by its label, and adds no node in the decorative form',
      (tester) async {
        final handle = tester.ensureSemantics();
        final picture = ReadyPicture(await pictureOf(tester));
        final content = StratumIconContent.circleAvatar(
          initials: 'TH',
          image: picture,
        );
        await tester.pumpWidget(
          themedHost(
            StratumIcon(content: content, label: 'Settings'),
            theme: _light,
          ),
        );
        await tester.pump();

        final node = tester.getSemantics(_tileBox);
        expect(node, matchesSemantics(label: 'Settings', isImage: true));
        expect(_descendants(node), 0);

        await tester.pumpWidget(
          themedHost(StratumIcon.decorative(content: content), theme: _light),
        );
        await tester.pump();

        final root = tester.getSemantics(_tileBox);
        expect(root.label, isEmpty);
        expect(_descendants(root), 0);
        handle.dispose();
      },
    );

    test('an empty label throws an AssertionError mentioning label', () {
      expect(
        () => StratumIcon(content: _glyph, label: ''),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            contains('label'),
          ),
        ),
      );
    });

    testWidgets(
      'text scale: the box, glyph, emoji, and avatar keep their size at '
      'twice the text scale, at a step and at a custom size',
      (tester) async {
        const customStyles = [StratumIconStyle.ghost, StratumIconStyle.filled];
        final cases = [
          for (final style in StratumIconStyle.values) (null, style),
          for (final side in [36.0, 10.0])
            for (final style in customStyles) (side, style),
        ];
        for (final (name, content) in _contents) {
          for (final (customSize, style) in cases) {
            final measured = <List<Object?>>[];
            for (final scale in [1.0, 2.0]) {
              await tester.pumpWidget(
                themedHost(
                  MediaQuery(
                    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                    child: StratumIcon.decorative(
                      content: content,
                      style: style,
                      customSize: customSize,
                    ),
                  ),
                ),
              );
              expect(
                tester.takeException(),
                isNull,
                reason: '$name $style $customSize',
              );
              final inner = find.descendant(
                of: _subject,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Icon ||
                      widget is Text ||
                      widget is StratumSquaredAvatar ||
                      widget is StratumCircleAvatar,
                ),
              );
              measured.add([
                tester.getSize(_subject),
                tester.getSize(inner.first),
              ]);
            }

            expect(
              measured.last,
              measured.first,
              reason: '$name $style $customSize',
            );
          }
        }
      },
    );

    testWidgets('text scale: each step holds its size at twice the text size', (
      tester,
    ) async {
      for (final (name, content) in _contents) {
        for (final step in StratumIconMetrics.drawnSteps) {
          for (final style in StratumIconStyle.values) {
            final measured = <Size>[];
            for (final scale in [1.0, 2.0]) {
              await tester.pumpWidget(
                themedHost(
                  MediaQuery(
                    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                    child: StratumIcon.decorative(
                      content: content,
                      style: style,
                      size: step,
                    ),
                  ),
                ),
              );
              expect(
                tester.takeException(),
                isNull,
                reason: '$name $style $step',
              );
              measured.add(tester.getSize(_subject));
            }

            expect(measured.last, measured.first, reason: '$name $style $step');
            expect(
              measured.first,
              Size.square(StratumIconMetrics.of(step).side),
              reason: '$name $style $step',
            );
          }
        }
      }
    });

    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget()));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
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
          final page = theme.color.background.defaults.normal;
          await tester.pumpWidget(
            _pageHost(_widget(style: StratumIconStyle.ghost), theme: theme),
          );
          expect(
            _ratio(_glyphColor(tester)!, const Color(0x00000000), page),
            greaterThanOrEqualTo(_minMarkContrast),
            reason: 'ghost',
          );
          for (final style in [
            StratumIconStyle.subtle,
            StratumIconStyle.filled,
          ]) {
            await tester.pumpWidget(
              _pageHost(_widget(style: style), theme: theme),
            );
            final ratio = _ratio(
              _glyphColor(tester)!,
              _background(tester).color!,
              page,
            );
            expect(
              ratio,
              greaterThanOrEqualTo(_minMarkContrast),
              reason: '$style',
            );
          }
        }
        handle.dispose();
      },
    );

    testWidgets('theme look: the tile follows the theme', (tester) async {
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = _background(tester).color;
      await tester.pumpWidget(
        _pageHost(_widget(), theme: defaultThemeSet.dark),
      );
      final dark = _background(tester).color;

      expect(light, isNot(dark));
    });

    testWidgets(
      'custom style: background shows and the glyph keeps the theme color',
      (tester) async {
        await tester.pumpWidget(
          _pageHost(
            _widget(
              customStyle: const StratumIconCustomStyle(background: _custom),
            ),
          ),
        );

        expect(_background(tester).color, _custom);
        expect(_glyphColor(tester), _light.color.icon.defaults.primaryOnColor);
      },
    );

    testWidgets(
      'custom style: foreground shows and the fill keeps the theme color',
      (tester) async {
        await tester.pumpWidget(
          _pageHost(
            _widget(
              customStyle: const StratumIconCustomStyle(foreground: _custom),
            ),
          ),
        );

        expect(_glyphColor(tester), _custom);
        expect(_background(tester).color, _light.color.background.color.brand);
      },
    );

    testWidgets(
      'custom style: borderColor shows and the fill keeps the theme color',
      (tester) async {
        await tester.pumpWidget(
          _pageHost(
            _widget(
              customStyle: const StratumIconCustomStyle(borderColor: _custom),
            ),
          ),
        );

        expect(_borderColor(tester), _custom);
        expect(_background(tester).color, _light.color.background.color.brand);
      },
    );

    testWidgets(
      'custom style: radius shows and the border keeps the theme color',
      (tester) async {
        await tester.pumpWidget(
          _pageHost(
            _widget(
              customStyle: const StratumIconCustomStyle(radius: _customRadius),
            ),
          ),
        );

        expect(_background(tester).borderRadius, _customRadius);
        expect(_borderColor(tester), _light.color.border.control.shaded);
      },
    );
  });

  group('StratumIcon interaction', () {
    for (final (name, content) in _contents) {
      testWidgets(
        'the $name tile adds no tap target, focus stop, or hover look of its '
        'own',
        (tester) async {
          var taps = 0;
          await tester.pumpWidget(
            themedHost(
              StratumInkWell(
                onTap: () => taps++,
                child: StratumIcon.decorative(content: content),
              ),
              theme: _light,
            ),
          );

          expect(
            find.descendant(
              of: _subject,
              matching: find.byType(StratumInkWell),
            ),
            findsNothing,
          );
          // The disabled guard around the tile keeps its subtree out of focus
          // and holds no hover callback.
          final focus = find.descendant(
            of: _subject,
            matching: find.byType(Focus),
          );
          for (final widget in tester.widgetList<Focus>(focus)) {
            expect(widget.canRequestFocus, isFalse);
          }
          final regions = find.descendant(
            of: _subject,
            matching: find.byType(MouseRegion),
          );
          for (final region in tester.widgetList<MouseRegion>(regions)) {
            expect(region.onEnter ?? region.onHover ?? region.onExit, isNull);
          }

          final stops = FocusScope.of(tester.element(_subject))
              .traversalDescendants
              .map((node) => node.context!)
              .toList();
          expect(
            stops.where(
              (stop) =>
                  stop.findAncestorWidgetOfExactType<StratumIcon>() != null,
            ),
            isEmpty,
          );
          expect(
            stops.where(
              (stop) =>
                  stop.findAncestorWidgetOfExactType<StratumInkWell>() != null,
            ),
            isNotEmpty,
          );

          await tester.tap(_subject);
          await tester.pump();
          expect(taps, 1);
        },
      );
    }
  });
}
