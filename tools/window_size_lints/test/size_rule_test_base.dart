import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';

/// A rule test whose default file sits in the component tree, with stub
/// `WindowSize` and `WidgetSize` enums at their real package URIs.
abstract class SizeRuleTest extends AnalysisRuleTest {
  /// The probe path under the package's `lib`, inside the rule's scope.
  @override
  String get testFileName => 'src/components/probe.dart';

  /// The path of a file under `lib/src/application/`, outside the scope.
  String get appFilePath => '$testPackageLibPath/src/application/probe.dart';

  @override
  void setUp() {
    newPackage('flutter_stratum_ui')
      ..addFile('lib/src/themes/constant/window_size.dart', _windowSize)
      ..addFile('lib/src/themes/constant/widget_size.dart', _widgetSize)
      ..addFile('lib/src/src.dart', _barrel);
    super.setUp();
  }

  /// The offset of the first [snippet] in [content]; throws when absent.
  int offsetOf(String content, String snippet) {
    final offset = content.indexOf(snippet);
    if (offset < 0) throw ArgumentError.value(snippet, 'snippet', 'not found');
    return offset;
  }
}

const String _windowSize = '''
enum WindowSize {
  watch,
  mobile,
  tablet,
  desktop,
  bigDesktop;

  bool operator <(WindowSize other) => index < other.index;

  bool operator <=(WindowSize other) => index <= other.index;

  bool operator >(WindowSize other) => index > other.index;

  bool operator >=(WindowSize other) => index >= other.index;
}
''';

const String _widgetSize = '''
enum WidgetSize {
  extraTiny,
  tiny,
  small,
  medium,
  large,
  huge,
  extraHuge;

  bool operator <(WidgetSize other) => index < other.index;

  bool operator <=(WidgetSize other) => index <= other.index;

  bool operator >(WidgetSize other) => index > other.index;

  bool operator >=(WidgetSize other) => index >= other.index;
}
''';

const String _barrel = '''
export 'themes/constant/widget_size.dart';
export 'themes/constant/window_size.dart';
''';
