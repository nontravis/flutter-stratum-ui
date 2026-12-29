import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart' show FocusNode;
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';

/// What made a chart show the item it reads.
@internal
enum ChartReadSource {
  mouse,
  touch,
  key,
  screenReader,
  legend,
  app;

  bool get isPointer => this == mouse || this == touch;
}

/// What a chart shows now, as indexes into its map; a series, which is no item
/// of the map, stands apart by its own index.
@internal
@immutable
class ChartReadView {
  const new({
    this.read,
    this.cursor,
    this.selected,
    this.readSeries,
    this.selectedSeries,
    this.source = ChartReadSource.app,
    this.isReadByPointer = false,
  });

  final int? read;

  /// What the keys or a screen reader stand on while the chart reads nothing.
  final int? cursor;
  final int? selected;
  final int? readSeries;
  final int? selectedSeries;

  /// [ChartReadSource.app] for all this chart's own input did not set.
  final ChartReadSource source;

  /// Whether a mouse or a finger reads [read], on this chart or on another one
  /// that shares its controller.
  final bool isReadByPointer;

  @override
  bool operator ==(Object other) =>
      other is ChartReadView &&
      other.read == read &&
      other.cursor == cursor &&
      other.selected == selected &&
      other.readSeries == readSeries &&
      other.selectedSeries == selectedSeries &&
      other.source == source &&
      other.isReadByPointer == isReadByPointer;

  @override
  int get hashCode => Object.hash(
    read,
    cursor,
    selected,
    readSeries,
    selectedSeries,
    source,
    isReadByPointer,
  );
}

/// Joins one chart's map to its controller, its own when the app gives none.
///
/// The controller is the one store of what is read. A change that comes while
/// widgets build is told after the frame, as a listener may rebuild.
@internal
class ChartReader extends ChangeNotifier
    implements ValueListenable<ChartReadView> {
  new() {
    _controller.addListener(_handleController);
  }

  /// The chart's one focus stop, for keys and for a screen reader.
  final FocusNode focusNode = FocusNode(debugLabel: 'Chart');

  /// Whether [focusNode] has the focus. The node itself also tells when the
  /// chart becomes a stop or ceases to be one.
  final ValueNotifier<bool> hasFocus = ValueNotifier(false);

  final StratumChartController _ownController = StratumChartController();
  late StratumChartController _controller = _ownController;

  /// The items of the last data, kept while the chart loads, so an item the new
  /// data lost differs from one no data had.
  ChartReadMap? _map;
  bool _isLoading = false;
  bool _isReadable = false;
  ValueChanged<StratumChartHit?>? _onHighlightChanged;
  ValueChanged<StratumChartHit?>? _onSelectionChanged;

  /// Whether the app heard an item last, and so is still to hear null.
  bool _hasToldItem = false;

  /// The place this chart's own input made the controller hold.
  StratumChartPlace? _ownPlace;
  ChartReadSource _source = ChartReadSource.app;

  /// The item the keys or a screen reader stand on while [_isReadable] is off,
  /// which the controller never hears.
  StratumChartPlace? _cursor;
  ChartReadSource _cursorSource = ChartReadSource.key;

  /// The item under a mouse that rests on this chart, read or not.
  StratumChartPlace? _restedPlace;
  ChartReadView _view = const ChartReadView();
  bool _isDisposed = false;

  @override
  ChartReadView get value => _view;

  /// Whether a pointer or a key finds an item to read.
  bool get canRead => _isReadable && _hasItems;

  /// Whether the reader picks items here: the app asked to hear it, and there
  /// is one to pick.
  bool get takesSelection => _onSelectionChanged != null && _hasItems;

  /// Whether the chart is a stop for the keys and for a screen reader.
  bool get isStop => canRead || takesSelection;

  bool get _hasItems => !_isLoading && (_map?.count ?? 0) > 0;

  /// The index of the item the keys or a screen reader stand on while the chart
  /// reads nothing, or null for none. Its mark shows, and the app hears
  /// nothing.
  int? get cursor => _view.cursor;

  /// Whether this chart's own mouse, finger, key, or reader reads the item.
  bool get isOwnReading =>
      _ownPlace != null && _ownPlace == _controller.highlighted;

  /// The index of the item to name: the one read, else the selected one.
  ///
  /// Null for neither, and for an item that is only selected on a chart whose
  /// reading is off.
  int? get shownIndex => _view.read ?? (_isReadable ? _view.selected : null);

  /// The item at [shownIndex] with its values.
  StratumChartHit? get shownHit => switch (shownIndex) {
    final index? => _map?.hitOf(index),
    null => null,
  };

  /// The index of the item a screen reader hears as read, or null for none; an
  /// item under a mouse or a finger is not announced.
  int? get announcedIndex =>
      cursor ?? (_view.isReadByPointer ? null : _view.read);

  /// Whether a screen reader hears the item at [index] as selected; null when
  /// it hears nothing of it, as on a chart that takes no pick.
  bool? selectedStateOf(int? index) {
    final isSelected = index != null && index == _view.selected;
    return takesSelection || isSelected ? isSelected : null;
  }

  /// The item under [local] on a plot of [size], or null when none is there or
  /// the chart takes no pointer.
  int? indexAt(Offset local, Size size) =>
      isStop ? _map?.indexAt(local, size) : null;

  /// Takes the chart's new data and settings, while the chart builds.
  ///
  /// An item the last data held and [map] lacks clears, read or selected, and
  /// so does one this chart's own input reads when the chart can read no more;
  /// the app hears null once.
  void update({
    required ChartReadMap map,
    required bool isLoading,
    required StratumChartController? controller,
    required bool isReadable,
    ValueChanged<StratumChartHit?>? onHighlightChanged,
    ValueChanged<StratumChartHit?>? onSelectionChanged,
  }) {
    final before = _controller;
    final next = controller ?? _ownController;
    final place = before.highlighted;
    final selected = next.selected;
    bool isLost(StratumChartPlace? place) =>
        !isLoading && _holds(_map, place) && !_holds(map, place);
    final isGone = isLost(place);
    final isSelectedGone = isLost(selected);
    final isEnded =
        isOwnReading && (isLoading || !isReadable || !identical(next, before));
    final wasReadable = _isReadable;

    _attach(next);
    if (!isLoading) _map = map;
    _isLoading = isLoading;
    _isReadable = isReadable;
    _onHighlightChanged = onHighlightChanged;
    _onSelectionChanged = onSelectionChanged;
    if (_isReadable || !takesSelection || !_holds(_map, _cursor)) {
      _cursor = null;
    }
    if (!canRead || isGone || isEnded) _restedPlace = null;
    if (place != null && (isGone || isEnded)) {
      _afterFrame(() => _clear(before, place, isTold: wasReadable));
    }
    if (selected != null && isSelectedGone) {
      _afterFrame(() => _clearSelected(next, selected));
    }
    _refresh();
  }

  /// Reads the item at [index] for [source]; null clears what [source] reads,
  /// and leaves an item that anything else set.
  ///
  /// The app hears an item once, one it set itself too when [source] takes it
  /// over.
  void read(int? index, ChartReadSource source) =>
      _outsideBuild(() => _read(index, source));

  /// Reads the item at [index] once a mouse comes to it; null for a mouse on
  /// none.
  ///
  /// A move inside the same item reads nothing, so an item that Escape cleared
  /// stays clear, and one the keys read since stays read.
  void readUnderMouse(int? index) {
    final place = index == null || !canRead ? null : _map?.placeAt(index);
    if (place != null && place == _restedPlace) return;
    _restedPlace = place;
    read(index, ChartReadSource.mouse);
  }

  /// The index of the item [step] leads to from the one marked, itself at an
  /// end; null when this chart has no use for the step.
  int? indexAfter(ChartReadStep step) =>
      isStop ? _map?.step(_markedIndex, step) : null;

  /// The item the keys act on.
  int? get _markedIndex => cursor ?? _view.read;

  /// Reads the item [step] leads to, for a key; false when this chart has no
  /// use for the step. At an end the item stays as it is.
  bool readStep(ChartReadStep step) {
    final index = indexAfter(step);
    if (index == null) return false;
    if (index != _markedIndex) _stepTo(index, ChartReadSource.key);
    return true;
  }

  /// Reads the item [step] leads to, for a screen reader.
  ///
  /// At an end it takes over an item a pointer reads, as the screen reader has
  /// not heard that one.
  void readStepAloud(ChartReadStep step) {
    final index = indexAfter(step);
    if (index == null || index == announcedIndex) return;
    _stepTo(index, ChartReadSource.screenReader);
  }

  /// Reads the item at [index], or on a chart that reads nothing moves the
  /// cursor to it.
  void _stepTo(int index, ChartReadSource source) {
    if (canRead) return read(index, source);
    _cursor = _map?.placeAt(index);
    _cursorSource = source;
    _refresh();
  }

  /// Selects the item at [index] and tells the app, or clears it when it is the
  /// selected one; nothing on a chart that takes no pick.
  void pick(int index) {
    final map = _map;
    if (map == null || !takesSelection || index >= map.count) return;
    if (map.indexOf(_controller.selected) == index) {
      return _controller.clearPick(orElse: _handlePickCleared);
    }
    _controller.pick(map.placeAt(index), _handlePickCleared);
    _onSelectionChanged?.call(map.hitOf(index));
  }

  /// Picks the item that is marked, for a key; false when there is none or the
  /// chart takes no pick.
  bool pickMarked() {
    final index = _markedIndex;
    if (index == null || !takesSelection) return false;
    pick(index);
    return true;
  }

  /// Picks the item a screen reader hears as read, if there is one.
  void pickAnnounced() {
    if (announcedIndex case final index?) pick(index);
  }

  /// Clears what this chart's keys or its screen reader read, once the chart
  /// has lost the focus.
  void endFocusReading() {
    _endReadingOf(ChartReadSource.key);
    endReadingAloud();
  }

  /// Clears what this chart's screen reader read.
  void endReadingAloud() => _endReadingOf(ChartReadSource.screenReader);

  /// Clears what [source] reads; an item this chart's mouse still rests on goes
  /// over to the mouse.
  void _endReadingOf(ChartReadSource source) {
    if (_cursor != null && _cursorSource == source) {
      _cursor = null;
      _refresh();
    }
    if (!isOwnReading || _source != source) return;
    if (_restedPlace == _ownPlace) {
      read(_view.read, ChartReadSource.mouse);
    } else {
      read(null, source);
    }
  }

  /// Clears the item the keys stand on, else the one read, whatever set it,
  /// else the selected one; false when the chart shows none of them.
  bool clearOnEscape() {
    if (cursor != null) {
      _cursor = null;
      _refresh();
      return true;
    }
    final StratumChartController(:highlighted, :selected) = _controller;
    if (highlighted != null && _shows(highlighted)) {
      _controller.endReading();
      return true;
    }
    if (selected != null && _shows(selected)) {
      _clearSelected(_controller, selected);
      return true;
    }
    return false;
  }

  bool _shows(StratumChartPlace place) => !_isLoading && _holds(_map, place);

  void _read(int? index, ChartReadSource source) {
    final map = _map;
    final shown = _controller.highlighted;
    if (index == null) {
      if (shown != null && isOwnReading && _source == source) {
        _clear(_controller, shown, isTold: true);
      }
      return;
    }
    if (map == null || !canRead || index >= map.count) return;
    final isShown = map.indexOf(shown) == index;
    final isTold = isShown && isOwnReading;
    final place = (isShown ? shown : null) ?? map.placeAt(index);
    _controller.takeOver(_handleReadingEnded);
    _ownPlace = place;
    _source = source;
    _controller.read(place, isByPointer: source.isPointer);
    // The controller tells nothing when only the source is new.
    _refresh();
    if (isTold) return;
    _hasToldItem = true;
    _onHighlightChanged?.call(map.hitOf(index));
  }

  /// Clears [place] from [controller], unless something else took it over.
  void _clear(
    StratumChartController controller,
    StratumChartPlace place, {
    required bool isTold,
  }) {
    if (controller.isDisposed || controller.highlighted != place) return;
    controller.highlighted = null;
    if (isTold) _tellNull();
  }

  /// Clears [place] from [controller], unless another one is selected by now.
  void _clearSelected(
    StratumChartController controller,
    StratumChartPlace place,
  ) {
    if (controller.isDisposed || controller.selected != place) return;
    controller.clearPick(orElse: _handlePickCleared);
  }

  void _tellNull() {
    _hasToldItem = false;
    _onHighlightChanged?.call(null);
  }

  void _attach(StratumChartController next) {
    if (identical(next, _controller)) return;
    _controller
      ..removeListener(_handleController)
      ..leave(_handleReadingEnded, _handlePickCleared);
    _controller = next..addListener(_handleController);
    _ownPlace = null;
  }

  void _handleController() {
    if (!isOwnReading) _ownPlace = null;
    _refresh();
  }

  /// Ends this chart's own reading when another chart took it over or cleared
  /// it.
  void _handleReadingEnded() {
    _ownPlace = null;
    _refresh();
    if (_hasToldItem) _tellNull();
  }

  /// Tells the app that its pick is gone, whichever chart cleared it.
  void _handlePickCleared() => _onSelectionChanged?.call(null);

  void _refresh() {
    final view = _currentView();
    if (view == _view) return;
    _view = view;
    _outsideBuild(() {
      if (!_isDisposed) notifyListeners();
    });
  }

  ChartReadView _currentView() {
    final map = _map;
    if (map == null || _isLoading) return const ChartReadView();
    final StratumChartController(:highlighted, :selected) = _controller;
    return ChartReadView(
      read: map.indexOf(highlighted),
      cursor: map.indexOf(_cursor),
      selected: map.indexOf(selected),
      readSeries: _seriesOf(map, highlighted),
      selectedSeries: _seriesOf(map, selected),
      source: isOwnReading ? _source : ChartReadSource.app,
      isReadByPointer: _controller.isReadByPointer,
    );
  }

  static int? _seriesOf(ChartReadMap map, StratumChartPlace? place) =>
      switch (place) {
        StratumChartSeriesPlace(:final index)
            when map.hitOfSeries(index) != null =>
          index,
        _ => null,
      };

  static bool _holds(ChartReadMap? map, StratumChartPlace? place) =>
      map != null &&
      (map.indexOf(place) != null || _seriesOf(map, place) != null);

  static void _outsideBuild(VoidCallback action) {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks) {
      _afterFrame(action);
    } else {
      action();
    }
  }

  static void _afterFrame(VoidCallback action) =>
      SchedulerBinding.instance.addPostFrameCallback((_) => action());

  @override
  void dispose() {
    final controller = _controller
      ..removeListener(_handleController)
      ..leave(_handleReadingEnded, _handlePickCleared);
    // A chart that leaves the page takes its mark off the charts that share
    // its controller.
    if (_ownPlace case final place? when isOwnReading) {
      _afterFrame(() => _clear(controller, place, isTold: false));
    }
    _isDisposed = true;
    _onHighlightChanged = null;
    _onSelectionChanged = null;
    _ownController.dispose();
    hasFocus.dispose();
    focusNode.dispose();
    super.dispose();
  }
}
