import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _componentsFolder = 'lib/src/components/';
const _componentPrefix = 'Stratum';
const _sizedBases = {'StratumStatelessWidget', 'StratumStatefulWidget'};

/// Classes that take no `size` yet still take a custom size.
const Set<String> customSizeOnlyClasses = {
  'StratumLargeShortcut',
  'StratumLargeShortcutGroup',
};

/// Labeled, card, and group rows of the Checkbox, Radio, and Toggle take no
/// custom size; their `size` picks the inner control's step or the text size
/// only. A tile is square and takes one `customSize`.
const Set<String> noCustomSizeClasses = {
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
};

/// Classes whose `customSize` sets the side of an inner mark, not the box:
/// they forward it to the height only, and the row keeps the parent's width.
const Set<String> markSideClasses = {'StratumSteps'};

/// Classes that take `customHeight` alone: their width fills the parent, hugs
/// the content, or follows the artwork's aspect, so a custom width has no use.
const Set<String> heightOnlyClasses = {
  'StratumSocialButton',
  'StratumConnectWalletButton',
  'StratumAppStoreButton',
  'StratumFile',
};

final RegExp _startsWithCustomSize = RegExp(r'^customSize\b');

/// Reports a sized component whose public constructor drops its custom size.
class CustomSizeForwarding extends AnalysisRule {
  /// Creates the rule.
  CustomSizeForwarding()
    : super(
        name: 'stratum_custom_size_forwarding',
        description:
            'Forward the custom size from every public constructor of a '
            'sized component.',
      );

  /// The diagnostic.
  static const LintCode code = LintCode(
    'stratum_custom_size_forwarding',
    "'{0}' takes a size but drops its custom size.",
    correctionMessage: '{1}',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final file = StratumFile.of(context);
    if (file == null ||
        file.app != StratumApp.library ||
        !file.path.startsWith(_componentsFolder)) {
      return;
    }
    registry.addClassDeclaration(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final CustomSizeForwarding rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final nameToken = node.namePart.typeName;
    final name = nameToken.lexeme;
    final base = node.extendsClause?.superclass.name.lexeme;
    if (!name.startsWith(_componentPrefix) ||
        !_sizedBases.contains(base) ||
        noCustomSizeClasses.contains(name)) {
      return;
    }
    final component = _Component(node);
    if (!component.isSized && !customSizeOnlyClasses.contains(name)) return;
    if (component.forwardsCustomSize) return;
    rule.reportAtToken(nameToken, arguments: [name, component.correction]);
  }
}

/// One constructor of a component, primary or in the class body.
class _Constructor {
  _Constructor({
    required this.element,
    required this.isPublic,
    required this.parameters,
    required this.initializers,
    this.declaration,
  });

  final ConstructorElement? element;
  final bool isPublic;
  final List<FormalParameter> parameters;
  final List<ConstructorInitializer> initializers;

  /// The in-body declaration; null for a primary constructor.
  final ConstructorDeclaration? declaration;

  bool takesSuper(String name) => parameters.any(
    (parameter) =>
        parameter is SuperFormalParameter && parameter.name.lexeme == name,
  );

  /// The value handed to `super(...)` under [name], or null.
  Expression? superArgument(String name) {
    for (final initializer in initializers) {
      if (initializer is! SuperConstructorInvocation) continue;
      for (final argument in initializer.argumentList.arguments) {
        if (argument is NamedArgument && argument.name.lexeme == name) {
          return argument.argumentExpression;
        }
      }
    }
    return null;
  }

  /// Whether a square or round component stores its own `customSize` here.
  bool get takesSquareSize => parameters.any(
    (parameter) =>
        parameter.name?.lexeme == 'customSize' &&
        (parameter is FieldFormalParameter || parameter.finalKeyword != null),
  );

  bool get isSized => takesSuper('size') || superArgument('size') != null;

  bool _passesCustomSizeTo(String axis) {
    final value = superArgument(axis);
    return value != null && _startsWithCustomSize.hasMatch(value.toSource());
  }

  bool _forwards(String axis) =>
      takesSuper(axis) || superArgument(axis) != null;

  /// Whether this constructor itself hands the custom size of the class
  /// [className] to the base.
  bool forwardsItself(String className) {
    if (markSideClasses.contains(className)) {
      return takesSquareSize && _passesCustomSizeTo('customHeight');
    }
    if (heightOnlyClasses.contains(className)) {
      return _forwards('customHeight');
    }
    return takesSquareSize
        ? _passesCustomSizeTo('customWidth') &&
              _passesCustomSizeTo('customHeight')
        : _forwards('customWidth') && _forwards('customHeight');
  }
}

/// A constructor's hand-over to another constructor of the same class.
class _HandOver {
  _HandOver(this.target);

  /// The constructor handed to; null when the class declares no such one.
  final ConstructorElement? target;
}

class _Component {
  _Component(ClassDeclaration node)
    : name = node.namePart.typeName.lexeme,
      element = node.declaredFragment?.element,
      constructors = _constructorsOf(node);

  final String name;
  final ClassElement? element;
  final List<_Constructor> constructors;

  bool get isSized => constructors.any((constructor) => constructor.isSized);

  bool get forwardsCustomSize =>
      constructors.isNotEmpty &&
      constructors
          .where((constructor) => constructor.isPublic)
          .every((constructor) => _reachesBase(constructor, {}));

  String get correction {
    if (markSideClasses.contains(name)) {
      return 'Pass customSize to customHeight in super(...).';
    }
    if (heightOnlyClasses.contains(name)) {
      return 'Forward super.customHeight from every public constructor.';
    }
    return constructors.any((constructor) => constructor.takesSquareSize)
        ? 'Pass customSize to both customWidth and customHeight in super(...).'
        : 'Forward super.customWidth and super.customHeight from every public '
              'constructor.';
  }

  static List<_Constructor> _constructorsOf(ClassDeclaration node) {
    final body = node.body;
    final members = body is BlockClassBody ? body.members : <ClassMember>[];
    final namePart = node.namePart;
    return [
      if (namePart is PrimaryConstructorDeclaration)
        _Constructor(
          element: namePart.declaredFragment?.element,
          isPublic: _isPublic(namePart.constructorName?.name.lexeme),
          parameters: namePart.formalParameters.parameters,
          initializers: [
            for (final member in members)
              if (member is PrimaryConstructorBody) ...member.initializers,
          ],
        ),
      for (final member in members)
        if (member is ConstructorDeclaration)
          _Constructor(
            element: member.declaredFragment?.element,
            isPublic: _isPublic(member.name?.lexeme),
            parameters: member.parameters.parameters,
            initializers: member.initializers,
            declaration: member,
          ),
    ];
  }

  static bool _isPublic(String? name) => !(name?.startsWith('_') ?? false);

  /// Whether [constructor] forwards the custom size, following every hand-over
  /// to the constructor that does the work, private ones included. A missing
  /// or already seen target counts as forwarding.
  bool _reachesBase(_Constructor constructor, Set<_Constructor> seen) {
    if (!seen.add(constructor)) return true;
    final handOvers = _handOversOf(constructor);
    if (handOvers == null) return constructor.forwardsItself(name);
    return handOvers.every((handOver) {
      final target = handOver.target?.baseElement;
      for (final other in constructors) {
        if (target != null && other.element == target) {
          return _reachesBase(other, seen);
        }
      }
      return true;
    });
  }

  /// Where [constructor] hands over: `: this(...)`, a factory's redirect, or
  /// each result of a factory's body, when all of them build this same class;
  /// null otherwise.
  List<_HandOver>? _handOversOf(_Constructor constructor) {
    for (final initializer in constructor.initializers) {
      if (initializer is RedirectingConstructorInvocation) {
        return [_HandOver(initializer.element)];
      }
    }
    final declaration = constructor.declaration;
    if (declaration == null || declaration.factoryKeyword == null) return null;
    final redirected = declaration.redirectedConstructor;
    final handOvers = redirected != null
        ? [_handOverTo(redirected)]
        : _resultsOf(declaration.body).map(_handOverAt).toList();
    if (handOvers.isEmpty || handOvers.contains(null)) return null;
    return handOvers.nonNulls.toList();
  }

  _HandOver? _handOverAt(Expression result) {
    // A `.new()` result builds the factory's own class.
    if (result is DotShorthandConstructorInvocation) {
      final shorthand = result.constructorName.element;
      return shorthand is ConstructorElement ? _HandOver(shorthand) : null;
    }
    return result is InstanceCreationExpression
        ? _handOverTo(result.constructorName)
        : null;
  }

  _HandOver? _handOverTo(ConstructorName target) =>
      target.type.element == element ? _HandOver(target.element) : null;

  /// What [body] can return, with each conditional split into its branches.
  static Iterable<Expression> _resultsOf(FunctionBody body) {
    if (body is ExpressionFunctionBody) return _branchesOf(body.expression);
    final returns = _Returns();
    body.accept(returns);
    return returns.values.expand(_branchesOf);
  }

  static Iterable<Expression> _branchesOf(Expression expression) =>
      switch (expression.unParenthesized) {
        ConditionalExpression(:final thenExpression, :final elseExpression) => [
          ..._branchesOf(thenExpression),
          ..._branchesOf(elseExpression),
        ],
        final result => [result],
      };
}

/// The returned values of one function body, its closures left out.
class _Returns extends RecursiveAstVisitor<void> {
  final List<Expression> values = [];

  @override
  void visitReturnStatement(ReturnStatement node) {
    final value = node.expression;
    if (value != null) values.add(value);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}
}
