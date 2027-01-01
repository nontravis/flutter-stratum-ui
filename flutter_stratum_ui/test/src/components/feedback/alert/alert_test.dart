import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_alert_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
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

// Narrow enough that the description wraps and the actions sit well below
// the close button.
const _narrow = 280.0;
const _figmaFrame = 560.0;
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

Finder get _subject => find.byType(StratumAlert);

Widget _alert({
  FeedbackState? kind,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize? size,
  ThemeMode? themeMode,
}) => StratumAlert(
  title: _title,
  description: _description,
  feedbackState: kind,
  accent: accent,
  size: size,
  themeMode: themeMode,
);

void main() {
  testWidgets('keeps dark content on the amber surface of a strong warning '
      'in the dark theme', (tester) async {
    await tester.pumpWidget(
      darkModePageHost(
        const StratumAlert(
          title: _title,
          description: _description,
          feedbackState: FeedbackState.warning,
          accent: StratumFeedbackAccent.strong,
          link: StratumLinkText(
            text: 'Learn more',
            onPressed: _noop,
            isExternal: false,
          ),
          onClose: _noop,
        ),
      ),
    );

    expectLightContentOnDarkWarning(
      tester,
      _subject,
      title: _title,
      description: _description,
      link: 'Learn more',
    );
  });

  testWidgets(
    'speaks its kind word, title, and description when it appears later',
    (tester) async {
      final rig = AnnounceRig(tester);
      await rig.start();
      await rig.pushSecondScreen();

      await rig.showOnSecondScreen(
        const StratumAlert(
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
        const StratumAlert(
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
      themedHost(const StratumAlert(description: _description)),
    );

    expect(find.text(_title), findsNothing);
    expect(find.text(_description), findsOneWidget);

    await tester.pumpWidget(
      themedHost(const StratumAlert(title: _title, description: _description)),
    );

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('shows its icon by default and hides it when showIcon is false', (
    tester,
  ) async {
    final icon = find.descendant(of: _subject, matching: find.byType(Icon));

    await tester.pumpWidget(
      themedHost(const StratumAlert(description: _description)),
    );

    expect(icon, findsOneWidget);

    await tester.pumpWidget(
      themedHost(
        const StratumAlert(description: _description, showIcon: false),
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
      for (final accent in StratumFeedbackAccent.values) {
        testWidgets('draws the colors of each kind and accent: '
            '${kind.name} ${accent.name}', (tester) async {
          final onColor =
              accent == StratumFeedbackAccent.strong &&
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
      (WidgetSize.large, _large),
      (WidgetSize.medium, _medium),
      (null, _medium),
    ]) {
      testWidgets('draws each size step: ${size?.name ?? 'default'}', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_alert(accent: StratumFeedbackAccent.strong, size: size)),
        );

        final box = tester.getRect(_subject);
        final icon = tester.getRect(find.byType(Icon));
        final text = tester.getRect(
          find.ancestor(
            of: find.text(_description),
            matching: find.byType(ColumnLayout),
          ),
        );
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

  group('StratumAlert accessibility gate', () {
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
        followsThemeModes: true,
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

    Widget withButtons(FeedbackState kind, StratumFeedbackAccent accent) =>
        StratumAlert(
          title: _title,
          description: _description,
          feedbackState: kind,
          accent: accent,
          primaryButton: const StratumButton(label: _retry, onPressed: _noop),
          secondaryButton: const StratumButton(
            label: _dismiss,
            onPressed: _noop,
          ),
        );

    testWidgets('theme look: a medium alert draws its buttons in the light '
        'theme', (tester) async {
      await tester.pumpWidget(
        defaultSetHost(
          withButtons(FeedbackState.info, StratumFeedbackAccent.medium),
          themeMode: ThemeMode.light,
        ),
      );

      final expected = defaultThemeSet.light.color.text.defaults.primary;
      expect(textStyleOf(tester, _retry).color, isSameColorAs(expected));
      expect(textStyleOf(tester, _dismiss).color, isSameColorAs(expected));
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
      order: MessageRowOrder.block,
      cases: [
        for (final accent in StratumFeedbackAccent.values)
          for (final size in [WidgetSize.large, WidgetSize.medium])
            MessageActionCase(
              name: '${accent.name} ${size.name}',
              build: ({primaryButton, secondaryButton, link, themeMode}) =>
                  StratumAlert(
                    title: _title,
                    description: _description,
                    accent: accent,
                    size: size,
                    primaryButton: primaryButton,
                    secondaryButton: secondaryButton,
                    link: link,
                    themeMode: themeMode,
                  ),
              primaryStyle: StratumButtonStyle.shaded,
              secondaryStyle: StratumButtonStyle.ghost,
              buttonSize: size == WidgetSize.large
                  ? WidgetSize.medium
                  : WidgetSize.small,
              linkSize: WidgetSize.medium,
              gap: size == WidgetSize.large ? 12 : 8,
              linkColor: accent == StratumFeedbackAccent.strong
                  ? expectedAlertColors(FeedbackState.info, accent).text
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
          await tester.pumpWidget(themedHost(_alert(size: size)));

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
            child: StratumAlert(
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
      'keyboard and focus: Tab visits the buttons, the link, then the close '
      'button',
      (tester) async {
        await tester.pumpWidget(
          keyboardHost(
            const SizedBox(
              width: _narrow,
              child: StratumAlert(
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
              StratumAlert(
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
              StratumAlert(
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

    testWidgets(
      'keeps the button own color for the X on a strong warning, whose '
      'surface is light',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            const StratumAlert(
              description: _description,
              feedbackState: FeedbackState.warning,
              accent: StratumFeedbackAccent.strong,
              onClose: _noop,
            ),
          ),
        );

        final x = find.descendant(
          of: find.byType(StratumModalCloseButton),
          matching: find.byIcon(PhosphorIconsRegular.x),
        );
        expect(
          tester.widget<Icon>(x).color,
          isSameColorAs(fakeTheme.color.icon.defaults.secondary),
        );
      },
    );
  });

  testWidgets('custom style: a set background shows and the unset colors keep '
      'the theme look', (tester) async {
    const fill = Color(0xFF123456);
    await tester.pumpWidget(
      themedHost(
        const StratumAlert(
          title: _title,
          description: _description,
          customStyle: StratumAlertCustomStyle(background: fill),
        ),
      ),
    );

    final themed = expectedAlertColors(
      FeedbackState.info,
      StratumFeedbackAccent.light,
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
        const StratumAlert(
          title: _title,
          description: _description,
          customStyle: StratumAlertCustomStyle(
            borderColor: border,
            textColor: text,
            iconColor: icon,
          ),
        ),
      ),
    );

    final themed = expectedAlertColors(
      FeedbackState.info,
      StratumFeedbackAccent.light,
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
        const StratumAlert(
          description: _description,
          onClose: _noop,
          customStyle: StratumAlertCustomStyle(iconColor: icon),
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

/// One size step: radius, padding, icon, gaps, and text size in logical
/// pixels.
class _Step {
  const new({
    required this.radius,
    required this.padding,
    required this.icon,
    required this.gap,
    required this.title,
    required this.description,
  });

  final double radius;
  final EdgeInsets padding;
  final double icon;
  final double gap;
  final StratumTextStyle title;
  final StratumTextStyle description;
}

final _large = _Step(
  radius: 10,
  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
  icon: 24,
  gap: 16,
  title: StratumTextStyle.body.s14.semiBold,
  description: StratumTextStyle.paragraph.s14.regular,
);

final _medium = _Step(
  radius: 10,
  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
  icon: 20,
  gap: 8,
  title: StratumTextStyle.body.s14.semiBold,
  description: StratumTextStyle.paragraph.s14.regular,
);
