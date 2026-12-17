import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_first_load.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_view/stratum_chat_view_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/loading_more/loading_more.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const double _hostWidth = 400;
const double _hostHeight = 700;

/// How far the tests drag at once; a drag that long never flings the list.
const double _dragStep = 300;

/// How far below the list's top edge its oldest message sits: the list
/// padding plus the padding around each message.
const double _firstMessageInset = 28;

/// How far a held message may sit from its place, in logical px: layout
/// rounds no further than this.
const double _placeTolerance = 0.5;

const Duration _frame = Duration(milliseconds: 50);

final DateTime _now = DateTime(2026, 12, 12, 10);

/// The minutes between two messages: over 5, so each message is a group of
/// its own and every row is as tall as the others.
const int _gapMinutes = 6;

final RegExp _nodeLabel = RegExp('label: "([^"]*)"');

/// The least WCAG contrast ratio of text on its page.
const double _minTextContrast = 4.5;

/// The WCAG contrast ratio of [a] on [b].
double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

const StratumChatUser _me = StratumChatUser(id: 'me', name: 'Me');
const StratumChatUser _anna = StratumChatUser(id: 'anna', name: 'Anna');

StratumChatMessageData _message(int number, {StratumChatUser author = _anna}) =>
    StratumChatMessageData(
      id: 'm$number',
      author: author,
      time: _now.subtract(Duration(minutes: (100 - number) * _gapMinutes)),
      text: 'Message $number',
    );

/// Messages `from` to `to` inclusive, oldest first.
List<StratumChatMessageData> _thread(
  int to, {
  int from = 1,
  StratumChatUser author = _anna,
}) => [for (var i = from; i <= to; i++) _message(i, author: author)];

void _ignoreSend(String text) {}

StratumChatView _view({
  List<StratumChatMessageData>? messages,
  StratumChatFirstLoad firstLoad = StratumChatFirstLoad.done,
  bool hasOlder = false,
  String? emptyLabel,
  String? loadErrorText,
  String? retryLabel,
  String? jumpToLatestLabel,
  String Function(int count)? newMessagesLabel,
  VoidCallback? onLoadOlder,
  VoidCallback? onLoadRetryPressed,
  VoidCallback? onJumpToUnreadPressed,
  StratumChatViewCustomStyle? customStyle,
}) => StratumChatView(
  messages: messages ?? _thread(40),
  currentUser: _me,
  thread: 'Support',
  now: _now,
  firstLoad: firstLoad,
  hasOlder: hasOlder,
  emptyLabel: emptyLabel,
  loadErrorText: loadErrorText,
  retryLabel: retryLabel,
  jumpToLatestLabel: jumpToLatestLabel,
  newMessagesLabel: newMessagesLabel,
  onSend: _ignoreSend,
  onLoadOlder: onLoadOlder,
  onLoadRetryPressed: onLoadRetryPressed,
  onJumpToUnreadPressed: onJumpToUnreadPressed,
  customStyle: customStyle,
);

/// [child] in a fixed window under the app's keyboard keys, with the media
/// query [media].
Widget _host(
  Widget child, {
  MediaQueryData media = const MediaQueryData(),
  StratumThemeData? theme,
}) => MediaQuery(
  data: media,
  child: themedHost(
    Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: {
          ...WidgetsApp.defaultActions,
          DismissIntent: DoNothingAction(),
        },
        child: DefaultTextEditingShortcuts(
          child: FocusScope(
            autofocus: true,
            child: Overlay.wrap(
              child: ColoredBox(
                color: (theme ?? fakeTheme).color.background.defaults.normal,
                child: SizedBox(
                  width: _hostWidth,
                  height: _hostHeight,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    theme: theme,
  ),
);

/// [child] on the page of the bundled theme [name].
Widget _namedThemeHost(Widget child, String name) {
  final dark = name.endsWith('Dark') || name == 'dark';
  final highContrast = name.startsWith('highContrast');
  final theme = defaultThemeSet.pick(dark: dark, highContrast: highContrast);
  return StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    highContrast: highContrast
        ? StratumHighContrastMode.on
        : StratumHighContrastMode.off,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(),
        child: Overlay.wrap(
          child: ColoredBox(
            color: theme.color.background.defaults.normal,
            child: SizedBox(
              width: _hostWidth,
              height: _hostHeight,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

Finder get _list => find.byType(CustomScrollView);

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: _list, matching: find.byType(Scrollable)),
    )
    .position;

final Finder _jump = find.byIcon(PhosphorIconsRegular.arrowDown);

Finder _pill(String text) => find.widgetWithText(StratumButton, text);

/// The width [target] paints at, a scale included.
double _paintedWidth(WidgetTester tester, Finder target) =>
    tester.getBottomRight(target).dx - tester.getTopLeft(target).dx;

/// The color of the focus ring the focus border inside [surface] paints.
Color _ring(WidgetTester tester, Finder surface) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(of: surface, matching: find.byType(StratumFocusBorder))
          .first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().last.color;
      }
      return true;
    }),
  );
  return color;
}

/// Whether the focus sits inside the composer.
bool _inComposer(WidgetTester tester) =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumChatMessageInput>() !=
    null;

/// The top of each message text the list builds, by its words.
Map<String, double> _tops(WidgetTester tester) => {
  for (final element in find.byType(RichText).evaluate())
    if ((element.widget as RichText).text.toPlainText().startsWith('Message '))
      (element.widget as RichText).text.toPlainText(): tester
          .getTopLeft(find.byWidget(element.widget))
          .dy,
};

/// Expects every message text built in both [before] and [after] at the same
/// screen position, and at least [least] of them.
void _expectHeld(
  Map<String, double> before,
  Map<String, double> after, {
  int least = 3,
}) {
  final shared = before.keys.where(after.containsKey).toList();
  expect(shared.length, greaterThanOrEqualTo(least));
  for (final key in shared) {
    expect(after[key], closeTo(before[key]!, _placeTolerance), reason: key);
  }
}

Future<void> _open(WidgetTester tester, StratumChatView view) async {
  await tester.pumpWidget(_host(view));
  await tester.pumpAndSettle();
}

/// Drags the list down by [distance], the finger moving toward older messages.
Future<void> _drag(WidgetTester tester, double distance) async {
  var left = distance;
  while (left > 0) {
    final step = math.min(left, _dragStep);
    await tester.drag(_list, Offset(0, step));
    await tester.pump();
    left -= step;
  }
}

/// Drags [distance] toward older messages and lets the list settle.
Future<void> _scrollUp(WidgetTester tester, double distance) async {
  await _drag(tester, distance);
  await _settle(tester);
}

/// Drags until the list sits at its top.
Future<void> _scrollToTop(WidgetTester tester) async {
  for (var i = 0; i < 60 && _position(tester).extentAfter > 0; i++) {
    await tester.drag(_list, const Offset(0, _dragStep));
    await tester.pump();
  }
  await _pumpFor(tester);
}

/// Pumps for [span] in small steps; a spinner never lets the pump settle.
Future<void> _pumpFor(
  WidgetTester tester, [
  Duration span = const Duration(milliseconds: 1500),
]) async {
  for (var left = span; left > Duration.zero; left -= _frame) {
    await tester.pump(_frame);
  }
}

/// Lets the list's scroll, its jump button timer, and its fades end.
Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  group('StratumChatView opens at the newest message', () {
    testWidgets('the newest message shows at the bottom and the oldest is not '
        'built', (tester) async {
      await _open(tester, _view());

      expect(find.text('Message 40'), findsOneWidget);
      expect(find.text('Message 1'), findsNothing);
      final position = _position(tester);
      expect(position.extentBefore, 0);
    });

    testWidgets('with no message the empty text shows above the composer', (
      tester,
    ) async {
      await _open(tester, _view(messages: const []));

      final empty = find.text('No messages yet');
      expect(empty, findsOneWidget);
      expect(
        tester.getBottomLeft(empty).dy,
        lessThan(tester.getTopLeft(find.byType(StratumChatMessageInput)).dy),
      );
    });

    testWidgets('while the first load runs a skeleton shows in place of the '
        'messages and the chat reads as loading', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _view(messages: const [], firstLoad: StratumChatFirstLoad.loading),
        ),
      );

      expect(find.byType(StratumSkeleton), findsOneWidget);
      expect(find.text('No messages yet'), findsNothing);
      expect(_list, findsNothing);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('when the first load fails the error text and Retry show, and '
        'Retry reports', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        _host(
          _view(
            messages: const [],
            firstLoad: StratumChatFirstLoad.failed,
            onLoadRetryPressed: () => retries++,
          ),
        ),
      );

      expect(find.text("Couldn't load the messages."), findsOneWidget);
      expect(find.text('No messages yet'), findsNothing);
      await tester.tap(find.widgetWithText(StratumButton, 'Retry'));
      expect(retries, 1);
    });

    testWidgets('a failed first load with no retry callback shows no Retry', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _view(messages: const [], firstLoad: StratumChatFirstLoad.failed),
        ),
      );

      expect(find.text("Couldn't load the messages."), findsOneWidget);
      expect(find.byType(StratumButton), findsNothing);
    });

    testWidgets('once the first load ends the messages show at the newest', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _view(messages: const [], firstLoad: StratumChatFirstLoad.loading),
        ),
      );
      await tester.pumpWidget(_host(_view()));
      await tester.pumpAndSettle();

      expect(find.text('Message 40'), findsOneWidget);
      final position = _position(tester);
      expect(position.extentBefore, 0);
    });
  });

  group('StratumChatView loads older messages at the top', () {
    testWidgets('reaching the top reports once and shows the spinner row until '
        'the app passes the longer list', (tester) async {
      var loads = 0;
      await _open(
        tester,
        _view(
          messages: _thread(40, from: 21),
          hasOlder: true,
          onLoadOlder: () => loads++,
        ),
      );
      expect(find.byType(StratumLoadingMore), findsNothing);

      await _scrollToTop(tester);

      expect(loads, 1);
      expect(find.byType(StratumLoadingMore), findsOneWidget);

      await tester.pumpWidget(
        _host(
          _view(
            messages: _thread(40),
            hasOlder: true,
            onLoadOlder: () => loads++,
          ),
        ),
      );
      await _settle(tester);

      expect(find.byType(StratumLoadingMore), findsNothing);
      expect(
        tester.getBottomLeft(find.text('Message 20')).dy,
        lessThanOrEqualTo(tester.getTopLeft(_list).dy),
      );
      expect(
        tester.getTopLeft(find.text('Message 21')).dy,
        closeTo(tester.getTopLeft(_list).dy + _firstMessageInset, 1),
      );
    });

    testWidgets('the app that has no older message ends the spinner row', (
      tester,
    ) async {
      await _open(
        tester,
        _view(
          messages: _thread(40, from: 21),
          hasOlder: true,
          onLoadOlder: () {},
        ),
      );
      await _scrollToTop(tester);
      expect(find.byType(StratumLoadingMore), findsOneWidget);

      await tester.pumpWidget(
        _host(
          _view(
            messages: _thread(40, from: 21),
            hasOlder: false,
            onLoadOlder: () {},
          ),
        ),
      );
      await _settle(tester);

      expect(find.byType(StratumLoadingMore), findsNothing);
    });

    testWidgets('with hasOlder false reaching the top shows no spinner row and '
        'reports nothing', (tester) async {
      var loads = 0;
      await _open(
        tester,
        _view(messages: _thread(40), onLoadOlder: () => loads++),
      );

      await _scrollToTop(tester);

      expect(loads, 0);
      expect(find.byType(StratumLoadingMore), findsNothing);
      expect(find.text('Message 1'), findsOneWidget);
    });
  });

  group('StratumChatView follows new messages', () {
    testWidgets('a message that arrives while the list sits at the bottom '
        'scrolls into view', (tester) async {
      await _open(tester, _view());

      await tester.pumpWidget(_host(_view(messages: _thread(41))));
      await _settle(tester);

      expect(find.text('Message 41'), findsOneWidget);
      final position = _position(tester);
      expect(position.extentBefore, 0);
      expect(find.textContaining('new message'), findsNothing);
    });

    testWidgets('the reader own message scrolls into view from above the '
        'bottom, and counts as no unread', (tester) async {
      await _open(tester, _view());
      await _scrollUp(tester, 600);

      await tester.pumpWidget(
        _host(
          _view(
            messages: [
              ..._thread(40),
              _message(41, author: _me),
            ],
          ),
        ),
      );
      await _settle(tester);

      expect(find.text('Message 41'), findsOneWidget);
      final position = _position(tester);
      expect(position.extentBefore, 0);
      expect(find.textContaining('new message'), findsNothing);
    });

    testWidgets('while scrolled up the list holds and the pill counts the new '
        'messages in text', (tester) async {
      await _open(tester, _view());
      await _scrollUp(tester, 600);
      final before = _tops(tester);

      await tester.pumpWidget(_host(_view(messages: _thread(43))));
      await _settle(tester);

      _expectHeld(before, _tops(tester));
      expect(_pill('3 new messages'), findsOneWidget);
    });

    testWidgets('a tap on the pill jumps to the first unread message and '
        'reports', (tester) async {
      var reports = 0;
      await _open(tester, _view(onJumpToUnreadPressed: () => reports++));
      await _scrollUp(tester, 600);
      await tester.pumpWidget(
        _host(
          _view(messages: _thread(43), onJumpToUnreadPressed: () => reports++),
        ),
      );
      await _settle(tester);

      await tester.tap(_pill('3 new messages'));
      await _settle(tester);

      expect(reports, 1);
      expect(find.text('Message 41'), findsOneWidget);
      expect(find.textContaining('new message'), findsNothing);
      final top = tester.getTopLeft(find.text('Message 41')).dy;
      final first = tester.getTopLeft(find.text('Message 42')).dy;
      expect(top, lessThan(first));
    });

    testWidgets('messages that arrive while the list is still scrolling to '
        'the reader own message count as no unread', (tester) async {
      await _open(tester, _view());
      await _scrollUp(tester, 600);
      Widget host(List<StratumChatMessageData> messages) =>
          _host(_view(messages: messages));

      await tester.pumpWidget(
        host([..._thread(40), _message(41, author: _me)]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(
        host([..._thread(40), _message(41, author: _me), _message(42)]),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(
        host([
          ..._thread(40),
          _message(41, author: _me),
          _message(42),
          _message(43),
        ]),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.textContaining('new message'),
        findsNothing,
        reason: 'the list is still on its way to the newest message',
      );
      await _settle(tester);

      expect(_position(tester).extentBefore, 0);
      expect(find.textContaining('new message'), findsNothing);
    });

    testWidgets('a second tap on the pill while it fades out does nothing', (
      tester,
    ) async {
      var reports = 0;
      await _open(tester, _view(onJumpToUnreadPressed: () => reports++));
      await _scrollUp(tester, 600);
      await tester.pumpWidget(
        _host(
          _view(messages: _thread(43), onJumpToUnreadPressed: () => reports++),
        ),
      );
      await _settle(tester);

      await tester.tap(_pill('3 new messages'));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(_pill('3 new messages'), warnIfMissed: false);
      await _settle(tester);

      expect(tester.takeException(), isNull);
      expect(reports, 1);
    });

    testWidgets('a tap on the pill puts the first of many unread messages at '
        'the top of the list', (tester) async {
      await _open(tester, _view());
      await _scrollUp(tester, 600);
      await tester.pumpWidget(_host(_view(messages: _thread(60))));
      await _settle(tester);

      await tester.tap(_pill('20 new messages'));
      await _settle(tester);

      final top = tester.getTopLeft(_list).dy;
      final unread = tester.getTopLeft(find.text('Message 41')).dy;
      expect(unread, greaterThanOrEqualTo(top));
      expect(unread, lessThan(top + _firstMessageInset * 2));
    });

    testWidgets('a list moved above the bottom without a drag holds when a '
        'message arrives and counts it', (tester) async {
      await _open(tester, _view());
      _position(tester).jumpTo(200);
      await _settle(tester);
      final before = _tops(tester);

      await tester.pumpWidget(_host(_view(messages: _thread(41))));
      await _settle(tester);

      _expectHeld(before, _tops(tester));
      expect(_pill('1 new message'), findsOneWidget);
    });

    testWidgets('the pill comes back for messages that arrive after a jump', (
      tester,
    ) async {
      await _open(tester, _view());
      await _scrollUp(tester, 600);
      await tester.pumpWidget(_host(_view(messages: _thread(42))));
      await _settle(tester);
      await tester.tap(_pill('2 new messages'));
      await _settle(tester);
      expect(_pill('2 new messages'), findsNothing);
      await _scrollUp(tester, 600);

      await tester.pumpWidget(_host(_view(messages: _thread(43))));
      await _settle(tester);

      expect(_pill('1 new message'), findsOneWidget);
    });
  });

  group('StratumChatView jumps to the latest message', () {
    testWidgets('the jump button is absent at the bottom and within one '
        'viewport', (tester) async {
      await _open(tester, _view());
      expect(_jump, findsNothing);

      await _scrollUp(tester, 150);

      expect(_jump, findsNothing);
    });

    testWidgets('past one viewport the jump button shows and a tap returns the '
        'list to the newest message', (tester) async {
      await _open(tester, _view());
      final viewport = tester.getSize(_list).height;
      await _scrollUp(tester, viewport + 300);

      expect(_jump, findsOneWidget);

      await tester.tap(_jump);
      await _settle(tester);

      final position = _position(tester);
      expect(position.extentBefore, 0);
      expect(find.text('Message 40'), findsOneWidget);
      expect(_jump, findsNothing);
    });
  });

  group('StratumChatView built-in labels', () {
    testWidgets('emptyLabel replaces the empty '
        'text', (tester) async {
      await _open(
        tester,
        _view(messages: const [], emptyLabel: 'Say hello first'),
      );

      expect(find.text('Say hello first'), findsOneWidget);
      expect(find.text('No messages yet'), findsNothing);
    });

    testWidgets('loadErrorText and retryLabel '
        'replace the failed first load entries', (tester) async {
      await tester.pumpWidget(
        _host(
          _view(
            messages: const [],
            firstLoad: StratumChatFirstLoad.failed,
            loadErrorText: 'Offline',
            retryLabel: 'Again',
            onLoadRetryPressed: () {},
          ),
        ),
      );

      expect(find.text('Offline'), findsOneWidget);
      expect(find.text("Couldn't load the messages."), findsNothing);
      expect(find.widgetWithText(StratumButton, 'Again'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('jumpToLatestLabel names the '
        'jump button', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, _view(jumpToLatestLabel: 'To the end'));
      await _scrollUp(tester, tester.getSize(_list).height + 300);

      expect(find.bySemanticsLabel('To the end'), findsOneWidget);
      expect(find.bySemanticsLabel('Jump to latest'), findsNothing);
      handle.dispose();
    });

    testWidgets('newMessagesLabel words the '
        'pill', (tester) async {
      await _open(tester, _view(newMessagesLabel: (count) => '$count unread'));
      await _scrollUp(tester, 600);
      await tester.pumpWidget(
        _host(
          _view(
            messages: _thread(42),
            newMessagesLabel: (count) => '$count unread',
          ),
        ),
      );
      await _settle(tester);

      expect(_pill('2 unread'), findsOneWidget);
      expect(find.textContaining('new messages'), findsNothing);
    });
  });

  group('StratumChatView accessibility gate', () {
    Future<void> openScrolledUpWithPill(WidgetTester tester) async {
      await _open(tester, _view());
      await _scrollUp(tester, tester.getSize(_list).height + 300);
      await tester.pumpWidget(_host(_view(messages: _thread(42))));
      await _settle(tester);
    }

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await openScrolledUpWithPill(tester);

      expect(_jump, findsOneWidget);
      expect(_pill('2 new messages'), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the jump button and the '
        'pill before the composer field, and the jump ring differs from idle', (
      tester,
    ) async {
      await openScrolledUpWithPill(tester);
      final surface = find.ancestor(
        of: _jump,
        matching: find.byType(StratumIconButton),
      );
      final idle = _ring(tester, surface);

      final reached = <String>[];
      var jumpRing = idle;
      for (var i = 0; i < 80 && !_inComposer(tester); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus?.context;
        if (focus?.findAncestorWidgetOfExactType<StratumIconButton>()?.icon ==
            PhosphorIconsRegular.arrowDown) {
          reached.add('jump');
          await tester.pumpAndSettle();
          jumpRing = _ring(tester, surface);
        }
        if (focus?.findAncestorWidgetOfExactType<StratumButton>()?.label ==
            '2 new messages') {
          reached.add('pill');
        }
      }

      expect(reached, containsAll(['jump', 'pill']));
      expect(_inComposer(tester), isTrue);
      expect(jumpRing, isNot(isSameColorAs(idle)));
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion the jump button '
          '${reduced ? 'is at' : 'is still scaling to'} its settled width two '
          'frames after it shows', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(
          _host(
            _view(),
            media: MediaQueryData(disableAnimations: app),
            theme: defaultThemeSet.light,
          ),
        );
        await tester.pumpAndSettle();
        await _drag(tester, tester.getSize(_list).height + 300);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 16));
        final next = _paintedWidth(tester, _jump);

        await _settle(tester);
        final settled = _paintedWidth(tester, _jump);

        expect(next, reduced ? settled : lessThan(settled));
      });
    }

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion a tap on the '
          'jump button and the reader own send reach the newest message one '
          'frame after', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host(List<StratumChatMessageData> messages) => _host(
          _view(messages: messages),
          media: MediaQueryData(disableAnimations: app),
          theme: defaultThemeSet.light,
        );
        await tester.pumpWidget(host(_thread(40)));
        await tester.pumpAndSettle();
        final viewport = tester.getSize(_list).height;
        await _scrollUp(tester, viewport + 300);

        await tester.tap(_jump);
        await tester.pump();
        expect(_position(tester).extentBefore, 0);

        await _scrollUp(tester, viewport + 300);
        await tester.pumpWidget(
          host([..._thread(40), _message(41, author: _me)]),
        );
        await tester.pump();
        await tester.pump();
        expect(_position(tester).extentBefore, 0);
      });
    }

    testWidgets('reduced motion: an own message taller than its neighbours '
        'still ends the jump at the newest message', (tester) async {
      Widget host(List<StratumChatMessageData> messages) => _host(
        _view(messages: messages),
        media: const MediaQueryData(disableAnimations: true),
        theme: defaultThemeSet.light,
      );
      await tester.pumpWidget(host(_thread(40)));
      await tester.pumpAndSettle();
      await _scrollUp(tester, tester.getSize(_list).height + 300);

      await tester.pumpWidget(
        host([
          ..._thread(40),
          StratumChatMessageData(
            id: 'm41',
            author: _me,
            time: _now,
            text: 'A reply that wraps\nover two lines',
          ),
        ]),
      );
      await tester.pumpAndSettle();

      expect(_position(tester).extentBefore, 0);
    });

    testWidgets('text scale: at twice the text size the chat shows no overflow '
        'with the pill and the jump button', (tester) async {
      await tester.pumpWidget(
        _host(
          _view(),
          media: const MediaQueryData(textScaler: TextScaler.linear(2)),
        ),
      );
      await tester.pumpAndSettle();
      await _scrollUp(tester, tester.getSize(_list).height + 300);
      await tester.pumpWidget(
        _host(
          _view(messages: _thread(42)),
          media: const MediaQueryData(textScaler: TextScaler.linear(2)),
        ),
      );
      await _settle(tester);

      expect(_jump, findsOneWidget);
      expect(_pill('2 new messages'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      testWidgets('target size: on $platform the jump button and the pill meet '
          'the platform target size', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final handle = tester.ensureSemantics();
        await openScrolledUpWithPill(tester);

        await expectLater(
          tester,
          meetsGuideline(
            platform == TargetPlatform.iOS
                ? iOSTapTargetGuideline
                : androidTapTargetGuideline,
          ),
        );
        handle.dispose();
      });
    }

    testWidgets('screen reader: the jump button and the pill are buttons named '
        'by their text', (tester) async {
      final handle = tester.ensureSemantics();
      await openScrolledUpWithPill(tester);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Jump to latest')),
        matchesSemantics(
          label: 'Jump to latest',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasEnabledState: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('2 new messages')),
        matchesSemantics(
          label: '2 new messages',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasEnabledState: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme, apart from the message time Figma draws in the light '
        'theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final name in [
        'light',
        'dark',
        'highContrastLight',
        'highContrastDark',
      ]) {
        await tester.pumpWidget(_namedThemeHost(_view(), name));
        await tester.pumpAndSettle();
        await _scrollUp(tester, tester.getSize(_list).height + 300);
        await tester.pumpWidget(
          _namedThemeHost(_view(messages: _thread(42)), name),
        );
        await _settle(tester);
        final result = await textContrastGuideline.evaluate(tester);
        final failed = [
          for (final match in _nodeLabel.allMatches(result.reason ?? ''))
            match.group(1)!,
        ];
        expect(
          failed.where((label) => !label.endsWith(' ago')),
          isEmpty,
          reason: '$name: ${result.reason}',
        );
        if (name != 'light') {
          expect(result.passed, isTrue, reason: '$name: ${result.reason}');
        }
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: the painted empty and error text '
        'read at least 4.5 to 1 on the page in every bundled theme', (
      tester,
    ) async {
      for (final name in [
        'light',
        'dark',
        'highContrastLight',
        'highContrastDark',
      ]) {
        final theme = defaultThemeSet.pick(
          dark: name.endsWith('Dark') || name == 'dark',
          highContrast: name.startsWith('highContrast'),
        );
        final page = theme.color.background.defaults.normal;
        final failedLoad = _view(
          messages: const [],
          firstLoad: StratumChatFirstLoad.failed,
          onLoadRetryPressed: () {},
        );
        for (final (view, words) in [
          (_view(messages: const []), 'No messages yet'),
          (failedLoad, "Couldn't load the messages."),
        ]) {
          await tester.pumpWidget(_namedThemeHost(view, name));
          await tester.pumpAndSettle();
          final ink = Color.alphaBlend(
            tester.widget<Text>(find.text(words)).style!.color!,
            page,
          );
          expect(
            _contrast(ink, page),
            greaterThanOrEqualTo(_minTextContrast),
            reason: '$name: $words',
          );
        }
      }
    });

    testWidgets('color-only meaning: under high contrast the pill shows its '
        'count as text and the failed first load shows text and Retry', (
      tester,
    ) async {
      await tester.pumpWidget(
        _namedThemeHost(
          _view(
            messages: const [],
            firstLoad: StratumChatFirstLoad.failed,
            onLoadRetryPressed: () {},
          ),
          'highContrastLight',
        ),
      );
      expect(find.text("Couldn't load the messages."), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.pumpWidget(_namedThemeHost(_view(), 'highContrastLight'));
      await tester.pumpAndSettle();
      await _scrollUp(tester, 600);
      await tester.pumpWidget(
        _namedThemeHost(_view(messages: _thread(42)), 'highContrastLight'),
      );
      await _settle(tester);
      expect(find.text('2 new messages'), findsOneWidget);
    });

    testWidgets('pointer and drag: the jump button and the pill complete by a '
        'tap', (tester) async {
      await openScrolledUpWithPill(tester);

      await tester.tap(_pill('2 new messages'));
      await _settle(tester);
      expect(_pill('2 new messages'), findsNothing);

      await _scrollUp(tester, tester.getSize(_list).height + 300);
      await tester.tap(_jump);
      await _settle(tester);
      final position = _position(tester);
      expect(position.extentBefore, 0);
    });

    testWidgets('theme look: the empty text color follows the theme', (
      tester,
    ) async {
      Future<Color?> inkIn(StratumThemeData theme) async {
        await tester.pumpWidget(_host(_view(messages: const []), theme: theme));
        return tester
            .renderObject<RenderParagraph>(find.text('No messages yet'))
            .text
            .style
            ?.color;
      }

      final light = await inkIn(defaultThemeSet.light);
      final dark = await inkIn(
        defaultThemeSet.pick(dark: true, highContrast: false),
      );

      expect(light, isNotNull);
      expect(dark, isNotNull);
      expect(light, isNot(isSameColorAs(dark!)));
    });

    testWidgets('custom style: the text color shows on the empty and error '
        'text and leaves the pill as the theme draws it', (tester) async {
      const ink = Color(0xFFAA0000);
      Color? inkOf(String text) => tester
          .renderObject<RenderParagraph>(find.text(text))
          .text
          .style
          ?.color;

      await tester.pumpWidget(
        _host(
          _view(
            messages: const [],
            customStyle: const StratumChatViewCustomStyle(textColor: ink),
          ),
        ),
      );
      expect(inkOf('No messages yet'), isSameColorAs(ink));

      await tester.pumpWidget(
        _host(
          _view(
            messages: const [],
            firstLoad: StratumChatFirstLoad.failed,
            customStyle: const StratumChatViewCustomStyle(textColor: ink),
          ),
        ),
      );
      expect(inkOf("Couldn't load the messages."), isSameColorAs(ink));

      await _open(
        tester,
        _view(customStyle: const StratumChatViewCustomStyle(textColor: ink)),
      );
      await _scrollUp(tester, 600);
      await tester.pumpWidget(
        _host(
          _view(
            messages: _thread(42),
            customStyle: const StratumChatViewCustomStyle(textColor: ink),
          ),
        ),
      );
      await _settle(tester);
      expect(inkOf('2 new messages'), isNot(isSameColorAs(ink)));
    });

    testWidgets('custom style: the pill and jump button looks show and leave '
        'the empty text as the theme draws it', (tester) async {
      const ink = Color(0xFF00AA00);
      const style = StratumChatViewCustomStyle(
        pillStyle: StratumButtonCustomStyle(foreground: ink),
        jumpButtonStyle: StratumIconButtonCustomStyle(foreground: ink),
      );
      await _open(tester, _view(customStyle: style));
      await _scrollUp(tester, tester.getSize(_list).height + 300);
      await tester.pumpWidget(
        _host(_view(messages: _thread(42), customStyle: style)),
      );
      await _settle(tester);

      expect(
        tester
            .renderObject<RenderParagraph>(find.text('2 new messages'))
            .text
            .style
            ?.color,
        isSameColorAs(ink),
      );
      expect(
        tester
            .widget<StratumIconButton>(
              find.ancestor(
                of: _jump,
                matching: find.byType(StratumIconButton),
              ),
            )
            .customStyle,
        style.jumpButtonStyle,
      );

      await tester.pumpWidget(
        _host(_view(messages: const [], customStyle: style)),
      );
      await _settle(tester);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('No messages yet'))
            .text
            .style
            ?.color,
        isNot(isSameColorAs(ink)),
      );
    });

    testWidgets('mouse cursor: the jump button and the pill show the clickable '
        'cursor', (tester) async {
      await tester.pumpWidget(_host(withCursorSentinel(_view())));
      await tester.pumpAndSettle();
      await _scrollUp(tester, tester.getSize(_list).height + 300);
      await tester.pumpWidget(
        _host(withCursorSentinel(_view(messages: _thread(42)))),
      );
      await _settle(tester);

      final clickable = WidgetStateMouseCursor.adaptiveClickable.resolve({});
      expect(await cursorAt(tester, tester.getCenter(_jump)), clickable);
      expect(
        await cursorAt(tester, tester.getCenter(_pill('2 new messages'))),
        clickable,
      );
    });
  });
}
