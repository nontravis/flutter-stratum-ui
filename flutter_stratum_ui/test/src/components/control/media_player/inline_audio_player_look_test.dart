import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_track_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/late_font_face.dart';
import 'media_player_host.dart';

const _past = Duration(seconds: 25);
const _length = Duration(seconds: 51);

/// A phone window, where the design's type sizes apply, and the design's font,
/// whose digits give the design its track widths.
Future<void> _useDesignTextAndWindow(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await registerRealFace(tester, 'Inter');
}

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

/// The player at the design's 280 px box.
Future<void> _pump(
  WidgetTester tester,
  StratumThemeData theme, {
  WidgetSize size = WidgetSize.large,
  StratumFieldStyle style = StratumFieldStyle.outline,
  StratumInlineAudioPlayerCustomStyle? customStyle,
  double? customHeight,
}) async {
  await tester.pumpWidget(
    playerHost(
      theme: theme,
      width: null,
      UnconstrainedBox(
        child: StratumInlineAudioPlayer(
          controller: readyController(duration: _length, position: _past),
          semanticLabel: 'Article audio',
          size: size,
          style: style,
          customStyle: customStyle,
          customHeight: customHeight,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The theme as the player reads it, with its sizes for the window.
StratumTheme _resolved(WidgetTester tester) =>
    StratumTheme.of(tester.element(find.byType(StratumInlineAudioPlayer)));

/// The player's box: its one layout with a border.
ContainerLayout _box(WidgetTester tester) => tester
    .widgetList<ContainerLayout>(
      find.descendant(
        of: find.byType(StratumInlineAudioPlayer),
        matching: find.byType(ContainerLayout),
      ),
    )
    .firstWhere((layout) => layout.style?.border != null);

Color? _glyph(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color;

Color? _layer(WidgetTester tester, Key key) =>
    tester.widget<ContainerLayout>(find.byKey(key)).style?.backgroundColor;

/// Each thing a field of the custom style can change.
Map<String, Object?> _look(WidgetTester tester) {
  final box = _box(tester).style!;
  return {
    'background': box.backgroundColor,
    'border': box.border!.top.color,
    'radius': box.borderRadius,
    'time': tester.widget<Text>(find.text('00:25')).style?.color,
    'length': tester.widget<Text>(find.text('00:51')).style?.color,
    'play glyph': _glyph(tester, PhosphorIconsFill.play),
    'volume glyph': _glyph(tester, PhosphorIconsFill.speakerSimpleHigh),
    'rail': _layer(tester, railKey),
    'fill': _layer(tester, fillKey),
  };
}

void main() {
  final themes = {
    'light': defaultThemeSet.light,
    'dark': defaultThemeSet.dark!,
  };

  testWidgets('theme look: the inline player draws its Figma box in each size '
      'and style', (tester) async {
    await _useDesignTextAndWindow(tester);
    for (final MapEntry(key: name, value: data) in themes.entries) {
      for (final style in StratumFieldStyle.values) {
        for (final (size, height) in [
          (WidgetSize.large, 64.0),
          (WidgetSize.medium, 56.0),
          (WidgetSize.small, 40.0),
        ]) {
          await _pump(tester, data, size: size, style: style);
          final theme = _resolved(tester);
          final isSmall = size == WidgetSize.small;
          final radius = isSmall ? theme.radius.sm : theme.radius.md;
          final padding = isSmall ? theme.space.xs4 : theme.space.xs2;
          final reason = '$name $style $size';
          final box = _box(tester).style!;
          final shaded = style == StratumFieldStyle.shaded;
          final border = box.border!;

          expect(
            tester.getSize(find.byType(StratumInlineAudioPlayer)),
            Size(280, height),
            reason: reason,
          );
          expect(
            box.borderRadius,
            BorderRadius.circular(radius),
            reason: reason,
          );
          expect(box.padding, EdgeInsets.all(padding), reason: reason);
          expect(
            box.backgroundColor,
            shaded
                ? theme.color.button.shaded.normal
                : theme.color.background.control.input,
            reason: reason,
          );
          expect(
            border,
            Border.all(
              color: shaded
                  ? theme.color.border.control.shaded
                  : theme.color.border.defaults.normal,
              width: 1,
            ),
            reason: reason,
          );
        }
      }
    }
  });

  testWidgets('the inline player draws its buttons, times, and scrubber in '
      'each size', (tester) async {
    await _useDesignTextAndWindow(tester);
    for (final MapEntry(key: name, value: data) in themes.entries) {
      for (final (size, side, textSize, line, trackWidth) in [
        (WidgetSize.large, 48.0, 14.0, 24.0, 56.0),
        (WidgetSize.medium, 40.0, 14.0, 24.0, 64.0),
        (WidgetSize.small, 32.0, 12.0, 16.0, 98.0),
      ]) {
        await _pump(tester, data, size: size);
        final theme = _resolved(tester);
        final gap = size == WidgetSize.large
            ? theme.space.xs4
            : theme.space.xs2;
        final reason = '$name $size';
        final buttons = find.byType(IconButtonFrame);
        expect(buttons, findsNWidgets(2), reason: reason);
        final play = tester.getRect(buttons.first);
        final volume = tester.getRect(buttons.last);
        expect(play.size, Size(side, side), reason: reason);
        expect(volume.size, Size(side, side), reason: reason);
        expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);
        expect(
          find.byIcon(PhosphorIconsFill.speakerSimpleHigh),
          findsOneWidget,
        );

        final isSmall = size == WidgetSize.small;
        for (final icon in [
          PhosphorIconsFill.play,
          PhosphorIconsFill.speakerSimpleHigh,
        ]) {
          final button = _surface(tester, icon);
          expect(
            button.borderRadius,
            BorderRadius.circular(isSmall ? theme.radius.sm : theme.radius.md),
            reason: '$reason $icon',
          );
          expect(
            button.padding,
            EdgeInsets.all(switch (size) {
              WidgetSize.large => theme.space.sm,
              WidgetSize.medium => theme.space.xs,
              _ => theme.space.xs2,
            }),
            reason: '$reason $icon',
          );
          // A ghost button: no fill and no border at rest.
          expect(button.backgroundColor, isNull, reason: '$reason $icon');
          expect(button.border, isNull, reason: '$reason $icon');
          expect(
            _glyph(tester, icon),
            theme.color.text.defaults.primary,
            reason: '$reason $icon',
          );
        }

        final token =
            (isSmall
                    ? StratumTextStyle.table.s12.regular
                    : StratumTextStyle.table.s14.regular)
                .build(tester.element(find.byType(StratumInlineAudioPlayer)));
        for (final time in ['00:25', '00:51']) {
          final style = tester.widget<Text>(find.text(time)).style!;
          expect(style.fontSize, textSize, reason: '$reason $time');
          expect(style.color, theme.color.text.defaults.primary);
          expect(
            (
              style.fontFamily,
              style.fontWeight,
              style.height,
              style.letterSpacing,
            ),
            (
              token.fontFamily,
              token.fontWeight,
              token.height,
              token.letterSpacing,
            ),
            reason: '$reason $time',
          );
          // Centered at the top of a box that hugs it: the text has no room
          // to sit anywhere else.
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(time),
              matching: find.byType(RichText),
            ),
          );
          expect(
            paragraph.size.width,
            closeTo(paragraph.getMaxIntrinsicWidth(double.infinity), 1),
            reason: '$reason $time',
          );
          expect(
            paragraph.size.height,
            closeTo(paragraph.getMaxIntrinsicHeight(paragraph.size.width), 1),
            reason: '$reason $time',
          );
          expect(
            style.fontFeatures,
            containsAll(const [
              FontFeature.liningFigures(),
              FontFeature.tabularFigures(),
            ]),
            reason: '$reason $time',
          );
        }

        final past = tester.getRect(find.text('00:25'));
        final length = tester.getRect(find.text('00:51'));
        final track = tester.getRect(find.byType(StratumTrackHorizontal));
        final box = tester.getRect(find.byType(StratumInlineAudioPlayer));
        final padding = isSmall ? theme.space.xs4 : theme.space.xs2;
        expect(play.left - box.left, padding, reason: reason);
        expect(box.right - volume.right, padding, reason: reason);
        expect(play.center.dy, moreOrLessEquals(box.center.dy), reason: reason);
        expect(track.width, closeTo(trackWidth, 1), reason: reason);
        expect(past.left - play.right, gap, reason: reason);
        expect(track.left - past.right, 12, reason: reason);
        expect(length.left - track.right, 12, reason: reason);
        expect(volume.left - length.right, gap, reason: reason);
        for (final part in [past, length, track, volume]) {
          expect(
            part.center.dy,
            moreOrLessEquals(play.center.dy),
            reason: reason,
          );
        }
        expect(
          tester
              .widgetList<ColumnLayout>(
                find.ancestor(
                  of: find.byType(StratumTrackHorizontal),
                  matching: find.byType(ColumnLayout),
                ),
              )
              .map((layout) => layout.style?.minHeight),
          contains(line),
          reason: reason,
        );
        final scrubber = tester.widget<StratumTrackHorizontal>(
          find.byType(StratumTrackHorizontal),
        );
        expect(scrubber.colored, isFalse, reason: reason);
        expect(scrubber.size, WidgetSize.small, reason: reason);
        expect(tester.getSize(find.byKey(railKey)).height, 2, reason: reason);
        expect(
          _layer(tester, railKey),
          theme.color.background.control.progress,
          reason: reason,
        );
        expect(
          _layer(tester, fillKey),
          theme.color.background.defaults.normalInverse,
          reason: reason,
        );
      }
    }
  });

  testWidgets('the row of a taller inline player sits at its start and in its '
      'middle', (tester) async {
    await _useDesignTextAndWindow(tester);
    await _pump(tester, defaultThemeSet.light, customHeight: 120);
    final theme = _resolved(tester);
    final box = tester.getRect(find.byType(StratumInlineAudioPlayer));
    final play = tester.getRect(find.byType(IconButtonFrame).first);

    expect(box.height, 120);
    expect(play.left - box.left, theme.space.xs2);
    expect(play.center.dy, moreOrLessEquals(box.center.dy));
  });

  testWidgets("custom style: each field of the inline player's style changes "
      'that part alone', (tester) async {
    await _useDesignTextAndWindow(tester);
    const color = Color(0xFF12AB34);
    for (final data in themes.values) {
      await _pump(tester, data);
      final base = _look(tester);
      for (final (custom, changed)
          in <(StratumInlineAudioPlayerCustomStyle, Map<String, Object?>)>[
            (
              const StratumInlineAudioPlayerCustomStyle(background: color),
              {'background': color},
            ),
            (
              const StratumInlineAudioPlayerCustomStyle(border: color),
              {'border': color},
            ),
            (
              StratumInlineAudioPlayerCustomStyle(
                borderRadius: BorderRadius.circular(2),
              ),
              {'radius': BorderRadius.circular(2)},
            ),
            (
              const StratumInlineAudioPlayerCustomStyle(foreground: color),
              {
                'time': color,
                'length': color,
                'play glyph': color,
                'volume glyph': color,
              },
            ),
            (
              const StratumInlineAudioPlayerCustomStyle(
                track: StratumTrackCustomStyle(rail: color),
              ),
              {'rail': color},
            ),
            (
              const StratumInlineAudioPlayerCustomStyle(
                track: StratumTrackCustomStyle(fill: color),
              ),
              {'fill': color},
            ),
            (
              const StratumInlineAudioPlayerCustomStyle(
                button: StratumIconButtonCustomStyle(foreground: color),
              ),
              {'play glyph': color, 'volume glyph': color},
            ),
          ]) {
        await _pump(tester, data, customStyle: custom);

        expect(_look(tester), {...base, ...changed}, reason: '$custom');
      }
    }
  });
}
