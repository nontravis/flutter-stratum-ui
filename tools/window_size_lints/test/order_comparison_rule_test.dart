import 'package:test_reflective_loader/test_reflective_loader.dart';
import 'package:window_size_lints/src/order_comparison_rule.dart';

import 'size_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(OrderComparisonRuleTest);
  });
}

@reflectiveTest
class OrderComparisonRuleTest extends SizeRuleTest {
  @override
  void setUp() {
    rule = OrderComparisonRule();
    super.setUp();
  }

  Future<void> test_windowSizeOperator_reportsWithOrderRuleLabel() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

bool f(WindowSize w) => w >= WindowSize.desktop;
''';
    const hit = 'w >= WindowSize.desktop';
    await assertDiagnostics(content, [
      lint(
        offsetOf(content, hit),
        hit.length,
        messageContainsAll: ['order comparison', '(order rule)'],
      ),
    ]);
  }

  Future<void> test_windowSizeOperatorThroughBarrel_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/src.dart';

bool f(WindowSize w) => w >= WindowSize.desktop;
''';
    const hit = 'w >= WindowSize.desktop';
    await assertDiagnostics(content, [
      lint(offsetOf(content, hit), hit.length),
    ]);
  }

  Future<void> test_windowSizeIndex_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

bool f(WindowSize w) => w.index >= WindowSize.desktop.index;
''';
    const hit = 'w.index >= WindowSize.desktop.index';
    await assertDiagnostics(content, [
      lint(offsetOf(content, hit), hit.length),
    ]);
  }

  Future<void> test_widgetSizeOperator_passes() async {
    await assertNoDiagnostics('''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

bool f(WidgetSize size) => size >= WidgetSize.large;
''');
  }

  Future<void> test_appCode_passes() async {
    newFile(appFilePath, '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

bool f(WindowSize w) => w >= WindowSize.desktop;
''');
    await assertNoDiagnosticsInFile(appFilePath);
  }

  Future<void> test_aliasOfWindowSize_reports() async {
    newFile('$testPackageLibPath/src/components/alias.dart', '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

typedef ProbeSize = WindowSize;
''');
    const content = '''
import 'alias.dart';

bool f(ProbeSize a, ProbeSize b) => a >= b;
''';
    await assertDiagnostics(content, [
      lint(offsetOf(content, 'a >= b'), 'a >= b'.length),
    ]);
  }

  Future<void> test_aliasOfWidgetSize_passes() async {
    newFile('$testPackageLibPath/src/components/alias.dart', '''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

typedef ProbeSize = WidgetSize;
''');
    await assertNoDiagnostics('''
import 'alias.dart';

bool f(ProbeSize a, ProbeSize b) => a >= b;
''');
  }
}
