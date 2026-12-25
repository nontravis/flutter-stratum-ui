import 'package:flutter/widgets.dart';

/// Marks [child] as a layer open over the page, such as a menu, a drawer, or
/// a modal, so that no scroll key pressed inside moves an area outside it.
///
/// Flutter's default scroll, which a page key or an arrow reaches once every
/// area has passed it on, moves the layer's own primary scroll view where it
/// would move one outside the layer. With no such view it is off, and the
/// app's own shortcuts on the key still run.
///
/// Internal: `layout.dart` does not export this file.
class ScrollKeyLayer extends StatefulWidget {
  const new({super.key, required this.child});

  final Widget child;

  /// The nearest layer above [context]; null on the page itself.
  static State<ScrollKeyLayer>? of(BuildContext context) =>
      context.findAncestorStateOfType<_ScrollKeyLayerState>();

  @override
  State<ScrollKeyLayer> createState() => _ScrollKeyLayerState();
}

class _ScrollKeyLayerState extends State<ScrollKeyLayer> {
  late final _actions = <Type, Action<Intent>>{
    ScrollIntent: _LayerScrollAction(this),
  };

  final _fallback = ScrollAction();

  /// The scroll action this layer's own one stands in front of, past those
  /// of the layers around, which would turn down this layer's scroll views.
  Action<ScrollIntent> _shadowed() =>
      switch (Actions.maybeFind<ScrollIntent>(context)) {
        _LayerScrollAction(:final layer) => layer._shadowed(),
        final found? => found,
        null => _fallback,
      };

  @override
  Widget build(BuildContext context) {
    return Actions(actions: _actions, child: widget.child);
  }
}

/// The scroll action inside [layer]: the one above it, kept to the scroll
/// views of the layer.
class _LayerScrollAction extends ContextAction<ScrollIntent> {
  new(this.layer);

  final _ScrollKeyLayerState layer;

  @override
  bool isEnabled(ScrollIntent intent, [BuildContext? context]) {
    if (context == null) return false;
    final origin = _originOf(context);
    if (origin == null) return false;
    final action = layer._shadowed();
    return action is ContextAction<ScrollIntent>
        ? action.isEnabled(intent, origin)
        : action.isEnabled(intent);
  }

  /// Where the shadowed action runs from for an intent from [context], so that
  /// it moves a view of [layer]; null when it would move one outside.
  ///
  /// An overlay is built below its trigger, so the nearest scroll view above
  /// [context] may be the page's, which Flutter's [ScrollAction] takes before
  /// it looks at the primary controller.
  BuildContext? _originOf(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable != null && _isInLayer(scrollable.context)) return context;
    final views = _primaryViewsOf(context);
    if (scrollable == null) {
      return views.every((view) => _isInLayer(view.storageContext))
          ? context
          : null;
    }
    final own = [
      for (final view in views)
        if (_isInLayer(view.storageContext)) view,
    ];
    return own.length == 1 ? own.single.notificationContext : null;
  }

  /// The scroll views in the tree that hold the primary controller in reach
  /// of [context].
  static List<ScrollContext> _primaryViewsOf(BuildContext context) => [
    for (final position
        in PrimaryScrollController.maybeOf(context)?.positions ??
            const <ScrollPosition>[])
      if (_isInTree(position.context.storageContext)) position.context,
  ];

  /// Whether [view] may look up its ancestors, which one that this frame took
  /// out of the tree may not.
  static bool _isInTree(BuildContext view) =>
      view is Element && (view.renderObject?.attached ?? false);

  /// Whether [view] lies in [layer] and in no layer inside it. The view is
  /// judged, never its controller: a route's primary controller sits above the
  /// mark while the list that holds it sits inside.
  bool _isInLayer(BuildContext view) => ScrollKeyLayer.of(view) == layer;

  @override
  Object? invoke(ScrollIntent intent, [BuildContext? context]) {
    final origin = _originOf(context!);
    if (origin == null) return null;
    return Actions.of(context).invokeAction(layer._shadowed(), intent, origin);
  }

  @override
  bool consumesKey(ScrollIntent intent) =>
      layer._shadowed().consumesKey(intent);
}
