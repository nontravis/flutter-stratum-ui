import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/value_model.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ValueModelTest);
    defineReflectiveTests(ValueModelInExampleTest);
  });
}

const _annotations =
    'const valueModel = Object(); const freezed = Object(); '
    'const themeModel = Object(); class Freezed { const Freezed(); }';

@reflectiveTest
class ValueModelTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = ValueModel();
    super.setUp();
    newFile('$testPackageLibPath/annotations.dart', _annotations);
    newFile('$testPackageLibPath/src/components/control/b.dart', 'class B {}');
    newFile('$testPackageLibPath/src/components/common/c.dart', 'class C {}');
  }

  /// Writes `lib/<libPath>` with [annotation] on a class and, unless
  /// [withPart] is false, its freezed part; returns the source.
  String _model(
    String libPath, {
    String annotation = '@valueModel',
    String imports = '',
    bool withPart = true,
  }) {
    final slash = libPath.lastIndexOf('/');
    final name = libPath.substring(slash + 1, libPath.length - '.dart'.length);
    final part = withPart ? "part 'generated/$name.freezed.dart';\n" : '';
    if (withPart) {
      newFile(
        '$testPackageLibPath/${libPath.substring(0, slash)}/generated/'
            '$name.freezed.dart',
        "part of '../$name.dart';",
      );
    }
    final source =
        '// ignore_for_file: unused_import\n'
        "import 'package:test/annotations.dart';\n"
        '$imports$part\n$annotation\nclass A {}\n';
    newFile('$testPackageLibPath/$libPath', source);
    return source;
  }

  String _path(String libPath) => '$testPackageLibPath/$libPath';

  Future<void> test_valueModelInAComponentModelFolderPasses() {
    const libPath = 'src/components/common/model/a/a.dart';
    _model(libPath);
    return assertNoDiagnosticsInFile(_path(libPath));
  }

  Future<void> test_plainFreezedIsReported() {
    const libPath = 'src/themes/a.dart';
    final source = _model(libPath, annotation: '@freezed');
    return assertDiagnosticsInFile(_path(libPath), [
      lint(source.indexOf('@freezed'), '@freezed'.length),
    ]);
  }

  Future<void> test_freezedConstructorIsReported() {
    const libPath = 'src/themes/a.dart';
    final source = _model(libPath, annotation: '@Freezed()');
    return assertDiagnosticsInFile(_path(libPath), [
      lint(
        source.indexOf('@Freezed()'),
        '@Freezed()'.length,
        messageContainsAll: ['@valueModel'],
      ),
    ]);
  }

  Future<void> test_themeModelIsReported() {
    const libPath = 'src/themes/a.dart';
    final source = _model(libPath, annotation: '@themeModel');
    return assertDiagnosticsInFile(_path(libPath), [
      lint(source.indexOf('@themeModel'), '@themeModel'.length),
    ]);
  }

  Future<void> test_prefixedFreezedBesideAValueModelIsReported() {
    const libPath = 'src/themes/a.dart';
    final source = _model(
      libPath,
      annotation: '@valueModel\nclass B {}\n\n@fa.freezed',
      imports: "import 'package:test/annotations.dart' as fa;\n",
    );
    return assertDiagnosticsInFile(_path(libPath), [
      lint(source.indexOf('@fa.freezed'), '@fa.freezed'.length),
    ]);
  }

  Future<void> test_byWindowSizeMayKeepFreezed() {
    const libPath = 'src/themes/config/by_window_size.dart';
    _model(libPath, annotation: '@Freezed()');
    return assertNoDiagnosticsInFile(_path(libPath));
  }

  Future<void> test_anotherFileInThatFolderMayNotKeepFreezed() {
    const libPath = 'src/themes/config/other.dart';
    final source = _model(libPath, annotation: '@Freezed()');
    return assertDiagnosticsInFile(_path(libPath), [
      lint(source.indexOf('@Freezed()'), '@Freezed()'.length),
    ]);
  }

  Future<void> test_freezedPartWithNoValueModelIsReported() {
    const libPath = 'src/themes/a.dart';
    const part = "part 'generated/a.freezed.dart';";
    final source = _model(libPath, annotation: '');
    return assertDiagnosticsInFile(_path(libPath), [
      lint(source.indexOf(part), part.length),
    ]);
  }

  Future<void> test_valueModelOutsideTheFoldersIsReported() {
    const libPath = 'src/components/feedback/a.dart';
    final source = _model(libPath);
    return assertDiagnosticsInFile(_path(libPath), [
      lint(
        source.indexOf('@valueModel'),
        '@valueModel'.length,
        messageContainsAll: ['lives in'],
      ),
    ]);
  }

  Future<void> test_modelImportingACategoryComponentMayLiveBesideIt() {
    const libPath = 'src/components/feedback/x/x.dart';
    _model(libPath, imports: "import '../../control/b.dart';\n");
    return assertNoDiagnosticsInFile(_path(libPath));
  }

  Future<void> test_modelExportingACategoryComponentMayLiveBesideIt() {
    const libPath = 'src/components/feedback/x/x.dart';
    _model(libPath, imports: "export '../../control/b.dart';\n");
    return assertNoDiagnosticsInFile(_path(libPath));
  }

  Future<void> test_modelImportingOnlyCommonIsMisplaced() {
    const libPath = 'src/components/feedback/x/x.dart';
    final source = _model(libPath, imports: "import '../../common/c.dart';\n");
    return assertDiagnosticsInFile(_path(libPath), [
      lint(
        source.indexOf('@valueModel'),
        '@valueModel'.length,
        messageContainsAll: ['lives in'],
      ),
    ]);
  }

  Future<void> test_themesApplicationAnimationsAndModelRootAreAllowed() async {
    const libPaths = [
      'src/themes/a.dart',
      'src/application/a.dart',
      'src/animations/a.dart',
      'src/components/common/model/a.dart',
    ];
    for (final libPath in libPaths) {
      _model(libPath);
    }
    for (final libPath in libPaths) {
      await assertNoDiagnosticsInFile(_path(libPath));
    }
  }

  Future<void> test_aFreezedModelUnderTestIsNotChecked() {
    newFile(
      '$testPackageRootPath/test/generated/a.freezed.dart',
      "part of '../a.dart';",
    );
    final path = '$testPackageRootPath/test/a.dart';
    newFile(path, "part 'generated/a.freezed.dart';\n");
    return assertNoDiagnosticsInFile(path);
  }

  Future<void> test_fileWithoutAFreezedPartIsNotChecked() {
    const libPath = 'src/components/feedback/a.dart';
    _model(libPath, withPart: false);
    return assertNoDiagnosticsInFile(_path(libPath));
  }
}

@reflectiveTest
class ValueModelInExampleTest extends AnalysisRuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  @override
  void setUp() {
    rule = ValueModel();
    super.setUp();
  }

  Future<void> test_aFreezedModelOfAnAppIsNotChecked() {
    newFile(
      '$testPackageLibPath/generated/a.freezed.dart',
      "part of '../a.dart';",
    );
    final path = '$testPackageLibPath/a.dart';
    newFile(path, "part 'generated/a.freezed.dart';\n");
    return assertNoDiagnosticsInFile(path);
  }
}
