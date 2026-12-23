import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/leak_tracking_helper.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(LeakTrackingHelperTest);
    defineReflectiveTests(LeakTrackingHelperInExampleTest);
  });
}

const _stub = 'class LeakTesting { static void enable() {} }';
const _call = 'LeakTesting.enable()';
const _callingSource =
    "import 'package:test/leak.dart';\nvoid main() { $_call; }";

/// Shared setup: the rule and a `LeakTesting` stub in the package's lib.
abstract class _LeakTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = LeakTrackingHelper();
    super.setUp();
    newFile('$testPackageLibPath/leak.dart', _stub);
  }

  /// Writes [source] to [relativePath] and expects one lint on [call].
  Future<void> assertReported(
    String relativePath, {
    String source = _callingSource,
    String call = _call,
  }) {
    final path = '$testPackageRootPath/$relativePath';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      lint(source.indexOf(call), call.length),
    ]);
  }

  Future<void> assertNotReported(
    String relativePath, {
    String source = _callingSource,
  }) {
    final path = '$testPackageRootPath/$relativePath';
    newFile(path, source);
    return assertNoDiagnosticsInFile(path);
  }
}

@reflectiveTest
class LeakTrackingHelperTest extends _LeakTest {
  Future<void> test_enableInATestFileIsReported() =>
      assertReported('test/a_test.dart');

  Future<void> test_enableThroughAnImportPrefixIsReported() => assertReported(
    'test/a_test.dart',
    source:
        "import 'package:test/leak.dart' as l;\n"
        'void main() { l.LeakTesting.enable(); }',
    call: 'l.LeakTesting.enable()',
  );

  Future<void> test_tornOffEnableIsReported() => assertReported(
    'test/a_test.dart',
    source:
        "import 'package:test/leak.dart';\n"
        'void run(void Function() f) {}\n'
        'void main() { run(LeakTesting.enable); }',
    call: 'LeakTesting.enable',
  );

  Future<void> test_tornOffEnableThroughAnImportPrefixIsReported() =>
      assertReported(
        'test/a_test.dart',
        source:
            "import 'package:test/leak.dart' as l;\n"
            'void run(void Function() f) {}\n'
            'void main() { run(l.LeakTesting.enable); }',
        call: 'l.LeakTesting.enable',
      );

  Future<void> test_anotherFileNamedLikeTheHelperIsReported() =>
      assertReported('test/other/leak_tracking.dart');

  Future<void> test_theHelperMayEnable() =>
      assertNotReported('test/src/leak_tracking.dart');

  Future<void> test_enableOutsideTestIsNotReported() =>
      assertNotReported('lib/a.dart');

  Future<void> test_enableOfAnotherClassIsNotReported() => assertNotReported(
    'test/a_test.dart',
    source:
        'class Other { static void enable() {} }\n'
        'void main() { Other.enable(); }',
  );

  Future<void> test_enableInACommentIsNotReported() => assertNotReported(
    'test/a_test.dart',
    source: '// $_call\nvoid main() {}',
  );

  Future<void> test_enableNamedByADocCommentIsNotReported() =>
      assertNotReported(
        'test/a_test.dart',
        source:
            "import 'package:test/leak.dart';\n"
            '/// Unlike [LeakTesting.enable].\n'
            'void main() {}',
      );
}

@reflectiveTest
class LeakTrackingHelperInExampleTest extends _LeakTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  Future<void> test_enableInAnAppTestIsReported() =>
      assertReported('test/a_test.dart');
}
