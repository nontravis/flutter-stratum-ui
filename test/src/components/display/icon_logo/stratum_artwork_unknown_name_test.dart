// A name the flag sets do not hold
// fails the build. Run from the package root.
@TestOn('vm')
@Tags(['guard'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Neither `*_test.dart` nor `*.g.dart`, so no test run and no analyzer
// exclude picks it up while it exists.
const _snippet =
    'test/src/components/display/icon_logo/unknown_name_snippet.dart';

void main() {
  tearDown(() {
    final file = File(_snippet);
    if (file.existsSync()) file.deleteSync();
  });

  test(
    'an absent StratumCircleFlags member is an undefined_getter error',
    () async {
      File(_snippet).writeAsStringSync('''
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

final unknown = StratumCircleFlags.noSuchFlag;
''');

      final result = await Process.run('dart', ['analyze', _snippet]);

      expect(result.exitCode, isNot(0));
      expect(result.stdout, contains('undefined_getter'));
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
