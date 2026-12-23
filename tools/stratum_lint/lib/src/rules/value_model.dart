import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:stratum_lint/src/stratum_file.dart';

const _valueModelName = 'valueModel';
const _otherFreezedNames = {'freezed', 'Freezed', 'themeModel'};

/// The folders a `@valueModel` class may live in.
const List<String> valueModelFolders = [
  'lib/src/components/common/model/',
  'lib/src/themes/',
  'lib/src/application/',
  'lib/src/animations/',
];

/// The one file that keeps its own `@Freezed` (it needs `map`).
const String plainFreezedFile = 'lib/src/themes/config/by_window_size.dart';

const _componentsFolder = 'lib/src/components/';
const _commonFolder = 'common';
const _freezedPartSuffix = '.freezed.dart';

/// Reports a freezed model off the shared `@valueModel` annotation, and a
/// `@valueModel` class outside the value model folders.
class ValueModel extends MultiAnalysisRule {
  /// Creates the rule.
  ValueModel()
    : super(
        name: 'stratum_value_model',
        description:
            'Annotate freezed models @valueModel and keep them in the '
            'value model folders.',
      );

  /// The annotation diagnostic.
  static const LintCode annotationCode = LintCode(
    'stratum_value_model',
    'A freezed model here takes @{0}.',
    correctionMessage:
        'Annotate it @valueModel from '
        'lib/src/themes/value_model.dart.',
  );

  /// The folder diagnostic.
  static const LintCode folderCode = LintCode(
    'stratum_value_model',
    'A @valueModel class lives in components/common/model/<component>/, '
        'themes/, application/, or animations/, or beside its component when '
        'its file imports a category component.',
    correctionMessage:
        'Move it to lib/src/components/common/model/<component>/ and export '
        'it through model.dart; keep it beside its component only when it '
        'holds a category component, which common may not import.',
    uniqueName: 'stratum_value_model_folder',
  );

  @override
  List<DiagnosticCode> get diagnosticCodes => [annotationCode, folderCode];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final file = StratumFile.of(context);
    if (file == null || file.app != StratumApp.library || !file.isLib) return;
    registry.addCompilationUnit(
      this,
      _Visitor(
        this,
        file,
        '${context.package!.root.path.replaceAll(r'\', '/')}/',
      ),
    );
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.file, this.rootPrefix);

  final ValueModel rule;
  final StratumFile file;

  /// The package root with a trailing slash, in posix form.
  final String rootPrefix;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final part = _freezedPart(node);
    if (part == null) return;
    final annotations = _modelAnnotations(node);
    if (annotations.isEmpty) {
      rule.reportAtNode(
        part,
        diagnosticCode: ValueModel.annotationCode,
        arguments: [_valueModelName],
      );
      return;
    }
    for (final annotation in annotations) {
      if (_isValueModel(annotation)) {
        _checkFolder(node, annotation);
      } else if (file.path != plainFreezedFile) {
        rule.reportAtNode(
          annotation,
          diagnosticCode: ValueModel.annotationCode,
          arguments: [_valueModelName],
        );
      }
    }
  }

  static PartDirective? _freezedPart(CompilationUnit unit) {
    for (final directive in unit.directives) {
      if (directive is PartDirective &&
          (directive.uri.stringValue ?? '').endsWith(_freezedPartSuffix)) {
        return directive;
      }
    }
    return null;
  }

  static List<Annotation> _modelAnnotations(CompilationUnit unit) => [
    for (final declaration in unit.declarations)
      for (final annotation in declaration.metadata)
        if (_isValueModel(annotation) ||
            _otherFreezedNames.contains(_nameOf(annotation)))
          annotation,
  ];

  static bool _isValueModel(Annotation annotation) =>
      _nameOf(annotation) == _valueModelName;

  static String _nameOf(Annotation annotation) {
    final name = annotation.name;
    return name is PrefixedIdentifier ? name.identifier.name : name.name;
  }

  void _checkFolder(CompilationUnit unit, Annotation annotation) {
    if (valueModelFolders.any(file.path.startsWith)) return;
    if (_importsACategoryComponent(unit)) return;
    rule.reportAtNode(annotation, diagnosticCode: ValueModel.folderCode);
  }

  bool _importsACategoryComponent(CompilationUnit unit) {
    for (final directive in unit.directives) {
      final resolved = switch (directive) {
        ImportDirective() => directive.libraryImport?.uri,
        ExportDirective() => directive.libraryExport?.uri,
        _ => null,
      };
      if (_isCategoryComponent(resolved)) return true;
    }
    return false;
  }

  bool _isCategoryComponent(DirectiveUri? resolved) {
    if (resolved is! DirectiveUriWithSource) return false;
    final path = resolved.source.fullName.replaceAll(r'\', '/');
    if (!path.startsWith(rootPrefix)) return false;
    final relative = path.substring(rootPrefix.length);
    if (!relative.startsWith(_componentsFolder)) return false;
    final rest = relative.substring(_componentsFolder.length);
    final slash = rest.indexOf('/');
    return slash > 0 && rest.substring(0, slash) != _commonFolder;
  }
}
