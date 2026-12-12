import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_alert_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_callout_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/cursor_probe.dart';
import '../common/fakes/fake_stratum_theme.dart';
import 'message_look_helpers.dart';

const _description = 'The last sync did not finish.';
const _after = 'After';
const _before = 'Before';
const _retry = 'Retry';
const _english = 'Close';
const _thai = 'ปิด';
const _passed = 'Dismiss this notice';

void _noop() {}

typedef _Build = Widget Function({
  VoidCallback? onClose,
  String? closeLabel,
  StratumFeedbackAction? primaryAction,
  ThemeMode? themeMode,
  bool strong,
});

/// One public constructor and the color its strong accent draws the X in.
typedef _Case = ({_Build build, Color Function() strongX});

final Map<String, _Case> _widgets = {
  'alert': (
    build: ({onClose, closeLabel, primaryAction, themeMode, strong = false}) =>
        StratumAlert(
          description: _description,
          onClose: onClose,
          closeLabel: closeLabel,
          primaryAction: primaryAction,
          themeMode: themeMode,
          accent: strong ? StratumAlertAccent.strong : StratumAlertAccent.light,
        ),
    strongX: () => fakeTheme.color.icon.defaults.primaryOnColor,
  ),
  'inline alert': (
    build: ({onClose, closeLabel, primaryAction, themeMode, strong = false}) =>
        StratumInlineAlert(
          description: _description,
          onClose: onClose,
          closeLabel: closeLabel,
          primaryAction: primaryAction,
          themeMode: themeMode,
          accent: strong ? StratumAlertAccent.strong : StratumAlertAccent.light,
        ),
    strongX: () => fakeTheme.color.icon.defaults.primaryOnColor,
  ),
  'callout': (
    build: ({onClose, closeLabel, primaryAction, themeMode, strong = false}) =>
        StratumCallout(
          description: _description,
          onClose: onClose,
          closeLabel: closeLabel,
          primaryAction: primaryAction,
          themeMode: themeMode,
          accent: strong
              ? StratumCalloutAccent.strong
              : StratumCalloutAccent.light,
        ),
    strongX: () => fakeTheme.color.icon.defaults.primaryInverse,
  ),
  'inline callout': (
    build: ({onClose, closeLabel, primaryAction, themeMode, strong = false}) =>
        StratumInlineCallout(
          description: _description,
          onClose: onClose,
          closeLabel: closeLabel,
          primaryAction: primaryAction,
          themeMode: themeMode,
          accent: strong
              ? StratumCalloutAccent.strong
              : StratumCalloutAccent.light,
        ),
    strongX: () => fakeTheme.color.icon.defaults.primaryInverse,
  ),
};

Finder get _close => find.byType(StratumModalCloseButton);

StratumFeedbackAction _action(String label) =>
    StratumFeedbackAction(label: label, onPressed: _noop);

Widget _host(Widget child, {Locale locale = const Locale('en')}) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  ),
);

Widget _column(List<Widget> children) =>
    Column(mainAxisSize: MainAxisSize.min, children: children);

Future<void> _onMacOs(Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

typedef _Show = Future<void> Function(WidgetTester tester, Widget child);

/// Where the widget sits: a pushed route, and a dialog route above a page.
final List<(String, _Show)> _surfaces = [
  (
    'route',
    (tester, child) async {
      await tester.pumpWidget(
        MaterialApp(home: Material(child: themedHost(child))),
      );
    },
  ),
  (
    'dialog',
    (tester, child) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Material(
              child: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => themedHost(child),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    },
  ),
];

void main() {
  for (final MapEntry(key: name, value: widget) in _widgets.entries) {
    final build = widget.build;
    group(name, () {
      testWidgets('shows no close button without onClose', (tester) async {
        await tester.pumpWidget(_host(build()));
        expect(_close, findsNothing);

        await tester.pumpWidget(_host(build(onClose: _noop)));
        expect(_close, findsOneWidget);
      });

      testWidgets(
        'close moves focus to the next control outside it, then calls onClose',
        (tester) async {
          final focusedAtClose = <String?>[];
          await tester.pumpWidget(
            keyboardHost(
              _column([
                build(
                  onClose: () => focusedAtClose.add(focusedPart()),
                  primaryAction: _action(_retry),
                ),
                const StratumButton(label: _after, onPressed: _noop),
              ]),
            ),
          );
          await tabUntil(tester, 'close');

          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();

          expect(focusedAtClose, [_after]);
        },
      );

      testWidgets(
        'close moves focus to the previous control outside it when nothing '
        'follows',
        (tester) async {
          final focusedAtClose = <String?>[];
          await tester.pumpWidget(
            _host(
              _column([
                const StratumButton(label: _before, onPressed: _noop),
                build(
                  onClose: () => focusedAtClose.add(focusedPart()),
                  primaryAction: _action(_retry),
                ),
              ]),
            ),
          );

          await tester.tap(_close);
          await tester.pump();

          expect(focusedAtClose, [_before]);
        },
      );

      testWidgets(
        'keyboard and focus: Tab still visits the actions before the close '
        'button when an action is added after the first build',
        (tester) async {
          await tester.pumpWidget(keyboardHost(build(onClose: _noop)));
          await tester.pumpWidget(
            keyboardHost(build(onClose: _noop, primaryAction: _action(_retry))),
          );

          expect(await tabStops(tester, 2), [_retry, 'close']);
        },
      );

      testWidgets(
        'close leaves no focus on its own action when nothing is outside it',
        (tester) async {
          final focusedAtClose = <String?>[];
          await tester.pumpWidget(
            _host(
              build(
                onClose: () => focusedAtClose.add(focusedPart()),
                primaryAction: _action(_retry),
              ),
            ),
          );

          await tester.tap(_close);
          await tester.pump();

          expect(focusedAtClose, [null]);
        },
      );

      for (final (surface, show) in _surfaces) {
        testWidgets(
          'close moves focus to the previous control outside it when nothing '
          'follows, in a $surface',
          (tester) async {
            final focusedAtClose = <String?>[];
            await show(
              tester,
              _column([
                const StratumButton(label: _before, onPressed: _noop),
                build(
                  onClose: () => focusedAtClose.add(focusedPart()),
                  primaryAction: _action(_retry),
                ),
              ]),
            );

            await tester.tap(_close);
            await tester.pump();

            expect(focusedAtClose, [_before]);
          },
        );

        testWidgets(
          'close leaves no focus on its own action when nothing is outside '
          'it, in a $surface',
          (tester) async {
            final focusedAtClose = <String?>[];
            await show(
              tester,
              build(
                onClose: () => focusedAtClose.add(focusedPart()),
                primaryAction: _action(_retry),
              ),
            );

            await tester.tap(_close);
            await tester.pump();

            expect(focusedAtClose, [null]);
          },
        );
      }

      for (final (locale, label) in [
        (const Locale('en'), _english),
        (const Locale('th'), _thai),
      ]) {
        testWidgets('close names itself by the built-in label in '
            '${locale.languageCode}, and a passed label wins', (tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(_host(build(onClose: _noop), locale: locale));
          expect(find.semantics.byLabel(label), findsOneWidget);

          await tester.pumpWidget(
            _host(
              build(onClose: _noop, closeLabel: _passed),
              locale: locale,
            ),
          );
          expect(find.semantics.byLabel(_passed), findsOneWidget);
          expect(find.semantics.byLabel(label), findsNothing);

          handle.dispose();
        });
      }

      testWidgets('draws the X and no hint text on desktop, and binds no '
          'Escape', (tester) async {
        await _onMacOs(() async {
          var closed = 0;
          await tester.pumpWidget(keyboardHost(build(onClose: () => closed++)));
          await tabUntil(tester, 'close');

          expect(find.byIcon(PhosphorIconsRegular.x), findsOneWidget);
          expect(find.text('ESC'), findsNothing);

          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pump();
          expect(closed, 0);
        });
      });

      testWidgets('keyboard and focus: Enter on the focused close button '
          'runs onClose', (tester) async {
        var closed = 0;
        await tester.pumpWidget(keyboardHost(build(onClose: () => closed++)));
        await tabUntil(tester, 'close');

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();

        expect(closed, 1);
      });

      testWidgets('pointer and drag: a tap on the close button runs onClose '
          'once', (tester) async {
        var closed = 0;
        await tester.pumpWidget(_host(build(onClose: () => closed++)));

        await tester.tap(_close);
        await tester.pump();

        expect(closed, 1);
      });

      testWidgets('target size: the close button meets the platform size', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(build(onClose: _noop)));

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
        handle.dispose();
      });

      testWidgets('mouse cursor: a mouse on the close button shows the basic '
          'cursor on a native desktop', (tester) async {
        await _onMacOs(() async {
          await tester.pumpWidget(_host(build(onClose: _noop)));

          expect(
            await cursorAt(tester, tester.getCenter(_close)),
            SystemMouseCursors.basic,
          );
        });
      });

      testWidgets(
        "themeMode: hands the widget's own mode to the close button",
        (tester) async {
          await tester.pumpWidget(
            _host(build(onClose: _noop, themeMode: ThemeMode.dark)),
          );

          expect(
            tester.widget<StratumModalCloseButton>(_close).themeMode,
            ThemeMode.dark,
          );
        },
      );

      testWidgets('draws the X in the on-color of the strong accent', (
        tester,
      ) async {
        await tester.pumpWidget(_host(build(onClose: _noop, strong: true)));

        final x = find.descendant(
          of: _close,
          matching: find.byIcon(PhosphorIconsRegular.x),
        );
        expect(tester.widget<Icon>(x).color, isSameColorAs(widget.strongX()));
      });
    });
  }
}
