import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Lets content inside a popover close it.
///
/// A popover publishes it above its content. Slot content a Developer builds
/// calls `StratumPopoverScope.of(context).close()` to close the popover it
/// sits in; focus then returns to the popover's trigger.
class StratumPopoverScope extends InheritedWidget {
  /// Publishes [onClose] to the content below.
  @internal
  const new({super.key, required super.child, required VoidCallback onClose})
    : _onClose = onClose;

  final VoidCallback _onClose;

  /// The scope above [context]; asserts when no popover holds it.
  static StratumPopoverScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No StratumPopoverScope above this context.');
    return scope!;
  }

  /// The scope above [context], else null.
  ///
  /// Registers no dependency, since a press handler reads it.
  static StratumPopoverScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StratumPopoverScope>();

  /// Closes the popover.
  void close() => _onClose();

  @override
  bool updateShouldNotify(StratumPopoverScope oldWidget) => false;
}
