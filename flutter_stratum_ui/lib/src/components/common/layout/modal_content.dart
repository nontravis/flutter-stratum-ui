import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_content_spec.dart';
import 'package:meta/meta.dart';

/// The [ModalContentSpec] the content of one modal route has attached.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalContentController {
  /// In attach order, so content that leaves hands [spec] back to the one
  /// under it, such as the first page under a pushed one.
  final Map<Object, ModalContentSpec> _specs = {};
  final _Signal _changed = _Signal();
  final _Signal _settled = _Signal();
  var _settling = false;
  var _disposed = false;

  /// The spec of the content attached last; null with none attached.
  ModalContentSpec? get spec => _specs.values.lastOrNull;

  /// Fires at once, also while the tree builds, so a listener may only mark
  /// semantics.
  Listenable get changed => _changed;

  /// Fires after the frame, for a listener that rebuilds.
  Listenable get settled => _settled;

  void attach(Object owner, ModalContentSpec spec) =>
      _update(() => _specs[owner] = spec);

  void detach(Object owner) => _update(() => _specs.remove(owner));

  void dispose() {
    _disposed = true;
    _changed.dispose();
    _settled.dispose();
  }

  void _update(VoidCallback change) {
    if (_disposed) return;
    final before = spec;
    change();
    if (spec == before) return;
    _changed.fire();
    if (_settling) return;
    _settling = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _settling = false;
        if (!_disposed) _settled.fire();
      })
      ..ensureVisualUpdate();
  }
}

class _Signal extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// Hands the route's [ModalContentController] to the content below it.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalContentScope extends InheritedWidget {
  const new({super.key, required this.controller, required super.child});

  final ModalContentController controller;

  /// The controller of the modal route above [context], else null.
  static ModalContentController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ModalContentScope>()
      ?.controller;

  @override
  bool updateShouldNotify(ModalContentScope oldWidget) =>
      controller != oldWidget.controller;
}
