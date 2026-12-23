import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/no_deprecated_before_release.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoDeprecatedBeforeReleaseTest);
    defineReflectiveTests(NoDeprecatedInExampleTest);
  });
}

@reflectiveTest
class NoDeprecatedBeforeReleaseTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoDeprecatedBeforeRelease();
    super.setUp();
  }

  /// Writes [source] to `lib/a.dart` and expects one lint on [annotation].
  Future<void> _assertReported(String source, String annotation) {
    final path = '$testPackageLibPath/a.dart';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(source.indexOf(annotation), annotation.length),
    ]);
  }

  Future<void> test_deprecatedAnnotationInLibIsReported() =>
      _assertReported("@Deprecated('x') void f() {}", "@Deprecated('x')");

  Future<void> test_lowercaseDeprecatedIsReported() =>
      _assertReported('@deprecated void f() {}', '@deprecated');

  Future<void> test_prefixedDeprecatedIsReported() => _assertReported(
    "import 'dart:core' as core;\n@core.Deprecated('x') void f() {}",
    "@core.Deprecated('x')",
  );

  Future<void> test_namedDeprecatedConstructorIsReported() => _assertReported(
    '@Deprecated.extend() class A {}',
    '@Deprecated.extend()',
  );

  Future<void> test_deprecatedInTestIsNotReported() {
    final path = '$testPackageRootPath/test/a_test.dart';
    newFile(path, "@Deprecated('x') void f() {}");
    return assertNoDiagnosticsInFile(path);
  }

  Future<void> test_deprecatedInACommentIsNotReported() {
    final path = '$testPackageLibPath/a.dart';
    newFile(path, "// @Deprecated('x')\nvoid f() {}");
    return assertNoDiagnosticsInFile(path);
  }
}

@reflectiveTest
class NoDeprecatedInExampleTest extends AnalysisRuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  @override
  void setUp() {
    rule = NoDeprecatedBeforeRelease();
    super.setUp();
  }

  Future<void> test_deprecatedInAnAppIsNotReported() {
    final path = '$testPackageLibPath/a.dart';
    newFile(path, "@Deprecated('x') void f() {}");
    return assertNoDiagnosticsInFile(path);
  }
}
