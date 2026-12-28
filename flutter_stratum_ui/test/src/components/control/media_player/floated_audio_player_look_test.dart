import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/late_font_face.dart';
import '../../display/media/fake_picture.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';

const _past = Duration(seconds: 25);
const _length = Duration(seconds: 51);
const _track = 'The story behind Inter';
const _artist = 'Changelog';

/// A screen that holds the desktop frame, and the design's font, whose widths
/// give the design its title and track.
Future<void> _useDesignText(WidgetTester tester) async {
  await wideScreen(tester);
  await registerRealFace(tester, 'Inter');
}

/// The player at the design's width of [platform].
Future<void> _pump(
  WidgetTester tester,
  StratumThemeData theme, {
  StratumFloatedAudioPlayerPlatform platform =
      StratumFloatedAudioPlayerPlatform.desktop,
  ImageProvider? cover,
  StratumFloatedAudioPlayerCustomStyle? customStyle,
  String track = _track,
  String artist = _artist,
  VoidCallback? onClose = noop,
  MediaPlaybackFailure? failure,
}) async {
  final controller = readyController(duration: _length, position: _past);
  if (failure != null) {
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: failure,
    );
  }
  final isDesktop = platform == StratumFloatedAudioPlayerPlatform.desktop;
  await tester.pumpWidget(
    playerHost(
      theme: theme,
      width: null,
      // Lets the desktop frame stand in a window narrower than it.
      OverflowBox(
        minWidth: 0,
        maxWidth: 1366,
        minHeight: 0,
        maxHeight: 400,
        child: StratumFloatedAudioPlayer(
          controller: controller,
          semanticLabel: 'Podcast player',
          platform: platform,
          customWidth: isDesktop ? 1366 : 320,
          track: track,
          artist: artist,
          cover: cover,
          onBack: noop,
          onNext: noop,
          onClose: onClose,
          customStyle: customStyle,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

StratumTheme _resolved(WidgetTester tester) =>
    StratumTheme.of(tester.element(floatedPlayer));

/// The player's box: its one layout with a shadow.
WidgetStyle _box(WidgetTester tester) => tester
    .widgetList<ContainerLayout>(
      find.descendant(
        of: floatedPlayer,
        matching: find.byType(ContainerLayout),
      ),
    )
    .firstWhere((layout) => layout.style?.dropShadow != null)
    .style!;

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

Color? _glyph(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color;

Color? _layer(WidgetTester tester, int track, Key key) => tester
    .widget<ContainerLayout>(
      find.descendant(of: tracks.at(track), matching: find.byKey(key)),
    )
    .style
    ?.backgroundColor;

/// The text of [text] against the design's [token], in [color].
void _expectText(
  WidgetTester tester,
  String text,
  TextStyle token,
  Color color,
) {
  final drawn = tester.widget<Text>(find.text(text));
  final style = drawn.style!;
  expect(
    (
      style.fontFamily,
      style.fontSize,
      style.fontWeight,
      style.height,
      style.letterSpacing,
      style.color,
    ),
    (
      token.fontFamily,
      // The window's class scales the 14 px token.
      token.fontSize,
      token.fontWeight,
      token.height,
      token.letterSpacing,
      color,
    ),
    reason: text,
  );
}

/// The box, the text, and the tracks, which both layouts draw alike.
void _expectFrame(WidgetTester tester, String reason) {
  final theme = _resolved(tester);
  final context = tester.element(floatedPlayer);
  final box = _box(tester);
  final foreground = theme.color.text.defaults.primary;

  expect(
    box.backgroundColor,
    theme.color.background.control.popover,
    reason: reason,
  );
  expect(
    box.borderRadius,
    BorderRadius.circular(theme.radius.md),
    reason: reason,
  );
  expect(
    box.border,
    Border.all(
      color: theme.color.border.defaults.normal,
      width: 0.5,
      strokeAlign: BorderSide.strokeAlignOutside,
    ),
    reason: reason,
  );
  expect(box.dropShadow, theme.shadow.level6, reason: reason);

  _expectText(
    tester,
    _track,
    StratumTextStyle.body.s14.semiBold.build(context),
    foreground,
  );
  _expectText(
    tester,
    _artist,
    StratumTextStyle.paragraph.s14.regular.build(context),
    foreground,
  );
  for (final time in ['00:25', '00:51']) {
    _expectText(
      tester,
      time,
      StratumTextStyle.table.s14.regular.build(context),
      foreground,
    );
    expect(
      tester.widget<Text>(find.text(time)).style!.fontFeatures,
      containsAll(const [
        FontFeature.liningFigures(),
        FontFeature.tabularFigures(),
      ]),
      reason: '$reason $time',
    );
  }
  for (final line in [_track, _artist]) {
    final text = tester.widget<Text>(find.text(line));
    expect((text.maxLines, text.overflow), (1, TextOverflow.ellipsis));
    expect(tester.getSize(find.text(line)).height, 24, reason: '$reason $line');
  }
  expect(
    tester.getRect(find.text(_artist)).top,
    tester.getRect(find.text(_track)).bottom,
    reason: reason,
  );
  expect(
    tester
        .getSize(
          find.descendant(of: tracks.first, matching: find.byKey(railKey)),
        )
        .height,
    4,
    reason: reason,
  );
}

void main() {
  final themes = {
    'light': defaultThemeSet.light,
    'dark': defaultThemeSet.dark!,
  };

  testWidgets('the floated player draws its Figma bar in the desktop layout', (
    tester,
  ) async {
    await _useDesignText(tester);
    final cover = ReadyPicture(await pictureOf(tester));
    for (final MapEntry(key: name, value: data) in themes.entries) {
      await _pump(tester, data, cover: cover);
      final theme = _resolved(tester);
      final box = tester.getRect(floatedPlayer);
      _expectFrame(tester, name);
      expect(box.size, const Size(1366, 80), reason: name);

      final image = tester.getRect(find.byType(StratumImage));
      expect(image.size, const Size(80, 80), reason: name);
      expect(image.topLeft, box.topLeft, reason: name);
      expect(
        tester
            .widget<StratumImage>(find.byType(StratumImage))
            .customStyle
            ?.borderRadius,
        BorderRadiusDirectional.only(
          topStart: Radius.circular(theme.radius.md),
          bottomStart: Radius.circular(theme.radius.md),
        ),
        reason: name,
      );

      final title = tester.getRect(find.text(_track));
      final back = tester.getRect(button('Previous'));
      final play = tester.getRect(button('Play'));
      final next = tester.getRect(button('Next'));
      final past = tester.getRect(find.text('00:25'));
      final length = tester.getRect(find.text('00:51'));
      final seek = tester.getRect(tracks.first);
      final mute = tester.getRect(button('Mute'));
      final volume = tester.getRect(tracks.last);
      final close = tester.getRect(button('Close'));
      // The space after the cover, and the gaps along the row.
      expect(title.left - image.right, 20, reason: name);
      expect(back.left - title.right, closeTo(16, 1), reason: name);
      expect(play.left - back.right, theme.space.xs2, reason: name);
      expect(next.left - play.right, theme.space.xs2, reason: name);
      expect(past.left - next.right, theme.space.xl, reason: name);
      expect(seek.left - past.right, theme.space.sm, reason: name);
      expect(length.left - seek.right, theme.space.sm, reason: name);
      expect(mute.left - length.right, theme.space.xl, reason: name);
      expect(volume.left - mute.right, theme.space.xs2, reason: name);
      expect(close.left - volume.right, 16, reason: name);
      expect(box.right - close.right, theme.space.xl, reason: name);
      expect(volume.width, 100, reason: name);
      expect(
        tester
            .getSize(
              find.descendant(of: tracks.last, matching: find.byKey(railKey)),
            )
            .height,
        4,
        reason: name,
      );
      final artist = tester.getRect(find.text(_artist));
      expect(
        (title.top + artist.bottom) / 2,
        moreOrLessEquals(box.center.dy),
        reason: name,
      );
      expect(past.height, 24, reason: name);
      expect(length.height, 24, reason: name);
      for (final part in [back, play, next, past, length, seek, mute, close]) {
        expect(part.center.dy, moreOrLessEquals(box.center.dy), reason: name);
      }
    }
  });

  testWidgets('the floated player draws its Figma card in the mobile layout', (
    tester,
  ) async {
    await _useDesignText(tester);
    final cover = ReadyPicture(await pictureOf(tester));
    for (final MapEntry(key: name, value: data) in themes.entries) {
      await _pump(
        tester,
        data,
        platform: StratumFloatedAudioPlayerPlatform.mobile,
        cover: cover,
      );
      final theme = _resolved(tester);
      final box = tester.getRect(floatedPlayer);
      _expectFrame(tester, name);
      expect(box.size, const Size(320, 112), reason: name);
      expect(find.byType(StratumImage), findsNothing, reason: name);
      expect(button('Mute'), findsNothing, reason: name);
      expect(tracks, findsOneWidget, reason: name);

      final title = tester.getRect(find.text(_track));
      final back = tester.getRect(button('Previous'));
      final next = tester.getRect(button('Next'));
      final play = tester.getRect(button('Play'));
      final close = tester.getRect(button('Close'));
      final past = tester.getRect(find.text('00:25'));
      final length = tester.getRect(find.text('00:51'));
      final seek = tester.getRect(tracks.first);
      expect(title.left - box.left, theme.space.md, reason: name);
      // The title takes all the row leaves before the buttons.
      final column = tester.getRect(
        find
            .ancestor(
              of: find.text(_track),
              matching: find.byType(ColumnLayout),
            )
            .first,
      );
      expect(column.left, title.left, reason: name);
      expect(column.right, back.left, reason: name);
      expect(play.top - box.top, theme.space.sm, reason: name);
      expect(box.right - close.right, theme.space.sm, reason: name);
      // Back and next stand together, then play.
      expect(next.left - back.right, 0, reason: name);
      expect(play.left - next.right, 8, reason: name);
      expect(close.left - play.right, 0, reason: name);
      expect(past.left - box.left, theme.space.md, reason: name);
      expect(seek.left - past.right, 12, reason: name);
      expect(length.left - seek.right, 12, reason: name);
      expect(box.right - length.right, theme.space.sm, reason: name);
      // The second row is 24 px, a gap of the column under the first.
      expect(past.height, 24, reason: name);
      expect(past.top - play.bottom, theme.space.md, reason: name);
      expect(box.bottom - past.bottom, theme.space.sm, reason: name);
    }
  });

  testWidgets('the floated player draws its title and artist no wider than '
      '180 px in the desktop layout', (tester) async {
    await _useDesignText(tester);
    const artist = 'Changelog, the weekly show about every change we ship';
    await _pump(
      tester,
      defaultThemeSet.light,
      track: longTitle,
      artist: artist,
    );

    expect(tester.getSize(find.text(longTitle)).width, 180);
    expect(tester.getSize(find.text(artist)).width, 180);
  });

  testWidgets('the floated player keeps the handle of each track at rest', (
    tester,
  ) async {
    await _useDesignText(tester);
    for (final platform in StratumFloatedAudioPlayerPlatform.values) {
      await _pump(tester, defaultThemeSet.light, platform: platform);

      final count = tracks.evaluate().length;
      expect(
        count,
        platform == StratumFloatedAudioPlayerPlatform.desktop ? 2 : 1,
      );
      for (var track = 0; track < count; track++) {
        final handle = find.descendant(
          of: tracks.at(track),
          matching: find.byKey(handleKey),
        );
        expect(handle, findsOneWidget, reason: '$platform $track');
        expect(
          tester.getSize(handle),
          const Size.square(16),
          reason: '$platform $track',
        );
        // A handle that shows only in use stays in the tree, faded out.
        for (final fade in tester.widgetList<AnimatedOpacity>(
          find.ancestor(of: handle, matching: find.byType(AnimatedOpacity)),
        )) {
          expect(fade.opacity, 1, reason: '$platform $track');
        }
      }
    }
  });

  testWidgets("the floated player's track takes its Figma width in each "
      'layout', (tester) async {
    await _useDesignText(tester);
    // A phone window, where the design's type sizes apply: the track takes
    // what the texts leave.
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cover = ReadyPicture(await pictureOf(tester));
    for (final (platform, width) in const [
      (StratumFloatedAudioPlayerPlatform.desktop, 633.0),
      (StratumFloatedAudioPlayerPlatform.mobile, 188.0),
    ]) {
      // The design's frames draw no close button.
      await _pump(
        tester,
        defaultThemeSet.light,
        platform: platform,
        cover: cover,
        onClose: null,
      );

      // The design's desktop title is 149 px wide. The test's font file has
      // one weight, so its title is not; the row gives the track the rest.
      final titleDelta = platform == StratumFloatedAudioPlayerPlatform.desktop
          ? tester.getSize(find.text(_track)).width - 149
          : 0.0;
      expect(
        tester.getSize(tracks.first).width + titleDelta,
        closeTo(width, 1),
        reason: '$platform',
      );
    }
  });

  testWidgets("the floated player's scrubber shows its time on the tooltip "
      'fill', (tester) async {
    await _useDesignText(tester);
    for (final MapEntry(key: name, value: data) in themes.entries) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, data);
      final drag = await tester.startGesture(tester.getCenter(tracks.first));
      await drag.moveBy(const Offset(30, 0));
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
        _resolved(tester).color.background.control.tooltip,
        reason: name,
      );
      await drag.up();
      await tester.pumpAndSettle();
    }
  });

  testWidgets("the floated player's failure message takes the artist's text", (
    tester,
  ) async {
    await _useDesignText(tester);
    for (final data in themes.values) {
      for (final platform in StratumFloatedAudioPlayerPlatform.values) {
        await tester.pumpWidget(const SizedBox());
        await _pump(
          tester,
          data,
          platform: platform,
          failure: const MediaPlaybackFailure(canRetry: true),
        );

        _expectText(
          tester,
          'Audio unavailable',
          StratumTextStyle.paragraph.s14.regular.build(
            tester.element(floatedPlayer),
          ),
          _resolved(tester).color.text.defaults.primary,
        );
      }
    }
  });

  testWidgets("theme look: the floated player's buttons take the size of their "
      'layout', (tester) async {
    await _useDesignText(tester);
    for (final MapEntry(key: name, value: data) in themes.entries) {
      for (final platform in StratumFloatedAudioPlayerPlatform.values) {
        final isDesktop = platform == StratumFloatedAudioPlayerPlatform.desktop;
        await _pump(tester, data, platform: platform);
        final theme = _resolved(tester);
        final reason = '$name $platform';
        final side = isDesktop ? 40.0 : 48.0;
        final padding = isDesktop ? theme.space.xs : theme.space.sm;

        for (final (label, icon) in [
          ('Previous', PhosphorIconsRegular.skipBack),
          ('Next', PhosphorIconsRegular.skipForward),
          ('Close', PhosphorIconsRegular.x),
          if (isDesktop) ('Mute', PhosphorIconsRegular.speakerHigh),
        ]) {
          final surface = _surface(tester, icon);
          expect(
            tester.getSize(button(label)),
            Size.square(side),
            reason: '$reason $label',
          );
          expect(
            surface.borderRadius,
            BorderRadius.circular(theme.radius.md),
            reason: '$reason $label',
          );
          // The volume button is 40 px in the desktop layout alone.
          expect(
            surface.padding,
            EdgeInsets.all(padding),
            reason: '$reason $label',
          );
          expect(surface.backgroundColor, isNull, reason: '$reason $label');
          expect(surface.border, isNull, reason: '$reason $label');
          expect(
            _glyph(tester, icon),
            theme.color.text.defaults.primary,
            reason: '$reason $label',
          );
        }

        final play = _surface(tester, PhosphorIconsFill.play);
        expect(
          tester.getSize(button('Play')),
          const Size.square(48),
          reason: reason,
        );
        expect(
          play.borderRadius,
          BorderRadius.circular(theme.radius.full),
          reason: reason,
        );
        expect(play.padding, EdgeInsets.all(theme.space.sm), reason: reason);
        expect(
          play.backgroundColor,
          theme.color.button.filled.normal,
          reason: reason,
        );
        expect(
          _glyph(tester, PhosphorIconsFill.play),
          theme.color.icon.defaults.primaryInverse,
          reason: reason,
        );
        expect(find.byType(IconButtonFrame), findsNWidgets(isDesktop ? 5 : 4));
      }
    }
  });

  testWidgets("custom style: each field of the floated player's style changes "
      'that part alone', (tester) async {
    await _useDesignText(tester);
    const color = Color(0xFF12AB34);
    Map<String, Object?> look() {
      final box = _box(tester);
      return {
        'background': box.backgroundColor,
        'border': box.border!.top.color,
        'radius': box.borderRadius,
        'title': tester.widget<Text>(find.text(_track)).style?.color,
        'artist': tester.widget<Text>(find.text(_artist)).style?.color,
        'time': tester.widget<Text>(find.text('00:25')).style?.color,
        'length': tester.widget<Text>(find.text('00:51')).style?.color,
        'play glyph': _glyph(tester, PhosphorIconsFill.play),
        for (final icon in [
          PhosphorIconsRegular.skipBack,
          PhosphorIconsRegular.skipForward,
          PhosphorIconsRegular.x,
          PhosphorIconsRegular.speakerHigh,
        ])
          'glyph $icon': find.byIcon(icon).evaluate().isEmpty
              ? null
              : _glyph(tester, icon),
        'back glyph': find
            .byIcon(PhosphorIconsBold.skipBack)
            .evaluate()
            .isEmpty,
        'next glyph': find
            .byIcon(PhosphorIconsBold.skipForward)
            .evaluate()
            .isEmpty,
        'rail': _layer(tester, 0, railKey),
        'fill': _layer(tester, 0, fillKey),
        'volume rail': _layer(tester, 1, railKey),
        'volume fill': _layer(tester, 1, fillKey),
      };
    }

    for (final data in themes.values) {
      await _pump(tester, data);
      final base = look();
      final glyphs = [
        for (final key in base.keys)
          if (key.startsWith('glyph ')) key,
      ];
      for (final (custom, changed)
          in <(StratumFloatedAudioPlayerCustomStyle, Map<String, Object?>)>[
            (
              const StratumFloatedAudioPlayerCustomStyle(background: color),
              {'background': color},
            ),
            (
              const StratumFloatedAudioPlayerCustomStyle(border: color),
              {'border': color},
            ),
            (
              StratumFloatedAudioPlayerCustomStyle(
                borderRadius: BorderRadius.circular(2),
              ),
              {'radius': BorderRadius.circular(2)},
            ),
            (
              const StratumFloatedAudioPlayerCustomStyle(foreground: color),
              {
                for (final key in [
                  'title',
                  'artist',
                  'time',
                  'length',
                  ...glyphs,
                ])
                  key: color,
              },
            ),
            (
              const StratumFloatedAudioPlayerCustomStyle(
                track: StratumTrackCustomStyle(rail: color),
              ),
              {'rail': color, 'volume rail': color},
            ),
            (
              const StratumFloatedAudioPlayerCustomStyle(
                track: StratumTrackCustomStyle(fill: color),
              ),
              {'fill': color, 'volume fill': color},
            ),
            (
              const StratumFloatedAudioPlayerCustomStyle(
                button: StratumIconButtonCustomStyle(foreground: color),
              ),
              {'play glyph': color, for (final key in glyphs) key: color},
            ),
            (
              const StratumFloatedAudioPlayerCustomStyle(
                backIcon: PhosphorIconsBold.skipBack,
              ),
              {
                'back glyph': false,
                'glyph ${PhosphorIconsRegular.skipBack}': null,
              },
            ),
            (
              const StratumFloatedAudioPlayerCustomStyle(
                nextIcon: PhosphorIconsBold.skipForward,
              ),
              {
                'next glyph': false,
                'glyph ${PhosphorIconsRegular.skipForward}': null,
              },
            ),
          ]) {
        await _pump(tester, data, customStyle: custom);

        expect(look(), {...base, ...changed}, reason: '$custom');
      }
    }
  });
}
