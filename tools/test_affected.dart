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

/// The catalog app's folder, a package of its own inside this one.
const catalogRoot = 'widgetbook';
const _catalogPackageName = 'stratum_ui_widgetbook';
const _catalogLibDir = '$catalogRoot/lib/';
const _catalogTestDir = '$catalogRoot/test/';
const _catalogTestConfig = '${_catalogTestDir}flutter_test_config.dart';
const _catalogUriPrefix = 'package:$_catalogPackageName/';
const _packageUriPrefix = 'package:$_packageName/';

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
  final catalogSelection = selectCatalogTests(
    changed: changed,
    catalogSources: _sourcesUnder(['$catalogRoot/lib', '$catalogRoot/test']),
    packageSources: _sourcesUnder(['lib']),
  );
  final catalogCommand = catalogTestCommand(
    catalogSelection,
    noPub: options.noPub,
  );
  if (commands.isEmpty && catalogCommand == null) {
    stdout.writeln('nothing to run');
    return;
  }
  for (final entry in selection.reasons.entries) {
    stdout.writeln('${entry.key}  ${entry.value}');
  }
  for (final command in commands) {
    stdout.writeln(command.join(' '));
  }
  if (catalogCommand != null) {
    for (final entry in catalogSelection.reasons.entries) {
      stdout.writeln('${entry.key}  ${entry.value}');
    }
    stdout.writeln('cd $catalogRoot && ${catalogCommand.join(' ')}');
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
  if (catalogCommand != null) {
    final code = await _run(catalogCommand, workingDirectory: catalogRoot);
    if (code != 0) exit(code);
  }
}

Future<int> _run(List<String> command, {String? workingDirectory}) async {
  try {
    final process = await Process.start(
      command.first,
      command.skip(1).toList(),
      workingDirectory: workingDirectory,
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

/// Every `.dart` file under [roots], as package-relative paths to sources.
Map<String, String> _sourcesUnder(List<String> roots) => {
  for (final root in roots)
    for (final entity in Directory(root).listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart'))
        entity.path.replaceAll(r'\', '/'): entity.readAsStringSync(),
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

bool _isExport(Directive directive) => directive is ExportDirective;

/// The public, non-operator member names of [extension], in source order.
List<String> _publicMemberNames(ExtensionDeclaration extension) => [
  for (final member in extension.body.members)
    ...switch (member) {
      MethodDeclaration(:final name, :final isOperator) when !isOperator => [
        name.lexeme,
      ],
      FieldDeclaration(:final fields) => [
        for (final variable in fields.variables) variable.name.lexeme,
      ],
      _ => const <String>[],
    },
].where((name) => !name.startsWith('_')).toList();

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

/// Maps the package-relative [changed] paths to the catalog tests they can
/// affect.
///
/// [catalogSources] maps every `widgetbook/lib` and `widgetbook/test` Dart
/// path to its source; [packageSources] maps every existing `lib/` Dart path
/// to its source. A run-all selection means the whole catalog suite; each key
/// of its reasons is a catalog test path or the trigger path.
TestSelection selectCatalogTests({
  required Set<String> changed,
  required Map<String, String> catalogSources,
  required Map<String, String> packageSources,
}) {
  final index = _CatalogIndex(catalogSources, packageSources);
  final reasons = <String, String>{};
  var runAll = false;
  for (final path in changed.toList()..sort()) {
    final outcome = _selectCatalogPath(path, index);
    runAll = runAll || outcome.runAll;
    _keepFirst(reasons, outcome.reasons);
    if (_readsKnobSources(path) &&
        catalogSources.containsKey(_knobConventionTest)) {
      _keepFirst(reasons, {_knobConventionTest: 'reads sources by path'});
    }
  }
  return TestSelection(runAll: runAll, reasons: reasons);
}

/// The catalog test that parses every non-generated Dart file under
/// `widgetbook/lib` and `lib/src` by path, which the import graph cannot see.
const _knobConventionTest =
    '${_catalogTestDir}matrix/knob_convention_test.dart';

bool _readsKnobSources(String path) =>
    path.endsWith('.dart') &&
    !path.endsWith('.g.dart') &&
    !path.endsWith('.freezed.dart') &&
    (path.startsWith(_catalogLibDir) || path.startsWith('lib/src/'));

/// The command, run from [catalogRoot], that runs [selection]'s catalog
/// tests, or null when it picks none.
List<String>? catalogTestCommand(
  TestSelection selection, {
  required bool noPub,
}) {
  final base = ['flutter', 'test', if (noPub) '--no-pub'];
  if (selection.runAll) return base;
  final picked = [
    for (final path in selection.reasons.keys)
      if (_isCatalogTest(path)) path.substring(catalogRoot.length + 1),
  ]..sort();
  return picked.isEmpty ? null : [...base, ...picked];
}

bool _isCatalogTest(String path) =>
    path.startsWith(_catalogTestDir) && path.endsWith(_testSuffix);

const _noCatalogTests = TestSelection(runAll: false, reasons: {});

TestSelection _runAllCatalog(String path, String reason) =>
    TestSelection(runAll: true, reasons: {path: reason});

TestSelection _selectCatalogPath(String path, _CatalogIndex index) {
  if (path.startsWith(_catalogTestDir)) {
    return _selectCatalogTestFile(path, index);
  }
  if (path.startsWith(_catalogLibDir)) {
    return _selectCatalogLibFile(path, index);
  }
  if (const {
        '$catalogRoot/pubspec.yaml',
        '$catalogRoot/pubspec.lock',
        '$catalogRoot/build.yaml',
      }.contains(path) ||
      path.startsWith('$catalogRoot/assets/')) {
    return _runAllCatalog(path, 'catalog config');
  }
  if (path.startsWith('$catalogRoot/')) return _noCatalogTests;
  return _selectPackagePathForCatalog(path, index);
}

TestSelection _selectCatalogTestFile(String path, _CatalogIndex index) {
  if (!path.endsWith('.dart')) return _noCatalogTests;
  if (!path.endsWith(_testSuffix)) {
    return _runAllCatalog(path, 'catalog test support');
  }
  if (!index.catalogSources.containsKey(path)) return _noCatalogTests;
  return TestSelection(runAll: false, reasons: {path: 'changed test'});
}

TestSelection _selectCatalogLibFile(String path, _CatalogIndex index) {
  final relative = path.substring(_catalogLibDir.length);
  const shared = ['kit/', 'shell/', 'builder/'];
  if (relative == 'components.g.dart' || shared.any(relative.startsWith)) {
    return _runAllCatalog(path, 'catalog shared');
  }
  if (!path.endsWith('.dart')) return _noCatalogTests;
  if (!index.catalogSources.containsKey(path)) {
    return _runAllCatalog(path, 'deleted catalog file');
  }
  return _selectReaching([path], path, index, 'import');
}

TestSelection _selectPackagePathForCatalog(String path, _CatalogIndex index) {
  final affectsCatalog =
      path.startsWith('assets/') ||
      path.startsWith('lib/') ||
      const {'pubspec.yaml', 'l10n.yaml', 'build.yaml'}.contains(path);
  if (!affectsCatalog) return _noCatalogTests;
  final trigger = _runAllTrigger(path);
  if (trigger != null) return _runAllCatalog(path, trigger);
  if (!path.endsWith('.dart')) return _noCatalogTests;
  return _selectPackageLibForCatalog(path, index);
}

TestSelection _selectPackageLibForCatalog(String path, _CatalogIndex index) {
  if (!index.packageSources.containsKey(path)) {
    return _runAllCatalog(path, 'deleted lib file');
  }
  if (index.unitOf(path).directives.any(_isExport)) {
    return _runAllCatalog(path, 'barrel');
  }
  if (index.loadsThroughConfig(path)) {
    return _runAllCatalog(path, 'catalog test config');
  }
  final reached = index.reachedFrom(path);
  if (index.hasUnnamedExtension(reached)) {
    return _runAllCatalog(path, 'extension');
  }
  return _selectReaching(index.seedsFor(reached), path, index, 'package $path');
}

/// The catalog tests that reach [starts], or the whole suite when they reach
/// the test config, which every catalog test runs through.
TestSelection _selectReaching(
  Iterable<String> starts,
  String path,
  _CatalogIndex index,
  String reason,
) {
  final reaching = index.filesReaching(starts);
  if (reaching.contains(_catalogTestConfig)) {
    return _runAllCatalog(path, 'catalog test config');
  }
  return TestSelection(
    runAll: false,
    reasons: {
      for (final test in reaching.where(_isCatalogTest).toList()..sort())
        test: reason,
    },
  );
}

/// The catalog's import graph and the identifier indexes, each built on first
/// use and once.
class _CatalogIndex {
  new(this.catalogSources, this.packageSources);

  final Map<String, String> catalogSources;
  final Map<String, String> packageSources;
  final _units = <String, CompilationUnit>{};

  static final _identifier = RegExp(r'[A-Za-z_$][\w$]*');

  late final Map<String, _CatalogLinks> _links = {
    for (final entry in catalogSources.entries)
      entry.key: _CatalogLinks.parse(entry.key, entry.value),
  };

  late final Map<String, Set<String>> _importers = _invertLinks();

  late final Map<String, Set<String>> _catalogIdentifiers = {
    for (final entry in catalogSources.entries)
      entry.key: _identifiersOf(entry.value),
  };

  late final Map<String, List<String>> _packageFilesNaming = _invertNames();

  CompilationUnit unitOf(String packagePath) => _units.putIfAbsent(
    packagePath,
    () => parseString(
      content: packageSources[packagePath]!,
      throwIfDiagnostics: false,
    ).unit,
  );

  /// [starts] and every catalog file that reaches one through imports,
  /// exports, and parts.
  Set<String> filesReaching(Iterable<String> starts) {
    final seen = {...starts};
    final queue = [...seen];
    while (queue.isNotEmpty) {
      for (final importer
          in _importers[queue.removeLast()] ?? const <String>{}) {
        if (seen.add(importer)) queue.add(importer);
      }
    }
    return seen;
  }

  /// The package files [start] reaches: its library with every part, and each
  /// file that names a public name of a file already reached, until no file
  /// is added.
  Set<String> reachedFrom(String start) {
    final reached = {start};
    final queue = [start];
    final named = <String>{};
    void reach(String file) {
      if (packageSources.containsKey(file) && reached.add(file)) {
        queue.add(file);
      }
    }

    while (queue.isNotEmpty) {
      final file = queue.removeLast();
      _libraryLinks(file).forEach(reach);
      for (final name in followedNames(file)) {
        if (!named.add(name)) continue;
        (_packageFilesNaming[name] ?? const <String>[]).forEach(reach);
      }
    }
    return reached;
  }

  /// The owner library of the part [file], and the parts of the library
  /// [file], as package-relative paths.
  Iterable<String> _libraryLinks(String file) sync* {
    for (final directive in unitOf(file).directives) {
      final uri = switch (directive) {
        PartDirective(:final uri) => uri.stringValue,
        PartOfDirective(:final uri) => uri?.stringValue,
        _ => null,
      };
      if (uri != null) yield Uri.parse(file).resolve(uri).path;
    }
  }

  /// Whether the package file [path] is one the test config imports, directly
  /// or through the imports, exports, and parts of the package files it
  /// imports; every catalog test loads through the config.
  bool loadsThroughConfig(String path) => _configFiles.contains(path);

  late final Set<String> _configFiles = _forwardClosure(
    _links[_catalogTestConfig]?.packageFiles ?? const <String>{},
  );

  /// The package files [starts] import, export, or take parts from, directly
  /// or not. The package barrel adds nothing: it re-exports the whole
  /// package, which would make every file one every test loads.
  Set<String> _forwardClosure(Iterable<String> starts) {
    final seen = <String>{};
    final queue = [...starts];
    while (queue.isNotEmpty) {
      final file = queue.removeLast();
      final source = packageSources[file];
      if (source == null || _isPackageBarrel(file)) continue;
      if (!seen.add(file)) continue;
      final links = _CatalogLinks.parse(file, source);
      queue.addAll([...links.catalogFiles, ...links.packageFiles]);
    }
    return seen;
  }

  /// Whether [file] is the public library or re-exports it.
  bool _isPackageBarrel(String file) {
    const publicLibrary = '$_packageUriPrefix$_packageName.dart';
    return file == 'lib/$_packageName.dart' ||
        unitOf(file).directives
            .whereType<ExportDirective>()
            .any((directive) => directive.uri.stringValue == publicLibrary);
  }

  /// The names [file] leads the closure to: its public top-level names and
  /// the public member names of its extensions, which callers use without
  /// naming the extension.
  Set<String> followedNames(String file) => {
    ..._publicNames(unitOf(file)),
    for (final extension in _publicExtensions(file))
      ..._publicMemberNames(extension),
  };

  Iterable<ExtensionDeclaration> _publicExtensions(String file) =>
      unitOf(file).declarations
          .whereType<ExtensionDeclaration>()
          .where(_isPublicExtension);

  /// Whether one of the extensions [files] declare has no member a catalog
  /// file could name.
  bool hasUnnamedExtension(Set<String> files) => files.any(
    (file) =>
        _publicExtensions(file)
            .any((extension) => _publicMemberNames(extension).isEmpty),
  );

  /// The catalog files that import one of the package [files] or name one of
  /// their followed names.
  List<String> seedsFor(Set<String> files) {
    final names = {for (final file in files) ...followedNames(file)};
    return [
      for (final entry in _catalogIdentifiers.entries)
        if (entry.key != _catalogTestConfig &&
            (_links[entry.key]!.packageFiles.any(files.contains) ||
                names.any(entry.value.contains)))
          entry.key,
    ];
  }

  Map<String, Set<String>> _invertLinks() {
    final importers = <String, Set<String>>{};
    for (final entry in _links.entries) {
      for (final target in entry.value.catalogFiles) {
        importers.putIfAbsent(target, () => {}).add(entry.key);
      }
    }
    return importers;
  }

  Map<String, List<String>> _invertNames() {
    final naming = <String, List<String>>{};
    for (final entry in packageSources.entries) {
      for (final name in _identifiersOf(entry.value)) {
        (naming[name] ??= []).add(entry.key);
      }
    }
    return naming;
  }

  static Set<String> _identifiersOf(String source) => {
    for (final match in _identifier.allMatches(source)) match[0]!,
  };
}

/// The files a catalog file's `import`, `export`, and `part` URIs lead to.
class _CatalogLinks {
  const new({required this.catalogFiles, required this.packageFiles});

  /// Reads the directive URIs of [source], the file at package-relative
  /// [path]: a catalog package URI or a relative URI leads to a catalog file,
  /// a package URI to a `lib/` file, and any other scheme nowhere.
  factory parse(String path, String source) {
    final catalogFiles = <String>{};
    final packageFiles = <String>{};
    final unit = parseString(content: source, throwIfDiagnostics: false).unit;
    for (final uri in unit.directives.expand(_directiveUris)) {
      if (uri.startsWith(_catalogUriPrefix)) {
        catalogFiles.add(
          '$_catalogLibDir${uri.substring(_catalogUriPrefix.length)}',
        );
      } else if (uri.startsWith(_packageUriPrefix)) {
        packageFiles.add('lib/${uri.substring(_packageUriPrefix.length)}');
      } else if (!Uri.parse(uri).hasScheme) {
        catalogFiles.add(Uri.parse(path).resolve(uri).path);
      }
    }
    return _CatalogLinks(
      catalogFiles: catalogFiles,
      packageFiles: packageFiles,
    );
  }

  final Set<String> catalogFiles;
  final Set<String> packageFiles;
}

/// The URIs [directive] names, conditional ones included.
Iterable<String> _directiveUris(Directive directive) => switch (directive) {
  NamespaceDirective(:final uri, :final configurations) => [
    ?uri.stringValue,
    for (final configuration in configurations) ?configuration.uri.stringValue,
  ],
  PartDirective(:final uri) => [?uri.stringValue],
  _ => const [],
};
