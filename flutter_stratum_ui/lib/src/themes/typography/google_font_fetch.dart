import 'dart:typed_data';

import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

/// How long a download may go with no answer.
const googleFontFetchTimeout = Duration(seconds: 20);

final _sharedClient = http.Client();

/// Downloads the bytes at [url] through the client `GoogleFonts.config`
/// holds, else one client shared by every download; throws when the server
/// does not answer 200 within [googleFontFetchTimeout].
Future<Uint8List> fetchGoogleFont(Uri url) async {
  final client = GoogleFonts.config.httpClient ?? _sharedClient;
  final response = await client.get(url).timeout(googleFontFetchTimeout);
  if (response.statusCode != 200) {
    throw http.ClientException(
      'Google font request failed with status ${response.statusCode}',
      url,
    );
  }
  return response.bodyBytes;
}
