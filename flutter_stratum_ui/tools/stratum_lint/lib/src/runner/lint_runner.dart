// No public API takes a byte store or runs an analysis rule outside the
// analysis server; the analyzer is pinned exactly, as is the plugin package
// that uses the same APIs.
// ignore_for_file: implementation_imports
import 'dart:io';

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/dart/analysis/analysis_context.dart';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/src/dart/analysis/byte_store.dart';
import 'package:analyzer/src/dart/analysis/file_byte_store.dart';
import 'package:analyzer/src/ignore_comments/ignore_info.dart';
import 'package:analyzer/src/lint/registry.dart';
import 'package:stratum_lint/src/runner/lint_finding.dart';

const _pluginName = 'stratum_lint';
const _memoryCacheBytes = 256 * 1024 * 1024;

/// Runs [rules] over the Dart files of each of [roots] and returns the
/// findings sorted by path, line, and column.
///
/// [storeFolder] must exist; null keeps the analysis cache in memory.
Future<List<LintFinding>> runLint({
  required List<String> roots,
  required String repoRoot,
  required List<AbstractAnalysisRule> rules,
  required String? storeFolder,
}) async {
  final codeNames = {
    for (final rule in rules)
      for (final code in rule.diagnosticCodes) code.lowerCaseName,
  };
  // Without registration a warm run drops every cached diagnostic.
  rules.forEach(Registry.ruleRegistry.registerLintRule);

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
          ..unignorableDiagnosticCodeNames = codeNames,
  );

  final findings = <LintFinding>[];
  try {
    for (final context in collection.contexts) {
      if (!roots.contains(context.contextRoot.root.path)) continue;
      findings.addAll(
        await _lintContext(
          collection,
          context,
          repoRoot: repoRoot,
          codeNames: codeNames,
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
  required String repoRoot,
  required Set<String> codeNames,
}) async {
  final session = context.currentSession;
  final findings = <LintFinding>[];
  for (final path in context.contextRoot.analyzedFiles()) {
    if (!path.endsWith('.dart')) continue;
    // A nested package is a context of its own; its files are not this root's.
    if (collection.contextFor(path) != context) continue;
    final errors = await session.getErrors(path);
    if (errors is! ErrorsResult) continue;
    final ours = errors.diagnostics.where(
      (d) => codeNames.contains(d.diagnosticCode.lowerCaseName),
    );
    if (ours.isEmpty) continue;
    final parsed = session.getParsedUnit(path);
    if (parsed is! ParsedUnitResult) continue;
    final ignores = IgnoreInfo.forDart(parsed.unit, parsed.content);
    for (final d in ours) {
      if (ignores.ignored(d, pluginName: _pluginName)) continue;
      final location = errors.lineInfo.getLocation(d.offset);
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
