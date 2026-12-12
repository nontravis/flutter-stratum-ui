import 'package:test_reflective_loader/test_reflective_loader.dart';
import 'package:window_size_lints/src/number_table_rule.dart';

import 'size_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NumberTableRuleTest);
  });
}

@reflectiveTest
class NumberTableRuleTest extends SizeRuleTest {
  @override
  void setUp() {
    rule = NumberTableRule();
    super.setUp();
  }

  Future<void> test_windowSizeConditional_reportsWithSizeTableLabel() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

double f(WindowSize w) => w == WindowSize.desktop ? 1 : 2;
''';
    const hit = 'w == WindowSize.desktop ? 1 : 2';
    await assertDiagnostics(content, [
      lint(
        offsetOf(content, hit),
        hit.length,
        messageContainsAll: ['size-to-number', '(size table rule)'],
      ),
    ]);
  }

  Future<void> test_windowSizeConditionalThroughBarrel_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/src.dart';

double f(WindowSize w) => w == WindowSize.desktop ? 1 : 2;
''';
    const hit = 'w == WindowSize.desktop ? 1 : 2';
    await assertDiagnostics(content, [
      lint(offsetOf(content, hit), hit.length),
    ]);
  }

  Future<void> test_windowSizeSwitchExpression_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

double f(WindowSize w) => switch (w) {
      WindowSize.watch || WindowSize.mobile => 8,
      WindowSize.tablet || WindowSize.desktop || WindowSize.bigDesktop => 16,
    };
''';
    await assertDiagnostics(content, [
      lint(offsetOf(content, 'switch'), 'switch'.length),
    ]);
  }

  Future<void> test_windowSizeSwitchStatement_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

double f(WindowSize w) {
  switch (w) {
    case WindowSize.watch:
    case WindowSize.mobile:
      return 8;
    case WindowSize.tablet:
    case WindowSize.desktop:
    case WindowSize.bigDesktop:
      return 16;
  }
}
''';
    await assertDiagnostics(content, [
      lint(offsetOf(content, 'switch'), 'switch'.length),
    ]);
  }

  Future<void> test_windowSizeMapLiteral_reports() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

const space = {
  WindowSize.watch: 8.0,
  WindowSize.mobile: 8.0,
  WindowSize.tablet: 16.0,
  WindowSize.desktop: 32.0,
  WindowSize.bigDesktop: 32.0,
};
''';
    final start = offsetOf(content, '{');
    await assertDiagnostics(content, [
      lint(start, content.lastIndexOf('}') + 1 - start),
    ]);
  }

  Future<void> test_windowSizeIfChain_reportsOnceAtHead() async {
    const content = '''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

double f(WindowSize w) {
  if (w == WindowSize.desktop) {
    return 32;
  } else if (w == WindowSize.tablet) {
    return 24;
  }
  return 16;
}
''';
    await assertDiagnostics(content, [
      lint(offsetOf(content, 'if'), 'if'.length),
    ]);
  }

  Future<void> test_widgetSizeSwitchExpression_passes() async {
    await assertNoDiagnostics('''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

double side(WidgetSize s) => switch (s) {
      WidgetSize.extraTiny => 8,
      WidgetSize.tiny => 12,
      WidgetSize.small => 16,
      WidgetSize.medium => 20,
      WidgetSize.large => 24,
      WidgetSize.huge => 32,
      WidgetSize.extraHuge => 40,
    };
''');
  }

  Future<void> test_sizeToTextTables_pass() async {
    await assertNoDiagnostics('''
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

const names = {WindowSize.watch: 'watch', WindowSize.mobile: 'mobile'};

String f(WidgetSize s) {
  switch (s) {
    case WidgetSize.tiny:
      return 'tiny';
    default:
      return 'other';
  }
}

String g(WindowSize w) {
  if (w == WindowSize.desktop) return 'desktop';
  return 'other';
}
''');
  }

  Future<void> test_numberReturnedByNestedClosure_passes() async {
    await assertNoDiagnostics('''
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';

String f(WindowSize w) {
  if (w == WindowSize.desktop) {
    final double Function() read = () {
      return 1;
    };
    return '\${read()}';
  }
  return 'other';
}
''');
  }
}
