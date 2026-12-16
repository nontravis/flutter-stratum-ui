import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_lead.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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

Widget _host(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  double width = 320,
  double textScale = 1,
  bool disableAnimations = false,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
}) => themedHost(
  theme: theme,
  textDirection: textDirection,
  MediaQuery(
    data: MediaQueryData(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: disableAnimations,
    ),
    child: SizedBox(
      width: width,
      child: MenuItemRow(item: item, size: size),
    ),
  ),
);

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
              lead: StratumMenuItemLead.icon(Icons.copy),
            ),
            size: step.size,
          ),
        );

        expect(tester.getSize(find.byType(Icon)).width, step.leadSide);

        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(
              label: 'Copy',
              lead: StratumMenuItemLead.avatar(name: 'Jane Cooper'),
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
              lead: StratumMenuItemLead.icon(Icons.delete),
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
              lead: StratumMenuItemLead.icon(Icons.copy),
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
        testWidgets('dims a disabled ${destructive ? 'destructive' : 'plain'} '
            'row label, description, lead, badge, and shortcut by their own '
            'opacities', (tester) async {
          await tester.pumpWidget(
            _host(
              StratumMenuItem.action(
                label: 'Copy',
                description: _description,
                lead: const StratumMenuItemLead.icon(Icons.copy),
                badgeCount: 3,
                shortcut: const [
                  StratumKey.command(),
                  StratumKey.character('C'),
                ],
                isDestructive: destructive,
                disabled: true,
              ),
              size: step.size,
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
          expect(paintedOpacity(tester, find.byType(StratumBadge)), 0.5);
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
            const StratumMenuItem.action(
              label: 'Copy',
              description: _description,
              lead: StratumMenuItemLead.icon(Icons.copy),
              badgeCount: 3,
              shortcut: [StratumKey.command(), StratumKey.character('C')],
            ),
            size: step.size,
          ),
        );

        expect(paintedOpacity(tester, find.text('Copy')), 1);
        expect(paintedOpacity(tester, find.byType(Icon)), 1);
        expect(paintedOpacity(tester, find.byType(StratumBadge)), 1);
        expect(paintedOpacity(tester, find.byType(StratumShortcutGroup)), 1);
      });

      testWidgets('draws skeleton parts in place of the lead and the text '
          'while loading', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.action(
              label: 'Copy',
              description: _description,
              lead: StratumMenuItemLead.icon(Icons.copy),
              badgeCount: 3,
              shortcut: [StratumKey.command(), StratumKey.character('C')],
              submenu: [StratumMenuItem.action(label: 'Inner')],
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
        expect(find.byType(StratumBadge), findsNothing);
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
              lead: StratumMenuItemLead.icon(Icons.copy),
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

      testWidgets('pads its right slot 8 px above and below and keeps the '
          'row height', (tester) async {
        const shortKey = Key('short');
        const tallKey = Key('tall');
        Widget row(Widget right) => _host(
          StratumMenuItem.action(
            label: 'Copy',
            description: _description,
            right: right,
          ),
          size: step.size,
        );

        await tester.pumpWidget(
          row(const SizedBox(key: shortKey, width: 20, height: 8)),
        );
        final top = tester.getTopLeft(_row).dy;
        final rowPadding = step.size == WidgetSize.large
            ? _theme(tester).space.sm
            : _theme(tester).space.xs2;

        expect(_heightOf(tester), step.height);
        expect(
          tester.getTopLeft(find.byKey(shortKey)).dy,
          top + rowPadding + 8,
        );

        await tester.pumpWidget(
          row(const SizedBox(key: tallKey, width: 20, height: 16)),
        );

        expect(_heightOf(tester), step.height);
        expect(tester.getTopLeft(find.byKey(tallKey)).dy, top + rowPadding + 8);

        final overflowing = step.height - 2 * rowPadding - 16 + 10;
        await tester.pumpWidget(
          row(SizedBox(key: tallKey, width: 20, height: overflowing)),
        );

        expect(
          _heightOf(tester),
          2 * rowPadding + 16 + overflowing,
          reason: 'a right slot taller than the content grows the row',
        );
        expect(
          tester.getTopLeft(find.byKey(tallKey)).dy,
          tester.getTopLeft(_row).dy + rowPadding + 8,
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
        lead: StratumMenuItemLead.icon(Icons.history),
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
          const StratumMenuItem.action(
            label: 'A label that is long enough to need the whole line',
            description:
                'A description that wraps onto a second line when '
                'the text grows to twice its size',
            lead: StratumMenuItemLead.avatar(name: 'Jane Cooper'),
            badgeCount: 12,
            shortcut: [StratumKey.command(), StratumKey.character('C')],
            submenu: [StratumMenuItem.action(label: 'Inner')],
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
            const StratumMenuItem.action(
              label: 'Copy',
              shortcut: [StratumKey.command(), StratumKey.character('C')],
            ),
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
}
