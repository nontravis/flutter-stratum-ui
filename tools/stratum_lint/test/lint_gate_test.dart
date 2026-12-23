@TestOn('!windows')
library;

import 'dart:io';

import 'package:test/test.dart';

const _pluginDir = 'tools/stratum_lint';

/// A command that records `<tool> <args> in <folder>` and fails on the call
/// that `GATE_FAILS` names.
String _stub(String tool) =>
    '#!/bin/sh\n'
    'call="$tool '
    r'$* in ${PWD##*/}"'
    '\n'
    r'echo "$call" >>"$GATE_CALLS"'
    '\n'
    r'[ "$call" != "$GATE_FAILS" ]'
    '\n';

/// The gate script runs against stub `dart` and `flutter` commands that record
/// each call.
void main() {
  late Directory repo;
  late File calls;

  setUp(() {
    repo = Directory.systemTemp.createTempSync('lint_gate_test');
    calls = File('${repo.path}/calls');
    for (final folder in [
      _pluginDir,
      'flutter_stratum_ui',
      'apps/widgetbook',
      'apps/example',
    ]) {
      Directory('${repo.path}/$folder').createSync(recursive: true);
    }
    Directory('${repo.path}/tools').createSync();
    File('../lint_gate.sh').copySync('${repo.path}/tools/lint_gate.sh');
    Directory('${repo.path}/bin').createSync();
    for (final tool in ['dart', 'flutter']) {
      final path = '${repo.path}/bin/$tool';
      File(path).writeAsStringSync(_stub(tool));
      Process.runSync('chmod', ['+x', path]);
    }
  });

  tearDown(() => repo.deleteSync(recursive: true));

  ProcessResult gate({String fails = ''}) => Process.runSync(
    'bash',
    ['${repo.path}/tools/lint_gate.sh'],
    environment: {
      'PATH': '${repo.path}/bin:${Platform.environment['PATH']}',
      'GATE_CALLS': calls.path,
      'GATE_FAILS': fails,
    },
  );

  test('resolves every linted root before the lint run', () {
    expect(gate().exitCode, 0);
    final lines = calls.readAsLinesSync();
    final lint = lines.indexOf(
      'dart run bin/stratum_lint.dart in stratum_lint',
    );
    final root = repo.path.split('/').last;
    expect(
      lines.take(lint),
      containsAll([
        'dart pub get in stratum_lint',
        'flutter pub get in $root',
        'flutter pub get in widgetbook',
      ]),
    );
  });

  test('stops with a message when the dependencies do not resolve', () {
    final result = gate(fails: 'flutter pub get in widgetbook');
    expect(result.exitCode, 1);
    expect(
      result.stderr,
      allOf(
        contains('flutter pub get in apps/widgetbook'),
        contains('nothing was linted'),
      ),
    );
    expect(calls.readAsStringSync(), isNot(contains('bin/stratum_lint.dart')));
  });
}
