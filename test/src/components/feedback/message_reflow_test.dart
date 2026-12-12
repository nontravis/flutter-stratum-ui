import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../common/fakes/fake_stratum_theme.dart';
import 'message_look_helpers.dart';

const _description = 'The last sync did not finish.';
const _longDescription =
    'The last sync did not finish, so the changes made on this device are '
    'still waiting to be sent. Check the connection and try again. '
    'The last sync did not finish, so the changes made on this device are '
    'still waiting to be sent. Check the connection and try again.';
const _learnMore = 'Learn more';
const _retry = 'Retry';
const _dismiss = 'Dismiss';

void _noop() {}

typedef _Build = Widget Function({
  required String description,
  WidgetSize? size,
  bool onlyPrimary,
  VoidCallback? onClose,
  double? customWidth,
  double? customHeight,
});

Widget _inlineAlert({
  required String description,
  WidgetSize? size,
  bool onlyPrimary = false,
  VoidCallback? onClose,
  double? customWidth,
  double? customHeight,
}) => StratumInlineAlert(
  description: description,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  link: onlyPrimary
      ? null
      : const StratumFeedbackLink(
          label: _learnMore,
          onPressed: _noop,
          isExternal: false,
        ),
  primaryAction: const StratumFeedbackAction(label: _retry, onPressed: _noop),
  secondaryAction: onlyPrimary
      ? null
      : const StratumFeedbackAction(label: _dismiss, onPressed: _noop),
  onClose: onClose,
);

Widget _inlineCallout({
  required String description,
  WidgetSize? size,
  bool onlyPrimary = false,
  VoidCallback? onClose,
  double? customWidth,
  double? customHeight,
}) => StratumInlineCallout(
  description: description,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  link: onlyPrimary
      ? null
      : const StratumFeedbackLink(
          label: _learnMore,
          onPressed: _noop,
          isExternal: false,
        ),
  primaryAction: const StratumFeedbackAction(label: _retry, onPressed: _noop),
  secondaryAction: onlyPrimary
      ? null
      : const StratumFeedbackAction(label: _dismiss, onPressed: _noop),
  onClose: onClose,
);

typedef _Case = ({_Build build, Finder subject});

final Map<String, _Case> _widgets = {
  'inline alert': (
    build: _inlineAlert,
    subject: find.byType(StratumInlineAlert),
  ),
  'inline callout': (
    build: _inlineCallout,
    subject: find.byType(StratumInlineCallout),
  ),
};

const _endPadding = 12.0;

Widget _inParent(
  Widget child, {
  required double width,
  double scale = 1,
  TextDirection textDirection = TextDirection.ltr,
}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: themedHost(
    textDirection: textDirection,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: child),
    ),
  ),
);

Finder get _retryButton => find.widgetWithText(StratumButton, _retry);

double _centerOf(WidgetTester tester, Finder finder) =>
    tester.getRect(finder).center.dy;

void main() {
  for (final MapEntry(key: name, value: (:build, :subject))
      in _widgets.entries) {
    group(name, () {
      for (final size in [WidgetSize.medium, WidgetSize.small]) {
        testWidgets(
          'puts the actions under the message when the row does not fit: '
          '${size.name}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(description: _description, size: size),
                width: 320,
              ),
            );

            expect(
              tester.getTopLeft(_retryButton).dy,
              greaterThanOrEqualTo(
                tester.getBottomLeft(find.text(_description)).dy,
              ),
            );
          },
        );

        testWidgets(
          'puts the actions under the message at twice the text size in a '
          'wide parent: ${size.name}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(description: _description, size: size),
                width: 800,
                scale: 2,
              ),
            );

            expect(
              tester.getTopLeft(_retryButton).dy,
              greaterThanOrEqualTo(
                tester.getBottomLeft(find.text(_description)).dy,
              ),
            );
          },
        );

        testWidgets('keeps one row when it fits: ${size.name}', (tester) async {
          await tester.pumpWidget(
            _inParent(
              build(description: _description, size: size, onlyPrimary: true),
              width: 800,
            ),
          );

          expect(
            _centerOf(tester, _retryButton),
            closeTo(_centerOf(tester, find.text(_description)), 1),
          );
          expect(
            tester.getTopLeft(_retryButton).dx,
            greaterThan(tester.getTopRight(find.text(_description)).dx),
          );
        });
      }

      testWidgets('moves the actions and the close button down together, '
          'the close button at the end edge', (tester) async {
        await tester.pumpWidget(
          _inParent(
            build(description: _description, onClose: _noop),
            width: 320,
          ),
        );

        final close = find.byType(StratumModalCloseButton);
        expect(
          tester.getTopLeft(close).dy,
          greaterThanOrEqualTo(
            tester.getBottomLeft(find.text(_description)).dy,
          ),
        );
        final actions = tester.getRect(find.byType(MessageActionRow));
        expect(_centerOf(tester, close), greaterThan(actions.top));
        expect(_centerOf(tester, close), lessThan(actions.bottom));
        expect(
          tester.getRect(close).right,
          tester.getRect(subject).right - _endPadding,
        );
      });

      for (final stacked in [false, true]) {
        testWidgets(
          'mirrors in right-to-left text: ${stacked ? 'stacked' : 'one row'}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(
                  description: stacked ? _description : 'Hi',
                  onlyPrimary: !stacked,
                  onClose: _noop,
                ),
                width: stacked ? 320 : 800,
                textDirection: TextDirection.rtl,
              ),
            );

            final surface = tester.getRect(subject);
            final close = tester.getRect(find.byType(StratumModalCloseButton));
            final retry = tester.getRect(_retryButton);
            final text = tester.getRect(
              find.text(stacked ? _description : 'Hi'),
            );
            expect(close.left, surface.left + _endPadding);
            if (stacked) {
              expect(retry.right, greaterThan(surface.center.dx));
              expect(retry.top, greaterThanOrEqualTo(text.bottom));
            } else {
              expect(close.right, lessThan(retry.left));
              expect(retry.right, lessThan(text.left));
            }
          },
        );
      }

      testWidgets('keeps the link, the buttons, then the close button in the '
          'Tab order in one row', (tester) async {
        await tester.pumpWidget(
          keyboardHost(
            SizedBox(
              width: 800,
              child: build(description: 'Hi', onClose: _noop),
            ),
          ),
        );

        expect(
          _centerOf(tester, _retryButton),
          closeTo(_centerOf(tester, find.text('Hi')), 1),
        );
        expect(await tabStops(tester, 4), [
          _learnMore,
          _dismiss,
          _retry,
          'close',
        ]);
      });

      testWidgets('keeps the link, the buttons, then the close button in the '
          'Tab order once the row stacks', (tester) async {
        await tester.pumpWidget(
          keyboardHost(
            SizedBox(
              width: 320,
              child: build(description: _description, onClose: _noop),
            ),
          ),
        );

        expect(await tabStops(tester, 4), [
          _learnMore,
          _dismiss,
          _retry,
          'close',
        ]);
      });

      testWidgets(
        'text scale: a long description with no title at twice the text '
        'size in a 320 px parent shows no overflow',
        (tester) async {
          await tester.pumpWidget(
            _inParent(
              SingleChildScrollView(
                child: build(description: _longDescription, onClose: _noop),
              ),
              width: 320,
              scale: 2,
            ),
          );

          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'text scale: twice the text size at a custom width keeps the whole '
        'action group under the text and grows the height with no overflow',
        (tester) async {
          Widget at(double scale) => _inParent(
            SingleChildScrollView(
              child: Align(
                alignment: Alignment.topLeft,
                child: build(
                  description: _longDescription,
                  onClose: _noop,
                  customWidth: 320,
                ),
              ),
            ),
            width: 400,
            scale: scale,
          );

          await tester.pumpWidget(at(1));
          final normal = tester.getSize(subject);
          await tester.pumpWidget(at(2));

          expect(tester.takeException(), isNull);
          expect(tester.getSize(subject).width, 320);
          expect(tester.getSize(subject).height, greaterThan(normal.height));
          expect(
            tester.getTopLeft(_retryButton).dy,
            greaterThanOrEqualTo(
              tester.getBottomLeft(find.text(_longDescription)).dy,
            ),
          );
        },
      );

      testWidgets(
        'text scale: twice the text size at a custom height grows the '
        'height past it with the whole action group and no overflow',
        (tester) async {
          await tester.pumpWidget(
            _inParent(
              SingleChildScrollView(
                child: build(
                  description: _longDescription,
                  onClose: _noop,
                  customHeight: 100,
                ),
              ),
              width: 320,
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
