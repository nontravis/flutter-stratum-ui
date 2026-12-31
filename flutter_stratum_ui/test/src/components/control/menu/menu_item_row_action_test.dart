import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

/// What the design draws at one size step: the label type, the lead side, and
/// the row height with and without a description line.
class _Step {
  const new(
    this.size,
    this.labelType,
    this.labelFont,
    this.radius,
    this.leadSide,
    this.height,
    this.heightWithoutDescription,
  );

  final WidgetSize size;
  final StratumTextStyle labelType;
  final FontSize labelFont;
  final double Function(StratumTheme theme) radius;
  final double leadSide;
  final double height;
  final double heightWithoutDescription;
}

final List<_Step> _steps = [
  _Step(
    WidgetSize.large,
    StratumTextStyle.body.s16,
    FontSize.s16,
    (t) => t.radius.lg,
    24,
    66,
    48,
  ),
  _Step(
    WidgetSize.medium,
    StratumTextStyle.body.s14,
    FontSize.s14,
    (t) => t.radius.lg,
    24,
    58,
    40,
  ),
  _Step(
    WidgetSize.small,
    StratumTextStyle.body.s12,
    FontSize.s12,
    (t) => t.radius.md,
    16,
    50,
    32,
  ),
];

const _description = 'Copies the selection';

/// The height of one 12 px description line.
const _descriptionLine = 16.0;

const _primaryC = [StratumKey.primary(), StratumKey.character('C')];

/// A "copy" shortcut that counts its runs in [runs].
StratumKeyboardShortcut _copyShortcut({
  List<int>? runs,
  bool disabled = false,
}) => StratumKeyboardShortcut(
  id: 'copy',
  keys: _primaryC,
  disabled: disabled,
  onInvoked: () => runs?.add(1),
);

Widget _host(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  double width = 320,
  double textScale = 1,
  bool disableAnimations = false,
  bool highContrast = false,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
  List<StratumKeyboardShortcut>? declared,
  StratumShortcutHintVisibility visibility = .always,
  Map<String, StratumShortcutOverride> overrides = const {},
  VoidCallback? onPressed,
  Widget? moreButton,
}) => themedHost(
  theme: theme,
  textDirection: textDirection,
  ShortcutSetup(
    overrides: overrides,
    hintVisibility: visibility,
    child: StratumShortcutScope(
      shortcuts: declared ?? [_copyShortcut()],
      child: MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
          highContrast: highContrast,
        ),
        child: SizedBox(
          width: width,
          child: MenuItemRow(
            item: item,
            size: size,
            onPressed: onPressed,
            moreButton: moreButton,
          ),
        ),
      ),
    ),
  ),
);

/// The more button the list hands a row with a more popover.
const _moreButton = MenuMoreButton(
  popover: Text('Details'),
  semanticLabel: 'More about Project',
  inMenuRow: true,
);

const _submenu = [StratumMenuItem.action(label: 'Mail')];

/// The part of the more button that paints, in screen space.
Rect _drawnMoreRect(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(find.byType(StratumIconButton));
  final drawn = drawnRectOf(box);
  return box.localToGlobal(drawn.topLeft) & drawn.size;
}

StratumCaret _caret(WidgetTester tester) =>
    tester.widget<StratumCaret>(find.byType(StratumCaret));

final Finder _row = find.byType(MenuItemRow);

StratumTheme _theme(WidgetTester tester) =>
    StratumTheme.of(tester.element(_row));

double _heightOf(WidgetTester tester) => tester.getSize(_row).height;

Text _text(WidgetTester tester, String data) =>
    tester.widget<Text>(find.text(data));

void main() {
  for (final step in _steps) {
    group('the ${step.size.name} action row', () {
      testWidgets('is ${step.height} px high with a description and '
          '${step.heightWithoutDescription} px without', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(
              label: 'Copy',
              description: _description,
            ),
            size: step.size,
          ),
        );

        expect(_heightOf(tester), step.height);

        await tester.pumpWidget(
          _host(const StratumMenuItem.action(label: 'Copy'), size: step.size),
        );

        expect(_heightOf(tester), step.heightWithoutDescription);
      });

      testWidgets('draws the label on one ellipsized line at its size and the '
          'description on two lines at most in secondary text', (tester) async {
        final longLabel = 'A very long label ' * 12;
        final longDescription = 'A very long description ' * 12;
        await tester.pumpWidget(
          _host(
            StratumMenuItem.action(
              label: longLabel,
              description: longDescription,
            ),
            size: step.size,
          ),
        );

        final label = _text(tester, longLabel);
        final description = _text(tester, longDescription);

        expect(
          label.style?.fontSize,
          step.labelType.build(tester.element(_row)).fontSize,
        );
        expect(label.maxLines, 1);
        expect(label.overflow, TextOverflow.ellipsis);
        expect(label.style?.color, fakeTheme.color.text.defaults.primary);
        expect(
          description.style?.fontSize,
          StratumTextStyle.body.s12.build(tester.element(_row)).fontSize,
        );
        expect(description.maxLines, 2);
        expect(
          description.style?.color,
          fakeTheme.color.text.defaults.secondary,
        );
        expect(_heightOf(tester), step.height + _descriptionLine);
      });

      testWidgets('draws its lead icon and avatar at ${step.leadSide} px', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(
              label: 'Copy',
              lead: StratumIconContent.icon(Icons.copy),
            ),
            size: step.size,
          ),
        );

        expect(tester.getSize(find.byType(Icon)).width, step.leadSide);

        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(
              label: 'Copy',
              lead: StratumIconContent.circleAvatar(initials: 'JC'),
            ),
            size: step.size,
          ),
        );

        expect(
          tester.getSize(find.byType(StratumCircleAvatar)).width,
          step.leadSide,
        );
      });

      testWidgets('draws the destructive label and icon in the negative '
          'tokens and the description faded in the negative text', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(
              label: 'Delete filters',
              description: _description,
              lead: StratumIconContent.icon(Icons.delete),
              isDestructive: true,
            ),
            size: step.size,
          ),
        );

        expect(
          _text(tester, 'Delete filters').style?.color,
          fakeTheme.color.text.color.negative,
        );
        expect(
          _text(tester, _description).style?.color,
          fakeTheme.color.text.color.negative,
        );
        expect(paintedOpacity(tester, find.text(_description)), 0.6);
        expect(
          tester.widget<Icon>(find.byType(Icon)).color,
          fakeTheme.color.icon.color.negative,
        );
      });

      testWidgets('draws a plain row with the primary icon and a full '
          'opacity description', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(
              label: 'Copy',
              description: _description,
              lead: StratumIconContent.icon(Icons.copy),
            ),
            size: step.size,
          ),
        );

        expect(
          tester.widget<Icon>(find.byType(Icon)).color,
          fakeTheme.color.icon.defaults.primary,
        );
        expect(paintedOpacity(tester, find.text(_description)), 1);
      });

      testWidgets('draws no fill at rest, the hover tint under a pointer, '
          'and the press tint while pressed', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumMenuItem.action(label: 'Copy', onPressed: () {}),
            size: step.size,
          ),
        );

        expect(paintedFill(tester, _row), isNull);

        await hoverOver(tester, _row);
        await tester.pump(const Duration(seconds: 1));

        expect(paintedFill(tester, _row), fakeTheme.color.state.hoverLight);

        final gesture = await pressPart(tester, _row);
        await tester.pump(const Duration(seconds: 1));

        expect(paintedFill(tester, _row), fakeTheme.color.state.pressLight);
        await gesture.up();
      });

      testWidgets('draws no tint on a disabled row under a pointer', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            StratumMenuItem.action(
              label: 'Copy',
              disabled: true,
              onPressed: () {},
            ),
            size: step.size,
          ),
        );
        await hoverOver(tester, _row);
        await tester.pump(const Duration(seconds: 1));

        expect(paintedFill(tester, _row), isNull);
      });

      for (final destructive in [false, true]) {
        testWidgets('draws the ${destructive ? 'destructive' : 'plain'} row '
            'text badge subtle and ${destructive ? 'red' : 'black'}', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(
              StratumMenuItem.action(
                label: 'Copy',
                badge: const StratumMenuItemBadge.text('New'),
                isDestructive: destructive,
              ),
              size: step.size,
            ),
          );
          final badge = tester.widget<StratumBadge>(find.byType(StratumBadge));

          expect(badge.variant, StratumBadgeVariant.subtle);
          expect(
            badge.badgeColor,
            destructive ? StratumBadgeColor.red : StratumBadgeColor.black,
          );
        });
      }

      for (final (destructive, highContrast) in [
        (false, false),
        (true, false),
        (true, true),
      ]) {
        testWidgets('dims a disabled ${destructive ? 'destructive' : 'plain'} '
            'row label, description, lead, badge, and shortcut by their own '
            'opacities${highContrast ? ' in high contrast' : ''}', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(
              StratumMenuItem.action(
                label: 'Copy',
                description: _description,
                lead: const StratumIconContent.icon(Icons.copy),
                badge: const StratumMenuItemBadge.count(3),
                shortcut: _copyShortcut(),
                isDestructive: destructive,
                disabled: true,
              ),
              size: step.size,
              highContrast: highContrast,
            ),
          );

          final description = !destructive
              ? 0.7
              : step.size == WidgetSize.medium
              ? 0.6
              : 0.4;
          expect(paintedOpacity(tester, find.text('Copy')), 0.4);
          expect(paintedOpacity(tester, find.text(_description)), description);
          expect(paintedOpacity(tester, find.byType(Icon)), 0.5);
          expect(paintedOpacity(tester, find.byType(StratumCounter)), 0.5);
          expect(
            paintedOpacity(tester, find.byType(StratumShortcutGroup)),
            0.5,
          );
        });
      }

      testWidgets('draws every part of an enabled plain row at full '
          'opacity', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumMenuItem.action(
              label: 'Copy',
              description: _description,
              lead: const StratumIconContent.icon(Icons.copy),
              badge: const StratumMenuItemBadge.count(3),
              shortcut: _copyShortcut(),
            ),
            size: step.size,
          ),
        );

        expect(paintedOpacity(tester, find.text('Copy')), 1);
        expect(paintedOpacity(tester, find.byType(Icon)), 1);
        expect(paintedOpacity(tester, find.byType(StratumCounter)), 1);
        expect(paintedOpacity(tester, find.byType(StratumShortcutGroup)), 1);
      });

      testWidgets('draws skeleton parts in place of the lead and the text '
          'while loading', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumMenuItem.action(
              label: 'Copy',
              description: _description,
              lead: const StratumIconContent.icon(Icons.copy),
              badge: const StratumMenuItemBadge.count(3),
              shortcut: _copyShortcut(),
              submenu: [const StratumMenuItem.action(label: 'Inner')],
              loading: true,
            ),
            size: step.size,
          ),
        );

        expect(find.byType(StratumOvalSkeleton), findsOneWidget);
        expect(
          tester.getSize(find.byType(StratumOvalSkeleton)),
          Size.square(step.leadSide),
        );
        final bars = tester
            .widgetList<StratumTextSkeleton>(find.byType(StratumTextSkeleton))
            .toList();
        expect(bars.map((bar) => bar.fontSize), [step.labelFont, FontSize.s12]);
        expect(find.text('Copy'), findsNothing);
        expect(find.text(_description), findsNothing);
        expect(find.byType(Icon), findsNothing);
        expect(find.byType(StratumCounter), findsNothing);
        expect(find.byType(StratumShortcutGroup), findsNothing);
        expect(find.byType(StratumCaret), findsNothing);
      });

      testWidgets('starts its text after the lead and the content inset', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(
              label: 'Copy',
              lead: StratumIconContent.icon(Icons.copy),
            ),
            size: step.size,
          ),
        );

        final inset = step.size == WidgetSize.large
            ? _theme(tester).space.xs4
            : 4;
        expect(
          tester.getTopLeft(find.text('Copy')).dx -
              tester.getTopRight(find.byType(Icon)).dx,
          _theme(tester).space.xs4 + inset,
        );
      });

      testWidgets('rounds its corners by the size step', (tester) async {
        await tester.pumpWidget(
          _host(const StratumMenuItem.action(label: 'Copy'), size: step.size),
        );

        final face = tester.widget<ContainerLayout>(
          find
              .descendant(
                of: _row,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is ContainerLayout &&
                      widget.style?.borderRadius != null &&
                      widget.style?.padding != null,
                ),
              )
              .first,
        );
        expect(
          face.style?.borderRadius,
          BorderRadius.circular(step.radius(_theme(tester))),
        );
      });
    });
  }

  group('the action row', () {
    testWidgets('draws its text, not skeletons, once it stops loading', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumMenuItem.action(label: 'Copy')),
      );

      expect(find.text('Copy'), findsOneWidget);
      expect(find.byType(StratumTextSkeleton), findsNothing);
      expect(find.byType(StratumOvalSkeleton), findsNothing);
    });

    testWidgets('shows the caret only on a row with a submenu', (tester) async {
      await tester.pumpWidget(
        _host(const StratumMenuItem.action(label: 'Recent')),
      );

      expect(find.byType(StratumCaret), findsNothing);

      await tester.pumpWidget(
        _host(
          const StratumMenuItem.action(
            label: 'Recent',
            submenu: [StratumMenuItem.action(label: 'File')],
          ),
        ),
      );

      expect(
        tester.widget<StratumCaret>(find.byType(StratumCaret)).direction,
        StratumCaretDirection.end,
      );
    });

    testWidgets('keeps the lead at the start, the caret at the end, and '
        'mirrors the caret under right-to-left text', (tester) async {
      const item = StratumMenuItem.action(
        label: 'Recent',
        lead: StratumIconContent.icon(Icons.history),
        submenu: [StratumMenuItem.action(label: 'File')],
      );
      double angleOf() {
        final paint = tester.widget<CustomPaint>(
          find
              .descendant(
                of: find.byType(StratumCaret),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is CustomPaint &&
                      widget.foregroundPainter is CaretPainter,
                ),
              )
              .first,
        );
        return (paint.foregroundPainter! as CaretPainter).angle;
      }

      await tester.pumpWidget(_host(item));
      final leftToRight = angleOf();

      expect(
        tester.getCenter(find.byType(Icon)).dx,
        lessThan(tester.getCenter(find.byType(StratumCaret)).dx),
      );

      await tester.pumpWidget(_host(item, textDirection: TextDirection.rtl));
      await tester.pump(const Duration(seconds: 1));

      expect(
        tester.getCenter(find.byType(Icon)).dx,
        greaterThan(tester.getCenter(find.byType(StratumCaret)).dx),
      );
      expect(angleOf(), isNot(leftToRight));
    });

    testWidgets('text scale: renders at twice the text size with no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(
            label: 'A label that is long enough to need the whole line',
            description:
                'A description that wraps onto a second line when '
                'the text grows to twice its size',
            lead: const StratumIconContent.circleAvatar(initials: 'JC'),
            badge: const StratumMenuItemBadge.count(12),
            shortcut: _copyShortcut(),
            submenu: [const StratumMenuItem.action(label: 'Inner')],
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_heightOf(tester), greaterThan(66));
    });

    testWidgets('eases the tint over the theme fast duration', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(label: 'Copy', onPressed: () {}),
          theme: motionTheme(),
        ),
      );
      await hoverOver(tester, _row);

      await expectEasedFill(tester, _row, fakeTheme.color.state.hoverLight);
    });

    testWidgets('reduced motion: jumps to the tint under disableAnimations', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(label: 'Copy', onPressed: () {}),
          disableAnimations: true,
          theme: motionTheme(),
        ),
      );
      await hoverOver(tester, _row);

      expect(paintedFill(tester, _row), fakeTheme.color.state.hoverLight);
    });
  });

  group('the row with a submenu', () {
    for (final step in _steps) {
      for (final direction in TextDirection.values) {
        for (final platform in [TargetPlatform.macOS, TargetPlatform.android]) {
          testWidgets('draws the more button, then the caret, at the end of '
              'the ${step.size.name} row, ${direction.name} on '
              '${platform.name}', (tester) async {
            debugDefaultTargetPlatformOverride = platform;
            addTearDown(() => debugDefaultTargetPlatformOverride = null);
            await tester.pumpWidget(
              _host(
                const StratumMenuItem.action(label: 'Project'),
                size: step.size,
                textDirection: direction,
              ),
            );
            final bareHeight = _heightOf(tester);

            await tester.pumpWidget(
              _host(
                const StratumMenuItem.action(
                  label: 'Project',
                  submenu: _submenu,
                ),
                size: step.size,
                textDirection: direction,
                moreButton: _moreButton,
              ),
            );

            final space = _theme(tester).space;
            final padding = step.size == WidgetSize.large
                ? space.sm
                : space.xs2;
            final row = tester.getRect(_row);
            final caret = tester.getRect(find.byType(StratumCaret));
            final button = _drawnMoreRect(tester);
            final isLtr = direction == TextDirection.ltr;
            expect(
              isLtr ? caret.left - button.right : button.left - caret.right,
              space.xs4,
            );
            expect(
              isLtr ? row.right - caret.right : caret.left - row.left,
              padding,
            );
            expect(_heightOf(tester), bareHeight);
          });
        }
      }
    }

    testWidgets('the caret draws the light glyph in the secondary icon color', (
      tester,
    ) async {
      for (final isDestructive in [false, true]) {
        await tester.pumpWidget(
          _host(
            StratumMenuItem.action(
              label: 'Project',
              submenu: _submenu,
              isDestructive: isDestructive,
            ),
          ),
        );

        expect(
          _caret(tester).customColor,
          fakeTheme.color.icon.defaults.secondary,
        );
        expect(_caret(tester).style, StratumCaretGlyph.light);
        expect(paintedOpacity(tester, find.byType(StratumCaret)), 1);
      }

      await tester.pumpWidget(
        _host(
          const StratumMenuItem.action(
            label: 'Project',
            submenu: _submenu,
            disabled: true,
          ),
        ),
      );

      expect(
        _caret(tester).customColor,
        fakeTheme.color.icon.defaults.secondary,
      );
      expect(paintedOpacity(tester, find.byType(StratumCaret)), 0.5);
    });

    testWidgets('contrast in every theme: the caret over the row', (
      tester,
    ) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      expect(themes, hasLength(4));
      for (final (index, theme) in themes.indexed) {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(label: 'Project', submenu: _submenu),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final color = _theme(tester).color;
        final popover = color.background.control.popover;
        for (final (name, fill) in [
          ('rest', popover),
          ('hover', Color.alphaBlend(color.state.hoverLight, popover)),
          ('press', Color.alphaBlend(color.state.pressLight, popover)),
        ]) {
          final caret = Color.alphaBlend(_caret(tester).customColor!, fill);

          expect(
            contrastRatio(caret, fill),
            greaterThanOrEqualTo(3),
            reason: 'theme $index, $name',
          );
        }
      }
    });

    testWidgets('text scale: a row with both parts overflows nothing at twice '
        'the text size', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(
            label: 'A label that is long enough to need the whole line',
            description: 'A description that wraps onto a second line',
            lead: const StratumIconContent.circleAvatar(initials: 'JC'),
            badge: const StratumMenuItemBadge.text('Waiting for review'),
            shortcut: _copyShortcut(),
            submenu: _submenu,
          ),
          textScale: 2,
          moreButton: _moreButton,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumCaret), findsOneWidget);
      expect(find.byType(MenuMoreButton), findsOneWidget);
    });
  });

  group('MenuItemRow shortcut size', () {
    for (final size in [
      WidgetSize.large,
      WidgetSize.medium,
      WidgetSize.small,
    ]) {
      testWidgets('a $size row draws its shortcut at the small shortcut size', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            StratumMenuItem.action(label: 'Copy', shortcut: _copyShortcut()),
            size: size,
          ),
        );

        expect(
          tester
              .widget<StratumShortcutGroup>(find.byType(StratumShortcutGroup))
              .size,
          WidgetSize.small,
        );
      });
    }
  });
  group('MenuItemRow shortcut', () {
    final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);
    final windows = TargetPlatformVariant.only(TargetPlatform.windows);

    List<StratumKey> capsOf(WidgetTester tester) => tester
        .widget<StratumShortcutGroup>(find.byType(StratumShortcutGroup))
        .keys;

    testWidgets('an action row draws command for primary on macOS', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(StratumMenuItem.action(label: 'Copy', shortcut: _copyShortcut())),
      );

      expect(capsOf(tester), const [
        StratumKey.command(),
        StratumKey.character('C'),
      ]);
    }, variant: macOS);

    testWidgets('an action row draws control for primary on Windows', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(StratumMenuItem.action(label: 'Copy', shortcut: _copyShortcut())),
      );

      expect(capsOf(tester), const [
        StratumKey.control(),
        StratumKey.character('C'),
      ]);
    }, variant: windows);

    testWidgets('a press with no press action runs the shortcut once', (
      tester,
    ) async {
      final runs = <int>[];
      var closes = 0;
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(
            label: 'Copy',
            shortcut: _copyShortcut(runs: runs),
          ),
          declared: [_copyShortcut(runs: runs)],
          onPressed: () => closes++,
        ),
      );

      await tester.tap(_row);

      expect(runs, hasLength(1));
      expect(closes, 1);
    });

    testWidgets('a press with a press action runs only that action', (
      tester,
    ) async {
      final runs = <int>[];
      var presses = 0;
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(
            label: 'Copy',
            shortcut: _copyShortcut(runs: runs),
            onPressed: () => presses++,
          ),
          declared: [_copyShortcut(runs: runs)],
        ),
      );

      await tester.tap(_row);

      expect(presses, 1);
      expect(runs, isEmpty);
    });

    for (final (name, disabled, overrides)
        in <(String, bool, Map<String, StratumShortcutOverride>)>[
          ('disabled', true, const {}),
          ('off', false, {'copy': const StratumShortcutOverride.off()}),
        ]) {
      testWidgets('a row with no press action and a $name shortcut is inert: '
          'dimmed, with no tap and no focus, running nothing', (tester) async {
        final handle = tester.ensureSemantics();
        final runs = <int>[];
        var closes = 0;
        final item = StratumMenuItem.action(
          label: 'Copy',
          shortcut: _copyShortcut(runs: runs, disabled: disabled),
        );
        await tester.pumpWidget(
          _host(
            item,
            declared: [_copyShortcut(runs: runs, disabled: disabled)],
            overrides: overrides,
            onPressed: () => closes++,
          ),
        );

        await tester.tap(_row, warnIfMissed: false);

        expect(runs, isEmpty);
        expect(closes, 0);
        expect(paintedOpacity(tester, find.text('Copy')), 0.4);
        final node = tester.getSemantics(
          find.bySemanticsLabel(RegExp('^Copy')),
        );
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
        expect(
          node.getSemanticsData().flagsCollection.isEnabled,
          Tristate.isFalse,
        );
        expect(MenuItemRow.takesFocus(item, tester.element(_row)), isFalse);
        handle.dispose();
      });
    }

    testWidgets('a loading row with no press action and a shortcut turned off '
        'is busy, not inert: its lead skeleton keeps full opacity', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(
            label: 'Copy',
            lead: const StratumIconContent.icon(Icons.copy),
            shortcut: _copyShortcut(),
            loading: true,
          ),
          overrides: {'copy': const StratumShortcutOverride.off()},
        ),
      );

      expect(paintedOpacity(tester, find.byType(StratumOvalSkeleton)), 1);
    });

    testWidgets('screen reader: a row whose caps show reads its label then a '
        'comma and the key phrase, with the caps given no node of their own', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(StratumMenuItem.action(label: 'Copy', shortcut: _copyShortcut())),
      );

      expect(find.bySemanticsLabel('Copy, Command C'), findsOneWidget);
      expect(find.bySemanticsLabel('Command C'), findsNothing);
      handle.dispose();
    }, variant: macOS);

    testWidgets('screen reader: a row whose caps hide under hint visibility '
        'never reads its '
        'bare label, draws no caps, and measures as a row with no shortcut', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final item = StratumMenuItem.action(
        label: 'Copy',
        shortcut: _copyShortcut(),
      );
      await tester.pumpWidget(_host(item, visibility: .never));

      expect(find.bySemanticsLabel('Copy'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Copy,')), findsNothing);
      expect(find.byType(StratumShortcutGroup), findsNothing);
      final context = tester.element(_row);
      const bare = MenuItemRow(
        item: StratumMenuItem.action(label: 'Copy'),
        size: WidgetSize.large,
      );
      final hidden = MenuItemRow(item: item, size: WidgetSize.large);
      expect(hidden.measureWidth(context), isNotNull);
      expect(hidden.measureWidth(context), bare.measureWidth(context));
      expect(
        hidden.measureHeight(context, 320),
        bare.measureHeight(context, 320),
      );
      expect(hidden.measureKey(context), bare.measureKey(context));
      handle.dispose();
    });

    testWidgets('a row whose caps show is never measured, as it lays out', (
      tester,
    ) async {
      final item = StratumMenuItem.action(
        label: 'Copy',
        shortcut: _copyShortcut(),
      );
      await tester.pumpWidget(_host(item));

      final row = MenuItemRow(item: item, size: WidgetSize.large);
      expect(row.measureWidth(tester.element(_row)), isNull);
    });

    testWidgets('a disabled row runs nothing on a press and dims its caps to '
        'the disabled opacity', (tester) async {
      final runs = <int>[];
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(
            label: 'Copy',
            shortcut: _copyShortcut(runs: runs),
            disabled: true,
          ),
          declared: [_copyShortcut(runs: runs)],
        ),
      );

      await tester.tap(_row, warnIfMissed: false);

      expect(runs, isEmpty);
      expect(paintedOpacity(tester, find.byType(StratumShortcutGroup)), 0.5);
    });

    testWidgets('a disabled shortcut dims only the caps of an enabled row', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(
            label: 'Copy',
            shortcut: _copyShortcut(disabled: true),
            onPressed: () {},
          ),
          declared: [_copyShortcut(disabled: true)],
        ),
      );

      expect(paintedOpacity(tester, find.byType(StratumShortcutGroup)), 0.5);
      expect(paintedOpacity(tester, find.text('Copy')), 1);
    });

    testWidgets('a submenu row opens its submenu on a press, runs no shortcut, '
        'and keeps its focus when the shortcut cannot run', (tester) async {
      final runs = <int>[];
      var opens = 0;
      final item = StratumMenuItem.action(
        label: 'Copy',
        shortcut: _copyShortcut(runs: runs, disabled: true),
        submenu: const [StratumMenuItem.action(label: 'Inner')],
      );
      await tester.pumpWidget(
        _host(
          item,
          declared: [_copyShortcut(runs: runs, disabled: true)],
          onPressed: () => opens++,
        ),
      );

      await tester.tap(_row);

      expect(opens, 1);
      expect(runs, isEmpty);
      expect(paintedOpacity(tester, find.text('Copy')), 1);
      expect(MenuItemRow.takesFocus(item, tester.element(_row)), isTrue);
    });

    testWidgets('a more popover row runs a runnable shortcut on a press', (
      tester,
    ) async {
      final runs = <int>[];
      final item = StratumMenuItem.action(
        label: 'Copy',
        shortcut: _copyShortcut(runs: runs),
        morePopover: const SizedBox(),
        moreButtonLabel: 'More',
      );
      await tester.pumpWidget(
        _host(item, declared: [_copyShortcut(runs: runs)]),
      );

      await tester.tap(_row);

      expect(runs, hasLength(1));
    });

    testWidgets('a more popover row whose shortcut cannot run keeps its focus '
        'and its more button, and runs nothing on a press, closing the menu', (
      tester,
    ) async {
      final runs = <int>[];
      var closes = 0;
      final item = StratumMenuItem.action(
        label: 'Copy',
        shortcut: _copyShortcut(runs: runs, disabled: true),
        morePopover: const SizedBox(),
        moreButtonLabel: 'More',
      );
      final scope = FocusScopeNode();
      addTearDown(scope.dispose);
      await tester.pumpWidget(
        themedHost(
          ShortcutSetup(
            overrides: const {},
            hintVisibility: StratumShortcutHintVisibility.always,
            child: StratumShortcutScope(
              shortcuts: [_copyShortcut(runs: runs, disabled: true)],
              child: SizedBox(
                width: 320,
                child: MenuList(
                  items: [item],
                  size: WidgetSize.large,
                  scopeNode: scope,
                  semanticLabel: 'Edit',
                  onClose: () => closes++,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Copy'));

      expect(runs, isEmpty);
      expect(closes, 1);
      expect(find.byType(MenuMoreButton), findsOneWidget);
      expect(paintedOpacity(tester, find.text('Copy')), 1);
      expect(MenuItemRow.takesFocus(item, tester.element(_row)), isTrue);
    });

    testWidgets('takes focus as a pressable row does when the shortcut can '
        'run', (tester) async {
      final item = StratumMenuItem.action(
        label: 'Copy',
        shortcut: _copyShortcut(),
      );
      await tester.pumpWidget(_host(item));

      expect(MenuItemRow.takesFocus(item, tester.element(_row)), isTrue);
    });

    testWidgets('rtl: places the caps at the end of the row', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumMenuItem.action(label: 'Copy', shortcut: _copyShortcut()),
          textDirection: TextDirection.rtl,
        ),
      );

      final caps = tester.getRect(find.byType(StratumShortcutGroup));
      expect(
        caps.center.dx,
        lessThan(tester.getRect(find.text('Copy')).center.dx),
      );
    });
  });

  group('MenuItemRow shortcut press', () {
    final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

    /// [child] beside a focused box under a scope declaring [declared], with
    /// motion reduced so each fill is exact.
    Widget keyed(
      Widget child, {
      List<StratumKeyboardShortcut>? declared,
      StratumShortcutHintVisibility visibility = .never,
    }) => themedHost(
      ShortcutSetup(
        overrides: const {},
        hintVisibility: visibility,
        child: StratumShortcutScope(
          shortcuts: declared ?? [_copyShortcut()],
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Focus(
                    autofocus: true,
                    child: SizedBox.square(dimension: 10),
                  ),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );

    Widget row(StratumMenuItem item) =>
        MenuItemRow(item: item, size: WidgetSize.large);

    Future<void> pressPrimary(
      WidgetTester tester, [
      LogicalKeyboardKey key = LogicalKeyboardKey.keyC,
    ]) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
    }

    testWidgets('shortcut press: a row that shows its caps sinks them and '
        'keeps its fill', (tester) async {
      await tester.pumpWidget(
        keyed(
          row(StratumMenuItem.action(label: 'Copy', shortcut: _copyShortcut())),
          visibility: .always,
        ),
      );
      await tester.pumpAndSettle();
      final glyph = find.descendant(
        of: find.byType(StratumShortcutGroup),
        matching: find.text('C'),
      );
      final rest = tester.getTopLeft(glyph).dy;

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC);
      await tester.pump();
      // The caps paint boxes of their own, so the row's tints are sought.
      final tinted = find.descendant(
        of: _row,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout &&
              widget.style?.backgroundColor == fakeTheme.color.state.pressLight,
        ),
      );
      expect(tinted, findsNothing);

      await tester.pumpAndSettle();
      expect(tester.getTopLeft(glyph).dy, greaterThan(rest));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    }, variant: macOS);

    testWidgets('shortcut press: a row whose caps are hidden shows its pressed '
        'fill', (tester) async {
      final runs = <int>[];
      final copy = _copyShortcut(runs: runs);
      await tester.pumpWidget(
        keyed(
          row(StratumMenuItem.action(label: 'Copy', shortcut: copy)),
          declared: [copy],
        ),
      );
      await tester.pump();

      await pressPrimary(tester);
      expect(runs, hasLength(1));
      expect(paintedFill(tester, _row), fakeTheme.color.state.pressLight);

      await tester.pump(const Duration(milliseconds: 100));
      expect(paintedFill(tester, _row), isNull);
    }, variant: macOS);

    for (final (name, disabled, loading) in [
      ('disabled', true, false),
      ('loading', false, true),
    ]) {
      testWidgets('shortcut press: a $name row whose caps are hidden shows '
          'none', (tester) async {
        final runs = <int>[];
        final copy = _copyShortcut(runs: runs);
        await tester.pumpWidget(
          keyed(
            row(
              StratumMenuItem.action(
                label: 'Copy',
                shortcut: copy,
                disabled: disabled,
                loading: loading,
              ),
            ),
            declared: [copy],
          ),
        );
        await tester.pump();

        await pressPrimary(tester);

        expect(runs, hasLength(1));
        expect(paintedFill(tester, _row), isNull);
        await tester.pump(const Duration(milliseconds: 100));
      }, variant: macOS);
    }

    testWidgets('shortcut press: a split row whose caps are hidden answers on '
        'its control side alone', (tester) async {
      await tester.pumpWidget(
        keyed(
          row(
            StratumMenuItem.checkbox(
              label: 'Copy',
              value: false,
              onChanged: (_) {},
              onContentPressed: () {},
              shortcut: _copyShortcut(),
            ),
          ),
        ),
      );
      await tester.pump();
      final pressed = find.descendant(
        of: _row,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout &&
              widget.style?.backgroundColor == fakeTheme.color.state.pressLight,
        ),
      );

      await pressPrimary(tester);

      expect(pressed, findsOneWidget);
      expect(
        find.descendant(of: pressed, matching: find.byType(StratumCheckbox)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: pressed, matching: find.text('Copy')),
        findsNothing,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(pressed, findsNothing);
    }, variant: macOS);

    testWidgets('shortcut press: a run rebuilds its own row and not the list', (
      tester,
    ) async {
      final shortcuts = [
        for (final (id, key) in [('copy', 'C'), ('cut', 'X'), ('paste', 'V')])
          StratumKeyboardShortcut(
            id: id,
            keys: [const StratumKey.primary(), StratumKey.character(key)],
            onInvoked: () {},
          ),
      ];
      final scope = FocusScopeNode();
      addTearDown(scope.dispose);
      await tester.pumpWidget(
        keyed(
          declared: shortcuts,
          MenuList(
            items: [
              for (final shortcut in shortcuts)
                StratumMenuItem.action(label: shortcut.id, shortcut: shortcut),
            ],
            size: WidgetSize.large,
            scopeNode: scope,
            semanticLabel: 'Edit',
            onClose: () {},
          ),
        ),
      );
      await tester.pump();
      // The first key press turns the keyboard's focus mode on.
      await pressPrimary(tester);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      Element rowOf(String label) => tester.element(
        find.ancestor(of: find.text(label), matching: find.byType(MenuItemRow)),
      );
      final list = tester.element(find.byType(MenuList));
      final rebuilt = <Element>{};

      debugOnRebuildDirtyWidget = (element, _) => rebuilt.add(element);
      await pressPrimary(tester);
      await tester.pump(const Duration(milliseconds: 100));
      debugOnRebuildDirtyWidget = null;

      expect(rebuilt, contains(rowOf('copy')));
      expect(rebuilt, isNot(contains(list)));
      expect(rebuilt, isNot(contains(rowOf('cut'))));
      expect(rebuilt, isNot(contains(rowOf('paste'))));
    }, variant: macOS);
  });
}
