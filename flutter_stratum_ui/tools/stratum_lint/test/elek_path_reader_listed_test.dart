import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules.dart';
import 'package:stratum_lint/src/rules/elek_path_reader_listed.dart';
import 'package:test/test.dart' as plain;
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  plain.test('a list is read once however often it is asked about', () {
    final cache = ListedPathsCache();
    var reads = 0;
    String read() {
      reads++;
      return '# comment\n\n a/b_test.dart  \n';
    }

    plain.expect(cache.of('list.txt', read), {'a/b_test.dart'});
    plain.expect(cache.of('list.txt', read), {'a/b_test.dart'});
    plain.expect(reads, 1);
  });

  plain.test('the always-run list moves the runner cache', () {
    plain.expect(ruleReadFiles, plain.contains('tools/elek_always_run.txt'));
  });

  defineReflectiveSuite(() {
    defineReflectiveTests(ElekPathReaderListedTest);
    defineReflectiveTests(ElekPathReaderListedInWidgetbookTest);
    defineReflectiveTests(ElekPathReaderListedInExampleTest);
  });
}

const _quiet =
    '// ignore_for_file: unused_import, unused_element, '
    'unused_local_variable\nimport \'dart:io\';\n';

abstract class _RuleTestBase extends AnalysisRuleTest {
  /// The analyzed test file.
  String get testPath => '$testPackageRootPath/test/a_test.dart';

  /// The test file's line in the list, relative to the repo root.
  String get listEntry => 'test/test/a_test.dart';

  @override
  void setUp() {
    rule = ElekPathReaderListed();
    newPackage('flutter_stratum_ui')
      ..addFile('lib/src/src.dart', "export 'a.dart';")
      ..addFile('lib/src/a.dart', 'class A {}');
    newFile('$testPackageLibPath/src/a.dart', 'class A {}');
    newFile('$testPackageLibPath/src/a/a.dart', "export 'c.dart';");
    newFile('$testPackageLibPath/src/a/c.dart', 'class C {}');
    newFile(
      '$workspaceRootPath/flutter_stratum_ui/lib/src/src.dart',
      "export 'a.dart';",
    );
    newFile(
      '$workspaceRootPath/flutter_stratum_ui/lib/src/a.dart',
      'class A {}',
    );
    writeList('');
    super.setUp();
  }

  void writeList(String content) =>
      newFile('$workspaceRootPath/tools/elek_always_run.txt', content);

  Future<void> expectLintsIn(
    String path,
    String source,
    List<String> literals,
  ) {
    newFile(path, '$_quiet$source');
    return assertDiagnosticsInFile(path, [
      for (final literal in literals)
        lint(_quiet.length + source.indexOf(literal), literal.length),
    ]);
  }

  Future<void> expectLints(String source, List<String> literals) =>
      expectLintsIn(testPath, source, literals);

  Future<void> expectCleanIn(String path, String source) {
    newFile(path, '$_quiet$source');
    return assertNoDiagnosticsInFile(path);
  }

  Future<void> expectClean(String source) => expectCleanIn(testPath, source);
}

@reflectiveTest
class ElekPathReaderListedTest extends _RuleTestBase {
  Future<void> test_unlistedFileReadingLibIsReported() =>
      expectLints("final a = File('lib/src/a.dart');", ["'lib/src/a.dart'"]);

  Future<void> test_listedFileIsNotReported() {
    writeList('$listEntry\n');
    return expectClean("final a = File('lib/src/a.dart');");
  }

  Future<void> test_commentedOutEntryIsNotListed() {
    writeList('# $listEntry\n');
    return expectLints("final a = File('lib/src/a.dart');", [
      "'lib/src/a.dart'",
    ]);
  }

  Future<void> test_entryWithTrailingSpacesIsListed() {
    writeList('$listEntry   \n');
    return expectClean("final a = File('lib/src/a.dart');");
  }

  Future<void> test_listIsReadOncePerRun() async {
    writeList('test/test/a_test.dart\ntest/test/b_test.dart\n');
    await expectClean("final a = File('lib/src/a.dart');");
    resourceProvider
        .getFile('$workspaceRootPath/tools/elek_always_run.txt')
        .writeAsStringSync('');
    return expectCleanIn(
      '$testPackageRootPath/test/b_test.dart',
      "final a = File('lib/src/a.dart');",
    );
  }

  Future<void> test_everyReadRootIsAReadOutsideLib() => expectLints(
    '''
final a = [
  Directory('tools'),
  File('../apps/example/a.yaml'),
  File('skills/a/SKILL.md'),
  Directory('../tools'),
  File('../../flutter_stratum_ui/lib/a.dart'),
  File('../apps/widgetbook/lib/a.dart'),
];''',
    [
      "'tools'",
      "'../apps/example/a.yaml'",
      "'skills/a/SKILL.md'",
      "'../tools'",
      "'../../flutter_stratum_ui/lib/a.dart'",
      "'../apps/widgetbook/lib/a.dart'",
    ],
  );

  Future<void> test_exportLineHelperIsARead() => expectLints(
    '''
List<String> exportLinesMatching(RegExp pattern) => [];
final a = exportLinesMatching(RegExp(r'a'));''',
    ["exportLinesMatching(RegExp(r'a'))"],
  );

  Future<void> test_readOfAnImportedFileIsNotARead() => expectClean('''
import 'package:test/src/a.dart';
final a = File('lib/src/a.dart');''');

  Future<void> test_assetOrInterpolatedPathIsNotARead() => expectClean(r'''
const dir = 'x';
final a = [File('assets/themes/a.yaml'), File('$dir/lib.dart')];''');

  Future<void> test_pathOnlyStartingLikeARootIsNotARead() =>
      expectClean("final a = [File('library/a.dart'), File('toolsbox')];");

  Future<void> test_packageBarrelNamedInAStringIsReported() {
    const source = '''
const s = \'\'\'
import 'package:flutter_stratum_ui/src/src.dart';
\'\'\';''';
    return expectLints(source, [
      "'''\nimport 'package:flutter_stratum_ui/src/src.dart';\n'''",
    ]);
  }

  Future<void> test_relativeBarrelNamedInAStringIsReported() {
    const source = '''
const s = \'\'\'
export '../lib/src/a/a.dart';
\'\'\';''';
    return expectLints(source, ["'''\nexport '../lib/src/a/a.dart';\n'''"]);
  }

  Future<void> test_listedFileNamingABarrelInAStringIsNotReported() {
    writeList('$listEntry\n');
    return expectClean('''
const s = \'\'\'
export '../lib/src/a/a.dart';
\'\'\';''');
  }

  Future<void> test_nonBarrelStringAndRealDirectiveAreNotReported() =>
      expectClean('''
import 'package:flutter_stratum_ui/src/src.dart';
const s = \'\'\'
import 'package:flutter_stratum_ui/src/a.dart';
\'\'\';''');

  Future<void> test_noListFolderReportsNothing() {
    deleteFile('$workspaceRootPath/tools/elek_always_run.txt');
    return expectClean("final a = File('lib/src/a.dart');");
  }

  Future<void> test_libFileIsNotChecked() => expectCleanIn(
    '$testPackageLibPath/a.dart',
    "final a = File('lib/src/a.dart');",
  );

  Future<void> test_fileOutsideTestFolderIsNotChecked() => expectCleanIn(
    '$testPackageRootPath/tool/t_test.dart',
    "final a = File('lib/src/a.dart');",
  );

  Future<void> test_helperInsideTestFolderIsNotChecked() => expectCleanIn(
    '$testPackageRootPath/test/helper.dart',
    "final a = File('lib/src/a.dart');",
  );
}

@reflectiveTest
class ElekPathReaderListedInWidgetbookTest extends _RuleTestBase {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/widgetbook';

  @override
  String get listEntry => 'apps/widgetbook/test/a_test.dart';

  Future<void> test_unlistedFileReadingTheSisterLibIsReported() => expectLints(
    "final a = File('../../flutter_stratum_ui/lib/a.dart');",
    ["'../../flutter_stratum_ui/lib/a.dart'"],
  );

  Future<void> test_listedFileIsNotReported() {
    writeList('$listEntry\n');
    return expectClean("final a = File('lib/a.dart');");
  }

  Future<void> test_readOfAnImportedSisterFileIsNotARead() {
    newFile('$workspaceRootPath/flutter_stratum_ui/lib/a.dart', 'class A {}');
    return expectClean('''
import '../../../flutter_stratum_ui/lib/a.dart';
final a = File('../../flutter_stratum_ui/lib/a.dart');''');
  }
}

@reflectiveTest
class ElekPathReaderListedInExampleTest extends _RuleTestBase {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  Future<void> test_testFileOfTheExampleIsNotChecked() =>
      expectClean("final a = File('lib/src/a.dart');");
}
