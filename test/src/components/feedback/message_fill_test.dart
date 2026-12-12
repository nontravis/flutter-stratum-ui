import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';

const _description = 'The last sync did not finish.';

void _noop() {}

typedef _Build = Widget Function({
  required String description,
  double? customWidth,
  double? customHeight,
  WidgetSize? size,
});

typedef _Case = ({
  _Build build,
  Finder subject,
  double mediumLeast,
  double smallLeast,
});

Widget _alert({
  required String description,
  double? customWidth,
  double? customHeight,
  WidgetSize? size,
}) => StratumAlert(
  description: description,
  customWidth: customWidth,
  customHeight: customHeight,
  size: size,
  primaryAction: const StratumFeedbackAction(label: 'Retry', onPressed: _noop),
  onClose: _noop,
);

Widget _callout({
  required String description,
  double? customWidth,
  double? customHeight,
  WidgetSize? size,
}) => StratumCallout(
  description: description,
  customWidth: customWidth,
  customHeight: customHeight,
  size: size,
  primaryAction: const StratumFeedbackAction(label: 'Retry', onPressed: _noop),
  onClose: _noop,
);

Widget _inlineAlert({
  required String description,
  double? customWidth,
  double? customHeight,
  WidgetSize? size,
}) => StratumInlineAlert(
  description: description,
  customWidth: customWidth,
  customHeight: customHeight,
  size: size,
  primaryAction: const StratumFeedbackAction(label: 'Retry', onPressed: _noop),
  onClose: _noop,
);

Widget _inlineCallout({
  required String description,
  double? customWidth,
  double? customHeight,
  WidgetSize? size,
}) => StratumInlineCallout(
  description: description,
  customWidth: customWidth,
  customHeight: customHeight,
  size: size,
  primaryAction: const StratumFeedbackAction(label: 'Retry', onPressed: _noop),
  onClose: _noop,
);

final Map<String, _Case> _widgets = {
  'alert': (
    build: _alert,
    subject: find.byType(StratumAlert),
    mediumLeast: 280,
    smallLeast: 180,
  ),
  'callout': (
    build: _callout,
    subject: find.byType(StratumCallout),
    mediumLeast: 280,
    smallLeast: 180,
  ),
  'inline alert': (
    build: _inlineAlert,
    subject: find.byType(StratumInlineAlert),
    mediumLeast: 280,
    smallLeast: 220,
  ),
  'inline callout': (
    build: _inlineCallout,
    subject: find.byType(StratumInlineCallout),
    mediumLeast: 280,
    smallLeast: 220,
  ),
};

Widget _inParent(Widget child, {double scale = 1}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: themedHost(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 320, child: child),
    ),
  ),
);

void main() {
  for (final MapEntry(
        key: name,
        value: (:build, :subject, :mediumLeast, :smallLeast),
      )
      in _widgets.entries) {
    group(name, () {
      testWidgets("takes its parent's width and adds height for longer text", (
        tester,
      ) async {
        await tester.pumpWidget(_inParent(build(description: _description)));
        final short = tester.getSize(subject);
        await tester.pumpWidget(
          _inParent(build(description: _description * 3)),
        );
        final long = tester.getSize(subject);

        expect(short.width, 320);
        expect(long.width, 320);
        expect(long.height, greaterThan(short.height));
      });

      testWidgets("takes customWidth over its parent's width", (tester) async {
        await tester.pumpWidget(
          themedHost(
            Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: build(description: _description, customWidth: 300),
              ),
            ),
          ),
        );

        expect(tester.getSize(subject).width, 300);
      });

      for (final (size, least) in [
        (WidgetSize.medium, mediumLeast),
        (WidgetSize.small, smallLeast),
      ]) {
        testWidgets(
          'draws the least width of each size when customWidth is below it: '
          '${size.name}',
          (tester) async {
            await tester.pumpWidget(
              themedHost(
                Align(
                  alignment: Alignment.topLeft,
                  child: build(
                    description: _description,
                    customWidth: 100,
                    size: size,
                  ),
                ),
              ),
            );

            expect(tester.getSize(subject).width, least);
          },
        );

        testWidgets('a tight parent narrower than the least width still wins: '
            '${size.name}', (tester) async {
          await tester.pumpWidget(
            themedHost(
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 150,
                  child: SingleChildScrollView(
                    child: build(description: _description, size: size),
                  ),
                ),
              ),
            ),
          );

          expect(tester.getSize(subject).width, 150);
        });
      }

      for (final size in [WidgetSize.medium, WidgetSize.small]) {
        testWidgets(
          'a custom height is a minimum: it raises the widget above its '
          'content, and longer text grows it past the height: ${size.name}',
          (tester) async {
            Widget at(String description, {double? height}) => _inParent(
              build(description: description, customHeight: height, size: size),
            );

            await tester.pumpWidget(at(_description));
            final content = tester.getSize(subject).height;
            await tester.pumpWidget(at(_description, height: content + 80));
            expect(tester.getSize(subject).height, content + 80);

            await tester.pumpWidget(at(_description * 6, height: content + 80));
            expect(tester.getSize(subject).height, greaterThan(content + 80));
          },
        );
      }

      testWidgets(
        'text scale: a long description with no title at twice the text '
        'size in a 320 px parent shows no overflow',
        (tester) async {
          await tester.pumpWidget(
            _inParent(
              SingleChildScrollView(
                child: build(description: _description * 4),
              ),
              scale: 2,
            ),
          );

          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'text scale: twice the text size at a custom width wraps the text '
        'and grows the height with no overflow',
        (tester) async {
          Widget at(double scale) => _inParent(
            Align(
              alignment: Alignment.topLeft,
              child: SingleChildScrollView(
                child: build(description: _description * 3, customWidth: 300),
              ),
            ),
            scale: scale,
          );

          await tester.pumpWidget(at(1));
          final normal = tester.getSize(subject);
          await tester.pumpWidget(at(2));

          expect(tester.takeException(), isNull);
          expect(tester.getSize(subject).width, 300);
          expect(tester.getSize(subject).height, greaterThan(normal.height));
        },
      );

      testWidgets(
        'text scale: twice the text size at a custom height grows the '
        'height past it with no overflow',
        (tester) async {
          await tester.pumpWidget(
            _inParent(
              SingleChildScrollView(
                child: build(description: _description * 6, customHeight: 100),
              ),
              scale: 2,
            ),
          );

          expect(tester.takeException(), isNull);
          expect(tester.getSize(subject).height, greaterThan(100));
        },
      );
    });
  }
}
