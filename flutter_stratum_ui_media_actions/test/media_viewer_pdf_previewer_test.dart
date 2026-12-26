import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_page.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_pixels.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_previewer.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_source.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _phone = Size(390, 844);

/// A4, the shape of an unmeasured page.
const double _a4 = 595 / 842;

/// The main package's default theme, which the viewer reads.
final StratumThemeSet _themes = StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: File('../flutter_stratum_ui/assets/themes/default/theme.yaml')
          .readAsStringSync(),
    ),
  ),
);

/// One draw a page asked for.
class _Draw {
  new(this.index, this.full, this.part, this.held);

  final int index;
  final Size full;
  final Rect part;
  bool isCancelled = false;

  /// The pixels all pages held as it started, its own among them.
  final int held;

  int get pixels => (part.width * part.height).toInt();
}

/// A file of [pageCount] pages that draws at once, or once [gate] completes;
/// with [gatesFirst] false the first page never waits.
class _FakePdf implements MediaViewerPdfSource, MediaViewerPdfDocument {
  new({
    this.pageCount = 5,
    this.ratio = _a4,
    this.gate,
    this.gatesFirst = true,
    this.openGate,
    this.error,
  });

  @override
  final int pageCount;
  final double ratio;
  Completer<void>? gate;
  final bool gatesFirst;

  /// Holds each open until it completes; null opens at once.
  final Completer<void>? openGate;
  final Exception? error;

  /// The pixels all pages hold now.
  int Function() held = () => 0;

  /// Whether the pages draw at all.
  bool canDraw = true;

  final draws = <_Draw>[];
  final measured = <int>{};
  int opens = 0;
  int closes = 0;
  int cancels = 0;

  @override
  MediaViewerPdfOpening open(Uint8List bytes) {
    opens++;
    Future<MediaViewerPdfDocument> document() async {
      await openGate?.future;
      if (error case final error?) throw error;
      return this;
    }

    return MediaViewerPdfOpening(document: document(), cancel: () => cancels++);
  }

  @override
  double aspectRatioOf(int index) => measured.contains(index) ? ratio : _a4;

  @override
  bool isMeasured(int index) => measured.contains(index);

  @override
  Future<void> measure(List<int> indices) async => measured.addAll(indices);

  @override
  MediaViewerPdfDraw draw(int index, {required Size full, required Rect part}) {
    final draw = _Draw(index, full, part, held());
    draws.add(draw);
    Future<ui.Image?> image() async {
      if (index > 0 || gatesFirst) await gate?.future;
      if (draw.isCancelled || !canDraw) return null;
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawPaint(Paint()..color = const Color(0xFF00FF00));
      return recorder.endRecording().toImageSync(4, 4);
    }

    return MediaViewerPdfDraw(
      image: image(),
      cancel: () => draw.isCancelled = true,
    );
  }

  @override
  Future<void> close() async => closes++;
}

/// A file that opens, and whose every draw keeps the app's own engine queue
/// busy for good.
class _StallingPdf implements MediaViewerPdfSource, MediaViewerPdfDocument {
  final _engine = MediaViewerPdfEngine(kMediaViewerPdfTimeLimit);
  final _closed = Completer<void>();

  /// The widths of the draws the engine started.
  final started = <double>[];

  @override
  int get pageCount => 1;

  @override
  MediaViewerPdfOpening open(Uint8List bytes) => MediaViewerPdfOpening(
    document: _engine.run(() async => this),
    cancel: () {},
  );

  @override
  double aspectRatioOf(int index) => _a4;

  @override
  bool isMeasured(int index) => true;

  @override
  Future<void> measure(List<int> indices) =>
      _engine.runOnceFree<void>(() async {}, cancelled: _closed.future);

  @override
  MediaViewerPdfDraw draw(int index, {required Size full, required Rect part}) {
    final cancelled = Completer<void>();
    Future<ui.Image?> image() async {
      try {
        return await _engine.runOnceFree(() {
          started.add(part.width);
          return Completer<ui.Image?>().future;
        }, cancelled: cancelled.future);
      } on Object {
        return null;
      }
    }

    return MediaViewerPdfDraw(
      image: image(),
      cancel: () {
        if (!cancelled.isCompleted) cancelled.complete();
      },
    );
  }

  @override
  Future<void> close() async {
    if (!_closed.isCompleted) _closed.complete();
  }
}

void main() {
  late MediaViewerPdfPixels pixels;

  setUp(() => pixels = MediaViewerPdfPixels(16000000));

  Future<void> open(
    WidgetTester tester,
    MediaViewerPdfSource pdf, {
    Size window = _phone,
    double devicePixelRatio = 1,
    double textScale = 1,
    bool reducesMotion = false,
    bool hasNeighbor = false,
    int after = 0,
    bool settles = true,
    String Function(int page, int count)? pdfPageLabelBuilder,
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    if (pdf is _FakePdf) pdf.held = () => pixels.held;
    tester.view.physicalSize = window * devicePixelRatio;
    tester.view.devicePixelRatio = devicePixelRatio;
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reducesMotion,
          ),
          child: StratumThemeApplication(
            themes: _themes,
            themeMode: ThemeMode.light,
            child: child!,
          ),
        ),
        home: const SizedBox(),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byType(SizedBox)),
        items: [
          if (hasNeighbor)
            MediaViewerItem.file(
              MediaViewerFile.bytes(Uint8List(1), name: 'first.zip'),
            ),
          MediaViewerItem.file(
            MediaViewerFile.bytes(Uint8List(8), name: 'ticket.pdf'),
          ),
          for (var i = 0; i < after; i++)
            MediaViewerItem.file(
              MediaViewerFile.bytes(Uint8List(1), name: 'after $i.zip'),
            ),
        ],
        previewers: [MediaViewerPdfPreviewer.withSource(pdf, pixels: pixels)],
        pdfPageLabelBuilder: pdfPageLabelBuilder,
      ),
    );
    final isHeld =
        pdf is _FakePdf &&
        (pdf.openGate != null || (pdf.gate != null && pdf.gatesFirst));
    if (settles && !isHeld) {
      await tester.pumpAndSettle();
    } else {
      // The spinner of a file that opens or draws its first page never settles.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    debugDefaultTargetPlatformOverride = null;
  }

  Finder page(int index) => find.byWidgetPredicate(
    (widget) => widget is MediaViewerPdfPage && widget.index == index,
  );

  double top(WidgetTester tester, int index) =>
      tester.getTopLeft(page(index)).dy;

  /// Lets the view rest until the sharper draw is asked for and shown.
  Future<void> rest(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
  }

  Future<void> zoomKey(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  }

  Finder iconButton(IconData icon) =>
      find.widgetWithIcon(StratumIconButton, icon);

  /// Collects what the previewer reports instead of failing the test.
  List<FlutterErrorDetails> collectReports() {
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    return reported;
  }

  testWidgets('screen reader: each PDF page reads its page phrase', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester, _FakePdf());

    final first = find.semantics.byLabel('Page 1 of 5');
    expect(first, findsOne);
    expect(first.evaluate().single.flagsCollection.isImage, isTrue);
    expect(find.semantics.byLabel('Page 2 of 5'), findsOne);
    handle.dispose();
  });

  testWidgets('the PDF page label builder wins on screen and in semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(
      tester,
      _FakePdf(gate: Completer(), gatesFirst: false),
      pdfPageLabelBuilder: (page, count) => 'Sheet $page/$count',
    );

    // A page that has not drawn yet shows its phrase on the paper.
    expect(find.text('Sheet 2/5'), findsOneWidget);
    expect(find.semantics.byLabel('Sheet 1/5'), findsOne);
    expect(find.semantics.byLabel(RegExp('Page 1')), findsNothing);
    handle.dispose();
  });

  testWidgets('screen reader: one spinner turns and speaks from the open of a '
      'PDF until its first page has drawn, whose phrase nobody sees or hears '
      'before', (tester) async {
    final handle = tester.ensureSemantics();
    final opened = Completer<void>();
    final drawn = Completer<void>();
    final pdf = _FakePdf(openGate: opened, gate: drawn);
    await open(tester, pdf);
    final spinner = find.byType(StratumSpinner);
    final opening = tester.state(spinner);

    opened.complete();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(pdf.draws, isNotEmpty);
    expect(tester.state(spinner), same(opening));
    expect(find.semantics.byLabel(RegExp('Loading')), findsOne);
    expect(find.semantics.byLabel('Page 1 of 5'), findsNothing);
    expect(find.text('Page 1 of 5').hitTestable(), findsNothing);

    drawn.complete();
    await tester.pumpAndSettle();
    expect(spinner, findsNothing);
    expect(find.text('Page 1 of 5'), findsNothing);
    expect(find.semantics.byLabel('Page 1 of 5'), findsOne);
    handle.dispose();
  });

  testWidgets('a broken PDF falls back to the card with its failure reason, '
      'reported silently', (tester) async {
    final reports = collectReports();
    await open(
      tester,
      _FakePdf(error: const MediaViewerRefusal('secret path')),
    );

    expect(find.text('ticket.pdf'), findsOneWidget);
    expect(find.text('Cannot preview'), findsOneWidget);
    expect(find.text("The file couldn't be opened."), findsOneWidget);
    expect(find.textContaining('secret'), findsNothing);
    expect(reports.single.silent, isTrue);
  });

  testWidgets('a PDF engine that is missing is reported once', (tester) async {
    final reports = collectReports();
    await open(tester, _FakePdf(error: Exception('no PDFium')));

    expect(find.text('Cannot preview'), findsOneWidget);
    expect(reports.single.exception, isA<Exception>());
  });

  testWidgets('a PDF whose first page does not draw shows the card and '
      'closes', (tester) async {
    final reports = collectReports();
    final pdf = _FakePdf()..canDraw = false;
    await open(tester, pdf);

    expect(find.text('Cannot preview'), findsOneWidget);
    expect(pdf.closes, 1);
    expect(pixels.held, 0);
    expect(reports.single.exception, isStateError);
  });

  testWidgets('a vertical drag scrolls and past the top closes', (
    tester,
  ) async {
    await open(tester, _FakePdf());
    final resting = top(tester, 0);

    await tester.dragFrom(const Offset(150, 600), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(top(tester, 0), lessThan(resting - 150));

    await tester.dragFrom(const Offset(150, 300), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(top(tester, 0), closeTo(resting, 1));
    expect(find.byType(MediaViewerPdfPage), findsWidgets);

    await tester.dragFrom(const Offset(150, 300), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewerPdfPage), findsNothing);
  });

  testWidgets('a pinch zooms a PDF page', (tester) async {
    await open(tester, _FakePdf());
    final before = tester.getSize(page(0)).width;

    final one = await tester.startGesture(const Offset(180, 400));
    final two = await tester.startGesture(const Offset(210, 400), pointer: 9);
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await one.moveBy(const Offset(-10, 0));
      await two.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    await one.up();
    await two.up();
    await tester.pumpAndSettle();

    expect(tester.getRect(page(0)).width, greaterThan(before * 1.5));
  });

  testWidgets('pointer and drag: the zoom in button zooms a PDF page', (
    tester,
  ) async {
    await open(
      tester,
      _FakePdf(),
      window: const Size(1200, 900),
      platform: TargetPlatform.macOS,
    );
    final before = tester.getRect(page(0)).width;

    await tester.tap(iconButton(PhosphorIconsRegular.magnifyingGlassPlus));
    await tester.pumpAndSettle();

    expect(tester.getRect(page(0)).width, closeTo(before * 1.5, 1));
  });

  testWidgets('keyboard and focus: PageUp and PageDown step PDF pages, and Up '
      'and Down scroll them', (tester) async {
    await open(tester, _FakePdf());
    final resting = top(tester, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(top(tester, 1), closeTo(resting, 1));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(top(tester, 1), closeTo(resting - 64, 1));

    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.pumpAndSettle();
    expect(top(tester, 0), closeTo(resting, 1));
  });

  testWidgets('reduced motion: a page step lands in its first frame', (
    tester,
  ) async {
    await open(tester, _FakePdf(), reducesMotion: true);
    final resting = top(tester, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pump();

    expect(top(tester, 1), closeTo(resting, 1));
  });

  testWidgets(
    'text scale: the page phrase at twice the size fits a flat page',
    (tester) async {
      await open(
        tester,
        _FakePdf(gate: Completer(), gatesFirst: false, ratio: 40),
        textScale: 2,
      );

      expect(find.text('Page 2 of 5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('contrast and labels: the page phrase passes the text contrast '
      'guideline', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, _FakePdf(gate: Completer(), gatesFirst: false));

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  group('a file from a stranger', () {
    testWidgets('100,000 pages measure and draw only the ones near the '
        'screen', (tester) async {
      final pdf = _FakePdf(pageCount: 100000);
      await open(tester, pdf);

      expect(pdf.measured.length, lessThanOrEqualTo(32));
      expect({for (final draw in pdf.draws) draw.index}.length, lessThan(8));
    });

    for (final (name, ratio) in [
      ('huge both ways', 1.0),
      ('endlessly wide', 1e11),
      ('endlessly tall', 1e-11),
      ('wider than any number of pixels', 1e30),
      ('taller than any number of pixels', 1e-30),
      ('of no size', double.nan),
    ]) {
      testWidgets('pages $name draw within the pixels they share', (
        tester,
      ) async {
        final pdf = _FakePdf(pageCount: 100, ratio: ratio);
        await open(
          tester,
          pdf,
          window: const Size(2000, 1400),
          devicePixelRatio: 3,
        );
        await rest(tester);

        expect(pdf.draws, isNotEmpty);
        for (final draw in pdf.draws) {
          expect(draw.pixels, lessThanOrEqualTo(pixels.total ~/ 2));
          expect(draw.pixels, lessThanOrEqualTo(draw.held));
        }
        expect(pixels.held, lessThanOrEqualTo(pixels.total));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('pages that find no free pixels draw once some come free', (
      tester,
    ) async {
      pixels = MediaViewerPdfPixels(400000);
      final taken = pixels.take(400000, atLeast: 1)!;
      final pdf = _FakePdf();
      await open(tester, pdf, settles: false);
      expect(pdf.draws, isEmpty);
      expect(find.byType(StratumSpinner), findsOneWidget);

      pixels.giveBack(taken);
      await tester.pumpAndSettle();

      expect(find.byType(StratumSpinner), findsNothing);
      expect(find.text('Page 1 of 5'), findsNothing);
      expect(pixels.held, lessThanOrEqualTo(pixels.total));
    });

    testWidgets('a zoom draws the part in view at its own detail, and going '
        'back to 1x drops it', (tester) async {
      final pdf = _FakePdf();
      await open(tester, pdf);
      await rest(tester);
      final held = pixels.held;
      pdf.draws.clear();

      for (var i = 0; i < 4; i++) {
        await zoomKey(tester, LogicalKeyboardKey.equal);
      }
      await tester.pumpAndSettle();
      await rest(tester);

      expect(pdf.draws, isNotEmpty);
      for (final draw in pdf.draws) {
        expect(draw.full.width, closeTo(390 * 3, 2));
        expect(draw.pixels, lessThanOrEqualTo(391 * 845));
      }
      expect(pixels.held, greaterThan(held));

      await zoomKey(tester, LogicalKeyboardKey.digit0);
      await tester.pumpAndSettle();
      await rest(tester);
      expect(pixels.held, held);
    });

    for (final (name, isHeld) in [
      ('after the first part drew', false),
      ('while the first part still draws', true),
    ]) {
      testWidgets('a pan at a zoom $name draws the new part sharp, though both '
          'together pass the shared pixels', (tester) async {
        final pdf = _FakePdf();
        await open(
          tester,
          pdf,
          window: const Size(1440, 900),
          devicePixelRatio: 2,
          platform: TargetPlatform.macOS,
        );
        await rest(tester);
        if (isHeld) pdf.gate = Completer();
        for (var i = 0; i < 2; i++) {
          await zoomKey(tester, LogicalKeyboardKey.equal);
        }
        await tester.pumpAndSettle();
        await rest(tester);
        List<_Draw> sharp() => [
          for (final draw in pdf.draws)
            if (draw.part.size != draw.full) draw,
        ];
        final before = sharp();
        expect(before, isNotEmpty);
        expect(before.last.pixels, greaterThan(pixels.total - pixels.held));

        await tester.dragFrom(
          const Offset(720, 600),
          const Offset(0, -150),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        await rest(tester);
        pdf.gate?.complete();
        await tester.pumpAndSettle();

        final after = sharp().sublist(before.length);
        expect(after, isNotEmpty);
        expect(after.last.part, isNot(before.last.part));
        expect(pixels.held, lessThanOrEqualTo(pixels.total));
        // The whole page's picture stays under the sharp part throughout.
        expect(find.text('Page 1 of 5'), findsNothing);
      });
    }

    testWidgets('a page out of view gives its sharp pixels back, and draws '
        'sharp again in view', (tester) async {
      pixels = MediaViewerPdfPixels(400000);
      tester.view.physicalSize = _phone;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final pdf = _FakePdf()..measured.add(0);
      Future<void> show({required bool isInView}) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => StratumThemeApplication(
              themes: _themes,
              themeMode: ThemeMode.light,
              child: child!,
            ),
            home: MediaViewerPdfPage(
              document: pdf,
              index: 0,
              isInView: isInView,
              view: pixels,
              label: '',
              pixels: pixels,
              onDrawn: () {},
              onFailed: () {},
            ),
          ),
        );
        await tester.pump();
      }

      const inView = 400000 ~/ 4;
      await show(isInView: true);
      await rest(tester);
      expect(pixels.held, greaterThan(inView));

      await show(isInView: false);
      expect(pixels.held, lessThanOrEqualTo(inView));

      await show(isInView: true);
      await rest(tester);
      expect(pixels.held, greaterThan(inView));
    });

    testWidgets('a page scrolled away stops its draw', (tester) async {
      final pdf = _FakePdf(pageCount: 50, gate: Completer(), gatesFirst: false);
      await open(tester, pdf);
      final second = pdf.draws.firstWhere((draw) => draw.index == 1);

      for (var i = 0; i < 6; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pumpAndSettle();
      }

      expect(second.isCancelled, isTrue);
      pdf.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('the file closes and its pixels come free when the viewer '
        'closes', (tester) async {
      final pdf = _FakePdf();
      await open(tester, pdf);
      expect(pixels.held, isPositive);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(pdf.closes, 1);
      expect(pixels.held, 0);
    });

    testWidgets('the file closes once the reader pages past its neighbors', (
      tester,
    ) async {
      final pdf = _FakePdf();
      await open(tester, pdf, after: 3);
      expect(pixels.held, isPositive);

      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
      }

      expect(pdf.closes, 1);
      expect(pixels.held, 0);
    });

    testWidgets('a PDF beside the item in view stays unopened until its page '
        'comes', (tester) async {
      final pdf = _FakePdf();
      await open(tester, pdf, hasNeighbor: true);
      expect(pdf.opens, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      expect(pdf.opens, 1);
      expect(find.byType(MediaViewerPdfPage), findsWidgets);
    });

    testWidgets('the strip shows the first page once its own page has opened '
        'the file, from that one open, and keeps it after', (tester) async {
      final pdf = _FakePdf();
      await open(tester, pdf, hasNeighbor: true, after: 3);
      final picture = find.descendant(
        of: find.bySemanticsLabel('File 2 of 5'),
        matching: find.byType(RawImage),
      );
      bool isThumbnail(_Draw draw) => draw.full.width < 100;
      expect(picture, findsNothing);
      expect(pdf.draws, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      final thumbnail = pdf.draws.where(isThumbnail).single;
      expect(thumbnail.index, 0);
      expect(thumbnail.full.width, 84);
      expect(picture, findsWidgets);

      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
      }
      expect(pdf.closes, 1);
      expect(find.byType(MediaViewerPdfPage), findsNothing);
      expect(picture, findsOneWidget);
      expect(pdf.opens, 1);
    });

    testWidgets('a PDF whose first page keeps the engine busy shows the card, '
        'as the strip draws nothing of it before', (tester) async {
      final reports = <FlutterErrorDetails>[];
      final onError = FlutterError.onError;
      final pdf = _StallingPdf();
      int cards;
      FlutterError.onError = reports.add;
      try {
        await open(tester, pdf, hasNeighbor: true);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(seconds: 1));
        }
        cards = find.text("The file couldn't be opened.").evaluate().length;
      } finally {
        FlutterError.onError = onError;
      }

      expect(cards, 1);
      expect(pdf.started.single, greaterThan(84));
      expect(reports.single.exception, isStateError);
      await tester.pumpWidget(const SizedBox());
    });

    for (final ratio in [1e9, 1e-9, double.nan]) {
      testWidgets('the small picture of a page of shape $ratio stays small', (
        tester,
      ) async {
        final pdf = _FakePdf(ratio: ratio);
        Future<ui.Image?> Function(Size box)? draw;
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => StratumThemeApplication(
              themes: _themes,
              themeMode: ThemeMode.light,
              child: child!,
            ),
            home: Builder(
              builder: (context) =>
                  MediaViewerPdfPreviewer.withSource(pdf, pixels: pixels).build(
                    context,
                    MediaViewerPreviewRequest(
                      bytes: Uint8List(8),
                      file: MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
                      isInView: true,
                      view: pixels,
                      pageLabel: (page, count) => '',
                      pages:
                          ({
                            required count,
                            required aspectRatioOf,
                            required pageBuilder,
                            ready,
                          }) => Builder(
                            builder: (context) => pageBuilder(context, 0),
                          ),
                      loading: SizedBox.new,
                      cannotPreview: (_) => const SizedBox(),
                      offerThumbnail: (offered) => draw = offered,
                    ),
                  ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        pdf.draws.clear();

        (await draw!(const Size(84, 56)))?.dispose();

        expect(pdf.draws.single.pixels, inInclusiveRange(1, 84 * 112));
        expect(pdf.draws.single.part.left, greaterThanOrEqualTo(0));
        // The engine works out the whole page's scale from it.
        expect(pdf.draws.single.full.longestSide, lessThanOrEqualTo(8400));

        await tester.pumpWidget(const SizedBox());
        expect(await draw!(const Size(84, 56)), isNull);
        expect(pdf.draws, hasLength(1));
      });
    }

    testWidgets('an open stops while its item waits beside the one in view', (
      tester,
    ) async {
      final pdf = _FakePdf(openGate: Completer());
      Future<void> show({required bool isInView}) => tester.pumpWidget(
        Builder(
          builder: (context) =>
              MediaViewerPdfPreviewer.withSource(pdf, pixels: pixels).build(
                context,
                MediaViewerPreviewRequest(
                  bytes: Uint8List(8),
                  file: MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
                  isInView: isInView,
                  view: pixels,
                  pageLabel: (page, count) => '',
                  pages: ({
                    required count,
                    required aspectRatioOf,
                    required pageBuilder,
                    ready,
                  }) => const SizedBox(),
                  loading: SizedBox.new,
                  cannotPreview: (_) => const SizedBox(),
                ),
              ),
        ),
      );

      await show(isInView: true);
      expect((pdf.opens, pdf.cancels), (1, 0));
      await show(isInView: false);
      expect((pdf.opens, pdf.cancels), (1, 1));
      await show(isInView: true);
      expect((pdf.opens, pdf.cancels), (2, 1));
    });

    testWidgets('an open stops when its item leaves the view, starts again '
        'when it returns, and stops when the viewer closes', (tester) async {
      final pdf = _FakePdf(openGate: Completer());
      final reports = collectReports();
      await open(tester, pdf, after: 1, reducesMotion: true);
      expect((pdf.opens, pdf.cancels), (1, 0));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect((pdf.opens, pdf.cancels), (1, 1));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect((pdf.opens, pdf.cancels), (2, 1));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect((pdf.opens, pdf.cancels), (2, 2));

      pdf.openGate!.complete();
      await tester.pumpAndSettle();
      expect(pdf.closes, 2, reason: 'a file nobody waits for closes');
      expect(reports, isEmpty);
    });
  });
}
