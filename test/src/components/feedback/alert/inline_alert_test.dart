import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_alert_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_inline_alert_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../message_announce_helpers.dart';
import '../message_look_helpers.dart';

const _description = 'The last sync did not finish.';
const _title = 'Sync stopped';

const _learnMore = 'Learn more';
const _retry = 'Retry';
const _dismiss = 'Dismiss';

void _noop() {}

const Map<FeedbackState, IconData> _kindGlyphs = {
  FeedbackState.info: PhosphorIconsFill.info,
  FeedbackState.negative: PhosphorIconsFill.warning,
  FeedbackState.warning: PhosphorIconsFill.warningDiamond,
  FeedbackState.positive: PhosphorIconsFill.checkCircle,
};

Finder get _subject => find.byType(StratumInlineAlert);

Widget _alert({
  FeedbackState? kind,
  StratumAlertAccent accent = StratumAlertAccent.light,
  WidgetSize? size,
  ThemeMode? themeMode,
}) => StratumInlineAlert(
  title: _title,
  description: _description,
  feedbackState: kind,
  accent: accent,
  size: size,
  themeMode: themeMode,
);

void main() {
  testWidgets(
    'speaks its kind word, title, and description when it appears later',
    (tester) async {
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();

      await rig.showOnSecondScreen(
        const StratumInlineAlert(
          title: _title,
          description: _description,
          feedbackState: FeedbackState.warning,
        ),
      );

      expect(rig.announced.single.message, 'Warning, $_title, $_description');
      expect(rig.announced.single.assertiveness, isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets(
    'marks the node that reads its kind word, title, and description as a '
    'live region on Android when it appears later',
    (tester) async {
      final handle = tester.ensureSemantics();
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();

      await rig.showOnSecondScreen(
        const StratumInlineAlert(
          title: _title,
          description: _description,
          feedbackState: FeedbackState.warning,
        ),
      );

      final node = tester.getSemantics(
        find.bySemanticsLabel('Warning, $_title, $_description'),
      );
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      expect(rig.announced, isEmpty);
      handle.dispose();
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets('shows a title only when one is passed', (tester) async {
    await tester.pumpWidget(
      themedHost(const StratumInlineAlert(description: _description)),
    );

    expect(find.text(_title), findsNothing);
    expect(find.text(_description), findsOneWidget);

    await tester.pumpWidget(
      themedHost(
        const StratumInlineAlert(title: _title, description: _description),
      ),
    );

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('shows its icon by default and hides it when showIcon is false', (
    tester,
  ) async {
    final icon = find.descendant(of: _subject, matching: find.byType(Icon));

    await tester.pumpWidget(
      themedHost(const StratumInlineAlert(description: _description)),
    );

    expect(icon, findsOneWidget);

    await tester.pumpWidget(
      themedHost(
        const StratumInlineAlert(description: _description, showIcon: false),
      ),
    );

    expect(icon, findsNothing);
  });

  group('look', () {
    for (final kind in FeedbackState.values) {
      testWidgets('draws the glyph of each kind: ${kind.name}', (tester) async {
        await tester.pumpWidget(themedHost(_alert(kind: kind)));

        expect(find.byIcon(_kindGlyphs[kind]!), findsOneWidget);
      });
    }

    testWidgets('draws the glyph of each kind: info when no kind is passed', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_alert()));

      expect(find.byIcon(PhosphorIconsFill.info), findsOneWidget);
    });

    for (final kind in FeedbackState.values) {
      for (final accent in StratumAlertAccent.values) {
        testWidgets('draws the colors of each kind and accent: '
            '${kind.name} ${accent.name}', (tester) async {
          final onColor =
              accent == StratumAlertAccent.strong &&
              kind != FeedbackState.warning;
          await tester.pumpWidget(
            themedHost(_alert(kind: kind, accent: accent)),
          );

          expectMessageColors(
            tester,
            _subject,
            expectedAlertColors(kind, accent),
            title: _title,
            description: _description,
          );
          expect(
            textStyleOf(tester, _title).shadows,
            onColor ? fakeTheme.shadow.text : anyOf(isNull, isEmpty),
          );
        });
      }
    }

    for (final (size, step) in [
      (WidgetSize.medium, _medium),
      (WidgetSize.small, _small),
      (null, _medium),
    ]) {
      testWidgets('draws each size step: ${size?.name ?? 'default'}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_alert(accent: StratumAlertAccent.strong, size: size)),
        );

        final box = tester.getRect(_subject);
        final icon = tester.getRect(find.byType(Icon));
        final text = tester.getRect(
          find.ancestor(
            of: find.text(_description),
            matching: find.byType(WrapLayout),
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
        expect(icon.left - box.left, step.paddingStart);
        expect(box.right - text.right, step.paddingEnd);
        expect(box.height, step.height);
        expect(icon.center.dy, box.center.dy);
        expect(icon.size, Size.square(step.icon));
        expect(text.left - icon.right, step.iconGap);
        expect(
          tester
              .widget<WrapLayout>(
                find.ancestor(
                  of: find.text(_description),
                  matching: find.byType(WrapLayout),
                ),
              )
              .crossAxisAlignment,
          step.textAlignment,
        );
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

  group('StratumInlineAlert accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final (kind, accent) in alertKindsAndAccents) {
          await tester.pumpWidget(pageHost(_alert(kind: kind, accent: accent)));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) => expectContrastInBundledThemes(
        tester,
        variants: alertKindsAndAccents,
        build: (variant) => _alert(kind: variant.$1, accent: variant.$2),
        figmaGaps: alertFigmaContrastGaps,
        texts: find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.data == _title || widget.data == _description),
        ),
      ),
    );

    testWidgets("theme look: themeMode picks the widget's own theme", (
      tester,
    ) async {
      await tester.pumpWidget(
        defaultSetHost(
          _alert(themeMode: ThemeMode.dark),
          themeMode: ThemeMode.light,
        ),
      );

      expect(
        fillColors(tester, _subject).single,
        isSameColorAs(darkTheme.color.background.control.popover),
      );
    });

    testWidgets('theme look: the surface follows the theme', (tester) async {
      await tester.pumpWidget(pageHost(_alert(), theme: defaultThemeSet.light));
      final light = fillColors(tester, _subject).single;
      await tester.pumpWidget(pageHost(_alert(), theme: defaultThemeSet.dark));

      expect(fillColors(tester, _subject).single, isNot(isSameColorAs(light)));
    });

    testWidgets('color-only meaning: each kind shows its own glyph under high '
        'contrast', (tester) async {
      for (final kind in FeedbackState.values) {
        await tester.pumpWidget(highContrastHost(_alert(kind: kind)));

        expect(find.byIcon(_kindGlyphs[kind]!), findsOneWidget);
      }
    });
  });

  group('actions', () {
    messageActionTests(
      order: MessageRowOrder.inline,
      cases: [
        for (final accent in StratumAlertAccent.values)
          for (final size in [WidgetSize.medium, WidgetSize.small])
            MessageActionCase(
              name: '${accent.name} ${size.name}',
              build: ({primaryAction, secondaryAction, link, themeMode}) =>
                  StratumInlineAlert(
                    title: _title,
                    description: _description,
                    accent: accent,
                    size: size,
                    primaryAction: primaryAction,
                    secondaryAction: secondaryAction,
                    link: link,
                    themeMode: themeMode,
                  ),
              primaryStyle: StratumButtonStyle.shaded,
              secondaryStyle: StratumButtonStyle.ghost,
              buttonSize: WidgetSize.small,
              linkSize: size,
              gap: size == WidgetSize.medium ? 12 : 8,
              linkColor: accent == StratumAlertAccent.strong
                  ? expectedAlertColors(FeedbackState.info, accent).text
                  : null,
            ),
      ],
    );

    for (final (size, step) in [
      (WidgetSize.medium, _medium),
      (WidgetSize.small, _small),
    ]) {
      testWidgets(
        'shows no action row and no gap for one when no action is passed: '
        '${size.name}',
        (tester) async {
          await tester.pumpWidget(themedHost(_alert(size: size)));

          expect(find.byType(MessageActionRow), findsNothing);
          final text = tester.getRect(
            find.ancestor(
              of: find.text(_description),
              matching: find.byType(WrapLayout),
            ),
          );
          expect(tester.getRect(_subject).right - text.right, step.paddingEnd);
        },
      );
    }
  });

  group('close', () {
    testWidgets(
      'keyboard and focus: Tab visits the link, the buttons, then the close '
      'button',
      (tester) async {
        await tester.pumpWidget(
          keyboardHost(
            const StratumInlineAlert(
              description: _description,
              link: StratumFeedbackLink(
                label: _learnMore,
                onPressed: _noop,
                isExternal: false,
              ),
              primaryAction: StratumFeedbackAction(
                label: _retry,
                onPressed: _noop,
              ),
              secondaryAction: StratumFeedbackAction(
                label: _dismiss,
                onPressed: _noop,
              ),
              onClose: _noop,
            ),
          ),
        );

        expect(await tabStops(tester, 4), [
          _learnMore,
          _dismiss,
          _retry,
          'close',
        ]);
      },
    );

    for (final (size, step) in [
      (WidgetSize.medium, _medium),
      (WidgetSize.small, _small),
    ]) {
      testWidgets(
        'places the close button after the actions, centered on the end '
        'edge: ${size.name}',
        (tester) async {
          await tester.pumpWidget(
            themedHost(
              StratumInlineAlert(
                description: _description,
                size: size,
                primaryAction: const StratumFeedbackAction(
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

  testWidgets('custom style: a set background shows and the unset colors keep '
      'the theme look', (tester) async {
    const fill = Color(0xFF123456);
    await tester.pumpWidget(
      themedHost(
        const StratumInlineAlert(
          title: _title,
          description: _description,
          customStyle: StratumInlineAlertCustomStyle(background: fill),
        ),
      ),
    );

    final themed = expectedAlertColors(
      FeedbackState.info,
      StratumAlertAccent.light,
    );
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
        const StratumInlineAlert(
          title: _title,
          description: _description,
          customStyle: StratumInlineAlertCustomStyle(
            borderColor: border,
            textColor: text,
            iconColor: icon,
          ),
        ),
      ),
    );

    final themed = expectedAlertColors(
      FeedbackState.info,
      StratumAlertAccent.light,
    );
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
        const StratumInlineAlert(
          description: _description,
          onClose: _noop,
          customStyle: StratumInlineAlertCustomStyle(iconColor: icon),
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

/// One size step: radius, height, side paddings, icon, gaps, and text size
/// in logical pixels.
class _Step {
  const new({
    required this.radius,
    required this.height,
    required this.paddingStart,
    required this.paddingEnd,
    required this.icon,
    required this.iconGap,
    required this.textAlignment,
    required this.textGap,
    required this.title,
    required this.description,
  });

  final double radius;
  final double height;
  final double paddingStart;
  final double paddingEnd;
  final double icon;
  final double iconGap;
  final WrapCrossAlignment textAlignment;
  final double textGap;
  final StratumTextStyle title;
  final StratumTextStyle description;
}

final _medium = _Step(
  radius: 10,
  height: 48,
  paddingStart: 16,
  paddingEnd: 12,
  icon: 24,
  iconGap: 12,
  textAlignment: WrapCrossAlignment.center,
  textGap: 8,
  title: StratumTextStyle.body.s14.semiBold,
  description: StratumTextStyle.body.s14.regular,
);

final _small = _Step(
  radius: 8,
  height: 32,
  paddingStart: 12,
  paddingEnd: 12,
  icon: 16,
  iconGap: 8,
  textAlignment: WrapCrossAlignment.start,
  textGap: 8,
  title: StratumTextStyle.body.s12.semiBold,
  description: StratumTextStyle.body.s12.regular,
);
