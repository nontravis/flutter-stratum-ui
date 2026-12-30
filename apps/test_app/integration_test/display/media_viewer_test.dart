// Proves, on every engine, that the open media viewer is one route that scopes
// and names itself `Media viewer`, hides the page behind it from the semantics
// tree, and keeps Tab inside it; that a file page and the cannot-preview card
// read their names; that a text file and the pages of a document read theirs, and
// the end of a load is said once; that a ready action ends in its Toast; and that the delete
// prompt takes focus on Cancel over the viewer and removes the item; and that a
// video and a sound play in place on the ready factory's engine, which is let
// go as the viewer pages away. What the operating system's accessibility tree
// and a screen reader then do with that is out of reach of Dart, so the e2e leg
// owns it.
//
//   flutter test integration_test/display/media_viewer_test.dart -d <device>
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/display/media_viewer_test.dart \
//     -d web-server --browser-name=chrome
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/display/media_viewer.dart';

import '../common/support/physical_key.dart';
import '../common/support/pump_until.dart';

/// More Tab presses than one cycle of the viewer's controls, so a leak shows.
const _tabs = 24;

/// The chrome buttons in the order Tab walks them; the thumbnails follow.
const _chromeOrder = ['Close', 'Zoom out', 'Zoom in', 'Previous', 'Next'];

/// The ready factory, keeping each controller it makes so the leg can read it.
class _RecordingFactory implements MediaPlaybackFactory {
  static const _ready = MediaFilePlaybackFactory();

  final made = <MediaPlaybackController>[];

  @override
  VideoPlaybackController createVideo(MediaSource source) {
    final controller = _ready.createVideo(source);
    made.add(controller);
    return controller;
  }

  @override
  MediaPlaybackController createAudio(MediaSource source) {
    final controller = _ready.createAudio(source);
    made.add(controller);
    return controller;
  }
}

/// The thumbnail of the item named [name], the way a finger reaches another
/// item without a swipe; the side buttons take no touch.
Finder _thumbnail(String name) => find.descendant(
  of: find.byType(MediaViewerStrip),
  matching: find.bySemanticsLabel(name),
);

/// Presses play on the clip in view and, once it has moved on, pages to the
/// item named [next]; proves that it plays, and that its controller goes with
/// the page.
Future<void> _playThenPageTo(
  WidgetTester tester,
  _RecordingFactory factory,
  String next,
) async {
  final count = factory.made.length;
  await tester.tap(find.bySemanticsLabel(RegExp(r'^Play(, |$)')).first);
  expect(
    await pumpUntil(tester, () => factory.made.length > count),
    isTrue,
    reason: 'no controller',
  );
  final controller = factory.made.last;
  var reached = Duration.zero;
  void follow() {
    final value = controller.value;
    if (value.isPlaying && value.position > reached) reached = value.position;
  }

  controller.addListener(follow);
  expect(
    await pumpUntil(tester, () => reached > const Duration(milliseconds: 500)),
    isTrue,
    reason: 'never moved on: ${controller.value}',
  );
  await tester.tap(_thumbnail(next));
  // A paused engine that is left behind is a leak too.
  expect(
    await pumpUntil(tester, () => controller.isDisposed),
    isTrue,
    reason: 'the page went and its controller stays: ${controller.value}',
  );
}

Widget _app(
  StratumThemeController controller, {
  MediaPlaybackFactory? factory,
}) => MaterialApp(
  builder: (context, child) => StratumThemeApplication.controlled(
    controller: controller,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: Material(
    child: factory == null
        ? const MediaViewerFixture()
        : MediaViewerFixture(playbackFactory: factory),
  ),
);

Future<void> _pumpFixture(
  WidgetTester tester, {
  MediaPlaybackFactory? factory,
}) async {
  final controller = await StratumThemeController.preload();
  addTearDown(controller.dispose);
  await tester.pumpWidget(_app(controller, factory: factory));
  await tester.pump();
}

Future<void> _openViewer(WidgetTester tester) async {
  await tester.tap(find.text(mediaViewerFixtureOpenLabel));
  await tester.pumpAndSettle();
}

Future<void> _openFiles(WidgetTester tester) async {
  await tester.tap(find.text(mediaViewerFixtureOpenFilesLabel));
  await tester.pumpAndSettle();
}

/// Collects what a screen reader is told from its creation on: the
/// announcements, and on Android the live regions.
class _Hearing {
  _Hearing(this._tester) {
    _listen();
  }

  final WidgetTester _tester;
  final _heard = <String>{};
  bool _isOver = false;

  /// Looks after every frame, since a live region stays for one alone.
  void _listen() => _tester.binding.addPostFrameCallback((_) {
    if (_isOver) return;
    final live = find.semantics.byPredicate(
      (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
    );
    _heard.addAll(live.evaluate().map((node) => node.label));
    _listen();
  });

  /// Pumps until [words] were told, for five seconds at most, and returns all
  /// that was.
  Future<Set<String>> until(String words) async {
    for (var frame = 0; frame < 300 && !_heard.contains(words); frame++) {
      await _tester.pump(const Duration(milliseconds: 16));
      _heard.addAll(_tester.takeAnnouncements().map((said) => said.message));
    }
    _isOver = true;
    return _heard;
  }
}

/// Whether the engine under test tells a screen reader anything.
bool _canHear(WidgetTester tester) =>
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ||
    MediaQuery.supportsAnnounceOf(
      tester.element(find.byType(StratumBackButton).first),
    );

/// Pumps past a press whose button spins, so nothing would settle.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 20; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// The chrome button under the focused control, or null for any other.
String? _focusedChrome() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null || !focus.hasPrimaryFocus) return null;
  for (final label in _chromeOrder) {
    final finder = find.bySemanticsLabel(label);
    if (finder.evaluate().isEmpty) continue;
    if (_rectOf(finder.first).inflate(1).contains(focus.rect.center)) {
      return label;
    }
  }
  return null;
}

Rect _rectOf(Finder finder) {
  final box = finder.evaluate().first.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the open viewer scopes and names the route, and the page '
      'behind it leaves the semantics tree', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    expect(find.bySemanticsLabel(mediaViewerFixtureOpenLabel), findsOneWidget);
    expect(
      find.bySemanticsLabel(mediaViewerFixturePageControlLabel),
      findsOneWidget,
    );
    await _openViewer(tester);

    final route = tester.getSemantics(find.bySemanticsLabel('Media viewer'));
    final flags = route.getSemanticsData().flagsCollection;
    expect(flags.scopesRoute, isTrue);
    expect(flags.namesRoute, isTrue);
    expect(find.semantics.byLabel(mediaViewerFixtureOpenLabel), findsNothing);
    expect(
      find.semantics.byLabel(mediaViewerFixturePageControlLabel),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Tab walks the viewer controls in order, wraps to Close, and '
      'never reaches the page behind it', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    await _openViewer(tester);
    final pageRoute = ModalRoute.of(
      tester.element(
        find.text(mediaViewerFixtureOpenLabel, skipOffstage: false),
      ),
    )!;
    expect(pageRoute.isCurrent, isFalse);

    // A phone's width draws no zoom buttons: their commands sit in More.
    final hasZoom = switch (tester
        .element(find.bySemanticsLabel('Close').first)
        .windowSize) {
      WindowSize.watch || WindowSize.mobile => false,
      WindowSize.tablet || WindowSize.desktop || WindowSize.bigDesktop => true,
    };
    final walked = <String>[?_focusedChrome()];
    var thumbnailsAfterNext = 0;
    for (var press = 0; press < _tabs; press++) {
      await tester.sendPhysicalKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus;
      expect(focus, isNotNull);
      final route = ModalRoute.of(focus!.context!)!;
      expect(
        route,
        isNot(same(pageRoute)),
        reason: 'Tab $press left the viewer',
      );
      expect(route.isCurrent, isTrue);
      final chrome = _focusedChrome();
      if (chrome == null) {
        if (walked.contains('Next')) thumbnailsAfterNext++;
      } else if (chrome == 'Close' && walked.contains('Next')) {
        break;
      } else {
        walked.add(chrome);
      }
    }

    final order = [
      for (final label in _chromeOrder)
        if (walked.contains(label)) label,
    ];
    expect(walked, order, reason: 'chrome buttons out of order');
    expect(walked, containsAll(['Close', if (hasZoom) 'Zoom in', 'Next']));
    expect(thumbnailsAfterNext, greaterThan(0), reason: 'no thumbnail focus');
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a file page and the cannot-preview card read their place and '
      'the name of the file', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    await _openFiles(tester);

    expect(find.bySemanticsLabel(RegExp('File 1 of 2')), findsWidgets);
    expect(
      find.semantics.byLabel(mediaViewerFixtureOpenFilesLabel),
      findsNothing,
    );
    await tester.tap(_thumbnail('File 2 of 2'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(RegExp('File 2 of 2')), findsWidgets);
    expect(
      find.bySemanticsLabel(RegExp(mediaViewerFixtureCardFile)),
      findsWidgets,
    );
    expect(find.text('Cannot preview'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a text file reads its words and a document its pages, and the '
      'end of the load is said', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    final hearing = _Hearing(tester);
    await tester.tap(find.text(mediaViewerFixtureOpenDocumentsLabel));
    final heard = await hearing.until('File 1 of 2');
    await tester.pumpAndSettle();

    if (_canHear(tester)) expect(heard, contains('File 1 of 2'));
    expect(find.bySemanticsLabel(mediaViewerFixtureText), findsOneWidget);
    await tester.tap(_thumbnail('File 2 of 2'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Page 1 of 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a video and a sound play in place, and each stops as the '
      'viewer pages away', (tester) async {
    final semantics = tester.ensureSemantics();
    final factory = _RecordingFactory();
    await _pumpFixture(tester, factory: factory);
    await tester.tap(find.text(mediaViewerFixtureOpenClipsLabel));
    await tester.pumpAndSettle();

    await _playThenPageTo(tester, factory, 'File 2 of 3');
    await _playThenPageTo(tester, factory, 'Last');

    expect(factory.made, [
      isA<VideoFileController>(),
      isA<AudioFileController>(),
    ]);
    expect(find.bySemanticsLabel('Last'), findsWidgets);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a ready action runs from its button and ends in its Toast', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    await _openFiles(tester);

    await tester.tap(find.bySemanticsLabel(mediaViewerFixtureKeepLabel).first);

    // Looked for after each frame, since the Toast closes itself.
    final kept = find.text(mediaViewerFixtureKeptText);
    expect(await pumpUntil(tester, () => kept.evaluate().isNotEmpty), isTrue);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('the delete prompt hides the viewer from the semantics tree, '
      'takes focus on Cancel, and removes the item once confirmed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpFixture(tester);
    await _openFiles(tester);
    await tester.tap(find.bySemanticsLabel('Delete').first);
    await _pumpFrames(tester);

    expect(find.text('Delete this item?'), findsOneWidget);
    expect(find.semantics.byLabel(mediaViewerFixtureKeepLabel), findsNothing);
    final focus = FocusManager.instance.primaryFocus!;
    expect(
      _rectOf(find.text('Cancel')).inflate(24).contains(focus.rect.center),
      isTrue,
      reason: 'focus is on $focus',
    );
    final hearing = _Hearing(tester);
    await tester.tap(find.widgetWithText(StratumButton, 'Delete'));
    final heard = await hearing.until('1 of 1');
    await tester.pumpAndSettle();
    if (_canHear(tester)) expect(heard, contains('1 of 1'));

    expect(find.text('Delete this item?'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('File 1 of 1')), findsWidgets);
    expect(
      find.bySemanticsLabel(RegExp(mediaViewerFixtureCardFile)),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
