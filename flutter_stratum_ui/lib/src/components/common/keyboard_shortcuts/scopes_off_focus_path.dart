import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';

/// Offers a key the focus path leaves to every shown shortcut scope on the
/// current route, so a screen's scopes run their keys wherever focus sits.
///
/// The scopes on the focus path inside the current route try the key first,
/// nearest first, as it bubbles. Then each innermost shown scope on the
/// current route off the path, deepest first and in tree order among equals,
/// walks its chain outward, skipping the scopes tried and stopping at those
/// above every route. Those, such as an app scope above the navigator, come
/// last, nearest first. The first scope that declares the keys decides, and
/// a disabled shortcut stops every later scope, so one press runs at most one.
@internal
abstract final class ScopesOffFocusPath {
  static final List<_Scope> _scopes = [];

  /// The focus manager that holds [_handleUnhandledKey], if any.
  static FocusManager? _manager;

  /// The press being dispatched; the late handler, its last step, clears it.
  static _Press? _press;

  /// Adds the scope whose subtree [node] wraps.
  ///
  /// - [route]: the route it shows on, null above every navigator.
  /// - [isShownByAncestors]: false while a `Visibility` or `TickerMode` above
  ///   hides it.
  static void add(
    FocusNode node,
    ShortcutLink link, {
    required ValueGetter<ModalRoute<Object?>?> route,
    required ValueGetter<bool> isShownByAncestors,
  }) {
    _scopes.add(_Scope(node, link, route, isShownByAncestors));
    final manager = FocusManager.instance;
    if (identical(manager, _manager)) return;
    _manager?.removeLateKeyEventHandler(_handleUnhandledKey);
    manager.addLateKeyEventHandler(_handleUnhandledKey);
    _manager = manager;
  }

  /// Removes the scope [node] wraps.
  static void remove(FocusNode node) {
    _scopes.removeWhere((scope) => identical(scope.node, node));
    if (_scopes.isNotEmpty) return;
    _manager?.removeLateKeyEventHandler(_handleUnhandledKey);
    _manager = null;
  }

  /// Runs [event] for the scope of [link] as the focus path reaches it;
  /// [isAboveRoutes] when the scope sits above every route, which first
  /// offers the key to the scopes off the path.
  static KeyEventResult handleOnFocusPath(
    ShortcutLink link,
    KeyEvent event, {
    required bool isAboveRoutes,
  }) {
    final press = _pressOf(event);
    var result = isAboveRoutes ? press.offerOffPath() : KeyEventResult.ignored;
    if (result == KeyEventResult.ignored) result = link.handleKey(event);
    if (result == KeyEventResult.skipRemainingHandlers) press.isStopped = true;
    return result;
  }

  static KeyEventResult _handleUnhandledKey(KeyEvent event) {
    final press = _pressOf(event);
    _press = null;
    if (press.isStopped) return KeyEventResult.ignored;
    return press.offerOffPath();
  }

  static _Press _pressOf(KeyEvent event) {
    final press = _press;
    if (press != null && identical(press.event, event)) return press;
    return _press = _Press(event);
  }
}

/// One key press on its way through the scopes.
final class _Press {
  new(this.event);

  final KeyEvent event;

  /// Whether a scope on the focus path stopped the press by a disabled match.
  bool isStopped = false;

  KeyEventResult? _offPathResult;

  /// Offers [event] once to each innermost shown scope on the current route
  /// off the focus path, each walking its chain outward, until one decides.
  KeyEventResult offerOffPath() => _offPathResult ??= _sweep();

  KeyEventResult _sweep() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) return KeyEventResult.ignored;
    final path = {focus, ...focus.ancestors};
    final tried = <ShortcutLink>{};
    final aboveRoutes = <ShortcutLink>{};
    final offPath = <_Scope>[];
    for (final scope in ScopesOffFocusPath._scopes) {
      final route = scope.route();
      if (route == null) {
        aboveRoutes.add(scope.link);
      } else if (path.contains(scope.node)) {
        tried.add(scope.link);
      } else if (route.isCurrent && scope.isShown) {
        offPath.add(scope);
      }
    }
    ShortcutLinkVisit visit(ShortcutLink link) {
      if (aboveRoutes.contains(link)) return ShortcutLinkVisit.stops;
      return tried.add(link)
          ? ShortcutLinkVisit.tries
          : ShortcutLinkVisit.passes;
    }

    for (final scope in _innermostInOrder(offPath)) {
      final result = scope.link.handleKeyAlongChain(event, visit);
      if (result != KeyEventResult.ignored) return result;
    }
    return KeyEventResult.ignored;
  }
}

/// The scopes of [scopes] with none of [scopes] below them, deepest first,
/// in tree order among equals.
List<_Scope> _innermostInOrder(List<_Scope> scopes) {
  final byNode = {for (final scope in scopes) scope.node: scope};
  final outer = <_Scope>{};
  for (final scope in scopes) {
    for (final ancestor in scope.node.ancestors) {
      final around = byNode[ancestor];
      if (around != null) outer.add(around);
    }
  }
  final innermost = [
    for (final scope in scopes)
      if (!outer.contains(scope)) scope,
  ];
  if (innermost.length < 2) return innermost;
  final treeOrder = _TreeOrder();
  return innermost..sort((a, b) {
    final byDepth = b.depth - a.depth;
    return byDepth != 0 ? byDepth : treeOrder.compare(a, b);
  });
}

/// Compares scopes by their place in the element tree, reading each element
/// path and each parent's children once.
final class _TreeOrder {
  final Map<_Scope, List<Element>> _paths = {};
  final Map<Element, List<Element>> _children = {};

  /// Negative when [a] comes before [b] in the element tree, positive after.
  int compare(_Scope a, _Scope b) {
    final pathA = _paths.putIfAbsent(a, () => _pathFromRoot(a.node.context));
    final pathB = _paths.putIfAbsent(b, () => _pathFromRoot(b.node.context));
    var split = 0;
    while (split < pathA.length &&
        split < pathB.length &&
        identical(pathA[split], pathB[split])) {
      split++;
    }
    if (split == 0 || split == pathA.length || split == pathB.length) return 0;
    final siblings = _children.putIfAbsent(pathA[split - 1], () {
      final children = <Element>[];
      pathA[split - 1].visitChildren(children.add);
      return children;
    });
    return siblings.indexOf(pathA[split]) - siblings.indexOf(pathB[split]);
  }

  static List<Element> _pathFromRoot(BuildContext? context) {
    if (context is! Element) return const [];
    final path = [context];
    context.visitAncestorElements((ancestor) {
      path.add(ancestor);
      return true;
    });
    return path.reversed.toList();
  }
}

final class _Scope {
  const new(this.node, this.link, this.route, this.isShownByAncestors);

  final FocusNode node;
  final ShortcutLink link;
  final ValueGetter<ModalRoute<Object?>?> route;
  final ValueGetter<bool> isShownByAncestors;

  int get depth => node.ancestors.length;

  /// Whether no `Visibility`, `TickerMode`, `ExcludeFocus`, or `Offstage`
  /// above hides the scope.
  bool get isShown =>
      isShownByAncestors() &&
      node.ancestors.every((ancestor) => ancestor.descendantsAreFocusable) &&
      !_isOffstage(node.context);

  static bool _isOffstage(BuildContext? context) {
    for (
      var render = context?.findRenderObject();
      render != null;
      render = render.parent
    ) {
      if (render is RenderOffstage && render.offstage) return true;
    }
    return false;
  }
}
