import 'dart:async';
import 'dart:convert' show ByteConversionSink, ascii, latin1;
import 'dart:io' show ZLibEncoder, zlib;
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

void main() {
  const source = PdfiumSource();
  final isRefused = throwsA(isA<MediaViewerRefusal>());

  group('PDFium', () {
    test('opens a file, measures a page, and draws it', () async {
      final document = await source.open(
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
        final document = await source.open(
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
      final document = await source.open(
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
      final document = await source.open(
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
        await expectLater(source.open(bytes), isRefused);
      });
    }
  });

  group('a compressed part that inflates too far', () {
    final bomb = _deflated(33);

    test('is refused, at whatever layer it hides', () async {
      await expectLater(
        checkPdfParts(_withPart('/Filter/FlateDecode', bomb)),
        isRefused,
      );
      await expectLater(
        checkPdfParts(
          _withPart('/Filter[/FlateDecode/FlateDecode]', zlib.encode(bomb)),
        ),
        isRefused,
      );
    });

    test('passes as a picture, which PDFium reads by the line', () async {
      await checkPdfParts(
        _withPart('/Subtype /Image/Filter/FlateDecode', bomb),
      );
    });

    test('passes while it stays under the limit', () async {
      await checkPdfParts(_withPart('/Filter/FlateDecode', _deflated(31)));
    });

    test('passes when it is damaged', () async {
      await checkPdfParts(
        _withPart('/Filter/FlateDecode', [
          ...zlib.encode(latin1.encode('0 0 1 1 re f')).take(8),
          0xFF,
          0xFF,
        ]),
      );
    });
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
      expect(results, everyElement(isA<MediaViewerRefusal>()));
      expect(results, hasLength(2));

      stuck.complete(1);
      await tester.pump();
      expect(late, [1]);
      run(() async => 3);
      await tester.pump();
      expect(results.last, 3);
    });
  });
}
