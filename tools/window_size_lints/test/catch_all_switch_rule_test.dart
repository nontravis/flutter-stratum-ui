import 'package:test_reflective_loader/test_reflective_loader.dart';
import 'package:window_size_lints/src/catch_all_switch_rule.dart';

import 'size_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CatchAllSwitchRuleTest);
  });
}

@reflectiveTest
class CatchAllSwitchRuleTest extends SizeRuleTest {
  @override
  void setUp() {
    rule = CatchAllSwitchRule();
    super.setUp();
  }

  Future<void> test_windowSizeSwitchExpressionWildcard_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

String f(WindowSize w) => switch (w) {
      WindowSize.watch => 'watch',
      WindowSize.mobile => 'mobile',
      _ => 'other',
    };
''';
    await assertDiagnostics(content, [
      lint(
        offsetOf(content, 'switch'),
        'switch'.length,
        messageContainsAll: ['catch-all switch', '(order rule)'],
      ),
    ]);
  }

  Future<void> test_windowSizeSwitchThroughBarrel_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/src.dart';

String f(WindowSize w) => switch (w) {
      WindowSize.watch => 'watch',
      WindowSize.mobile => 'mobile',
      _ => 'other',
    };
''';
    await assertDiagnostics(content, [
      lint(offsetOf(content, 'switch'), 'switch'.length),
    ]);
  }

  Future<void> test_windowSizeSwitchStatementDefault_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

String f(WindowSize w) {
  switch (w) {
    case WindowSize.watch:
      return 'watch';
    default:
      return 'other';
  }
}
''';
    await assertDiagnostics(content, [
      lint(offsetOf(content, 'switch'), 'switch'.length),
    ]);
  }

  Future<void> test_widgetSizeSwitchStatementDefault_passes() async {
    await assertNoDiagnostics('''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

String f(WidgetSize s) {
  switch (s) {
    case WidgetSize.tiny:
      return 'tiny';
    default:
      return 'other';
  }
}
''');
  }
}
