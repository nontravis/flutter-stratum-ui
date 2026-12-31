import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _componentsFolder = 'lib/src/components/';
const _shortcutType = 'StratumKeyboardShortcut';
const _hintType = 'ShortcutHint';
const _hintRead = 'of';

/// Reports a component that takes a shortcut and never reads its hint.
class ShortcutHintRead extends AnalysisRule {
  /// Creates the rule.
  ShortcutHintRead()
    : super(
        name: 'stratum_shortcut_hint',
        description:
            'Read the shortcut a component takes through ShortcutHint.',
      );

  /// The diagnostic.
  static const LintCode code = LintCode(
    'stratum_shortcut_hint',
    'The component takes a shortcut and does not read it through ShortcutHint.',
    correctionMessage:
        'Read it with ShortcutHint.of, which gives the caps, the name, the '
        'tap, and the press.',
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
    registry.addClassDeclaration(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final ShortcutHintRead rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final element = node.declaredFragment?.element;
    if (element == null || !_extends(element, 'Widget')) return;
    final fields = _shortcutFields(node);
    if (fields.isEmpty || _readsHint(node, element)) return;
    fields.forEach(rule.reportAtToken);
  }

  /// The names of the instance fields that hold a shortcut, those a primary
  /// constructor declares included.
  static List<Token> _shortcutFields(ClassDeclaration node) {
    final namePart = node.namePart;
    final body = node.body;
    return [
      if (namePart is PrimaryConstructorDeclaration)
        for (final parameter in namePart.formalParameters.parameters)
          if (parameter.finalKeyword != null &&
              _isShortcut(parameter.declaredFragment?.element.type))
            ?parameter.name,
      if (body is BlockClassBody)
        for (final member in body.members)
          if (member is FieldDeclaration && !member.isStatic)
            for (final variable in member.fields.variables)
              if (_isShortcut(variable.declaredFragment?.element.type))
                variable.name,
    ];
  }

  static bool _isShortcut(DartType? type) =>
      type?.element?.name == _shortcutType;

  static bool _extends(ClassElement element, String name) =>
      element.allSupertypes.any((type) => type.element.name == name);

  /// Whether [node], or a `State` of its [widget] in the same library, reads
  /// the hint.
  bool _readsHint(ClassDeclaration node, ClassElement widget) {
    return context.allUnits
        .expand((unit) => unit.unit.declarations)
        .whereType<ClassDeclaration>()
        .any(
          (other) =>
              (other == node || _isStateOf(other, widget)) && _callsHint(other),
        );
  }

  static bool _isStateOf(ClassDeclaration node, ClassElement widget) =>
      node.declaredFragment?.element.allSupertypes.any(
        (type) =>
            type.element.name == 'State' &&
            type.typeArguments.firstOrNull?.element == widget,
      ) ??
      false;

  static bool _callsHint(ClassDeclaration node) {
    final search = _HintReadSearch();
    node.accept(search);
    return search.isFound;
  }
}

/// Looks for a call of `ShortcutHint.of` anywhere under a node.
class _HintReadSearch extends RecursiveAstVisitor<void> {
  bool isFound = false;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _check(node.methodName);
    super.visitMethodInvocation(node);
  }

  @override
  void visitDotShorthandInvocation(DotShorthandInvocation node) {
    _check(node.memberName);
    super.visitDotShorthandInvocation(node);
  }

  void _check(SimpleIdentifier method) {
    if (method.name == _hintRead &&
        method.element?.enclosingElement?.name == _hintType) {
      isFound = true;
    }
  }
}
