/// One rule hit, located by a repo-relative path.
final class LintFinding {
  /// Creates a finding of [rule] at [path]:[line]:[column].
  const LintFinding({
    required this.path,
    required this.line,
    required this.column,
    required this.rule,
    required this.message,
    this.correction,
  });

  /// The repo-relative posix path of the file.
  final String path;

  /// The 1-based line of the hit.
  final int line;

  /// The 1-based column of the hit.
  final int column;

  /// The lint code name of the rule that reported it.
  final String rule;

  /// The problem message.
  final String message;

  /// The fix the rule names, when it names one.
  final String? correction;

  /// Formats the finding as one `path:line:col: error: ...` line.
  String format() {
    final fix = correction == null ? '' : ' $correction';
    return '$path:$line:$column: error: $message$fix [$rule]';
  }
}
