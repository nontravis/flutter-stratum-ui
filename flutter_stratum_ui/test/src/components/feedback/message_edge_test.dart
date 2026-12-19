import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/assertion_matchers.dart';
import '../common/fakes/fake_stratum_theme.dart';

const _description = 'The last sync did not finish.';

void _noop() {}

typedef _Build = Widget Function(String title, String description);

final Map<String, _Build> _everyWidget = {
  'alert': (title, description) =>
      StratumAlert(title: title, description: description, onClose: _noop),
  'callout': (title, description) =>
      StratumCallout(title: title, description: description, onClose: _noop),
  'inline alert': (title, description) => StratumInlineAlert(
    title: title,
    description: description,
    onClose: _noop,
  ),
  'inline callout': (title, description) => StratumInlineCallout(
    title: title,
    description: description,
    onClose: _noop,
  ),
  'state section': (title, description) =>
      StratumStateSection(title: title, description: description),
  'empty state section': (title, description) =>
      StratumEmptyStateSection(title: title, description: description),
};

void main() {
  group('an empty text stops a debug build, naming the prop', () {
    final emptied = <String, Widget Function()>{
      'alert description': () => StratumAlert(description: ''),
      'alert title': () => StratumAlert(description: _description, title: ''),
      'alert closeLabel': () =>
          StratumAlert(description: _description, closeLabel: ''),
      'alert kindLabel': () =>
          StratumAlert(description: _description, kindLabel: ''),
      'inline alert description': () => StratumInlineAlert(description: ''),
      'inline alert title': () =>
          StratumInlineAlert(description: _description, title: ''),
      'inline alert closeLabel': () =>
          StratumInlineAlert(description: _description, closeLabel: ''),
      'inline alert kindLabel': () =>
          StratumInlineAlert(description: _description, kindLabel: ''),
      'callout description': () => StratumCallout(description: ''),
      'callout title': () =>
          StratumCallout(description: _description, title: ''),
      'callout closeLabel': () =>
          StratumCallout(description: _description, closeLabel: ''),
      'inline callout description': () => StratumInlineCallout(description: ''),
      'inline callout title': () =>
          StratumInlineCallout(description: _description, title: ''),
      'inline callout closeLabel': () =>
          StratumInlineCallout(description: _description, closeLabel: ''),
      'state section title': () =>
          StratumStateSection(title: '', description: _description),
      'state section description': () =>
          StratumStateSection(title: 'Title', description: ''),
      'empty state section title': () =>
          StratumEmptyStateSection(title: '', description: _description),
      'empty state section description': () =>
          StratumEmptyStateSection(title: 'Title', description: ''),
    };
    for (final MapEntry(key: name, value: build) in emptied.entries) {
      test(name, () {
        final prop = name.split(' ').last;
        expect(build, throwsAssertionNaming(prop));
      });
    }
  });

  for (final MapEntry(key: name, value: build) in _everyWidget.entries) {
    group(name, () {
      testWidgets('in a row, inside an Expanded, takes the width the row '
          'gives it', (tester) async {
        final subject = build('Title', _description);
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 400,
              child: Row(
                textDirection: TextDirection.ltr,
                children: [Expanded(child: subject)],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(subject.runtimeType)).width, 400);
      });

      final texts = {
        'Thai': 'ซิงก์ข้อมูลล้มเหลว กรุณาลองใหม่อีกครั้งภายหลัง',
        'emoji with combining marks': 'Sync stopped 👨‍👩‍👧‍👦 é 🏳️‍🌈 ✅',
        'a 300-character unbroken word': 'W' * 300,
      };
      for (final MapEntry(key: label, value: text) in texts.entries) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('draws $label in a 200 px parent at text scale $scale '
              'with no overflow', (tester) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: themedHost(
                  SizedBox(
                    width: 200,
                    child: SingleChildScrollView(child: build(text, text)),
                  ),
                ),
              ),
            );

            expect(tester.takeException(), isNull);
            expect(find.text(text), findsWidgets);
          });
        }
      }
    });
  }

  for (final name in ['alert', 'callout']) {
    testWidgets('the $name mirrors in right-to-left text: the icon at the '
        'right, the close button at the left', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: _everyWidget[name]!('Title', _description),
          ),
          textDirection: TextDirection.rtl,
        ),
      );

      final text = tester.getRect(find.text(_description));
      final close = tester.getRect(find.byType(StratumModalCloseButton));
      final icon = tester.getRect(find.byType(Icon).first);
      expect(close.right, lessThan(text.left));
      expect(icon.left, greaterThan(text.right));
    });
  }
}
