import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _componentsFolder = 'lib/src/components/';
const _layoutFolder = 'lib/src/components/common/layout/';

/// Each raw Flutter widget and the layout primitive that replaces it.
const Map<String, String> rawToLayout = {
  'Container': 'ContainerLayout',
  'Column': 'ColumnLayout',
  'Row': 'RowLayout',
};

/// Reports a raw Flutter `Container`, `Column`, or `Row` in a component.
class NoRawLayout extends AnalysisRule {
  /// Creates the rule.
  NoRawLayout()
    : super(
        name: 'stratum_no_raw_layout',
        description: 'Build components on the Stratum layout primitives.',
      );

  /// The only diagnostic of this rule.
  static const LintCode code = LintCode(
    'stratum_no_raw_layout',
    'Raw {0} in a component.',
    correctionMessage: 'Build on {1} from components/common/layout/.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final file = StratumFile.of(context);
    if (file == null ||
        file.app != StratumApp.library ||
        !file.path.startsWith(_componentsFolder) ||
        file.path.startsWith(_layoutFolder)) {
      return;
    }
    final visitor = _Visitor(this);
    registry
      ..addInstanceCreationExpression(this, visitor)
      ..addConstructorReference(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final NoRawLayout rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) =>
      _check(node.constructorName);

  @override
  void visitConstructorReference(ConstructorReference node) =>
      _check(node.constructorName);

  void _check(ConstructorName constructor) {
    // The constructor's class, not the written name, which may be a type alias.
    final element = constructor.element?.enclosingElement;
    final uri = element?.library.uri;
    if (uri == null || !uri.toString().startsWith('package:flutter/')) return;
    final name = element!.name;
    final layout = rawToLayout[name];
    if (layout == null) return;
    rule.reportAtNode(constructor, arguments: [name!, layout]);
  }
}
