import 'dart:async';
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui show Tristate;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerHoverEvent;
import 'package:flutter/semantics.dart'
    show CustomSemanticsAction, DebugSemanticsDumpOrder, SemanticsNode;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_overlay.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import '../media/fake_picture.dart';
import 'viewer_route.dart';

const _openerKey = Key('opener');

/// The clip source of a test that plays one.
const clipSource = MediaSource.asset('clip.mp4');

/// A factory with no engine that keeps each controller it made.
class FakePlaybackFactory implements MediaPlaybackFactory {
  final videos = <FakeVideoPlaybackController>[];
  final sounds = <FakePlaybackController>[];

  /// Whether it cannot make a controller, as with no engine on the device.
  bool isBroken = false;

  /// How many times it was asked.
  int calls = 0;

  /// Readies each video before the viewer gets it.
  void Function(FakeVideoPlaybackController controller)? onVideo;

  List<MediaPlaybackController> get all => [...videos, ...sounds];

  @override
  VideoPlaybackController createVideo(MediaSource source) {
    _ask();
    final controller = FakeVideoPlaybackController(source: source);
    onVideo?.call(controller);
    videos.add(controller);
    return controller;
  }

  @override
  MediaPlaybackController createAudio(MediaSource source) {
    _ask();
    final controller = FakePlaybackController(source: source);
    sounds.add(controller);
    return controller;
  }

  void _ask() {
    calls++;
    if (isBroken) throw StateError('no engine');
  }
}

/// A loader that counts its runs, each held until the test ends it.
class ClipLoader {
  final runs = <Completer<Uint8List>>[];

  Future<Uint8List> call(ValueChanged<double> onProgress) {
    final run = Completer<Uint8List>();
    runs.add(run);
    return run.future;
  }

  MediaViewerFile file({String name = 'a.mp4', int? byteSize}) =>
      MediaViewerFile.load(call, name: name, byteSize: byteSize);
}

/// A decoded picture that shows at once.
Future<ReadyPicture> readyPicture(WidgetTester tester) async =>
    ReadyPicture(await pictureOf(tester, width: 64, height: 48));

/// Opens the viewer on [items] from a small opener that shares [openerTag], in
/// an app drawn at [appScale] from its top left corner.
Future<void> openClips(
  WidgetTester tester,
  List<MediaViewerItem> items, {
  MediaPlaybackFactory? factory,
  int initialIndex = 0,
  bool startFirstClip = false,
  MediaPlayerLabels? playerLabels,
  List<MediaViewerAction> actions = const [],
  Object? openerTag,
  ImageProvider? openerPicture,
  Size window = const Size(800, 844),
  EdgeInsets insets = EdgeInsets.zero,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  double appScale = 1,
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  bool settle = true,
}) async {
  tester.view.physicalSize = window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: insets,
          viewPadding: insets,
          textScaler: TextScaler.linear(textScale),
        ),
        child: StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: mode,
          highContrast: highContrast,
          child: Directionality(
            textDirection: direction,
            child: Transform.scale(
              scale: appScale,
              alignment: Alignment.topLeft,
              child: StratumToastHost(child: child!),
            ),
          ),
        ),
      ),
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox.square(
          key: _openerKey,
          dimension: 60,
          child: openerTag == null
              ? null
              : SharedElement(
                  tag: openerTag,
                  borderRadius: BorderRadius.zero,
                  fit: BoxFit.cover,
                  child: Image(image: openerPicture!, fit: BoxFit.cover),
                ),
        ),
      ),
    ),
  );
  unawaited(
    showMediaViewer(
      tester.element(find.byKey(_openerKey)),
      items: items,
      initialIndex: initialIndex,
      playbackFactory: factory,
      startFirstClip: startFirstClip,
      playerLabels: playerLabels,
      actions: actions,
    ),
  );
  await tester.pump();
  if (settle) await settleClips(tester);
}

/// Shows a viewer of one page whose app rebuilds it with each new [factory].
Future<void> embedClips(
  WidgetTester tester,
  List<MediaViewerItem> items,
  ValueListenable<MediaPlaybackFactory?> factory,
) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      onGenerateRoute: (_) => viewerRoute(
        (_) => ValueListenableBuilder(
          valueListenable: factory,
          builder: (context, factory, _) =>
              MediaViewer(items: items, playbackFactory: factory),
        ),
      ),
    ),
  );
  await settleClips(tester);
}

/// Runs [body] and returns the errors it reported.
Future<List<FlutterErrorDetails>> reportsOf(
  Future<void> Function() body,
) async {
  final reports = <FlutterErrorDetails>[];
  final report = FlutterError.onError;
  FlutterError.onError = reports.add;
  try {
    await body();
  } finally {
    FlutterError.onError = report;
  }
  return reports;
}

/// Runs the viewer's own motion to its end; a spinner never settles.
Future<void> settleClips(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

MediaViewerState viewerOf(WidgetTester tester) =>
    tester.state<MediaViewerState>(find.byType(MediaViewer));

/// Pages by the viewer's own button.
Future<void> pageBy(WidgetTester tester, String button) async {
  await tapSide(tester, iconButton(button));
  await settleClips(tester);
}

/// Presses a side [button], which stays off the picture for a finger until a
/// mouse moves over the viewer.
Future<void> tapSide(WidgetTester tester, Finder button) async {
  await showSides(tester, button);
  await tester.tap(button);
}

/// Shows the side buttons by a move of a mouse of its own onto [button].
Future<void> showSides(WidgetTester tester, Finder button) async {
  await tester.sendEventToBinding(
    PointerHoverEvent(
      device: 9,
      kind: PointerDeviceKind.mouse,
      position: tester.getCenter(button),
    ),
  );
  await tester.pump();
}

Finder iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is IconButtonFrame && widget.semanticLabel == label,
);

Finder pageAt(int position) => find.byWidgetPredicate(
  (widget) => widget is MediaViewerPage && widget.position == position,
);

/// Presses the badge in the middle of the picture.
Future<void> pressBadge(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(find.byType(MediaViewer)));
  await settleClips(tester);
}

/// Plays [video] on past its start, as an engine that runs does.
Future<void> moveOn(
  WidgetTester tester,
  FakeVideoPlaybackController video, {
  Duration to = const Duration(seconds: 1),
}) async {
  video.value = video.value.copyWith(
    duration: const Duration(seconds: 60),
    position: to,
  );
  await settleClips(tester);
}

/// Opens the viewer on [items] and plays the video in view past its start.
Future<FakeVideoPlaybackController> openPlaying(
  WidgetTester tester,
  FakePlaybackFactory factory,
  List<MediaViewerItem> items, {
  int initialIndex = 0,
  Size window = const Size(800, 844),
  TextDirection direction = TextDirection.ltr,
}) async {
  await openClips(
    tester,
    items,
    factory: factory,
    initialIndex: initialIndex,
    window: window,
    direction: direction,
  );
  await pressBadge(tester);
  final video = factory.videos.single;
  await moveOn(tester, video);
  return video;
}

/// Whether the viewer's chrome shows.
bool isChromeShown(WidgetTester tester) => tester
    .widget<MediaViewerStatusBar>(find.byType(MediaViewerStatusBar))
    .visibility
    .isShown;

/// Whether the control bar of the video in view shows.
bool isBarShown(WidgetTester tester) => tester
    .widget<VideoControlsOverlay>(find.byType(VideoControlsOverlay))
    .visibility
    .isShown;

/// Expects the chrome and the bar of the video in view both shown, or both
/// hidden.
void expectBoth(WidgetTester tester, {required bool shown, String? reason}) =>
    expect(
      (isChromeShown(tester), isBarShown(tester)),
      (shown, shown),
      reason: '(chrome, bar) ${reason ?? ''}',
    );

/// The names of the screen-reader actions on the node labelled [label].
List<String> actionsOf(WidgetTester tester, String label) {
  final ids =
      nodeOf(tester, label).getSemanticsData().customSemanticsActionIds ??
      const <int>[];
  return [for (final id in ids) CustomSemanticsAction.getAction(id)!.label!];
}

/// The one node labelled exactly [label], a thumbnail of the strip left out.
SemanticsNode nodeOf(WidgetTester tester, String label) =>
    nodesNamed(tester, label).single;

/// The nodes labelled exactly [label], but no thumbnail of the strip, which
/// has the name of its item too.
List<SemanticsNode> nodesNamed(WidgetTester tester, String label) => [
  for (final node in nodesOf(tester))
    if (node.label == label && !_isThumbnail(node)) node,
];

bool _isThumbnail(SemanticsNode node) =>
    node.getSemanticsData().flagsCollection.isSelected != ui.Tristate.none;

/// Every node, in the order a screen reader goes through them.
List<SemanticsNode> nodesOf(WidgetTester tester) {
  final root = tester
      .binding
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    nodes.add(node);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(visit);
  }

  visit(root);
  return nodes;
}

/// Expects the focus on the item in view, never on a control that is gone or
/// a button of the viewer.
void expectItemFocused() {
  final holder = FocusManager.instance.primaryFocus!;
  expect(holder, isNot(isA<FocusScopeNode>()));
  expect(
    find.descendant(
      of: find.byElementPredicate((element) => element == holder.context),
      matching: find.byType(MediaViewerPager),
    ),
    findsOneWidget,
    reason: 'the focus is on $holder',
  );
}
