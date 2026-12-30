import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:meta/meta.dart';

/// Marks [child] as part of a surface a person presses, so what lies in it
/// leaves the press to the surface.
@internal
class PressSurface extends StatelessWidget {
  const new({super.key, this.isPressable = true, required this.child})
    : _isBoundary = false;

  /// Marks [child] as standing outside every surface around it, as an overlay
  /// opened from one does.
  const new boundary({super.key, required this.child})
    : isPressable = false,
      _isBoundary = true;

  /// Whether this surface takes a press while enabled; one that does not
  /// passes on what is around it.
  final bool isPressable;

  final Widget child;
  final bool _isBoundary;

  /// Whether [context] sits in a surface a person presses, a disabled one
  /// included.
  static bool isAround(BuildContext context) =>
      _isMarked(context) || StratumDisabledScope.of(context);

  static bool _isMarked(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_PressSurfaceScope>()
          ?.isPressable ??
      false;

  @override
  Widget build(BuildContext context) => _PressSurfaceScope(
    isPressable: !_isBoundary && (isPressable || _isMarked(context)),
    child: child,
  );
}

class _PressSurfaceScope extends InheritedWidget {
  const new({required this.isPressable, required super.child});

  final bool isPressable;

  @override
  bool updateShouldNotify(_PressSurfaceScope oldWidget) =>
      isPressable != oldWidget.isPressable;
}
