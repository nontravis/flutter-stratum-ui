import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// One named-param group of the constructor group order, with the fixed order
/// of the names it holds; an empty [fixedOrder] leaves the author's order.
class ConstructorGroup {
  const ConstructorGroup(this.name, {this.fixedOrder = const <String>[]});

  final String name;
  final List<String> fixedOrder;
}

/// The constructor group order, first group first. Every other named param is
/// content, every callback sits in [callbackGroup], and the override group
/// also takes every `<name>Metrics`.
const List<ConstructorGroup> constructorGroups = <ConstructorGroup>[
  ConstructorGroup('key', fixedOrder: <String>['key']),
  ConstructorGroup('content'),
  ConstructorGroup(
    'look',
    fixedOrder: <String>['style', 'variant', 'color', 'type'],
  ),
  ConstructorGroup(
    'size',
    fixedOrder: <String>['size', 'customSize', 'customWidth', 'customHeight'],
  ),
  ConstructorGroup(
    'state',
    fixedOrder: <String>['state', 'disabled', 'loading'],
  ),
  ConstructorGroup('themeMode', fixedOrder: <String>['themeMode']),
  ConstructorGroup('callback'),
  ConstructorGroup('override', fixedOrder: <String>['customStyle', 'metrics']),
];

const String _contentGroup = 'content';
const String callbackGroup = 'callback';
const String _overrideGroup = 'override';

/// Flutter function typedefs a `lib/src/` typedef does not declare.
const Set<String> _sdkFunctionTypes = <String>{
  'Function',
  'VoidCallback',
  'ValueChanged',
  'ValueSetter',
  'ValueGetter',
  'GestureTapCallback',
  'GestureLongPressCallback',
  'ReorderCallback',
  'SetTextHandler',
};

/// Flutter types that are not function types, which an `on[A-Z]` param may
/// still carry (`bool onColor`).
const Set<String> _sdkNonFunctionTypes = <String>{'bool'};

/// Flutter classes, not ending in `Widget`, whose subclass is a widget.
const Set<String> _widgetBases = <String>{
  'Semantics',
  'IgnorePointer',
  'ScrollView',
  'ListView',
  'InheritedTheme',
  'InheritedNotifier',
  'InheritedModel',
  'CustomScrollView',
  'SliverList',
  'SliverVariedExtentList',
  'SliverReorderableList',
  'FadeTransition',
  'DecoratedBox',
  'Flex',
  'ClipRRect',
};

/// Classes outside the index whose subclass is not a widget.
const Set<String> _nonWidgetBases = <String>{
  'State',
  'StatelessElement',
  'StatefulElement',
  'RenderObjectElement',
  'SliverMultiBoxAdaptorElement',
  'SliverReorderableListState',
  'ChangeNotifier',
  'ValueNotifier',
  'FocusNode',
  'ScrollController',
  'ScrollPositionWithSingleContext',
  'PageController',
  'TransformationController',
  'Intent',
  'Action',
  'ContextAction',
  'Drag',
  'OneSequenceGestureRecognizer',
  'ScaleGestureRecognizer',
  'CustomPainter',
  'CustomClipper',
  'BoxPainter',
  'Decoration',
  'OutlinedBorder',
  'GradientTransform',
  'RenderBox',
  'RenderProxyBox',
  'RenderShiftedBox',
  'RenderAligningShiftedBox',
  'RenderSemanticsAnnotations',
  'RenderRepaintBoundary',
  'RenderIgnorePointer',
  'RenderAnimatedOpacity',
  'RenderSliverList',
  'RenderSliverFixedExtentBoxAdaptor',
  'RenderSliverVariedExtentList',
  'ContainerBoxParentData',
  'BoxHitTestEntry',
  'ValueKey',
  'Tween',
  'ColorTween',
  'CompoundAnimation',
  'Simulation',
  'ShortcutActivator',
  'ReadingOrderTraversalPolicy',
  'MouseTrackerAnnotation',
  'SingleChildLayoutDelegate',
  'MultiChildLayoutDelegate',
  'LocalizationsDelegate',
  'IntrinsicColumnWidth',
  'ImageProvider',
  'ImageStreamCompleter',
  'PopupRoute',
  'PageRoute',
  'ScrollPhysics',
  'PageScrollPhysics',
  'ClampingScrollPhysics',
  'ScrollBehavior',
  'BytesLoader',
};

/// A constructor param as the group order reads it.
class CtorParam {
  const CtorParam({
    required this.name,
    required this.isNamed,
    required this.isCallback,
    this.isInternal = false,
  });

  final String name;
  final bool isNamed;
  final bool isCallback;

  /// Whether the param, or the field a `this.` param initializes, carries
  /// `@internal`; such a param takes no knob.
  final bool isInternal;
}

/// The part of the group order a named param takes: its group and its place
/// inside that group.
class _Slot {
  const _Slot(this.group, this.order);

  final int group;
  final int order;

  bool isBefore(_Slot other) =>
      group != other.group ? group < other.group : order < other.order;
}

/// Every class under [roots], by name; generated files are skipped and the
/// first declaration of a duplicate name stays.
Map<String, ClassDeclaration> classIndex(List<Directory> roots) =>
    _indexOf(_declarations(_sourcesUnder(roots)));

/// [classIndex] over source texts, for fixtures.
Map<String, ClassDeclaration> classIndexOfSources(Iterable<String> sources) =>
    _indexOf(_declarations(sources));

/// One problem per public class name that more than one file under [roots]
/// declares; the index keeps the first and resolves nothing.
List<String> duplicateClassProblems(List<Directory> roots) {
  final seen = <String>{};
  final problems = <String>[];
  for (final declaration in _declarations(_sourcesUnder(roots))) {
    final name = declaration.namePart.typeName.lexeme;
    if (_isPrivate(name)) continue;
    if (!seen.add(name)) problems.add('$name: declared more than once');
  }
  return problems;
}

/// The name of every `typedef` of a function type under [roots], new or
/// old style.
Set<String> functionTypedefs(List<Directory> roots) =>
    functionTypedefsOfSources(_sourcesUnder(roots));

/// [functionTypedefs] over source texts, for fixtures.
Set<String> functionTypedefsOfSources(Iterable<String> sources) {
  final typedefs = <String>{};
  for (final source in sources) {
    for (final declaration in _parse(source).declarations) {
      if (declaration is FunctionTypeAlias) {
        typedefs.add(declaration.name.lexeme);
      } else if (declaration is GenericTypeAlias &&
          declaration.functionType != null) {
        typedefs.add(declaration.name.lexeme);
      }
    }
  }
  return typedefs;
}

/// The params of [className]'s constructor named [constructor] (`''` for
/// the unnamed one), in declaration order.
List<CtorParam> constructorParams(
  String className,
  String constructor,
  Map<String, ClassDeclaration> index,
  Set<String> typedefs,
) {
  final declaration = index[className];
  final constructorDeclaration = declaration == null
      ? null
      : _constructorsOf(declaration)
            .where((c) => _constructorName(c) == constructor)
            .firstOrNull;
  if (constructorDeclaration == null) {
    throw StateError('$className has no constructor "$constructor"');
  }
  return <CtorParam>[
    for (final parameter in constructorDeclaration.parameters.parameters)
      CtorParam(
        name: _publicName(parameter),
        isNamed: parameter.isNamed,
        isCallback: _isCallback(parameter, className, index, typedefs),
        isInternal: _isInternal(parameter, className, index),
      ),
  ];
}

/// The name a caller writes for [parameter]: a named `this._field` formal is
/// named without its underscore.
String _publicName(FormalParameter parameter) {
  final name = parameter.name?.lexeme ?? '';
  return parameter.isNamed &&
          parameter is FieldFormalParameter &&
          _isPrivate(name)
      ? name.substring(1)
      : name;
}

/// The names of the public constructors [className] declares (`''` for the
/// unnamed one); a class that declares none has an empty list.
List<String> publicConstructors(
  String className,
  Map<String, ClassDeclaration> index,
) {
  final declaration = index[className];
  if (declaration == null) return const <String>[];
  return <String>[
    for (final constructor in _constructorsOf(declaration))
      if (!_isPrivate(_constructorName(constructor)))
        _constructorName(constructor),
  ];
}

/// Every public class declared under [components] whose superclass chain
/// reaches a Flutter widget base; a base outside the index that is neither a
/// known widget base nor a known non-widget base is an error.
List<String> componentClasses(
  Directory components,
  Map<String, ClassDeclaration> index,
) => componentClassesOfSources(_sourcesUnder([components]), index);

/// [componentClasses] over source texts, for fixtures.
List<String> componentClassesOfSources(
  Iterable<String> sources,
  Map<String, ClassDeclaration> index,
) {
  final names = <String>{};
  for (final declaration in _declarations(sources)) {
    final name = declaration.namePart.typeName.lexeme;
    if (_isPrivate(name)) continue;
    if (_reachesWidget(declaration, index)) names.add(name);
  }
  return names.toList()..sort();
}

/// The names of [params]' named params in the constructor group order, the
/// author's order kept among params that share a place.
List<String> namedParamsInOrder(List<CtorParam> params) {
  final named = params.where((param) => param.isNamed).toList();
  final positions = <String, int>{
    for (var i = 0; i < named.length; i++) named[i].name: i,
  };
  named.sort((a, b) {
    final slotA = _slotOf(a);
    final slotB = _slotOf(b);
    if (slotA.isBefore(slotB)) return -1;
    if (slotB.isBefore(slotA)) return 1;
    return positions[a.name]!.compareTo(positions[b.name]!);
  });
  return <String>[for (final param in named) param.name];
}

/// One problem per named param that sits before a param of an earlier group,
/// or of an earlier place inside its group.
List<String> constructorOrderProblems(
  String className,
  String constructor,
  List<CtorParam> params,
) {
  final label = '$className.${constructor.isEmpty ? 'new' : constructor}';
  final named = params.where((param) => param.isNamed).toList();
  final problems = <String>[];
  for (var i = 0; i < named.length; i++) {
    final slot = _slotOf(named[i]);
    final earlier = named
        .skip(i + 1)
        .map(_slotOf)
        .where((later) => later.isBefore(slot))
        .firstOrNull;
    if (earlier == null) continue;
    problems.add(
      '$label(${named[i].name}): breaks the constructor group order '
      '(${constructorGroups[slot.group].name} before '
      '${constructorGroups[earlier.group].name})',
    );
  }
  return problems;
}

/// One problem per pair of classes whose shared named params differ in
/// relative order, read from each class's unnamed constructor.
List<String> sharedOrderProblems(
  String first,
  String second,
  Map<String, ClassDeclaration> index,
  Set<String> typedefs,
) {
  final firstNames = _namedOf(constructorParams(first, '', index, typedefs));
  final secondNames = _namedOf(constructorParams(second, '', index, typedefs));
  final shared = firstNames.toSet().intersection(secondNames.toSet());
  final inFirst = firstNames.where(shared.contains).toList();
  final inSecond = secondNames.where(shared.contains).toList();
  if (inFirst.join(',') == inSecond.join(',')) return const <String>[];
  return <String>[
    '$first and $second: shared params differ in order '
        '(${inFirst.join(', ')} against ${inSecond.join(', ')})',
  ];
}

/// One catalog page whose story file declares a `Meta` with an `argsType`.
class CatalogPage {
  const CatalogPage({
    required this.storyFile,
    required this.component,
    required this.constructor,
    required this.knobsClass,
    this.knobsConstructor = '',
    this.wrapper,
  });

  /// The story file's path.
  final String storyFile;

  /// The component class the page shows; a [wrapper]'s mapped component.
  final String component;

  /// The component constructor the page shows (`''` for the unnamed one).
  final String constructor;

  /// The class the page's Playground reads its knobs from.
  final String knobsClass;

  /// The [knobsClass] constructor the page reads its knobs from (`''` for the
  /// unnamed one).
  final String knobsConstructor;

  /// The catalog page class the story file names in place of [component], when
  /// [catalogWrappers] maps it; null when the story names the component.
  final String? wrapper;

  /// The page as a message names it: the story file without its extension.
  String get label => storyFile.split('/').last.replaceAll('.stories.dart', '');
}

/// The story files directly in this folder have no Playground of component
/// knobs; the story files of its subfolders do.
const String _foundationFolder = 'foundation';

/// The pages whose component is a tile grid, which keep no knob-per-param
/// Playground.
const Set<String> tileGridComponents = <String>{
  'FlagsPage',
  'IconsPage',
  'PaymentPage',
};

/// The catalog pages that show a function, by name: no component constructor
/// holds their knobs.
const Set<String> functionPages = <String>{'Full loading'};

/// The catalog page classes that only forward their params to one component
/// constructor, by class: the component class and its constructor (`''` for
/// the unnamed one).
const Map<String, (String component, String constructor)> catalogWrappers =
    <String, (String component, String constructor)>{
      'TextAccordionPage': ('StratumAccordion', 'text'),
    };

/// The helper knob and the callback it switches, by component class: each
/// callback whose being set changes what the component draws.
const Map<String, (String helper, String callback)> helperKnobs =
    <String, (String helper, String callback)>{
      'StratumAvatarGroup': ('pressable', 'onPressed'),
      'StratumBarChart': ('selectable', 'onSelectionChanged'),
      'StratumLineChart': ('selectable', 'onSelectionChanged'),
      'StratumShareBar': ('selectable', 'onSelectionChanged'),
      'StratumCircleAvatar': ('pressable', 'onPressed'),
      'StratumSquaredAvatar': ('pressable', 'onPressed'),
      'StratumShortcut': ('pressable', 'onPressed'),
      'StratumLargeShortcut': ('pressable', 'onPressed'),
      'ModalLayout': ('closable', 'onClose'),
      'StratumAlert': ('closable', 'onClose'),
      'StratumInlineAlert': ('closable', 'onClose'),
      'StratumCallout': ('closable', 'onClose'),
      'StratumInlineCallout': ('closable', 'onClose'),
      'StratumWebView': ('navigationPolicy', 'onNavigationRequest'),
      'StratumBadge': ('removable', 'onRemove'),
      'StratumTag': ('removable', 'onRemove'),
      'StratumImage': ('removable', 'onRemove'),
      'StratumVideo': ('removable', 'onRemove'),
      'StratumCombobox': ('clearable', 'onCleared'),
      'StratumStepper': ('removable', 'onRemovePressed'),
      'StratumChatStatus': ('retryable', 'onRetryPressed'),
      'StratumFileAttachment': ('pressable', 'onFilePressed'),
      'StratumMediaAttachment': ('pressable', 'onMediaPressed'),
      'StratumChatMessage': ('pressable', 'onFilePressed'),
      'StratumChatMessageInput': ('removable', 'onUploadRemoved'),
      'StratumChatView': ('pressable', 'onFilePressed'),
      'StratumComment': ('editable', 'onEditSubmitted'),
      'StratumCommentsBlock': ('loadable', 'onLoadMore'),
      'StratumRating': ('selectable', 'onChanged'),
      'StratumEmojiRating': ('selectable', 'onChanged'),
      'StratumHorizontalSlider': ('selectable', 'onChanged'),
      'StratumVerticalSlider': ('selectable', 'onChanged'),
      'StratumTrackHorizontal': ('selectable', 'onChanged'),
      'StratumTrackVertical': ('selectable', 'onChanged'),
    };

/// The catalog pages under [widgetbookLib]: each story file except those
/// directly in the Foundation folder, whose top-level `meta` gives a component
/// constructor and an `argsType`, and whose component is no tile grid.
List<CatalogPage> catalogPages(
  Directory widgetbookLib, {
  Map<String, (String, String)> wrappers = catalogWrappers,
}) {
  final files =
      widgetbookLib
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.stories.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final pages = <CatalogPage>[];
  for (final file in files) {
    final relative = file.path.substring(widgetbookLib.path.length);
    final folders = relative.split(Platform.pathSeparator)..removeLast();
    if (folders.isNotEmpty && folders.last == _foundationFolder) continue;
    final page = catalogPageOfSource(
      file.path,
      file.readAsStringSync(),
      wrappers: wrappers,
    );
    if (page != null && !tileGridComponents.contains(page.component)) {
      pages.add(page);
    }
  }
  return pages;
}

/// The names of [knobsClass]'s [constructor] params, in order.
List<String> knobNames(
  String knobsClass,
  Map<String, ClassDeclaration> index, {
  String constructor = '',
}) => <String>[
  for (final param in constructorParams(
    knobsClass,
    constructor,
    index,
    const <String>{},
  ))
    param.name,
];

/// One problem when [page]'s component takes a helper knob and [knobs] lack
/// it, and one when [knobs] hold a knob of the callback itself.
List<String> helperKnobProblems(CatalogPage page, List<String> knobs) {
  final pair = helperKnobs[page.component];
  if (pair == null) return const <String>[];
  final (helper, callback) = pair;
  return <String>[
    if (knobs.contains(callback))
      '${page.label}: $callback has a knob of its own',
    if (!knobs.contains(helper))
      '${page.label}: $callback needs the helper knob $helper',
  ];
}

/// The constructor params no knob kind can hold, by `<Class>.<param>`, each
/// with the plain-words reason.
const Map<String, String> cannotOffer = <String, String>{
  'StratumScrollbar.controller': 'a controller object the story owns',
  'ReorderableListViewLayout.longPressDrag':
      'the reorderInput helper knob sets it with the handles a row draws',
  'StratumCombobox.displayStringForOption': 'a function of the option type',
  'StratumCombobox.useRootNavigator': 'the catalog stage needs false; a true knob would push the sheet outside the stage',
  'MenuItemRow.focusNode':
      'a focus node object the app owns; the story passes none',
  'StratumPopupMenu.child': 'a widget the story builds as the trigger',
  'StratumPopupMenu.controller':
      'a controller object the app owns; the story passes none',
  'StratumPopupMenu.useRootNavigator': 'the catalog stage needs false; a true knob would push the sheet outside the stage',
  'StratumDropdown.focusNode':
      'a focus node object the app owns; the story passes none',
  'StratumDropdown.useRootNavigator': 'the catalog stage needs false; a true knob would push the sheet outside the stage',
  'StratumIconDropdown.focusNode':
      'a focus node object the app owns; the story passes none',
  'StratumIconDropdown.useRootNavigator': 'the catalog stage needs false; a true knob would push the sheet outside the stage',
  'StratumTagDropdown.focusNode':
      'a focus node object the app owns; the story passes none',
  'StratumTagDropdown.useRootNavigator': 'the catalog stage needs false; a true knob would push the sheet outside the stage',
  'StratumTagInput.focusNode':
      'a focus node object the app owns; the story passes none',
  'StratumTextDropdown.focusNode':
      'a focus node object the app owns; the story passes none',
  'StratumTextDropdown.useRootNavigator': 'the catalog stage needs false; a true knob would push the sheet outside the stage',
  'StratumPopoverContainer.controller': 'a controller object the story owns',
  'StratumRichTooltipContainer.controller':
      'a controller object the story owns',
  'StratumSimpleTooltipContainer.controller':
      'a controller object the story owns',
  'StratumTextArea.controller': 'a controller object the story owns',
  'StratumTextArea.focusNode': 'a focus node object the story owns',
  'StratumPinInput.controller': 'a controller object the story owns',
  'StratumPinInput.focusNode': 'a focus node object the story owns',
  'StratumTextInput.controller': 'a controller object the story owns',
  'StratumTextInput.focusNode': 'a focus node object the story owns',
  'StratumCommentForm.controller': 'a controller object the story owns',
  'StratumChatMessageInput.controller': 'a controller object the story owns',
  'UnsavedChangesGuard.controller': 'a controller object the story owns',
  'StratumChatMessageInput.focusNode': 'a focus node object the story owns',
};

/// One problem per page whose component is no class of [index], naming its
/// story file, and one per [wrappers] entry no page uses.
List<String> catalogPageClassProblems(
  List<CatalogPage> pages,
  Map<String, ClassDeclaration> index, {
  Map<String, (String, String)> wrappers = catalogWrappers,
}) => <String>[
  for (final page in pages)
    if (!index.containsKey(page.component))
      '${page.storyFile}: ${page.component} is neither a component class nor '
          'a mapped catalog wrapper',
  for (final wrapper in wrappers.keys)
    if (!pages.any((page) => page.wrapper == wrapper))
      '$wrapper: no story file names this catalog wrapper',
];

/// One problem per [cannotOffer] entry that is not in [catalogParams], the
/// `<Class>.<param>` of every catalog page's constructor params.
List<String> staleCannotOfferProblems(
  Map<String, String> cannotOffer,
  Set<String> catalogParams,
) => <String>[
  for (final entry in cannotOffer.keys)
    if (!catalogParams.contains(entry))
      '$entry: names no param of a catalog page',
];

/// One problem per non-callback param of [page]'s constructor [params] that
/// has no knob in [knobs] (`key`, an internal param, and a [cannotOffer] param
/// excepted), and one per callback or internal param that has a knob.
List<String> knobCoverageProblems(
  CatalogPage page,
  List<CtorParam> params,
  List<String> knobs,
  Map<String, String> cannotOffer,
) => <String>[
  for (final param in params)
    if (param.isInternal && knobs.contains(param.name))
      '${page.label}: ${param.name} is internal but has a knob'
    else if (param.isCallback && knobs.contains(param.name))
      '${page.label}: ${param.name} is a callback but has a knob'
    else if (!param.isInternal &&
        !param.isCallback &&
        param.name != 'key' &&
        !knobs.contains(param.name) &&
        !cannotOffer.containsKey('${page.component}.${param.name}'))
      '${page.label}: ${param.name} has no knob',
];

/// One problem per param knob of [knobs] that sits before a knob of an earlier
/// constructor param, and one per helper knob (a knob no param of [params]
/// carries) that sits before a param knob.
List<String> knobOrderProblems(
  CatalogPage page,
  List<CtorParam> params,
  List<String> knobs,
) {
  final positions = <String, int>{
    for (var i = 0; i < params.length; i++) params[i].name: i,
  };
  final lastParamKnob = knobs.lastIndexWhere(positions.containsKey);
  final problems = <String>[];
  var highest = -1;
  for (var i = 0; i < knobs.length; i++) {
    final position = positions[knobs[i]];
    if (position == null) {
      if (i < lastParamKnob) {
        problems.add(
          '${page.label}: helper knob ${knobs[i]} comes before a param knob',
        );
      }
    } else if (position < highest) {
      problems.add(
        '${page.label}: knob ${knobs[i]} is out of constructor order',
      );
    } else {
      highest = position;
    }
  }
  return problems;
}

/// The catalog page [source] declares, or null when its `meta` gives no
/// component constructor and `argsType`; for fixtures.
CatalogPage? catalogPageOfSource(
  String path,
  String source, {
  Map<String, (String, String)> wrappers = catalogWrappers,
}) {
  for (final declaration in _parse(source).declarations) {
    if (declaration is! TopLevelVariableDeclaration) continue;
    for (final variable in declaration.variables.variables) {
      if (variable.name.lexeme != 'meta') continue;
      final arguments = _metaArguments(variable.initializer);
      if (arguments == null) return null;
      return _pageFromArguments(path, arguments, wrappers);
    }
  }
  return null;
}

NodeList<Argument>? _metaArguments(Expression? initializer) {
  if (initializer is InstanceCreationExpression &&
      initializer.constructorName.type.name.lexeme == 'Meta') {
    return initializer.argumentList.arguments;
  }
  if (initializer is MethodInvocation &&
      initializer.target == null &&
      initializer.methodName.name == 'Meta') {
    return initializer.argumentList.arguments;
  }
  return null;
}

CatalogPage? _pageFromArguments(
  String path,
  NodeList<Argument> arguments,
  Map<String, (String, String)> wrappers,
) {
  final positional = arguments.whereType<Expression>().firstOrNull;
  final argsType = arguments
      .whereType<NamedArgument>()
      .where((a) => a.name.lexeme == 'argsType')
      .firstOrNull;
  if (positional == null || argsType == null) return null;
  final target = positional.toSource().split('.');
  final knobs = argsType.argumentExpression.toSource().split('.');
  final mapped = wrappers[target.first];
  return CatalogPage(
    storyFile: path,
    component: mapped?.$1 ?? target.first,
    constructor: mapped?.$2 ?? _constructorOfTarget(target),
    knobsClass: knobs.first,
    knobsConstructor: _constructorOfTarget(knobs),
    wrapper: mapped == null ? null : target.first,
  );
}

/// The constructor a `Class.name` tear-off names, `''` for the unnamed one.
String _constructorOfTarget(List<String> target) =>
    target.length < 2 || target[1] == 'new' ? '' : target[1];

List<String> _namedOf(List<CtorParam> params) => <String>[
  for (final param in params)
    if (param.isNamed) param.name,
];

_Slot _slotOf(CtorParam param) {
  final name = param.name;
  if (param.isCallback) return _Slot(_groupIndex(callbackGroup), 0);
  if (name == 'customStyle') return _Slot(_groupIndex(_overrideGroup), 0);
  if (name == 'metrics') return _Slot(_groupIndex(_overrideGroup), 1);
  if (name.endsWith('Metrics')) return _Slot(_groupIndex(_overrideGroup), 2);
  for (var group = 0; group < constructorGroups.length; group++) {
    final order = constructorGroups[group].fixedOrder.indexOf(name);
    if (order >= 0 && constructorGroups[group].name != _overrideGroup) {
      return _Slot(group, order);
    }
  }
  return _Slot(_groupIndex(_contentGroup), 0);
}

int _groupIndex(String name) =>
    constructorGroups.indexWhere((group) => group.name == name);

bool _isCallback(
  FormalParameter parameter,
  String className,
  Map<String, ClassDeclaration> index,
  Set<String> typedefs,
) {
  final name = _publicName(parameter);
  if (!_isCallbackName(name)) return false;
  if (parameter.functionTypedSuffix != null) return true;
  final type =
      parameter.type ??
      _declaredType(className, parameter.name?.lexeme ?? '', index);
  if (type is GenericFunctionType) return true;
  final typeName = type is NamedType ? type.name.lexeme : null;
  if (typeName != null) {
    if (typedefs.contains(typeName) || _sdkFunctionTypes.contains(typeName)) {
      return true;
    }
    if (_sdkNonFunctionTypes.contains(typeName)) return false;
  }
  throw StateError(
    '$className.$name: cannot tell whether $name is a callback '
    '(${typeName == null ? 'its type is not declared in the source' : 'type $typeName'}); '
    'add the type to the function or non-function set',
  );
}

bool _isInternal(
  FormalParameter parameter,
  String className,
  Map<String, ClassDeclaration> index,
) {
  if (_hasInternal(parameter.metadata)) return true;
  final name = parameter.name?.lexeme ?? '';
  final declaration = index[className];
  if (declaration == null) return false;
  for (final member in declaration.body.members) {
    if (member is! FieldDeclaration) continue;
    if (member.fields.variables.any((v) => v.name.lexeme == name)) {
      return _hasInternal(member.metadata);
    }
  }
  return false;
}

bool _hasInternal(NodeList<Annotation> metadata) =>
    metadata.any((annotation) => annotation.name.name == 'internal');

bool _isCallbackName(String name) =>
    name.length > 2 &&
    name.startsWith('on') &&
    name.codeUnitAt(2) >= 0x41 &&
    name.codeUnitAt(2) <= 0x5A;

/// The declared type of field or typed constructor param [name], looked up
/// on [className] and then up its superclass chain.
TypeAnnotation? _declaredType(
  String className,
  String name,
  Map<String, ClassDeclaration> index,
) {
  String? current = className;
  final seen = <String>{};
  while (current != null && seen.add(current)) {
    final declaration = index[current];
    if (declaration == null) return null;
    for (final member in declaration.body.members) {
      if (member is! FieldDeclaration) continue;
      for (final variable in member.fields.variables) {
        if (variable.name.lexeme == name) return member.fields.type;
      }
    }
    for (final constructor in _constructorsOf(declaration)) {
      for (final parameter in constructor.parameters.parameters) {
        if (parameter.name?.lexeme == name && parameter.type != null) {
          return parameter.type;
        }
      }
    }
    current = _superName(declaration);
  }
  return null;
}

bool _reachesWidget(
  ClassDeclaration declaration,
  Map<String, ClassDeclaration> index,
) {
  String? current = _superName(declaration);
  final seen = <String>{};
  while (current != null && seen.add(current)) {
    final parent = index[current];
    if (parent == null) {
      if (current.endsWith('Widget') || _widgetBases.contains(current)) {
        return true;
      }
      if (_nonWidgetBases.contains(current)) return false;
      throw StateError(
        '${declaration.namePart.typeName.lexeme} extends $current, which is '
        'neither a known widget base nor a known non-widget base; add it to '
        'one of the two sets',
      );
    }
    current = _superName(parent);
  }
  return false;
}

String? _superName(ClassDeclaration declaration) =>
    declaration.extendsClause?.superclass.name.lexeme;

Iterable<ConstructorDeclaration> _constructorsOf(ClassDeclaration declaration) {
  if (declaration.namePart is PrimaryConstructorDeclaration) {
    throw StateError(
      '${declaration.namePart.typeName.lexeme} declares its constructor in '
      'the class header, which this check does not read',
    );
  }
  return declaration.body.members.whereType<ConstructorDeclaration>();
}

/// `''` for an unnamed constructor, `new` spelled out included.
String _constructorName(ConstructorDeclaration constructor) {
  final name = constructor.name?.lexeme ?? '';
  return name == 'new' ? '' : name;
}

bool _isPrivate(String name) => name.startsWith('_');

Map<String, ClassDeclaration> _indexOf(
  Iterable<ClassDeclaration> declarations,
) {
  final index = <String, ClassDeclaration>{};
  for (final declaration in declarations) {
    index.putIfAbsent(declaration.namePart.typeName.lexeme, () => declaration);
  }
  return index;
}

Iterable<ClassDeclaration> _declarations(Iterable<String> sources) sync* {
  for (final source in sources) {
    yield* _parse(source).declarations.whereType<ClassDeclaration>();
  }
}

CompilationUnit _parse(String source) =>
    parseString(content: source, throwIfDiagnostics: false).unit;

Iterable<String> _sourcesUnder(List<Directory> roots) sync* {
  for (final root in roots) {
    final files =
        root
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (file) =>
                  file.path.endsWith('.dart') &&
                  !file.path.endsWith('.g.dart') &&
                  !file.path.endsWith('.freezed.dart'),
            )
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in files) {
      yield file.readAsStringSync();
    }
  }
}
