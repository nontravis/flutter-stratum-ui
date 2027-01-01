import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/shortcut_hint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ShortcutHintReadTest);
    defineReflectiveTests(ShortcutHintReadInWidgetbookTest);
  });
}

const _bases = '''
class Widget {
  const Widget();
}

class StatelessWidget extends Widget {
  const StatelessWidget();
}

class StatefulWidget extends Widget {
  const StatefulWidget();
}

class State<T extends StatefulWidget> {}

class StratumKeyboardShortcut {
  const StratumKeyboardShortcut();
}

class ShortcutHint {
  static ShortcutHint of(Object context, StratumKeyboardShortcut? shortcut) =>
      ShortcutHint();
}
''';

const _import = "import 'package:test/bases.dart';\n";

/// A stateless widget [name] that holds a shortcut and never reads it.
String _unread(String name, {String type = 'StratumKeyboardShortcut?'}) =>
    '''
class $name extends StatelessWidget {
  const $name(this.shortcut);
  final $type shortcut;
}
''';

/// A stateless widget [name] that reads its shortcut in its own body.
String _read(String name) =>
    '''
class $name extends StatelessWidget {
  const $name(this.shortcut);
  final StratumKeyboardShortcut? shortcut;
  Object build(Object context) => ShortcutHint.of(context, shortcut);
}
''';

abstract class _RuleTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = ShortcutHintRead();
    super.setUp();
    newFile('$testPackageLibPath/bases.dart', _bases);
  }

  /// Writes [body] to `lib/<libPath>` and expects one report at the field name
  /// that follows each of [fields].
  Future<void> expectReports(
    String body,
    List<String> fields, {
    String libPath = 'src/components/a.dart',
  }) {
    final path = '$testPackageLibPath/$libPath';
    final source = '$_import$body';
    newFile(path, source);
    return assertDiagnosticsInFile(path, [
      for (final field in fields)
        lint(source.indexOf(field) + field.length, 'shortcut'.length),
    ]);
  }

  Future<void> expectClean(
    String body, {
    String libPath = 'src/components/a.dart',
  }) => expectReports(body, const [], libPath: libPath);
}

@reflectiveTest
class ShortcutHintReadTest extends _RuleTest {
  Future<void> test_unreadShortcutIsReported() =>
      expectReports(_unread('A'), ['final StratumKeyboardShortcut? ']);

  Future<void> test_unreadNonNullShortcutIsReported() => expectReports(
    _unread('A', type: 'StratumKeyboardShortcut'),
    ['final StratumKeyboardShortcut '],
  );

  Future<void> test_unreadShortcutOfAPrimaryConstructorIsReported() =>
      expectReports(
        'class A(final StratumKeyboardShortcut? shortcut) '
        'extends StatelessWidget;\n',
        ['final StratumKeyboardShortcut? '],
      );

  Future<void> test_theReadOfAnotherWidgetInTheFileDoesNotCount() =>
      expectReports(
        '${_read('A')}${_unread('B', type: 'StratumKeyboardShortcut')}',
        ['final StratumKeyboardShortcut '],
      );

  Future<void> test_readInTheWidgetsOwnBodyIsNotReported() =>
      expectClean(_read('A'));

  Future<void> test_readInTheStateOfTheWidgetIsNotReported() => expectClean('''
class A extends StatefulWidget {
  const A(this.shortcut);
  final StratumKeyboardShortcut? shortcut;
}

class AState extends State<A> {
  Object build(Object context) => ShortcutHint.of(context, null);
}
''');

  Future<void> test_readInAStateInAPartFileIsNotReported() {
    newFile('$testPackageLibPath/src/components/a_state.dart', '''
part of 'a.dart';

class AState extends State<A> {
  Object build(Object context) => ShortcutHint.of(context, null);
}
''');
    return expectClean('''
part 'a_state.dart';

class A extends StatefulWidget {
  const A(this.shortcut);
  final StratumKeyboardShortcut? shortcut;
}
''');
  }

  Future<void> test_dotShorthandReadIsNotReported() => expectClean('''
class A extends StatelessWidget {
  const A(this.shortcut);
  final StratumKeyboardShortcut? shortcut;
  Object build(Object context) {
    ShortcutHint hint = .of(context, shortcut);
    return hint;
  }
}
''');

  Future<void> test_classThatIsNoWidgetIsNotReported() => expectClean('''
class A {
  const A(this.shortcut);
  final StratumKeyboardShortcut? shortcut;
}
''');

  Future<void> test_listOfShortcutsIsNotReported() => expectClean('''
class A extends StatelessWidget {
  const A(this.shortcuts);
  final List<StratumKeyboardShortcut> shortcuts;
}
''');

  Future<void> test_fileOutsideTheComponentsIsNotCovered() =>
      expectClean(_unread('A'), libPath: 'src/themes/a.dart');
}

@reflectiveTest
class ShortcutHintReadInWidgetbookTest extends _RuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/widgetbook';

  Future<void> test_fileOfTheCatalogIsNotCovered() => expectClean(_unread('A'));
}
