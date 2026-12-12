import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/brand_artwork/generated/stratum_logo_marks.g.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_section_type.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../message_look_helpers.dart';

const _title = 'Nothing found';
const _description = 'Try another word or clear the filter.';

const _retry = 'Retry';
const _dismiss = 'Dismiss';
const _back = 'Go back';

enum _Accent { light, medium, strong }

/// How one state widget is built from the parts both state widgets share.
typedef _Build = Widget Function({
  _Accent accent,
  WidgetSize? size,
  StratumStateKind kind,
  Color? color,
  Widget? brandMark,
  StratumStateActions? actions,
  ThemeMode? themeMode,
  bool center,
});

Widget _empty({
  _Accent accent = _Accent.strong,
  WidgetSize? size,
  StratumStateKind kind = StratumStateKind.positive,
  Color? color,
  Widget? brandMark,
  StratumStateActions? actions,
  ThemeMode? themeMode,
  bool center = false,
}) => StratumEmptyStateSection(
  title: _title,
  description: _description,
  accent: switch (accent) {
    _Accent.light => StratumEmptyStateSectionAccent.light,
    _Accent.medium => StratumEmptyStateSectionAccent.medium,
    _Accent.strong => StratumEmptyStateSectionAccent.strong,
  },
  size: size,
  stateKind: kind,
  stateIconColor: color,
  brandMark: brandMark,
  actions: actions,
  themeMode: themeMode,
  center: center,
);

Widget _state({
  _Accent accent = _Accent.strong,
  WidgetSize? size,
  StratumStateKind kind = StratumStateKind.positive,
  Color? color,
  Widget? brandMark,
  StratumStateActions? actions,
  ThemeMode? themeMode,
  bool center = false,
}) => StratumStateSection(
  title: _title,
  description: _description,
  type: StratumStateSectionType.icon,
  accent: switch (accent) {
    _Accent.light => StratumStateSectionAccent.light,
    _Accent.medium => StratumStateSectionAccent.medium,
    _Accent.strong => StratumStateSectionAccent.strong,
  },
  size: size,
  stateKind: kind,
  stateIconColor: color,
  brandMark: brandMark,
  actions: actions,
  themeMode: themeMode,
  center: center,
);

/// The state widgets, each through its public constructor.
final Map<String, _Build> _sections = {
  'StratumEmptyStateSection': _empty,
  'StratumStateSection': _state,
};

const List<WidgetSize> _steps = [
  WidgetSize.large,
  WidgetSize.medium,
  WidgetSize.small,
];

Finder get _stateIcon => find.byType(StateIcon);
Finder get _actionRow => find.byType(StateActionRow);
Finder get _logo => find.byWidgetPredicate(
  (widget) =>
      widget is StratumArtworkImage &&
      widget.artwork == StratumLogoMarks.stratumLogo,
);

/// The state widget named [name].
Finder _section(String name) =>
    find.byWidgetPredicate((widget) => widget.runtimeType.toString() == name);

Finder _button(String label) => find.widgetWithText(StratumButton, label);

void _noop() {}

StratumFeedbackAction _action(String label, [VoidCallback? onPressed]) =>
    StratumFeedbackAction(label: label, onPressed: onPressed ?? _noop);

StratumStateActions _buttons({
  StratumStateActionsPosition? position,
  bool primary = true,
  bool secondary = true,
  bool tertiary = true,
}) {
  final first = primary ? _action(_retry) : null;
  final second = secondary ? _action(_dismiss) : null;
  final third = tertiary ? _action(_back) : null;
  return position == null
      ? StratumStateActions.buttons(
          primary: first,
          secondary: second,
          tertiary: third,
        )
      : StratumStateActions.buttons(
          primary: first,
          secondary: second,
          tertiary: third,
          position: position,
        );
}

/// [fakeTheme] whose `logo` slot holds an svg file.
final StratumThemeData _themeWithLogo = fakeTheme.copyWith(
  assets: StratumAssetTokens.fromMap({
    'logo': const StratumThemeAsset(
      kind: StratumAssetKind.svg,
      path: 'themes/app/logo.svg',
    ),
  }),
);

const _brandMark = SizedBox.square(key: ValueKey('brand-mark'), dimension: 24);

/// The mark, ring, fill, and glyph color [kind] draws in [fakeTheme].
({IconData? glyph, Color ring, Color fill, Color glyphColor}) _look(
  StratumStateKind kind,
) {
  final c = fakeTheme.color;
  final inverse = c.icon.defaults.primaryInverse;
  final surface = c.background.defaults.surface;
  return switch (kind) {
    StratumStateKind.positive => (
      glyph: PhosphorIconsFill.checkFat,
      ring: c.background.subtle.positive,
      fill: c.icon.color.positive,
      glyphColor: inverse,
    ),
    StratumStateKind.info => (
      glyph: PhosphorIconsFill.info,
      ring: c.background.subtle.blue,
      fill: c.icon.color.blue,
      glyphColor: inverse,
    ),
    StratumStateKind.warning => (
      glyph: PhosphorIconsFill.warningDiamond,
      ring: c.background.subtle.warning,
      fill: c.icon.color.warning,
      glyphColor: inverse,
    ),
    StratumStateKind.negative => (
      glyph: PhosphorIconsFill.warning,
      ring: c.background.subtle.negative,
      fill: c.icon.color.negative,
      glyphColor: inverse,
    ),
    StratumStateKind.search => (
      glyph: PhosphorIconsRegular.magnifyingGlass,
      ring: surface,
      fill: surface,
      glyphColor: c.icon.defaults.primary,
    ),
    StratumStateKind.brand => (
      glyph: null,
      ring: surface,
      fill: surface,
      glyphColor: surface,
    ),
  };
}

Finder _glyphOf(IconData glyph) =>
    find.descendant(of: _stateIcon, matching: find.byIcon(glyph));

/// The least gap between the text and the row for [accent] at [size].
double _contentGap(_Accent accent, WidgetSize size) => switch (size) {
  WidgetSize.large => 24,
  WidgetSize.medium => accent == _Accent.strong ? 12 : 16,
  _ => 8,
};

/// The look each slot draws for [accent].
({
  StratumButtonStyle primary,
  StratumButtonStyle secondary,
  StratumButtonStyle tertiary,
})
_looks(_Accent accent) => accent == _Accent.strong
    ? (
        primary: StratumButtonStyle.filledBrand,
        secondary: StratumButtonStyle.outline,
        tertiary: StratumButtonStyle.ghost,
      )
    : (
        primary: StratumButtonStyle.outline,
        secondary: StratumButtonStyle.ghost,
        tertiary: StratumButtonStyle.ghost,
      );

void main() {
  for (final MapEntry(key: name, value: build) in _sections.entries) {
    group(name, () {
      for (final kind in StratumStateKind.values) {
        testWidgets('shows the mark and colors of each state kind: '
            '${kind.name}', (tester) async {
          await tester.pumpWidget(themedHost(build(kind: kind)));

          final look = _look(kind);
          expect(fillColors(tester, _stateIcon), [
            isSameColorAs(look.ring),
            isSameColorAs(look.fill),
          ]);
          final glyph = look.glyph;
          if (glyph == null) {
            expect(_logo, findsOneWidget);
          } else {
            expect(_glyphOf(glyph), findsOneWidget);
            expect(
              tester.widget<Icon>(_glyphOf(glyph)).color,
              isSameColorAs(look.glyphColor),
            );
            expect(_logo, findsNothing);
          }
        });
      }

      testWidgets("shows the theme's logo for the brand kind, and a passed "
          'mark wins', (tester) async {
        const brand = StratumStateKind.brand;
        await tester.pumpWidget(themedHost(build(kind: brand)));
        expect(_logo, findsOneWidget);

        await tester.pumpWidget(
          themedHost(build(kind: brand), theme: _themeWithLogo),
        );
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(
          find.descendant(
            of: _stateIcon,
            matching: find.byType(StratumThemeAssetView),
          ),
          findsOneWidget,
        );

        await tester.pumpWidget(
          themedHost(
            build(kind: brand, brandMark: _brandMark),
            theme: _themeWithLogo,
          ),
        );
        expect(find.byKey(const ValueKey('brand-mark')), findsOneWidget);
        expect(find.byType(StratumThemeAssetView), findsNothing);
        expect(_logo, findsNothing);
      });

      for (final kind in [
        StratumStateKind.negative,
        StratumStateKind.search,
        StratumStateKind.brand,
      ]) {
        testWidgets("a custom color wins over the kind's colors and keeps "
            'its mark: ${kind.name}', (tester) async {
          const custom = Color(0xFF123456);
          await tester.pumpWidget(themedHost(build(kind: kind, color: custom)));

          final colors = fillColors(tester, _stateIcon);
          expect(colors.last, isSameColorAs(custom));
          expect(colors.first, isSameColorAs(custom.withValues(alpha: 0.2)));
          final glyph = _look(kind).glyph;
          if (glyph == null) {
            expect(_logo, findsOneWidget);
          } else {
            expect(_glyphOf(glyph), findsOneWidget);
            expect(
              tester.widget<Icon>(_glyphOf(glyph)).color,
              isSameColorAs(fakeTheme.color.icon.defaults.primaryInverse),
            );
          }
        });
      }

      group('actions', () {
        for (final accent in _Accent.values) {
          for (final size in _steps) {
            testWidgets('shows the three buttons in their drawn looks: '
                '${accent.name} ${size.name}', (tester) async {
              await tester.pumpWidget(
                themedHost(
                  build(accent: accent, size: size, actions: _buttons()),
                ),
              );

              final looks = _looks(accent);
              for (final (label, style) in [
                (_retry, looks.primary),
                (_dismiss, looks.secondary),
                (_back, looks.tertiary),
              ]) {
                final button = tester.widget<StratumButton>(_button(label));
                expect(button.style, style, reason: label);
                expect(button.size, size, reason: label);
              }
            });
          }
        }

        for (final (name, actions, labels) in [
          ('primary', _buttons(secondary: false, tertiary: false), [_retry]),
          ('secondary', _buttons(primary: false, tertiary: false), [_dismiss]),
          ('tertiary', _buttons(primary: false, secondary: false), [_back]),
          ('primary and tertiary', _buttons(secondary: false), [_retry, _back]),
        ]) {
          testWidgets('shows only the buttons that are passed: $name', (
            tester,
          ) async {
            await tester.pumpWidget(themedHost(build(actions: actions)));

            expect(find.byType(StratumButton), findsNWidgets(labels.length));
            for (final label in labels) {
              expect(_button(label), findsOneWidget);
            }
          });
        }

        testWidgets('themeMode: draws the buttons in the look of the '
            "widget's own mode", (tester) async {
          final actions = _buttons(primary: false, tertiary: false);
          Future<Color> labelColor({
            required ThemeMode appMode,
            ThemeMode? widgetMode,
          }) async {
            await tester.pumpWidget(
              defaultSetHost(
                build(
                  accent: _Accent.medium,
                  actions: actions,
                  themeMode: widgetMode,
                ),
                themeMode: appMode,
              ),
            );
            await tester.pumpAndSettle();
            return textStyleOf(tester, _dismiss).color!;
          }

          final light = await labelColor(appMode: ThemeMode.light);
          final widgetDark = await labelColor(
            appMode: ThemeMode.light,
            widgetMode: ThemeMode.dark,
          );
          final appDark = await labelColor(appMode: ThemeMode.dark);

          expect(widgetDark, isNot(isSameColorAs(light)));
          expect(widgetDark, isSameColorAs(appDark));
        });

        testWidgets('shows no action row without actions', (tester) async {
          for (final actions in [null, const StratumStateActions.buttons()]) {
            await tester.pumpWidget(themedHost(build(actions: actions)));

            expect(_actionRow, findsNothing);
            expect(find.byType(StratumButton), findsNothing);
            expect(
              tester.getRect(_section(name)).bottom,
              tester.getRect(find.text(_description)).bottom,
            );
          }
        });

        for (final accent in _Accent.values) {
          for (final size in _steps) {
            testWidgets('with one action, the row sits below the text by the '
                'content gap: ${accent.name} ${size.name}', (tester) async {
              await tester.pumpWidget(
                themedHost(
                  build(
                    accent: accent,
                    size: size,
                    actions: _buttons(secondary: false, tertiary: false),
                  ),
                ),
              );

              expect(
                tester.getRect(_actionRow).top -
                    tester.getRect(find.text(_description)).bottom,
                _contentGap(accent, size),
              );
            });
          }
        }

        testWidgets("shows the Developer's widget in place of the buttons", (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(
              build(
                actions: const StratumStateActions.slot(
                  SizedBox(key: ValueKey('slot'), height: 20),
                ),
              ),
            ),
          );

          expect(find.byKey(const ValueKey('slot')), findsOneWidget);
          expect(find.byType(StratumButton), findsNothing);
        });

        group('positions', () {
          testWidgets('puts the row in the text column: beside the icon, or '
              'below it when centered', (tester) async {
            final actions = _buttons();
            await tester.pumpWidget(themedHost(build(actions: actions)));
            expect(
              tester.getRect(_actionRow).left,
              greaterThanOrEqualTo(tester.getRect(_stateIcon).right),
            );

            await tester.pumpWidget(
              themedHost(build(actions: actions, center: true)),
            );
            expect(
              tester.getRect(_actionRow).top,
              greaterThanOrEqualTo(tester.getRect(_stateIcon).bottom),
            );
            expect(
              tester.getRect(_actionRow).width,
              tester.getRect(_section(name)).width,
            );
          });

          testWidgets('places the buttons at the start with no position', (
            tester,
          ) async {
            await tester.pumpWidget(themedHost(build(actions: _buttons())));

            final row = tester.getRect(_actionRow);
            expect(tester.getRect(_button(_retry)).left, row.left);
            expect(tester.getRect(_button(_back)).right, lessThan(row.right));
          });

          testWidgets('places the buttons at the end', (tester) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(position: StratumStateActionsPosition.end),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            expect(tester.getRect(_button(_back)).right, row.right);
            expect(tester.getRect(_button(_retry)).left, greaterThan(row.left));
          });

          testWidgets('places the buttons at the center', (tester) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumStateActionsPosition.center,
                  ),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            final first = tester.getRect(_button(_retry));
            final last = tester.getRect(_button(_back));
            expect((first.left + last.right) / 2, closeTo(row.center.dx, 0.5));
          });

          testWidgets('places the buttons across the full width, sharing it', (
            tester,
          ) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumStateActionsPosition.fullWidth,
                    tertiary: false,
                  ),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            final first = tester.getRect(_button(_retry));
            final second = tester.getRect(_button(_dismiss));
            expect(first.left, row.left);
            expect(second.right, row.right);
            expect(first.width, second.width);
            expect(second.left - first.right, 16);

            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumStateActionsPosition.fullWidth,
                    secondary: false,
                    tertiary: false,
                  ),
                ),
              ),
            );
            expect(tester.getRect(_button(_retry)).width, row.width);
          });

          testWidgets('stacks the buttons across the full width, primary on '
              'top', (tester) async {
            await tester.pumpWidget(
              themedHost(
                build(
                  actions: _buttons(
                    position: StratumStateActionsPosition.fullWidthStacked,
                  ),
                ),
              ),
            );

            final row = tester.getRect(_actionRow);
            final rects = [
              for (final label in [_retry, _dismiss, _back])
                tester.getRect(_button(label)),
            ];
            for (final rect in rects) {
              expect(rect.width, row.width);
              expect(rect.left, row.left);
            }
            expect(rects[1].top - rects[0].bottom, 12);
            expect(rects[2].top - rects[1].bottom, 12);
          });

          testWidgets('mirrors under right-to-left text: the start sits at the '
              'right edge', (tester) async {
            await tester.pumpWidget(
              themedHost(
                build(actions: _buttons()),
                textDirection: TextDirection.rtl,
              ),
            );

            final row = tester.getRect(_actionRow);
            expect(tester.getRect(_button(_retry)).right, row.right);
            expect(
              tester.getRect(_button(_dismiss)).right,
              lessThan(tester.getRect(_button(_retry)).left),
            );
          });
        });

        group('accessibility gate', () {
          for (final kind in StratumStateKind.values) {
            testWidgets('color-only meaning: ${kind.name} shows its own shape '
                'under high contrast', (tester) async {
              await tester.pumpWidget(highContrastHost(build(kind: kind)));

              final glyph = _look(kind).glyph;
              if (glyph == null) {
                expect(_logo, findsOneWidget);
              } else {
                expect(_glyphOf(glyph), findsOneWidget);
              }
              for (final other in StratumStateKind.values) {
                final shape = _look(other).glyph;
                if (other != kind && shape != null) {
                  expect(_glyphOf(shape), findsNothing, reason: other.name);
                }
              }
            });
          }

          for (final size in _steps) {
            testWidgets('target size: every button meets the platform minimum: '
                '${size.name}', (tester) async {
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                themedHost(build(size: size, actions: _buttons())),
              );

              await expectLater(
                tester,
                meetsGuideline(androidTapTargetGuideline),
              );
              await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
              await expectLater(
                tester,
                meetsGuideline(
                  const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
                ),
              );
              handle.dispose();
            });
          }

          testWidgets(
            'keyboard and focus: Tab reaches primary, secondary, then '
            'tertiary, the section itself taking no stop',
            (tester) async {
              await tester.pumpWidget(keyboardHost(build(actions: _buttons())));

              expect(await tabStops(tester, 3), [_retry, _dismiss, _back]);
            },
          );

          for (final (name, key) in [
            ('Enter', LogicalKeyboardKey.enter),
            ('Space', LogicalKeyboardKey.space),
          ]) {
            testWidgets('keyboard and focus: $name runs the focused action', (
              tester,
            ) async {
              final taps = <String>[];
              await tester.pumpWidget(
                keyboardHost(
                  build(
                    actions: StratumStateActions.buttons(
                      primary: _action(_retry, () => taps.add(_retry)),
                      secondary: _action(_dismiss, () => taps.add(_dismiss)),
                    ),
                  ),
                ),
              );

              await tabUntil(tester, _dismiss);
              await tester.sendKeyEvent(key);
              await tester.pump();

              expect(taps, [_dismiss]);
            });
          }

          testWidgets(
            'mouse cursor: a mouse on a button shows the basic cursor '
            'on a native desktop',
            (tester) async {
              debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
              try {
                await tester.pumpWidget(themedHost(build(actions: _buttons())));

                for (final label in [_retry, _dismiss, _back]) {
                  expect(
                    await cursorAt(tester, tester.getCenter(_button(label))),
                    SystemMouseCursors.basic,
                    reason: label,
                  );
                }
              } finally {
                debugDefaultTargetPlatformOverride = null;
              }
            },
          );

          testWidgets(
            'pointer and drag: a tap runs the handler of the button that is '
            'pressed, with no drag',
            (tester) async {
              final taps = <String>[];
              await tester.pumpWidget(
                themedHost(
                  build(
                    actions: StratumStateActions.buttons(
                      primary: _action(_retry, () => taps.add(_retry)),
                      secondary: _action(_dismiss, () => taps.add(_dismiss)),
                      tertiary: _action(_back, () => taps.add(_back)),
                    ),
                  ),
                ),
              );

              for (final label in [_dismiss, _back, _retry]) {
                await tester.tap(_button(label));
                await tester.pump();
              }

              expect(taps, [_dismiss, _back, _retry]);
            },
          );
        });
      });
    });
  }
}
