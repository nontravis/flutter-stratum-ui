/// Fetches the CLDR territory names and writes `artwork/names.json`.
///
/// Run from `tools/icons`: `dart run bin/artwork_names.dart`. The generator
/// never fetches; it reads the committed `names.json`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:stratum_icons_tool/artwork_names.dart';

/// The `cldr-json` release the names come from; a rerun gives the same file.
const cldrJsonTag = '47.0.0';

const _codesPath = 'artwork/codes.json';
const _byHandPath = 'artwork/names_by_hand.json';
const _outputPath = 'artwork/names.json';
const _connectionTimeout = Duration(seconds: 15);
const _readTimeout = Duration(seconds: 30);

Future<void> main() async {
  final client = HttpClient()..connectionTimeout = _connectionTimeout;
  try {
    final Map<String, String> cldrTh;
    final Map<String, String> cldrEn;
    try {
      cldrTh = await _fetchTerritories(client, 'th');
      cldrEn = await _fetchTerritories(client, 'en');
    } on TimeoutException {
      stderr.writeln('The CLDR download timed out; $_outputPath is unchanged.');
      exitCode = 1;
      return;
    } on SocketException catch (error) {
      stderr.writeln(
        'The CLDR download failed (${error.message}); '
        '$_outputPath is unchanged.',
      );
      exitCode = 1;
      return;
    }
    final codes =
        jsonDecode(File(_codesPath).readAsStringSync()) as Map<String, Object?>;
    final merged = mergeNames(
      flagCodes: (codes['flags'] as Map<String, Object?>? ?? {})
          .cast<String, String>(),
      cldrTh: cldrTh,
      cldrEn: cldrEn,
      byHand: _readByHand(File(_byHandPath)),
    );
    final sortedNames = merged.keys.toList()..sort();
    final json = {
      for (final name in sortedNames)
        name: {'en': merged[name]!.en, 'th': merged[name]!.th},
    };
    File(_outputPath).writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(json)}\n',
    );
    stdout.writeln('Wrote ${merged.length} names to $_outputPath.');
  } finally {
    client.close();
  }
}

Map<String, ({String th, String en})> _readByHand(File file) {
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return {
    for (final MapEntry(:key, :value) in json.entries)
      key: (
        th: (value! as Map<String, Object?>)['th']! as String,
        en: (value as Map<String, Object?>)['en']! as String,
      ),
  };
}

Future<Map<String, String>> _fetchTerritories(
  HttpClient client,
  String locale,
) async {
  final uri = Uri.https(
    'raw.githubusercontent.com',
    '/unicode-org/cldr-json/$cldrJsonTag/cldr-json/cldr-localenames-full/main/'
        '$locale/territories.json',
  );
  final request = await client.getUrl(uri);
  final response = await request.close().timeout(_readTimeout);
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('HTTP ${response.statusCode}', uri: uri);
  }
  final text = await utf8.decodeStream(response).timeout(_readTimeout);
  final body = jsonDecode(text) as Map<String, Object?>;
  final localeNode =
      (body['main']! as Map<String, Object?>)[locale]! as Map<String, Object?>;
  final display = localeNode['localeDisplayNames']! as Map<String, Object?>;
  return (display['territories']! as Map<String, Object?>)
      .cast<String, String>();
}
