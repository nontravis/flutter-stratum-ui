import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The input that last pressed or keyed an editor, which decides the shape the
/// select tooltip opens in.
@internal
sealed class SelectTooltipInput {
  const new _();

  /// A touch, stylus, or other non-mouse press; it opens the row.
  const factory touch() = SelectTooltipTouch;

  /// A secondary click at the global [position]; it opens the list there.
  const factory secondaryClick(Offset position) = SelectTooltipSecondaryClick;

  /// A primary mouse press; it opens nothing.
  const factory primaryMouse() = SelectTooltipPrimaryMouse;

  /// The menu key or Shift+F10; it opens the list below the caret's line.
  const factory key() = SelectTooltipKey;

  /// The input of [event]: a mouse or trackpad gives a secondary click or a
  /// primary mouse press by its buttons, and any other device a touch.
  static SelectTooltipInput fromPointer(PointerDownEvent event) =>
      switch (event.kind) {
        PointerDeviceKind.mouse || PointerDeviceKind.trackpad
            when event.buttons & kSecondaryButton != 0 =>
          SelectTooltipSecondaryClick(event.position),
        PointerDeviceKind.mouse ||
        PointerDeviceKind.trackpad => const SelectTooltipPrimaryMouse(),
        _ => const SelectTooltipTouch(),
      };
}

@internal
final class SelectTooltipTouch extends SelectTooltipInput {
  const new() : super._();
}

@internal
final class SelectTooltipSecondaryClick extends SelectTooltipInput {
  const new(this.position) : super._();

  /// Where the click landed, in global coordinates.
  final Offset position;
}

@internal
final class SelectTooltipPrimaryMouse extends SelectTooltipInput {
  const new() : super._();
}

@internal
final class SelectTooltipKey extends SelectTooltipInput {
  const new() : super._();
}

/// Records the last input anywhere in the app: every pointer press, and the
/// menu key or Shift+F10 an input scope hears, so the newest one decides.
@internal
abstract final class SelectTooltipInputRecord {
  static bool _isRecording = false;
  static SelectTooltipInput? _last;

  /// The input an open of the toolbar last took; see [take].
  static SelectTooltipInput? _taken;

  /// The last input since recording started; null before any.
  static SelectTooltipInput? get last => _last;

  /// Starts recording pointer presses, once for the app.
  static void ensureRecording() {
    if (_isRecording) return;
    _isRecording = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  static void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _last = SelectTooltipInput.fromPointer(event);
    }
  }

  /// Records [input] as the last one; a pointer press records itself.
  static void record(SelectTooltipInput input) => _last = input;

  /// Takes [last] for one open of the toolbar and tells whether an earlier
  /// open took it already, such as Flutter showing the toolbar again after a
  /// scroll with no input between.
  static bool take() {
    final isTaken = _last != null && identical(_last, _taken);
    _taken = _last;
    return isTaken;
  }

  /// Stops recording and forgets every input, so a test starts as an app
  /// that has seen none.
  @visibleForTesting
  static void debugReset() {
    if (_isRecording) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    }
    _isRecording = false;
    _last = null;
    _taken = null;
  }
}

/// Opens the toolbar of [child], an editor, on the menu key or Shift+F10,
/// after it records the key in [SelectTooltipInputRecord].
@internal
class SelectTooltipInputScope extends StatefulWidget {
  const new({super.key, required this.child, required this.onMenuKey});

  final Widget child;

  /// Opens the toolbar of the focused editor; called after the menu key or
  /// Shift+F10 is recorded.
  final VoidCallback onMenuKey;

  @override
  State<SelectTooltipInputScope> createState() =>
      _SelectTooltipInputScopeState();
}

class _SelectTooltipInputScopeState extends State<SelectTooltipInputScope> {
  static const Map<ShortcutActivator, Intent> _menuKeys = {
    SingleActivator(LogicalKeyboardKey.contextMenu): _MenuKeyIntent(),
    SingleActivator(LogicalKeyboardKey.f10, shift: true): _MenuKeyIntent(),
  };

  late final Map<Type, Action<Intent>> _actions = {
    _MenuKeyIntent: CallbackAction<_MenuKeyIntent>(onInvoke: _onMenuKey),
  };

  @override
  void initState() {
    super.initState();
    SelectTooltipInputRecord.ensureRecording();
  }

  Object? _onMenuKey(_MenuKeyIntent intent) {
    SelectTooltipInputRecord.record(const SelectTooltipKey());
    widget.onMenuKey();
    return null;
  }

  @override
  Widget build(BuildContext context) => Shortcuts(
    shortcuts: _menuKeys,
    child: Actions(actions: _actions, child: widget.child),
  );
}

class _MenuKeyIntent extends Intent {
  const new();
}
