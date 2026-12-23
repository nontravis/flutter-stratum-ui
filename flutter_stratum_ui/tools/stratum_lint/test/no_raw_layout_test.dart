import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/no_raw_layout.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoRawLayoutTest);
    defineReflectiveTests(NoRawLayoutInExampleTest);
  });
}

const _widgets = '''
class Row {
  const Row({this.children});
  final Object? children;
}

class Column {
  const Column({this.children});
  final Object? children;
}

class Container {
  const Container({this.child});
  final Object? child;
}

class Stack {
  const Stack();
}
''';

const _import = "import 'package:flutter/widgets.dart';\n";

abstract class _RawLayoutTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoRawLayout();
    newPackage('flutter').addFile('lib/widgets.dart', _widgets);
    super.setUp();
  }

  /// Writes [source] to [relativePath] and expects no lint in it.
  Future<void> assertNotReported(
    String relativePath, {
    String source = '${_import}const a = Row();\n',
  }) {
    final path = '$testPackageRootPath/$relativePath';
    newFile(path, source);
    return assertNoDiagnosticsInFile(path);
  }
}

@reflectiveTest
class NoRawLayoutTest extends _RawLayoutTest {
  /// Expects one lint naming [layout] on `const <widget>()` in a component.
  Future<void> _assertReplacedBy(String widget, String layout) {
    final path = '$testPackageLibPath/src/components/control/a.dart';
    final source = '${_import}const a = $widget();\n';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(
        source.indexOf('$widget()'),
        widget.length,
        messageContainsAll: ['Raw $widget '],
        correctionContains: layout,
      ),
    ]);
  }

  Future<void> test_rawRowInAComponentIsReported() =>
      _assertReplacedBy('Row', 'RowLayout');

  Future<void> test_rawColumnInAComponentIsReported() =>
      _assertReplacedBy('Column', 'ColumnLayout');

  Future<void> test_rawContainerInAComponentIsReported() =>
      _assertReplacedBy('Container', 'ContainerLayout');

  /// Expects one lint on [reported], naming `RowLayout`, in a component
  /// holding [body].
  Future<void> _assertRowReported(String body, String reported) {
    final path = '$testPackageLibPath/src/components/control/a.dart';
    final source = '$_import$body';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(
        source.lastIndexOf(reported),
        reported.length,
        messageContainsAll: ['Raw Row '],
        correctionContains: 'RowLayout',
      ),
    ]);
  }

  Future<void> test_tornOffRawConstructorIsReported() =>
      _assertRowReported('const a = Row.new;\n', 'Row.new');

  Future<void> test_rawRowThroughATypeAliasIsReported() =>
      _assertRowReported('typedef R = Row;\nconst a = R();\n', 'R');

  Future<void> test_tornOffRawConstructorThroughATypeAliasIsReported() =>
      _assertRowReported('typedef R = Row;\nconst a = R.new;\n', 'R.new');

  Future<void> test_docReferenceToARawConstructorIsNotReported() =>
      assertNotReported(
        'lib/src/components/control/a.dart',
        source: '$_import/// Not [Row.new].\nconst a = 1;\n',
      );

  Future<void> test_anotherFlutterWidgetIsNotReported() => assertNotReported(
    'lib/src/components/control/a.dart',
    source: '${_import}const a = Stack();\n',
  );

  Future<void> test_layoutFolderMayUseRawWidgets() =>
      assertNotReported('lib/src/components/common/layout/a.dart');

  Future<void> test_themesAreNotChecked() =>
      assertNotReported('lib/src/themes/a.dart');

  Future<void> test_aLocalClassNamedRowIsNotReported() => assertNotReported(
    'lib/src/components/control/a.dart',
    source: 'class Row {\n  const Row();\n}\n\nconst a = Row();\n',
  );

  Future<void> test_testFilesAreNotChecked() =>
      assertNotReported('test/src/components/control/a_test.dart');
}

@reflectiveTest
class NoRawLayoutInExampleTest extends _RawLayoutTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  Future<void> test_anAppMayUseRawWidgets() =>
      assertNotReported('lib/src/components/a.dart');
}
