import 'dart:async';
import 'dart:convert' show ByteConversionSink, ascii, latin1;
import 'dart:io' show ZLibEncoder, zlib;
import 'dart:math' as math;
import 'dart:typed_data' show BytesBuilder, Uint8List;
import 'dart:ui' show Rect, Size;

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_check.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// A PDF of the object bodies in [objects], the first one its catalog.
Uint8List _pdf(List<List<int>> objects, {String trailer = ''}) {
  final out = BytesBuilder()..add(ascii.encode('%PDF-1.7\n'));
  final offsets = <int>[];
  for (final (index, body) in objects.indexed) {
    offsets.add(out.length);
    out
      ..add(ascii.encode('${index + 1} 0 obj\n'))
      ..add(body)
      ..add(ascii.encode('\nendobj\n'));
  }
  final start = out.length;
  final table = StringBuffer(
    'xref\n0 ${objects.length + 1}\n0000000000 65535 f \n',
  );
  for (final offset in offsets) {
    table.write('${'$offset'.padLeft(10, '0')} 00000 n \n');
  }
  table.write(
    'trailer\n<</Size ${objects.length + 1}/Root 1 0 R$trailer>>\n'
    'startxref\n$start\n%%EOF\n',
  );
  return (out..add(ascii.encode('$table'))).takeBytes();
}

final List<int> _catalog = ascii.encode('<</Type/Catalog/Pages 2 0 R>>');
final List<int> _onePage = ascii.encode('<</Type/Pages/Kids[3 0 R]/Count 1>>');

List<int> _page({String box = '0 0 300 400', String more = ''}) =>
    ascii.encode('<</Type/Page/Parent 2 0 R/MediaBox[$box]$more>>');

List<int> _stream(String header, List<int> data) => [
  ...ascii.encode('<<$header/Length ${data.length}>>\nstream\n'),
  ...data,
  ...ascii.encode('\nendstream'),
];

/// [megabytes] of blanks, deflated.
List<int> _deflated(int megabytes) {
  final out = <int>[];
  final sink = ZLibEncoder().startChunkedConversion(
    ByteConversionSink.withCallback(out.addAll),
  );
  final block = Uint8List(1024 * 1024)..fillRange(0, 1024 * 1024, 0x20);
  for (var i = 0; i < megabytes; i++) {
    sink.add(block);
  }
  sink.close();
  return out;
}

Uint8List _withPart(String header, List<int> data) => _pdf([
  _catalog,
  _onePage,
  _page(more: '/Contents 4 0 R'),
  _stream(header, data),
]);

/// Parts that inflate to [megabytes] each, [count] of them.
Uint8List _withParts(int count, int megabytes) {
  final part = _stream('/Filter/FlateDecode', _deflated(megabytes));
  return _pdf([
    _catalog,
    _onePage,
    _page(),
    for (var i = 0; i < count; i++) part,
  ]);
}

/// An engine whose [limit] a test may shorten.
class _Engine extends MediaViewerPdfEngine {
  new() : super(kMediaViewerPdfTimeLimit);

  Duration current = kMediaViewerPdfTimeLimit;

  @override
  Duration get limit => current;
}

void main() {
  Future<MediaViewerPdfDocument> open(Uint8List bytes) =>
      const PdfiumSource().open(bytes).document;
  Future<void> check(Uint8List bytes) =>
      checkPdfParts(bytes, stopped: Completer<void>().future);
  final isRefused = throwsA(isA<MediaViewerRefusal>());

  group('PDFium', () {
    test('opens a file, measures a page, and draws it', () async {
      final document = await open(
        _pdf([
          _catalog,
          ascii.encode('<</Type/Pages/Kids[3 0 R 5 0 R]/Count 2>>'),
          _page(more: '/Contents 4 0 R'),
          _stream('', ascii.encode('1 0 0 rg 0 0 300 400 re f')),
          _page(box: '0 0 400 200'),
        ]),
      );
      addTearDown(document.close);

      expect(document.pageCount, 2);
      expect(document.aspectRatioOf(0), closeTo(0.75, 0.001));
      expect(document.isMeasured(1), isFalse);
      await document.measure([1]);
      expect(document.isMeasured(1), isTrue);
      expect(document.aspectRatioOf(1), closeTo(2, 0.001));

      final image = (await document
          .draw(
            0,
            full: const Size(60, 80),
            part: const Rect.fromLTWH(10, 10, 30, 20),
          )
          .image)!;
      expect((image.width, image.height), (30, 20));
      final data = (await image.toByteData())!;
      expect(data.getUint32(0), 0xFF0000FF, reason: 'red, as RGBA');
      image.dispose();
    });

    test(
      'a page of a huge declared size draws at the size asked for',
      () async {
        final document = await open(
          _pdf([_catalog, _onePage, _page(box: '0 0 1000000000 1000000000')]),
        );
        addTearDown(document.close);

        final image = (await document
            .draw(
              0,
              full: const Size(100, 100),
              part: const Rect.fromLTWH(0, 0, 100, 100),
            )
            .image)!;

        expect((image.width, image.height), (100, 100));
        image.dispose();
      },
    );

    test('100,000 pages open with only the first one measured', () async {
      const count = 100000;
      final document = await open(
        _pdf([
          _catalog,
          ascii.encode(
            '<</Type/Pages/Count $count/Kids['
            '${[for (var i = 0; i < count; i++) '${i + 3} 0 R'].join(' ')}]>>',
          ),
          for (var i = 0; i < count; i++) _page(),
        ]),
      );
      addTearDown(document.close);

      expect(document.pageCount, count);
      expect(document.isMeasured(0), isTrue);
      expect(document.isMeasured(1), isFalse);
      expect(document.isMeasured(count - 1), isFalse);
    });

    test('a page tree that points at itself opens and draws nothing', () async {
      final document = await open(
        _pdf([_catalog, ascii.encode('<</Type/Pages/Kids[2 0 R]/Count 3>>')]),
      );
      addTearDown(document.close);

      final draw = document.draw(
        0,
        full: const Size(10, 10),
        part: const Rect.fromLTWH(0, 0, 10, 10),
      );
      expect(await draw.image, isNull);
    });

    for (final (name, box) in [
      ('zero', '0 0 0 0'),
      ('negative', '300 400 0 0'),
      ('very uneven', '0 0 0.001 100000000'),
    ]) {
      test('a page box of $name sides draws at the size asked for', () async {
        final document = await open(
          _pdf([_catalog, _onePage, _page(box: box)]),
        );
        addTearDown(document.close);

        final ratio = document.aspectRatioOf(0);
        expect(ratio.isFinite && ratio > 0, isTrue, reason: '$ratio');
        final image = (await document
            .draw(
              0,
              full: const Size(40, 40),
              part: const Rect.fromLTWH(0, 0, 40, 40),
            )
            .image)!;
        expect((image.width, image.height), (40, 40));
        image.dispose();
      });
    }

    test('a page turned on its side is as wide as it was tall, and draws '
        'turned', () async {
      final document = await open(
        _pdf([
          _catalog,
          _onePage,
          _page(more: '/Rotate 90/Contents 4 0 R'),
          // Red in the lower half, which a quarter turn right moves left.
          _stream('', ascii.encode('1 0 0 rg 0 0 300 200 re f')),
        ]),
      );
      addTearDown(document.close);

      expect(document.aspectRatioOf(0), closeTo(4 / 3, 0.001));
      final image = (await document
          .draw(
            0,
            full: const Size(80, 60),
            part: const Rect.fromLTWH(0, 0, 80, 60),
          )
          .image)!;
      final data = (await image.toByteData())!;
      expect(data.getUint32((30 * 80 + 10) * 4), 0xFF0000FF);
      expect(data.getUint32((30 * 80 + 70) * 4), 0xFFFFFFFF);
      image.dispose();
    });

    test('a page and a measure that meet a busy engine wait for it, and a '
        'cancelled draw does not', () async {
      final engine = _Engine();
      final document = await PdfiumSource.withParts(engine: engine)
          .open(
            _pdf([
              _catalog,
              ascii.encode('<</Type/Pages/Kids[3 0 R 4 0 R]/Count 2>>'),
              _page(),
              _page(box: '0 0 400 200'),
            ]),
          )
          .document;
      addTearDown(document.close);
      final stuck = Completer<void>();
      engine.current = const Duration(milliseconds: 1);
      await expectLater(engine.run(() => stuck.future), isRefused);
      engine.current = kMediaViewerPdfTimeLimit;

      MediaViewerPdfDraw draw() => document.draw(
        0,
        full: const Size(30, 40),
        part: const Rect.fromLTWH(0, 0, 30, 40),
      );
      final waiting = draw();
      final measured = document.measure([1]);
      final cancelled = draw()..cancel();
      expect(await cancelled.image, isNull);
      expect(document.isMeasured(1), isFalse);

      stuck.complete();
      expect((await waiting.image)?.width, 30);
      await measured;
      expect(document.aspectRatioOf(1), closeTo(2, 0.001));
    });

    final whole = _withPart('', ascii.encode('0 0 1 1 re f'));
    for (final (name, bytes) in [
      ('cut short', Uint8List.sublistView(whole, 0, whole.length ~/ 3)),
      ('empty', Uint8List(0)),
      (
        'without a page',
        _pdf([_catalog, ascii.encode('<</Type/Pages/Kids[]/Count 0>>')]),
      ),
      (
        'that claims a million pages',
        _pdf([
          _catalog,
          ascii.encode('<</Type/Pages/Kids[3 0 R]/Count 1000000>>'),
          _page(),
        ]),
      ),
      (
        'locked with a password',
        _pdf([
          _catalog,
          _onePage,
          _page(),
          ascii.encode(
            '<</Filter/Standard/V 1/R 2/P -4 '
            '/O<${'41' * 32}>/U<${'42' * 32}>>>',
          ),
        ], trailer: '/Encrypt 4 0 R/ID[<41414141><41414141>]'),
      ),
    ]) {
      test('refuses a file $name', () async {
        await expectLater(open(bytes), isRefused);
      });
    }
  });

  group('a compressed part that inflates too far', () {
    final bomb = _deflated(33);

    test('is refused, at whatever layer it hides', () async {
      await expectLater(
        check(_withPart('/Filter/FlateDecode', bomb)),
        isRefused,
      );
      await expectLater(
        check(
          _withPart('/Filter[/FlateDecode/FlateDecode]', zlib.encode(bomb)),
        ),
        isRefused,
      );
    });

    test('passes as a picture, which PDFium reads by the line', () async {
      await check(_withPart('/Subtype /Image/Filter/FlateDecode', bomb));
    });

    test('passes while it stays under the limit', () async {
      await check(_withPart('/Filter/FlateDecode', _deflated(31)));
    });

    test('is refused when all parts together pass the total', () async {
      await expectLater(check(_withParts(9, 31)), isRefused);
    });

    test('counts every layer into the total', () async {
      final layered = _stream(
        '/Filter[/FlateDecode/FlateDecode]',
        // Stored, so the outer layer inflates to as much as the inner one.
        zlib.encode(ZLibEncoder(level: 0).convert(Uint8List(30 << 20))),
      );
      final parts = [_catalog, _onePage, _page()];

      await check(_pdf([...parts, for (var i = 0; i < 4; i++) layered]));
      await expectLater(
        check(_pdf([...parts, for (var i = 0; i < 5; i++) layered])),
        isRefused,
      );
    });

    test('ends its isolate once it is stopped', () async {
      final file = _withParts(8, 31);
      final stopped = Completer<void>();
      final ended = expectLater(
        checkPdfParts(file, stopped: stopped.future),
        isRefused,
      );
      stopped.complete();
      await ended;
    });

    test('passes when it is damaged', () async {
      await check(
        _withPart('/Filter/FlateDecode', [
          ...zlib.encode(latin1.encode('0 0 1 1 re f')).take(8),
          0xFF,
          0xFF,
        ]),
      );
    });
  });

  group('the check of a file', () {
    final file = _pdf([_catalog, _onePage, _page()]);

    test('shares the time limit of the open and ends with it', () async {
      final engine = _Engine()..current = const Duration(milliseconds: 20);
      var isEnded = false;
      final source = PdfiumSource.withParts(
        engine: engine,
        check: (bytes, {required stopped}) async {
          await stopped;
          isEnded = true;
        },
      );

      await expectLater(source.open(file).document, isRefused);
      await pumpEventQueue();

      expect(isEnded, isTrue);
      engine.current = kMediaViewerPdfTimeLimit;
      expect(await engine.run(() async => 1), 1, reason: 'the engine is free');
    });

    test('never runs beside the check of an earlier open', () async {
      var running = 0;
      var most = 0;
      var checks = 0;
      final source = PdfiumSource.withParts(
        engine: _Engine(),
        check: (bytes, {required stopped}) async {
          checks++;
          most = math.max(most, ++running);
          if (checks == 1) await stopped;
          await pumpEventQueue();
          running--;
        },
      );

      final first = source.open(file);
      final refused = expectLater(first.document, isRefused);
      await pumpEventQueue();
      first.cancel();
      final document = await source.open(file).document;
      await refused;
      await document.close();

      expect((checks, most), (2, 1));
    });
  });

  group('a queue that is done', () {
    // The engine outlives a test, as the app's one does; each test has a fake
    // time of its own, which runs nothing once the test ends.
    late final engine = MediaViewerPdfEngine(const Duration(seconds: 15));
    Future<void> runsOne(WidgetTester tester) async {
      int? result;
      unawaited(engine.run(() async => 1).then((value) => result = value));
      await tester.pump();

      expect(result, 1);
    }

    testWidgets('runs a call', runsOne);
    testWidgets('holds up no call of a later test', runsOne);
  });

  group('a call that does not end', () {
    testWidgets('is given up at the limit, and until it ends each later call '
        'fails at once', (tester) async {
      final engine = MediaViewerPdfEngine(const Duration(seconds: 15));
      final stuck = Completer<int>();
      final late = <int>[];
      final results = <Object>[];
      void run(Future<int> Function() call) => unawaited(
        engine
            .run(call, onLate: late.add)
            .then<void>(results.add, onError: results.add),
      );

      run(() => stuck.future);
      run(() async => 2);
      await tester.pump(const Duration(seconds: 14));
      expect(results, isEmpty);
      await tester.pump(const Duration(seconds: 2));
      expect(results, [isA<MediaViewerRefusal>(), isA<MediaViewerPdfBusy>()]);

      stuck.complete(1);
      await tester.pump();
      expect(late, [1]);
      run(() async => 3);
      await tester.pump();
      expect(results.last, 3);
    });
  });
}
