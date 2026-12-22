import 'dart:io';

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules.dart';
import 'package:stratum_lint/src/runner/lint_cache.dart';
import 'package:stratum_lint/src/runner/lint_runner.dart';

const _usage = 'usage: stratum_lint [--no-cache] [<root>...]';
const _rulePackage = 'flutter_stratum_ui/tools/stratum_lint';
const _defaultRoots = ['flutter_stratum_ui', 'apps/widgetbook', 'apps/example'];

/// Runs the lint over [args]; returns 0 when clean, 1 on findings, 2 on misuse.
Future<int> runCli(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  required String workingDirectory,
  List<AbstractAnalysisRule>? rules,
}) async {
  final noCache = args.contains('--no-cache');
  final operands = args.where((arg) => arg != '--no-cache').toList();
  if (operands.any((arg) => arg.startsWith('-'))) {
    err.writeln(_usage);
    return 2;
  }
  final repo = _repoRoot(workingDirectory);
  if (repo == null) {
    err.writeln('$_usage\nrun it inside the repository.');
    return 2;
  }

  final roots = operands.isEmpty
      ? [for (final root in _defaultRoots) '$repo/$root']
      : [for (final root in operands) Directory(root).absolute.path];
  final ruleLib = '$repo/$_rulePackage/lib';
  final store = noCache
      ? null
      : prepareStore(
          cacheRoot: '$repo/$_rulePackage/.dart_tool/stratum_lint_cache',
          salt: cacheSalt(
            ruleLibDir: ruleLib,
            repoRoot: repo,
            readFiles: ruleReadFiles,
          ),
        );

  final findings = await runLint(
    roots: roots,
    repoRoot: repo,
    rules: rules ?? stratumRules,
    storeFolder: store?.path,
  );
  findings.map((finding) => finding.format()).forEach(out.writeln);
  return findings.isEmpty ? 0 : 1;
}

String? _repoRoot(String workingDirectory) {
  var dir = Directory(workingDirectory).absolute;
  while (true) {
    if (File('${dir.path}/$_rulePackage/pubspec.yaml').existsSync()) {
      return dir.path;
    }
    if (dir.parent.path == dir.path) return null;
    dir = dir.parent;
  }
}
