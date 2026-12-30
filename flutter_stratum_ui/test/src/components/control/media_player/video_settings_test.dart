import 'dart:ui' show CheckedState, PointerDeviceKind, SemanticsRole;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_settings_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

const _rest = Duration(seconds: 3);

Future<void> _pump(
  WidgetTester tester,
  FakeVideoPlaybackController controller, {
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  List<double>? speeds,
  bool tracks = true,
  double width = 480,
  bool disabled = false,
}) => tester.pumpWidget(
  playerHost(
    video(
      controller,
      style: style,
      size: WidgetSize.large,
      captionTracks: tracks ? const [englishTrack, thaiTrack] : const [],
      speeds: speeds ?? const [0.5, 0.75, 1, 1.25, 1.5, 2],
      disabled: disabled,
    ),
    width: width,
  ),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(button('Settings'));
  await tester.pumpAndSettle();
}

/// The rows of the open menu that read as radios, each with its mark.
Map<String, bool> _radios(WidgetTester tester) {
  final rows = <String, bool>{};
  for (final node in tester.semantics.simulatedAccessibilityTraversal()) {
    final data = node.getSemanticsData();
    if (data.role != SemanticsRole.menuItemRadio) continue;
    rows[data.label] = data.flagsCollection.isChecked == CheckedState.isTrue;
  }
  return rows;
}

void main() {
  setUp(FocusVisibility.resetForTesting);

  testWidgets(
    'the menu lists the speeds and the captions, with the current ones marked',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = readyVideo();
      await _pump(tester, controller);
      await _open(tester);

      expect(find.text('Speed'), findsOneWidget);
      expect(find.text('Captions'), findsOneWidget);
      expect(_radios(tester), {
        '0.5': false,
        '0.75': false,
        'Normal': true,
        '1.25': false,
        '1.5': false,
        '2': false,
        'Off': true,
        'English': false,
        'ไทย': false,
      });
      semantics.dispose();
    },
  );

  testWidgets('the track that is on is marked, and the mark follows it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = readyVideo()..setCaption(englishTrack);
    await _pump(tester, controller, speeds: const [1]);
    await _open(tester);
    expect(_radios(tester), {'Off': false, 'English': true, 'ไทย': false});

    controller.setCaption(thaiTrack);
    await tester.pumpAndSettle();

    expect(_radios(tester), {'Off': false, 'English': false, 'ไทย': true});
    semantics.dispose();
  });

  testWidgets('a controller swapped in closes the menu when it is disposed', (
    tester,
  ) async {
    await _pump(tester, readyVideo());
    final second = readyVideo();
    await _pump(tester, second);
    await _open(tester);

    second.dispose();
    await tester.pumpAndSettle();

    expect(find.byType(MenuList), findsNothing);
  });

  testWidgets('a disposed controller’s settings button opens nothing', (
    tester,
  ) async {
    for (final width in [480.0, 390.0]) {
      tester.view.physicalSize = Size(width == 480 ? 800 : width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = readyVideo();
      await tester.pumpWidget(const SizedBox());
      await _pump(tester, controller, width: width);
      controller.dispose();
      await tester.pump();

      await tester.tap(button('Settings'));
      await tester.pump();

      expect(find.byType(MenuList), findsNothing, reason: '$width');
    }
  });

  testWidgets('a disposed controller swapped in opens nothing', (tester) async {
    await _pump(tester, readyVideo());
    final gone = readyVideo()..dispose();

    await _pump(tester, gone);
    await _open(tester);

    expect(find.byType(MenuList), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the settings button takes the player’s button look, on the dark '
      'theme, 2 px from volume', (tester) async {
    await tester.pumpWidget(
      playerHost(
        video(
          readyVideo(),
          size: WidgetSize.large,
          customStyle: const StratumVideoPlayerCustomStyle(
            button: StratumIconButtonCustomStyle(foreground: Color(0xFF102030)),
          ),
        ),
        width: 480,
      ),
    );

    final glyph = find.descendant(
      of: button('Settings'),
      matching: find.byType(Icon),
    );
    expect(tester.widget<Icon>(glyph).color, const Color(0xFF102030));
    expect(
      tester.widget<IconButtonFrame>(button('Settings')).host.themeMode,
      ThemeMode.dark,
    );
    expect(
      tester.getRect(button('Settings')).left -
          tester.getRect(button('Mute')).right,
      moreOrLessEquals(2),
    );
  });

  testWidgets('on a phone the sheet has the title', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, readyVideo(), width: 390);

    await _open(tester);

    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('a player inside a menu of the app’s keeps its keys', (
    tester,
  ) async {
    final controller = readyVideo();
    final menu = StratumOverlayController();
    addTearDown(menu.dispose);
    await tester.pumpWidget(
      playerHost(
        StratumPopupMenu(
          triggerLabel: 'Clips',
          controller: menu,
          customWidth: 480,
          items: [
            StratumMenuItem.slot(
              child: SizedBox(
                width: 440,
                child: video(controller, size: WidgetSize.large),
              ),
            ),
          ],
          child: const Text('Open'),
        ),
        width: 100,
      ),
    );
    menu.open();
    await tester.pumpAndSettle();
    await tester.tap(button('Play'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    controller.commands.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
    await tester.pumpAndSettle();

    expect(controller.value.isMuted, isTrue);
  });

  testWidgets('a pick reaches the controller', (tester) async {
    final controller = readyVideo();
    await _pump(tester, controller);
    await _open(tester);

    await tester.tap(find.text('1.5'));
    await tester.pumpAndSettle();
    expect(controller.commands, contains('setSpeed 1.5'));
    expect(find.byType(MenuList), findsNothing);

    await _open(tester);
    await tester.ensureVisible(find.text('ไทย'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ไทย'));
    await tester.pumpAndSettle();
    expect(controller.value.captionTrack, thaiTrack);

    await _open(tester);
    await tester.ensureVisible(find.text('Off'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    expect(controller.value.captionTrack, isNull);
  });

  testWidgets('the app’s own speeds replace the list', (tester) async {
    await _pump(tester, readyVideo(), speeds: const [1, 3]);
    await _open(tester);

    expect(find.text('3'), findsOneWidget);
    expect(find.text('1.5'), findsNothing);
  });

  testWidgets('with nothing to set the button is gone and the others stay', (
    tester,
  ) async {
    await _pump(tester, readyVideo(), speeds: const [1], tracks: false);

    expect(button('Settings'), findsNothing);
    expect(button('Play'), findsOneWidget);
    expect(button('Mute'), findsOneWidget);
  });

  test('one speed and no track is nothing to set; a second of either is', () {
    expect(hasVideoSettings(tracks: const [], speeds: const [1]), isFalse);
    expect(hasVideoSettings(tracks: const [], speeds: const []), isFalse);
    expect(hasVideoSettings(tracks: const [], speeds: const [1, 2]), isTrue);
    expect(
      hasVideoSettings(tracks: const [englishTrack], speeds: const [1]),
      isTrue,
    );
  });

  testWidgets('one speed and one track still shows the button', (tester) async {
    await tester.pumpWidget(
      playerHost(
        video(
          readyVideo(),
          captionTracks: const [englishTrack],
          speeds: const [1],
          size: WidgetSize.large,
        ),
        width: 480,
      ),
    );
    await _open(tester);

    expect(find.text('English'), findsOneWidget);
    expect(find.text('Speed'), findsNothing);
  });

  testWidgets('a current speed that is not in the app’s list throws nothing', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = readyVideo();
    controller.value = controller.value.copyWith(speed: 1.75);
    await _pump(tester, controller, speeds: const [1, 2], tracks: false);
    await _open(tester);

    expect(tester.takeException(), isNull);
    expect(_radios(tester), {'Normal': false, '2': false});
    semantics.dispose();
  });

  testWidgets('the menu follows a speed set from elsewhere', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = readyVideo();
    await _pump(tester, controller, speeds: const [1, 2], tracks: false);
    await _open(tester);

    await controller.setSpeed(2);
    await tester.pumpAndSettle();

    expect(_radios(tester), {'Normal': false, '2': true});
    semantics.dispose();
  });

  testWidgets('the open menu holds the controls', (tester) async {
    final controller = readyVideo();
    controller.value = controller.value.copyWith(isPlaying: true);
    await _pump(tester, controller);
    await _open(tester);

    await tester.pump(_rest * 3);
    await tester.pumpAndSettle();
    expect(_isShown(tester), isTrue);

    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    await tester.pump(_rest);
    await tester.pumpAndSettle();
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a button that leaves with its menu open lets the controls go', (
    tester,
  ) async {
    final controller = readyVideo();
    controller.value = controller.value.copyWith(isPlaying: true);
    await _pump(tester, controller);
    await _open(tester);

    await _pump(tester, controller, speeds: const [1], tracks: false);
    await tester.pumpAndSettle();
    expect(find.byType(MenuList), findsNothing);
    await tester.pump(_rest);
    await tester.pumpAndSettle();

    expect(_isShown(tester), isFalse);
  });

  testWidgets('a swap closes the sheet after the build, so an app may rebuild '
      'on the pop', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final pops = ValueNotifier(0);
    addTearDown(pops.dispose);
    final observer = _OnPop(() => pops.value++);
    Widget app(FakeVideoPlaybackController controller) =>
        ValueListenableBuilder(
          valueListenable: pops,
          builder: (context, _, _) => MaterialApp(
            navigatorObservers: [observer],
            home: themedHost(
              Material(
                child: HitOnlyRegion(
                  child: video(controller, size: WidgetSize.large),
                ),
              ),
            ),
          ),
        );
    await tester.pumpWidget(app(readyVideo()));
    await _open(tester);

    await tester.pumpWidget(app(readyVideo()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(pops.value, 1);
    expect(find.byType(MenuList), findsNothing);
  });

  testWidgets('a swapped controller closes the menu', (tester) async {
    await _pump(tester, readyVideo());
    await _open(tester);
    expect(find.byType(MenuList), findsOneWidget);

    await _pump(tester, readyVideo());
    await tester.pumpAndSettle();

    expect(find.byType(MenuList), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a disposed controller closes the menu', (tester) async {
    final controller = readyVideo();
    await _pump(tester, controller);
    await _open(tester);

    controller.dispose();
    await tester.pumpAndSettle();

    expect(find.byType(MenuList), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone, a swapped controller closes the sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, readyVideo(), width: 390);
    await _open(tester);
    expect(find.byType(MenuList), findsOneWidget);

    await _pump(tester, readyVideo(), width: 390);
    await tester.pumpAndSettle();

    expect(find.byType(MenuList), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard and focus: Escape closes the menu and returns to the '
      'button', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = readyVideo();
    await _pump(tester, controller);
    final order = <String>[];
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      order.add(_focusLabel(tester));
    }
    expect(order, ['Play', 'Playback position', 'Mute', 'Settings']);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(MenuList), findsOneWidget);
    expect(find.text('Settings'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(MenuList), findsNothing);
    expect(_focusLabel(tester), 'Settings');
    semantics.dispose();
  });

  testWidgets('the open menu shows no name, and one Escape closes it', (
    tester,
  ) async {
    await _pump(tester, readyVideo());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(button('Settings')));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Settings'), findsOneWidget);
    await mouse.down(tester.getCenter(button('Settings')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.byType(MenuList), findsOneWidget);
    expect(find.text('Settings'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(MenuList), findsNothing);
  });

  testWidgets('the media keys leave the open menu alone', (tester) async {
    final controller = readyVideo();
    await _pump(tester, controller);
    await _open(tester);

    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.keyK,
      LogicalKeyboardKey.keyM,
      LogicalKeyboardKey.keyC,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    expect(controller.commands, isEmpty);
    expect(controller.value.captionTrack, isNull);
  });

  testWidgets('a disabled player’s settings button opens nothing', (
    tester,
  ) async {
    await _pump(tester, readyVideo(), disabled: true);
    await tester.tap(button('Settings'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(MenuList), findsNothing);
  });

  testWidgets('a narrow player drops volume first, then settings', (
    tester,
  ) async {
    final controller = readyVideo();
    for (final style in [
      StratumVideoPlayerStyle.faded,
      StratumVideoPlayerStyle.float,
    ]) {
      for (final size in [WidgetSize.large, WidgetSize.small]) {
        var hadVolume = true;
        var hadSettings = true;
        // A button that changes its size eases to it, so each walk is new.
        await tester.pumpWidget(const SizedBox());
        for (var width = 520; width >= 100; width--) {
          await tester.pumpWidget(
            playerHost(
              video(
                controller,
                style: style,
                size: size,
                captionTracks: const [englishTrack],
              ),
              width: width.toDouble(),
            ),
          );
          final volume = button('Mute').evaluate().isNotEmpty;
          final settings = button('Settings').evaluate().isNotEmpty;
          final why = '$style $size at $width';
          expect(tester.takeException(), isNull, reason: why);
          expect(volume && !hadVolume, isFalse, reason: why);
          expect(settings && !hadSettings, isFalse, reason: why);
          expect(volume && !settings, isFalse, reason: why);
          hadVolume = volume;
          hadSettings = settings;
          expect(button('Full screen'), findsOneWidget, reason: why);
          // While a control can still drop, the scrubber keeps its drawn
          // floor, which the small floating one has under its 24 px target.
          if (volume || settings || find.text('01:40').evaluate().isNotEmpty) {
            final track = tester.getSize(find.byKey(railKey)).width;
            final floor =
                style == StratumVideoPlayerStyle.float &&
                    size == WidgetSize.small
                ? 20
                : 24;
            expect(track, greaterThanOrEqualTo(floor), reason: why);
          }
        }
        expect(hadSettings, isFalse, reason: '$style $size');
      }
    }
  });

  testWidgets('mouse cursor: a hand over the settings button on the web', (
    tester,
  ) async {
    await _pump(tester, readyVideo());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(button('Settings')));
    await tester.pumpAndSettle();

    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      WidgetStateMouseCursor.adaptiveClickable.resolve({}),
    );
  });
}

class _OnPop extends NavigatorObserver {
  new(this.onPop);

  final VoidCallback onPop;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => onPop();
}

bool _isShown(WidgetTester tester) =>
    tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(
                of: find.byType(VideoPlayerControls),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity ==
    1;

String _focusLabel(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return '';
  return tester
      .getSemantics(find.byElementPredicate((e) => e == context))
      .label;
}
