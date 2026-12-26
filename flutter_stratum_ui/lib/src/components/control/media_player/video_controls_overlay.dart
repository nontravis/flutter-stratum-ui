import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_glyph.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_scrubber_reach.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:meta/meta.dart';

/// The reasons the player holds its controls for.
enum _Hold { playback, spinner, focus, disabled }

/// The [child] bar at the foot of a picture: it fades with [visibility], and
/// holds it while the clip does not play, loads, stalls, or takes no input,
/// while a pointer is down on the bar, and while the keyboard's focus sits in
/// it. A hidden bar takes no pointer, and stays in the Tab order and the
/// semantics tree with its actions. A new [visibility] on a live overlay gets
/// none of these holds until each changes; key the overlay to change it.
///
/// Internal: no barrel exports this file.
@internal
class VideoControlsOverlay extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.visibility,
    required this.child,
  });

  // MARK: - Properties

  final MediaPlaybackController controller;
  final VideoControlsVisibility visibility;
  final Widget child;

  @override
  State<VideoControlsOverlay> createState() => _VideoControlsOverlayState();
}

class _VideoControlsOverlayState extends State<VideoControlsOverlay> {
  // MARK: - Properties

  /// Holds the focus of every control of the bar, the volume slider's too.
  final FocusNode _node = FocusNode(
    debugLabel: 'VideoControlsOverlay',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// The pointers down on the bar.
  final Set<int> _pressed = {};

  VideoControlsVisibility get _visibility => widget.visibility;

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_syncFocus);
    FocusVisibility.instance.addListener(_syncFocus);
    HardwareKeyboard.instance.addHandler(_handleKey);
    _listenTo(widget.controller);
    _afterFrame(_syncPlayback);
  }

  @override
  void didUpdateWidget(VideoControlsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_syncPlayback);
    _listenTo(widget.controller);
    _afterFrame(() {
      _syncPlayback();
      // A clip that is new starts with its controls.
      _visibility.noteUse();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isDisabled = StratumDisabledScope.of(context);
    final isReaderOn = MediaQuery.accessibleNavigationOf(context);
    _afterFrame(
      () => _visibility
        // No tap brings the bar of a disabled player back.
        ..hold(_Hold.disabled, isOn: isDisabled)
        ..isScreenReaderOn = isReaderOn,
    );
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_syncFocus);
    FocusVisibility.instance.removeListener(_syncFocus);
    HardwareKeyboard.instance.removeHandler(_handleKey);
    widget.controller.removeListener(_syncPlayback);
    for (final reason in [..._Hold.values, ..._pressed]) {
      _visibility.hold(reason, isOn: false);
    }
    _node.dispose();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final level = context.theme.animation.normal;
    final duration = context.reducesMotion ? Duration.zero : durationOf(level);
    return Focus(
      focusNode: _node,
      includeSemantics: false,
      // A press on the bar keeps it until the lift.
      child: Listener(
        onPointerDown: (event) => _press(event.pointer, isDown: true),
        onPointerUp: (event) => _press(event.pointer, isDown: false),
        onPointerCancel: (event) => _press(event.pointer, isDown: false),
        child: StackLayout(
          children: [
            MediaPlayLookBuilder(
              controller: widget.controller,
              builder: (context, look) {
                _holdSpinner(look.showsSpinner);
                return const SizedBox.shrink();
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ListenableBuilder(
                listenable: _visibility,
                builder: (context, child) => _PointerGate(
                  isShut: !_visibility.isShown,
                  child: AnimatedOpacity(
                    opacity: _visibility.isShown ? 1 : 0,
                    duration: duration,
                    curve: curveOf(level),
                    alwaysIncludeSemantics: true,
                    child: child,
                  ),
                ),
                child: VideoScrubberReach(child: widget.child),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MARK: - Private Methods

  void _listenTo(MediaPlaybackController controller) {
    if (!controller.isDisposed) controller.addListener(_syncPlayback);
  }

  /// Makes [change] once the frame is built: what a mount, a new widget, or a
  /// new dependency finds comes during a build, when no listener above this bar
  /// may be told.
  void _afterFrame(VoidCallback change) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) change();
      });

  /// A failed or ended clip does not play either; a loading one shows the
  /// spinner, which holds by itself.
  void _syncPlayback() => _visibility.hold(
    _Hold.playback,
    isOn: !widget.controller.value.isPlaying,
  );

  /// The spinner shows for a load, and for a stall once it has lasted.
  void _holdSpinner(bool isOn) =>
      _afterFrame(() => _visibility.hold(_Hold.spinner, isOn: isOn));

  /// Focus that a tap or a click left behind does not count.
  void _syncFocus() => _visibility.hold(
    _Hold.focus,
    isOn:
        _node.hasFocus &&
        FocusVisibility.instance.showsRing(FocusType.focusedVisible),
  );

  bool _handleKey(KeyEvent event) {
    assert(mounted, 'The key handler outlived its bar.');
    if (_node.hasFocus) _visibility.noteUse();
    return false;
  }

  void _press(int pointer, {required bool isDown}) {
    isDown ? _pressed.add(pointer) : _pressed.remove(pointer);
    _visibility.hold(pointer, isOn: isDown);
  }
}

/// Lets no pointer reach [child] while [isShut]. `IgnorePointer` would also
/// take the actions from a screen reader.
class _PointerGate extends SingleChildRenderObjectWidget {
  const new({required this.isShut, super.child});

  final bool isShut;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPointerGate(isShut: isShut);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPointerGate renderObject,
  ) => renderObject.isShut = isShut;
}

class _RenderPointerGate extends RenderProxyBox {
  new({required this.isShut});

  bool isShut;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !isShut && super.hitTest(result, position: position);
}
