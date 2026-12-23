import 'dart:io';

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/elek_list.dart';
import 'package:stratum_lint/src/rules.dart';
import 'package:stratum_lint/src/runner/lint_cache.dart';
import 'package:stratum_lint/src/runner/lint_finding.dart';
import 'package:stratum_lint/src/runner/lint_runner.dart';
import 'package:stratum_lint/src/runner/package_resolution.dart';

const _usage = 'usage: stratum_lint [--no-cache] [<root>...]';
const _rulePackage = 'flutter_stratum_ui/tools/stratum_lint';
const _defaultRoots = ['flutter_stratum_ui', 'apps/widgetbook', 'apps/example'];

/// Runs the lint over [args]; returns 0 when clean, 1 on findings or unchecked
/// files, 2 on misuse or an unresolved root. A rule that throws is rethrown.
///
/// The analysis cache is in the folder that [cacheRootFor] reads from
/// [environment], by default the process environment. A folder that cannot be
/// written is named on [err], and the run goes on without a cache.
Future<int> runCli(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  required String workingDirectory,
  Map<String, String>? environment,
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

  final defaults = [
    for (final root in _defaultRoots) _normalize('$repo/$root'),
  ];
  final roots = operands.isEmpty
      ? defaults
      : [for (final root in operands) _normalize(root)];
  for (final root in roots) {
    if (!Directory(root).existsSync()) {
      err.writeln('$_usage\nno such folder: $root');
      return 2;
    }
    // A package nested under a root is not linted, so a root above a default
    // one would pass without reading it.
    for (final skipped in defaults) {
      if (skipped != root && isSameOrWithin(skipped, root)) {
        err.writeln(
          '$_usage\nthe root $root would skip the package $skipped; pass that '
          'folder, or no root',
        );
        return 2;
      }
    }
  }
  final ruleLib = '$repo/$_rulePackage/lib';
  final cacheRoot = noCache
      ? null
      : cacheRootFor(environment ?? Platform.environment);
  final store = cacheRoot == null
      ? null
      : _openStore(cacheRoot, cacheSalt(ruleLibDir: ruleLib), err);

  final unchecked = <String>[];
  final List<LintFinding> reported;
  try {
    reported = await runLint(
      roots: roots,
      repoRoot: repo,
      rules: rules ?? stratumRules,
      storeFolder: store?.path,
      onUnchecked: (path, reason) => unchecked.add('$path: $reason'),
    );
  } on NoAnalysisContextException catch (error) {
    err.writeln('$_usage\n$error');
    return 2;
  } on UnresolvedRootException catch (error) {
    err.writeln(error);
    return 2;
  }
  final findings = withoutListed(reported, _readElekList(repo));
  findings.map((finding) => finding.format()).forEach(out.writeln);
  unchecked.map((line) => 'unchecked: $line').forEach(err.writeln);
  return findings.isEmpty && unchecked.isEmpty ? 0 : 1;
}

Directory? _openStore(String cacheRoot, String salt, StringSink err) {
  try {
    return prepareStore(cacheRoot: cacheRoot, salt: salt);
  } on FileSystemException catch (error) {
    final reason = error.osError?.message ?? error.message;
    err.writeln('lint cache off, cannot write $cacheRoot: $reason');
    return null;
  }
}

/// The list is read after the analysis, never before it, so an edit to it
/// needs no new analysis.
Set<String> _readElekList(String repo) {
  final file = File('$repo/$elekListPath');
  return file.existsSync() ? parseElekList(file.readAsStringSync()) : {};
}

String _normalize(String root) {
  final path = Uri.file(Directory(root).absolute.path)
      .normalizePath()
      .toFilePath();
  return path.length > 1 && path.endsWith(Platform.pathSeparator)
      ? path.substring(0, path.length - 1)
      : path;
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
