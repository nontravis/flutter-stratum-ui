import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_callout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../message_look_helpers.dart';

const _description = 'The terms change on the first of the month.';
const _title = 'Sync stopped';

// Narrow enough that the description wraps and the actions sit well below
// the close button.
const _narrow = 280.0;
const _figmaFrame = 560.0;
const _learnMore = 'Learn more';
const _retry = 'Retry';
const _dismiss = 'Dismiss';

void _noop() {}

Finder get _subject => find.byType(StratumCallout);

Widget _callout({
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize? size,
  ThemeMode? themeMode,
}) => StratumCallout(
  title: _title,
  description: _description,
  accent: accent,
  size: size,
  themeMode: themeMode,
);

const List<StratumFeedbackAccent> _accents = StratumFeedbackAccent.values;

/// The accents that draw text under the 4.5:1 bar in each bundled theme, by
/// the theme's name: the Figma colors, kept as drawn.
const Map<String, Set<StratumFeedbackAccent>> _figmaContrastGaps = {};

/// What the surface, border, icon, and text of one accent draw.
MessageColors _expected(StratumFeedbackAccent accent) {
  final c = fakeTheme.color;
  final border = c.border.defaults.normal;
  final softText = c.text.defaults.primary;
  final softIcon = c.icon.defaults.primary;
  return switch (accent) {
    StratumFeedbackAccent.light => (
      fill: c.background.control.popover,
      border: border,
      borderWidth: MessageLook.lightBorderWidth,
      icon: softIcon,
      text: softText,
    ),
    StratumFeedbackAccent.medium => (
      fill: c.background.defaults.surface,
      border: border,
      borderWidth: MessageLook.thinBorderWidth,
      icon: softIcon,
      text: softText,
    ),
    StratumFeedbackAccent.strong => (
      fill: c.background.defaults.normalInverse,
      border: border,
      borderWidth: MessageLook.thinBorderWidth,
      icon: c.icon.defaults.primaryInverse,
      text: c.text.defaults.primaryInverse,
    ),
  };
}

void main() {
  testWidgets('shows a title only when one is passed', (tester) async {
    await tester.pumpWidget(
      themedHost(const StratumCallout(description: _description)),
    );

    expect(find.text(_title), findsNothing);
    expect(find.text(_description), findsOneWidget);

    await tester.pumpWidget(
      themedHost(
        const StratumCallout(title: _title, description: _description),
      ),
    );

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('shows its icon by default and hides it when showIcon is false', (
    tester,
  ) async {
    final icon = find.descendant(of: _subject, matching: find.byType(Icon));

    await tester.pumpWidget(
      themedHost(const StratumCallout(description: _description)),
    );

    expect(icon, findsOneWidget);

    await tester.pumpWidget(
      themedHost(
        const StratumCallout(description: _description, showIcon: false),
      ),
    );

    expect(icon, findsNothing);
  });

  group('look', () {
    testWidgets('draws the info glyph', (tester) async {
      await tester.pumpWidget(themedHost(_callout()));

      expect(find.byIcon(PhosphorIconsRegular.info), findsOneWidget);
    });

    for (final accent in _accents) {
      testWidgets('draws the colors of each accent: ${accent.name}', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_callout(accent: accent)));

        expectMessageColors(
          tester,
          _subject,
          _expected(accent),
          title: _title,
          description: _description,
        );
        expect(textStyleOf(tester, _title).shadows, anyOf(isNull, isEmpty));
      });
    }

    for (final (size, step) in [
      (WidgetSize.large, _large),
      (WidgetSize.medium, _medium),
      (null, _medium),
    ]) {
      testWidgets('draws each size step: ${size?.name ?? 'default'}', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_callout(size: size)));

        final box = tester.getRect(_subject);
        final icon = tester.getRect(find.byType(Icon));
        final text = tester.getRect(
          find.ancestor(
            of: find.text(_description),
            matching: find.byType(ColumnLayout),
          ),
        );
        final title = tester.getRect(find.text(_title));
        final description = tester.getRect(find.text(_description));
        final fill = paintCalls(
          tester,
          _subject,
          #drawRRect,
        ).first.whereType<RRect>().single;

        expect(fill.tlRadius.x, step.radius);
        expect(icon.left - box.left, step.padding.left);
        // The icon centers on the 24 px first line.
        expect(icon.top - box.top, step.padding.top + (24 - step.icon) / 2);
        expect(box.right - text.right, step.padding.right);
        expect(box.bottom - description.bottom, step.padding.bottom);
        expect(icon.size, Size.square(step.icon));
        expect(text.left - icon.right, step.gap);
        expect(description.top - title.bottom, step.textGap);
        final context = tester.element(_subject);
        for (final (text, recipe) in [
          (_title, step.title),
          (_description, step.description),
        ]) {
          final drawn = textStyleOf(tester, text);
          final expected = recipe.build(context);
          expect(drawn.fontSize, expected.fontSize, reason: text);
          expect(drawn.fontWeight, expected.fontWeight, reason: text);
          expect(drawn.fontFamily, expected.fontFamily, reason: text);
        }
      });
    }
  });

  group('icon slot', () {
    for (final (size, step) in [
      (WidgetSize.large, _large),
      (WidgetSize.medium, _medium),
    ]) {
      testWidgets(
        "icon slot: the call's icon replaces the info icon at the icon size, "
        'and showIcon false draws none: ${size.name}',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              StratumCallout(
                description: _description,
                accent: StratumFeedbackAccent.strong,
                size: size,
                icon: const Icon(PhosphorIconsRegular.heart),
              ),
            ),
          );

          final drawn = find.byIcon(PhosphorIconsRegular.heart);
          expect(find.byIcon(PhosphorIconsRegular.info), findsNothing);
          expect(tester.getSize(drawn), Size.square(step.icon));
          expect(
            tester.widget<Icon>(drawn).color ??
                IconTheme.of(tester.element(drawn)).color,
            isSameColorAs(_expected(StratumFeedbackAccent.strong).icon),
          );

          await tester.pumpWidget(
            themedHost(
              StratumCallout(
                description: _description,
                size: size,
                showIcon: false,
                icon: const Icon(PhosphorIconsRegular.heart),
              ),
            ),
          );

          expect(find.byType(Icon), findsNothing);
        },
      );
    }
  });

  group('StratumCallout accessibility gate', () {
    testWidgets('contrast and labels: labeled tap targets pass', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final accent in _accents) {
        await tester.pumpWidget(pageHost(_callout(accent: accent)));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) => expectContrastInBundledThemes(
        tester,
        variants: _accents,
        build: (accent) => _callout(accent: accent),
        figmaGaps: _figmaContrastGaps,
      ),
    );

    testWidgets("theme look: themeMode picks the widget's own theme", (
      tester,
    ) async {
      await tester.pumpWidget(
        defaultSetHost(
          _callout(themeMode: ThemeMode.dark),
          themeMode: ThemeMode.light,
        ),
      );

      expect(
        fillColors(tester, _subject).single,
        isSameColorAs(darkTheme.color.background.control.popover),
      );
    });

    Widget withButtons(StratumFeedbackAccent accent) => StratumCallout(
      title: _title,
      description: _description,
      accent: accent,
      primaryButton: const StratumButton(label: _retry, onPressed: _noop),
      secondaryButton: const StratumButton(label: _dismiss, onPressed: _noop),
    );

    testWidgets(
      'theme look: a medium callout draws its secondary button in the '
      'light theme',
      (tester) async {
        await tester.pumpWidget(
          defaultSetHost(
            withButtons(StratumFeedbackAccent.medium),
            themeMode: ThemeMode.light,
          ),
        );

        expect(
          textStyleOf(tester, _dismiss).color,
          isSameColorAs(defaultThemeSet.light.color.text.defaults.primary),
        );
      },
    );

    testWidgets('theme look: the surface follows the theme', (tester) async {
      await tester.pumpWidget(
        pageHost(_callout(), theme: defaultThemeSet.light),
      );
      final light = fillColors(tester, _subject).single;
      await tester.pumpWidget(
        pageHost(_callout(), theme: defaultThemeSet.dark),
      );

      expect(fillColors(tester, _subject).single, isNot(isSameColorAs(light)));
    });
  });

  group('actions', () {
    messageActionTests(
      order: MessageRowOrder.block,
      cases: [
        for (final accent in StratumFeedbackAccent.values)
          for (final size in [WidgetSize.large, WidgetSize.medium])
            MessageActionCase(
              name: '${accent.name} ${size.name}',
              build: ({primaryButton, secondaryButton, link, themeMode}) =>
                  StratumCallout(
                    title: _title,
                    description: _description,
                    accent: accent,
                    size: size,
                    primaryButton: primaryButton,
                    secondaryButton: secondaryButton,
                    link: link,
                    themeMode: themeMode,
                  ),
              primaryStyle: StratumButtonStyle.filledBrand,
              secondaryStyle: accent == StratumFeedbackAccent.strong
                  ? StratumButtonStyle.filled
                  : StratumButtonStyle.outline,
              buttonSize: size == WidgetSize.large
                  ? WidgetSize.medium
                  : WidgetSize.small,
              linkSize: WidgetSize.medium,
              gap: size == WidgetSize.large ? 12 : 8,
              linkColor: accent == StratumFeedbackAccent.strong
                  ? _expected(accent).text
                  : null,
            ),
      ],
    );

    for (final (size, step) in [
      (WidgetSize.large, _large),
      (WidgetSize.medium, _medium),
    ]) {
      testWidgets(
        'shows no action row and no gap for one when no action is passed: '
        '${size.name}',
        (tester) async {
          await tester.pumpWidget(themedHost(_callout(size: size)));

          expect(find.byType(MessageActionRow), findsNothing);
          expect(
            tester.getRect(_subject).bottom -
                tester.getBottomLeft(find.text(_description)).dy,
            step.padding.bottom,
          );
        },
      );
    }
  });

  testWidgets(
    'draws the primary button, the secondary button, then the link in the '
    'block row',
    (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: _figmaFrame,
            child: StratumCallout(
              title: _title,
              description: _description,
              link: StratumLinkText(
                text: _learnMore,
                onPressed: _noop,
                isExternal: false,
              ),
              primaryButton: StratumButton(label: _retry, onPressed: _noop),
              secondaryButton: StratumButton(label: _dismiss, onPressed: _noop),
            ),
          ),
        ),
      );

      double left(Finder finder) => tester.getTopLeft(finder).dx;
      final primary = left(find.widgetWithText(StratumButton, _retry));
      final secondary = left(find.widgetWithText(StratumButton, _dismiss));
      final link = left(find.byType(StratumLinkText));
      expect(primary, lessThan(secondary));
      expect(secondary, lessThan(link));
    },
  );

  group('close', () {
    testWidgets(
      'keyboard and focus: Tab reaches the primary button, the secondary '
      'button, the link, then the close button',
      (tester) async {
        await tester.pumpWidget(
          keyboardHost(
            const SizedBox(
              width: _narrow,
              child: StratumCallout(
                description: '$_description $_description',
                link: StratumLinkText(
                  text: _learnMore,
                  onPressed: _noop,
                  isExternal: false,
                ),
                primaryButton: StratumButton(label: _retry, onPressed: _noop),
                secondaryButton: StratumButton(
                  label: _dismiss,
                  onPressed: _noop,
                ),
                onClose: _noop,
              ),
            ),
          ),
        );

        expect(await tabStops(tester, 4), [
          _retry,
          _dismiss,
          _learnMore,
          'close',
        ]);
      },
    );

    for (final (size, step) in [
      (WidgetSize.large, _large),
      (WidgetSize.medium, _medium),
    ]) {
      testWidgets(
        'places the close button at the end of the first row: ${size.name}',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              StratumCallout(
                title: _title,
                description: _description,
                size: size,
                onClose: _noop,
              ),
            ),
          );

          final surface = tester.getRect(_subject);
          final close = tester.getRect(find.byType(StratumModalCloseButton));
          expect(close.right, surface.right - step.padding.right);
          expect(close.top, surface.top + step.padding.top);
        },
      );
    }

    for (final size in [WidgetSize.large, WidgetSize.medium]) {
      testWidgets(
        'spaces the close button from the text by the outer gap: ${size.name}',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              StratumCallout(
                title: _title,
                description: _description,
                size: size,
                onClose: _noop,
              ),
            ),
          );

          final text = tester.getRect(
            find.ancestor(
              of: find.text(_description),
              matching: find.byType(ColumnLayout),
            ),
          );
          final close = tester.getRect(find.byType(StratumModalCloseButton));
          expect(close.left - text.right, 16);
        },
      );
    }
  });

  testWidgets('custom style: a set background shows and the unset colors keep '
      'the theme look', (tester) async {
    const fill = Color(0xFF123456);
    await tester.pumpWidget(
      themedHost(
        const StratumCallout(
          title: _title,
          description: _description,
          customStyle: StratumCalloutCustomStyle(background: fill),
        ),
      ),
    );

    final themed = _expected(StratumFeedbackAccent.light);
    expectMessageColors(
      tester,
      _subject,
      (
        fill: fill,
        border: themed.border,
        borderWidth: themed.borderWidth,
        icon: themed.icon,
        text: themed.text,
      ),
      title: _title,
      description: _description,
    );
  });

  testWidgets('custom style: a border, text, and icon color each show and the '
      'fill keeps the theme look', (tester) async {
    const border = Color(0xFF111111);
    const text = Color(0xFF222222);
    const icon = Color(0xFF333333);
    await tester.pumpWidget(
      themedHost(
        const StratumCallout(
          title: _title,
          description: _description,
          customStyle: StratumCalloutCustomStyle(
            borderColor: border,
            textColor: text,
            iconColor: icon,
          ),
        ),
      ),
    );

    final themed = _expected(StratumFeedbackAccent.light);
    expectMessageColors(
      tester,
      _subject,
      (
        fill: themed.fill,
        border: border,
        borderWidth: themed.borderWidth,
        icon: icon,
        text: text,
      ),
      title: _title,
      description: _description,
    );
  });

  testWidgets("custom style: an icon color also colors the close button's X", (
    tester,
  ) async {
    const icon = Color(0xFF333333);
    await tester.pumpWidget(
      themedHost(
        const StratumCallout(
          description: _description,
          onClose: _noop,
          customStyle: StratumCalloutCustomStyle(iconColor: icon),
        ),
      ),
    );

    final x = find.descendant(
      of: find.byType(StratumModalCloseButton),
      matching: find.byIcon(PhosphorIconsRegular.x),
    );
    expect(tester.widget<Icon>(x).color, isSameColorAs(icon));
  });
}

/// One size step: radius, padding, icon, gap, and text size in logical
/// pixels.
class _Step {
  const new({
    required this.radius,
    required this.padding,
    required this.icon,
    required this.gap,
    required this.textGap,
    required this.title,
    required this.description,
  });

  final double radius;
  final EdgeInsets padding;
  final double icon;
  final double gap;
  final double textGap;
  final StratumTextStyle title;
  final StratumTextStyle description;
}

final _large = _Step(
  radius: 10,
  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
  icon: 24,
  gap: 16,
  textGap: 4,
  title: StratumTextStyle.body.s14.semiBold,
  description: StratumTextStyle.paragraph.s14.regular,
);

final _medium = _Step(
  radius: 10,
  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
  icon: 20,
  gap: 8,
  textGap: 4,
  title: StratumTextStyle.body.s14.semiBold,
  description: StratumTextStyle.paragraph.s14.regular,
);
