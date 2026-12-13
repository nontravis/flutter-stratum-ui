import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_alert_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_callout_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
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

const _callouts = <String, Widget Function()>{
  'callout': _callout,
  'inline callout': _inlineCallout,
};

Widget _alert(FeedbackState kind) => StratumAlert(
  description: 'Text',
  feedbackState: kind,
  accent: StratumAlertAccent.strong,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

Widget _inlineAlert(FeedbackState kind) => StratumInlineAlert(
  description: 'Text',
  feedbackState: kind,
  accent: StratumAlertAccent.strong,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

const _mediumAlerts = <String, Widget Function()>{
  'alert': _mediumAlert,
  'inline alert': _mediumInlineAlert,
};

Widget _mediumAlert() => const StratumAlert(
  description: 'Text',
  accent: StratumAlertAccent.medium,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

Widget _mediumInlineAlert() => const StratumInlineAlert(
  description: 'Text',
  accent: StratumAlertAccent.medium,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

Widget _callout() => const StratumCallout(
  description: 'Text',
  accent: StratumCalloutAccent.strong,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

Widget _inlineCallout() => const StratumInlineCallout(
  description: 'Text',
  accent: StratumCalloutAccent.strong,
  primaryAction: _primary,
  secondaryAction: _secondary,
);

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
    for (final appMode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'theme look: a strong ${entry.key} draws its secondary button in the '
        'dark theme and keeps its primary button as is under an app '
        '${appMode.name} theme',
        (tester) async {
          await tester.pumpWidget(
            defaultSetHost(entry.value(), themeMode: appMode),
          );

          expect(
            textStyleOf(tester, _retry).color,
            isSameColorAs(
              defaultThemeSet.light.color.text.defaults.primaryInverse,
            ),
          );
          expect(
            textStyleOf(tester, _dismiss).color,
            isSameColorAs(darkTheme.color.text.defaults.primaryInverse),
          );
        },
      );
    }
  }
}
