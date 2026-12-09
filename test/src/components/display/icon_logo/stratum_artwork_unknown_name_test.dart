// A name the flag sets do not hold
// fails the build. Run from the package root.
@TestOn('vm')
@Tags(['guard'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Under the git-ignored `.dart_tool/`, a real folder inside the package and
// outside every root the own-barrel guard scans, so a parallel scan never sees
// the file appear or vanish. It still resolves `package:flutter_stratum_ui/...`
// through the package's package_config.json.
const _snippetDir = '.dart_tool/unknown_name_snippets';
const _snippet = '$_snippetDir/stratum_artwork_unknown_name_snippet.dart';

void main() {
  tearDown(() {
    final file = File(_snippet);
    if (file.existsSync()) file.deleteSync();
  });

  test(
    'an absent StratumCircleFlags member is an undefined_getter error',
    () async {
      Directory(_snippetDir).createSync(recursive: true);
      File(_snippet).writeAsStringSync('''
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';

final unknown = StratumCircleFlags.noSuchFlag;
''');

      final result = await Process.run('dart', ['analyze', _snippet]);

      expect(result.exitCode, isNot(0));
      expect(result.stdout, contains('undefined_getter'));
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
