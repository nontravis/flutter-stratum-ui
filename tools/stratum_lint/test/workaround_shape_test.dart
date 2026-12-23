import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/workaround_shape.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(WorkaroundShapeTest);
    defineReflectiveTests(WorkaroundShapeInExampleTest);
  });
}

/// Shared setup: the rule and the assertions on one written file.
abstract class _ShapeTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = WorkaroundShape();
    super.setUp();
  }

  /// Writes [source] and expects one lint spanning [block].
  Future<void> assertReported(
    String source,
    String block, {
    String relativePath = 'lib/a.dart',
  }) {
    final path = '$testPackageRootPath/$relativePath';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(source.indexOf(block), block.length),
    ]);
  }

  Future<void> assertNotReported(
    String source, {
    String relativePath = 'lib/a.dart',
  }) {
    final path = '$testPackageRootPath/$relativePath';
    newFile(path, source);
    return assertNoDiagnosticsInFile(path);
  }
}

@reflectiveTest
class WorkaroundShapeTest extends _ShapeTest {
  Future<void> test_wellFormedWorkaroundPasses() =>
      assertNotReported('// WORKAROUND: x; remove when y\n');

  Future<void> test_conditionSplitAcrossLinesPasses() =>
      assertNotReported('// WORKAROUND: x; remove\n// when y\n');

  Future<void> test_docCommentWorkaroundPassesWithCondition() =>
      assertNotReported('/// WORKAROUND: x; remove when y\nconst a = 1;\n');

  Future<void> test_blockCommentConditionSplitAcrossStarLinesPasses() =>
      assertNotReported('/*\n * WORKAROUND: x; remove\n * when y\n */\n');

  Future<void> test_conditionInAnyCasePasses() =>
      assertNotReported('// WORKAROUND: x. Remove When y\n');

  Future<void> test_bareMentionOfAMarkerIsNotAWorkaround() =>
      assertNotReported('// Same cause as the WORKAROUND above.\n');

  Future<void> test_markerAfterOtherTextIsChecked() =>
      assertReported('// Why. WORKAROUND: x\n', '// Why. WORKAROUND: x');

  Future<void> test_workaroundWithoutConditionIsReported() =>
      assertReported('// WORKAROUND: x\nconst a = 1;\n', '// WORKAROUND: x');

  Future<void> test_theReportSpansTheWholeBlock() => assertReported(
    '// WORKAROUND: x\n// and more\nconst a = 1;\n',
    '// WORKAROUND: x\n// and more',
  );

  Future<void> test_conditionInASeparateBlockDoesNotCount() => assertReported(
    '// WORKAROUND: x\n\n// remove when y\n',
    '// WORKAROUND: x',
  );

  Future<void> test_conditionInADocCommentBelowDoesNotCount() => assertReported(
    '// WORKAROUND: x\n/// remove when y\nconst a = 1;\n',
    '// WORKAROUND: x',
  );

  Future<void> test_conditionInABlockCommentBelowDoesNotCount() =>
      assertReported(
        '// WORKAROUND: x\n/* remove when y */\n',
        '// WORKAROUND: x',
      );

  Future<void> test_blockCommentWorkaroundIsChecked() =>
      assertReported('/* WORKAROUND: x */\n', '/* WORKAROUND: x */');

  Future<void> test_commentInsideABodyIsChecked() =>
      assertReported('void f() {\n  // WORKAROUND: x\n}\n', '// WORKAROUND: x');

  Future<void> test_testFilesAreChecked() => assertReported(
    '// WORKAROUND: x\n',
    '// WORKAROUND: x',
    relativePath: 'test/a_test.dart',
  );

  Future<void> test_filesOutsideLibAndTestAreNotChecked() =>
      assertNotReported('// WORKAROUND: x\n', relativePath: 'tool/a.dart');
}

@reflectiveTest
class WorkaroundShapeInExampleTest extends _ShapeTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  Future<void> test_anAppFileIsChecked() =>
      assertReported('// WORKAROUND: x\n', '// WORKAROUND: x');
}
