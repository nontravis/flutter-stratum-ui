import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/restricted_import.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RestrictedImportTest);
  });
}

@reflectiveTest
class RestrictedImportTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = RestrictedImport();
    newPackage('flutter').addFile('lib/material.dart', '');
    newPackage('fl_chart').addFile('lib/fl_chart.dart', '');
    super.setUp();
  }

  Future<void> test_relativeExportOfACategoryFromCommonIsReported() {
    newFile('$testPackageLibPath/src/components/control/a.dart', 'class A {}');
    const uri = "'../control/a.dart'";
    final path = '$testPackageLibPath/src/components/common/common.dart';
    newFile(path, 'export $uri;');
    return assertDiagnosticsInFile(path, [lint('export '.length, uri.length)]);
  }

  Future<void> test_materialImportIsReported() {
    const uri = "'package:flutter/material.dart'";
    final path = '$testPackageLibPath/src/components/control/a.dart';
    const source = '// ignore_for_file: unused_import\nimport $uri;';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(source.indexOf(uri), uri.length),
    ]);
  }

  Future<void> test_flChartInsideEngineIsNotReported() {
    final path =
        '$testPackageLibPath/src/components/display/chart_graph/engine/a.dart';
    newFile(
      path,
      "// ignore_for_file: unused_import\nimport 'package:fl_chart/fl_chart.dart';",
    );
    return assertNoDiagnosticsInFile(path);
  }

  Future<void> test_messageNamesTheFix() {
    const uri = "'package:fl_chart/fl_chart.dart'";
    final path = '$testPackageLibPath/src/components/display/a.dart';
    const source = '// ignore_for_file: unused_import\nimport $uri;';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(source.indexOf(uri), uri.length, correctionContains: 'engine/'),
    ]);
  }

  Future<void> test_importOfAnotherLayerThroughAConfigurationIsReported() {
    newFile('$testPackageLibPath/src/components/control/a.dart', 'class A {}');
    newFile('$testPackageLibPath/src/components/common/stub.dart', '');
    const uri = "'../control/a.dart'";
    final path = '$testPackageLibPath/src/components/common/b.dart';
    const source =
        "// ignore_for_file: unused_import\nimport 'stub.dart' if (dart.library.io) $uri;";
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(source.indexOf(uri), uri.length),
    ]);
  }
}
