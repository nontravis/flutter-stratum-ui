import 'dart:async';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_fetch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final url = Uri.parse('https://fonts.example/inter.ttf');
  final savedClient = GoogleFonts.config.httpClient;
  tearDown(() => GoogleFonts.config.httpClient = savedClient);

  test('downloads through the client the google_fonts config holds', () async {
    final asked = <Uri>[];
    GoogleFonts.config.httpClient = MockClient((request) async {
      asked.add(request.url);
      return http.Response.bytes([1, 2, 3], 200);
    });

    final bytes = await fetchGoogleFont(url);

    expect(asked, [url]);
    expect(bytes, Uint8List.fromList([1, 2, 3]));
  });

  test('fails on a status other than 200', () async {
    GoogleFonts.config.httpClient = MockClient(
      (request) async => http.Response('', 404),
    );

    expect(fetchGoogleFont(url), throwsA(isA<http.ClientException>()));
  });

  test('gives up on a request that never answers', () {
    fakeAsync((async) {
      GoogleFonts.config.httpClient = MockClient(
        (request) => Completer<http.Response>().future,
      );
      Object? error;
      unawaited(
        fetchGoogleFont(url).then((_) {}, onError: (Object e) => error = e),
      );

      async.elapse(googleFontFetchTimeout - const Duration(milliseconds: 1));
      expect(error, isNull);
      async.elapse(const Duration(milliseconds: 1));
      expect(error, isA<TimeoutException>());
    });
  });
}
