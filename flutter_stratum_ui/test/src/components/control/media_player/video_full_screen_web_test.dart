@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show DialogRoute, GlobalKey, NavigatorState, SizedBox, Text;
import 'package:web/web.dart' as web;

import 'video_full_screen_host.dart';
import 'video_player_host.dart';

/// The page's own full screen calls, faked for one test.
class _FakeBrowser {
  new({this.refuses = false}) {
    final document = web.document as JSObject;
    final root = web.document.documentElement! as JSObject;
    final request = (() {
      requests++;
      if (refuses) return Future<void>.error('refused').toJS;
      _isFullScreen = true;
      return Future<void>.value().toJS;
    }).toJS;
    root['requestFullscreen'] = request;
    final exit = (() {
      exits++;
      _isFullScreen = false;
      return Future<void>.value().toJS;
    }).toJS;
    document['exitFullscreen'] = exit;
    (globalContext['Object']! as JSObject).callMethod<JSAny?>(
      'defineProperty'.toJS,
      document,
      'fullscreenElement'.toJS,
      JSObject()
        ..['configurable'] = true.toJS
        ..['get'] = (() => _isFullScreen ? root : null).toJS,
    );
    addTearDown(() {
      root.delete('requestFullscreen'.toJS);
      document
        ..delete('exitFullscreen'.toJS)
        ..delete('fullscreenElement'.toJS);
    });
  }

  final bool refuses;
  int requests = 0;
  int exits = 0;
  bool _isFullScreen = false;

  /// Takes the page out of full screen, as the browser's own key does.
  void leaveByOwnKey() {
    _isFullScreen = false;
    web.document.dispatchEvent(web.Event('fullscreenchange'));
  }

  /// Puts the page in full screen with no request of the player's.
  void enterByOther() => _isFullScreen = true;
}

/// Lets the browser answer, which fake time does not wait for.
Future<void> _answer(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the page asks the browser once, and leaving gives it back', (
    tester,
  ) async {
    final browser = _FakeBrowser();
    await tester.pumpWidget(fullScreenApp(video(readyVideo())));

    await enterFullScreen(tester);
    await _answer(tester);
    expect(browser.requests, 1);
    expect(browser.exits, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await _answer(tester);

    expect(browser.requests, 1);
    expect(browser.exits, 1);
  });

  testWidgets('a refusal leaves the route up and the clip playing', (
    tester,
  ) async {
    final browser = _FakeBrowser(refuses: true);
    final controller = readyVideo();
    controller.value = controller.value.copyWith(isPlaying: true);
    await tester.pumpWidget(fullScreenApp(video(controller)));

    await enterFullScreen(tester);
    await _answer(tester);
    browser.leaveByOwnKey();
    await _answer(tester);

    expect(exitButton, findsOneWidget);
    expect(controller.commands, isEmpty);
    expect(controller.value.isPlaying, isTrue);

    await tester.tap(exitButton);
    await tester.pumpAndSettle();
    expect(browser.exits, 0);
  });

  testWidgets('leaving by the browser’s own key closes the route', (
    tester,
  ) async {
    final browser = _FakeBrowser();
    await tester.pumpWidget(fullScreenApp(video(readyVideo())));
    await enterFullScreen(tester);
    await _answer(tester);

    browser.leaveByOwnKey();
    await _answer(tester);

    expect(exitButton, findsNothing);
    expect(enterButton, findsOneWidget);
    expect(browser.exits, 0);
  });

  testWidgets('a change that keeps full screen keeps the route', (
    tester,
  ) async {
    _FakeBrowser();
    await tester.pumpWidget(fullScreenApp(video(readyVideo())));
    await enterFullScreen(tester);
    await _answer(tester);

    web.document.dispatchEvent(web.Event('fullscreenchange'));
    await tester.pumpAndSettle();

    expect(exitButton, findsOneWidget);
  });

  testWidgets('a controller swap gives the browser’s full screen back', (
    tester,
  ) async {
    final browser = _FakeBrowser();
    await tester.pumpWidget(fullScreenApp(video(readyVideo())));
    await enterFullScreen(tester);
    await _answer(tester);

    await tester.pumpWidget(fullScreenApp(video(readyVideo())));
    await _answer(tester);

    expect(exitButton, findsNothing);
    expect(browser.exits, 1);
  });

  testWidgets('a route closed before the browser answers gives its full '
      'screen back', (tester) async {
    final browser = _FakeBrowser();
    await tester.pumpWidget(fullScreenApp(video(readyVideo())));
    await enterFullScreen(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await _answer(tester);

    expect(browser.exits, 1);
  });

  testWidgets('the browser’s own key takes full screen from under a dialog', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    final browser = _FakeBrowser();
    await tester.pumpWidget(
      fullScreenApp(video(readyVideo()), navigatorKey: navigator),
    );
    await enterFullScreen(tester);
    await _answer(tester);
    navigator.currentState!.push(
      DialogRoute<void>(
        context: navigator.currentContext!,
        builder: (_) => const Text('Over it'),
      ),
    );
    await tester.pumpAndSettle();

    browser.leaveByOwnKey();
    await _answer(tester);

    expect(find.text('Over it'), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.cornersIn), findsNothing);
  });

  testWidgets('the root navigator going gives the browser’s full screen '
      'back', (tester) async {
    final browser = _FakeBrowser();
    await tester.pumpWidget(fullScreenApp(video(readyVideo())));
    await enterFullScreen(tester);
    await _answer(tester);

    await tester.pumpWidget(const SizedBox());
    await _answer(tester);

    expect(browser.exits, 1);
  });

  testWidgets('a page already in full screen is left as it is', (tester) async {
    final browser = _FakeBrowser()..enterByOther();
    await tester.pumpWidget(fullScreenApp(video(readyVideo())));

    await enterFullScreen(tester);
    await _answer(tester);
    await tester.tap(exitButton);
    await tester.pumpAndSettle();

    expect(browser.requests, 0);
    expect(browser.exits, 0);
  });
}
