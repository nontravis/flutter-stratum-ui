import 'dart:io';

import 'package:window_size_check/window_size_check.dart';

/// Checks the window-size rules over `lib/src/components/` of the package at
/// the first argument, or the working directory; exits 1 on any hit.
Future<void> main(List<String> arguments) async {
  if (arguments.length > 1) {
    stderr.writeln('usage: window_size_check [package root]');
    exitCode = 2;
    return;
  }
  final packageRoot = arguments.isEmpty
      ? Directory.current.path
      : arguments.first;
  final List<String> hits;
  try {
    hits = await findWindowSizeHits(packageRoot);
  } on StateError catch (error) {
    stderr.writeln('window_size_check: ${error.message}');
    exitCode = 2;
    return;
  }
  hits.forEach(stdout.writeln);
  stdout.writeln(
    'window_size_check: ${hits.length} hit(s) under $componentsFolder',
  );
  exitCode = hits.isEmpty ? 0 : 1;
}
