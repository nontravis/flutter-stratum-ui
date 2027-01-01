import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// One shortcut of one scope, as two scopes may each declare the same id.
@internal
@immutable
final class ShortcutPress {
  const new({required this.link, required this.id});

  /// The link of the scope that declares the shortcut, compared by identity.
  final Object link;

  final String id;

  @override
  bool operator ==(Object other) =>
      other is ShortcutPress && identical(other.link, link) && other.id == id;

  @override
  int get hashCode => Object.hash(identityHashCode(link), id);
}

/// The shortcuts whose keys ran them within the last [lookTime], one holder
/// per process.
///
/// It owns every timer, so a component that leaves the tree has none to end.
@internal
final class ShortcutPresses with ChangeNotifier {
  new _();

  static final ShortcutPresses instance = ._();

  /// How long a component shows a press its keys caused.
  static const Duration lookTime = Duration(milliseconds: 100);

  /// The timer that ends each press held now.
  final Map<ShortcutPress, Timer> _timerOf = {};

  /// A copy of the presses that show now.
  Set<ShortcutPress> get held => Set.unmodifiable(_timerOf.keys);

  /// Shows [press] for [lookTime] from now; one that shows already goes on
  /// with no gap.
  void start(ShortcutPress press) {
    final running = _timerOf[press];
    running?.cancel();
    _timerOf[press] = Timer(lookTime, () => _end(press));
    if (running == null) notifyListeners();
  }

  void _end(ShortcutPress press) {
    _timerOf.remove(press);
    notifyListeners();
  }

  /// Drops the presses of [link] now and tells the listeners once this frame
  /// ends, as a listener may not rebuild while the tree unmounts.
  void dropAfterFrame(Object link) {
    final dropped = [
      for (final press in _timerOf.keys)
        if (identical(press.link, link)) press,
    ];
    if (dropped.isEmpty) return;
    for (final press in dropped) {
      _timerOf.remove(press)?.cancel();
    }
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => notifyListeners())
      ..scheduleFrame();
  }
}

/// Publishes the presses of [ShortcutPresses] to the subtree, where each
/// component rebuilds only for the ones it asked about.
@internal
class ShortcutPressScope extends StatefulWidget {
  const new({super.key, required this.child});

  final Widget child;

  /// Whether [press] shows now; false with no scope above. [context] rebuilds
  /// when that changes.
  static bool isPressed(BuildContext context, ShortcutPress press) =>
      InheritedModel.inheritFrom<_ShortcutPressModel>(
        context,
        aspect: press,
      )?.held.contains(press) ??
      false;

  @override
  State<ShortcutPressScope> createState() => _ShortcutPressScopeState();
}

class _ShortcutPressScopeState extends State<ShortcutPressScope> {
  @override
  void initState() {
    super.initState();
    ShortcutPresses.instance.addListener(_onPressesChanged);
  }

  @override
  void dispose() {
    ShortcutPresses.instance.removeListener(_onPressesChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ShortcutPressModel(
    held: ShortcutPresses.instance.held,
    child: widget.child,
  );

  void _onPressesChanged() => setState(() {});
}

class _ShortcutPressModel extends InheritedModel<ShortcutPress> {
  const new({required this.held, required super.child});

  final Set<ShortcutPress> held;

  @override
  bool updateShouldNotify(_ShortcutPressModel oldWidget) =>
      !setEquals(held, oldWidget.held);

  @override
  bool updateShouldNotifyDependent(
    _ShortcutPressModel oldWidget,
    Set<ShortcutPress> dependencies,
  ) => dependencies.any(
    (press) => held.contains(press) != oldWidget.held.contains(press),
  );
}
