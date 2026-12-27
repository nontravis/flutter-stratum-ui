import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_inline_callout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_text_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../message_look_helpers.dart';

const _description = 'Add a photo and a short bio.';
const _title = 'Finish your profile';

const _learnMore = 'Learn more';
const _retry = 'Retry';
const _dismiss = 'Dismiss';

void _noop() {}

Finder get _subject => find.byType(StratumInlineCallout);

Widget _callout({
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize? size,
  ThemeMode? themeMode,
}) => StratumInlineCallout(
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
      border: null,
      borderWidth: 0,
      icon: c.icon.defaults.primaryInverse,
      text: c.text.defaults.primaryInverse,
    ),
  };
}

void main() {
  testWidgets('shows a title only when one is passed', (tester) async {
    await tester.pumpWidget(
      themedHost(const StratumInlineCallout(description: _description)),
    );

    expect(find.text(_title), findsNothing);
    expect(find.text(_description), findsOneWidget);

    await tester.pumpWidget(
      themedHost(
        const StratumInlineCallout(title: _title, description: _description),
      ),
    );

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('shows its icon by default and hides it when showIcon is false', (
    tester,
  ) async {
    final icon = find.descendant(of: _subject, matching: find.byType(Icon));

    await tester.pumpWidget(
      themedHost(const StratumInlineCallout(description: _description)),
    );

    expect(icon, findsOneWidget);

    await tester.pumpWidget(
      themedHost(
        const StratumInlineCallout(description: _description, showIcon: false),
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
          find
              .ancestor(
                of: find.text(_description),
                matching: find.byType(MessageTextRow),
              )
              .first,
        );
        final title = tester.getRect(find.text(_title));
        final description = tester.getRect(find.text(_description));
        final fill = paintCalls(
          tester,
          _subject,
          #drawRRect,
        ).first.whereType<RRect>().single;

        expect(fill.tlRadius.x, step.radius);
        expect(icon.left - box.left, step.paddingStart);
        expect(box.right - text.right, step.paddingEnd);
        expect(box.height, step.height);
        expect(icon.center.dy, box.center.dy);
        expect(icon.size, Size.square(step.icon));
        expect(text.left - icon.right, step.iconGap);
        expect(title.top, description.top);
        expect(title.top - box.top, step.paddingTop + step.textPadding);
        expect(description.left - title.right, step.textGap);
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
              StratumInlineCallout(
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
              StratumInlineCallout(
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

  group('StratumInlineCallout accessibility gate', () {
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

    Widget withButtons(StratumFeedbackAccent accent) => StratumInlineCallout(
      title: _title,
      description: _description,
      accent: accent,
      primaryButton: const StratumButton(label: _retry, onPressed: _noop),
      secondaryButton: const StratumButton(label: _dismiss, onPressed: _noop),
    );

    testWidgets(
      'theme look: a medium inline callout draws its secondary button in the '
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
      order: MessageRowOrder.inline,
      cases: [
        for (final accent in StratumFeedbackAccent.values)
          for (final size in [WidgetSize.large, WidgetSize.medium])
            MessageActionCase(
              name: '${accent.name} ${size.name}',
              build: ({primaryButton, secondaryButton, link, themeMode}) =>
                  StratumInlineCallout(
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
              buttonSize: WidgetSize.small,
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
          final text = tester.getRect(
            find
                .ancestor(
                  of: find.text(_description),
                  matching: find.byType(MessageTextRow),
                )
                .first,
          );
          expect(tester.getRect(_subject).right - text.right, step.paddingEnd);
        },
      );
    }
  });

  group('close', () {
    testWidgets(
      'keyboard and focus: Tab reaches the link, the secondary button, the '
      'primary button, then the close button, on one row and on two rows',
      (tester) async {
        Widget inline({double? width}) => keyboardHost(
          SizedBox(
            width: width,
            child: const StratumInlineCallout(
              description: _short,
              link: StratumLinkText(
                text: _learnMore,
                onPressed: _noop,
                isExternal: false,
              ),
              primaryButton: StratumButton(label: _retry, onPressed: _noop),
              secondaryButton: StratumButton(label: _dismiss, onPressed: _noop),
              onClose: _noop,
            ),
          ),
        );
        const order = [_learnMore, _dismiss, _retry, 'close'];

        await tester.pumpWidget(inline(width: 720));
        expect(
          tester.getTopLeft(find.byType(MessageActionRow)).dy,
          lessThan(tester.getBottomLeft(find.text(_short)).dy),
        );
        expect(await tabStops(tester, 4), order);

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpWidget(inline(width: 280));
        expect(
          tester.getTopLeft(find.byType(MessageActionRow)).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(find.text(_short)).dy),
        );
        expect(await tabStops(tester, 4), order);
      },
    );

    for (final (size, step) in [
      (WidgetSize.large, _large),
      (WidgetSize.medium, _medium),
    ]) {
      testWidgets(
        'places the close button after the actions, centered on the end '
        'edge: ${size.name}',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              StratumInlineCallout(
                description: _description,
                size: size,
                primaryButton: const StratumButton(
                  label: _retry,
                  onPressed: _noop,
                ),
                onClose: _noop,
              ),
            ),
          );

          final surface = tester.getRect(_subject);
          final close = tester.getRect(find.byType(StratumModalCloseButton));
          final retry = tester.getRect(find.text(_retry));
          expect(close.left, greaterThan(retry.right));
          expect(close.right, surface.right - step.paddingEnd);
          expect(close.center.dy, surface.center.dy);
        },
      );
    }
  });

  group('two rows', () {
    for (final (size, height) in [
      (WidgetSize.large, 88.0),
      (WidgetSize.medium, 80.0),
    ]) {
      testWidgets(
        'grows to the two-row height of one text line and one action row at '
        'a width of 320: ${size.name}',
        (tester) async {
          await tester.pumpWidget(themedHost(_twoRows(size: size)));

          expect(
            tester.getTopLeft(find.byType(MessageActionRow)).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(find.text(_short)).dy),
          );
          expect(tester.getSize(_subject).height, height);
        },
        // A desktop target keeps the buttons at their drawn height.
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }

    testWidgets(
      'holds the icon and the close button at the top of the first row',
      (tester) async {
        await tester.pumpWidget(themedHost(_twoRows(size: WidgetSize.large)));

        final firstRowCenter =
            tester.getRect(_subject).top + _large.paddingTop + _lineHeight / 2;
        expect(tester.getCenter(find.byType(Icon).first).dy, firstRowCenter);
        expect(
          tester.getCenter(find.byType(StratumModalCloseButton)).dy,
          firstRowCenter,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  testWidgets(
    'centers the actions beside the text on the whole text group, keeping '
    'the icon and the close button at the top, once the description wraps '
    'beside the title',
    (tester) async {
      const wrapping = 'Add a photo, a bio, and a link to your site.';
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 720,
            child: StratumInlineCallout(
              title: _title,
              description: wrapping,
              size: WidgetSize.large,
              primaryButton: StratumButton(label: _retry, onPressed: _noop),
              secondaryButton: StratumButton(label: 'Undo', onPressed: _noop),
              onClose: _noop,
            ),
          ),
        ),
      );

      final top = tester.getRect(_subject).top + _large.paddingTop;
      final text = tester.getRect(find.byType(MessageTextRow));
      final title = tester.getRect(find.text(_title));
      final description = tester.getRect(find.text(wrapping));
      final actions = tester.getRect(find.byType(MessageActionRow));
      expect(description.height, greaterThan(title.height * 1.5));
      expect(description.left, greaterThan(title.right));
      expect(title.top, top + _large.textPadding);
      expect(description.top, title.top);
      expect(actions.left, greaterThan(text.right));
      expect(actions.center.dy, text.center.dy);
      expect(
        tester.getCenter(find.byType(Icon).first).dy,
        top + _lineHeight / 2,
      );
      expect(
        tester.getCenter(find.byType(StratumModalCloseButton)).dy,
        top + _lineHeight / 2,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('custom style: a set background shows and the unset colors keep '
      'the theme look', (tester) async {
    const fill = Color(0xFF123456);
    await tester.pumpWidget(
      themedHost(
        const StratumInlineCallout(
          title: _title,
          description: _description,
          customStyle: StratumInlineCalloutCustomStyle(background: fill),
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
        const StratumInlineCallout(
          title: _title,
          description: _description,
          customStyle: StratumInlineCalloutCustomStyle(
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
        const StratumInlineCallout(
          description: _description,
          onClose: _noop,
          customStyle: StratumInlineCalloutCustomStyle(iconColor: icon),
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

/// A description that keeps to one line at a width of 320.
const _short = 'Not saved.';

/// The height of the first row's boxes: the icon's, the text's, and the
/// close button's.
const _lineHeight = 32.0;

/// A 320 px wide callout of [size] whose buttons do not fit beside its text
/// and fit on one row under it.
Widget _twoRows({WidgetSize size = WidgetSize.large}) => SizedBox(
  width: 320,
  child: StratumInlineCallout(
    description: _short,
    size: size,
    primaryButton: const StratumButton(label: _retry, onPressed: _noop),
    secondaryButton: const StratumButton(label: 'Undo', onPressed: _noop),
    onClose: _noop,
  ),
);

/// One size step: radius, height, side paddings, icon, gaps, and text size
/// in logical pixels.
class _Step {
  const new({
    required this.radius,
    required this.height,
    required this.paddingTop,
    required this.paddingStart,
    required this.paddingEnd,
    required this.icon,
    required this.iconGap,
    required this.textPadding,
    required this.textGap,
    required this.title,
    required this.description,
  });

  final double radius;
  final double height;
  final double paddingTop;
  final double paddingStart;
  final double paddingEnd;
  final double icon;
  final double iconGap;

  /// The text group's own top and bottom padding.
  final double textPadding;
  final double textGap;
  final StratumTextStyle title;
  final StratumTextStyle description;
}

final _large = _Step(
  radius: 10,
  height: 48,
  paddingTop: 8,
  paddingStart: 12,
  paddingEnd: 12,
  icon: 24,
  iconGap: 12,
  textPadding: 4,
  textGap: 8,
  title: StratumTextStyle.body.s14.semiBold,
  description: StratumTextStyle.body.s14.regular,
);

final _medium = _Step(
  radius: 10,
  height: 40,
  paddingTop: 4,
  paddingStart: 12,
  paddingEnd: 8,
  icon: 20,
  iconGap: 8,
  textPadding: 4,
  textGap: 8,
  title: StratumTextStyle.body.s14.semiBold,
  description: StratumTextStyle.body.s14.regular,
);
