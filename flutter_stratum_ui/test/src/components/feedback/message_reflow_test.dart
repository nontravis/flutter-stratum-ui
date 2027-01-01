import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_reflow.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_text_row.dart';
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
const _title = 'Sync failed';
// Short words, so the title keeps its width beside the description.
const _shortWords =
    'Try it now, then sync it all and try it a few more times to be sure.';
const _learnMore = 'Learn more';
const _retry = 'Retry';
const _dismiss = 'Dismiss';

void _noop() {}

typedef _Build = Widget Function({
  required String description,
  String? title,
  WidgetSize? size,
  bool onlyPrimary,
  bool withActions,
  VoidCallback? onClose,
  double? customWidth,
  double? customHeight,
  bool showIcon,
});

Widget _inlineAlert({
  required String description,
  String? title,
  WidgetSize? size,
  bool onlyPrimary = false,
  bool withActions = true,
  VoidCallback? onClose,
  double? customWidth,
  double? customHeight,
  bool showIcon = true,
}) => StratumInlineAlert(
  description: description,
  showIcon: showIcon,
  title: title,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  link: onlyPrimary || !withActions
      ? null
      : const StratumLinkText(
          text: _learnMore,
          onPressed: _noop,
          isExternal: false,
        ),
  primaryButton: withActions
      ? const StratumButton(label: _retry, onPressed: _noop)
      : null,
  secondaryButton: onlyPrimary || !withActions
      ? null
      : const StratumButton(label: _dismiss, onPressed: _noop),
  onClose: onClose,
);

Widget _inlineCallout({
  required String description,
  String? title,
  WidgetSize? size,
  bool onlyPrimary = false,
  bool withActions = true,
  VoidCallback? onClose,
  double? customWidth,
  double? customHeight,
  bool showIcon = true,
}) => StratumInlineCallout(
  description: description,
  showIcon: showIcon,
  title: title,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  link: onlyPrimary || !withActions
      ? null
      : const StratumLinkText(
          text: _learnMore,
          onPressed: _noop,
          isExternal: false,
        ),
  primaryButton: withActions
      ? const StratumButton(label: _retry, onPressed: _noop)
      : null,
  secondaryButton: onlyPrimary || !withActions
      ? null
      : const StratumButton(label: _dismiss, onPressed: _noop),
  onClose: onClose,
);

typedef _Case = ({_Build build, Finder subject});

final Map<String, _Case> _widgets = {
  _inlineAlertName: (
    build: _inlineAlert,
    subject: find.byType(StratumInlineAlert),
  ),
  'inline callout': (
    build: _inlineCallout,
    subject: find.byType(StratumInlineCallout),
  ),
};

const _inlineAlertName = 'inline alert';
const _longTitle = 'Synchronising your changes with the server failed again';

const _endPadding = 12.0;

/// The height of the first row's icon box.
const _firstLineHeight = 32.0;
const _textGap = 8.0;

/// The surface's top padding and the text group's own top and bottom padding
/// of one size step.
class _Insets {
  const new({required this.paddingTop, required this.textPadding});

  final double paddingTop;
  final double textPadding;
}

const Map<WidgetSize, _Insets> _insetsOf = {
  WidgetSize.large: _Insets(paddingTop: 8, textPadding: 4),
  WidgetSize.medium: _Insets(paddingTop: 4, textPadding: 4),
};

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

/// What one inline row is made of, in logical pixels.
typedef _Parts = ({double messageLeast, double trailing, double padding});

/// Measures a row's message least width, its trailing group, and the surface
/// padding around the row, on a wide parent so nothing wraps or stacks.
Future<_Parts> _measure(
  WidgetTester tester,
  _Case widget, {
  required String description,
  WidgetSize? size,
  double scale = 1,
}) async {
  await tester.pumpWidget(
    _inParent(
      widget.build(description: 'Hi', size: size, onClose: _noop),
      width: 1600,
      scale: scale,
    ),
  );
  final reflow = tester.renderObject<RenderBox>(find.byType(MessageReflow));
  RenderBox? message;
  reflow.visitChildren((child) => message ??= child as RenderBox);
  final trailing = reflow.size.width - message!.size.width;
  final padding = tester.getSize(widget.subject).width - reflow.size.width;
  await tester.pumpWidget(
    _inParent(
      widget.build(description: description, size: size, withActions: false),
      width: 1600,
      scale: scale,
    ),
  );
  final messageLeast = tester
      .renderObject<RenderBox>(find.byType(MessageReflow))
      .getMinIntrinsicWidth(double.infinity);
  return (messageLeast: messageLeast, trailing: trailing, padding: padding);
}

/// A parent width that leaves [slack] more (or, negative, less) than the
/// message's least width and the trailing group need side by side.
double _widthBeside(_Parts parts, double slack) =>
    parts.padding + parts.messageLeast + parts.trailing + slack;

void main() {
  for (final MapEntry(key: name, value: widget) in _widgets.entries) {
    final (:build, :subject) = widget;
    group(name, () {
      for (final size in [WidgetSize.large, WidgetSize.medium]) {
        testWidgets(
          'puts the actions under the message when the row does not fit: '
          '${size.name}',
          (tester) async {
            final parts = await _measure(
              tester,
              widget,
              description: _description,
              size: size,
            );
            await tester.pumpWidget(
              _inParent(
                build(description: _description, size: size, onClose: _noop),
                width: _widthBeside(parts, -20),
              ),
            );

            expect(tester.takeException(), isNull);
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
          'parent that fits them beside it at the normal size: ${size.name}',
          (tester) async {
            final parts = await _measure(
              tester,
              widget,
              description: _description,
              size: size,
            );
            await tester.pumpWidget(
              _inParent(
                build(description: _description, size: size, onClose: _noop),
                width: _widthBeside(parts, 40),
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

        testWidgets(
          'keeps the title at its one-line width and gives the description '
          'the rest of the row, wrapping beside the title: ${size.name}',
          (tester) async {
            Widget row(double width) => _inParent(
              build(
                description: _shortWords,
                title: _title,
                size: size,
                withActions: false,
                onClose: _noop,
              ),
              width: width,
            );
            await tester.pumpWidget(row(1600));
            final oneLine = tester.getRect(find.text(_title)).size;
            await tester.pumpWidget(row(390));

            final text = tester.getRect(find.byType(MessageTextRow));
            final title = tester.getRect(find.text(_title));
            final description = tester.getRect(find.text(_shortWords));
            expect(title.size, oneLine);
            expect(description.top, lessThan(title.bottom));
            expect(description.left, title.right + _textGap);
            expect(
              tester
                  .renderObject<RenderParagraph>(find.text(_shortWords))
                  .constraints
                  .maxWidth,
              closeTo(text.width - _textGap - oneLine.width, 0.01),
            );
            expect(description.height, greaterThan(title.height * 1.5));
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'mirrors the title beside the description in right-to-left text: '
          '${size.name}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(
                  description: _shortWords,
                  title: _title,
                  size: size,
                  withActions: false,
                  onClose: _noop,
                ),
                width: 390,
                textDirection: TextDirection.rtl,
              ),
            );

            final title = tester.getRect(find.text(_title));
            final description = tester.getRect(find.text(_shortWords));
            expect(title.left - description.right, _textGap);
            expect(description.top, lessThan(title.bottom));
          },
        );

        testWidgets(
          'aligns the title and a wrapping description to the top of the '
          'text group, inset by its padding: ${size.name}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(
                  description: _shortWords,
                  title: _title,
                  size: size,
                  withActions: false,
                ),
                width: 390,
              ),
            );

            final surface = tester.getRect(subject);
            final title = tester.getRect(find.text(_title));
            final description = tester.getRect(find.text(_shortWords));
            final insets = _insetsOf[size]!;
            final inset = insets.paddingTop + insets.textPadding;
            expect(description.height, greaterThan(title.height * 1.5));
            expect(title.top, description.top);
            expect(title.top - surface.top, inset);
            expect(surface.height, 2 * inset + description.height);
          },
        );

        if (name == _inlineAlertName && size == WidgetSize.large) {
          testWidgets(
            'stacks a title too wide to sit beside the description, which '
            'keeps its longest word, and wraps the title in the full width: '
            '${size.name}',
            (tester) async {
              await tester.pumpWidget(
                _inParent(
                  build(
                    description: _longDescription,
                    title: _longTitle,
                    size: size,
                    withActions: false,
                    onClose: _noop,
                  ),
                  width: 360,
                ),
              );

              final title = tester.getRect(find.text(_longTitle));
              final description = tester.getRect(find.text(_longDescription));
              expect(description.top, title.bottom + _textGap);
              expect(description.left, title.left);
              expect(title.width, description.width);
              expect(tester.takeException(), isNull);
            },
          );
        } else {
          testWidgets(
            'keeps a title too wide for the row beside the description, the '
            'title wrapping only to leave the description its longest word: '
            '${size.name}',
            (tester) async {
              await tester.pumpWidget(
                _inParent(
                  build(
                    description: _longDescription,
                    title: _longTitle,
                    size: size,
                    withActions: false,
                    onClose: _noop,
                  ),
                  width: 480,
                ),
              );

              final row = tester.getRect(find.byType(MessageTextRow));
              final title = tester.getRect(find.text(_longTitle));
              final description = tester.getRect(find.text(_longDescription));
              final descriptionLeast = tester
                  .renderObject<RenderParagraph>(find.text(_longDescription))
                  .getMinIntrinsicWidth(double.infinity);
              final titleMaxWidth = tester
                  .renderObject<RenderParagraph>(find.text(_longTitle))
                  .constraints
                  .maxWidth;
              expect(description.top, title.top);
              expect(description.left, title.right + _textGap);
              expect(description.right, lessThanOrEqualTo(row.right));
              expect(description.width, greaterThanOrEqualTo(descriptionLeast));
              expect(
                titleMaxWidth,
                closeTo(row.width - _textGap - descriptionLeast, 0.01),
              );
              expect(tester.takeException(), isNull);
            },
          );
        }

        testWidgets(
          'puts the title over the description when their least widths do '
          'not fit side by side, leaving the title its width: ${size.name}',
          (tester) async {
            final word = 'W' * 40;
            await tester.pumpWidget(
              _inParent(
                build(
                  description: word,
                  title: _title,
                  size: size,
                  withActions: false,
                  onClose: _noop,
                ),
                width: 360,
              ),
            );

            final title = tester.getRect(find.text(_title));
            final description = tester.getRect(find.text(word));
            expect(title.width, greaterThan(0));
            expect(description.top, title.bottom + _textGap);
            expect(description.left, title.left);
            expect(tester.takeException(), isNull);
          },
        );

        testWidgets(
          'keeps the close button at the end of the message row when the '
          'message wraps: ${size.name}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(
                  description: _longDescription,
                  size: size,
                  withActions: false,
                  onClose: _noop,
                ),
                width: 390,
              ),
            );

            final close = tester.getRect(find.byType(StratumModalCloseButton));
            final text = tester.getRect(find.text(_longDescription));
            expect(
              text.height,
              greaterThan(tester.getSize(subject).height / 3),
            );
            expect(close.top, lessThan(text.bottom));
            expect(
              close.right,
              tester.getRect(find.byType(MessageReflow)).right,
            );
          },
        );

        testWidgets(
          'keeps the close button at the end of the message row under '
          'right-to-left text: ${size.name}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(
                  description: _longDescription,
                  size: size,
                  withActions: false,
                  onClose: _noop,
                ),
                width: 390,
                textDirection: TextDirection.rtl,
              ),
            );

            final close = tester.getRect(find.byType(StratumModalCloseButton));
            final text = tester.getRect(find.text(_longDescription));
            expect(close.top, lessThan(text.bottom));
            expect(close.left, tester.getRect(find.byType(MessageReflow)).left);
          },
        );

        testWidgets(
          'keeps the actions and the close button beside a wrapping message '
          'while they fit beside its longest word: ${size.name}',
          (tester) async {
            final parts = await _measure(
              tester,
              widget,
              description: _longDescription,
              size: size,
            );
            await tester.pumpWidget(
              _inParent(
                build(
                  description: _longDescription,
                  size: size,
                  onClose: _noop,
                ),
                width: _widthBeside(parts, 40),
              ),
            );

            final text = tester.getRect(find.text(_longDescription));
            expect(tester.takeException(), isNull);
            expect(
              text.height,
              greaterThan(tester.getSize(subject).height / 3),
            );
            expect(_centerOf(tester, _retryButton), greaterThan(text.top));
            expect(_centerOf(tester, _retryButton), lessThan(text.bottom));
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

      for (final (title, description) in [(null, 'All set'), ('Hi', 'ok')]) {
        for (final slack in [-1.0, 1.0]) {
          testWidgets(
            'keeps the actions beside a message shorter than 120 while its one '
            'line fits, ${title == null ? 'no title' : 'title beside'}: '
            '${slack < 0 ? 'one px short' : 'one px to spare'}',
            (tester) async {
              Widget at(double width) => _inParent(
                build(description: description, title: title, onClose: _noop),
                width: width,
              );
              await tester.pumpWidget(at(1600));
              final oneLine = oneLineRowWidthOf(tester, subject);
              await tester.pumpWidget(at(oneLine + slack));

              final text = tester.getRect(find.text(description));
              final retryTop = tester.getTopLeft(_retryButton).dy;
              expect(tester.takeException(), isNull);
              if (slack < 0) {
                expect(retryTop, greaterThanOrEqualTo(text.bottom));
              } else {
                expect(retryTop, lessThan(text.bottom));
              }
            },
          );
        }
      }

      testWidgets('text scale: a short message with its actions at twice the '
          'text size in a 320 px parent shows no overflow', (tester) async {
        await tester.pumpWidget(
          _inParent(
            SingleChildScrollView(
              child: build(description: 'All set', onClose: _noop),
            ),
            width: 320,
            scale: 2,
          ),
        );

        expect(tester.takeException(), isNull);
      });

      for (final stacked in [false, true]) {
        testWidgets(
          'mirrors in right-to-left text: ${stacked ? 'stacked' : 'one row'}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(
                  description: stacked ? _description : 'Hi',
                  size: WidgetSize.large,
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

      for (final showIcon in [true, false]) {
        testWidgets(
          'text scale: at 0.8 times the text size the text group keeps the '
          'top of the first row: ${showIcon ? 'with' : 'without'} an icon',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(
                  description: 'Hi',
                  size: WidgetSize.large,
                  title: _title,
                  withActions: false,
                  showIcon: showIcon,
                ),
                width: 600,
                scale: 0.8,
              ),
            );

            final surface = tester.getRect(subject);
            final insets = _insetsOf[WidgetSize.large]!;
            expect(
              tester.getRect(find.text(_title)).top - surface.top,
              insets.paddingTop + insets.textPadding,
            );
            if (showIcon) {
              expect(
                tester.getRect(find.byType(Icon)).center.dy - surface.top,
                insets.paddingTop + _firstLineHeight / 2,
              );
            }
          },
        );
      }

      for (final (size, leastWidth) in [
        (WidgetSize.large, 280.0),
        (WidgetSize.medium, 220.0),
      ]) {
        testWidgets(
          'text scale: a long title and description at twice the text size '
          'at the least width stay inside the text row: ${size.name}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                SingleChildScrollView(
                  child: build(
                    description: _longDescription,
                    title: _longTitle,
                    size: size,
                    onClose: _noop,
                  ),
                ),
                width: leastWidth,
                scale: 2,
              ),
            );

            final row = tester.getRect(find.byType(MessageTextRow));
            final title = tester.getRect(find.text(_longTitle));
            final description = tester.getRect(find.text(_longDescription));
            expect(tester.takeException(), isNull);
            expect(title.left, greaterThanOrEqualTo(row.left));
            expect(title.right, lessThanOrEqualTo(row.right));
            expect(description.left, greaterThanOrEqualTo(row.left));
            expect(description.right, lessThanOrEqualTo(row.right));
            expect(description.width, greaterThan(0));
          },
        );
      }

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

      for (final textDirection in TextDirection.values) {
        testWidgets(
          'keeps the close button at the end of the first row and moves only '
          'the actions under the text start once the row is too narrow: '
          '${textDirection.name}',
          (tester) async {
            await tester.pumpWidget(
              _inParent(
                build(description: _description, onClose: _noop),
                width: 320,
                textDirection: textDirection,
              ),
            );

            final reflow = tester.getRect(find.byType(MessageReflow));
            final close = tester.getRect(find.byType(StratumModalCloseButton));
            final text = tester.getRect(find.text(_description));
            final actions = tester.getRect(find.byType(MessageActionRow));
            expect(actions.top, greaterThanOrEqualTo(text.bottom));
            expect(close.bottom, lessThanOrEqualTo(actions.top));
            switch (textDirection) {
              case TextDirection.ltr:
                expect(close.right, reflow.right);
                expect(actions.left, text.left);
              case TextDirection.rtl:
                expect(close.left, reflow.left);
                expect(actions.right, text.right);
            }
          },
        );
      }

      testWidgets('answers its own height inside an IntrinsicHeight once the '
          'actions move under the text', (tester) async {
        Widget at({required bool intrinsic}) {
          final message = build(description: _description, onClose: _noop);
          return _inParent(
            intrinsic ? IntrinsicHeight(child: message) : message,
            width: 320,
          );
        }

        await tester.pumpWidget(at(intrinsic: false));
        final height = tester.getSize(subject).height;
        await tester.pumpWidget(at(intrinsic: true));

        expect(tester.takeException(), isNull);
        expect(tester.getSize(subject).height, height);
      });

      for (final slack in [-1.0, 1.0]) {
        testWidgets(
          'keeps the actions beside the text while the text keeps its least '
          'width of 120: ${slack < 0 ? 'one px short' : 'one px to spare'}',
          (tester) async {
            Widget at(double width) => _inParent(
              build(description: _description, onClose: _noop),
              width: width,
            );
            await tester.pumpWidget(at(1600));
            final reflow = tester.renderObject<RenderBox>(
              find.byType(MessageReflow),
            );
            RenderBox? message;
            reflow.visitChildren((child) => message ??= child as RenderBox);
            final trailing = reflow.size.width - message!.size.width;
            final padding = tester.getSize(subject).width - reflow.size.width;
            final inset =
                tester.getRect(find.text(_description)).left -
                tester.getRect(find.byType(MessageReflow)).left;
            await tester.pumpWidget(
              at(padding + inset + 120 + trailing + slack),
            );

            final text = tester.getRect(find.text(_description));
            final retryTop = tester.getTopLeft(_retryButton).dy;
            if (slack < 0) {
              expect(retryTop, greaterThanOrEqualTo(text.bottom));
            } else {
              expect(retryTop, lessThan(text.bottom));
            }
          },
        );
      }
    });
  }

  group('keeps the side padding under actions that moved under the text', () {
    for (final entry in _widgets.entries) {
      for (final size in [WidgetSize.large, WidgetSize.medium]) {
        for (final (rows, width, onlyPrimary) in [
          (1, 240.0, true),
          (2, 220.0, false),
        ]) {
          testWidgets(
            '${entry.key}, ${size.name}, $rows action row(s)',
            (tester) async {
              await tester.pumpWidget(
                _inParent(
                  entry.value.build(
                    description: _description,
                    size: size,
                    onlyPrimary: onlyPrimary,
                    onClose: _noop,
                  ),
                  width: width,
                ),
              );

              final surface = tester.getRect(entry.value.subject);
              final text = tester.getRect(find.text(_description));
              final actions = tester.getRect(find.byType(MessageActionRow));
              final button = tester.getSize(_retryButton).height;
              expect(actions.top, greaterThanOrEqualTo(text.bottom));
              expect(actions.height, rows == 1 ? button : greaterThan(button));
              expect(surface.bottom - actions.bottom, _endPadding);
            },
            // A desktop target keeps the buttons at their drawn height.
            variant: TargetPlatformVariant.only(TargetPlatform.macOS),
          );
        }
      }
    }
  });
}
