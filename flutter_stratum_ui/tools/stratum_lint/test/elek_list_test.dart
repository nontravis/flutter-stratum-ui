import 'package:stratum_lint/src/elek_list.dart';
import 'package:stratum_lint/src/runner/lint_finding.dart';
import 'package:test/test.dart';

LintFinding _finding(String path, {String rule = elekRuleName}) =>
    LintFinding(path: path, line: 1, column: 1, rule: rule, message: 'm');

void main() {
  test(
    'the list drops comments and blanks and trims and normalizes entries',
    () {
      final listed = parseElekList(
        '# note\n\n  a/b_test.dart  \n./c/d_test.dart\ne//f_test.dart\n'
        '# g/h_test.dart\n',
      );
      expect(listed, {'a/b_test.dart', 'c/d_test.dart', 'e/f_test.dart'});
    },
  );

  test('only the always-run rule loses findings of a listed path', () {
    final kept = withoutListed(
      [
        _finding('a/b_test.dart'),
        _finding('a/c_test.dart'),
        _finding('a/b_test.dart', rule: 'other_rule'),
      ],
      {'a/b_test.dart'},
    );
    expect(kept.map((f) => '${f.path} ${f.rule}'), [
      'a/c_test.dart $elekRuleName',
      'a/b_test.dart other_rule',
    ]);
  });
}
