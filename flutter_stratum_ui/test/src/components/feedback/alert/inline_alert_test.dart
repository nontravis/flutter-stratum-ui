import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart'
    show ClipRectLayer, ColorFilterLayer, Layer, RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_inline_alert_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_text_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';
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

/// The most a channel of a flat fill drifts, as a 0 to 1 fraction: 2 of 255.
const double _flatChannelGap = 2 / 255;

/// [alert] 900 wide on a white page with a 24 px margin, so a backdrop read
/// past the alert's edge shows as white.
Widget _onWhitePage(Widget alert) => defaultSetHost(
  ColoredBox(
    color: const Color(0xFFFFFFFF),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: SizedBox(width: 900, child: alert),
    ),
  ),
  themeMode: ThemeMode.light,
);

/// A strong alert of [size] with a primary and a ghost secondary button.
StratumInlineAlert _strongWithGhost(WidgetSize size) => StratumInlineAlert(
  title: 'Title',
  description: 'Text',
  accent: StratumFeedbackAccent.strong,
  size: size,
  primaryButton: const StratumButton(label: _retry, onPressed: _noop),
  secondaryButton: const StratumButton(label: _dismiss, onPressed: _noop),
);

/// The layers that paint into their own save layer: a color filter or a
/// clip that saves a layer.
List<Layer> _saveLayers(WidgetTester tester) => [
  for (final layer in tester.layers)
    if (layer is ColorFilterLayer ||
        (layer is ClipRectLayer &&
            layer.clipBehavior == Clip.antiAliasWithSaveLayer))
      layer,
];

/// Whether the focused node sits on the ghost button.
bool _ghostHasFocus(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus;
  if (focused == null || focused.context == null) return false;
  final ghost = tester.getRect(_ghost).inflate(1);
  return ghost.contains(focused.rect.topLeft) &&
      ghost.contains(focused.rect.bottomRight);
}

/// The ghost secondary button of [_strongWithGhost].
Finder get _ghost => find.ancestor(
  of: find.text(_dismiss),
  matching: find.byType(StratumButton),
);

Color _pixelAt(RenderedPixels pixels, int x, int y) {
  final i = (y * pixels.width + x) * 4;
  final rgba = pixels.rgba;
  return Color.fromARGB(rgba[i + 3], rgba[i], rgba[i + 1], rgba[i + 2]);
}

Widget _alert({
  FeedbackState? kind,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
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
  testWidgets('keeps dark content on the amber surface of a strong warning '
      'in the dark theme', (tester) async {
    await tester.pumpWidget(
      darkModePageHost(
        const StratumInlineAlert(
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
        StratumInlineAlert(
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

    testWidgets(
      'theme look: a medium inline alert draws its buttons in the light '
      'theme',
      (tester) async {
        await tester.pumpWidget(
          defaultSetHost(
            withButtons(FeedbackState.info, StratumFeedbackAccent.medium),
            themeMode: ThemeMode.light,
          ),
        );

        final expected = defaultThemeSet.light.color.text.defaults.primary;
        expect(textStyleOf(tester, _retry).color, isSameColorAs(expected));
        expect(textStyleOf(tester, _dismiss).color, isSameColorAs(expected));
      },
    );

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
        for (final accent in StratumFeedbackAccent.values)
          for (final size in [WidgetSize.large, WidgetSize.medium])
            MessageActionCase(
              name: '${accent.name} ${size.name}',
              build: ({primaryButton, secondaryButton, link, themeMode}) =>
                  StratumInlineAlert(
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
              buttonSize: WidgetSize.small,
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

    for (final (size, rowHeight) in [
      (WidgetSize.large, 48.0),
      (WidgetSize.medium, 40.0),
    ]) {
      testWidgets(
        'paints the ghost button flat at the minimum row height: ${size.name}',
        (tester) async {
          tester.view.physicalSize = const Size(1000, 200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final pixels = await renderPixels(
            tester,
            _onWhitePage(_strongWithGhost(size)),
          );
          expect(tester.getSize(_subject).height, rowHeight);

          final ghost = tester.getRect(_ghost);
          final x = ghost.left.round() + 2;
          final center = _pixelAt(pixels, x, ghost.center.dy.round());
          for (var y = ghost.top.round(); y < ghost.bottom.round(); y++) {
            expect(
              _pixelAt(pixels, x, y),
              isSameColorAs(center, threshold: _flatChannelGap),
              reason: 'y $y',
            );
          }
        },
        // A desktop target keeps the button at its drawn height, so the row
        // sits at its least height.
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'paints the hovered ghost button flat at the minimum row height: '
        '${size.name}',
        (tester) async {
          tester.view.physicalSize = const Size(1000, 200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final boundary = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: _onWhitePage(_strongWithGhost(size)),
            ),
          );
          await tester.pump();
          expect(tester.getSize(_subject).height, rowHeight);
          final ghost = tester.getRect(_ghost);
          // Inside the button's side padding: clear of its rounded corners
          // and of its label.
          final x = tester.getRect(find.text(_dismiss)).left.round() - 2;
          final centerY = ghost.center.dy.round();
          final rest = await pixelsOf(tester, find.byKey(boundary));

          final gesture = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await gesture.addPointer(location: Offset.zero);
          addTearDown(gesture.removePointer);
          await gesture.moveTo(ghost.center);
          await tester.pumpAndSettle();
          final pixels = await pixelsOf(tester, find.byKey(boundary));

          final center = _pixelAt(pixels, x, centerY);
          expect(
            center,
            isNot(isSameColorAs(_pixelAt(rest, x, centerY))),
            reason: 'the hover fill shows',
          );
          for (var y = ghost.top.round(); y < ghost.bottom.round(); y++) {
            expect(
              _pixelAt(pixels, x, y),
              isSameColorAs(center, threshold: _flatChannelGap),
              reason: 'y $y',
            );
          }
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );

      testWidgets(
        'paints the pressed ghost button flat at the minimum row height, and '
        'isolates the alert only while the press blurs: ${size.name}',
        (tester) async {
          tester.view.physicalSize = const Size(1000, 200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final boundary = GlobalKey();
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              child: _onWhitePage(_strongWithGhost(size)),
            ),
          );
          await tester.pump();
          expect(tester.getSize(_subject).height, rowHeight);
          expect(_saveLayers(tester), isEmpty, reason: 'at rest');
          final ghost = tester.getRect(_ghost);
          final x = tester.getRect(find.text(_dismiss)).left.round() - 2;
          final centerY = ghost.center.dy.round();
          final rest = await pixelsOf(tester, find.byKey(boundary));

          Future<void> expectFlatColumn(String when) async {
            final pixels = await pixelsOf(tester, find.byKey(boundary));
            final center = _pixelAt(pixels, x, centerY);
            for (var y = ghost.top.round(); y < ghost.bottom.round(); y++) {
              expect(
                _pixelAt(pixels, x, y),
                isSameColorAs(center, threshold: _flatChannelGap),
                reason: '$when, y $y',
              );
            }
          }

          final gesture = await tester.startGesture(ghost.center);
          await tester.pumpAndSettle();
          expect(
            _pixelAt(await pixelsOf(tester, find.byKey(boundary)), x, centerY),
            isNot(isSameColorAs(_pixelAt(rest, x, centerY))),
            reason: 'the press fill shows',
          );
          await expectFlatColumn('pressed');
          expect(_saveLayers(tester), isNotEmpty, reason: 'pressed');

          await gesture.up();
          await tester.pump(const Duration(milliseconds: 16));
          await expectFlatColumn('releasing');
          await tester.pumpAndSettle();
          expect(_saveLayers(tester), isEmpty, reason: 'released');
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }

    testWidgets(
      'keyboard and focus: holding Space on the focused ghost button in the '
      'medium row paints its whole focus ring',
      (tester) async {
        tester.view.physicalSize = const Size(1000, 200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          // The app's shortcuts move focus on Tab and press on Space.
          RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              home: _onWhitePage(_strongWithGhost(WidgetSize.medium)),
            ),
          ),
        );
        for (var tab = 0; tab < 8 && !_ghostHasFocus(tester); tab++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }
        expect(_ghostHasFocus(tester), isTrue);
        final ghost = tester.getRect(_ghost);
        final alert = tester.getRect(_subject);
        // The ring reaches past the alert's top and bottom edges here.
        final rows = [alert.top.round() - 1, alert.bottom.round()];
        final x = ghost.center.dx.round();
        final focused = await pixelsOf(tester, find.byKey(boundary));
        for (final y in rows) {
          expect(
            _pixelAt(focused, x, y),
            isNot(isSameColorAs(const Color(0xFFFFFFFF))),
            reason: 'the ring shows at y $y',
          );
        }

        await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        final held = await pixelsOf(tester, find.byKey(boundary));
        await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();

        for (final y in rows) {
          expect(
            _pixelAt(held, x, y),
            isSameColorAs(_pixelAt(focused, x, y), threshold: _flatChannelGap),
            reason: 'y $y',
          );
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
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

        expect(await tabStops(tester, 4), [
          _learnMore,
          _dismiss,
          _retry,
          'close',
        ]);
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
              StratumInlineAlert(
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
    'the icon and the close button at the top, once the description drops '
    'under the title',
    (tester) async {
      final word = 'W' * 12;
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 560,
            child: StratumInlineAlert(
              title: _title,
              description: word,
              size: WidgetSize.large,
              primaryButton: const StratumButton(
                label: _retry,
                onPressed: _noop,
              ),
              secondaryButton: const StratumButton(
                label: 'Undo',
                onPressed: _noop,
              ),
              onClose: _noop,
            ),
          ),
        ),
      );

      final top = tester.getRect(_subject).top + _large.paddingTop;
      final text = tester.getRect(find.byType(MessageTextRow));
      final actions = tester.getRect(find.byType(MessageActionRow));
      expect(tester.getTopLeft(find.text(_title)).dy, top + 4);
      expect(tester.getTopLeft(find.text(word)).dy, top + 36);
      expect(actions.left, greaterThan(text.right));
      expect(actions.top, top + 16);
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

  group('two rows', () {
    testWidgets('wraps a long description to more lines and never cuts it '
        'short', (tester) async {
      const long =
          'The file was not uploaded, so the changes are still waiting on '
          'this device until the connection comes back.';
      await tester.pumpWidget(themedHost(_twoRows()));
      final oneLine = tester.getSize(find.text(_short)).height;
      await tester.pumpWidget(themedHost(_twoRows(description: long)));

      final paragraph = tester.renderObject<RenderParagraph>(find.text(long));
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(tester.getSize(find.text(long)).height, greaterThan(oneLine * 2));
    });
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

/// A description that keeps to one line at a width of 320.
const _short = 'Not saved.';

/// The height of the first row's boxes: the icon's, the text's, and the
/// close button's.
const _lineHeight = 32.0;

/// A 320 px wide alert of [size] whose buttons do not fit beside its text
/// and fit on one row under it.
Widget _twoRows({
  WidgetSize size = WidgetSize.large,
  String description = _short,
}) => SizedBox(
  width: 320,
  child: StratumInlineAlert(
    description: description,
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
  paddingEnd: 12,
  icon: 20,
  iconGap: 8,
  textPadding: 4,
  textGap: 8,
  title: StratumTextStyle.body.s14.semiBold,
  description: StratumTextStyle.body.s14.regular,
);
