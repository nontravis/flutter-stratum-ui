import 'dart:convert';
import 'dart:io';

/// One private-doc reference found in a tracked file.
final class DocReferenceHit {
  const new(this.path, this.line, this.rule, this.text);

  final String path;

  /// 1-based line where the match starts.
  final int line;
  final String rule;
  final String text;

  @override
  String toString() => '$path:$line: $rule: $text';
}

/// The only files exempt from the guard, since they must spell the patterns.
const docReferenceGuardFiles = {
  'test/policy/doc_references.dart',
  'test/policy/doc_reference_guard_test.dart',
  'test/policy/doc_reference_allowlist.txt',
};

const docReferenceAllowlistPath = 'test/policy/doc_reference_allowlist.txt';

const _nulProbeBytes = 8000;
const _alwaysPublicMarkdownNames = {'report.md', 'summary.md'};
const _tokenNames = {'space', 'border', 'radius'};

final _url = RegExp(r'''https?://[^\s"'\)\]\}>]*''');

/// Space between two words, or one line break with an optional comment marker
/// when a reference wraps onto the next comment line.
const _gap = r'(?:[ \t]+|[ \t]*\r?\n[ \t]*(?:(?://+|#+|\*+)[ \t]*)?)';

/// Replaces each literal space of [source] with [_gap].
RegExp _wrapping(String source) => RegExp(source.replaceAll(' ', _gap));

final _rules = <String, List<RegExp>>{
  'doc id': [
    RegExp(r'\b(?:FO|CO|US|FR|INV|PV)-\d'),
    RegExp(r'\bNFR-[A-Za-z]*\d'),
    RegExp(r'\bF-\d{2}\b'),
  ],
  'slash id': [
    RegExp(r'(?<![A-Za-z0-9])(?:fo|co|f)\d{2}(?:_\d{2})?(?=[/_])'),
    RegExp(r'(?<![A-Za-z0-9-])(?:us|fr|nfr|inv)\d{1,3}(?![A-Za-z0-9])'),
  ],
  'scenario label': [
    RegExp(
      r'''\b(?:test|testWidgets|group)\(\s*r?['"]([A-Za-z]{1,2}\d+)(?=[:,( ])''',
    ),
  ],
  'doc path': [
    RegExp(r'(?<![\w./-])(?:docs|prds|specs|contracts|superpowers|memory)/'),
    RegExp(r'(?<![\w-])docs/(?:prds|specs|contracts|superpowers)/'),
    RegExp(r'(?<=\.\./)(?:docs|prds|specs|contracts|superpowers|memory)/'),
    RegExp(r'\.specstone\b'),
    RegExp(r'(?<![\w./-])tmp/\S*\.md\b'),
  ],
  'doc line pointer': [RegExp(r'[\w./-]+\.md:\d')],
  'doc file': [RegExp(r'\b(?:GNFR|TECH_STACK|GLOSSARY)\b')],
  'spec pointer': [
    RegExp(r'\(spec\b'),
    _wrapping(r'\bspec section\b'),
    _wrapping(r"\bthe spec(?:'s)?(?![\w-])"),
    _wrapping(r"\bthe plan's \w+ table\b"),
    _wrapping(r'\bdesign section\b'),
    _wrapping(r'\b(?:design|ruling|review) [A-Z]{1,2}\d+\b'),
    RegExp(r'\breview-r\d+\b'),
    _wrapping(r'\b[Ss]cenarios? \d+\b'),
  ],
  'roadmap slug': [
    RegExp('\\bplanned$_gap\\([a-z0-9]+(?:-(?:$_gap)?[a-z0-9]+)+\\)'),
  ],
};

final _markdownName = RegExp(r'[\w./-]+\.md\b');

/// Finds private-doc references in one file's [text], in line order.
List<DocReferenceHit> findDocReferences(
  String path,
  String text, {
  required Set<String> publicMarkdownNames,
}) {
  final blanked = text.replaceAllMapped(_url, (m) => ' ' * m.group(0)!.length);
  final found = <(int, String, String)>[];
  for (final MapEntry(key: rule, value: patterns) in _rules.entries) {
    for (final pattern in patterns) {
      for (final match in pattern.allMatches(blanked)) {
        found.add((match.start, rule, match.group(0)!));
      }
    }
  }
  for (final match in _markdownName.allMatches(blanked)) {
    if (_isPrivateMarkdown(match.group(0)!, publicMarkdownNames)) {
      found.add((match.start, 'doc file', match.group(0)!));
    }
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [
    for (final (start, rule, matched) in found)
      DocReferenceHit(
        path,
        '\n'.allMatches(blanked.substring(0, start)).length + 1,
        rule,
        matched.replaceAll(RegExp(r'\s+'), ' '),
      ),
  ];
}

bool _isPrivateMarkdown(String matched, Set<String> publicMarkdownNames) {
  final basename = matched.split('/').last;
  if (publicMarkdownNames.contains(basename) ||
      _alwaysPublicMarkdownNames.contains(basename)) {
    return false;
  }
  final stem = basename.substring(0, basename.length - '.md'.length);
  return !_tokenNames.contains(stem.split('.').last);
}

const _skippedDirectories = {
  '.git',
  '.dart_tool',
  'build',
  'tmp',
  '.worktrees',
  '.superpowers',
  '.idea',
  'node_modules',
};

/// Lists the repo-relative POSIX paths git tracks under [root].
List<String> trackedFiles(Directory root) {
  try {
    final result = Process.runSync(
      'git',
      ['ls-files', '-z'],
      workingDirectory: root.path,
      stdoutEncoding: utf8,
    );
    if (result.exitCode == 0) {
      return (result.stdout as String)
          .split('\x00')
          .where((path) => path.isNotEmpty)
          .toList();
    }
  } on ProcessException {
    // Falls through to the directory walk.
  }
  return _walk(root);
}

List<String> _walk(Directory root) {
  final skipped = {..._skippedDirectories, ..._plainIgnoreNames(root)};
  final files = <String>[];
  void visit(Directory directory, String prefix) {
    for (final entity in directory.listSync(followLinks: false)) {
      final name = entity.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (skipped.contains(name)) continue;
      // listSync(followLinks: false) yields a Link for every symlink.
      if (entity is Directory) {
        visit(entity, '$prefix$name/');
      } else if (entity is File) {
        files.add('$prefix$name');
      }
    }
  }

  visit(root, '');
  return files..sort();
}

Set<String> _plainIgnoreNames(Directory root) {
  final gitignore = File('${root.path}/.gitignore');
  if (!gitignore.existsSync()) return {};
  final plain = RegExp(r'^[\w.-]+/?$');
  return {
    for (final line in gitignore.readAsLinesSync())
      if (plain.hasMatch(line.trim()))
        line.trim().replaceFirst(RegExp(r'/$'), ''),
  };
}

/// Reads [file] as text, or returns null for a missing, non-regular, binary,
/// or non-UTF-8 file.
String? readText(File file) {
  if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
      FileSystemEntityType.file) {
    return null;
  }
  try {
    final handle = file.openSync();
    try {
      if (handle.readSync(_nulProbeBytes).contains(0)) return null;
    } finally {
      handle.closeSync();
    }
    return utf8.decode(file.readAsBytesSync());
  } on FormatException {
    return null;
  }
}

/// A committed version of the allowlist that git could not read.
final class AllowlistHistoryException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Returns git's answer to "is [root] a shallow clone": `true` or `false`,
/// any other text as is, or null when git failed.
String? shallowState(Directory root) =>
    _git(root, ['rev-parse', '--is-shallow-repository'])?.trim();

/// Returns the paths every committed version of the allowlist holds, or null
/// without git history. The allowlist may only be a subset of it.
///
/// Throws an [AllowlistHistoryException] naming the commit when one version
/// cannot be read.
List<String>? allowlistCeiling(Directory root) {
  final log = _git(root, [
    'log',
    '--full-history',
    '--diff-filter=d',
    '--format=%H',
    '--',
    docReferenceAllowlistPath,
  ]);
  if (log == null) return null;
  Set<String>? ceiling;
  for (final sha in log.split('\n').where((line) => line.isNotEmpty)) {
    final version = _git(root, ['show', '$sha:./$docReferenceAllowlistPath']);
    if (version == null) {
      throw AllowlistHistoryException(
        'git show failed for the allowlist at $sha',
      );
    }
    final lines = const LineSplitter().convert(version).toSet();
    ceiling = ceiling == null ? lines : ceiling.intersection(lines);
  }
  return ceiling?.toList();
}

/// Runs git in [root] and returns its stdout, or null on a failure.
String? _git(Directory root, List<String> arguments) {
  try {
    final result = Process.runSync(
      'git',
      arguments,
      workingDirectory: root.path,
      stdoutEncoding: utf8,
    );
    return result.exitCode == 0 ? result.stdout as String : null;
  } on ProcessException {
    return null;
  }
}
