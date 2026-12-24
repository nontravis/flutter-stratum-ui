import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:stratum_lint/src/rules/custom_size_forwarding.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CustomSizeForwardingTest);
    defineReflectiveTests(CustomSizeForwardingInExampleTest);
  });
}

const _bases = '''
class StratumStatelessWidget {
  const StratumStatelessWidget({
    this.key,
    this.size,
    this.customWidth,
    this.customHeight,
  });
  final Object? key;
  final Object? size;
  final double? customWidth;
  final double? customHeight;
}

class StratumStatefulWidget {
  const StratumStatefulWidget({this.size, this.customWidth, this.customHeight});
  final Object? size;
  final double? customWidth;
  final double? customHeight;
}

class PlainWidget {
  const PlainWidget({this.size});
  final Object? size;
}
''';

// A private constructor of a fixture is never called.
const _import =
    "// ignore_for_file: unused_element_parameter\n"
    "import 'package:test/bases.dart';\n";

const _freeSize = 'Forward super.customWidth and super.customHeight';
const _squareSize = 'Pass customSize to both customWidth and customHeight';
const _markSide = 'Pass customSize to customHeight';
const _heightOnly = 'Forward super.customHeight from';

/// A class [name] on [base] whose constructor takes [parameters].
String _class(
  String name,
  String parameters, {
  String base = 'StratumStatelessWidget',
}) =>
    '''
class $name extends $base {
  const $name({$parameters});
}
''';

/// A square class whose `customSize` reaches the base arguments [axes].
String _square(String name, List<String> axes) =>
    '''
class $name extends StratumStatelessWidget {
  const $name({super.size, this.customSize})
    : super(${axes.map((axis) => '$axis: customSize').join(', ')});

  final double? customSize;
}
''';

abstract class _RuleTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = CustomSizeForwarding();
    super.setUp();
    newFile('$testPackageLibPath/bases.dart', _bases);
  }

  /// Writes [body] to `lib/<libPath>` and expects one report at each class
  /// named in [reported], its correction containing [correction].
  Future<void> _expect(
    String body, {
    List<String> reported = const [],
    String correction = _freeSize,
    String libPath = 'src/components/thing.dart',
  }) async {
    final source = '$_import$body';
    final path = '$testPackageLibPath/$libPath';
    newFile(path, source);
    await assertDiagnosticsInFile(path, [
      for (final name in reported)
        lint(
          RegExp('class (const )?$name\\b').firstMatch(source)!.end -
              name.length,
          name.length,
          messageContainsAll: ["'$name'"],
          correctionContains: correction,
        ),
    ]);
  }
}

@reflectiveTest
class CustomSizeForwardingTest extends _RuleTest {
  Future<void> test_freeSizeWithoutCustomHeightIsReported() => _expect(
    _class('StratumThing', 'super.size, super.customWidth'),
    reported: ['StratumThing'],
  );

  Future<void> test_freeSizeForwardingBothAxesPasses() => _expect(
    _class('StratumThing', 'super.size, super.customWidth, super.customHeight'),
  );

  Future<void> test_freeSizeForwardingCustomHeightAloneIsReported() => _expect(
    _class('StratumThing', 'super.size, super.customHeight'),
    reported: ['StratumThing'],
  );

  Future<void> test_freeSizeForwardingCustomWidthAloneIsReported() => _expect(
    _class('StratumThing', 'super.size, super.customWidth'),
    reported: ['StratumThing'],
  );

  Future<void> test_bothAxesPassedThroughSuperCallPass() => _expect('''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, double? side})
    : super(customWidth: side, customHeight: side);
}
''');

  Future<void>
  test_sizeForwardedThroughSuperCallWithoutCustomHeightIsReported() => _expect(
    '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({Object? size}) : super(size: size);
}
''',
    reported: ['StratumThing'],
  );

  Future<void> test_genericSizedComponentWithoutCustomHeightIsReported() =>
      _expect(
        '''
class StratumThing<T> extends StratumStatelessWidget {
  const StratumThing({super.size});
}
''',
        reported: ['StratumThing'],
      );

  Future<void> test_squareCustomSizeReachingBothAxesPasses() =>
      _expect(_square('StratumThing', ['customWidth', 'customHeight']));

  Future<void> test_squareCustomSizeWithAFallbackPasses() => _expect('''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, this.customSize})
    : super(customWidth: customSize ?? 4, customHeight: customSize ?? 4);

  final double? customSize;
}
''');

  Future<void> test_squareCustomSizeReachingOnlyWidthIsReported() => _expect(
    _square('StratumThing', ['customWidth']),
    reported: ['StratumThing'],
    correction: _squareSize,
  );

  Future<void> test_squareCustomSizeReachingOnlyHeightIsReported() => _expect(
    _square('StratumThing', ['customHeight']),
    reported: ['StratumThing'],
    correction: _squareSize,
  );

  Future<void> test_squareAxisTakingAnotherValueIsReported() => _expect(
    '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, this.customSize})
    : super(customWidth: customSize, customHeight: 4);

  final double? customSize;
}
''',
    reported: ['StratumThing'],
    correction: _squareSize,
  );

  Future<void> test_secondConstructorDroppingAnAxisIsReported() => _expect(
    '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const new compact({super.size, super.customHeight});
}
''',
    reported: ['StratumThing'],
  );

  Future<void> test_secondSquareConstructorReachingOneAxisIsReported() =>
      _expect(
        '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, this.customSize})
    : super(customWidth: customSize, customHeight: customSize);

  const new decorative({super.size, this.customSize})
    : super(customWidth: customSize);

  final double? customSize;
}
''',
        reported: ['StratumThing'],
        correction: _squareSize,
      );

  Future<void>
  test_allPublicConstructorsForwardingPassesAndPrivateOnesAreIgnored() =>
      _expect('''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const new wide({Object? size})
    : this(size: size, customWidth: 400, customHeight: 40);

  const new _({super.size});
}
''');

  Future<void> test_constFactoryDroppingAnAxisIsReported() => _expect(
    '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const factory StratumThing.compact({double? customHeight}) = _Compact;
}

class _Compact extends StratumThing {
  const _Compact({super.customHeight});
}
''',
    reported: ['StratumThing'],
  );

  Future<void>
  test_publicConstructorRedirectingToPrivateOneThatDropsIsReported() => _expect(
    '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const new wide() : this._();

  const new _({super.size, super.customHeight});
}
''',
    reported: ['StratumThing'],
  );

  Future<void>
  test_publicConstructorRedirectingToPrivateOneThatForwardsPasses() =>
      _expect('''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const new wide() : this._();

  const new _({super.size, super.customWidth, super.customHeight});
}
''');

  Future<void> test_redirectingFactoryToAForwardingConstructorPasses() =>
      _expect('''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const factory StratumThing.plain() = StratumThing._;

  const new _({super.size, super.customWidth, super.customHeight});
}
''');

  Future<void> test_redirectingFactoryToADroppingConstructorIsReported() =>
      _expect(
        '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  const factory StratumThing.plain() = StratumThing._;

  const new _({super.size});
}
''',
        reported: ['StratumThing'],
      );

  Future<void> test_factoryDelegatingToAForwardingConstructorPasses() =>
      _expect('''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  factory StratumThing.wide() => StratumThing(customWidth: 400);
}
''');

  Future<void> test_factoryDelegatingByADotShorthandPasses() => _expect('''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  factory StratumThing.wide() => .new(customWidth: 400);

  factory StratumThing.tall() => ._(customHeight: 400);

  const new _({super.size, super.customWidth, super.customHeight});
}
''');

  Future<void> test_factoryDotShorthandToADroppingConstructorIsReported() =>
      _expect(
        '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  factory StratumThing.plain() => ._();

  const new _({super.size});
}
''',
        reported: ['StratumThing'],
      );

  Future<void> test_factoryBuildingAnotherClassIsReported() => _expect(
    '''
class StratumThing extends StratumStatelessWidget {
  const new({super.size, super.customWidth, super.customHeight});

  factory StratumThing.other() => _Other();
}

class _Other extends StratumThing {
  const _Other();
}
''',
    reported: ['StratumThing'],
  );

  /// A redirect cycle is a compile error, so only the lint is asserted on: the
  /// rule must return rather than follow it for ever.
  Future<void> test_blockBodyFactoryReturningAForwardingConstructorPasses() =>
      _expect('''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, super.customWidth, super.customHeight});
  const StratumThing._() : super();
  factory StratumThing.a(bool b) {
    if (b) {
      return const StratumThing();
    }
    return const StratumThing(size: 1);
  }
}
class _Other extends StratumThing {
  _Other() : super();
}
''');

  Future<void> test_conditionalFactoryOfForwardingConstructorsPasses() =>
      _expect('''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, super.customWidth, super.customHeight});
  const StratumThing._() : super();
  factory StratumThing.a(bool b) =>
      b ? const StratumThing() : const StratumThing(size: 1);
}
class _Other extends StratumThing {
  _Other() : super();
}
''');

  Future<void> test_blockBodyFactoryWithOneDroppingResultIsReported() =>
      _expect(
        '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, super.customWidth, super.customHeight});
  const StratumThing._() : super();
  factory StratumThing.a(bool b) {
    if (b) return const StratumThing();
    return const StratumThing._();
  }
}
class _Other extends StratumThing {
  _Other() : super();
}
''',
        reported: ['StratumThing'],
      );

  Future<void> test_conditionalFactoryWithOneDroppingResultIsReported() =>
      _expect(
        '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, super.customWidth, super.customHeight});
  const StratumThing._() : super();
  factory StratumThing.a(bool b) =>
      b ? const StratumThing() : StratumThing._();
}
class _Other extends StratumThing {
  _Other() : super();
}
''',
        reported: ['StratumThing'],
      );

  Future<void> test_conditionalFactoryWithAnotherClassAsAResultIsReported() =>
      _expect(
        '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, super.customWidth, super.customHeight});
  const StratumThing._() : super();
  factory StratumThing.a(bool b) => b ? const StratumThing() : _Other();
}
class _Other extends StratumThing {
  _Other() : super();
}
''',
        reported: ['StratumThing'],
      );

  Future<void> test_blockBodyFactoryReturningAVariableIsReported() => _expect(
    '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, super.customWidth, super.customHeight});
  const StratumThing._() : super();
  factory StratumThing.a(StratumThing other) {
    return other;
  }
}
class _Other extends StratumThing {
  _Other() : super();
}
''',
    reported: ['StratumThing'],
  );

  Future<void> test_returnInsideAClosureIsNotAFactoryResult() => _expect('''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({super.size, super.customWidth, super.customHeight});
  const StratumThing._() : super();
  factory StratumThing.a() {
    StratumThing closure() {
      return StratumThing._();
    }
    closure();
    return const StratumThing();
  }
}
class _Other extends StratumThing {
  _Other() : super();
}
''');

  Future<void> test_redirectCycleTerminates() async {
    final path = '$testPackageLibPath/src/components/thing.dart';
    newFile(path, '''
${_import}class StratumThing extends StratumStatelessWidget {
  const new({Object? size}) : this.other(size: size);

  const new other({Object? size}) : this(size: size);

  const new sized({super.size, super.customWidth, super.customHeight});
}
''');
    final result = await resolveFile(path);
    final lints = [
      for (final diagnostic in result.diagnostics)
        if (diagnostic.diagnosticCode.lowerCaseName == rule.name) diagnostic,
    ];
    if (lints.isNotEmpty) throw StateError('unexpected: $lints');
  }

  Future<void> test_primaryConstructorWithoutCustomHeightIsReported() =>
      _expect(
        '''
class const StratumThing({super.size}) extends StratumStatelessWidget;
''',
        reported: ['StratumThing'],
      );

  Future<void> test_primaryConstructorForwardingBothAxesPasses() => _expect('''
class const StratumThing({super.size, super.customWidth, super.customHeight})
    extends StratumStatelessWidget;
''');

  Future<void> test_primaryConstructorSquareSizeInItsBodyPasses() => _expect('''
class const StratumThing({super.size, final double? customSize})
    extends StratumStatelessWidget {
  this : super(customWidth: customSize, customHeight: customSize);
}
''');

  Future<void> test_unsizedComponentIsNotReported() =>
      _expect(_class('StratumThing', 'super.key'));

  Future<void> test_largeShortcutWithoutCustomHeightIsReported() => _expect(
    _class('StratumLargeShortcut', 'super.key'),
    reported: ['StratumLargeShortcut'],
  );

  Future<void> test_largeShortcutWithNoConstructorIsReported() => _expect(
    'class StratumLargeShortcut extends StratumStatelessWidget {}\n',
    reported: ['StratumLargeShortcut'],
  );

  Future<void> test_largeShortcutGroupWithoutCustomSizeIsReported() => _expect(
    _class('StratumLargeShortcutGroup', 'super.key'),
    reported: ['StratumLargeShortcutGroup'],
  );

  Future<void> test_largeShortcutGroupForwardingBothAxesPasses() => _expect(
    _class(
      'StratumLargeShortcutGroup',
      'super.key, super.customWidth, super.customHeight',
    ),
  );

  Future<void> test_noCustomSizeClassIsNotReported() => _expect(
    const [
      'StratumLeftCheckbox',
      'StratumRightCheckbox',
      'StratumCheckboxCard',
      'StratumCheckboxGroup',
      'StratumLeftRadio',
      'StratumRadioCard',
      'StratumRadioGroup',
      'StratumRightRadio',
      'StratumLeftToggle',
      'StratumRightToggle',
      'StratumCardToggle',
      'StratumToggleGroup',
    ].map((name) => _class(name, 'super.size')).join(),
  );

  Future<void> test_markSideClassForwardingCustomSizeToHeightPasses() =>
      _expect(_square('StratumSteps', ['customHeight']));

  Future<void> test_markSideClassForwardingNoCustomSizeIsReported() => _expect(
    '''
class StratumSteps extends StratumStatelessWidget {
  const StratumSteps({super.size, this.customSize});

  final double? customSize;
}
''',
    reported: ['StratumSteps'],
    correction: _markSide,
  );

  Future<void> test_heightOnlyClassPassesWhenItForwardsCustomHeight() =>
      _expect(
        const [
          'StratumSocialButton',
          'StratumConnectWalletButton',
          'StratumAppStoreButton',
          'StratumFile',
        ].map((name) => _class(name, 'super.size, super.customHeight')).join(),
      );

  Future<void> test_heightOnlyClassWithoutCustomHeightIsReported() => _expect(
    _class('StratumAppStoreButton', 'super.size'),
    reported: ['StratumAppStoreButton'],
    correction: _heightOnly,
  );

  Future<void> test_statefulComponentIsReported() => _expect(
    _class('StratumThing', 'super.size', base: 'StratumStatefulWidget'),
    reported: ['StratumThing'],
  );

  Future<void> test_componentOnAnotherSuperclassIsNotReported() =>
      _expect(_class('StratumThing', 'super.size', base: 'PlainWidget'));

  Future<void> test_onlyTheDroppingClassInASharedFileIsReported() => _expect(
    '${_class('StratumGood', 'super.size, super.customWidth, '
        'super.customHeight')}'
    '${_class('StratumBad', 'super.size')}',
    reported: ['StratumBad'],
  );

  Future<void> test_customHeightNamedOnlyInACommentIsReported() => _expect(
    '''
class StratumThing extends StratumStatelessWidget {
  const StratumThing({
    super.size,
    super.customWidth,
    // super.customHeight,
  });
}
''',
    reported: ['StratumThing'],
  );

  Future<void> test_classWithoutTheStratumPrefixIsNotReported() =>
      _expect(_class('Internal', 'super.size'));

  Future<void> test_classInANestedComponentFolderIsReported() => _expect(
    _class('StratumThing', 'super.size'),
    reported: ['StratumThing'],
    libPath: 'src/components/group/deep/thing.dart',
  );

  Future<void> test_classOutsideComponentsIsNotReported() => _expect(
    _class('StratumThing', 'super.size'),
    libPath: 'src/themes/thing.dart',
  );
}

@reflectiveTest
class CustomSizeForwardingInExampleTest extends _RuleTest {
  @override
  String get testPackageRootPath => '$workspaceRootPath/apps/example';

  Future<void> test_aComponentOfAnAppIsNotReported() =>
      _expect(_class('StratumThing', 'super.size'));
}
