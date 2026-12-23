import 'package:stratum_lint/src/runner/lint_finding.dart';

/// The repo-relative path of the elek always-run list.
const elekListPath = 'tools/elek_always_run.txt';

/// The lint code name of the rule the always-run list silences per file.
const elekRuleName = 'stratum_elek_path_reader_listed';

/// The entries of the always-run list [content]: trimmed, normalized to a
/// canonical repo-relative posix path, without blank or comment lines.
Set<String> parseElekList(String content) => {
  for (final line in content.split('\n'))
    if (line.trim().isNotEmpty && !line.trim().startsWith('#'))
      normalizeEntry(line.trim()),
};

/// Folds `./`, a doubled `/`, and `a/../` out of the posix path [entry].
String normalizeEntry(String entry) {
  final parts = <String>[];
  for (final part in entry.replaceAll(r'\', '/').split('/')) {
    if (part.isEmpty || part == '.') continue;
    if (part == '..' && parts.isNotEmpty && parts.last != '..') {
      parts.removeLast();
    } else {
      parts.add(part);
    }
  }
  return parts.join('/');
}

/// Drops the always-run rule's findings for paths on [listed].
///
/// Only the runner applies it, after the analysis, so the list stays out of the
/// analysis cache; the plugin entry reports a listed test too.
List<LintFinding> withoutListed(
  List<LintFinding> findings,
  Set<String> listed,
) => [
  for (final finding in findings)
    if (finding.rule != elekRuleName || !listed.contains(finding.path)) finding,
];
