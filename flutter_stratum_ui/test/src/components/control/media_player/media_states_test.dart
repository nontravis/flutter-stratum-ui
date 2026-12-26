import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';

FakePlaybackController _idle() {
  final controller = FakePlaybackController();
  addTearDown(controller.dispose);
  return controller;
}

Finder _retry(String label) => find.widgetWithText(StratumButton, label);

void _fail(FakePlaybackController controller, {required bool canRetry}) {
  controller.value = controller.value.copyWith(
    phase: MediaPlaybackPhase.failed,
    failure: MediaPlaybackFailure(canRetry: canRetry),
    isPlaying: false,
  );
}

void main() {
  testWidgets('an idle player shows its time at zero and a play button that '
      'loads', (tester) async {
    final controller = _idle();
    await tester.pumpWidget(playerHost(player(controller)));
    expect(find.text('00:00'), findsOneWidget);

    await tester.tap(button('Play'));
    await tester.pumpAndSettle();

    expect(controller.openCount, 1);
    expect(button('Pause'), findsOneWidget);
  });

  testWidgets('a loading player shows a spinner in place of the play icon, and '
      'a press on it cancels the start', (tester) async {
    final controller = _idle()..loadGate = Completer<void>();
    await tester.pumpWidget(playerHost(player(controller)));

    await tester.tap(button('Play'));
    await tester.pump();

    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(find.byIcon(PhosphorIconsFill.play), findsNothing);
    expect(find.byIcon(PhosphorIconsFill.pause), findsNothing);

    await tester.tap(button('Pause'));
    await tester.pump();

    expect(controller.commands, ['play', 'pause']);
    expect(controller.value.isPlaying, isFalse);
    controller.loadGate!.complete();
    await tester.pumpAndSettle();
    expect(button('Play'), findsOneWidget);
  });

  testWidgets('a press during a load the app started asks for play', (
    tester,
  ) async {
    final controller = _idle()..loadGate = Completer<void>();
    await tester.pumpWidget(playerHost(player(controller)));
    unawaited(controller.load());
    await tester.pump();

    await tester.tap(button('Play'));
    await tester.pump();

    expect(controller.commands, ['load', 'play']);
    controller.loadGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('the play button keeps the box and glyph size of an icon button '
      'while the spinner comes and goes', (tester) async {
    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      final controller = readyController();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        playerHost(
          StratumInlineAudioPlayer(
            controller: controller,
            semanticLabel: 'Article audio',
            size: size,
          ),
        ),
      );
      final box = tester.getRect(button('Play'));
      final glyph = tester.getSize(find.byIcon(PhosphorIconsFill.play));

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.loading,
      );
      await tester.pump();

      expect(tester.getRect(button('Play')), box);
      expect(tester.getSize(find.byType(StratumSpinnerIndeterminate)), glyph);

      await tester.pumpWidget(
        playerHost(
          Center(
            child: StratumIconButton(
              icon: PhosphorIconsFill.play,
              semanticLabel: 'Play',
              style: StratumButtonStyle.ghost,
              size: size,
              tapTargetSize: TapTargetSize.hitOnly,
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(StratumIconButton)), box.size);
      expect(tester.getSize(find.byIcon(PhosphorIconsFill.play)), glyph);
    }
  });

  testWidgets('a failure that can be retried shows the message, then a button '
      'with the word Retry, which loads again', (tester) async {
    final controller = _idle();
    await tester.pumpWidget(playerHost(width: 600, player(controller)));
    _fail(controller, canRetry: true);
    await tester.pump();

    expect(
      tester.getRect(find.text('Audio unavailable')).right,
      lessThan(tester.getRect(_retry('Retry')).left),
    );
    expect(button('Play'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(controller.commands, ['load']);

    _fail(controller, canRetry: true);
    await tester.pump();
    await tester.tap(_retry('Retry'));
    await tester.pumpAndSettle();

    expect(controller.commands, ['load', 'load']);
    expect(find.text('Audio unavailable'), findsNothing);
  });

  testWidgets('a Retry word the app passes is the word on the button and its '
      'name', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = _idle();
    _fail(controller, canRetry: true);
    await tester.pumpWidget(
      playerHost(
        StratumInlineAudioPlayer(
          controller: controller,
          semanticLabel: 'Article audio',
          labels: const MediaPlayerLabels(retry: 'Again'),
        ),
      ),
    );

    expect(_retry('Again'), findsOneWidget);
    expect(find.bySemanticsLabel('Again'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('in a narrow box or at large text the button goes under the '
      'message, in English and Thai, and nothing is cut', (tester) async {
    for (final (locale, message, retry) in [
      (const Locale('en'), 'Audio unavailable', 'Retry'),
      (const Locale('th'), 'เล่นเสียงไม่ได้', 'ลองอีกครั้ง'),
    ]) {
      for (final (width, scale) in [(100.0, 1.0), (100.0, 2.0), (280.0, 2.0)]) {
        final controller = _idle();
        _fail(controller, canRetry: true);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          playerHost(
            width: width,
            textScale: scale,
            Builder(
              // A tall player scrolls, as in an article.
              builder: (context) => SingleChildScrollView(
                child: Localizations.override(
                  context: context,
                  locale: locale,
                  child: player(controller),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final reason = '$locale $width $scale';
        expect(tester.takeException(), isNull, reason: reason);
        final box = tester.getRect(find.byType(StratumInlineAudioPlayer));
        final said = tester.getRect(find.text(message));
        final pressed = tester.getRect(_retry(retry));
        expect(pressed.top, greaterThanOrEqualTo(said.bottom), reason: reason);
        for (final part in [said, pressed, tester.getRect(find.text(retry))]) {
          expect(box.expandToInclude(part), box, reason: reason);
        }
      }
    }
  });

  testWidgets('a failure that can not be retried shows the message with no '
      'button', (tester) async {
    final controller = _idle();
    _fail(controller, canRetry: false);
    await tester.pumpWidget(playerHost(player(controller)));

    expect(find.text('Audio unavailable'), findsOneWidget);
    expect(find.byType(StratumButton), findsNothing);
    expect(find.byIcon(PhosphorIconsFill.warningCircle), findsOneWidget);
  });

  testWidgets('an ended clip shows Replay, which plays from the start', (
    tester,
  ) async {
    final controller = readyController();
    controller.value = controller.value.copyWith(
      isEnded: true,
      position: const Duration(seconds: 100),
    );
    await tester.pumpWidget(playerHost(player(controller)));
    expect(
      find.byIcon(PhosphorIconsFill.arrowCounterClockwise),
      findsOneWidget,
    );

    await tester.tap(button('Replay'));
    await tester.pumpAndSettle();

    expect(controller.value.position, Duration.zero);
    expect(button('Pause'), findsOneWidget);
  });

  testWidgets('a seek back after the end leaves playback paused', (
    tester,
  ) async {
    final controller = readyController();
    controller.value = controller.value.copyWith(
      isEnded: true,
      position: const Duration(seconds: 100),
    );
    await tester.pumpWidget(playerHost(player(controller)));

    await tester.tap(find.byKey(railKey));
    await tester.pumpAndSettle();

    expect(seeksOf(controller), hasLength(1));
    expect(controller.value.isPlaying, isFalse);
    expect(button('Play'), findsOneWidget);
  });

  testWidgets('a disabled player fades to half and takes no input', (
    tester,
  ) async {
    final controller = readyController();
    await tester.pumpWidget(
      playerHost(
        StratumInlineAudioPlayer(
          controller: controller,
          semanticLabel: 'Article audio',
          disabled: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(button('Play'), warnIfMissed: false);
    await tester.tap(find.byKey(railKey), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(controller.commands, isEmpty);
    expect(
      find.ancestor(
        of: button('Play'),
        matching: find.byWidgetPredicate(
          (widget) => widget is AnimatedOpacity && widget.opacity == 0.5,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a stall shows the spinner only after 300 ms', (tester) async {
    final controller = readyController();
    await controller.play();
    await tester.pumpWidget(playerHost(player(controller)));
    void buffer(bool isBuffering) =>
        controller.value = controller.value.copyWith(isBuffering: isBuffering);

    buffer(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 299));
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    buffer(false);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);

    buffer(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 301));
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);

    buffer(false);
    await tester.pump();
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
  });

  testWidgets("a swapped controller starts the stall's delay again", (
    tester,
  ) async {
    FakePlaybackController stalled() {
      final controller = readyController();
      controller.value = controller.value.copyWith(isBuffering: true);
      return controller;
    }

    await tester.pumpWidget(playerHost(player(stalled())));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpWidget(playerHost(player(stalled())));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);

    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
  });

  testWidgets('the spinner stays when a stall follows a load that showed it', (
    tester,
  ) async {
    final controller = readyController();
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.loading,
      isPlaying: true,
      isBuffering: true,
    );
    await tester.pumpWidget(playerHost(player(controller)));

    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.ready,
    );
    await tester.pump();

    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    controller.value = controller.value.copyWith(isBuffering: false);
    await tester.pump();
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
  });

  testWidgets('building, moving, and removing the player calls no command and '
      'disposes of nothing', (tester) async {
    final controller = _idle();
    final key = GlobalKey();
    Widget keyed() => StratumInlineAudioPlayer(
      key: key,
      controller: controller,
      semanticLabel: 'Article audio',
    );

    await tester.pumpWidget(playerHost(keyed()));
    await tester.pumpWidget(
      playerHost(Padding(padding: const EdgeInsets.all(8), child: keyed())),
    );
    await tester.pumpWidget(playerHost(const SizedBox()));

    expect(controller.commands, isEmpty);
    expect(controller.isDisposed, isFalse);
    expect(controller.value, const MediaPlaybackValue());
  });

  testWidgets('a refused play leaves the play icon', (tester) async {
    final controller = _idle()..refusesPlay = true;
    await tester.pumpWidget(playerHost(player(controller)));

    await tester.tap(button('Play'));
    await tester.pumpAndSettle();

    expect(controller.value.isPlaying, isFalse);
    expect(button('Play'), findsOneWidget);
    expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);
  });
}
