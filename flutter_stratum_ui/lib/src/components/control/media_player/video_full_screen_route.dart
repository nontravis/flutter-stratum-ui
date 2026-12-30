import 'dart:async';
import 'dart:ui' show FlutterView;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_key_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/browser_full_screen.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/browser_full_screen_stub.dart'
    if (dart.library.js_interop) 'package:flutter_stratum_ui/src/components/control/media_player/browser_full_screen_web.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_value_part.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style_scope.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// How long a player that left full screen waits for the window it opened in.
const Duration _kWindowWait = Duration(seconds: 10);

/// The full screen page of a video player: it fades in over the whole app
/// window, or comes at once with motion reduced.
///
/// Internal: no barrel exports this file.
@internal
class VideoFullScreenRoute extends PageRoute<void> {
  new({
    required this.builder,
    required this.transitionDuration,
    required this.curve,
  });

  // MARK: - Properties

  final WidgetBuilder builder;

  /// The curve the fade runs on.
  final Curve curve;

  @override
  final Duration transitionDuration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  // MARK: - Build

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: curve)),
    child: child,
  );
}

/// Draws a player on its page, told whether full screen holds the video's view
/// and what opens it.
@internal
typedef VideoFullScreenBuilder = Widget Function(
  BuildContext context,
  bool isFullScreen,
  VoidCallback? onOpen,
);

/// Opens and closes the full screen of one player, on the root navigator.
///
/// [builder] draws the player on its page, told whether full screen holds the
/// video's view and what opens it, which is null while [canOpen] is false.
/// [pageBuilder] draws the player in full
/// screen, told what leaves it and whether it still holds the view; the page
/// takes the view back in the frame full screen gives it up, so one of the two
/// has it at any time. Full screen also goes with its player and its
/// controller.
///
/// A lazy list keeps the player's row from the open until the window is the one
/// full screen opened in again, since a phone turns back only after the route
/// has gone; a window that stays changed lets the row go after 10 s.
///
/// Internal: no barrel exports this file.
@internal
class VideoFullScreenHost extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.canOpen,
    required this.builder,
    required this.pageBuilder,
  });

  // MARK: - Properties

  final VideoPlaybackController controller;
  final bool canOpen;
  final VideoFullScreenBuilder builder;
  final Widget Function(
    BuildContext context,
    VoidCallback onLeave,
    bool holdsView,
  )
  pageBuilder;

  @override
  State<VideoFullScreenHost> createState() => _VideoFullScreenHostState();
}

class _VideoFullScreenHostState extends State<VideoFullScreenHost>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  // MARK: - Properties

  /// The route from its push until it has left the screen.
  VideoFullScreenRoute? _route;

  /// Whether full screen holds the view: from the push until the pop.
  bool _isHeld = false;

  BrowserFullScreen? _browser;
  StreamSubscription<void>? _browserLeft;

  /// Told when the player that the route draws has changed.
  final ValueNotifier<int> _revision = ValueNotifier(0);

  /// The last builder, which the route reads also after this state is gone.
  late Widget Function(BuildContext, VoidCallback, bool) _pageBuilder =
      widget.pageBuilder;

  bool _isDisabled = false;

  /// The window full screen opened in; its size is non-null while the row is
  /// kept.
  FlutterView? _view;
  Size? _openedSize;
  Timer? _windowWait;

  bool get _canStay => widget.canOpen && !_isDisabled;

  @override
  bool get wantKeepAlive => _openedSize != null;

  // MARK: - Lifecycle

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _listenTo(widget.controller);
  }

  @override
  void didChangeMetrics() {
    if (_route == null && _view?.physicalSize == _openedSize) _letGo();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isDisabled = StratumDisabledScope.of(context);
    if (!_canStay) _closeAfterFrame();
  }

  @override
  void didUpdateWidget(VideoFullScreenHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pageBuilder = widget.pageBuilder;
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleController);
      _listenTo(widget.controller);
      _closeAfterFrame();
    } else if (!_canStay) {
      _closeAfterFrame();
    } else if (_route != null) {
      _afterFrame(() {
        if (mounted) _revision.value++;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_handleController);
    _windowWait?.cancel();
    _closeAfterFrame();
    // A root navigator that goes takes the route with no pop.
    _leaveBrowser();
    super.dispose();
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.builder(context, _isHeld, widget.canOpen ? _open : null);
  }

  // MARK: - Private Methods

  void _listenTo(VideoPlaybackController controller) {
    if (!controller.isDisposed) controller.addListener(_handleController);
  }

  void _handleController() {
    if (widget.controller.isDisposed) _closeAfterFrame();
  }

  void _open() {
    if (_route != null || widget.controller.isDisposed) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final level = context.theme.animation.normal;
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final direction = Directionality.of(context);
    // The route may build after this state is gone, so it reads nothing of it
    // but these.
    final controller = widget.controller;
    final revision = _revision;
    final route = VideoFullScreenRoute(
      transitionDuration: context.reducesMotion
          ? Duration.zero
          : durationOf(level),
      curve: curveOf(level),
      builder: (_) => themes.wrap(
        Directionality(
          textDirection: direction,
          child: _VideoFullScreenPage(
            controller: controller,
            onLeave: _leave,
            child: ListenableBuilder(
              listenable: revision,
              builder: (context, _) =>
                  _pageBuilder(context, () => _leave(context), _isHeld),
            ),
          ),
        ),
      ),
    );
    setState(() {
      _route = route;
      _isHeld = true;
    });
    _keepRow();
    _enterBrowser();
    navigator.push(route);
    unawaited(route.popped.then((_) => _handlePopped()));
    unawaited(
      route.completed.then((_) {
        if (mounted && _route == route) _handleGone();
      }),
    );
  }

  /// Pops full screen while its route is the current one, so a press that
  /// lands as it closes does not take the page too.
  static void _leave(BuildContext context) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.maybePop(context);
    }
  }

  void _keepRow() {
    _windowWait?.cancel();
    _view = View.of(context);
    // A second open before the window is back keeps the first one's.
    _openedSize ??= _view!.physicalSize;
    updateKeepAlive();
  }

  /// The route has left the screen: the window turns back from here on.
  void _handleGone() {
    setState(() => _route = null);
    if (_view?.physicalSize == _openedSize) return _letGo();
    _windowWait = Timer(_kWindowWait, _letGo);
  }

  void _letGo() {
    _windowWait?.cancel();
    if (_openedSize == null) return;
    _openedSize = null;
    updateKeepAlive();
  }

  /// Gives the view back to the page at once, while the route still fades.
  void _handlePopped() {
    _leaveBrowser();
    _isHeld = false;
    if (!mounted) return;
    setState(() {});
    _revision.value++;
  }

  /// Takes the route off the screen at once, after the frame, as this may run
  /// during a build. Each caller is in a frame, or disposes of the controller,
  /// which rebuilds the route's parts.
  void _closeAfterFrame() {
    final route = _route;
    if (route == null) return;
    _afterFrame(() {
      if (route.isActive) route.navigator?.removeRoute(route);
    });
  }

  void _afterFrame(VoidCallback change) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => change());

  void _enterBrowser() {
    final browser = createBrowserFullScreen();
    _browser = browser;
    var isEntered = false;
    // The browser's own key takes the route with it.
    _browserLeft = browser.left.listen((_) {
      final route = _route;
      if (!isEntered || route == null || !route.isActive) return;
      route.isCurrent
          ? route.navigator?.pop()
          : route.navigator?.removeRoute(route);
    });
    unawaited(
      browser.enter().then((entered) {
        isEntered = entered;
        // The route may have closed while the browser answered.
        if (_browser != browser) unawaited(browser.exit());
      }),
    );
  }

  void _leaveBrowser() {
    unawaited(_browserLeft?.cancel());
    unawaited(_browser?.exit());
    _browserLeft = null;
    _browser = null;
  }
}

/// What the full screen route draws around the player: black, the system's
/// bars hidden, and its own keys, with none of the page's.
class _VideoFullScreenPage extends StatelessWidget {
  const new({
    required this.controller,
    required this.onLeave,
    required this.child,
  });

  final VideoPlaybackController controller;

  /// What Escape runs.
  final void Function(BuildContext context) onLeave;

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaValuePart<bool>(
    controller: controller,
    // Read on each change: the size comes with the value that reports ready.
    select: (_) => _isWide,
    builder: (context, isWide) => SystemStyleScope(
      // The bars and the turn reach Android and iOS alone.
      style: SystemStyle(
        barMode: SystemBarMode.immersiveSticky,
        orientations: isWide
            ? const [
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : null,
      ),
      child: _buildLayer(context),
    ),
  );

  Widget _buildLayer(BuildContext context) {
    final ground = StratumTheme.of(context).transparent.black.p100;
    return ScrollKeyLayer(
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        child: Shortcuts(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          },
          child: Actions(
            actions: {
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) {
                  onLeave(context);
                  return null;
                },
              ),
            },
            // The bars lie over this black once the person swipes them back.
            child: SystemBarFill(
              color: ground,
              child: Material(
                color: ground,
                child: HitOnlyRegion(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool get _isWide {
    if (controller.isDisposed) return false;
    final size = controller.pictureSize;
    return size != null && size.width > size.height;
  }
}
