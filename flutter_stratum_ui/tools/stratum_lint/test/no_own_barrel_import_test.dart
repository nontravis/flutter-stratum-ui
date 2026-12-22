import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/no_own_barrel_import.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoOwnBarrelImportTest);
  });
}

@reflectiveTest
class NoOwnBarrelImportTest extends AnalysisRuleTest {
  static const _quiet = '// ignore_for_file: unused_import\n';

  String get _importer => '$testPackageLibPath/src/b/b.dart';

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
  void _writeFolderA({String barrel = "export 'c.dart';"}) {
    newFile('$testPackageLibPath/src/a/a.dart', barrel);
    newFile('$testPackageLibPath/src/a/c.dart', 'class C {}');
  }

  /// Writes the importer and expects one lint on each of [literals].
  Future<void> _expectLints(String source, List<String> literals) {
    newFile(_importer, '$_quiet$source');
    return assertDiagnosticsInFile(_importer, [
      for (final literal in literals)
        lint(_quiet.length + source.indexOf(literal), literal.length),
    ]);
  }

  Future<void> _expectClean(String source) {
    newFile(_importer, '$_quiet$source');
    return assertNoDiagnosticsInFile(_importer);
  }

  Future<void> test_packageBarrelIsReported() => _expectLints(
    "import 'package:flutter_stratum_ui/src/src.dart';",
    ["'package:flutter_stratum_ui/src/src.dart'"],
  );

  Future<void> test_relativeFolderBarrelIsReported() {
    _writeFolderA();
    return _expectLints("import '../a/a.dart';", ["'../a/a.dart'"]);
  }

  Future<void> test_barrelNamedOnlyInAConfigurationBranchIsReported() {
    _writeFolderA();
    newFile('$testPackageLibPath/src/b/stub.dart', 'class Stub {}');
    return _expectLints(
      "import 'stub.dart' if (dart.library.io) '../a/a.dart';",
      ["'../a/a.dart'"],
    );
  }

  Future<void> test_declaringFileIsNotReported() {
    _writeFolderA();
    return _expectClean("import '../a/c.dart';");
  }

  Future<void> test_conditionalExportShimIsNotABarrel() {
    _writeFolderA(
      barrel: "export 'c.dart' if (dart.library.js_interop) 'c.dart';",
    );
    return _expectClean("import '../a/a.dart';");
  }

  Future<void> test_libraryThatDeclaresAndExportsIsNotABarrel() {
    _writeFolderA(barrel: "export 'c.dart';\nclass Own {}");
    return _expectClean("import '../a/a.dart';");
  }

  Future<void> test_importInsideAStringLiteralIsNotADirective() =>
      _expectClean('''
const s = \'\'\'
import 'package:flutter_stratum_ui/src/src.dart';
\'\'\';
''');

  Future<void> test_barrelOfAnotherPackageIsNotReported() =>
      _expectClean("import 'package:other/other.dart';");
}
