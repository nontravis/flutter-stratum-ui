import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/no_doc_reference.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoDocReferenceTest);
    defineReflectiveTests(NoDocReferenceInExampleTest);
  });
}

/// Shared setup: the rule and the assertions on one written file.
abstract class _DocTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoDocReference();
    super.setUp();
  }

  /// Writes [source] and expects one lint on each of [targets], naming the
  /// matching entry of [names] when it differs from the reported range.
  Future<void> assertReported(
    String source,
    List<String> targets, {
    List<String>? names,
    String relativePath = 'lib/a.dart',
  }) {
    final path = '$testPackageRootPath/$relativePath';
    newFile(path, source);
    var from = 0;
    return assertDiagnosticsInFile(path, [
      for (final (index, target) in targets.indexed)
        lint(
          from = source.indexOf(target, from),
          target.length,
          messageContainsAll: ["'${(names ?? targets)[index]}'"],
        ),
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
class NoDocReferenceTest extends _DocTest {
  Future<void> test_storyIdInACommentIsReported() =>
      assertReported('// see US-99\n', ['US-99']);

  Future<void> test_everyIdPrefixIsReported() => assertReported(
    '// PV-99 US-99 FR-99 FO-99 CO-99 F-99 BR-99 SD-99 PG-99\n',
    [
      'PV-99',
      'US-99',
      'FR-99',
      'FO-99',
      'CO-99',
      'F-99',
      'BR-99',
      'SD-99',
      'PG-99',
    ],
  );

  Future<void> test_nfrIdIsReported() =>
      assertReported('// NFR-Zz99, NFR-Z99\n', ['NFR-Zz99', 'NFR-Z99']);

  Future<void> test_privateDocPathIsReported() => assertReported(
    "const a = 'docs/prds/x.md';\n"
    '// docs/specs, IMPLEMENTATION.md, FEATURE.md\n',
    ["'docs/prds/x.md'", 'docs/specs', 'IMPLEMENTATION.md', 'FEATURE.md'],
    names: ['docs/prds', 'docs/specs', 'IMPLEMENTATION.md', 'FEATURE.md'],
  );

  Future<void> test_planFolderPathIsReported() =>
      assertReported('// docs/superpowers/x\n', ['docs/superpowers']);

  Future<void> test_roadmapPathIsReported() =>
      assertReported('// memory/ROADMAP.md\n', ['memory/ROADMAP.md']);

  Future<void> test_featureMapNameIsReported() =>
      assertReported('// FEATURES.md\n', ['FEATURES.md']);

  Future<void> test_qualityDocNameIsReported() =>
      assertReported('// GNFR.md\n', ['GNFR.md']);

  Future<void> test_requirementIdInAStringIsReported() =>
      assertReported("const a = 'FR-99';\n", ["'FR-99'"], names: ['FR-99']);

  Future<void> test_idAfterAnEscapeInAStringIsReported() => assertReported(
    "const a = '\\nFR-99';\n",
    ["'\\nFR-99'"],
    names: ['FR-99'],
  );

  Future<void> test_idInAnInterpolationPartIsReported() => assertReported(
    "const b = 1;\nconst a = '\$b US-99';\n",
    [" US-99'"],
    names: ['US-99'],
  );

  Future<void> test_docCommentIsChecked() =>
      assertReported('/// See US-99.\nconst a = 1;\n', ['US-99']);

  Future<void> test_blockCommentIsChecked() =>
      assertReported('const a = 1; /* US-99 */\n', ['US-99']);

  Future<void> test_secondLineOfACommentBlockIsReported() =>
      assertReported('// first\n// US-99\nconst a = 1;\n', ['US-99']);

  Future<void> test_keyAndEncodingNamesAreNotIds() =>
      assertNotReported('// Shift+F10, UTF-16, F10, F-9, US-99x\n');

  Future<void> test_testFilesAreChecked() =>
      assertReported('// US-99\n', ['US-99'], relativePath: 'test/a_test.dart');

  Future<void> test_filesOutsideLibAndTestAreNotChecked() => assertNotReported(
    "const a = 'US-99'; // US-99\n",
    relativePath: 'tool/a.dart',
  );
}

@reflectiveTest
class NoDocReferenceInExampleTest extends _DocTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  Future<void> test_anAppFileIsChecked() =>
      assertReported('// US-99\n', ['US-99']);
}
