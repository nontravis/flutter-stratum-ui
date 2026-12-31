import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// The presses a surface takes, from none to all.
@internal
enum PressTake {
  none,

  /// A touch long press alone; a tap and every mouse press stay free.
  touchLongPress,
  every,
}

/// Marks [child] as part of a surface a person presses, so what lies in it
/// leaves to the surface the presses it takes.
@internal
class PressSurface extends StatelessWidget {
  const new({super.key, this.isPressable = true, required this.child})
    : _take = PressTake.every,
      _isBoundary = false;

  /// Marks [child] as part of a surface that takes only a touch long press.
  const new longPress({super.key, this.isPressable = true, required this.child})
    : _take = PressTake.touchLongPress,
      _isBoundary = false;

  /// Marks [child] as standing outside every surface around it, as an overlay
  /// opened from one does.
  const new boundary({super.key, required this.child})
    : isPressable = false,
      _take = PressTake.none,
      _isBoundary = true;

  /// Whether this surface takes a press while enabled; one that does not
  /// passes on what is around it.
  final bool isPressable;

  final Widget child;
  final PressTake _take;
  final bool _isBoundary;

  /// What the surfaces around [context] take together.
  static PressTake takenAround(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PressSurfaceScope>()?.take ??
      PressTake.none;

  PressTake _takeWith(PressTake around) =>
      isPressable && _take.index > around.index ? _take : around;

  @override
  Widget build(BuildContext context) => _PressSurfaceScope(
    take: _isBoundary ? PressTake.none : _takeWith(takenAround(context)),
    child: child,
  );
}

class _PressSurfaceScope extends InheritedWidget {
  const new({required this.take, required super.child});

  final PressTake take;

  @override
  bool updateShouldNotify(_PressSurfaceScope oldWidget) =>
      take != oldWidget.take;
}
