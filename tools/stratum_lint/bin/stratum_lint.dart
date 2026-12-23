import 'dart:io';

import 'package:stratum_lint/src/runner/cli.dart';

Future<void> main(List<String> args) async {
  exitCode = await runCli(
    args,
    out: stdout,
    err: stderr,
    workingDirectory: Directory.current.path,
  );
}
