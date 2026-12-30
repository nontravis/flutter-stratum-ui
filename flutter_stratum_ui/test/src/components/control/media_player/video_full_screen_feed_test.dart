import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/system/system_style_fakes.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const _portrait = Size(400, 900);
const _landscape = Size(900, 400);
const _row = 8;

final TargetPlatformVariant _android = TargetPlatformVariant.only(
  TargetPlatform.android,
);

/// A row of a feed that makes its own controller and disposes of it.
class _OwnRow extends StatefulWidget {
  const new({required this.log});

  final List<String> log;

  @override
  State<_OwnRow> createState() => _OwnRowState();
}

class _OwnRowState extends State<_OwnRow> {
  final controller = FakeVideoPlaybackController()
    ..wasPlayedBefore = true
    ..value = readyVideo().value.copyWith(isPlaying: true)
    ..pictureSize = const Size(1920, 1080);

  @override
  void initState() {
    super.initState();
    widget.log.add('make');
  }

  @override
  void dispose() {
    widget.log.add('dispose');
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => video(controller);
}

/// A phone's feed, whose rows take their height from the width, with the
/// player's row in view.
Future<void> _pumpFeed(
  WidgetTester tester,
  List<String> log, {
  ValueNotifier<bool>? isListed,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _portrait;
  addTearDown(tester.view.reset);
  final scroll = ScrollController(initialScrollOffset: _row * 300 - 200);
  addTearDown(scroll.dispose);
  final listed = isListed ?? ValueNotifier(true);
  if (isListed == null) addTearDown(listed.dispose);
  await tester.pumpWidget(
    systemStyleApp(
      home: Material(
        child: HitOnlyRegion(
          child: ValueListenableBuilder(
            valueListenable: listed,
            builder: (_, isThere, _) => isThere
                ? ListView.builder(
                    controller: scroll,
                    itemCount: 30,
                    itemBuilder: (_, index) => index == _row
                        ? _OwnRow(log: log)
                        : const AspectRatio(
                            aspectRatio: 4 / 3,
                            child: Placeholder(),
                          ),
                  )
                : const SizedBox(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

_OwnRowState _state(WidgetTester tester) =>
    tester.state(find.byType(_OwnRow, skipOffstage: false));

Future<void> _turn(WidgetTester tester, Size window, int afterMs) async {
  await tester.pump(Duration(milliseconds: afterMs));
  tester.view.physicalSize = window;
  await tester.pumpAndSettle();
}

void main() {
  for (final enterTurn in [40, 150, 5000]) {
    for (final backTurn in [150, 5000]) {
      testWidgets('a turn $enterTurn ms in and one back $backTurn ms after '
          'leaving keep the row, its controller, and the focus', (
        tester,
      ) async {
        final log = <String>[];
        await _pumpFeed(tester, log);
        final row = _state(tester);
        final controller = row.controller;

        // By keyboard, so the focus is on the button when it opens.
        for (var i = 0; i < 8 && !_hasFocus(tester, enterButton); i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await _turn(tester, _landscape, enterTurn);
        expect(exitButton, findsOneWidget);
        controller.value = controller.value.copyWith(
          position: const Duration(seconds: 30),
        );
        await tester.binding.handlePopRoute();
        await tester.pump();
        await _turn(tester, _portrait, backTurn);

        expect(log, ['make']);
        expect(_state(tester), same(row));
        expect(row.controller, same(controller));
        expect(controller.value.position, const Duration(seconds: 30));
        expect(controller.value.isPlaying, isTrue);
        expect(controller.commands, isEmpty);
        expect(enterButton, findsOneWidget);
        expect(_hasFocus(tester, enterButton), isTrue);
      }, variant: _android);
    }
  }

  testWidgets('a phone that never turns back lets the row go after 10 s', (
    tester,
  ) async {
    final log = <String>[];
    await _pumpFeed(tester, log);
    await tester.tap(enterButton);
    await tester.pump();
    await _turn(tester, _landscape, 40);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 9));
    expect(log, ['make']);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(log, ['make', 'dispose']);
  }, variant: _android);

  testWidgets('a window that never changed keeps no row', (tester) async {
    final log = <String>[];
    await _pumpFeed(tester, log);
    await enterFullScreen(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Scrolled far off, the row goes as any other does.
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();

    expect(log, ['make', 'dispose']);
  }, variant: _android);

  testWidgets('full screen opened again while the row waits keeps the first '
      'window and stops the old wait', (tester) async {
    // A shorter window keeps the row in view, so its button takes a tap.
    const short = Size(400, 700);
    final log = <String>[];
    await _pumpFeed(tester, log);
    await tester.tap(enterButton);
    await tester.pump();
    await _turn(tester, short, 40);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Paused, the bar stays for the second press.
    await _state(tester).controller.pause();
    await tester.pump(const Duration(seconds: 6));
    await enterFullScreen(tester);
    await _turn(tester, _landscape, 40);
    // Past the end of the first wait.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(exitButton, findsOneWidget);
    expect(log, ['make']);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // The window the second open saw is not the one waited for.
    await _turn(tester, short, 100);
    await _turn(tester, _landscape, 100);

    expect(log, ['make']);
    await _turn(tester, _portrait, 100);
    expect(enterButton, findsOneWidget);
  }, variant: _android);

  testWidgets('a phone turned back and forth inside full screen keeps it and '
      'the row', (tester) async {
    final log = <String>[];
    await _pumpFeed(tester, log);
    final row = _state(tester);
    await tester.tap(enterButton);
    await tester.pump();
    for (final window in [_landscape, _portrait, _landscape, _portrait]) {
      await _turn(tester, window, 40);
      expect(exitButton, findsOneWidget);
    }
    await _turn(tester, _landscape, 40);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await _turn(tester, _portrait, 40);

    expect(log, ['make']);
    expect(_state(tester), same(row));
    expect(enterButton, findsOneWidget);
  }, variant: _android);

  for (final leaves in [false, true]) {
    testWidgets(
      'a list removed ${leaves ? 'during the wait' : 'in full '
                'screen'} closes it and leaves nothing behind',
      (tester) async {
        final log = <String>[];
        final isListed = ValueNotifier(true);
        addTearDown(isListed.dispose);
        await _pumpFeed(tester, log, isListed: isListed);
        await tester.tap(enterButton);
        await tester.pump();
        await _turn(tester, _landscape, 40);
        if (leaves) {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }

        isListed.value = false;
        await tester.pumpAndSettle();

        expect(exitButton, findsNothing);
        expect(log, ['make', 'dispose']);
        expect(tester.takeException(), isNull);
        // The test itself fails on a timer left running.
      },
      variant: _android,
    );
  }
}

bool _hasFocus(WidgetTester tester, Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null || target.evaluate().isEmpty) return false;
  final element = tester.element(target);
  var isInside = focused == element;
  focused.visitAncestorElements((ancestor) {
    isInside = isInside || ancestor == element;
    return !isInside;
  });
  return isInside;
}
