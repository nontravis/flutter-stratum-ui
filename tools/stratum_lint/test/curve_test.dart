import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/curve.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(StratumCurveTest);
    defineReflectiveTests(StratumCurveInExampleTest);
  });
}

const _animation = '''
class Curve {
  const Curve();
}

abstract final class Curves {
  static const Curve easeInOutSine = Curve();
  static const Curve linear = Curve();
  static const Curve ease = Curve();
  static const Curve easeIn = Curve();
}
''';

const _import = "import 'package:flutter/animation.dart';\n";

const _component = 'lib/src/components/control/a.dart';

abstract class _CurveTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = StratumCurve();
    newPackage('flutter').addFile('lib/animation.dart', _animation);
    super.setUp();
  }

  /// Writes a read of [read] to [relativePath] and expects one lint on it.
  Future<void> assertReported(
    String relativePath,
    String read, {
    String imports = _import,
  }) {
    final path = '$testPackageRootPath/$relativePath';
    final source = '${imports}const a = $read;\n';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(
        source.indexOf(read),
        read.length,
        messageContainsAll: ['Curves.${read.split('.').last} '],
      ),
    ]);
  }

  Future<void> assertNotReported(
    String relativePath,
    String read, {
    String imports = _import,
  }) {
    final path = '$testPackageRootPath/$relativePath';
    newFile(path, '${imports}const a = $read;\n');
    return assertNoDiagnosticsInFile(path);
  }
}

@reflectiveTest
class StratumCurveTest extends _CurveTest {
  Future<void> test_easeInOutSineIsAllowedAnywhere() =>
      assertNotReported(_component, 'Curves.easeInOutSine');

  Future<void> test_otherCurveInAComponentIsReported() =>
      assertReported(_component, 'Curves.ease');

  Future<void> test_curveThroughAnImportPrefixIsReported() => assertReported(
    _component,
    'f.Curves.ease',
    imports: "import 'package:flutter/animation.dart' as f;\n",
  );

  Future<void> test_aLocalClassNamedCurvesIsNotReported() => assertNotReported(
    _component,
    'Curves.ease',
    imports: 'class Curves {\n  static const ease = 1;\n}\n',
  );

  Future<void> test_curveNamedByADocCommentIsNotReported() {
    final path = '$testPackageRootPath/$_component';
    newFile(path, '$_import/// Not [Curves.ease].\nconst a = 1;\n');
    return assertNoDiagnosticsInFile(path);
  }

  Future<void> test_linearOutsideTheLoopFilesIsReported() =>
      assertReported(_component, 'Curves.linear');

  Future<void> test_linearInTheChartSweepIsAllowed() => assertNotReported(
    'lib/src/components/display/chart_graph/chart_loading_plot.dart',
    'Curves.linear',
  );

  Future<void> test_linearInTheTypingDotsIsAllowed() => assertNotReported(
    'lib/src/components/common/style/conversation_motion.dart',
    'Curves.linear',
  );

  Future<void> test_linearInTheCurveTableIsAllowed() => assertNotReported(
    'lib/src/themes/config/curve_convert.dart',
    'Curves.linear',
  );

  Future<void> test_aLoopFileMayNotUseOtherCurves() => assertReported(
    'lib/src/components/display/chart_graph/chart_loading_plot.dart',
    'Curves.ease',
  );

  Future<void> test_themeAnimationFileMayUseAnyOtherCurve() =>
      assertNotReported('lib/src/themes/animation.dart', 'Curves.easeIn');

  Future<void> test_curveTableMayUseAnyCurve() => assertNotReported(
    'lib/src/themes/config/curve_convert.dart',
    'Curves.easeIn',
  );

  Future<void> test_anotherThemeFileIsReported() =>
      assertReported('lib/src/themes/a.dart', 'Curves.easeIn');

  Future<void> test_linearInTheThemeAnimationFileIsReported() =>
      assertReported('lib/src/themes/animation.dart', 'Curves.linear');

  Future<void> test_testFilesAreNotChecked() =>
      assertNotReported('test/a_test.dart', 'Curves.ease');
}

@reflectiveTest
class StratumCurveInExampleTest extends _CurveTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  Future<void> test_anAppMayUseAnyCurve() =>
      assertNotReported('lib/a.dart', 'Curves.ease');
}
