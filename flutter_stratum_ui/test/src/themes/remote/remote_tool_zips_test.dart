import 'dart:convert';

import 'package:flutter_stratum_ui/src/themes/remote/remote_zip_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tool_zips/tool_zips.g.dart';

void main() {
  for (final tool in toolZips.keys) {
    test('a theme zipped by $tool '
        'installs', () {
      final read = readRemoteZip(
        base64.decode(toolZips[tool]!),
        maxBytes: 20 * 1024 * 1024,
        maxEntries: 200,
      );

      expect(
        read.files.keys,
        unorderedEquals(['theme.yaml', 'images/logo.svg']),
      );
    });
  }
}
