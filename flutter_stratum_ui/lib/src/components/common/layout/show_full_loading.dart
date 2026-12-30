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
/// and its page draws the layer while this is the newest route still open.
class _FullLoadingRoute extends PopupRoute<void> with PageAreasWake<void> {
  new({
    required this.label,
    required this.showLabel,
    required this.inverse,
    required this.carry,
    required this.reverseTransitionDuration,
  });

  final String label;
  final bool showLabel;
  final bool inverse;
  final Widget Function(Widget) carry;

  @override
  final Duration reverseTransitionDuration;

  /// The open routes of every call, the newest last.
  static final List<_FullLoadingRoute> _open = [];

  final ValueNotifier<bool> _draws = ValueNotifier(false);

  /// Completes once the layer has been on screen long enough, or is gone.
  final Completer<void> _held = Completer();

  Timer? _delay;
  Timer? _minimum;
  bool _isDue = false;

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

  /// Hides the layer, after its minimum time when it is drawn, and removes
  /// this route and no other.
  Future<void> close() async {
    _delay?.cancel();
    if (_draws.value) await _held.future;
    if (!isActive) return;
    if (isCurrent && _draws.value) {
      navigator!.pop();
    } else {
      navigator!.removeRoute(this);
    }
  }

  @override
  TickerFuture didPush() {
    _open.add(this);
    _delay = Timer(_lookDelay, () {
      _isDue = true;
      _refresh();
    });
    // Later, since a route under this one may not rebuild during this call.
    scheduleMicrotask(_refresh);
    return super.didPush();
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
      onKeyEvent: (_, event) => handleKeyWhileLoading(event),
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
    if (!_held.isCompleted) _held.complete();
    // Later, since this may run while the navigator builds.
    if (_open.remove(this)) scheduleMicrotask(_refresh);
  }

  /// Draws the newest open route once its wait is over, and no other; its
  /// minimum time counts from the first draw.
  static void _refresh() {
    for (final route in _open) {
      final draws = route._isDue && route == _open.last;
      route._draws.value = draws;
      if (draws) {
        route._minimum ??= Timer(_minimumLook, route._held.complete);
      }
    }
  }
}
