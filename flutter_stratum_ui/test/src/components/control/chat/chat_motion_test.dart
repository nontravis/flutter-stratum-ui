import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/physics.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart' as engine;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_reaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/style/conversation_motion.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_fill.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_reactions.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_send_flight.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_status.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_stream_reveal.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_tools.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_typing_indicator.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/view/chat_view.dart';
import 'package:flutter_stratum_ui/src/extensions/reduce_motion_scope.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/curve_convert.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chat_conversation_host.dart';

const Duration _fast = Duration(milliseconds: 110);
const Duration _normal = Duration(milliseconds: 220);
const Duration _slow = Duration(milliseconds: 330);
const Duration _verySlow = Duration(milliseconds: 440);

const StratumCurve _chat = StratumCubicCurve(0.1, 0.2, 0.3, 0.4);
const StratumCurve _emphasizedOut = StratumCubicCurve(0.7, 0, 0.9, 0.5);
const StratumCurve _overshoot = StratumCubicCurve(0.5, 1.5, 0.6, 1);
const StratumCurve _change = StratumNamedCurve('easeIn');

const StratumSpringConfig _snap = StratumSpringConfig(
  stiffness: 900,
  dampingRatio: 0.9,
  mass: 2,
);
const StratumSpringConfig _fill = StratumSpringConfig(
  stiffness: 300,
  dampingRatio: 0.4,
  mass: 3,
);

final StratumAnimation _animation = () {
  final config = defaultThemeConfig.animation;
  return StratumAnimation.fromConfig(
    config.copyWith(
      durations: {
        ...config.durations,
        'fast': _fast,
        'normal': _normal,
        'slow': _slow,
        'verySlow': _verySlow,
      },
      curves: {
        ...config.curves,
        'chat': _chat,
        'emphasizedOut': _emphasizedOut,
        'overshoot': _overshoot,
        'change': _change,
      },
      springs: {...config.springs, 'swipeSnap': _snap, 'swipeFill': _fill},
    ),
  );
}();

final StratumThemeData _theme = fakeTheme.copyWith(animation: _animation);

/// The curve of the themed motion the test names, to compare with a curve a
/// widget holds by its values.
void _expectCurve(Curve? actual, StratumCurve expected, {String? reason}) {
  expect(actual, isNotNull, reason: reason);
  for (final t in const [0.1, 0.3, 0.5, 0.7, 0.9]) {
    expect(
      actual!.transform(t),
      closeTo(expected.curve.transform(t), 1e-9),
      reason: reason,
    );
  }
}

/// Whether the app, not the platform, asks for reduced motion.
bool _appReduces = false;

double _scaleOf(WidgetTester tester, String text) => tester
    .widget<Transform>(
      find
          .ancestor(of: find.text(text), matching: find.byType(Transform))
          .first,
    )
    .transform
    .storage[0];

void _reduceMotion(WidgetTester tester, {bool byApp = false}) {
  if (byApp) {
    _appReduces = true;
    addTearDown(() => _appReduces = false);
    return;
  }
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(reduceMotion: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) {
  final host = conversationHost(child, theme: _theme, direction: direction);
  return _appReduces
      ? ReduceMotionScope(reduceMotion: true, child: host)
      : host;
}

AnimatedSwitcher _switcherIn(WidgetTester tester, Type owner) =>
    tester.widget<AnimatedSwitcher>(
      find.descendant(
        of: find.byType(owner),
        matching: find.byType(AnimatedSwitcher),
      ),
    );

Finder _animatedSizeIn(Type owner) => find.descendant(
  of: find.byType(owner),
  matching: find.byType(AnimatedSize),
);

Widget _tools({bool streaming = false}) =>
    StratumChatTools(canSend: true, streaming: streaming);

Widget _input({Widget? above}) => SizedBox(
  width: hostWidth,
  child: StratumChatMessageInput(
    controller: TextEditingController(),
    focusNode: FocusNode(),
    thread: 'Support',
    above: above,
    onSend: (_) {},
  ),
);

Widget _message({String text = 'Hello', Widget? textBuilder}) =>
    StratumChatMessage(
      sender: 'Anna',
      text: text,
      textBuilder: textBuilder,
      onReplyPressed: () {},
    );

void main() {
  group('a chat change moves on the chat curves', () {
    testWidgets('a status tick takes change at the fast level', (tester) async {
      await tester.pumpWidget(
        _host(const StratumChatStatus(status: StratumChatSendStatus.sent)),
      );

      final switcher = _switcherIn(tester, StratumChatStatus);
      expect(switcher.duration, _fast);
      _expectCurve(switcher.switchInCurve, _change);
    });

    testWidgets('send turning into stop takes emphasizedOut at the normal '
        'level', (tester) async {
      await tester.pumpWidget(_host(_tools()));

      final switcher = _switcherIn(tester, StratumChatTools);
      expect(switcher.duration, _normal);
      _expectCurve(switcher.switchInCurve, _emphasizedOut);
    });

    testWidgets('the composer grows and a panel above it opens on chat at '
        'the normal level', (tester) async {
      await tester.pumpWidget(_host(_input(above: const SizedBox(height: 20))));

      final sizes = tester
          .widgetList<AnimatedSize>(_animatedSizeIn(StratumChatMessageInput))
          .toList();
      expect(sizes, hasLength(2));
      for (final size in sizes) {
        expect(size.duration, _normal);
        _expectCurve(size.curve, _chat);
      }
    });

    testWidgets('a bubble whose content changes moves on chat at the normal '
        'level', (tester) async {
      await tester.pumpWidget(_host(_message()));
      await tester.pumpWidget(_host(_message(text: 'Hello\nthere')));

      final size = tester.widget<AnimatedSize>(
        _animatedSizeIn(StratumChatMessage),
      );
      expect(size.duration, _normal);
      _expectCurve(size.curve, _chat);
    });

    testWidgets('a bubble that draws its text through a builder leaves its '
        'growth to the reveal', (tester) async {
      await tester.pumpWidget(_host(_message(textBuilder: const Text('Hi'))));

      expect(_animatedSizeIn(StratumChatMessage), findsNothing);
    });

    testWidgets('the list inserts and shifts at the slow level', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(conversationView([for (var i = 1; i <= 3; i++) message(i)])),
      );
      await tester.pumpAndSettle();

      final list = tester.widget<engine.ChatAnimatedList>(
        find.byType(engine.ChatAnimatedList),
      );
      expect(list.insertAnimationDuration, _slow);
      expect(list.scrollToEndAnimationDuration, _slow);
    });

    testWidgets('the jump button appears on overshoot at the normal level', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(conversationView([for (var i = 1; i <= 40; i++) message(i)])),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, 1500),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      final jump = find.byIcon(PhosphorIconsRegular.arrowDown);
      expect(jump, findsOneWidget);
      final switcher = tester.widget<AnimatedSwitcher>(
        find.ancestor(of: jump, matching: find.byType(AnimatedSwitcher)).first,
      );
      expect(switcher.duration, _normal);
      _expectCurve(switcher.switchInCurve, _overshoot);
    });
  });

  group('a sent message flies from the composer', () {
    const from = Rect.fromLTWH(10, 600, 300, 60);
    const to = Rect.fromLTWH(0, 0, hostWidth, 560);

    Widget flight(VoidCallback onDone, {TextDirection? direction}) => _host(
      SizedBox(
        width: hostWidth,
        height: hostHeight,
        child: ChatSendFlight(
          text: 'On my way',
          from: from,
          to: to,
          vertical: ConversationMotion(
            duration: _slow,
            reverseDuration: _slow,
            curve: _chat.curve,
            reverseCurve: _chat.curve,
          ),
          horizontal: ConversationMotion(
            duration: _slow,
            reverseDuration: _slow,
            curve: _emphasizedOut.curve,
            reverseCurve: _emphasizedOut.curve,
          ),
          direction: direction ?? TextDirection.ltr,
          fill: const Color(0xFF0000FF),
          textStyle: const TextStyle(fontSize: 14),
          padding: const EdgeInsets.all(8),
          radius: 8,
          onDone: onDone,
        ),
      ),
      direction: direction ?? TextDirection.ltr,
    );

    testWidgets('its vertical move takes chat and its horizontal move takes '
        'emphasizedOut over the slow level', (tester) async {
      var done = false;
      await tester.pumpWidget(flight(() => done = true));
      await tester.pump();
      final origin = tester.getTopLeft(find.byType(CustomSingleChildLayout));
      final ghost = find
          .descendant(
            of: find.byType(ChatSendFlight),
            matching: find.byType(DecoratedBox),
          )
          .first;

      var passed = 0.0;
      for (final share in const [0.25, 0.5, 0.75]) {
        await tester.pump(_slow * (share - passed));
        passed = share;
        final size = tester.getSize(ghost);
        final at = tester.getTopLeft(ghost) - origin;
        expect(
          at.dx,
          closeTo(
            lerpDouble(
              from.left,
              to.right - size.width,
              _emphasizedOut.curve.transform(share),
            )!,
            0.5,
          ),
          reason: 'x at $share',
        );
        expect(
          at.dy,
          closeTo(
            lerpDouble(
              from.top,
              to.bottom - size.height,
              _chat.curve.transform(share),
            )!,
            0.5,
          ),
          reason: 'y at $share',
        );
      }
      expect(done, isFalse);
      await tester.pump(_slow);
      expect(done, isTrue);
    });

    Future<void> send(WidgetTester tester) async {
      await tester.pumpWidget(
        _host(conversationView([message(1)], onSend: (_) {})),
      );
      await tester.pumpAndSettle();
      await typeInComposer(tester, 'On my way');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));
      await tester.pump();
    }

    testWidgets('under high contrast the flying bubble has the fill the sent '
        'bubble lands with', (tester) async {
      await tester.pumpWidget(
        namedThemeHost(
          conversationView([message(1)], onSend: (_) {}),
          'highContrastLight',
        ),
      );
      await tester.pumpAndSettle();
      await typeInComposer(tester, 'On my way');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));
      await tester.pump();

      final flight = tester.widget<ChatSendFlight>(find.byType(ChatSendFlight));
      final context = tester.element(find.byType(ChatSendFlight));
      final theme = StratumTheme.of(context);
      expect(flight.fill, outgoingChatFill(context, theme));
      expect(
        flight.fill,
        isNot(theme.color.background.color.blue),
        reason: 'high contrast takes the stronger blue',
      );
    });

    testWidgets('the view starts a flight on send and removes it when it '
        'lands', (tester) async {
      await send(tester);
      expect(find.byType(ChatSendFlight), findsOneWidget);

      await tester.pump(_slow + const Duration(milliseconds: 50));
      await tester.pump();

      expect(find.byType(ChatSendFlight), findsNothing);
    });

    testWidgets('the flying text draws no decoration where the overlay gives '
        'no text style', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: child!,
          ),
          home: Scaffold(body: conversationView([message(1)], onSend: (_) {})),
        ),
      );
      await tester.pumpAndSettle();
      await typeInComposer(tester, 'On my way');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));
      await tester.pump();

      final text = find.descendant(
        of: find.byType(ChatSendFlight),
        matching: find.byType(RichText),
      );
      expect(
        tester.widget<RichText>(text).text.style?.decoration ??
            TextDecoration.none,
        TextDecoration.none,
      );
      await tester.pumpAndSettle();
    });
  });

  group('a swipe settles on the theme springs', () {
    /// The offset of the bubble from where it rests, toward the start edge.
    double shift(WidgetTester tester, Finder bubble, double rest) =>
        rest - tester.getTopLeft(bubble).dx;

    Future<void> release(
      WidgetTester tester,
      double drag, {
      required StratumSpringConfig expected,
      required bool reached,
    }) async {
      var replies = 0;
      await tester.pumpWidget(
        _host(
          StratumChatMessage(
            sender: 'Anna',
            text: 'Hello',
            onReplyPressed: () => replies++,
          ),
        ),
      );
      final bubble = find.text('Hello');
      final rest = tester.getTopLeft(bubble).dx;
      final gesture = await tester.startGesture(tester.getCenter(bubble));
      await gesture.moveBy(Offset(-drag, 0));
      await tester.pump();
      final held = shift(tester, bubble, rest);
      expect(held, closeTo(drag, 1));
      await gesture.up();
      await tester.pump();

      final simulation = SpringSimulation(
        SpringDescription.withDampingRatio(
          mass: expected.mass,
          stiffness: expected.stiffness,
          ratio: expected.dampingRatio,
        ),
        held,
        0,
        0,
      );
      var elapsed = 0;
      for (final millis in const [20, 40, 80]) {
        await tester.pump(Duration(milliseconds: millis - elapsed));
        elapsed = millis;
        expect(
          shift(tester, bubble, rest),
          closeTo(simulation.x(millis / 1000), 1.5),
          reason: 'after $millis ms',
        );
      }
      expect(replies, reached ? 1 : 0);
    }

    testWidgets('a swipe that reaches the threshold settles on swipeFill', (
      tester,
    ) async {
      await release(tester, 80, expected: _fill, reached: true);
    });

    testWidgets('a swipe that falls short settles on swipeSnap', (
      tester,
    ) async {
      await release(tester, 40, expected: _snap, reached: false);
    });
  });

  group('the reveal runs linear and the typing dots move in a soft wave', () {
    testWidgets('the reveal advances by the same width in equal steps', (
      tester,
    ) async {
      final widths = <double>[];
      await tester.pumpWidget(
        _host(
          ChatStreamReveal(
            text: 'Hi',
            streaming: true,
            style: const TextStyle(fontSize: 10),
            builder: (context, revealed) => Text(revealed),
            onProgress: widths.add,
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final steps = [
        for (var i = 2; i < widths.length; i++) widths[i] - widths[i - 1],
      ];
      expect(steps, isNotEmpty);
      for (final step in steps) {
        expect(step, closeTo(steps.first, 1e-6));
      }
    });

    testWidgets('the dots loop every 1.2 s on a sine, not on linear steps', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumChatTypingIndicator(users: [anna])),
      );
      await tester.pump();

      await tester.pump(_dotLoop * 0.125);
      expect(dot(tester, 0), closeTo(_dotOpacity(0.125), 1e-3));
      await tester.pump(_dotLoop * 0.125);
      expect(dot(tester, 0), closeTo(_dotOpacity(0.25), 1e-3));
      await tester.pump(_dotLoop * 0.25);
      expect(dot(tester, 0), closeTo(1, 1e-3));
      await tester.pump(_dotLoop * 0.5);
      expect(dot(tester, 0), closeTo(_dotOpacityFloor, 1e-3));
    });

    testWidgets('each dot rises 2 px, brightens 0.4 to 1, and grows 0.85 to 1 '
        'with no overshoot', (tester) async {
      await tester.pumpWidget(
        _host(const StratumChatTypingIndicator(users: [anna])),
      );
      await tester.pump();
      final rest = dotRect(tester, 0);
      expect(dot(tester, 0), closeTo(_dotOpacityFloor, 1e-6));
      expect(rest.width, closeTo(_dotSide * _dotScaleFloor, 1e-6));

      var highest = rest.center.dy;
      for (var step = 0; step < 24; step++) {
        await tester.pump(_dotLoop ~/ 24);
        final opacity = dot(tester, 0);
        final rect = dotRect(tester, 0);
        expect(opacity, inInclusiveRange(_dotOpacityFloor, 1));
        expect(rect.width, inInclusiveRange(rest.width, _dotSide));
        expect(rect.center.dy, lessThanOrEqualTo(rest.center.dy));
        highest = math.min(highest, rect.center.dy);
      }
      expect(rest.center.dy - highest, closeTo(_dotLift, 1e-6));
      await tester.pump(_dotLoop ~/ 2);
      expect(dotRect(tester, 0).width, closeTo(_dotSide, 1e-6));
      expect(dot(tester, 0), closeTo(1, 1e-6));
    });

    testWidgets('each dot trails the one before by a quarter of the loop so '
        'the three read as one wave', (tester) async {
      await tester.pumpWidget(
        _host(const StratumChatTypingIndicator(users: [anna])),
      );
      await tester.pump();
      for (var step = 0; step < 8; step++) {
        final first = [for (var i = 0; i < 3; i++) dot(tester, i)];
        await tester.pump(_dotLoop ~/ 4);
        expect(dot(tester, 1), closeTo(first[0], 1e-6));
        expect(dot(tester, 2), closeTo(first[1], 1e-6));
      }
    });

    testWidgets('the dots stay inside the line box at text scale 2', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: StratumChatTypingIndicator(users: [anna]),
          ),
        ),
      );
      await tester.pump();
      final line = tester.getRect(find.text('Anna is typing'));
      for (var step = 0; step < 24; step++) {
        await tester.pump(_dotLoop ~/ 24);
        for (var i = 0; i < 3; i++) {
          final rect = dotRect(tester, i);
          expect(rect.top, greaterThanOrEqualTo(line.top));
          expect(rect.bottom, lessThanOrEqualTo(line.bottom));
        }
      }
    });
  });

  group('a reaction moves on the theme curves', () {
    const heart = StratumChatReaction(emoji: '❤️', count: 1);
    const thumb = StratumChatReaction(emoji: '👍', count: 2);

    Widget chips(List<StratumChatReaction> reactions) =>
        _host(StratumChatReactionChips(reactions: reactions));

    testWidgets('a chip that joins pops in on overshoot at the normal level '
        'while the first chips just show', (tester) async {
      await tester.pumpWidget(chips(const [heart]));
      expect(_scaleOf(tester, '❤️ 1'), 1);

      await tester.pumpWidget(chips(const [heart, thumb]));
      await tester.pump();
      await tester.pump(_normal * 0.5);

      expect(
        _scaleOf(tester, '👍 2'),
        closeTo(0.8 + 0.2 * _overshoot.curve.transform(0.5), 1e-3),
      );
      expect(_scaleOf(tester, '❤️ 1'), 1);
      await tester.pump(_normal);
      expect(_scaleOf(tester, '👍 2'), closeTo(1, 1e-9));
    });

    testWidgets('a count that changes swaps on change at the fast level', (
      tester,
    ) async {
      await tester.pumpWidget(chips(const [heart]));
      await tester.pumpWidget(
        chips(const [StratumChatReaction(emoji: '❤️', count: 2)]),
      );

      final switcher = _switcherIn(tester, StratumChatReactionChips);
      expect(switcher.duration, _fast);
      _expectCurve(switcher.switchInCurve, _change);
    });
  });

  group('every list and scroll move runs on its theme curve', () {
    Future<StratumChatView> open(WidgetTester tester, int count) async {
      final view = conversationView([
        for (var i = 1; i <= count; i++) message(i),
      ]);
      await tester.pumpWidget(_host(view));
      await tester.pumpAndSettle();
      return view;
    }

    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;

    /// How far of its way the list is after [share] of [duration], by the
    /// share of the distance it covers.
    Future<double> covered(
      WidgetTester tester,
      Future<void> Function() trigger,
      double share,
      Duration duration,
    ) async {
      final start = position(tester).pixels;
      await trigger();
      await tester.pump();
      await tester.pump(duration * share);
      final mid = position(tester).pixels;
      await tester.pumpAndSettle();
      final end = position(tester).pixels;
      return (mid - start) / (end - start);
    }

    testWidgets('the jump button scrolls on chat at the slow level', (
      tester,
    ) async {
      await open(tester, 40);
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, 1500),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      final share = await covered(
        tester,
        () => tester.tap(find.byIcon(PhosphorIconsRegular.arrowDown)),
        0.5,
        _slow,
      );

      expect(share, closeTo(_chat.curve.transform(0.5), 0.06));
    });

    testWidgets('the unread pill appears on overshoot at the normal level', (
      tester,
    ) async {
      await open(tester, 40);
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, 600),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _host(conversationView([for (var i = 1; i <= 43; i++) message(i)])),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      final pill = find.byKey(const ValueKey('pill'));
      final switcher = tester.widget<AnimatedSwitcher>(
        find.ancestor(of: pill, matching: find.byType(AnimatedSwitcher)).first,
      );
      expect(switcher.duration, _normal);
      _expectCurve(switcher.switchInCurve, _overshoot);
    });

    testWidgets('a message that arrives grows and fades in on chat at the '
        'slow level', (tester) async {
      await open(tester, 3);
      await tester.pumpWidget(
        _host(conversationView([for (var i = 1; i <= 4; i++) message(i)])),
      );
      await tester.pump();
      await tester.pump(_slow * 0.5);

      final grow = tester.widget<SizeTransition>(
        find
            .ancestor(
              of: find.text('Message 4'),
              matching: find.byType(SizeTransition),
            )
            .first,
      );
      final fade = tester.widget<FadeTransition>(
        find
            .descendant(
              of: find
                  .ancestor(
                    of: find.text('Message 4'),
                    matching: find.byType(SizeTransition),
                  )
                  .first,
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      final expected = _chat.curve.transform(0.5);
      expect(grow.sizeFactor.value, closeTo(expected, 0.06));
      expect(fade.opacity.value, closeTo(expected, 0.06));
    });

    testWidgets('no other chat motion runs on a sine or a linear curve', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          conversationView(
            [for (var i = 1; i <= 3; i++) message(i)],
            typingUsers: const [anna],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final curves = <Curve>[
        for (final size in tester.widgetList<AnimatedSize>(
          find.byType(AnimatedSize),
        ))
          size.curve,
        for (final switcher in tester.widgetList<AnimatedSwitcher>(
          find.byType(AnimatedSwitcher),
        ))
          switcher.switchInCurve,
      ];
      expect(curves, isNotEmpty);
      for (final curve in curves) {
        for (final t in const [0.25, 0.5, 0.75]) {
          expect(
            curve.transform(t),
            isNot(closeTo(Curves.easeInOutSine.transform(t), 1e-6)),
          );
          expect(curve.transform(t), isNot(closeTo(t, 1e-6)));
        }
      }
    });
  });

  group('a sent message flies under any host', () {
    Widget below(Widget view, {TextDirection nested = TextDirection.ltr}) =>
        MaterialApp(
          home: themedHost(
            Directionality(
              textDirection: nested,
              child: SizedBox(
                width: hostWidth,
                height: hostHeight,
                child: view,
              ),
            ),
            theme: _theme,
          ),
        );

    Future<Finder> send(WidgetTester tester, {TextDirection? nested}) async {
      await tester.pumpWidget(
        below(
          conversationView([message(1)], onSend: (_) {}),
          nested: nested ?? TextDirection.ltr,
        ),
      );
      await tester.pumpAndSettle();
      await typeInComposer(tester, 'On my way');
      await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));
      await tester.pump();
      await tester.pump(_normal - const Duration(milliseconds: 10));
      return find
          .descendant(
            of: find.byType(ChatSendFlight),
            matching: find.byType(DecoratedBox),
          )
          .first;
    }

    testWidgets('with the theme below the navigator the flight draws and '
        'throws nothing', (tester) async {
      final ghost = await send(tester);

      expect(tester.takeException(), isNull);
      expect(ghost, findsOneWidget);
      expect(
        tester.getCenter(ghost).dx,
        greaterThan(tester.getCenter(find.byType(StratumChatView)).dx),
      );
    });

    testWidgets('a nested right-to-left chat flies to its end edge on the '
        'left', (tester) async {
      final ghost = await send(tester, nested: TextDirection.rtl);

      expect(tester.takeException(), isNull);
      expect(
        tester.getCenter(ghost).dx,
        lessThan(tester.getCenter(find.byType(StratumChatView)).dx),
      );
    });
  });

  group('a swipe carries the release velocity and follows the text '
      'direction', () {
    testWidgets('a fling keeps going outward before the spring pulls it '
        'back', (tester) async {
      await tester.pumpWidget(_host(_message()));
      final bubble = find.text('Hello');
      final rest = tester.getTopLeft(bubble).dx;

      await tester.timedDrag(
        bubble,
        const Offset(-80, 0),
        const Duration(milliseconds: 80),
      );
      final held = rest - tester.getTopLeft(bubble).dx;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));

      expect(rest - tester.getTopLeft(bubble).dx, greaterThan(held));
    });

    testWidgets('in a right-to-left chat the bubble follows the finger to '
        'the right and still replies', (tester) async {
      var replies = 0;
      await tester.pumpWidget(
        _host(
          StratumChatMessage(
            sender: 'Anna',
            text: 'Hello',
            onReplyPressed: () => replies++,
          ),
          direction: TextDirection.rtl,
        ),
      );
      final bubble = find.text('Hello');
      final rest = tester.getTopLeft(bubble).dx;
      final gesture = await tester.startGesture(tester.getCenter(bubble));
      await gesture.moveBy(const Offset(80, 0));
      await tester.pump();

      expect(tester.getTopLeft(bubble).dx - rest, closeTo(80, 1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(replies, 1);
      expect(tester.getTopLeft(bubble).dx, closeTo(rest, 0.5));
    });
  });

  group('the first reaction of a message', () {
    const heart = StratumChatReaction(emoji: '❤️', count: 1);

    testWidgets('pops in on overshoot when it arrives on a message on '
        'screen', (tester) async {
      await tester.pumpWidget(_host(conversationView([message(1)])));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _host(
          conversationView([
            message(1, reactions: const [heart]),
          ]),
        ),
      );
      await tester.pump();
      await tester.pump(_normal * 0.5);

      expect(
        _scaleOf(tester, '❤️ 1'),
        closeTo(0.8 + 0.2 * _overshoot.curve.transform(0.5), 1e-3),
      );
    });

    testWidgets('shows at once when it arrived while the message was scrolled '
        'off screen', (tester) async {
      List<StratumChatMessageData> thread({bool reacted = false}) => [
        for (var number = 1; number <= 40; number++)
          message(
            number,
            reactions: reacted && number == 40 ? const [heart] : const [],
          ),
      ];
      await tester.pumpWidget(_host(conversationView(thread())));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 3000));
      await tester.pumpAndSettle();
      expect(find.text('Message 40'), findsNothing);

      await tester.pumpWidget(_host(conversationView(thread(reacted: true))));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(find.text('Message 40'), findsOneWidget);
      expect(_scaleOf(tester, '❤️ 1'), 1);
    });

    testWidgets('shows at once on a message built with it', (tester) async {
      await tester.pumpWidget(
        _host(
          conversationView([
            message(1, reactions: const [heart]),
          ]),
        ),
      );
      await tester.pump();

      expect(_scaleOf(tester, '❤️ 1'), 1);
    });

    testWidgets('pops in once: scrolling away and back before the next update '
        'shows it at once', (tester) async {
      List<StratumChatMessageData> thread({bool reacted = false}) => [
        for (var number = 1; number <= 40; number++)
          message(
            number,
            reactions: reacted && number == 40 ? const [heart] : const [],
          ),
      ];
      await tester.pumpWidget(_host(conversationView(thread())));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_host(conversationView(thread(reacted: true))));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 3000));
      await tester.pumpAndSettle();
      expect(find.text('Message 40'), findsNothing);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(find.text('Message 40'), findsOneWidget);
      expect(_scaleOf(tester, '❤️ 1'), 1);
    });
  });

  testWidgets('turning reduced motion on keeps the composer panel mounted', (
    tester,
  ) async {
    _MountProbe.mounts = 0;
    Widget app({required bool reduced}) => ReduceMotionScope(
      reduceMotion: reduced,
      child: _host(_input(above: const _MountProbe())),
    );

    await tester.pumpWidget(app(reduced: false));
    await tester.pumpWidget(app(reduced: true));

    expect(_MountProbe.mounts, 1);
  });

  testWidgets('turning reduced motion on keeps the bubble content mounted', (
    tester,
  ) async {
    _MountProbe.mounts = 0;
    Widget app({required bool reduced}) => ReduceMotionScope(
      reduceMotion: reduced,
      child: conversationHost(
        const StratumChatMessage(
          sender: 'Anna',
          text: 'Hello',
          above: _MountProbe(),
        ),
        theme: _theme,
      ),
    );

    await tester.pumpWidget(app(reduced: false));
    await tester.pumpWidget(app(reduced: true));

    expect(_MountProbe.mounts, 1);
  });

  for (final byApp in const [false, true]) {
    group('reduced motion from the ${byApp ? 'app' : 'platform'} stops every '
        'chat motion', () {
      testWidgets('the typing dots stand still', (tester) async {
        _reduceMotion(tester, byApp: byApp);
        await tester.pumpWidget(
          _host(const StratumChatTypingIndicator(users: [anna])),
        );

        expect(tester.hasRunningAnimations, isFalse);
        final before = [for (var i = 0; i < 3; i++) dot(tester, i)];
        await tester.pump(const Duration(milliseconds: 200));
        expect([for (var i = 0; i < 3; i++) dot(tester, i)], before);
      });

      testWidgets('each themed change shows in one frame', (tester) async {
        _reduceMotion(tester, byApp: byApp);
        await tester.pumpWidget(
          _host(const StratumChatStatus(status: StratumChatSendStatus.sent)),
        );
        expect(_switcherIn(tester, StratumChatStatus).duration, Duration.zero);

        await tester.pumpWidget(_host(_tools()));
        expect(_switcherIn(tester, StratumChatTools).duration, Duration.zero);

        await tester.pumpWidget(
          _host(_input(above: const SizedBox(height: 20))),
        );
        expect(_animatedSizeIn(StratumChatMessageInput), findsNothing);

        await tester.pumpWidget(_host(_message()));
        expect(_animatedSizeIn(StratumChatMessage), findsNothing);

        await tester.pumpWidget(
          _host(conversationView([for (var i = 1; i <= 3; i++) message(i)])),
        );
        await tester.pumpAndSettle();
        final list = tester.widget<engine.ChatAnimatedList>(
          find.byType(engine.ChatAnimatedList),
        );
        expect(list.insertAnimationDuration, Duration.zero);
        expect(list.scrollToEndAnimationDuration, Duration.zero);
      });

      testWidgets('a sent message flies nowhere', (tester) async {
        _reduceMotion(tester, byApp: byApp);
        await tester.pumpWidget(
          _host(conversationView([message(1)], onSend: (_) {})),
        );
        await tester.pumpAndSettle();
        await typeInComposer(tester, 'On my way');
        await tester.tap(find.byIcon(PhosphorIconsFill.paperPlaneRight));
        await tester.pump();

        expect(find.byType(ChatSendFlight), findsNothing);
      });

      testWidgets('a released swipe jumps back at once', (tester) async {
        _reduceMotion(tester, byApp: byApp);
        await tester.pumpWidget(_host(_message()));
        final bubble = find.text('Hello');
        final rest = tester.getTopLeft(bubble).dx;
        final gesture = await tester.startGesture(tester.getCenter(bubble));
        await gesture.moveBy(const Offset(-80, 0));
        await tester.pump();
        await gesture.up();
        await tester.pump();

        expect(tester.getTopLeft(bubble).dx, rest);
        expect(tester.hasRunningAnimations, isFalse);
      });
    });
  }
}

/// One loop of the typing dots.
const Duration _dotLoop = Duration(milliseconds: 1200);

/// The side of a dot, the lift of its rise, its lowest opacity, and its
/// smallest scale.
const double _dotSide = 4;
const double _dotLift = 2;
const double _dotOpacityFloor = 0.4;
const double _dotScaleFloor = 0.85;

/// The opacity of the first dot [phase] of a loop in: a sine from the floor
/// to 1 and back.
double _dotOpacity(double phase) =>
    _dotOpacityFloor +
    (1 - _dotOpacityFloor) * (0.5 - 0.5 * math.cos(2 * math.pi * phase));

/// Where dot [index] paints, its lift and scale included.
Rect dotRect(WidgetTester tester, int index) => tester.getRect(
  find.descendant(
    of: find.byKey(ValueKey('typing-dot-$index')),
    matching: find.byType(ContainerLayout),
  ),
);

double dot(WidgetTester tester, int index) => tester
    .widget<FadeTransition>(find.byKey(ValueKey('typing-dot-$index')))
    .opacity
    .value;

/// Counts how many times its state is created.
class _MountProbe extends StatefulWidget {
  const new();

  static int mounts = 0;

  @override
  State<_MountProbe> createState() => _MountProbeState();
}

class _MountProbeState extends State<_MountProbe> {
  @override
  void initState() {
    super.initState();
    _MountProbe.mounts++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}
