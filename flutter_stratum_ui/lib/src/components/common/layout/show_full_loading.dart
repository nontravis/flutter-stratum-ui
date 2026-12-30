import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/loading_keys.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/loading_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart'
    show PageAreasRegistry;
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas_wake.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

const Duration _lookDelay = Duration(milliseconds: 300);

const Duration _minimumLook = Duration(milliseconds: 500);

/// Blocks the app until [task] ends, then returns its value or throws its
/// error.
///
/// Input is refused from this call on. The full loading layer shows only for a
/// task still running after 300 ms, and then stays at least 500 ms.
///
/// - [label]: drawn and announced; null takes the built-in loading label.
/// - [showLabel]: false keeps the announcement and draws no text.
/// - [useRootNavigator]: false covers the nearest navigator only.
Future<T> showFullLoading<T>(
  BuildContext context, {
  required Future<T> task,
  String? label,
  bool showLabel = true,
  bool inverse = false,
  bool useRootNavigator = true,
}) async {
  assert(
    label != '',
    'showFullLoading label must not be empty; pass null for the built-in one.',
  );
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final motion = context.theme.animation.fast;
  final duration = motion.duration ?? Duration.zero;
  final route = _FullLoadingRoute(
    label: label ?? builtInLabelsOf(context).loadingLabel,
    showLabel: showLabel,
    inverse: inverse,
    carry: InheritedTheme.capture(from: context, to: navigator.context).wrap,
    host: navigator,
    reverseTransitionDuration: motion.reverseDuration ?? duration,
  )..pageAreas = PageAreasRegistry.controllerOf(context);
  navigator.push(route);
  try {
    return await task;
  } finally {
    await route.close();
  }
}

/// The route of one call: its barrier refuses pointers from the first frame,
/// and its page draws the layer while this is the newest route on its
/// navigator whose wait is over.
class _FullLoadingRoute extends PopupRoute<void> with PageAreasWake<void> {
  new({
    required this.label,
    required this.showLabel,
    required this.inverse,
    required this.carry,
    required this.host,
    required this.reverseTransitionDuration,
  });

  final String label;
  final bool showLabel;
  final bool inverse;
  final Widget Function(Widget) carry;

  /// The navigator this route is pushed on, kept since [navigator] is null
  /// once the route is disposed.
  final NavigatorState host;

  @override
  final Duration reverseTransitionDuration;

  /// The open routes of every call, the newest last.
  static final List<_FullLoadingRoute> _open = [];

  final ValueNotifier<bool> _draws = ValueNotifier(false);

  /// Completes once the layer has been on screen long enough, or is gone.
  final Completer<void> _held = Completer();

  Timer? _delay;
  Timer? _minimum;
  Timer? _removal;
  bool _isDue = false;

  /// Whether the call's task has ended, so the route only waits to leave.
  bool _isOver = false;

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  RoutePopDisposition get popDisposition => RoutePopDisposition.doNotPop;

  /// The open routes on the same navigator as this one, the newest last.
  Iterable<_FullLoadingRoute> get _siblings =>
      _open.where((route) => route.host == host);

  /// Ends the call once the layer's minimum time from its first draw is over,
  /// then lets the route leave.
  Future<void> close() async {
    _delay?.cancel();
    if (_minimum != null) await _held.future;
    _isOver = true;
    _leave();
  }

  /// Removes this route and no other; a route no longer open does nothing.
  /// The drawn layer stays while a newer call still waits to be due, and
  /// leaves once that call draws or ends.
  void _leave() {
    if (!_open.contains(this)) return;
    if (_draws.value && _siblings.last != this) return;
    if (isCurrent && _draws.value) return navigator!.pop();
    if (isCurrent || !_siblings.any((route) => route._draws.value)) {
      return _remove();
    }
    // Something covers this route: stay until it has faded out.
    _open.remove(this);
    _draws.value = false;
    _refresh();
    _removal = Timer(reverseTransitionDuration, _remove);
  }

  @override
  TickerFuture didPush() {
    // Until the layer draws, this route covers nothing a notice must avoid.
    pageAreas?.keepStage();
    _open.add(this);
    _delay = Timer(_lookDelay, _comeDue);
    return super.didPush();
  }

  void _comeDue() {
    _delay?.cancel();
    _isDue = true;
    _refresh();
  }

  void _remove() {
    if (isActive) navigator!.removeRoute(this);
  }

  @override
  bool didPop(void result) {
    _draws.value = false;
    return super.didPop(result);
  }

  /// Runs for every way out: a pop, a removal, and the page under it leaving.
  @override
  void didComplete(void result) {
    _stop();
    super.didComplete(result);
  }

  @override
  void dispose() {
    _stop();
    _draws.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => carry(
    FocusScope(
      autofocus: true,
      onKeyEvent: (_, event) => handleKeyWhileLoading(
        context,
        event,
        isLoading: () => _siblings.isNotEmpty,
      ),
      child: ValueListenableBuilder(
        valueListenable: _draws,
        builder: (context, draws, _) => LoadingLayer(
          loading: draws,
          builder: null,
          label: label,
          showLabel: showLabel,
          inverse: inverse,
          spinnerMetrics: null,
          wash: LoadingLayer.washOf(context.theme, inverse: inverse),
          wrap: (layer) =>
              Material(type: MaterialType.transparency, child: layer),
        ),
      ),
    ),
  );

  void _stop() {
    _delay?.cancel();
    _minimum?.cancel();
    _removal?.cancel();
    if (!_held.isCompleted) _held.complete();
    if (!_open.remove(this)) return;
    if (!_open.any((route) => route.pageAreas == pageAreas)) {
      pageAreas?.releaseStage();
    }
    // Later, since this may run while the navigator builds.
    scheduleMicrotask(_refresh);
  }

  /// Draws on each navigator the newest route whose wait is over, and no
  /// other; its minimum time counts from the first draw.
  static void _refresh() {
    for (final route in _open) {
      final draws =
          route == route._siblings.where((other) => other._isDue).lastOrNull;
      route._draws.value = draws;
      if (draws) {
        route.pageAreas?.releaseStage();
        route._minimum ??= Timer(_minimumLook, route._held.complete);
      }
    }
    for (final route in _open.where((route) => route._isOver).toList()) {
      route._leave();
    }
  }
}
