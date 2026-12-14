import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';
import 'message_look_helpers.dart';

const _retry = 'Retry';
const _dismiss = 'Dismiss';

void _noop() {}

const _primary = StratumFeedbackAction(label: _retry, onPressed: _noop);
const _secondary = StratumFeedbackAction(label: _dismiss, onPressed: _noop);

const _alerts = <String, Widget Function(FeedbackState)>{
  'alert': _alert,
  'inline alert': _inlineAlert,
};

const _callouts = <String, Widget Function({ThemeMode? themeMode})>{
  'callout': _callout,
  'inline callout': _inlineCallout,
};

Widget _alert(FeedbackState kind) => StratumAlert(
  description: 'Text',
  feedbackState: kind,
  accent: StratumFeedbackAccent.strong,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

Widget _inlineAlert(FeedbackState kind) => StratumInlineAlert(
  description: 'Text',
  feedbackState: kind,
  accent: StratumFeedbackAccent.strong,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

const _mediumAlerts = <String, Widget Function()>{
  'alert': _mediumAlert,
  'inline alert': _mediumInlineAlert,
};

Widget _mediumAlert() => const StratumAlert(
  description: 'Text',
  accent: StratumFeedbackAccent.medium,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

Widget _mediumInlineAlert() => const StratumInlineAlert(
  description: 'Text',
  accent: StratumFeedbackAccent.medium,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

Widget _callout({ThemeMode? themeMode}) => StratumCallout(
  description: 'Text',
  accent: StratumFeedbackAccent.strong,
  primaryAction: _primary,
  secondaryAction: _secondary,
  themeMode: themeMode,
);

Widget _inlineCallout({ThemeMode? themeMode}) => StratumInlineCallout(
  description: 'Text',
  accent: StratumFeedbackAccent.strong,
  primaryAction: _primary,
  secondaryAction: _secondary,
  themeMode: themeMode,
);

/// The least contrast a button fill keeps against the surface around it.
const double _nonTextContrast = 3;

double _contrastOf(Color a, Color b) {
  final (lighter, darker) = a.computeLuminance() > b.computeLuminance()
      ? (a, b)
      : (b, a);
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

/// The button labeled [label].
Finder _buttonOf(String label) => find
    .ancestor(of: find.text(label), matching: find.byType(StratumButton))
    .first;

void main() {
  for (final entry in _alerts.entries) {
    for (final kind in FeedbackState.values) {
      for (final appMode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'theme look: a strong ${kind.name} ${entry.key} draws its buttons '
          'in the ${kind == FeedbackState.warning ? 'light' : 'dark'} theme '
          'under an app ${appMode.name} theme',
          (tester) async {
            await tester.pumpWidget(
              defaultSetHost(entry.value(kind), themeMode: appMode),
            );

            final expected = kind == FeedbackState.warning
                ? defaultThemeSet.light.color.text.defaults.primary
                : darkTheme.color.text.defaults.primary;
            expect(textStyleOf(tester, _retry).color, isSameColorAs(expected));
            expect(
              textStyleOf(tester, _dismiss).color,
              isSameColorAs(expected),
            );
          },
        );
      }
    }
  }

  for (final entry in _mediumAlerts.entries) {
    testWidgets(
      'theme look: a medium ${entry.key} draws its buttons in the app dark '
      'theme under an app dark theme',
      (tester) async {
        await tester.pumpWidget(
          defaultSetHost(entry.value(), themeMode: ThemeMode.dark),
        );

        final expected = darkTheme.color.text.defaults.primary;
        expect(textStyleOf(tester, _retry).color, isSameColorAs(expected));
        expect(textStyleOf(tester, _dismiss).color, isSameColorAs(expected));
      },
    );
  }

  for (final entry in _callouts.entries) {
    // The surface keeps its dark Figma look under an app light theme and
    // turns light under an app dark one, or when given the dark mode.
    for (final (appMode, givenMode, onDark) in [
      (ThemeMode.light, null, true),
      (ThemeMode.dark, null, false),
      (ThemeMode.light, ThemeMode.dark, false),
    ]) {
      final where =
          'under an app ${appMode.name} theme'
          '${givenMode == null ? '' : ' given the ${givenMode.name} mode'}';
      testWidgets(
        'theme look: a strong ${entry.key} draws its secondary button in the '
        'mode of its ${onDark ? 'dark' : 'light'} surface and keeps its '
        'primary button as is $where',
        (tester) async {
          await tester.pumpWidget(
            defaultSetHost(
              entry.value(themeMode: givenMode),
              themeMode: appMode,
            ),
          );

          final secondaryTheme = onDark ? darkTheme : defaultThemeSet.light;
          expect(
            textStyleOf(tester, _retry).color,
            isSameColorAs(
              defaultThemeSet.light.color.text.defaults.primaryInverse,
            ),
          );
          expect(
            textStyleOf(tester, _dismiss).color,
            isSameColorAs(secondaryTheme.color.text.defaults.primaryInverse),
          );
        },
      );

      testWidgets(
        'contrast and labels: a strong ${entry.key} keeps its secondary fill '
        'apart from its surface $where',
        (tester) async {
          await tester.pumpWidget(
            defaultSetHost(
              entry.value(themeMode: givenMode),
              themeMode: appMode,
            ),
          );

          final callout = find.byType(entry.value().runtimeType);
          final surface = fillColors(tester, callout).first;
          final fill = Color.alphaBlend(
            fillColors(tester, _buttonOf(_dismiss)).first,
            surface,
          );
          expect(
            _contrastOf(fill, surface),
            greaterThanOrEqualTo(_nonTextContrast),
          );
        },
      );
    }
  }
}
