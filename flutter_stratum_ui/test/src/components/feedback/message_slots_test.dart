import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';
import 'message_look_helpers.dart';

const _description = 'The last sync did not finish.';
const _retry = 'Retry';
const _dismiss = 'Dismiss';
const IconData _heart = PhosphorIconsRegular.heart;
const _bigBox = Key('big icon');
const _iconLabel = 'custom icon label';

void _noop() {}

typedef _Entry = ({
  _Build build,
  String? kindWord,
  StratumButtonStyle primaryStyle,
  StratumButtonStyle secondaryStyle,
  WidgetSize buttonSize,
});

typedef _Host = Widget Function(Widget);

/// [child] under the default theme set with the app in the light mode.
Widget _lightAppHost(Widget child) =>
    defaultSetHost(child, themeMode: ThemeMode.light);

typedef _Build = Widget Function({
  StratumButton? primaryButton,
  StratumButton? secondaryButton,
  Widget? icon,
  bool showIcon,
  StratumFeedbackAccent accent,
  ThemeMode? themeMode,
});

/// Each widget with the kind word a screen reader reads first, or null for a
/// callout, which has none.
final Map<String, _Entry> _widgets = {
  'alert': (
    kindWord: 'Warning',
    primaryStyle: StratumButtonStyle.shaded,
    secondaryStyle: StratumButtonStyle.ghost,
    buttonSize: WidgetSize.medium,
    build:
        ({
          primaryButton,
          secondaryButton,
          icon,
          showIcon = true,
          accent = StratumFeedbackAccent.light,
          themeMode,
        }) => StratumAlert(
          description: _description,
          feedbackState: FeedbackState.warning,
          accent: accent,
          themeMode: themeMode,
          primaryButton: primaryButton,
          secondaryButton: secondaryButton,
          icon: icon,
          showIcon: showIcon,
        ),
  ),
  'inline alert': (
    kindWord: 'Warning',
    primaryStyle: StratumButtonStyle.shaded,
    secondaryStyle: StratumButtonStyle.ghost,
    buttonSize: WidgetSize.small,
    build:
        ({
          primaryButton,
          secondaryButton,
          icon,
          showIcon = true,
          accent = StratumFeedbackAccent.light,
          themeMode,
        }) => StratumInlineAlert(
          description: _description,
          feedbackState: FeedbackState.warning,
          accent: accent,
          themeMode: themeMode,
          primaryButton: primaryButton,
          secondaryButton: secondaryButton,
          icon: icon,
          showIcon: showIcon,
        ),
  ),
  'callout': (
    kindWord: null,
    primaryStyle: StratumButtonStyle.filledBrand,
    secondaryStyle: StratumButtonStyle.outline,
    buttonSize: WidgetSize.medium,
    build:
        ({
          primaryButton,
          secondaryButton,
          icon,
          showIcon = true,
          accent = StratumFeedbackAccent.light,
          themeMode,
        }) => StratumCallout(
          description: _description,
          accent: accent,
          themeMode: themeMode,
          primaryButton: primaryButton,
          secondaryButton: secondaryButton,
          icon: icon,
          showIcon: showIcon,
        ),
  ),
  'inline callout': (
    kindWord: null,
    primaryStyle: StratumButtonStyle.filledBrand,
    secondaryStyle: StratumButtonStyle.outline,
    buttonSize: WidgetSize.small,
    build:
        ({
          primaryButton,
          secondaryButton,
          icon,
          showIcon = true,
          accent = StratumFeedbackAccent.light,
          themeMode,
        }) => StratumInlineCallout(
          description: _description,
          accent: accent,
          themeMode: themeMode,
          primaryButton: primaryButton,
          secondaryButton: secondaryButton,
          icon: icon,
          showIcon: showIcon,
        ),
  ),
};

const _retryButton = StratumButton(label: _retry, onPressed: _noop);
const _dismissButton = StratumButton(label: _dismiss, onPressed: _noop);

/// What a button draws: its words' color, its fills, and its box height.
typedef _Drawn = ({Color? text, List<Color> fills, double? height});

_Drawn _drawnBy(WidgetTester tester, String label) {
  final button = find.widgetWithText(StratumButton, label);
  final boxes = paintCalls(tester, button, #drawRRect);
  return (
    text: textStyleOf(tester, label).color,
    fills: fillColors(tester, button),
    height: boxes.isEmpty ? null : (boxes.first[0]! as RRect).height,
  );
}

Matcher _sameLookAs(_Drawn reference) => predicate<_Drawn>(
  (drawn) =>
      drawn.height == reference.height &&
      drawn.fills.length == reference.fills.length &&
      [
        for (var i = 0; i < drawn.fills.length; i++)
          drawn.fills[i] == reference.fills[i],
      ].every((same) => same) &&
      drawn.text == reference.text,
  'draws the look of the reference button',
);

/// [button] drawn alone under [host], as the reference for a slot button.
Future<_Drawn> _aloneDrawn(
  WidgetTester tester,
  StratumButton button, {
  required Widget Function(Widget) host,
}) async {
  await tester.pumpWidget(host(button));
  await tester.pumpAndSettle();
  return _drawnBy(tester, button.label);
}

void main() {
  for (final MapEntry(key: name, value: entry) in _widgets.entries) {
    final build = entry.build;
    group(name, () {
      testWidgets('shows no action row when no slot is passed', (tester) async {
        await tester.pumpWidget(themedHost(build()));

        expect(find.byType(MessageActionRow), findsNothing);
        expect(find.byType(StratumButton), findsNothing);
      });

      testWidgets("a button the developer leaves unstyled takes its slot's "
          'default look', (tester) async {
        await tester.pumpWidget(
          themedHost(
            build(primaryButton: _retryButton, secondaryButton: _dismissButton),
          ),
        );
        await tester.pumpAndSettle();
        final primary = _drawnBy(tester, _retry);
        final secondary = _drawnBy(tester, _dismiss);

        final primaryRef = await _aloneDrawn(
          tester,
          StratumButton(
            label: _retry,
            style: entry.primaryStyle,
            size: entry.buttonSize,
            onPressed: _noop,
          ),
          host: themedHost,
        );
        final secondaryRef = await _aloneDrawn(
          tester,
          StratumButton(
            label: _dismiss,
            style: entry.secondaryStyle,
            size: entry.buttonSize,
            onPressed: _noop,
          ),
          host: themedHost,
        );

        expect(primary, _sameLookAs(primaryRef));
        expect(secondary, _sameLookAs(secondaryRef));
      });

      testWidgets('a rebuild that adds a slot shows the action row with its '
          'default look, and one that removes every slot hides it', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(build()));
        expect(find.byType(MessageActionRow), findsNothing);

        await tester.pumpWidget(
          themedHost(build(secondaryButton: _dismissButton)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MessageActionRow), findsOneWidget);
        final shown = _drawnBy(tester, _dismiss);
        final reference = await _aloneDrawn(
          tester,
          StratumButton(
            label: _dismiss,
            style: entry.secondaryStyle,
            size: entry.buttonSize,
            onPressed: _noop,
          ),
          host: themedHost,
        );
        expect(shown, _sameLookAs(reference));

        await tester.pumpWidget(themedHost(build()));
        expect(find.byType(MessageActionRow), findsNothing);
      });

      for (final (field, own, host, surfaceMode)
          in <(String, StratumButton, _Host, ThemeMode?)>[
            (
              'style',
              const StratumButton(
                label: _retry,
                style: StratumButtonStyle.filled,
                onPressed: _noop,
              ),
              themedHost,
              null,
            ),
            (
              'size',
              const StratumButton(
                label: _retry,
                size: WidgetSize.large,
                onPressed: _noop,
              ),
              themedHost,
              null,
            ),
            (
              'mode',
              const StratumButton(
                label: _retry,
                themeMode: ThemeMode.light,
                onPressed: _noop,
              ),
              _lightAppHost,
              ThemeMode.dark,
            ),
          ]) {
        testWidgets('a $field the developer sets on a slot button wins', (
          tester,
        ) async {
          await tester.pumpWidget(
            host(build(primaryButton: own, themeMode: surfaceMode)),
          );
          await tester.pumpAndSettle();
          final inSurface = _drawnBy(tester, _retry);

          // The surface's own look for this slot, which the field must beat.
          final surfaceLook = await _aloneDrawn(
            tester,
            StratumButton(
              label: _retry,
              style: entry.primaryStyle,
              size: entry.buttonSize,
              themeMode: surfaceMode,
              onPressed: _noop,
            ),
            host: host,
          );
          // Only the set field differs from the surface's default look.
          final reference = await _aloneDrawn(
            tester,
            StratumButton(
              label: _retry,
              style: own.style ?? entry.primaryStyle,
              size: own.size ?? entry.buttonSize,
              themeMode: own.themeMode,
              onPressed: _noop,
            ),
            host: host,
          );

          expect(inSurface, _sameLookAs(reference));
          expect(inSurface, isNot(_sameLookAs(surfaceLook)));
        });
      }

      testWidgets('a developer icon replaces the kind glyph at the icon size '
          'and the kind word still reads', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(build()));
        final glyphSize = tester.getSize(find.byType(Icon));
        final surfaceHeight = tester
            .getSize(find.byType(entry.build().runtimeType))
            .height;

        await tester.pumpWidget(
          themedHost(
            build(icon: const SizedBox(key: _bigBox, width: 200, height: 200)),
          ),
        );
        expect(tester.getSize(find.byKey(_bigBox)), glyphSize);
        expect(
          tester.getSize(find.byType(entry.build().runtimeType)).height,
          surfaceHeight,
        );

        await tester.pumpWidget(
          themedHost(
            build(
              icon: Semantics(label: _iconLabel, child: const Icon(_heart)),
            ),
          ),
        );
        expect(find.byIcon(_heart), findsOneWidget);
        expect(tester.getSize(find.byIcon(_heart)), glyphSize);
        expect(find.bySemanticsLabel(_iconLabel), findsNothing);
        final word = entry.kindWord;
        if (word != null) {
          expect(find.bySemanticsLabel(RegExp('^$word')), findsOneWidget);
        }
        handle.dispose();
      });

      testWidgets('show icon off draws no icon', (tester) async {
        await tester.pumpWidget(
          themedHost(build(showIcon: false, icon: const Icon(_heart))),
        );

        expect(find.byType(Icon), findsNothing);
      });
    });
  }
}
