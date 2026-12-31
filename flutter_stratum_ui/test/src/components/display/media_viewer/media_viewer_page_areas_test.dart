import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/toast_surface.dart';
import '../media/fake_picture.dart';
import 'media_viewer_clip_host.dart';

const Size _phone = Size(390, 844);
const Size _landscapePhone = Size(844, 390);
const double _pageFooterHeight = 100;
const Duration _frame = Duration(milliseconds: 16);
final Duration _normal = fakeTheme.animation.normal.duration!;
const _sound = MediaViewerFile.path('/files/a.mp3', name: 'a.mp3');

/// The bottom group's band, the last one the viewer draws.
final Finder _bottomBand = find.byType(MediaViewerBand).last;

void main() {
  late ReadyPicture picture;

  MediaViewerItem image({String? caption}) =>
      MediaViewerItem.image(picture, caption: caption);

  /// Puts up a page with a footer under the Toast host.
  Future<void> pumpPage(
    WidgetTester tester, {
    Size window = _phone,
    bool reducesMotion = false,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reducesMotion),
          child: StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: StratumToastHost(child: child!),
          ),
        ),
        home: const PageLayout(
          body: Text('opener'),
          footer: SizedBox(height: _pageFooterHeight, child: Text('footer')),
        ),
      ),
    );
    await tester.pump();
  }

  /// Asks for the viewer and draws no frame of it yet.
  void openViewer(WidgetTester tester, List<MediaViewerItem> items) =>
      unawaited(
        showMediaViewer(tester.element(find.text('opener')), items: items),
      );

  /// Runs [duration] out in frames, short of a notice's own close.
  Future<void> run(WidgetTester tester, Duration duration) async {
    for (var past = Duration.zero; past < duration; past += _frame) {
      await tester.pump(_frame);
    }
  }

  void notify(
    BuildContext context, {
    StratumToastPlacement placement = const StratumToastPlacement.float(
      StratumToastCorner.bottomCenter,
    ),
  }) => context.showToast(message: 'Saved', placement: placement);

  Future<void> showNotice(WidgetTester tester) async {
    notify(tester.element(find.text('opener', skipOffstage: false)));
    await run(tester, _normal * 2);
  }

  Rect notice(WidgetTester tester) => tester.getRect(toastSurface('Saved'));

  /// The gap the host keeps under a notice.
  double gap(WidgetTester tester) =>
      tester.element(toastSurface('Saved')).theme.space.lg;

  Future<void> tapItem(WidgetTester tester) async {
    await tester.tapAt(const Offset(195, 350));
    await tester.pump(kDoubleTapTimeout);
    await tester.pump(_frame);
  }

  Future<void> openAndNotify(
    WidgetTester tester,
    List<MediaViewerItem> Function() items, {
    Size window = _phone,
    bool reducesMotion = false,
  }) async {
    await pumpPage(tester, window: window, reducesMotion: reducesMotion);
    openViewer(tester, items());
    await run(tester, _normal * 3);
    await showNotice(tester);
  }

  for (final (name, items) in <(String, List<MediaViewerItem> Function())>[
    ('strip', () => [image(), image()]),
    ('caption alone', () => [image(caption: 'A caption')]),
    ('caption over the strip', () => [image(caption: 'A caption'), image()]),
  ]) {
    testWidgets('a notice rests the page gap above the $name', (tester) async {
      await openAndNotify(tester, items);

      final area = tester.getRect(_bottomBand);
      expect(area.bottom, _phone.height);
      expect(notice(tester).bottom, closeTo(area.top - gap(tester), 1));
    });
  }

  testWidgets('a notice over an item with nothing at the bottom rests at the '
      'screen edge', (tester) async {
    await openAndNotify(tester, () => [image()]);

    expect(notice(tester).bottom, closeTo(_phone.height - gap(tester), 1));
  });

  testWidgets('a notice follows the caption of the item that comes into view', (
    tester,
  ) async {
    await openAndNotify(tester, () => [image(), image(caption: 'A caption')]);
    final before = notice(tester).bottom;

    tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
    await run(tester, _normal);

    final area = tester.getRect(_bottomBand);
    expect(notice(tester).bottom, lessThan(before));
    expect(notice(tester).bottom, closeTo(area.top - gap(tester), 1));
  });

  testWidgets('a notice drops once the controls have faded out, and clears '
      'them as they come back', (tester) async {
    await openAndNotify(tester, () => [image(), image()]);
    final clear = notice(tester).bottom;
    final edge = _phone.height - gap(tester);
    expect(clear, lessThan(edge));

    await tapItem(tester);
    expect(notice(tester).bottom, closeTo(clear, 1));
    await run(tester, _normal * 2);
    expect(notice(tester).bottom, closeTo(edge, 1));

    await tapItem(tester);
    await tester.pump(_frame);
    expect(notice(tester).bottom, closeTo(clear, 1));
    await run(tester, _normal * 2);
    expect(notice(tester).bottom, closeTo(clear, 1));
  });

  testWidgets('reduced motion: a notice drops and clears with the controls '
      'at once', (tester) async {
    await openAndNotify(tester, () => [image(), image()], reducesMotion: true);
    final clear = notice(tester).bottom;
    final edge = _phone.height - gap(tester);
    expect(clear, lessThan(edge));

    await tapItem(tester);
    await tester.pump(_frame);
    expect(notice(tester).bottom, closeTo(edge, 1));

    await tapItem(tester);
    await tester.pump(_frame);
    expect(notice(tester).bottom, closeTo(clear, 1));
  });

  testWidgets('a notice up while the viewer opens moves once, to its place '
      'above the strip', (tester) async {
    await pumpPage(tester);
    await showNotice(tester);
    openViewer(tester, [image(), image()]);

    final places = <double>{};
    for (var past = Duration.zero; past < _normal * 3; past += _frame) {
      await tester.pump(_frame);
      places.add(notice(tester).bottom.roundToDouble());
    }

    final area = tester.getRect(_bottomBand);
    final onPage = _phone.height - _pageFooterHeight - gap(tester);
    expect(places, {onPage, (area.top - gap(tester)).roundToDouble()});
  });

  testWidgets('a notice holds still while a drag pulls the item away', (
    tester,
  ) async {
    await openAndNotify(tester, () => [image(), image()]);
    final rest = notice(tester);

    final drag = await tester.startGesture(const Offset(195, 350));
    for (var step = 0; step < 6; step++) {
      await drag.moveBy(const Offset(0, 15));
      await tester.pump(_frame);
      expect(notice(tester), rest);
    }

    await drag.cancel();
    await run(tester, _normal * 2);
    expect(notice(tester), rest);
  });

  testWidgets('a notice up while the viewer closes moves once, to its place '
      'above the footer of the page under it', (tester) async {
    await openAndNotify(tester, () => [image(), image()]);
    final clear = notice(tester).bottom.roundToDouble();

    Navigator.of(tester.element(find.byType(MediaViewer))).pop();
    final places = <double>{};
    for (var past = Duration.zero; past < _normal * 3; past += _frame) {
      await tester.pump(_frame);
      places.add(notice(tester).bottom.roundToDouble());
    }

    expect(find.byType(MediaViewer), findsNothing);
    final onPage = _phone.height - _pageFooterHeight - gap(tester);
    expect(places.difference({clear}), {onPage});
    expect(notice(tester).bottom, closeTo(onPage, 1));
  });

  testWidgets('a dialog over the viewer leaves a notice at the screen edge, '
      'and its close brings the notice back above the strip', (tester) async {
    await openAndNotify(tester, () => [image(), image()]);
    final clear = notice(tester).bottom;
    expect(clear, lessThan(_phone.height - gap(tester)));
    final viewer = tester.element(find.byType(MediaViewer));

    showDialog<void>(context: viewer, builder: (_) => const Text('dialog'));
    await run(tester, _normal * 2);
    expect(notice(tester).bottom, closeTo(_phone.height - gap(tester), 1));

    Navigator.of(viewer).pop();
    await run(tester, _normal * 2);
    expect(notice(tester).bottom, closeTo(clear, 1));
  });

  testWidgets('a notice rests above the strip of a viewer opened from a modal, '
      'and at the screen edge under a modal the viewer opens', (tester) async {
    await pumpPage(tester);
    unawaited(
      showCenterModal<void>(
        tester.element(find.text('opener')),
        builder: (_) => const ModalLayout(body: Text('under')),
      ),
    );
    await run(tester, _normal * 2);
    unawaited(
      showMediaViewer(
        tester.element(find.text('under')),
        items: [image(), image()],
      ),
    );
    await run(tester, _normal * 3);
    await showNotice(tester);
    final clear = tester.getRect(_bottomBand).top - gap(tester);
    expect(notice(tester).bottom, closeTo(clear, 1));

    unawaited(
      showCenterModal<void>(
        tester.element(find.byType(MediaViewer)),
        builder: (_) => const ModalLayout(body: Text('over')),
      ),
    );
    await run(tester, _normal * 2);
    expect(notice(tester).bottom, closeTo(_phone.height - gap(tester), 1));
  });

  testWidgets('a notice up while a drag closes the viewer moves once, to its '
      'place above the footer of the page under it', (tester) async {
    await openAndNotify(tester, () => [image(), image()]);
    final clear = notice(tester).bottom.roundToDouble();
    final places = <double>[];
    Future<void> frame() async {
      await tester.pump(_frame);
      final place = notice(tester).bottom.roundToDouble();
      if (places.isEmpty || places.last != place) places.add(place);
    }

    final drag = await tester.startGesture(const Offset(195, 350));
    for (var step = 0; step < 12; step++) {
      await drag.moveBy(const Offset(0, 25));
      await frame();
    }
    await drag.up();
    for (var past = Duration.zero; past < _normal * 3; past += _frame) {
      await frame();
    }

    expect(find.byType(MediaViewer), findsNothing);
    final onPage = _phone.height - _pageFooterHeight - gap(tester);
    expect(places, [clear, onPage]);
  });

  testWidgets('a notice first shown while the viewer opens comes in as it does '
      'over the open viewer', (tester) async {
    Future<List<double>> entry() async {
      notify(tester.element(find.text('opener')));
      await tester.pump(_frame);
      final places = <double>[];
      for (var past = Duration.zero; past < _normal; past += _frame) {
        await tester.pump(_frame);
        places.add(notice(tester).bottom);
      }
      return places;
    }

    await pumpPage(tester);
    openViewer(tester, [image(), image()]);
    await run(tester, _normal ~/ 4);
    final whileOpening = await entry();
    await tester.pumpWidget(const SizedBox());

    await pumpPage(tester);
    openViewer(tester, [image(), image()]);
    await run(tester, _normal * 3);
    expect(whileOpening, await entry());
  });

  testWidgets('a notice drops as the app takes a viewer out of its page with '
      'no route change', (tester) async {
    await pumpPage(tester);
    final isShown = ValueNotifier(true);
    addTearDown(isShown.dispose);
    final viewer = MediaViewer(items: [image(), image()]);
    Navigator.of(tester.element(find.text('opener'))).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => ValueListenableBuilder(
          valueListenable: isShown,
          builder: (_, isShown, _) => isShown ? viewer : const SizedBox(),
        ),
      ),
    );
    await run(tester, _normal * 3);
    await showNotice(tester);
    final edge = _phone.height - gap(tester);
    expect(notice(tester).bottom, lessThan(edge - 1));

    isShown.value = false;
    await tester.pump();
    await tester.pump();
    expect(notice(tester).bottom, closeTo(edge, 1));
  });

  testWidgets('on a landscape phone a notice stays clear of the top bar and '
      'the strip', (tester) async {
    await openAndNotify(
      tester,
      () => [image(), image()],
      window: _landscapePhone,
    );

    final bar = tester.getRect(find.byType(MediaViewerTopBar));
    expect(notice(tester).top, greaterThanOrEqualTo(bar.bottom));
    expect(
      notice(tester).bottom,
      lessThanOrEqualTo(tester.getRect(_bottomBand).top),
    );
  });

  testWidgets('the viewer beside a side pane keeps a desktop notice within '
      'itself', (tester) async {
    const pane = 300.0;
    await pumpPage(tester, window: const Size(1400, 900));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: StratumToastHost(child: child!),
        ),
        home: Row(
          children: [
            const SizedBox(width: pane),
            Expanded(child: MediaViewer(items: [image(), image()])),
          ],
        ),
      ),
    );
    await run(tester, _normal);

    notify(
      tester.element(find.byType(MediaViewer)),
      placement: const StratumToastPlacement.float(
        StratumToastCorner.bottomStart,
      ),
    );
    await run(tester, _normal * 2);

    expect(notice(tester).left, closeTo(pane + gap(tester), 1));
  });

  group('over a video', () {
    const window = Size(800, 844);
    const onClip = Offset(400, 250);
    final bar = find.byType(VideoPlayerControls);
    late FakePlaybackFactory factory;
    setUp(() => factory = FakePlaybackFactory());

    /// Shows a notice that stays up past the rest of the controls.
    Future<void> notifyOver(WidgetTester tester) async {
      tester
          .element(find.byType(MediaViewer).last)
          .showToast(
            message: 'Saved',
            isBusy: true,
            placement: const StratumToastPlacement.float(
              StratumToastCorner.bottomCenter,
            ),
          );
      await settleClips(tester);
    }

    /// Plays the video in view past its start.
    Future<void> playClip(WidgetTester tester) async {
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
    }

    /// Each place the notice takes over 1 s of frames, in order.
    Future<List<double>> placesOf(WidgetTester tester) async {
      final places = <double>[];
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(_frame);
        final place = notice(tester).bottom.roundToDouble();
        if (places.isEmpty || places.last != place) places.add(place);
      }
      return places;
    }

    double above(WidgetTester tester, Finder part) =>
        (tester.getRect(part).top - gap(tester)).roundToDouble();

    for (final (name, hasStrip, insets) in <(String, bool, EdgeInsets)>[
      ('over the strip', true, EdgeInsets.zero),
      (
        'over the home indicator alone',
        false,
        const EdgeInsets.only(bottom: 34),
      ),
    ]) {
      testWidgets('a notice moves up once, above the control bar that comes '
          '$name', (tester) async {
        final poster = await readyPicture(tester);
        await openClips(
          tester,
          [
            MediaViewerItem.video(poster, source: clipSource),
            if (hasStrip) MediaViewerItem.image(poster),
          ],
          factory: factory,
          insets: insets,
        );
        await notifyOver(tester);
        final before = notice(tester).bottom.roundToDouble();

        await pressBadge(tester);
        factory.videos.single.value = factory.videos.single.value.copyWith(
          duration: const Duration(seconds: 60),
          position: const Duration(seconds: 1),
        );
        final places = await placesOf(tester);

        expect(places, [before, above(tester, bar)]);
      });
    }

    testWidgets('a notice takes the edge once the bar has hidden, and moves up '
        'once as it comes back', (tester) async {
      await openClips(tester, [
        MediaViewerItem.video(await readyPicture(tester), source: clipSource),
      ], factory: factory);
      await playClip(tester);
      await notifyOver(tester);
      final clear = above(tester, bar);
      final edge = (window.height - gap(tester)).roundToDouble();
      expect(notice(tester).bottom, closeTo(clear, 1));

      await tester.pump(const Duration(seconds: 3));
      await settleClips(tester);
      expect(isBarShown(tester), isFalse);
      expect(notice(tester).bottom, closeTo(edge, 1));

      await tester.tapAt(onClip);
      final places = await placesOf(tester);

      expect(places, [edge, clear]);
    });

    for (final (name, isNotedFirst, hasDialog) in <(String, bool, bool)>[
      ('over the first', true, false),
      ('from a dialog over the first', false, true),
    ]) {
      testWidgets('a second viewer opened $name closes with a notice up, which '
          'then clears the bar of the first', (tester) async {
        final poster = await readyPicture(tester);
        await openClips(tester, [
          MediaViewerItem.video(poster, source: clipSource),
        ], factory: factory);
        await playClip(tester);
        if (isNotedFirst) await notifyOver(tester);
        final first = tester.element(find.byType(MediaViewer));
        if (hasDialog) {
          unawaited(
            showCenterModal<void>(
              first,
              builder: (_) => const ModalLayout(body: Text('dialog')),
            ),
          );
          await settleClips(tester);
        }
        unawaited(
          showMediaViewer(
            hasDialog ? tester.element(find.text('dialog')) : first,
            items: [
              MediaViewerItem.image(poster),
              MediaViewerItem.image(poster),
            ],
          ),
        );
        await settleClips(tester);
        await settleClips(tester);
        // One more run either way, which the crash needs to show.
        isNotedFirst ? await settleClips(tester) : await notifyOver(tester);

        Navigator.of(tester.element(find.byType(MediaViewer).last)).pop();
        await settleClips(tester);
        if (hasDialog) {
          Navigator.of(tester.element(find.text('dialog'))).pop();
          await settleClips(tester);
        }

        expect(tester.takeException(), isNull);
        // The clip played on behind, so its controls may have hidden.
        await tester.pump(const Duration(seconds: 3));
        await settleClips(tester);
        await tester.tapAt(onClip);
        await settleClips(tester);
        expect(notice(tester).bottom, closeTo(above(tester, bar), 1));
      });
    }

    testWidgets('a notice rests above the failure bar of a video that does not '
        'load', (tester) async {
      factory.onVideo = (video) =>
          video.nextLoadFailure = const MediaPlaybackFailure(canRetry: true);
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.video(poster, source: clipSource),
        MediaViewerItem.image(poster),
      ], factory: factory);
      await notifyOver(tester);

      await pressBadge(tester);
      await settleClips(tester);

      expect(notice(tester).bottom, closeTo(above(tester, bar), 1));
    });

    testWidgets('a swipe to a picture gives the room of the control bar back', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.video(poster, source: clipSource),
        MediaViewerItem.image(poster),
      ], factory: factory);
      await playClip(tester);
      await notifyOver(tester);
      expect(notice(tester).bottom, closeTo(above(tester, bar), 1));

      await tester.fling(find.byType(MediaViewer), const Offset(-500, 0), 2000);
      await settleClips(tester);
      await settleClips(tester);

      expect(bar, findsNothing);
      expect(notice(tester).bottom, closeTo(above(tester, _bottomBand), 1));
    });
  });

  group('in a window 360 tall', () {
    const window = Size(740, 360);
    late FakePlaybackFactory factory;
    setUp(() => factory = FakePlaybackFactory());

    final items = <(String, String?, bool)>[
      ('alone', null, false),
      ('with a caption', 'A caption', false),
      ('with the strip', null, true),
      ('with both', 'A caption', true),
    ];
    const looks = <(String, double, double)>[
      ('at 100 % text', 1, 0),
      ('at 200 % text', 2, 0),
      ('over a 34 px inset', 1, 34),
    ];

    /// Expects the notice right above [control] where it fits under the top
    /// band, else right under that band, and inside the window.
    void expectRest(WidgetTester tester, Finder control) {
      final band = tester.getRect(
        find.ancestor(
          of: find.byType(MediaViewerTopBar),
          matching: find.byType(MediaViewerBand),
        ),
      );
      final rect = notice(tester);
      final above = tester.getRect(control).top - gap(tester) - rect.height;
      expect(rect.top, closeTo(math.max(above, band.bottom + gap(tester)), 1));
      expect(rect.top, greaterThanOrEqualTo(band.bottom));
      expect(rect.bottom, lessThanOrEqualTo(window.height));
    }

    void expectUnderTopBar(WidgetTester tester) {
      final band = tester.getRect(
        find.ancestor(
          of: find.byType(MediaViewerTopBar),
          matching: find.byType(MediaViewerBand),
        ),
      );
      final rect = notice(tester);
      expect(rect.top, closeTo(band.bottom + gap(tester), 1));
      expect(rect.bottom, lessThanOrEqualTo(window.height));
    }

    for (final (item, caption, hasStrip) in items) {
      for (final (look, scale, inset) in looks) {
        testWidgets('a notice over a video $item $look stays off the top bar', (
          tester,
        ) async {
          final poster = await readyPicture(tester);
          await openClips(
            tester,
            [
              MediaViewerItem.video(
                poster,
                source: clipSource,
                caption: caption,
              ),
              if (hasStrip) MediaViewerItem.image(poster),
            ],
            factory: factory,
            window: window,
            textScale: scale,
            insets: EdgeInsets.only(bottom: inset),
          );
          await pressBadge(tester);
          await moveOn(tester, factory.videos.single);
          tester
              .element(find.byType(MediaViewer))
              .showToast(
                message: 'Saved',
                isBusy: true,
                placement: const StratumToastPlacement.float(
                  StratumToastCorner.bottomCenter,
                ),
              );
          await settleClips(tester);

          expectRest(tester, find.byType(VideoPlayerControls));
        });

        testWidgets('a notice over a sound $item $look stays off the top bar', (
          tester,
        ) async {
          final poster = await readyPicture(tester);
          await openClips(
            tester,
            [
              MediaViewerItem.file(_sound, caption: caption),
              if (hasStrip) MediaViewerItem.image(poster),
            ],
            factory: factory,
            window: window,
            textScale: scale,
            insets: EdgeInsets.only(bottom: inset),
          );
          tester
              .element(find.byType(MediaViewer))
              .showToast(
                message: 'Saved',
                isBusy: true,
                placement: const StratumToastPlacement.float(
                  StratumToastCorner.bottomCenter,
                ),
              );
          await settleClips(tester);

          // The place above the footer lies over the player.
          expectUnderTopBar(tester);
        });
      }
    }
  });

  group('over a sound', () {
    const short = Size(740, 360);
    const wide = Size(1600, 360);
    late FakePlaybackFactory factory;
    setUp(() => factory = FakePlaybackFactory());
    final player = find.byType(StratumInlineAudioPlayer);

    /// A sound, then a picture where it [hasStrip], with a notice up over the
    /// sound.
    Future<void> openSound(
      WidgetTester tester, {
      Size window = _phone,
      String? caption,
      bool hasStrip = true,
      double appScale = 1,
      StratumToastPlacement placement = const StratumToastPlacement.float(
        StratumToastCorner.bottomCenter,
      ),
    }) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [
          MediaViewerItem.file(_sound, caption: caption),
          if (hasStrip) MediaViewerItem.image(poster),
        ],
        factory: factory,
        window: window,
        appScale: appScale,
      );
      tester
          .element(find.byType(MediaViewer))
          .showToast(message: 'Saved', isBusy: true, placement: placement);
      await settleClips(tester);
    }

    Rect topBand(WidgetTester tester) => tester.getRect(
      find.ancestor(
        of: find.byType(MediaViewerTopBar),
        matching: find.byType(MediaViewerBand),
      ),
    );

    for (final (size, window) in <(String, Size)>[
      ('tall', _phone),
      ('desktop', const Size(1280, 800)),
    ]) {
      for (final (item, caption, hasStrip) in <(String, String?, bool)>[
        ('alone', null, false),
        ('with a caption', 'A caption', false),
        ('with the strip', null, true),
        ('with both', 'A caption', true),
      ]) {
        testWidgets('in a $size window a notice over a sound $item rests above '
            'the footer, clear of the player below the middle', (tester) async {
          await openSound(
            tester,
            window: window,
            caption: caption,
            hasStrip: hasStrip,
          );

          final footer = caption != null || hasStrip
              ? tester.getRect(_bottomBand).top
              : window.height;
          expect(notice(tester).bottom, closeTo(footer - gap(tester), 0.01));
          expect(notice(tester).overlaps(tester.getRect(player)), isFalse);
        });
      }
    }

    testWidgets('a solid notice that would lie over the player rests right '
        'under the top bar', (tester) async {
      await openSound(
        tester,
        window: short,
        hasStrip: false,
        placement: const StratumToastPlacement.solid(StratumToastEdge.bottom),
      );

      expect(notice(tester).top, closeTo(topBand(tester).bottom, 1));
    });

    for (final scale in [0.5, 1.5]) {
      for (final (kind, window) in [('short', short), ('tall', _phone)]) {
        testWidgets(
          'in an app drawn at $scale times a notice in a $kind window '
          'keeps the place it has unscaled',
          (tester) async {
            await openSound(tester, window: window);
            final unscaled = notice(tester).top;
            await tester.pumpWidget(const SizedBox());

            await openSound(tester, window: window, appScale: scale);

            expect(notice(tester).top / scale, closeTo(unscaled, 0.01));
          },
        );
      }
    }

    testWidgets('a notice beside the player stays above the footer', (
      tester,
    ) async {
      await openSound(
        tester,
        window: wide,
        placement: const StratumToastPlacement.float(
          StratumToastCorner.bottomStart,
        ),
      );

      expect(
        notice(tester).bottom,
        closeTo(tester.getRect(_bottomBand).top - gap(tester), 1),
      );
      expect(notice(tester).bottom, greaterThan(tester.getRect(player).top));
    });

    testWidgets('with the controls hidden a notice that would lie over the '
        'player rests at the top of the window', (tester) async {
      await openSound(tester, window: short, hasStrip: false);

      await tester.tapAt(const Offset(30, 200));
      await settleClips(tester);

      expect(isChromeShown(tester), isFalse);
      expect(notice(tester).top, closeTo(gap(tester), 1));
    });

    testWidgets('a swipe to a picture stops keeping the player clear', (
      tester,
    ) async {
      await openSound(tester, window: short);
      expect(
        notice(tester).top,
        closeTo(topBand(tester).bottom + gap(tester), 1),
      );

      await tester.fling(find.byType(MediaViewer), const Offset(-500, 0), 2000);
      await settleClips(tester);
      await settleClips(tester);

      expect(player, findsNothing);
      expect(
        notice(tester).bottom,
        closeTo(tester.getRect(_bottomBand).top - gap(tester), 1),
      );
    });
  });

  testWidgets('a swipe of a finger builds no page and writes no area', (
    tester,
  ) async {
    await openAndNotify(tester, () => [image(), image(), image()]);
    final areas = PageAreasRegistry.controllerOf(
      tester.element(find.byType(MediaViewer)),
    )!;
    final drag = await tester.startGesture(const Offset(300, 350));
    await drag.moveBy(const Offset(-30, 0));
    await tester.pump(_frame);
    await drag.moveBy(const Offset(-10, 0));
    await tester.pump(_frame);

    var builds = 0;
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is MediaViewer || element.widget is MediaViewerPage) {
        builds++;
      }
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    final version = areas.version.value;
    for (var step = 0; step < 5; step++) {
      await drag.moveBy(const Offset(-10, 0));
      await tester.pump(_frame);
    }
    debugOnRebuildDirtyWidget = null;

    expect(builds, 0);
    expect(areas.version.value, version);
    await drag.up();
    await run(tester, _normal * 2);
  });
}
