import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_focus_gate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_content_spec.dart';
import 'package:meta/meta.dart';

/// The [ModalContentSpec] the content of one modal route has attached.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalContentController {
  new({this._isRouteCurrent = _always});

  static bool _always() => true;

  final ValueGetter<bool> _isRouteCurrent;

  /// Shut from the moment [spec] turns loading until [reopen].
  final ModalFocusGate focus = ModalFocusGate();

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

  /// Lets focus into the content again after this frame, unless [spec] is
  /// loading by then. Call again when the route or its scope gets the focus
  /// back, since [focus] waits for both.
  void reopen() {
    if (!focus.isShut) return;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (_disposed || _isLoading) return;
        focus.open(isCurrent: _isRouteCurrent());
      })
      ..ensureVisualUpdate();
  }

  bool get _isLoading => spec?.loading ?? false;

  void dispose() {
    _disposed = true;
    focus.dispose();
    _changed.dispose();
    _settled.dispose();
  }

  void _update(VoidCallback change) {
    if (_disposed) return;
    final before = spec;
    change();
    if (spec == before) return;
    if (_isLoading) focus.shut();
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

/// Scopes and names a modal route after what [content] holds.
///
/// With a spec attached, the label is [label], else the spec's name, then its
/// description, and the role is an alert dialog or a dialog. With none, the
/// label is [label], else [fallbackLabel], with no role.
///
/// A render object, not a `Semantics` rebuild: the route builds before its
/// content, so a rebuild would send [fallbackLabel] in the first frame, and a
/// screen reader speaks that one.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalRouteSemantics extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.label,
    required this.fallbackLabel,
    required this.content,
    required super.child,
  });

  /// The show call's own label.
  final String? label;

  /// The built-in dialog or sheet label.
  final String fallbackLabel;

  final ModalContentController content;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderModalRouteSemantics(
        label: label,
        fallbackLabel: fallbackLabel,
        content: content,
        textDirection: Directionality.maybeOf(context),
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderModalRouteSemantics)
      ..label = label
      ..fallbackLabel = fallbackLabel
      ..content = content
      ..textDirection = Directionality.maybeOf(context);
  }
}

class _RenderModalRouteSemantics extends RenderProxyBox {
  new({
    required this._label,
    required this._fallbackLabel,
    required this._content,
    required this._textDirection,
  });

  String? _label;
  set label(String? value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  String _fallbackLabel;
  set fallbackLabel(String value) {
    if (value == _fallbackLabel) return;
    _fallbackLabel = value;
    markNeedsSemanticsUpdate();
  }

  ModalContentController _content;
  set content(ModalContentController value) {
    if (value == _content) return;
    if (attached) _content.changed.removeListener(markNeedsSemanticsUpdate);
    _content = value;
    if (attached) _content.changed.addListener(markNeedsSemanticsUpdate);
    markNeedsSemanticsUpdate();
  }

  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _content.changed.addListener(markNeedsSemanticsUpdate);
  }

  @override
  void detach() {
    _content.changed.removeListener(markNeedsSemanticsUpdate);
    super.detach();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    final spec = _content.spec;
    config
      ..explicitChildNodes = true
      ..scopesRoute = true
      ..namesRoute = true
      ..textDirection = _textDirection
      ..label = spec == null
          ? _label ?? _fallbackLabel
          : [_label ?? spec.name, ?spec.description].join(', ');
    if (spec != null) {
      config.role = spec.isAlertDialog
          ? SemanticsRole.alertDialog
          : SemanticsRole.dialog;
    }
  }
}
