import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/media_ground_pictures.dart';
import '../media/close_button_probe.dart';
import '../media/fake_picture.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// The least side a preview with a remove button is given, and a wide one.
const _widths = [48.0, 320.0];

StratumThemeData get _light => defaultThemeSet.light;

MediaViewerItem _file(String name) => MediaViewerItem.file(
  MediaViewerFile.bytes(Uint8List.fromList('x'.codeUnits), name: name),
);

Widget _preview(
  MediaViewerItem item, {
  double width = 320,
  bool loading = false,
  double? progress,
  String? fileName,
}) => SizedBox(
  width: width,
  child: StratumMediaPreview(
    item: item,
    loading: loading,
    progress: progress,
    fileName: fileName,
    onRemove: () {},
  ),
);

/// Draws [preview] from nothing and lets its button settle.
Future<void> _show(
  WidgetTester tester,
  Widget preview, {
  StratumThemeData? theme,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(themedHost(preview, theme: theme ?? _light));
  await settleCloseButton(tester);
}

/// The remove button draws the look of a preview with no picture.
void _expectOffPicture(WidgetTester tester) => expectCloseButtonColors(
  tester,
  fill: _light.color.button.shaded.normal,
  glyph: _light.color.icon.defaults.secondary,
);

int _readCount(WidgetTester tester) => tester
    .widget<MediaGroundPicture>(find.byType(MediaGroundPicture))
    .link
    .readCount;

void main() {
  testWidgets(
    'over a bright picture the remove button takes the faint look, over a '
    'dark one the strong look',
    (tester) async {
      for (final (color, tone) in [
        (_white, MediaTone.faint),
        (_black, MediaTone.strong),
      ]) {
        final picture = await coloredPicture(tester, color);
        for (final width in _widths) {
          for (final item in [
            MediaViewerItem.image(picture),
            MediaViewerItem.video(picture),
          ]) {
            await _show(tester, _preview(item, width: width));

            printOnFailure('$color, $width px, video ${item.isVideo}');
            expectCloseButtonTone(tester, tone, _light);
          }
        }
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('while the picture loads, and once it fails, the remove button '
      'is in the strong look', (tester) async {
    final bright = await coloredPicture(tester, _white);
    for (final (state, item) in [
      ('loading', MediaViewerItem.image(PendingPicture())),
      (
        'loading with a preview',
        MediaViewerItem.image(PendingPicture(), preview: bright),
      ),
      ('failed', const MediaViewerItem.image(BrokenPicture())),
      ('failed clip', const MediaViewerItem.video(BrokenPicture())),
    ]) {
      for (final preview in [
        _preview(item),
        // The read of an app's ground waits for as long as the shimmer runs.
        if (state != 'loading') inBrightGround(_preview(item)),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(themedHost(preview, theme: _light));
        printOnFailure(state);
        expectCloseButtonTone(tester, MediaTone.strong, _light);

        await settleCloseButton(tester);
        expectCloseButtonTone(tester, MediaTone.strong, _light);
      }
    }
  });

  testWidgets('a picture that arrives late gives the remove button its look', (
    tester,
  ) async {
    final bright = await coloredPicture(tester, _white);
    final picture = PendingPicture();
    await _show(tester, _preview(MediaViewerItem.image(picture)));
    expectCloseButtonTone(tester, MediaTone.strong, _light);

    picture.arrive(bright.image.clone());
    await tester.pumpAndSettle();
    await settleCloseButton(tester);

    expectCloseButtonTone(tester, MediaTone.faint, _light);
  });

  testWidgets('while the app works on the file the remove button is in the '
      'strong look, and takes the look of the picture after', (tester) async {
    final item = MediaViewerItem.image(await coloredPicture(tester, _white));
    await _show(tester, _preview(item));

    // A bar that stands still leaves the read nothing to wait for.
    for (final (loading, tone) in [
      (true, MediaTone.strong),
      (false, MediaTone.faint),
    ]) {
      await tester.pumpWidget(
        themedHost(
          _preview(item, loading: loading, progress: 0.4),
          theme: _light,
        ),
      );
      await tester.pumpAndSettle();
      await settleCloseButton(tester);

      expectCloseButtonTone(tester, tone, _light);
    }
  });

  testWidgets('with no picture the remove button keeps its own look', (
    tester,
  ) async {
    for (final name in ['report.pdf', 'song.mp3', 'notes.txt']) {
      for (final preview in [
        _preview(_file(name)),
        inBrightGround(_preview(_file(name))),
      ]) {
        await _show(tester, preview);

        printOnFailure(name);
        _expectOffPicture(tester);
      }
    }
  });

  testWidgets('a dark picture on a bright media ground gives the remove button '
      'the strong look', (tester) async {
    final dark = await coloredPicture(tester, _black);
    await _show(tester, inBrightGround(_preview(MediaViewerItem.image(dark))));

    expectCloseButtonTone(tester, MediaTone.strong, _light);
  });

  testWidgets('the fade of a name that reaches the remove button counts as '
      'part of the picture', (tester) async {
    // Black reads on this gray, and no longer under the fade.
    final gray = await coloredPicture(tester, const Color(0xFF909090));
    for (final (width, tone) in [
      (48.0, MediaTone.strong),
      (320.0, MediaTone.faint),
    ]) {
      final item = MediaViewerItem.image(gray);
      await _show(tester, _preview(item, width: width));
      expectCloseButtonTone(tester, MediaTone.faint, _light);

      await _show(tester, _preview(item, width: width, fileName: 'a.png'));
      printOnFailure('$width px');
      expectCloseButtonTone(tester, tone, _light);
    }
  });

  testWidgets('hover and press on the preview keep the look of the remove '
      'button', (tester) async {
    final item = MediaViewerItem.image(await coloredPicture(tester, _white));
    await _show(tester, _preview(item));
    expect(_readCount(tester), 1);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final middle = tester.getCenter(find.byType(StratumMediaPreview));
    for (final (tint, act) in [
      (_light.color.state.hover, () => mouse.moveTo(middle)),
      (_light.color.state.press, () => mouse.down(middle)),
    ]) {
      await act();
      await tester.pumpAndSettle();
      await settleCloseButton(tester);

      expect(
        find.byWidgetPredicate((box) => box is ColoredBox && box.color == tint),
        findsOneWidget,
      );
      expectCloseButtonTone(tester, MediaTone.faint, _light);
      expect(_readCount(tester), 1);
    }
    await mouse.cancel();
  });

  testWidgets('a preview with no remove button never reads its picture', (
    tester,
  ) async {
    final item = MediaViewerItem.image(await coloredPicture(tester, _white));
    await _show(
      tester,
      SizedBox(width: 320, child: StratumMediaPreview(item: item)),
    );

    expect(_readCount(tester), 0);
  });

  testWidgets('the remove button takes its look again once the viewer has '
      'closed', (tester) async {
    final item = MediaViewerItem.image(await coloredPicture(tester, _white));
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: Scaffold(body: Center(child: _preview(item))),
      ),
    );
    await settleCloseButton(tester);
    expectCloseButtonTone(tester, MediaTone.faint, _light);

    await tester.tapAt(tester.getCenter(find.byType(StratumMediaPreview)));
    await tester.pumpAndSettle();
    final viewer = find.byType(MediaViewer);
    expect(viewer, findsOneWidget);
    Navigator.of(tester.element(viewer)).pop();
    await tester.pumpAndSettle();
    expect(viewer, findsNothing);
    // Gone and back this fast, the picture counts as an animated one until it
    // held still.
    await outlastLastReading(tester);
    await settleCloseButton(tester);

    expectCloseButtonTone(tester, MediaTone.faint, _light);
  });

  testWidgets('keyboard and focus: over a picture the focused remove button '
      'shows two whole ring lines', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    final picture = await coloredPicture(tester, const Color(0xFFFF0000));
    // At the least side the button lies in the corner, its ring past the box.
    for (final width in _widths) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        themedHost(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: closeButtonPage(
                  _preview(MediaViewerItem.image(picture), width: width),
                ),
              ),
            ),
          ),
          theme: _light,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await expectTwoLineRing(tester, reason: '$width px');
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('contrast in every theme: the remove glyph holds 4.5:1 over a '
      'white, a black, and a half white, half black picture', (tester) async {
    final themes = [
      defaultThemeSet.light,
      defaultThemeSet.dark,
      defaultThemeSet.highContrastLight,
      defaultThemeSet.highContrastDark,
    ].nonNulls.toList();
    expect(themes, hasLength(4));
    // Where the middle of the button lies, as a share of the width.
    for (final (width, middle) in [(48.0, 0.75), (320.0, 0.925)]) {
      final pictures = {
        'white': await coloredPicture(tester, _white),
        'black': await coloredPicture(tester, _black),
        'half': await coloredPicture(
          tester,
          _white,
          right: _black,
          split: middle,
        ),
      };
      for (final (index, theme) in themes.indexed) {
        for (final MapEntry(key: name, value: picture) in pictures.entries) {
          await _show(
            tester,
            closeButtonPage(
              _preview(
                MediaViewerItem.video(picture),
                width: width,
                fileName: 'a.mp4',
              ),
            ),
            theme: theme,
          );

          await expectReadableGlyph(
            tester,
            reason: '$name, theme $index, $width px',
          );
        }
      }
    }
  });

  testWidgets('contrast and labels: over a picture the remove button is a '
      'labeled tap target', (tester) async {
    final handle = tester.ensureSemantics();
    final picture = await coloredPicture(tester, _white);
    await _show(tester, _preview(MediaViewerItem.image(picture)));

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(find.bySemanticsLabel(RegExp('^Remove')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('mouse cursor: over a picture the remove button shows the '
      'cursor a plain tap surface shows', (tester) async {
    final plain = await plainInkWellCursor(tester, themedHost);
    final picture = await coloredPicture(tester, _white);
    await tester.pumpWidget(
      themedHost(withCursorSentinel(_preview(MediaViewerItem.image(picture)))),
    );
    await settleCloseButton(tester);

    expect(
      await cursorAt(tester, tester.getCenter(find.byType(MediaCloseButton))),
      plain,
    );
  });
}
