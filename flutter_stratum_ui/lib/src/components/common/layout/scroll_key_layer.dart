import 'package:flutter/widgets.dart';

/// Marks [child] as a layer open over the page, such as a menu, a drawer, or
/// a modal, so that no scroll key pressed inside moves an area outside it.
///
/// Flutter's default page scroll, which a page key reaches once every area
/// has passed it on, is off where it would move a scroll view outside the
/// layer; the app's own shortcuts on the key still run.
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

/// The scroll action inside [layer]: the one above it, turned off for a page
/// scroll that would move a scroll view outside the layer.
class _LayerScrollAction extends ContextAction<ScrollIntent> {
  new(this.layer);

  final _ScrollKeyLayerState layer;

  @override
  bool isEnabled(ScrollIntent intent, [BuildContext? context]) {
    if (context == null) return false;
    if (intent.type == ScrollIncrementType.page && _leavesLayer(context)) {
      return false;
    }
    final action = layer._shadowed();
    return action is ContextAction<ScrollIntent>
        ? action.isEnabled(intent, context)
        : action.isEnabled(intent);
  }

  /// Whether the view that Flutter's [ScrollAction] would move from
  /// [context] lies outside [layer]. The view is judged, never its
  /// controller: a route's primary controller sits above the mark while the
  /// list that holds it sits inside.
  bool _leavesLayer(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable != null) {
      return ScrollKeyLayer.of(scrollable.context) != layer;
    }
    final positions = PrimaryScrollController.maybeOf(context)?.positions;
    return positions?.any((position) {
          final view = position.context.storageContext;
          // A view this frame took out of the tree may look up no ancestor.
          return view is Element &&
              (view.renderObject?.attached ?? false) &&
              ScrollKeyLayer.of(view) != layer;
        }) ??
        false;
  }

  @override
  Object? invoke(ScrollIntent intent, [BuildContext? context]) =>
      Actions.of(context!).invokeAction(layer._shadowed(), intent, context);

  @override
  bool consumesKey(ScrollIntent intent) =>
      layer._shadowed().consumesKey(intent);
}
