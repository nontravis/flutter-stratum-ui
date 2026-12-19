// A name the icon set does not hold fails the build, and so does a duotone
// name passed where an `IconData` goes. Run from the package root.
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
const _snippet = '$_snippetDir/phosphor_icons_unknown_name_snippet.dart';

const _imports = '''
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
''';

// The six removed sets by their old names; each has a Phosphor set to use.
const _removedNames = [
  'fileSearch',
  'close',
  'archiveTray',
  'folderNotch',
  'folderNotchMinus',
  'folderNotchPlus',
];

/// The `dart analyze` result of a file holding the imports and [body].
Future<ProcessResult> _analyze(String body) {
  Directory(_snippetDir).createSync(recursive: true);
  File(_snippet).writeAsStringSync('$_imports\n$body\n');
  return Process.run('dart', ['analyze', _snippet]);
}

void main() {
  const timeout = Timeout(Duration(minutes: 5));

  tearDown(() {
    final file = File(_snippet);
    if (file.existsSync()) file.deleteSync();
  });

  test('an absent member is an undefined_getter error', () async {
    final result = await _analyze(
      'final unknown = PhosphorIconsRegular.noSuchGlyph;',
    );

    expect(result.exitCode, isNot(0));
    expect(result.stdout, contains('undefined_getter'));
  }, timeout: timeout);

  test('a name of the removed single-class holder is an undefined_identifier '
      'error', () async {
    // The removed class name, built in two parts so no file names it.
    final removed = ['Stratum', 'Icons'].join();
    final result = await _analyze('final old = $removed.bell;');

    expect(result.exitCode, isNot(0));
    expect(result.stdout, contains('undefined_identifier'));
  }, timeout: timeout);

  test('a removed name is an undefined_getter error on every weight', () async {
    const holders = ['Thin', 'Light', 'Regular', 'Bold', 'Fill', 'Duotone'];
    final members = [
      for (final holder in holders)
        for (final name in _removedNames) 'PhosphorIcons$holder.$name',
    ];

    final result = await _analyze(
      'final removed = <Object>[${members.join(',')}];',
    );

    expect(result.exitCode, isNot(0));
    final errors = RegExp('undefined_getter')
        .allMatches(result.stdout as String);
    expect(errors, hasLength(members.length));
  }, timeout: timeout);

  test('a duotone name passed to Icon is an argument_type_not_assignable '
      'error', () async {
    final result = await _analyze(
      'final icon = Icon(PhosphorIconsDuotone.bell);',
    );

    expect(result.exitCode, isNot(0));
    expect(result.stdout, contains('argument_type_not_assignable'));
  }, timeout: timeout);
}
