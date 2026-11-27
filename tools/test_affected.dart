// Selects, and runs, the tests a set of changed files can affect.
//
//   dart run tools/test_affected.dart [--base <ref>] [--no-pub] [--dry-run]
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

const _packageName = 'flutter_stratum_ui';
const _testSuffix = '_test.dart';
const _defaultBase = 'master';
const _usageExitCode = 64;
const _unavailableExitCode = 69;
const _noTestsExitCode = 79;

/// Splits git `-z` [output] into its paths, dropping empty entries.
Set<String> parseNulSeparated(String output) =>
    output.split('\u0000').where((path) => path.isNotEmpty).toSet();

Future<void> main(List<String> args) async {
  final options = _Options.parse(args);
  if (options == null) {
    stderr.writeln(
      'usage: dart run tools/test_affected.dart '
      '[--base <ref>] [--no-pub] [--dry-run]',
    );
    exit(_usageExitCode);
  }
  if (!_isPackageRoot()) {
    stderr.writeln(
      'Run from the $_packageName package root '
      '(the folder whose pubspec.yaml names it); '
      'now in ${Directory.current.path}.',
    );
    exit(_usageExitCode);
  }
  final changed = await _changedPaths(options.base);
  final testPaths = _testFiles();
  final selection = selectTests(
    changed: changed,
    existing: {
      ...testPaths,
      ...changed.where((path) => File(path).existsSync()),
    },
    testSources: {
      for (final path in testPaths.where((p) => p.endsWith(_testSuffix)))
        path: File(path).readAsStringSync(),
    },
    readLib: (path) => File(path).readAsStringSync(),
  );
  final commands = testCommand(selection, noPub: options.noPub);
  if (commands.isEmpty) {
    stdout.writeln('nothing to run');
    return;
  }
  for (final entry in selection.reasons.entries) {
    stdout.writeln('${entry.key}  ${entry.value}');
  }
  for (final command in commands) {
    stdout.writeln(command.join(' '));
  }
  if (options.dryRun) return;
  for (final command in commands) {
    final code = await _run(command);
    // The tagged re-run of picked files has no tests to run when none of
    // them carries a guard or slow tag, which flutter reports as this code.
    final isEmptyTaggedRun =
        code == _noTestsExitCode && command.contains(_taggedSelector);
    if (code != 0 && !isEmptyTaggedRun) exit(code);
  }
}

Future<int> _run(List<String> command) async {
  try {
    final process = await Process.start(
      command.first,
      command.skip(1).toList(),
      mode: ProcessStartMode.inheritStdio,
    );
    return await process.exitCode;
  } on ProcessException {
    stderr.writeln('flutter not found on PATH');
    exit(_unavailableExitCode);
  }
}

class _Options {
  const new({required this.base, required this.noPub, required this.dryRun});

  /// The parsed options, or null when [args] holds anything unknown.
  static _Options? parse(List<String> args) {
    var base = _defaultBase;
    var noPub = false;
    var dryRun = false;
    for (var i = 0; i < args.length; i++) {
      switch (args[i]) {
        case '--base' when i + 1 < args.length:
          base = args[++i];
        case '--no-pub':
          noPub = true;
        case '--dry-run':
          dryRun = true;
        default:
          return null;
      }
    }
    return _Options(base: base, noPub: noPub, dryRun: dryRun);
  }

  final String base;
  final bool noPub;
  final bool dryRun;
}

bool _isPackageRoot() {
  final pubspec = File('pubspec.yaml');
  return pubspec.existsSync() &&
      RegExp(
        '^name:\\s*$_packageName\\s*\$',
        multiLine: true,
      ).hasMatch(pubspec.readAsStringSync());
}

/// Package-relative paths changed since the merge base with [base], tracked
/// edits and untracked files alike.
Future<Set<String>> _changedPaths(String base) async {
  final mergeBase = (await _git([
    'merge-base',
    'HEAD',
    base,
  ], failure: 'cannot diff against $base; pass --base <ref>')).trim();
  final head = (await _git(['rev-parse', '--short', 'HEAD'])).trim();
  final shortBase = (await _git(['rev-parse', '--short', mergeBase])).trim();
  stdout.writeln('comparing $head with merge-base $shortBase of $base');
  final tracked = await _git(diffArgs(mergeBase));
  final untracked = await _git(untrackedArgs());
  return {...parseNulSeparated(tracked), ...parseNulSeparated(untracked)};
}

/// The git arguments listing tracked paths changed since [mergeBase].
///
/// `--no-renames` lists a rename as a delete plus an add, so the old path of
/// a moved `lib/` file still reads as deleted.
List<String> diffArgs(String mergeBase) => [
  'diff',
  '--name-only',
  '--relative',
  '--no-renames',
  '-z',
  mergeBase,
];

/// The git arguments listing untracked, non-ignored paths.
List<String> untrackedArgs() => [
  'ls-files',
  '--others',
  '--exclude-standard',
  '-z',
];

Future<String> _git(List<String> args, {String? failure}) async {
  final result = await Process.run('git', args);
  if (result.exitCode != 0) {
    stderr
      ..writeln(failure ?? 'git ${args.join(' ')} failed')
      ..writeln(result.stderr);
    exit(result.exitCode);
  }
  return result.stdout as String;
}

/// Every file under `test/`, as package-relative paths.
Set<String> _testFiles() => {
  for (final entity in Directory('test').listSync(recursive: true))
    if (entity is File) entity.path.replaceAll(r'\', '/'),
};

/// The tests a change picks, and why.
class TestSelection {
  const new({required this.runAll, required this.reasons});

  /// Whether the change calls for the whole inner-loop set.
  final bool runAll;

  /// Each picked test path to the rule that picked it; when [runAll], also
  /// the trigger path to its rule.
  final Map<String, String> reasons;
}

/// Maps the package-relative [changed] paths to the tests they can affect.
///
/// [existing] holds every package-relative path that exists; [testSources]
/// maps every `test/**_test.dart` path to its source; [readLib] returns a
/// `lib/` file's source and throws [FileSystemException] when it is gone.
TestSelection selectTests({
  required Set<String> changed,
  required Set<String> existing,
  required Map<String, String> testSources,
  required String Function(String path) readLib,
}) {
  final reasons = <String, String>{};
  var runAll = false;
  for (final path in changed.toList()..sort()) {
    final trigger = _runAllTrigger(path);
    if (trigger != null) {
      runAll = true;
      reasons.putIfAbsent(path, () => trigger);
      if (trigger == _sharedTestFile) {
        _keepFirst(reasons, _importers(path, testSources));
      }
    } else if (_isLibSource(path)) {
      final outcome = _selectForLib(
        path,
        existing: existing,
        testSources: testSources,
        readLib: readLib,
      );
      runAll = runAll || outcome.runAll;
      _keepFirst(reasons, outcome.reasons);
    } else {
      _keepFirst(reasons, _selectForOther(path, existing));
    }
  }
  return TestSelection(runAll: runAll, reasons: reasons);
}

/// Adds each of [added] to [into] unless a rule already named that path.
void _keepFirst(Map<String, String> into, Map<String, String> added) {
  for (final entry in added.entries) {
    into.putIfAbsent(entry.key, () => entry.value);
  }
}

/// The tests in [testSources] that import the shared test file [helper]
/// by a relative path.
Map<String, String> _importers(String helper, Map<String, String> testSources) {
  final importPattern = RegExp(r'''\b(?:import|export)\s+['"]([^'"]+)['"]''');
  return {
    for (final entry in testSources.entries)
      if (importPattern
          .allMatches(entry.value)
          .map((match) => match.group(1)!)
          .where((uri) => !uri.contains(':'))
          .any((uri) => Uri.parse(entry.key).resolve(uri).path == helper))
        entry.key: 'changed helper',
  };
}

/// The commands that run [selection], in order, or an empty list when it
/// picks nothing.
///
/// A run-all selection leaves out the `guard` and `slow` tags, so its picked
/// test files run again under those tags; whatever their tags, a picked file
/// runs.
List<List<String>> testCommand(TestSelection selection, {required bool noPub}) {
  final flags = [if (noPub) '--no-pub'];
  final picked = [
    for (final path in selection.reasons.keys)
      if (path.startsWith('test/') && path.endsWith(_testSuffix)) path,
  ]..sort();
  if (selection.runAll) {
    return [
      ['flutter', 'test', ...flags, '--exclude-tags', 'guard,slow'],
      if (picked.isNotEmpty)
        ['flutter', 'test', ...flags, '--tags', _taggedSelector, ...picked],
    ];
  }
  if (selection.reasons.isEmpty) return const [];
  return [
    ['flutter', 'test', ...flags, ...selection.reasons.keys.toList()..sort()],
  ];
}

const _taggedSelector = 'guard || slow';
const _sharedTestFile = 'shared test file';

String? _runAllTrigger(String path) {
  if (path.startsWith('assets/themes/')) return 'theme asset';
  if (path.startsWith('assets/')) return 'asset';
  if (const {
    'pubspec.yaml',
    'dart_test.yaml',
    'l10n.yaml',
    'build.yaml',
  }.contains(path)) {
    return path;
  }
  if (path == 'test/flutter_test_config.dart') return 'test config';
  if (path.startsWith('test/') &&
      path.endsWith('.dart') &&
      !path.endsWith(_testSuffix)) {
    return _sharedTestFile;
  }
  if (path.startsWith('lib/') && path.contains('/generated/')) {
    return 'generated lib file';
  }
  if (path.startsWith('lib/') && !path.endsWith('.dart')) return 'lib asset';
  return null;
}

bool _isLibSource(String path) =>
    path.startsWith('lib/') && path.endsWith('.dart');

Map<String, String> _selectForOther(String path, Set<String> existing) {
  if (path.startsWith('test/') && path.endsWith(_testSuffix)) {
    return {if (existing.contains(path)) path: 'changed test'};
  }
  if ((path.startsWith('tools/') || path.startsWith('bin/')) &&
      path.endsWith('.dart')) {
    final mirror = 'test/${path.replaceFirst(RegExp(r'\.dart$'), _testSuffix)}';
    return {if (existing.contains(mirror)) mirror: 'mirror'};
  }
  return const {};
}

TestSelection _selectForLib(
  String path, {
  required Set<String> existing,
  required Map<String, String> testSources,
  required String Function(String path) readLib,
}) {
  final String source;
  try {
    if (!existing.contains(path)) throw FileSystemException('gone', path);
    source = readLib(path);
  } on FileSystemException {
    return TestSelection(runAll: true, reasons: {path: 'deleted lib file'});
  }
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  if (unit.directives.any((d) => d is ExportDirective)) {
    return TestSelection(runAll: true, reasons: {path: 'barrel'});
  }
  if (unit.declarations.any(_isPublicExtension)) {
    return TestSelection(runAll: true, reasons: {path: 'extension'});
  }
  final picked = <String, String>{};
  final rest = path.substring('lib/'.length);
  final mirror = 'test/${rest.replaceFirst(RegExp(r'\.dart$'), _testSuffix)}';
  if (existing.contains(mirror)) picked[mirror] = 'mirror';
  final importUri = 'package:$_packageName/$rest';
  final symbols = {
    for (final name in _publicNames(unit))
      name: RegExp('\\b${RegExp.escape(name)}\\b'),
  };
  for (final entry in testSources.entries) {
    if (picked.containsKey(entry.key)) continue;
    if (entry.value.contains(importUri)) {
      picked[entry.key] = 'import';
      continue;
    }
    for (final symbol in symbols.entries) {
      if (symbol.value.hasMatch(entry.value)) {
        picked[entry.key] = 'symbol ${symbol.key}';
        break;
      }
    }
  }
  if (picked.isEmpty) {
    return TestSelection(runAll: true, reasons: {path: 'no mapped test'});
  }
  return TestSelection(runAll: false, reasons: picked);
}

/// Whether [declaration] is a named, public `extension` (not an extension
/// type): callers name its members, never the extension.
bool _isPublicExtension(CompilationUnitMember declaration) =>
    declaration is ExtensionDeclaration &&
    declaration.name != null &&
    !declaration.name!.lexeme.startsWith('_');

/// The public top-level names [unit] declares, in source order.
List<String> _publicNames(CompilationUnit unit) {
  final names = <String>[];
  for (final declaration in unit.declarations) {
    switch (declaration) {
      case ClassDeclaration(:final namePart):
        names.add(namePart.typeName.lexeme);
      case EnumDeclaration(:final namePart):
        names.add(namePart.typeName.lexeme);
      case ExtensionTypeDeclaration(:final namePart):
        names.add(namePart.typeName.lexeme);
      case MixinDeclaration(:final name):
        names.add(name.lexeme);
      case TypeAlias(:final name):
        names.add(name.lexeme);
      case FunctionDeclaration(:final name):
        names.add(name.lexeme);
      case TopLevelVariableDeclaration(:final variables):
        names.addAll(variables.variables.map((v) => v.name.lexeme));
      default:
    }
  }
  return names.where((name) => !name.startsWith('_')).toList();
}
