import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/address_text/stratum_address_text_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/address_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/cut_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';

const _code = '0x6885f05b7DD75c45812Bb8828c0F3E5592a74123';
const _otherCode = '0x1111f05b7DD75c45812Bb8828c0F3E5592a72222';
const _wholeCode = '12345678';
const _name = 'Wallet address';
const _copied = 'Copied';
const _failed = 'Copy failed';
const _noticeTime = Duration(milliseconds: 1500);
const _tick = Duration(milliseconds: 1);
const _away = Offset(790, 590);

/// Stands in for the platform's clipboard until the test ends.
class _Clipboard {
  new(WidgetTester tester) {
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, _answer);
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  }

  /// The text of every copy asked for, in order.
  final List<String> texts = [];

  bool refuses = false;

  /// While set, each copy waits for its own entry of [answers].
  bool waits = false;

  final List<Completer<void>> answers = [];

  Future<Object?> _answer(MethodCall call) async {
    if (call.method != 'Clipboard.setData') return null;
    texts.add((call.arguments as Map)['text'] as String);
    if (waits) {
      final answer = Completer<void>();
      answers.add(answer);
      await answer.future;
    }
    if (refuses) throw PlatformException(code: 'copy_fail');
    return null;
  }

  Future<void> answer(WidgetTester tester, int index, {bool ok = true}) async {
    ok
        ? answers[index].complete()
        : answers[index].completeError(PlatformException(code: 'copy_fail'));
    await _settleCopy(tester);
  }
}

Finder get _subject => find.byType(StratumAddressText);
Finder get _line => find.byType(CutText);
Finder get _button => find.byType(StratumIconButton);
Finder get _bubble => find.byType(StratumSimpleTooltip);

Finder _inBubble(String text) =>
    find.descendant(of: _bubble, matching: find.text(text));

/// [child] under the app's default keys, in a focused scope, so the first Tab
/// press reaches it.
Widget _host(
  Widget child, {
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
}) => Localizations(
  locale: locale,
  delegates: const [
    DefaultWidgetsLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
  ],
  child: Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: themedHost(child, textDirection: textDirection),
      ),
    ),
  ),
);

/// Lets the clipboard answer and the bubble open.
Future<void> _settleCopy(WidgetTester tester) async {
  for (var frame = 0; frame < 4; frame++) {
    await tester.pump();
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await _settleCopy(tester);
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await _settleCopy(tester);
}

/// Lets a closing bubble fade out and leave the tree.
Future<void> _fadeOut(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(overlayFadeOutDuration + _tick);
  await tester.pump();
  await tester.pump();
}

/// Ends the notice and the timers around it.
Future<void> _finish(WidgetTester tester) async {
  await tester.pump(_noticeTime);
  await _fadeOut(tester);
  await tester.pump(tooltipSkipWindow);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  await tester.pump();
  return mouse;
}

Future<void> _click(WidgetTester tester, TestGesture mouse, Finder at) async {
  await mouse.moveTo(tester.getCenter(at));
  await mouse.down(tester.getCenter(at));
  await mouse.up();
  await _settleCopy(tester);
}

Finder get _buttonFade => find
    .descendant(
      of: find.ancestor(of: _button, matching: find.byType(AnimatedOpacity)),
      matching: find.byType(FadeTransition),
    )
    .first;

/// How much of the button paints now, from 0 to 1.
double _buttonOpacity(WidgetTester tester) =>
    tester.widget<FadeTransition>(_buttonFade).opacity.value;

bool _hasRing(WidgetTester tester, Finder subject) =>
    focusRingAlpha(tester, subject) > 0;

/// Every node a screen reader meets, with what it reads and does.
String _semanticsTree(WidgetTester tester) => tester
    .binding
    .renderViews
    .first
    .owner!
    .semanticsOwner!
    .rootSemanticsNode!
    .toStringDeep();

/// A pressable row that holds [child] and counts its own presses.
class _Row extends StatelessWidget {
  const new({super.key, required this.onPressed, required this.child});

  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => StratumInkWell(
    onTap: onPressed,
    child: Padding(padding: const EdgeInsets.all(40), child: child),
  );
}

void main() {
  group('copy', () {
    testWidgets('pointer and drag: a press copies the whole code as given', (
      tester,
    ) async {
      final clipboard = _Clipboard(tester);
      final mouse = await _mouse(tester);
      for (final layout in StratumAddressTextLayout.values) {
        for (final showCopyButton in [false, true]) {
          clipboard.texts.clear();
          await tester.pumpWidget(
            _host(
              StratumAddressText(
                _code,
                key: UniqueKey(),
                prefix: '0x',
                layout: layout,
                showCopyButton: showCopyButton,
              ),
            ),
          );

          await _tap(tester, _line);
          await _click(tester, mouse, _line);
          if (showCopyButton) await _click(tester, mouse, _button);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await _press(tester, LogicalKeyboardKey.enter);
          await _press(tester, LogicalKeyboardKey.space);

          expect(
            clipboard.texts,
            List.filled(showCopyButton ? 5 : 4, _code),
            reason: '${layout.name}, button: $showCopyButton',
          );
        }
      }
      await _finish(tester);
    });

    testWidgets("with the code's own copy off, the button alone copies and a "
        'row around it takes the press', (tester) async {
      final clipboard = _Clipboard(tester);
      var rowPresses = 0;
      await tester.pumpWidget(
        _host(
          _Row(
            onPressed: () => rowPresses++,
            child: const StratumAddressText(
              _code,
              showCopyButton: true,
              copiesOnPress: false,
            ),
          ),
        ),
      );

      await _tap(tester, _line);
      expect(rowPresses, 1);
      expect(clipboard.texts, isEmpty);

      await _tap(tester, _button);
      expect(rowPresses, 1);
      expect(clipboard.texts, [_code]);
      await _finish(tester);
    });

    testWidgets('with no button either, the code takes no tap and no focus, '
        "and the row's tap runs", (tester) async {
      final clipboard = _Clipboard(tester);
      var rowPresses = 0;
      final after = FocusNode();
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Row(
                onPressed: () => rowPresses++,
                child: const StratumAddressText(_code, copiesOnPress: false),
              ),
              Focus(
                focusNode: after,
                child: const SizedBox.square(dimension: 9),
              ),
            ],
          ),
        ),
      );

      await _tap(tester, _line);
      expect(rowPresses, 1);
      expect(clipboard.texts, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(after.hasPrimaryFocus, isTrue);
    });
  });

  group('the button', () {
    testWidgets('with a mouse the button hides at rest and shows on hover, on '
        'focus, and while Copied shows, and nothing moves', (tester) async {
      _Clipboard(tester);
      for (final copiesOnPress in [true, false]) {
        const neighbor = Key('neighbor');
        await tester.pumpWidget(
          _host(
            Row(
              key: UniqueKey(),
              mainAxisSize: MainAxisSize.min,
              children: [
                StratumAddressText(
                  _code,
                  showCopyButton: true,
                  copiesOnPress: copiesOnPress,
                ),
                const SizedBox(key: neighbor, width: 20, height: 20),
              ],
            ),
          ),
        );
        final mouse = await _mouse(tester);
        await tester.pumpAndSettle();
        final code = tester.getRect(_line);
        final beside = tester.getRect(find.byKey(neighbor));
        void expectShown(double opacity, String when) {
          final reason = '$when, copiesOnPress: $copiesOnPress';
          expect(_buttonOpacity(tester), opacity, reason: reason);
          expect(tester.getRect(_line), code, reason: reason);
          expect(tester.getRect(find.byKey(neighbor)), beside, reason: reason);
        }

        expectShown(0, 'at rest');

        await mouse.moveTo(tester.getCenter(_line));
        await tester.pumpAndSettle();
        expectShown(1, 'code hovered');
        await mouse.moveTo(tester.getCenter(_button));
        await tester.pumpAndSettle();
        expectShown(1, 'button hovered');

        await _click(tester, mouse, _button);
        await mouse.moveTo(_away);
        await tester.pump(const Duration(milliseconds: 1000));
        expectShown(1, 'Copied');
        await _finish(tester);
        await tester.pumpAndSettle();
        expectShown(0, 'Copied gone');

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expectShown(1, 'focused');
        await mouse.removePointer();
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('with no mouse the button stays away and keeps no place, and a '
        'tap on the code copies; a mouse connected later brings the place and '
        'the hover back', (tester) async {
      final clipboard = _Clipboard(tester);
      await tester.pumpWidget(_host(const StratumAddressText(_code)));
      final bare = tester.getSize(_subject);
      await tester.pumpWidget(
        _host(const StratumAddressText(_code, showCopyButton: true)),
      );

      expect(_button, findsNothing);
      expect(tester.getSize(_subject), bare);
      await _tap(tester, _line);
      expect(clipboard.texts, [_code]);
      await _finish(tester);

      final mouse = await _mouse(tester);
      await tester.pumpAndSettle();
      expect(tester.getSize(_subject).width, greaterThan(bare.width));
      expect(_buttonOpacity(tester), 0);

      await mouse.moveTo(tester.getCenter(_line));
      await tester.pumpAndSettle();
      expect(_buttonOpacity(tester), 1);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets("with no mouse and the code's own copy off, the button shows "
        'all the time', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumAddressText(
            _code,
            showCopyButton: true,
            copiesOnPress: false,
          ),
        ),
      );

      expect(_buttonOpacity(tester), 1);
    });

    testWidgets('a hidden button changes nothing a screen reader hears', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final mouse = await _mouse(tester);
      for (final copiesOnPress in [true, false]) {
        await mouse.moveTo(_away);
        await tester.pumpWidget(
          _host(
            StratumAddressText(
              _wholeCode,
              key: UniqueKey(),
              layout: StratumAddressTextLayout.full,
              showCopyButton: true,
              copiesOnPress: copiesOnPress,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(_buttonOpacity(tester), 0);
        final atRest = _semanticsTree(tester);

        await mouse.moveTo(tester.getCenter(_line));
        await tester.pumpAndSettle();

        expect(_buttonOpacity(tester), 1);
        expect(_semanticsTree(tester), atRest);
      }
      handle.dispose();
    });

    testWidgets('the button leaves the baseline of the code as it is', (
      tester,
    ) async {
      for (final size in [FontSize.s10, FontSize.s16]) {
        Widget line({required bool showCopyButton}) => _host(
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              StratumAddressText(
                _code,
                fontSize: size,
                showCopyButton: showCopyButton,
              ),
              const Text('beside', key: Key('beside')),
            ],
          ),
        );
        double gap() =>
            tester.getTopLeft(_line).dy -
            tester.getTopLeft(find.byKey(const Key('beside'))).dy;

        await tester.pumpWidget(line(showCopyButton: false));
        final bare = gap();
        final mouse = await _mouse(tester);
        await tester.pumpWidget(line(showCopyButton: true));
        expect(_button, findsOneWidget);

        expect(gap(), moreOrLessEquals(bare), reason: size.name);
        await mouse.removePointer();
      }
    });

    testWidgets('right-to-left puts the button on the end side', (
      tester,
    ) async {
      await _mouse(tester);
      await tester.pumpWidget(
        _host(
          const StratumAddressText(_code, showCopyButton: true),
          textDirection: TextDirection.rtl,
        ),
      );

      expect(
        tester.getRect(_button).right,
        lessThan(tester.getRect(_line).left),
      );
    });
  });

  group('the notice', () {
    testWidgets('Copied shows for 1.5 s with a check, and is announced once, '
        'with focus unmoved', (tester) async {
      _Clipboard(tester);
      final announced = announceRecorder(tester);
      var copies = 0;
      await _mouse(tester);
      await tester.pumpWidget(
        _host(
          StratumAddressText(
            _code,
            showCopyButton: true,
            onCopied: () => copies++,
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      final focused = FocusManager.instance.primaryFocus;

      await _press(tester, LogicalKeyboardKey.enter);

      expect(_inBubble(_copied), findsOneWidget);
      expect(find.byIcon(PhosphorIconsLight.check), findsOneWidget);
      expect(announced, [_copied]);
      expect(copies, 1);
      expect(FocusManager.instance.primaryFocus, focused);

      await tester.pump(_noticeTime - _tick);
      expect(_inBubble(_copied), findsOneWidget);
      expect(find.byIcon(PhosphorIconsLight.check), findsOneWidget);

      await tester.pump(_tick);
      await _fadeOut(tester);
      expect(_inBubble(_copied), findsNothing);
      expect(find.byIcon(PhosphorIconsLight.copy), findsOneWidget);
      expect(announced, [_copied]);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('a press during the notice gives it a full time more', (
      tester,
    ) async {
      _Clipboard(tester);
      await tester.pumpWidget(_host(const StratumAddressText(_code)));

      await _tap(tester, _line);
      await tester.pump(const Duration(milliseconds: 1400));
      await _tap(tester, _line);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(_inBubble(_copied), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 100));
      await _fadeOut(tester);
      expect(_bubble, findsNothing);
      await _finish(tester);
    });

    testWidgets('a refused clipboard shows and announces Copy failed for the '
        'same time, with no check, and tells the app the error', (
      tester,
    ) async {
      final clipboard = _Clipboard(tester)..refuses = true;
      final announced = announceRecorder(tester);
      final errors = <Object>[];
      var copies = 0;
      await _mouse(tester);
      await tester.pumpWidget(
        _host(
          StratumAddressText(
            _code,
            showCopyButton: true,
            onCopied: () => copies++,
            onCopyFailed: errors.add,
          ),
        ),
      );

      await _tap(tester, _line);

      expect(clipboard.texts, [_code]);
      expect(_inBubble(_failed), findsOneWidget);
      expect(find.byIcon(PhosphorIconsLight.check), findsNothing);
      expect(announced, [_failed]);
      expect(errors.single, isA<PlatformException>());
      expect(copies, 0);

      await tester.pump(_noticeTime - _tick);
      expect(_inBubble(_failed), findsOneWidget);
      await tester.pump(_tick);
      await _fadeOut(tester);
      expect(_bubble, findsNothing);
      await _finish(tester);
    });

    for (final (word, refuses) in [(_copied, false), (_failed, true)]) {
      testWidgets('$word outlasts the pointer and the focus', (tester) async {
        _Clipboard(tester).refuses = refuses;
        final after = FocusNode();
        addTearDown(after.dispose);
        await tester.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StratumAddressText(_code),
                Focus(
                  focusNode: after,
                  child: const SizedBox.square(dimension: 9),
                ),
              ],
            ),
          ),
        );
        final mouse = await _mouse(tester);

        await _click(tester, mouse, _line);
        await mouse.moveTo(_away);
        await tester.pump(const Duration(milliseconds: 1000));
        expect(_inBubble(word), findsOneWidget, reason: 'pointer');
        await _finish(tester);
        expect(_bubble, findsNothing);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _press(tester, LogicalKeyboardKey.enter);
        after.requestFocus();
        await tester.pump(const Duration(milliseconds: 1000));
        expect(_inBubble(word), findsOneWidget, reason: 'focus');
        await _finish(tester);
        expect(_bubble, findsNothing);
      });

      testWidgets('Escape, another tooltip, or scrolling the code away closes '
          '$word at once, and a rebuild does not bring it back', (
        tester,
      ) async {
        _Clipboard(tester).refuses = refuses;
        final other = StratumOverlayController();
        final scroll = ScrollController();
        addTearDown(other.dispose);
        addTearDown(scroll.dispose);
        Widget page() => _host(
          SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                const SizedBox(height: 100),
                // Not const: an identical widget would not rebuild.
                // ignore: prefer_const_constructors
                StratumAddressText(_code),
                StratumSimpleTooltipContainer(
                  triggerLabel: 'Other',
                  text: 'Other hint',
                  controller: other,
                  child: const SizedBox.square(dimension: 20),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        );
        await tester.pumpWidget(page());

        for (final (how, close) in [
          ('Escape', () => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
          ('another tooltip', () async => other.open()),
          ('scroll', () async => scroll.jumpTo(700)),
        ]) {
          await _tap(tester, _line);
          expect(_inBubble(word), findsOneWidget, reason: how);

          await close();
          await tester.pump();
          await _fadeOut(tester);
          expect(_inBubble(word), findsNothing, reason: how);

          await tester.pumpWidget(page());
          await _settleCopy(tester);
          expect(_inBubble(word), findsNothing, reason: '$how, rebuilt');

          other.close();
          await _finish(tester);
          expect(_inBubble(_code), findsNothing, reason: how);
        }
      });
    }

    testWidgets('inside a named tooltip, the button alone still shows Copied '
        'and Copy failed', (tester) async {
      final clipboard = _Clipboard(tester);
      await tester.pumpWidget(
        _host(
          const StratumSimpleTooltipContainer(
            triggerLabel: 'Account',
            text: 'Your account',
            child: StratumAddressText(
              _code,
              showCopyButton: true,
              copiesOnPress: false,
            ),
          ),
        ),
      );

      for (final (word, refuses) in [(_copied, false), (_failed, true)]) {
        clipboard.refuses = refuses;
        await _tap(tester, _button);
        expect(_inBubble(word), findsOneWidget);

        await _finish(tester);
        expect(_bubble, findsNothing, reason: '$word is over');
      }
    });

    testWidgets('a rest after Escape shows the whole code, not the word', (
      tester,
    ) async {
      _Clipboard(tester);
      await tester.pumpWidget(_host(const StratumAddressText(_code)));
      final mouse = await _mouse(tester);
      await _click(tester, mouse, _line);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _fadeOut(tester);

      await mouse.moveTo(_away);
      await tester.pump();
      await mouse.moveTo(tester.getCenter(_line));
      await tester.pump(tooltipHoverDelay);
      await tester.pump();

      expect(_inBubble(_code), findsOneWidget);
      expect(_inBubble(_copied), findsNothing);
      await mouse.moveTo(_away);
      await _finish(tester);
    });

    testWidgets('when the word ends, the whole cut code comes back only while '
        'a pointer or focus holds the bubble', (tester) async {
      _Clipboard(tester);
      await tester.pumpWidget(_host(const StratumAddressText(_code)));

      await _tap(tester, _line);
      await tester.pump(_noticeTime);
      await tester.pump();
      expect(_inBubble(_code), findsNothing);
      await _finish(tester);
      expect(_bubble, findsNothing);

      final mouse = await _mouse(tester);
      await _click(tester, mouse, _line);
      await tester.pump(_noticeTime);
      await tester.pump();
      expect(_inBubble(_code), findsOneWidget, reason: 'pointer');
      await mouse.moveTo(_away);
      await _finish(tester);
      expect(_bubble, findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(_inBubble(_copied), findsOneWidget);
      await tester.pump(_noticeTime);
      await tester.pump();
      expect(_inBubble(_code), findsOneWidget, reason: 'focus');
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('a new code during the notice shows no Copied, nor when the '
        'clipboard answers for the old one', (tester) async {
      final clipboard = _Clipboard(tester);
      final announced = announceRecorder(tester);
      await _mouse(tester);
      Widget row(String code) =>
          _host(StratumAddressText(code, showCopyButton: true));
      await tester.pumpWidget(row(_code));
      await _tap(tester, _line);
      expect(_inBubble(_copied), findsOneWidget);

      await tester.pumpWidget(row(_otherCode));
      expect(_inBubble(_copied), findsNothing);
      expect(find.byIcon(PhosphorIconsLight.check), findsNothing);

      clipboard.waits = true;
      await _tap(tester, _line);
      await tester.pumpWidget(row(_code));
      await clipboard.answer(tester, 0);
      expect(_bubble, findsNothing);
      expect(announced, [_copied]);
      await _finish(tester);
    });

    testWidgets('a row removed before the clipboard answers throws nothing and '
        'announces nothing', (tester) async {
      final clipboard = _Clipboard(tester)..waits = true;
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_host(const StratumAddressText(_code)));
      await _tap(tester, _line);

      await tester.pumpWidget(_host(const SizedBox.shrink()));
      await clipboard.answer(tester, 0);

      expect(tester.takeException(), isNull);
      expect(announced, isEmpty);
    });

    testWidgets('of two presses whose answers cross, the last press decides', (
      tester,
    ) async {
      final clipboard = _Clipboard(tester)..waits = true;
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_host(const StratumAddressText(_code)));
      await _tap(tester, _line);
      await _tap(tester, _line);

      await clipboard.answer(tester, 1, ok: false);
      await clipboard.answer(tester, 0);

      expect(_inBubble(_failed), findsOneWidget);
      expect(announced, [_failed]);
      await _finish(tester);
    });
  });

  group('the whole code', () {
    testWidgets('a cut code opens whole on a mouse rest, a long press, and '
        'keyboard focus, and a long press does not copy', (tester) async {
      final clipboard = _Clipboard(tester);
      await tester.pumpWidget(_host(const StratumAddressText(_code)));

      await tester.longPress(_line);
      await _settleCopy(tester);
      expect(_inBubble(_code), findsOneWidget, reason: 'long press');
      expect(clipboard.texts, isEmpty);
      await tester.pump(tooltipTouchHold);
      await _finish(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settleCopy(tester);
      expect(_inBubble(_code), findsOneWidget, reason: 'focus');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _finish(tester);

      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(_line));
      await tester.pump(tooltipHoverDelay);
      await tester.pump();
      expect(_inBubble(_code), findsOneWidget, reason: 'mouse');
      await mouse.moveTo(_away);
      await _finish(tester);
    });

    testWidgets('a whole code opens none', (tester) async {
      await tester.pumpWidget(_host(const StratumAddressText(_wholeCode)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settleCopy(tester);
      expect(_bubble, findsNothing);

      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(_line));
      await tester.pump(tooltipHoverDelay);
      await tester.pump();
      expect(_bubble, findsNothing);
    });

    testWidgets('keyboard focus on the button alone opens the whole cut code, '
        'and a click on it opens none', (tester) async {
      final clipboard = _Clipboard(tester)..waits = true;
      final mouse = await _mouse(tester);
      await tester.pumpWidget(
        _host(
          const StratumAddressText(
            _code,
            showCopyButton: true,
            copiesOnPress: false,
          ),
        ),
      );

      await _click(tester, mouse, _button);
      expect(clipboard.texts, [_code]);
      expect(_bubble, findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settleCopy(tester);
      expect(_inBubble(_code), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets("a plain code in a pressable row opens whole on the row's "
        'focus, with the button or without', (tester) async {
      for (final showCopyButton in [false, true]) {
        await tester.pumpWidget(
          _host(
            _Row(
              key: UniqueKey(),
              onPressed: () {},
              child: StratumAddressText(
                _code,
                showCopyButton: showCopyButton,
                copiesOnPress: false,
              ),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _settleCopy(tester);

        expect(
          _inBubble(_code),
          findsOneWidget,
          reason: 'button: $showCopyButton',
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('accessibility gate', () {
    testWidgets('keyboard and focus: the code and its button are one Tab stop '
        'with one ring, and a click shows no ring', (tester) async {
      _Clipboard(tester);
      final mouse = await _mouse(tester);
      final after = FocusNode();
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StratumAddressText(_wholeCode, showCopyButton: true),
              Focus(
                focusNode: after,
                child: const SizedBox.square(dimension: 9),
              ),
            ],
          ),
        ),
      );

      await _click(tester, mouse, _line);
      expect(_hasRing(tester, _subject), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_hasRing(tester, _subject), isTrue);
      expect(_hasRing(tester, _button), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(after.hasPrimaryFocus, isTrue);
      await _finish(tester);
    });

    testWidgets('reduced motion: the button shows and hides at once', (
      tester,
    ) async {
      final mouse = await _mouse(tester);
      for (final reduces in [false, true]) {
        await mouse.moveTo(_away);
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduces),
            child: _host(
              StratumAddressText(_code, key: UniqueKey(), showCopyButton: true),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await mouse.moveTo(tester.getCenter(_line));
        await tester.pump();
        expect(_buttonOpacity(tester), reduces ? 1 : lessThan(1));

        await tester.pumpAndSettle();
        await mouse.moveTo(_away);
        await tester.pump();
        expect(_buttonOpacity(tester), reduces ? 0 : greaterThan(0));
      }
    });

    testWidgets('reduced motion: a hover forced on a shown code keeps the '
        'button, which fades in, and shows at once when reduced', (
      tester,
    ) async {
      await _mouse(tester);
      for (final reduces in [false, true]) {
        Future<void> pumpForced({required bool isHovered}) => tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduces),
            child: _host(
              AddressTextBody(
                _code,
                key: ValueKey(reduces),
                showCopyButton: true,
                isForcedHovered: isHovered,
              ),
            ),
          ),
        );
        await pumpForced(isHovered: false);
        await tester.pumpAndSettle();
        final before = tester.state(_button);

        await pumpForced(isHovered: true);
        await tester.pump();

        expect(tester.state(_button), same(before), reason: '$reduces');
        expect(_buttonOpacity(tester), reduces ? 1 : lessThan(1));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('reduced motion: the copy icon and the check fade into each '
        'other as the Copied bubble does, at one size', (tester) async {
      _Clipboard(tester);
      for (final reduces in [false, true]) {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduces),
            child: _host(
              StratumAddressText(_code, key: UniqueKey(), showCopyButton: true),
            ),
          ),
        );
        // A mouse is needed for the button to have a place.
        final mouse = await _mouse(tester);
        await tester.pumpAndSettle();
        final size = tester.getSize(_button);

        /// How much of [icon] paints now; 0 when it is not drawn.
        double shown(IconData icon) {
          final drawn = find.byIcon(icon);
          if (drawn.evaluate().isEmpty) return 0;
          final fade = find.ancestor(
            of: drawn,
            matching: find.byType(FadeTransition),
          );
          return tester.widget<FadeTransition>(fade.first).opacity.value;
        }

        Future<void> expectSwap(IconData from, IconData to) async {
          final reason = '$to, reduced: $reduces';
          await tester.pump();
          await tester.pump(overlayFadeOutDuration ~/ 2);
          expect(tester.getSize(_button), size, reason: reason);
          if (reduces) {
            expect(find.byIcon(from), findsNothing, reason: reason);
            expect(shown(to), 1, reason: reason);
          } else {
            expect(shown(from), inExclusiveRange(0, 1), reason: reason);
            expect(shown(to), inExclusiveRange(0, 1), reason: reason);
          }
          await tester.pump(overlayFadeInDuration);
          await tester.pump();
          expect(find.byIcon(from), findsNothing, reason: reason);
          expect(shown(to), 1, reason: reason);
        }

        await _click(tester, mouse, _line);
        await expectSwap(PhosphorIconsLight.copy, PhosphorIconsLight.check);
        await tester.pump(_noticeTime);
        await expectSwap(PhosphorIconsLight.check, PhosphorIconsLight.copy);
        await mouse.removePointer();
        await _fadeOut(tester);
        await tester.pump(tooltipSkipWindow);
      }
    });

    testWidgets('target size: the one surface and the button alone each meet '
        'the platform size', (tester) async {
      final handle = tester.ensureSemantics();
      final guideline = switch (defaultTargetPlatform) {
        TargetPlatform.iOS => iOSTapTargetGuideline,
        TargetPlatform.android => androidTapTargetGuideline,
        _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
      };
      for (final copiesOnPress in [true, false]) {
        await tester.pumpWidget(
          _host(
            StratumAddressText(
              '1',
              fontSize: FontSize.s10,
              showCopyButton: true,
              copiesOnPress: copiesOnPress,
            ),
          ),
        );
        expect(find.semantics.byAction(SemanticsAction.tap), findsOne);
        await expectLater(tester, meetsGuideline(guideline));
      }
      handle.dispose();
    }, variant: _platforms);

    testWidgets('target size: codes in close rows never share a target', (
      tester,
    ) async {
      final clipboard = _Clipboard(tester);
      await tester.pumpWidget(
        _host(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumAddressText(_code, fontSize: FontSize.s10),
              StratumAddressText(_otherCode, fontSize: FontSize.s10),
            ],
          ),
        ),
      );
      final first = tester.getRect(_subject.first);
      final second = tester.getRect(_subject.last);

      await tester.tapAt(first.bottomCenter - const Offset(0, 1));
      await tester.tapAt(second.topCenter + const Offset(0, 1));
      await _settleCopy(tester);

      expect(first.bottom, lessThanOrEqualTo(second.top));
      expect(clipboard.texts, [_code, _otherCode]);
      await _finish(tester);
    }, variant: _platforms);

    testWidgets('screen reader: the code reads as a button with its name, then '
        'character by character, and the copy as its action', (tester) async {
      final handle = tester.ensureSemantics();
      const spelled =
          '0 x 6 8 8 5 f 0 5 b 7 D D 7 5 c 4 5 8 1 2 B b 8 8 2 8 c 0 F 3 E 5 '
          '5 9 2 a 7 4 1 2 3';
      for (final (locale, name, label, hint) in [
        ('en', _name, '$_name, $spelled', 'Copy $_name'),
        ('en', null, spelled, 'Copy'),
        (
          'th',
          'ที่อยู่กระเป๋า',
          'ที่อยู่กระเป๋า, $spelled',
          'คัดลอก ที่อยู่กระเป๋า',
        ),
        ('th', null, spelled, 'คัดลอก'),
      ]) {
        await tester.pumpWidget(
          _host(StratumAddressText(_code, name: name), locale: Locale(locale)),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            hint: hint,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }

      await tester.pumpWidget(
        _host(const StratumAddressText(_code, copiesOnPress: false)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(spelled)),
        matchesSemantics(label: spelled),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the button alone reads the copy action as its '
        'name, beside the plain code', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumAddressText(
            _wholeCode,
            name: _name,
            showCopyButton: true,
            copiesOnPress: false,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Copy $_name')),
        matchesSemantics(
          label: 'Copy $_name',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(find.bySemanticsLabel('$_name, 1 2 3 4 5 6 7 8'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('screen reader: each label prop replaces its words, and the '
        'built-in ones are Thai in a Thai app', (tester) async {
      final handle = tester.ensureSemantics();
      final clipboard = _Clipboard(tester);
      final announced = announceRecorder(tester);
      Widget code({required bool hasOwnWords}) => _host(
        StratumAddressText(
          _wholeCode,
          name: _name,
          copyLabel: hasOwnWords ? 'Take it' : null,
          copiedLabel: hasOwnWords ? 'Taken' : null,
          copyFailedLabel: hasOwnWords ? 'Not taken' : null,
        ),
        locale: const Locale('th'),
      );
      for (final (hasOwnWords, action, copied, failed) in [
        (true, 'Take it', 'Taken', 'Not taken'),
        (false, 'คัดลอก $_name', 'คัดลอกแล้ว', 'คัดลอกไม่สำเร็จ'),
      ]) {
        announced.clear();
        await tester.pumpWidget(code(hasOwnWords: hasOwnWords));
        expect(tester.getSemantics(_line).hint, action);

        clipboard.refuses = false;
        await _tap(tester, _line);
        expect(_inBubble(copied), findsOneWidget);
        clipboard.refuses = true;
        await _tap(tester, _line);
        expect(_inBubble(failed), findsOneWidget);
        expect(announced, [copied, failed]);
      }
      await _finish(tester);
      handle.dispose();
    });

    testWidgets('mouse cursor: the code and its button show the tap cursor, in '
        'a selection area too, and a plain code shows none of its own', (
      tester,
    ) async {
      Future<SystemMouseCursor> cursorOver(Widget code, Finder target) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SelectionArea(child: withCursorSentinel(_host(code))),
          ),
        );
        await cursorAt(tester, _away);
        return cursorAt(tester, tester.getCenter(target));
      }

      const whole = StratumAddressText(
        _wholeCode,
        layout: StratumAddressTextLayout.full,
      );
      expect(await cursorOver(whole, _line), enabledTapCursor);
      expect(
        await cursorOver(const StratumAddressText(_code), _line),
        enabledTapCursor,
      );
      expect(
        await cursorOver(
          const StratumAddressText(_code, copiesOnPress: false),
          _line,
        ),
        sentinelCursor,
      );

      final mouse = await _mouse(tester);
      for (final copiesOnPress in [true, false]) {
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              StratumAddressText(
                _code,
                showCopyButton: true,
                copiesOnPress: copiesOnPress,
              ),
            ),
          ),
        );
        await mouse.moveTo(tester.getCenter(_button));
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          enabledTapCursor,
        );
      }
    });

    testWidgets('color-only meaning: a copy shows a word and a check, and a '
        'refused one its own words, under high contrast', (tester) async {
      final clipboard = _Clipboard(tester);
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay.wrap(
              child: const Center(
                child: StratumAddressText(
                  _code,
                  showCopyButton: true,
                  copiesOnPress: false,
                ),
              ),
            ),
          ),
        ),
      );

      await _tap(tester, _button);
      expect(_inBubble(_copied), findsOneWidget);
      expect(find.byIcon(PhosphorIconsLight.check), findsOneWidget);

      clipboard.refuses = true;
      await _tap(tester, _button);
      expect(_inBubble(_failed), findsOneWidget);
      expect(find.byIcon(PhosphorIconsLight.check), findsNothing);
      await _finish(tester);
    });
  });
}

const _platforms = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
  TargetPlatform.macOS,
});
