import 'package:flutter/foundation.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Tracks the pointer's hover and press and the states the `state` prop forces.
mixin ButtonPointerStates<T extends StatefulWidget> on State<T> {
  /// The state the widget's `state` prop forces.
  FullWidgetState get forcedState;

  /// The controller the tap surface shows as its overlay.
  late final WidgetStatesController states = WidgetStatesController(
    _forcedStates,
  );

  bool _hovered = false;
  bool _pressed = false;
  bool _keyPressed = false;

  /// Whether the pointer hovers the button.
  bool get hovered => _hovered;

  /// Whether the pointer presses the button.
  bool get pressed => _pressed;

  Set<WidgetState> get _forcedStates => {
    if (forcedState == FullWidgetState.hovered) WidgetState.hovered,
    if (forcedState == FullWidgetState.pressed) WidgetState.pressed,
  };

  /// Records the pointer's hover and press and rebuilds on a change.
  void trackPointer({bool? hovered, bool? pressed}) {
    // A raw pointer listener still hears the lift of a press whose widget
    // has left the tree.
    if (!mounted) return;
    final nextHovered = hovered ?? _hovered;
    final nextPressed = pressed ?? _pressed;
    if (nextHovered == _hovered && nextPressed == _pressed) return;
    setState(() {
      _hovered = nextHovered;
      _pressed = nextPressed;
    });
  }

  /// Shows the pressed look on [states] while [isPressed], a press the keys
  /// caused, and takes it off after; a pointer or forced press stays.
  ///
  /// Call it on every build: a pointer that lifts during a key press takes the
  /// look off [states], and the rebuild for that lift puts it back.
  @internal
  void syncKeyPress({required bool isPressed}) {
    final wasPressed = _keyPressed;
    _keyPressed = isPressed;
    if (!wasPressed && !isPressed) return;
    states.update(
      WidgetState.pressed,
      isPressed || _pressed || forcedState == FullWidgetState.pressed,
    );
  }

  /// Moves [states] to the forced state, given the one before the update.
  void syncForcedState(FullWidgetState old) {
    for (final (forced, state) in [
      (FullWidgetState.hovered, WidgetState.hovered),
      (FullWidgetState.pressed, WidgetState.pressed),
    ]) {
      final was = old == forced;
      final now = forcedState == forced;
      if (was != now) states.update(state, now);
    }
  }

  @override
  void dispose() {
    states.dispose();
    super.dispose();
  }
}
