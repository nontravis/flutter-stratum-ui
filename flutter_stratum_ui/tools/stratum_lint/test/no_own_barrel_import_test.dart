import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/no_own_barrel_import.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoOwnBarrelImportTest);
    defineReflectiveTests(NoOwnBarrelImportInWidgetbookTest);
    defineReflectiveTests(NoOwnBarrelImportInExampleTest);
  });
}

const _packageBarrel = "import 'package:flutter_stratum_ui/src/src.dart';";
const _packageBarrelLiteral = "'package:flutter_stratum_ui/src/src.dart'";

abstract class _RuleTestBase extends AnalysisRuleTest {
  static const _quiet = '// ignore_for_file: unused_import\n';

  /// The file that holds the import under test.
  String get importer => '$testPackageLibPath/src/b/b.dart';

  @override
  void setUp() {
    rule = NoOwnBarrelImport();
    newPackage('flutter_stratum_ui')
      ..addFile('lib/src/src.dart', "export 'a.dart';")
      ..addFile('lib/src/a.dart', 'class A {}');
    newPackage('other')
      ..addFile('lib/other.dart', "export 'b.dart';")
      ..addFile('lib/b.dart', 'class B {}');
    super.setUp();
  }

  /// Writes folder `a` with [barrel] as its `a.dart` and one declaring file.
  void writeFolderA({String barrel = "export 'c.dart';"}) {
    newFile('$testPackageLibPath/src/a/a.dart', barrel);
    newFile('$testPackageLibPath/src/a/c.dart', 'class C {}');
  }

  /// Writes [path] and expects one lint on each of [literals].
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
      expectLintsIn(importer, source, literals);

  Future<void> expectCleanIn(String path, String source) {
    newFile(path, '$_quiet$source');
    return assertNoDiagnosticsInFile(path);
  }

  Future<void> expectClean(String source) => expectCleanIn(importer, source);
}

@reflectiveTest
class NoOwnBarrelImportTest extends _RuleTestBase {
  Future<void> test_packageBarrelIsReported() =>
      expectLints(_packageBarrel, [_packageBarrelLiteral]);

  Future<void> test_relativeFolderBarrelIsReported() {
    writeFolderA();
    return expectLints("import '../a/a.dart';", ["'../a/a.dart'"]);
  }

  Future<void> test_barrelNamedOnlyInAConfigurationBranchIsReported() {
    writeFolderA();
    newFile('$testPackageLibPath/src/b/stub.dart', 'class Stub {}');
    return expectLints(
      "import 'stub.dart' if (dart.library.io) '../a/a.dart';",
      ["'../a/a.dart'"],
    );
  }

  Future<void> test_declaringFileIsNotReported() {
    writeFolderA();
    return expectClean("import '../a/c.dart';");
  }

  Future<void> test_conditionalExportShimIsNotABarrel() {
    writeFolderA(
      barrel: "export 'c.dart' if (dart.library.js_interop) 'c.dart';",
    );
    return expectClean("import '../a/a.dart';");
  }

  Future<void> test_libraryThatDeclaresAndExportsIsNotABarrel() {
    writeFolderA(barrel: "export 'c.dart';\nclass Own {}");
    return expectClean("import '../a/a.dart';");
  }

  Future<void> test_importInsideAStringLiteralIsNotADirective() =>
      expectClean('''
const s = \'\'\'
import 'package:flutter_stratum_ui/src/src.dart';
\'\'\';
''');

  Future<void> test_barrelOfAnotherPackageIsNotReported() =>
      expectClean("import 'package:other/other.dart';");

  Future<void> test_testFileOfThePackageIsCovered() => expectLintsIn(
    '$testPackageRootPath/test/b_test.dart',
    _packageBarrel,
    [_packageBarrelLiteral],
  );

  Future<void> test_fileOutsideLibAndTestIsNotCovered() =>
      expectCleanIn('$testPackageRootPath/tool/t.dart', _packageBarrel);
}

@reflectiveTest
class NoOwnBarrelImportInWidgetbookTest extends _RuleTestBase {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/widgetbook';

  @override
  String get importer => '$testPackageRootPath/test/b_test.dart';

  Future<void> test_packageBarrelIsReported() =>
      expectLints(_packageBarrel, [_packageBarrelLiteral]);

  Future<void> test_relativeBarrelOfTheSisterPackageIsReported() {
    newFile(
      '$workspaceRootPath/flutter_stratum_ui/lib/src/a/a.dart',
      "export 'c.dart';",
    );
    newFile(
      '$workspaceRootPath/flutter_stratum_ui/lib/src/a/c.dart',
      'class C {}',
    );
    const uri = "'../../../flutter_stratum_ui/lib/src/a/a.dart'";
    return expectLints('import $uri;', [uri]);
  }

  Future<void> test_exportOnlyFileOfTheCatalogItselfIsNotReported() {
    newFile('$testPackageLibPath/own/own.dart', "export 'c.dart';");
    newFile('$testPackageLibPath/own/c.dart', 'class C {}');
    return expectClean("import '../lib/own/own.dart';");
  }
}

@reflectiveTest
class NoOwnBarrelImportInExampleTest extends _RuleTestBase {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  Future<void> test_packageBarrelIsNotReported() => expectClean(_packageBarrel);
}
