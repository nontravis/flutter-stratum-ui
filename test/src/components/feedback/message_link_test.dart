import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';

const _description = 'The last sync did not finish.';
const _linkLabel = 'Learn more';
const _customLabel = 'leaves the app';
const _english = 'opens in a new tab';
const _thai = 'เปิดในแท็บใหม่';

void _noop() {}

typedef _Build = Widget Function(StratumFeedbackLink link);

final Map<String, _Build> _widgets = {
  'alert': (link) => StratumAlert(description: _description, link: link),
  'inline alert': (link) =>
      StratumInlineAlert(description: _description, link: link),
  'callout': (link) => StratumCallout(description: _description, link: link),
  'inline callout': (link) =>
      StratumInlineCallout(description: _description, link: link),
};

StratumFeedbackLink _link({bool? isExternal, String? externalLabel}) =>
    StratumFeedbackLink(
      label: _linkLabel,
      onPressed: _noop,
      isExternal: isExternal ?? true,
      externalLabel: externalLabel,
    );

Widget _host(Widget child, {Locale locale = const Locale('en')}) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  ),
);

void main() {
  for (final MapEntry(key: name, value: build) in _widgets.entries) {
    group(name, () {
      testWidgets('shows the external mark on a link that says nothing about '
          'it, and none when it is not external', (tester) async {
        await tester.pumpWidget(
          _host(
            build(
              const StratumFeedbackLink(label: _linkLabel, onPressed: _noop),
            ),
          ),
        );
        expect(
          find.byIcon(PhosphorIconsRegular.arrowSquareOut),
          findsOneWidget,
        );

        await tester.pumpWidget(_host(build(_link(isExternal: false))));
        expect(find.byIcon(PhosphorIconsRegular.arrowSquareOut), findsNothing);
      });

      for (final (locale, label) in [
        (const Locale('en'), _english),
        (const Locale('th'), _thai),
      ]) {
        testWidgets("adds the built-in new-tab label to the link's spoken "
            'label in ${locale.languageCode}', (tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(_host(build(_link()), locale: locale));
          expect(find.semantics.byLabel('$_linkLabel\n$label'), findsOneWidget);

          await tester.pumpWidget(
            _host(build(_link(isExternal: false)), locale: locale),
          );
          expect(find.semantics.byLabel(_linkLabel), findsOneWidget);
          expect(find.semantics.byLabel('$_linkLabel\n$label'), findsNothing);

          handle.dispose();
        });
      }

      testWidgets('a passed external label replaces the built-in one', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          _host(build(_link(externalLabel: _customLabel))),
        );

        expect(
          find.semantics.byLabel('$_linkLabel\n$_customLabel'),
          findsOneWidget,
        );
        expect(find.semantics.byLabel('$_linkLabel\n$_english'), findsNothing);
        handle.dispose();
      });
    });
  }
}
