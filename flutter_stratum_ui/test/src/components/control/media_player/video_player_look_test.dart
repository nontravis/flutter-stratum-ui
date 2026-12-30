import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_float_bar.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_parts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/explore_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/inter_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

const _past = Duration(seconds: 25);
const _length = Duration(seconds: 51);

/// What the design draws at one of its two sizes.
class _Drawn {
  const new({
    required this.size,
    required this.box,
    required this.button,
    required this.glyph,
    required this.text,
    required this.line,
    required this.letterSpacing,
    required this.rightGroup,
    required this.time,
    required this.leftGroup,
    required this.scrubberGap,
    required this.scrubberInset,
    required this.scrubberWidth,
    required this.fadedHeight,
    required this.floatPanel,
    required this.floatTimelineInset,
    required this.floatTimelineGap,
    required this.floatScrubber,
    required this.badge,
    required this.badgeRadius,
    required this.badgeGlyph,
  });

  final WidgetSize size;
  final Size box;
  final double button;
  final double glyph;
  final double text;
  final double line;
  final double letterSpacing;
  final double rightGroup;

  /// The times with their mark, and the group that holds them and play.
  final double time;
  final double leftGroup;
  final double scrubberGap;
  final double scrubberInset;
  final double scrubberWidth;
  final double fadedHeight;
  final Size floatPanel;
  final double floatTimelineInset;
  final double floatTimelineGap;
  final double floatScrubber;
  final double badge;
  final double badgeRadius;
  final double badgeGlyph;
}

const _large = _Drawn(
  size: WidgetSize.large,
  box: Size(480, 360),
  button: 48.0,
  glyph: 24.0,
  text: 14.0,
  line: 24.0,
  letterSpacing: -0.084,
  rightGroup: 148.0,
  time: 91.0,
  leftGroup: 147.0,
  scrubberGap: 12.0,
  scrubberInset: 16.0,
  scrubberWidth: 432.0,
  fadedHeight: 110.0,
  floatPanel: Size(464, 56),
  floatTimelineInset: 8.0,
  floatTimelineGap: 12.0,
  floatScrubber: 127.0,
  badge: 40.0,
  badgeRadius: 20.0,
  badgeGlyph: 24.0,
);
const _small = _Drawn(
  size: WidgetSize.small,
  box: Size(280, 210),
  button: 32.0,
  glyph: 16.0,
  text: 12.0,
  line: 16.0,
  letterSpacing: 0.06,
  rightGroup: 100.0,
  time: 80.0,
  leftGroup: 120.0,
  scrubberGap: 8.0,
  scrubberInset: 10.0,
  scrubberWidth: 244.0,
  fadedHeight: 90.0,
  floatPanel: Size(264, 40),
  floatTimelineInset: 0.0,
  floatTimelineGap: 8.0,
  floatScrubber: 25.0,
  badge: 24.0,
  badgeRadius: 12.0,
  badgeGlyph: 16.0,
);

/// A phone window, where the design's type sizes apply, and the design's font,
/// whose digits give the design its time and track widths.
Future<void> _useDesignTextAndWindow(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(520, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await registerInter(tester);
}

/// The player at the design's own width, its box unstretched, in an app that
/// holds the light and dark themes.
Future<void> _pump(
  WidgetTester tester,
  FakeVideoPlaybackController controller, {
  required WidgetSize size,
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  ThemeMode themeMode = ThemeMode.light,
  StratumVideoPlayerCustomStyle? customStyle,
  StratumThemeSet? themes,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: StratumThemeApplication(
        themes: inInterSet(themes ?? mediumThemes),
        themeMode: themeMode,
        child: Material(
          child: HitOnlyRegion(
            child: Center(
              child: UnconstrainedBox(
                child: video(
                  controller,
                  style: style,
                  size: size,
                  customStyle: customStyle,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A clip that was played and stands part way, so its player has its bar.
FakeVideoPlaybackController _paused() =>
    readyVideo(duration: _length, position: _past);

/// The theme as the bar reads it, which is always the dark one.
StratumTheme _dark(WidgetTester tester) => StratumTheme.of(
  tester.element(find.byType(StratumVideoPlayer)),
  themeMode: ThemeMode.dark,
);

/// The style of each layout of the player.
Iterable<WidgetStyle> _styles(WidgetTester tester) => tester
    .widgetList<ContainerLayout>(
      find.descendant(
        of: find.byType(StratumVideoPlayer),
        matching: find.byType(ContainerLayout),
      ),
    )
    .map((layout) => layout.style)
    .nonNulls;

/// The box: the one layout with a border on the player's edge.
WidgetStyle _box(WidgetTester tester) => _styles(tester)
    .lastWhere((style) => style.border != null && style.backgroundBlur == null);

/// The faded bar's ground.
LinearGradient _gradient(WidgetTester tester) =>
    _styles(tester)
            .firstWhere((style) => style.backgroundGradient != null)
            .backgroundGradient!
        as LinearGradient;

/// The floating bar's panel.
Finder get _panel => find.byWidgetPredicate(
  (widget) =>
      widget is ContainerLayout &&
      widget.style?.backgroundBlur != null &&
      widget.style?.border != null &&
      widget.child is SizedBox &&
      (widget.child! as SizedBox).width == double.infinity,
);

/// The pressable surface of the button that [icon] stands on.
WidgetStyle _surface(WidgetTester tester, IconData icon) => tester
    .widgetList<ContainerLayout>(
      find.ancestor(
        of: find.byIcon(icon),
        matching: find.byType(ContainerLayout),
      ),
    )
    .firstWhere((layout) => layout.interaction != null)
    .style!;

Color? _layer(WidgetTester tester, Key key) =>
    tester.widget<ContainerLayout>(find.byKey(key)).style?.backgroundColor;

TextStyle _textOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

/// What a press on the scrubber can hit, on the screen.
Rect _scrubberTarget(WidgetTester tester) {
  final target = tester.renderObject<RenderTapTargetPadding>(
    find.descendant(
      of: find.byType(MediaScrubber),
      matching: find.byType(TapTargetPadding),
    ),
  );
  return MatrixUtils.transformRect(
    target.getTransformTo(null),
    target.grownRect,
  );
}

/// The slider of the scrubber, as a screen reader meets it.
final Finder _scrubberSlider = find.descendant(
  of: find.byType(MediaScrubber),
  matching: find.byType(SliderHandleNode),
);

/// The English caption that shows at [_past].
const String _caption = 'One line\nand a much longer second line';

const List<IconData> _buttonIcons = [
  PhosphorIconsFill.play,
  PhosphorIconsFill.speakerSimpleHigh,
  PhosphorIconsFill.gear,
  PhosphorIconsRegular.cornersOut,
];

void _expectBox(WidgetTester tester, Size size, String reason) {
  final theme = StratumTheme.of(
    tester.element(find.byType(StratumVideoPlayer)),
  );
  expect(tester.getSize(find.byType(StratumVideoPlayer)), size, reason: reason);
  final box = _box(tester);
  expect(
    box.border,
    Border.all(color: theme.color.border.defaults.normal, width: 0.5),
    reason: reason,
  );
  expect(
    box.borderRadius,
    BorderRadius.circular(theme.radius.md),
    reason: reason,
  );
  // The clip of the picture and of what lies over it; the floating bar has
  // one of its own.
  final ofBar = find
      .descendant(
        of: find.byType(VideoFloatBar),
        matching: find.byType(ClipRRect),
      )
      .evaluate()
      .toSet();
  expect(
    find
        .descendant(
          of: find.byType(StratumVideoPlayer),
          matching: find.byType(ClipRRect),
        )
        .evaluate()
        .where((element) => !ofBar.contains(element))
        .map((element) => (element.widget as ClipRRect).borderRadius),
    everyElement(BorderRadius.circular(theme.radius.md)),
    reason: reason,
  );
  // The picture stands on black in every style.
  expect(
    tester
        .widgetList<ColoredBox>(
          find.descendant(
            of: find.byType(StratumVideoPlayer),
            matching: find.byType(ColoredBox),
          ),
        )
        .map((box) => box.color),
    contains(theme.transparent.black.p100),
    reason: reason,
  );
}

/// The four buttons of a bar: each its size, a ghost, and its filled glyph.
void _expectButtons(WidgetTester tester, _Drawn drawn, String reason) {
  final theme = _dark(tester);
  final isSmall = drawn.size == WidgetSize.small;
  expect(
    find.byType(IconButtonFrame),
    findsNWidgets(_buttonIcons.length),
    reason: reason,
  );
  for (final icon in _buttonIcons) {
    final at = '$reason $icon';
    expect(find.byIcon(icon), findsOneWidget, reason: at);
    final surface = _surface(tester, icon);
    expect(
      surface.borderRadius,
      BorderRadius.circular(isSmall ? theme.radius.sm : theme.radius.md),
      reason: at,
    );
    expect(
      surface.padding,
      EdgeInsets.all(isSmall ? theme.space.xs2 : theme.space.sm),
      reason: at,
    );
    expect(surface.backgroundColor, isNull, reason: at);
    expect(surface.border, isNull, reason: at);
    expect(
      tester.getSize(
        find.ancestor(
          of: find.byIcon(icon),
          matching: find.byType(IconButtonFrame),
        ),
      ),
      Size.square(drawn.button),
      reason: at,
    );
    final glyph = tester.widget<Icon>(find.byIcon(icon));
    expect(glyph.size, drawn.glyph, reason: at);
    expect(glyph.color, theme.color.text.defaults.primaryOnColor, reason: at);
  }
}

/// The time [text]: its size, weight, line height, and color at [alpha].
void _expectTime(
  WidgetTester tester,
  String text,
  _Drawn drawn, {
  required double alpha,
  required String reason,
}) {
  final at = '$reason $text';
  final style = _textOf(tester, text);
  final theme = _dark(tester);
  final token =
      (drawn.size == WidgetSize.small
              ? StratumTextStyle.body.s12.medium
              : StratumTextStyle.body.s14.medium)
          .build(tester.element(find.byType(StratumVideoPlayer)));
  expect(style.fontSize, drawn.text, reason: at);
  expect(token.fontWeight, FontWeight.w500, reason: at);
  expect(
    (style.fontWeight, style.fontFamily),
    (token.fontWeight, token.fontFamily),
    reason: at,
  );
  expect(
    style.height! * style.fontSize!,
    closeTo(drawn.line, 0.01),
    reason: at,
  );
  expect(style.letterSpacing, closeTo(drawn.letterSpacing, 0.001), reason: at);

  final on = theme.color.text.defaults.primaryOnColor;
  expect(style.color, on.withValues(alpha: on.a * alpha), reason: at);
  expect(tester.getSize(find.text(text)).height, drawn.line, reason: at);
}

/// The scrubber's track: 2 px white at 40%, its handle hidden at rest.
void _expectTrack(WidgetTester tester, WidgetSize size, String reason) {
  final theme = _dark(tester);
  final track = tester.widget<StratumTrackHorizontal>(
    find.byType(StratumTrackHorizontal),
  );
  expect(track.size, size, reason: reason);
  expect(track.colored, isFalse, reason: reason);
  expect(track.showHandleOnlyInUse, isTrue, reason: reason);
  expect(tester.getSize(find.byKey(railKey)).height, 2, reason: reason);
  expect(_layer(tester, railKey), theme.transparent.white.p40, reason: reason);
}

void _expectFadedBar(WidgetTester tester, _Drawn drawn, String reason) {
  final theme = _dark(tester);
  final box = tester.getRect(find.byType(StratumVideoPlayer));
  final play = tester.getRect(find.byType(IconButtonFrame).first);
  final buttons = [
    for (var i = 1; i < 4; i++)
      tester.getRect(find.byType(IconButtonFrame).at(i)),
  ];
  final scrubber = tester.getRect(find.byType(MediaScrubber));
  final past = tester.getRect(find.text('00:25'));
  final mark = tester.getRect(find.text('/'));
  final total = tester.getRect(find.text('00:51'));

  // The bar's own padding: 40 above, 8 at the sides and below.
  expect(play.left - box.left, 8, reason: reason);
  expect(box.right - buttons.last.right, 8, reason: reason);
  expect(box.bottom - play.bottom, 8, reason: reason);
  expect(play.height, drawn.button, reason: reason);
  final gradient = _gradient(tester);
  final black = theme.transparent.black.p80;
  expect(gradient.colors, [
    black.withValues(alpha: 0),
    black,
    black,
  ], reason: reason);
  expect(scrubber.height, 2, reason: reason);
  final height = drawn.fadedHeight;
  expect(gradient.stops, [
    0.131,
    moreOrLessEquals(drawn.size == WidgetSize.large ? 40 / height : 0.433),
    1,
  ], reason: reason);
  expect(box.bottom - scrubber.top, height - 40, reason: reason);

  // The scrubber on its own row.
  expect(scrubber.left - box.left, 8 + drawn.scrubberInset, reason: reason);
  expect(box.right - scrubber.right, 8 + drawn.scrubberInset, reason: reason);
  expect(scrubber.width, drawn.scrubberWidth, reason: reason);
  expect(play.top - scrubber.bottom, drawn.scrubberGap, reason: reason);

  // The buttons and the times.
  expect(past.left - play.right, 8, reason: reason);
  expect(mark.left - past.right, 4, reason: reason);
  expect(total.left - mark.right, 4, reason: reason);
  // The test's face draws the digits within 2 px of the design's.
  expect(total.right - past.left, closeTo(drawn.time, 2), reason: reason);
  expect(total.right - play.left, closeTo(drawn.leftGroup, 2), reason: reason);
  expect(
    buttons.last.right - buttons.first.left,
    drawn.rightGroup,
    reason: reason,
  );
  expect(buttons[1].left - buttons[0].right, 2, reason: reason);
  expect(
    buttons[0].left - total.right,
    greaterThanOrEqualTo(24),
    reason: reason,
  );
  for (final part in [past, mark, total, ...buttons]) {
    expect(part.center.dy, moreOrLessEquals(play.center.dy), reason: reason);
  }
  _expectTime(tester, '00:25', drawn, alpha: 1, reason: reason);
  _expectTime(tester, '/', drawn, alpha: 0.6, reason: reason);
  _expectTime(tester, '00:51', drawn, alpha: 0.6, reason: reason);
  _expectTrack(tester, WidgetSize.small, reason);
  // The caption's dark box stands 8 px above the bar.
  final caption = find
      .ancestor(of: find.text(_caption), matching: find.byType(ContainerLayout))
      .first;
  expect(
    tester.getTopLeft(find.byType(VideoPlayerControls)).dy -
        tester.getBottomLeft(caption).dy,
    theme.space.xs2,
    reason: reason,
  );
}

void _expectFloatBar(WidgetTester tester, _Drawn drawn, String reason) {
  final theme = _dark(tester);
  final box = tester.getRect(find.byType(StratumVideoPlayer));
  final panel = tester.getRect(_panel);
  final style = tester.widget<ContainerLayout>(_panel).style!;
  final play = tester.getRect(find.byType(IconButtonFrame).first);
  final count = tester.widgetList(find.byType(IconButtonFrame)).length;
  final buttons = [
    for (var i = 1; i < count; i++)
      tester.getRect(find.byType(IconButtonFrame).at(i)),
  ];
  final past = tester.getRect(find.text('00:25'));
  final total = tester.getRect(find.text('00:51'));
  final scrubber = tester.getRect(find.byType(MediaScrubber));

  expect(panel.size, drawn.floatPanel, reason: reason);
  expect(panel.left - box.left, 8, reason: reason);
  expect(box.bottom - panel.bottom, 8, reason: reason);
  expect(style.backgroundColor, theme.transparent.black.p80, reason: reason);
  expect(
    style.border,
    Border.all(color: theme.transparent.white.p25, width: 0.5),
    reason: reason,
  );
  expect(
    style.borderRadius,
    BorderRadius.circular(
      drawn.size == WidgetSize.large ? theme.radius.lg : theme.radius.md,
    ),
    reason: reason,
  );
  expect(style.backgroundBlur!.sigmaX, 12, reason: reason);
  expect(style.backgroundBlur!.sigmaY, 12, reason: reason);
  expect(play.left - panel.left, 4, reason: reason);
  expect(play.top - panel.top, 4, reason: reason);
  expect(panel.right - buttons.last.right, 4, reason: reason);
  expect(past.left - play.right, 8 + drawn.floatTimelineInset, reason: reason);
  expect(scrubber.left - past.right, drawn.floatTimelineGap, reason: reason);
  expect(total.left - scrubber.right, drawn.floatTimelineGap, reason: reason);
  expect(
    buttons.first.left - total.right,
    8 + drawn.floatTimelineInset,
    reason: reason,
  );
  expect(
    buttons.last.right - buttons.first.left,
    drawn.rightGroup,
    reason: reason,
  );
  expect(buttons[1].left - buttons[0].right, 2, reason: reason);
  // What the parts leave, within the test face's digits.
  expect(scrubber.width, closeTo(drawn.floatScrubber, 3), reason: reason);
  expect(find.text('/'), findsNothing, reason: reason);
  _expectTime(tester, '00:25', drawn, alpha: 1, reason: reason);
  _expectTime(tester, '00:51', drawn, alpha: 0.6, reason: reason);
  _expectTrack(tester, WidgetSize.large, reason);
}

/// A drag on the scrubber shows its time on the tooltip fill, which stays the
/// dark one.
Future<void> _expectTooltip(WidgetTester tester, String reason) async {
  final drag = await tester.startGesture(
    tester.getCenter(find.byType(MediaScrubber)),
  );
  await drag.moveBy(const Offset(20, 0));
  await tester.pumpAndSettle();
  final bubble = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(StratumSimpleTooltip),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  expect(
    (bubble.decoration as ShapeDecoration).color,
    _dark(tester).color.background.control.tooltip,
    reason: reason,
  );
  await drag.up();
  await tester.pumpAndSettle();
}

/// Each thing a field of the player's custom style can change.
Map<String, Object?> _look(WidgetTester tester, {required bool isFloat}) {
  final box = _box(tester);
  return {
    'bar': isFloat
        ? tester.widget<ContainerLayout>(_panel).style!.backgroundColor
        : _gradient(tester).colors.last,
    'time': _textOf(tester, '00:25').color,
    'length': _textOf(tester, '00:51').color,
    for (final icon in _buttonIcons)
      '$icon': tester.widget<Icon>(find.byIcon(icon)).color,
    'button': _surface(tester, PhosphorIconsFill.play).backgroundColor,
    'border': box.border!.top.color,
    'radius': box.borderRadius,
    'rail': _layer(tester, railKey),
    'fill': _layer(tester, fillKey),
    'captionBackground': _styles(tester)
        .firstWhere(
          (style) => style.padding != null && style.backgroundColor != null,
        )
        .backgroundColor,
    'captionColor': _textOf(tester, _caption).color,
  };
}

void main() {
  const modes = [ThemeMode.light, ThemeMode.dark];

  testWidgets('the video player draws its Figma controls in each style and '
      'size', (tester) async {
    await _useDesignTextAndWindow(tester);
    for (final mode in modes) {
      for (final drawn in [_large, _small]) {
        for (final style in [
          StratumVideoPlayerStyle.faded,
          StratumVideoPlayerStyle.float,
        ]) {
          await tester.pumpWidget(const SizedBox());
          await _pump(
            tester,
            _paused()..setCaption(englishTrack),
            size: drawn.size,
            style: style,
            themeMode: mode,
          );
          final reason = '${mode.name} ${style.name} ${drawn.size.name}';
          _expectBox(tester, drawn.box, reason);
          _expectButtons(tester, drawn, reason);
          expect(find.byType(VideoPlayBadge), findsNothing, reason: reason);
          style == StratumVideoPlayerStyle.faded
              ? _expectFadedBar(tester, drawn, reason)
              : _expectFloatBar(tester, drawn, reason);
          await _expectTooltip(tester, reason);
        }
      }
    }
  });

  testWidgets(
    'the small floating scrubber is drawn narrower than 24 px at 280 px, and '
    'a 24 px target covers the clip from its start to its end',
    (tester) async {
      await _useDesignTextAndWindow(tester);
      final controller = _paused();
      await _pump(
        tester,
        controller,
        size: WidgetSize.small,
        style: StratumVideoPlayerStyle.float,
      );
      final drawn = tester.getRect(find.byType(MediaScrubber));
      expect(drawn.width, inInclusiveRange(20, 23.9));
      final target = _scrubberTarget(tester);
      expect(target.width, greaterThanOrEqualTo(24));

      final first = target.centerLeft + const Offset(0.1, 0);
      final last = target.centerRight - const Offset(0.1, 0);
      for (final (from, to, end) in [
        (first, last, _length),
        (last, first, Duration.zero),
      ]) {
        final gesture = await tester.startGesture(
          from,
          kind: PointerDeviceKind.mouse,
        );
        await gesture.moveTo(to);
        await gesture.up();
        await tester.pumpAndSettle();

        expect(controller.value.position, end, reason: '$from to $to');
        expect(controller.commands, isNot(contains('play')));
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'from 520 to 100 px no floating bar overflows, and its scrubber takes '
    '24 px while a control can still drop',
    (tester) async {
      await _useDesignTextAndWindow(tester);
      tester.view.physicalSize = const Size(600, 844);
      final controller = _paused();
      for (final size in [WidgetSize.large, WidgetSize.small]) {
        // A live player that changed its size would still be on its way there.
        await tester.pumpWidget(const SizedBox());
        for (var width = 520.0; width >= 100; width--) {
          await tester.pumpWidget(
            playerHost(
              theme: inInter(fakeTheme),
              video(
                controller,
                style: StratumVideoPlayerStyle.float,
                size: size,
              ),
              width: width,
            ),
          );
          final reason = '${size.name} at $width';
          expect(tester.takeException(), isNull, reason: reason);
          final canDrop = find
              .byWidgetPredicate(
                (widget) =>
                    widget is Icon &&
                    (widget.icon == PhosphorIconsFill.speakerSimpleHigh ||
                        widget.icon == PhosphorIconsFill.gear),
              )
              .evaluate()
              .isNotEmpty;
          if (!canDrop && find.text('00:51').evaluate().isEmpty) continue;
          expect(
            _scrubberTarget(tester).width,
            greaterThanOrEqualTo(24),
            reason: reason,
          );
        }
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('the scrubber of each bar is a 24 px target or more to a screen '
      'reader, at its drawn widths', (tester) async {
    final semantics = tester.ensureSemantics();
    await _useDesignTextAndWindow(tester);
    for (final drawn in [_large, _small]) {
      for (final style in [
        StratumVideoPlayerStyle.faded,
        StratumVideoPlayerStyle.float,
      ]) {
        final reason = '${style.name} ${drawn.size.name}';
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, _paused(), size: drawn.size, style: style);

        final node = tester.getSemantics(_scrubberSlider);
        expect(node.rect.width, greaterThanOrEqualTo(24), reason: reason);
        expect(node.rect.height, greaterThanOrEqualTo(24), reason: reason);
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(
              size: Size(24, 24),
              link: 'https://www.w3.org/TR/WCAG22/#target-size-minimum',
            ),
          ),
          reason: reason,
        );
      }
    }
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'a finger that explores each bar meets the scrubber over its whole node, '
    'and each button keeps its own',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _useDesignTextAndWindow(tester);
      for (final drawn in [_large, _small]) {
        for (final style in [
          StratumVideoPlayerStyle.faded,
          StratumVideoPlayerStyle.float,
        ]) {
          final reason = '${style.name} ${drawn.size.name}';
          await tester.pumpWidget(const SizedBox());
          await _pump(tester, _paused(), size: drawn.size, style: style);
          final buttons = buttonNodesOf(tester);

          expectFingerMeets(
            tester,
            tester.getSemantics(_scrubberSlider),
            neighbours: buttons,
            reason: reason,
          );
          // The scrubber's room takes no point of a button.
          final scrubber = tester.getSemantics(_scrubberSlider).id;
          for (final button in buttons) {
            final rect = screenRectOf(tester, button);
            for (final point in probePoints(rect).values) {
              expect(
                exploreAt(tester, point)?.id,
                isNot(scrubber),
                reason: '$reason ${button.label} $point',
              );
            }
          }
        }
      }
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('the no-control video draws its badge in each size and no '
      'control', (tester) async {
    await _useDesignTextAndWindow(tester);
    for (final mode in modes) {
      for (final drawn in [_large, _small]) {
        final reason = '${mode.name} ${drawn.size.name}';
        final controller = _paused();
        await tester.pumpWidget(const SizedBox());
        await _pump(
          tester,
          controller,
          size: drawn.size,
          style: StratumVideoPlayerStyle.noControl,
          themeMode: mode,
        );
        _expectBox(tester, drawn.box, reason);
        final theme = _dark(tester);
        expect(find.byType(IconButtonFrame), findsNothing, reason: reason);
        expect(find.byType(MediaScrubber), findsNothing, reason: reason);
        expect(find.byType(VideoPlayerControls), findsNothing, reason: reason);
        expect(find.byType(Text), findsNothing, reason: reason);
        final glyph = find.descendant(
          of: find.byType(VideoPlayBadge),
          matching: find.byType(Icon),
        );
        final icon = tester.widget<Icon>(glyph);
        expect(icon.icon, PhosphorIconsFill.play, reason: reason);
        expect(icon.size, drawn.badgeGlyph, reason: reason);
        expect(
          icon.color,
          theme.color.icon.defaults.primaryOnColor,
          reason: reason,
        );
        final badge = tester.widget<ContainerLayout>(
          find
              .ancestor(of: glyph, matching: find.byType(ContainerLayout))
              .first,
        );
        expect(badge.style!.width, drawn.badge, reason: reason);
        expect(badge.style!.height, drawn.badge, reason: reason);
        expect(
          badge.style!.borderRadius,
          BorderRadius.circular(drawn.badgeRadius),
          reason: reason,
        );
        expect(
          badge.style!.backgroundColor,
          theme.transparent.black.p40,
          reason: reason,
        );
        expect(
          tester
              .widget<ColoredBox>(
                find.descendant(
                  of: find.byType(VideoPlayBadge),
                  matching: find.byType(ColoredBox),
                ),
              )
              .color,
          theme.transparent.black.p30,
          reason: reason,
        );
        expect(
          tester.getCenter(glyph),
          tester.getCenter(find.byType(StratumVideoPlayer)),
          reason: reason,
        );

        controller.value = controller.value.copyWith(
          phase: MediaPlaybackPhase.failed,
          failure: const MediaPlaybackFailure(canRetry: true),
          isPlaying: false,
        );
        await tester.pumpAndSettle();

        final panel = _styles(tester).firstWhere(
          (style) => style.backgroundColor == theme.transparent.black.p80,
        );
        expect(
          panel.padding,
          EdgeInsetsDirectional.fromSTEB(
            theme.space.md,
            theme.space.xs2,
            theme.space.xs2,
            theme.space.xs2,
          ),
          reason: reason,
        );
        expect(
          panel.borderRadius,
          BorderRadius.circular(
            drawn.size == WidgetSize.small ? theme.radius.md : theme.radius.lg,
          ),
          reason: reason,
        );
        expect(find.byType(VideoPlayBadge), findsNothing, reason: reason);
        final dim = find.ancestor(
          of: find.byType(VideoBareFailure),
          matching: find.byType(ColoredBox),
        );
        expect(
          tester.widget<ColoredBox>(dim.first).color,
          theme.transparent.black.p30,
          reason: reason,
        );
        expect(tester.getSize(dim.first), drawn.box, reason: reason);
        // The message starts 16 px inside the panel.
        expect(
          tester.getRect(find.text('Video unavailable')).left -
              tester
                  .getRect(
                    find
                        .ancestor(
                          of: find.byType(VideoBareFailure),
                          matching: find.byType(ContainerLayout),
                        )
                        .first,
                  )
                  .left,
          16,
          reason: reason,
        );
      }
    }
  });

  testWidgets('before the first play and through the load, a video with a bar '
      'keeps its picture light under the badge', (tester) async {
    await _useDesignTextAndWindow(tester);
    for (final style in [
      StratumVideoPlayerStyle.faded,
      StratumVideoPlayerStyle.float,
    ]) {
      final controller = idleVideo();
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, controller, size: _large.size, style: style);
      final shade = find.descendant(
        of: find.byType(VideoPlayBadge),
        matching: find.byType(ColoredBox),
      );
      expect(find.byType(VideoPlayBadge), findsOneWidget, reason: style.name);
      expect(shade, findsNothing, reason: style.name);

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.loading,
      );
      await tester.pump();

      expect(shade, findsNothing, reason: '${style.name} loading');
    }
  });

  testWidgets("Retry takes the app's theme mode in every bar, so it is the "
      "blue of the page's primary buttons", (tester) async {
    await _useDesignTextAndWindow(tester);
    for (final mode in modes) {
      for (final style in StratumVideoPlayerStyle.values) {
        final reason = '${mode.name} ${style.name}';
        final controller = _paused();
        await tester.pumpWidget(const SizedBox());
        await _pump(
          tester,
          controller,
          size: _large.size,
          style: style,
          themeMode: mode,
        );
        controller.value = controller.value.copyWith(
          phase: MediaPlaybackPhase.failed,
          failure: const MediaPlaybackFailure(canRetry: true),
        );
        await tester.pumpAndSettle();

        final context = tester.element(find.byType(StratumVideoPlayer));
        final fill = tester
            .widgetList<ContainerLayout>(
              find.descendant(
                of: find.byType(StratumButton),
                matching: find.byType(ContainerLayout),
              ),
            )
            .map((layout) => layout.style?.backgroundColor)
            .nonNulls
            .first;
        expect(
          fill,
          StratumTheme.of(context, themeMode: mode).color.button.primary.normal,
          reason: reason,
        );
        expect(
          tester.widget<Text>(find.text('Video unavailable')).style!.color,
          _dark(tester).color.text.defaults.primaryOnColor,
          reason: reason,
        );
      }
    }
  });

  testWidgets('the faded shade begins where Figma begins it, with a bar and '
      'with a failure line, and is whole behind the controls', (tester) async {
    await _useDesignTextAndWindow(tester);
    // Above the foot of the picture, in the Figma frames.
    for (final (drawn, played, failed) in [
      (_large, 95.6, 83.4),
      (_small, 78.2, 69.4),
    ]) {
      final controller = _paused();
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, controller, size: drawn.size);

      for (final (state, begins) in [('played', played), ('failed', failed)]) {
        final reason = '${drawn.size.name} $state';
        if (state == 'failed') {
          controller.value = controller.value.copyWith(
            phase: MediaPlaybackPhase.failed,
            failure: const MediaPlaybackFailure(canRetry: true),
          );
          await tester.pumpAndSettle();
        }
        final shade = find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout &&
              widget.style?.backgroundGradient != null,
        );
        final gradient =
            tester.widget<ContainerLayout>(shade).style!.backgroundGradient!
                as LinearGradient;
        final height = tester.getSize(shade).height;

        expect(
          height * (1 - gradient.stops![0]),
          closeTo(begins, 0.5),
          reason: reason,
        );
        // The controls start 40 px below the top of the bar.
        expect(
          height * gradient.stops![1],
          lessThanOrEqualTo(40),
          reason: reason,
        );
        expect(gradient.colors[1], _dark(tester).transparent.black.p80);
        expect(gradient.colors[2], gradient.colors[1]);
      }
    }
  });

  testWidgets('an empty picture leaves the middle to the play badge, and '
      'draws its icon on color under a bar', (tester) async {
    await _useDesignTextAndWindow(tester);
    for (final mode in modes) {
      for (final style in StratumVideoPlayerStyle.values) {
        final reason = '${mode.name} ${style.name}';
        final controller = idleVideo();
        await tester.pumpWidget(const SizedBox());
        await _pump(
          tester,
          controller,
          size: WidgetSize.large,
          style: style,
          themeMode: mode,
        );
        final icon = find.byIcon(PhosphorIconsFill.filmStrip);
        expect(icon, findsNothing, reason: reason);
        if (style == StratumVideoPlayerStyle.noControl) continue;

        // A reload after a play: the bar with no failure.
        controller.value = const MediaPlaybackValue(
          phase: MediaPlaybackPhase.loading,
          position: Duration(seconds: 1),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(
          tester.widget<Icon>(icon).color,
          _dark(tester).color.icon.defaults.primaryOnColor,
          reason: reason,
        );
      }
    }
  });

  testWidgets("the video's controls keep their dark look in a light theme", (
    tester,
  ) async {
    await _useDesignTextAndWindow(tester);
    for (final style in [
      StratumVideoPlayerStyle.faded,
      StratumVideoPlayerStyle.float,
    ]) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _paused(), size: WidgetSize.large, style: style);
      final reason = style.name;

      final bar = style == StratumVideoPlayerStyle.float
          ? tester.widget<ContainerLayout>(_panel).style!.backgroundColor
          : _gradient(tester).colors.last;
      final theme = _dark(tester);
      expect(bar, theme.transparent.black.p80, reason: reason);
      expect(
        _layer(tester, railKey),
        theme.transparent.white.p40,
        reason: reason,
      );
      expect(
        _textOf(tester, '00:25').color,
        theme.color.text.defaults.primaryOnColor,
        reason: reason,
      );
      for (final icon in _buttonIcons) {
        expect(
          tester.widget<Icon>(find.byIcon(icon)).color,
          theme.color.text.defaults.primaryOnColor,
          reason: '$reason $icon',
        );
      }
    }
  });

  testWidgets('theme look: the bar takes its colors from the dark theme of the '
      'app', (tester) async {
    Future<Color?> timeIn(StratumThemeSet themes) async {
      await _pump(tester, _paused(), size: WidgetSize.large, themes: themes);
      return _textOf(tester, '00:25').color;
    }

    final usual = await timeIn(mediumThemes);
    final other = await timeIn(
      StratumThemeSet(light: mediumThemes.light, dark: fakeTheme),
    );
    expect(other, fakeTheme.color.text.defaults.primaryOnColor);
    expect(other, isNot(usual));
  });

  testWidgets('custom style: each field of the video player’s style changes '
      'that part alone', (tester) async {
    await _useDesignTextAndWindow(tester);
    const color = Color(0xFFFF00FF);
    final radius = BorderRadius.circular(3);
    final customs = <String, (StratumVideoPlayerCustomStyle, List<String>)>{
      'controlsBackground': (
        const StratumVideoPlayerCustomStyle(controlsBackground: color),
        ['bar'],
      ),
      'foreground': (
        const StratumVideoPlayerCustomStyle(foreground: color),
        ['time', 'length', for (final icon in _buttonIcons) '$icon'],
      ),
      'border': (
        const StratumVideoPlayerCustomStyle(border: color),
        ['border'],
      ),
      'borderRadius': (
        StratumVideoPlayerCustomStyle(borderRadius: radius),
        ['radius'],
      ),
      'track': (
        const StratumVideoPlayerCustomStyle(
          track: StratumTrackCustomStyle(rail: color, fill: color),
        ),
        ['rail', 'fill'],
      ),
      'button': (
        const StratumVideoPlayerCustomStyle(
          button: StratumIconButtonCustomStyle(background: color),
        ),
        ['button'],
      ),
      'captionBackground': (
        const StratumVideoPlayerCustomStyle(captionBackground: color),
        ['captionBackground'],
      ),
      'captionStyle': (
        const StratumVideoPlayerCustomStyle(
          captionStyle: TextStyle(color: color),
        ),
        ['captionColor'],
      ),
    };
    for (final style in [
      StratumVideoPlayerStyle.faded,
      StratumVideoPlayerStyle.float,
    ]) {
      final isFloat = style == StratumVideoPlayerStyle.float;
      Future<Map<String, Object?>> look(
        StratumVideoPlayerCustomStyle? customStyle,
      ) async {
        await tester.pumpWidget(const SizedBox());
        await _pump(
          tester,
          _paused()..setCaption(englishTrack),
          size: WidgetSize.large,
          style: style,
          customStyle: customStyle,
        );
        return _look(tester, isFloat: isFloat);
      }

      final plain = await look(null);
      for (final MapEntry(key: field, value: (custom, changed))
          in customs.entries) {
        final drawn = await look(custom);
        for (final key in plain.keys) {
          expect(
            drawn[key],
            changed.contains(key) ? isNot(plain[key]) : plain[key],
            reason: '${style.name} $field: $key',
          );
        }
      }
    }
  });
}
