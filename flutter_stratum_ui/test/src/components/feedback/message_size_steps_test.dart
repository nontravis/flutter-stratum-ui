import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';
import '../common/fakes/toast_surface.dart';

const _title = 'Title';
const _twoLines = 'One\nTwo';
const _threeLines = 'One\nTwo\nSix';

/// The width the Figma cards and rows are measured at.
const _figmaWidth = 320.0;

/// A desktop target keeps each button at its drawn height.
const _desktop = TargetPlatformVariant({TargetPlatform.macOS});

/// The key of an app's own icon.
const _appIcon = Key('app icon');

void _noop() {}

const _button = StratumButton(label: 'Retry', onPressed: _noop);

StratumToastNotice _notice({
  required StratumToastLayout layout,
  WidgetSize size = WidgetSize.medium,
  FeedbackState kind = FeedbackState.info,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  String message = _twoLines,
  String? title = _title,
  StratumButton? primaryButton,
  Widget? icon,
  bool isBusy = false,
}) => StratumToastNotice(
  message: message,
  kind: kind,
  accent: accent,
  layout: layout,
  size: size,
  title: title,
  primaryButton: primaryButton,
  icon: icon,
  isBusy: isBusy,
  placement: const StratumToastPlacement.float(StratumToastCorner.bottomCenter),
  insets: EdgeInsets.zero,
  pageSnack: null,
  customStyle: null,
  close: _noop,
  closeLabel: 'Close',
  kindLabel: 'Info',
);

typedef _Build = Widget Function({
  WidgetSize? size,
  String? title,
  String description,
  StratumButton? primaryButton,
});

typedef _BuildShadow = Widget Function(
  WidgetSize size,
  StratumFeedbackAccent accent,
  FeedbackState kind,
  Widget? icon,
);

/// The widgets that draw the icon on the title's first line.
final Map<String, _Build> _cards = {
  'alert': ({size, title, description = _twoLines, primaryButton}) =>
      StratumAlert(
        size: size,
        title: title,
        description: description,
        primaryButton: primaryButton,
        accent: StratumFeedbackAccent.strong,
        announce: false,
      ),
  'callout': ({size, title, description = _twoLines, primaryButton}) =>
      StratumCallout(
        size: size,
        title: title,
        description: description,
        primaryButton: primaryButton,
      ),
  'toast card': ({size, title, description = _twoLines, primaryButton}) =>
      StratumToastPlainLook(
        notice: _notice(
          layout: StratumToastLayout.card,
          size: size ?? WidgetSize.medium,
          title: title,
          message: description,
          primaryButton: primaryButton,
        ),
      ),
};

final Map<String, _Build> _rows = {
  'inline alert': ({size, title, description = 'One', primaryButton}) =>
      StratumInlineAlert(
        size: size,
        title: title,
        description: description,
        primaryButton: primaryButton,
        announce: false,
      ),
  'inline callout': ({size, title, description = 'One', primaryButton}) =>
      StratumInlineCallout(
        size: size,
        title: title,
        description: description,
        primaryButton: primaryButton,
      ),
  'inline toast': ({size, title, description = 'One', primaryButton}) =>
      StratumToastPlainLook(
        notice: _notice(
          layout: StratumToastLayout.inline,
          size: size ?? WidgetSize.medium,
          title: title,
          message: description,
          primaryButton: primaryButton,
        ),
      ),
};

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
    child: themedHost(
      textDirection: direction,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: _figmaWidth, child: child),
      ),
    ),
  ),
);

/// The kind or info glyph, the first icon drawn; the close button's follows.
Finder get _glyph => find.byType(Icon).first;

void main() {
  for (final MapEntry(key: name, value: build) in {
    ..._cards,
    ..._rows,
  }.entries) {
    testWidgets('$name draws a 20 px icon at medium and below and a 24 px one '
        'at large and above', (tester) async {
      for (final size in WidgetSize.values) {
        await _pump(tester, build(size: size, title: _title));

        expect(
          tester.getSize(_glyph),
          Size.square(size <= WidgetSize.medium ? 20 : 24),
          reason: size.name,
        );
      }
    });
  }

  for (final MapEntry(key: name, value: build) in _rows.entries) {
    testWidgets('$name is 40 high at medium with one line, as Figma draws it', (
      tester,
    ) async {
      await _pump(tester, build(size: WidgetSize.medium, title: _title));

      expect(tester.getSize(find.byWidgetPredicate(_isSurface)).height, 40);
    }, variant: _desktop);
  }

  for (final (name, message, height) in const [
    ('alert', _twoLines, 148.0),
    ('callout', _twoLines, 148.0),
    ('toast card', _threeLines, 172.0),
  ]) {
    testWidgets(
      '$name is ${height.toInt()} high at medium with the lines Figma '
      'draws',
      (tester) async {
        await _pump(
          tester,
          _cards[name]!(
            size: WidgetSize.medium,
            title: _title,
            description: message,
            primaryButton: _button,
          ),
        );

        expect(
          tester.getSize(find.byWidgetPredicate(_isSurface)).height,
          height,
        );
      },
      variant: _desktop,
    );
  }

  for (final MapEntry(key: name, value: build) in _cards.entries) {
    for (final direction in TextDirection.values) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('$name centers the medium icon on the first line: '
            '${direction.name}, text scale $scale', (tester) async {
          for (final title in [_title, null]) {
            await _pump(
              tester,
              build(title: title),
              direction: direction,
              scale: scale,
            );

            final icon = tester.getRect(_glyph);
            final first = tester.getRect(find.text(title ?? _twoLines));
            // The title is one line, the untitled description two.
            final line = title == null ? first.height / 2 : first.height;
            if (scale == 1) expect(line, closeTo(24, 0.5));
            expect(icon.center.dy, closeTo(first.top + line / 2, 0.5));
            expect(
              direction == TextDirection.ltr
                  ? first.left - icon.right
                  : icon.left - first.right,
              greaterThanOrEqualTo(8 - 0.5),
            );
            expect(tester.takeException(), isNull);
          }
        });
      }
    }
  }

  for (final (size, height, icon) in const [
    (WidgetSize.extraTiny, 40.0, 20.0),
    (WidgetSize.tiny, 40.0, 20.0),
    (WidgetSize.small, 40.0, 20.0),
    (WidgetSize.medium, 40.0, 20.0),
    (WidgetSize.large, 48.0, 24.0),
    (WidgetSize.huge, 48.0, 24.0),
    (WidgetSize.extraHuge, 48.0, 24.0),
  ]) {
    testWidgets(
      'compact toast is ${height.toInt()} high with a ${icon.toInt()} px icon '
      'and half circle ends at ${size.name}',
      (tester) async {
        await _pump(
          tester,
          StratumToastPlainLook(
            notice: _notice(
              layout: StratumToastLayout.compact,
              size: size,
              title: null,
              message: 'One',
            ),
          ),
        );

        expect(
          tester.getSize(find.byWidgetPredicate(_isSurface)).height,
          height,
        );
        expect(tester.getSize(_glyph), Size.square(icon));
        expect(
          toastSurfaceStyle(tester).borderRadius,
          BorderRadius.circular(height / 2),
        );
      },
      variant: _desktop,
    );
  }

  group('icon shadow', () {
    final shadowed = <String, (StratumFeedbackAccent, FeedbackState, bool)>{
      'strong info': (StratumFeedbackAccent.strong, FeedbackState.info, true),
      'light': (StratumFeedbackAccent.light, FeedbackState.info, false),
      'strong warning': (
        StratumFeedbackAccent.strong,
        FeedbackState.warning,
        false,
      ),
    };
    final families = <String, _BuildShadow>{
      'alert': (size, accent, kind, icon) => StratumAlert(
        size: size,
        description: _twoLines,
        accent: accent,
        feedbackState: kind,
        icon: icon,
        announce: false,
      ),
      'inline alert': (size, accent, kind, icon) => StratumInlineAlert(
        size: size,
        description: 'One',
        accent: accent,
        feedbackState: kind,
        icon: icon,
        announce: false,
      ),
      'toast': (size, accent, kind, icon) => StratumToastPlainLook(
        notice: _notice(
          layout: StratumToastLayout.card,
          size: size,
          accent: accent,
          kind: kind,
          icon: icon,
        ),
      ),
    };

    for (final MapEntry(key: family, value: build) in families.entries) {
      for (final MapEntry(key: look, value: (accent, kind, hasShadow))
          in shadowed.entries) {
        testWidgets('$family draws the icon with the text shadow only where '
            'the text has one: $look', (tester) async {
          for (final size in const [WidgetSize.medium, WidgetSize.large]) {
            await _pump(
              tester,
              build(size, accent, kind, const Icon(Icons.star, key: _appIcon)),
            );

            expect(
              IconTheme.of(tester.element(find.byKey(_appIcon))).shadows,
              hasShadow ? fakeTheme.shadow.text : anyOf(isNull, isEmpty),
              reason: size.name,
            );
          }
        });
      }
    }
  });
}

/// The notice surface or message surface the widgets draw.
bool _isSurface(Widget widget) =>
    widget is StratumAlert ||
    widget is StratumCallout ||
    widget is StratumInlineAlert ||
    widget is StratumInlineCallout ||
    widget is StratumToastPlainLook;
