// No public API takes a byte store or runs an analysis rule outside the
// analysis server; the analyzer is pinned exactly, as is the plugin package
// that uses the same APIs.
// ignore_for_file: implementation_imports
import 'dart:io';

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/dart/analysis/analysis_context.dart';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/src/dart/analysis/byte_store.dart';
import 'package:analyzer/src/dart/analysis/file_byte_store.dart';
import 'package:analyzer/src/ignore_comments/ignore_info.dart';
import 'package:analyzer/src/lint/registry.dart';
import 'package:stratum_lint/src/runner/lint_finding.dart';
import 'package:stratum_lint/src/runner/package_resolution.dart';

const _pluginName = 'stratum_lint';
const _memoryCacheBytes = 256 * 1024 * 1024;

/// Thrown when a requested root is not the root of any analysis context.
final class NoAnalysisContextException implements Exception {
  /// Creates the exception for [root].
  const NoAnalysisContextException(this.root);

  /// The requested root that matched no context.
  final String root;

  @override
  String toString() =>
      'no analysis context has the root $root; pass a package root';
}

/// Describes why [errors] is not a usable result; null when it is one.
String? uncheckedReason(Object errors) =>
    errors is ErrorsResult ? null : 'analyzer returned ${errors.runtimeType}';

/// Whether [path] is [base] or lies under it. [separator] is that of the
/// analyzer's paths, which are the platform's.
bool isSameOrWithin(String path, String base, {String? separator}) {
  final slash =
      separator ?? PhysicalResourceProvider.INSTANCE.pathContext.separator;
  final prefix = base.endsWith(slash) ? base : '$base$slash';
  return path == base || path.startsWith(prefix);
}

/// Runs [rules] over the Dart files of each of [roots] and returns the
/// findings sorted by path, line, and column.
///
/// [storeFolder] must exist; null keeps the analysis cache in memory. A file
/// the analyzer cannot check goes to [onUnchecked] with the reason.
///
/// Throws [UnresolvedRootException] for a root whose package is not resolved in
/// this checkout, [NoAnalysisContextException] for a root that is no package
/// root, and whatever a rule throws.
Future<List<LintFinding>> runLint({
  required List<String> roots,
  required String repoRoot,
  required List<AbstractAnalysisRule> rules,
  required String? storeFolder,
  void Function(String path, String reason)? onUnchecked,
}) async {
  final codeNames = {
    for (final rule in rules)
      for (final code in rule.diagnosticCodes) code.lowerCaseName,
  };
  // Without registration a warm run drops every cached diagnostic.
  rules.forEach(Registry.ruleRegistry.registerLintRule);
  roots.forEach(checkResolved);

  final fileStore = storeFolder == null ? null : FileByteStore(storeFolder);
  final collection = AnalysisContextCollectionImpl(
    includedPaths: roots,
    resourceProvider: PhysicalResourceProvider.INSTANCE,
    sdkPath: File(Platform.resolvedExecutable).parent.parent.path,
    byteStore: fileStore == null
        ? MemoryByteStore()
        : MemoryCachingByteStore(fileStore, _memoryCacheBytes),
    // `true` replayed a stale pass after an imported file gained a declaration.
    withFineDependencies: false,
    configureAnalysisOptionsBuilder: ({required analysisOptionsBuilder}) =>
        analysisOptionsBuilder
          ..warning = false
          ..lint = true
          ..lintRules = rules
          // Else a rule that throws leaves its file with no finding.
          ..propagateLinterExceptions = true
          ..unignorableDiagnosticCodeNames = codeNames,
  );

  final findings = <LintFinding>[];
  try {
    final contextRoots = {
      for (final context in collection.contexts) context.contextRoot.root.path,
    };
    for (final root in roots) {
      if (!contextRoots.any((base) => isSameOrWithin(root, base))) {
        throw NoAnalysisContextException(root);
      }
    }
    for (final context in collection.contexts) {
      final base = context.contextRoot.root.path;
      // A package nested under a root is not part of the root.
      if (roots.any((root) => base != root && isSameOrWithin(base, root))) {
        continue;
      }
      findings.addAll(
        await _lintContext(
          collection,
          context,
          roots: roots,
          repoRoot: repoRoot,
          codeNames: codeNames,
          onUnchecked: onUnchecked,
        ),
      );
    }
  } finally {
    await fileStore?.flush();
    await collection.dispose();
  }
  findings.sort(_compare);
  return findings;
}

Future<List<LintFinding>> _lintContext(
  AnalysisContextCollection collection,
  AnalysisContext context, {
  required List<String> roots,
  required String repoRoot,
  required Set<String> codeNames,
  required void Function(String path, String reason)? onUnchecked,
}) async {
  final session = context.currentSession;
  final findings = <LintFinding>[];
  for (final path in context.contextRoot.analyzedFiles()) {
    if (!path.endsWith('.dart')) continue;
    // A pub workspace is one context over several packages; keep the roots'.
    if (!roots.any((root) => isSameOrWithin(path, root))) continue;
    // A nested package is a context of its own; its files are not this root's.
    if (collection.contextFor(path) != context) continue;
    // The analyzer reads such a file as empty and reports nothing.
    final unreadable = _unreadableReason(path);
    if (unreadable != null) {
      onUnchecked?.call(path, unreadable);
      continue;
    }
    final errors = await session.getErrors(path);
    final reason = uncheckedReason(errors);
    if (reason != null || errors is! ErrorsResult) {
      onUnchecked?.call(path, reason ?? 'no errors result');
      continue;
    }
    final ours = errors.diagnostics.where(
      (d) => codeNames.contains(d.diagnosticCode.lowerCaseName),
    );
    if (ours.isEmpty) continue;
    final parsed = session.getParsedUnit(path);
    if (parsed is! ParsedUnitResult) {
      onUnchecked?.call(path, 'analyzer returned ${parsed.runtimeType}');
      continue;
    }
    final ignores = IgnoreInfo.forDart(parsed.unit, parsed.content);
    for (final d in ours) {
      final location = errors.lineInfo.getLocation(d.offset);
      if (_isIgnored(ignores, d, location.lineNumber)) continue;
      findings.add(
        LintFinding(
          path: _relative(path, repoRoot),
          line: location.lineNumber,
          column: location.columnNumber,
          rule: d.diagnosticCode.lowerCaseName,
          message: d.message,
          correction: d.correctionMessage,
        ),
      );
    }
  }
  return findings;
}

String? _unreadableReason(String path) {
  try {
    File(path).readAsStringSync();
    return null;
  } on FileSystemException catch (error) {
    return error.message;
  }
}

/// Whether an ignore comment names [diagnostic] as `stratum_lint/<rule>`.
///
/// `IgnoreInfo.ignored` also honors `type=lint`, which would silence every
/// rule at once.
bool _isIgnored(IgnoreInfo ignores, Diagnostic diagnostic, int line) =>
    [
      ...ignores.ignoredForFile,
      ...?ignores.ignoredOnLine[line],
    ].whereType<IgnoredDiagnosticName>().any(
      (ignored) =>
          ignored.pluginName == _pluginName &&
          ignored.name == diagnostic.diagnosticCode.lowerCaseName,
    );

String _relative(String path, String repoRoot) {
  final posix = path.replaceAll(r'\', '/');
  final prefix = '${repoRoot.replaceAll(r'\', '/')}/';
  return posix.startsWith(prefix) ? posix.substring(prefix.length) : posix;
}

int _compare(LintFinding a, LintFinding b) {
  final byPath = a.path.compareTo(b.path);
  if (byPath != 0) return byPath;
  final byLine = a.line.compareTo(b.line);
  return byLine != 0 ? byLine : a.column.compareTo(b.column);
}
