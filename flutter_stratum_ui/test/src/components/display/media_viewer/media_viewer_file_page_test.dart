import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show ValueChanged, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _phone = Size(390, 844);
final GlobalKey _openerKey = GlobalKey();

void main() {
  late ReadyPicture picture;
  late MediaViewerFile bytes;

  setUp(() {
    bytes = MediaViewerFile.bytes(
      Uint8List(2048),
      name: 'report.pdf',
      mimeType: 'application/pdf',
      byteSize: 2048,
    );
  });

  /// A file whose loader waits on the returned completer, reporting progress
  /// through the captured callback.
  (MediaViewerFile, Completer<Uint8List>, List<ValueChanged<double>>) pending({
    String name = 'slide.pdf',
    List<int>? calls,
  }) {
    final completer = Completer<Uint8List>();
    final reports = <ValueChanged<double>>[];
    final file = MediaViewerFile.load((onProgress) {
      calls?.add(calls.length);
      reports.add(onProgress);
      return completer.future;
    }, name: name);
    return (file, completer, reports);
  }

  /// Opens the viewer on an image followed by [files] as file items.
  Future<void> open(
    WidgetTester tester,
    List<MediaViewerFile> files, {
    Size window = _phone,
    double textScale = 1,
    String? cannotPreviewLabel,
    String? retryLabel,
    TargetPlatform platform = TargetPlatform.macOS,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.reset();
    });
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: const [Locale('en'), Locale('th')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: [
          MediaViewerItem.image(picture),
          for (final file in files) MediaViewerItem.file(file),
        ],
        cannotPreviewLabel: cannotPreviewLabel,
        retryLabel: retryLabel,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Pages to the item at [index] and lets the page settle, without waiting
  /// on a spinner that never stops.
  Future<void> showItem(WidgetTester tester, int index) async {
    tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(index);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder retryButton() => find.byWidgetPredicate(
    (widget) => widget is StratumButton && widget.label == 'Retry',
  );

  group('load a file only when needed', () {
    testWidgets('a loader runs only when its page shows', (tester) async {
      final calls = <int>[];
      final (file, completer, _) = pending(calls: calls);
      await open(tester, [file]);
      expect(calls, isEmpty);

      await showItem(tester, 1);
      expect(calls, hasLength(1));
      completer.complete(Uint8List(0));
      await tester.pumpAndSettle();
    });

    testWidgets('a loading page shows a centered spinner, determinate with '
        'progress', (tester) async {
      final (file, completer, reports) = pending();
      await open(tester, [file]);
      await showItem(tester, 1);

      final spinner = find.byType(StratumSpinner);
      expect(spinner, findsOneWidget);
      expect(
        tester.widget<StratumSpinner>(spinner).type,
        StratumSpinnerType.indeterminate,
      );
      expect(tester.getCenter(spinner), _phone.center(Offset.zero));

      reports.single(0.4);
      await tester.pump();
      final determinate = tester.widget<StratumSpinner>(spinner);
      expect(determinate.type, StratumSpinnerType.progress);
      expect(determinate.value, 0.4);

      completer.complete(Uint8List(0));
      await tester.pumpAndSettle();
      expect(spinner, findsNothing);
    });

    testWidgets('a throwing loader falls back to the card with its failure '
        'reason and a Retry button', (tester) async {
      final file = MediaViewerFile.load(
        (_) async => throw StateError('no network'),
        name: 'slide.pdf',
      );
      await open(tester, [file]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('Bad state: no network'), findsOneWidget);
      expect(retryButton(), findsOneWidget);
      expect(find.byType(StratumSpinner), findsNothing);
    });

    testWidgets('Retry runs the loader again', (tester) async {
      var calls = 0;
      final file = MediaViewerFile.load((_) async {
        calls++;
        if (calls == 1) throw StateError('first try');
        return Uint8List(0);
      }, name: 'slide.pdf');
      await open(tester, [file]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      await tester.tap(retryButton());
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('Bad state: first try'), findsNothing);
      expect(retryButton(), findsNothing);
      expect(find.text('Cannot preview'), findsOneWidget);
    });

    testWidgets('a second view reuses the loaded file', (tester) async {
      final calls = <int>[];
      final (file, completer, _) = pending(calls: calls);
      await open(tester, [file]);
      await showItem(tester, 1);
      completer.complete(Uint8List(0));
      await tester.pumpAndSettle();

      await showItem(tester, 0);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(find.text('Cannot preview'), findsOneWidget);
    });

    testWidgets('a second view while the loader still runs joins that load', (
      tester,
    ) async {
      final calls = <int>[];
      final (file, completer, _) = pending(calls: calls);
      await open(tester, [file]);
      await showItem(tester, 1);
      await showItem(tester, 0);
      await showItem(tester, 1);

      completer.complete(Uint8List(0));
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(find.byType(StratumSpinner), findsNothing);
      expect(find.text('Cannot preview'), findsOneWidget);
    });

    testWidgets('Retry runs a loader that throws before it returns a future', (
      tester,
    ) async {
      var calls = 0;
      final file = MediaViewerFile.load((_) {
        calls++;
        if (calls == 1) throw StateError('first try');
        return Future.syncValue(Uint8List(0));
      }, name: 'slide.pdf');
      await open(tester, [file]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();
      expect(find.text('Bad state: first try'), findsOneWidget);

      await tester.tap(retryButton());
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(retryButton(), findsNothing);
    });

    test('releasing an item frees its bytes and loads it afresh', () async {
      final cache = MediaViewerFileCache();
      var calls = 0;
      final item = MediaViewerItem.file(
        MediaViewerFile.load((_) async {
          calls++;
          return Uint8List(1);
        }, name: 'a.bin'),
      );
      await cache.bytesOf(item);

      cache.release(item);

      expect(cache.stateOf(item).value, isA<MediaViewerFileIdle>());
      await cache.bytesOf(item);
      expect(calls, 2);
    });

    test(
      'the cache keys an item by identity and keeps what it loaded',
      () async {
        final cache = MediaViewerFileCache();
        var calls = 0;
        final file = MediaViewerFile.load((_) async {
          calls++;
          return Uint8List.fromList([1, 2]);
        }, name: 'a.bin');
        final item = MediaViewerItem.file(file);
        final twin = MediaViewerItem.file(file);

        expect(await cache.bytesOf(item), [1, 2]);
        expect(await cache.bytesOf(item), [1, 2]);
        expect(calls, 1);
        expect(cache.stateOf(item).value, isA<MediaViewerFileReady>());
        expect(cache.stateOf(twin).value, isA<MediaViewerFileIdle>());

        cache.dispose();
        expect(await cache.bytesOf(item), [1, 2]);
        expect(calls, 2);
      },
    );
  });

  group('show the cannot-preview card', () {
    testWidgets('a card shows the kind mark, name, and size with no Open with '
        'when none is listed', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, [bytes]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('report.pdf'), findsOneWidget);
      expect(find.text('2 KB'), findsOneWidget);
      expect(find.byType(FileMark), findsOneWidget);
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('Open with'), findsNothing);
      expect(retryButton(), findsNothing);
      expect(
        tester.getCenter(find.byType(FileMark)).dy,
        closeTo(tester.getCenter(find.text('report.pdf')).dy, 40),
      );
      final card = tester
          .getRect(find.byType(FileMark))
          .expandToInclude(tester.getRect(find.text('report.pdf')));
      expect(card.center.dx, closeTo(_phone.center(Offset.zero).dx, 1));
      expect(
        find.bySemanticsLabel(RegExp('report.pdf, .*2 KB')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('long card text wraps', (tester) async {
      final long = 'a long line of text ' * 6;
      final longName = '${'very-long-name ' * 6}.pdf';
      final file = MediaViewerFile.load(
        (_) async => throw StateError(long),
        name: longName,
        byteSize: 123456789012345,
      );
      await open(
        tester,
        [file],
        window: const Size(320, 640),
        textScale: 2,
        cannotPreviewLabel: long,
      );
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (final text in [long, 'Bad state: $long', longName, '123456.8 GB']) {
        final box = tester.renderObject<RenderParagraph>(find.text(text));
        expect(
          box.size.height,
          greaterThan(box.getMinIntrinsicHeight(double.infinity) * 1.5),
        );
      }
    });

    for (final (platform, side) in [
      (TargetPlatform.macOS, 44.0),
      (TargetPlatform.android, 48.0),
    ]) {
      testWidgets('the card buttons keep the chrome target size on '
          '$platform', (tester) async {
        final file = MediaViewerFile.load(
          (_) async => throw StateError('x'),
          name: 'slide.pdf',
        );
        await open(tester, [file], platform: platform);
        await showItem(tester, 1);
        await tester.pumpAndSettle();

        final target = find.ancestor(
          of: retryButton(),
          matching: find.byType(TapTargetPadding),
        );
        expect(tester.getSize(target).width, greaterThanOrEqualTo(side));
        expect(tester.getSize(target).height, greaterThanOrEqualTo(side));
      });
    }

    testWidgets('the cannot-preview and retry params win on screen and in '
        'semantics', (tester) async {
      final handle = tester.ensureSemantics();
      final file = MediaViewerFile.load(
        (_) async => throw StateError('x'),
        name: 'slide.pdf',
      );
      await open(
        tester,
        [file],
        cannotPreviewLabel: 'No preview here',
        retryLabel: 'Try again',
      );
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('No preview here'), findsOneWidget);
      expect(find.text('Cannot preview'), findsNothing);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.bySemanticsLabel('No preview here'), findsOneWidget);
      expect(find.bySemanticsLabel('Try again'), findsOneWidget);
      expect(find.bySemanticsLabel('Retry'), findsNothing);
      handle.dispose();
    });
  });
}
