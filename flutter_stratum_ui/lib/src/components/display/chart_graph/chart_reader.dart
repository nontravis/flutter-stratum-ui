import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart' show FocusNode;
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reading_entry.dart';

/// What made a chart show the item it reads.
@internal
enum ChartReadSource {
  mouse,
  touch,
  key,
  screenReader,
  legend,
  app;

  /// A legend entry is read by a mouse that rests on it.
  bool get isPointer => this == mouse || this == touch || this == legend;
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

  /// This view without its items, so two that light the same series are equal.
  ChartReadView get ofSeries =>
      ChartReadView(readSeries: readSeries, selectedSeries: selectedSeries);

  /// Whether the series at [index] fades, as only others are lit.
  bool fadesSeries(int index) =>
      (readSeries != null || selectedSeries != null) &&
      index != readSeries &&
      index != selectedSeries;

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
    implements ValueListenable<ChartReadView>, ChartControllerHost {
  new() {
    _controller
      ..addListener(_handleController)
      ..attachHost(this);
  }

  /// The chart's one focus stop, for keys and for a screen reader.
  final FocusNode focusNode = FocusNode(debugLabel: 'Chart');

  /// Whether [focusNode] has the focus. The node itself also tells when the
  /// chart becomes a stop or ceases to be one.
  final ValueNotifier<bool> hasFocus = ValueNotifier(false);

  /// Stands for the item this chart's own input reads among the app's open
  /// tooltips, while the chart names it in a card or in a pie's center.
  late final ChartReadingEntry entry = ChartReadingEntry(
    () => read(null, value.source),
  );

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

  @override
  bool get takesReading => canRead;

  /// Whether a pointer or a key finds an item to read.
  bool get canRead => _isReadable && _hasItems;

  /// Whether the reader picks items here: the app asked to hear it, and there
  /// is one to pick.
  @override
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
  /// An item the last data held and [map] lacks clears, read or selected, once
  /// no other chart on the controller holds it. One this chart's own input
  /// reads clears when the chart can read no more. A pick made here ends with a
  /// new [controller] that does not hold it. The app hears null once.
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
    final leftPick =
        !identical(next, before) && before.isPickOf(_handlePickCleared)
        ? before.selected
        : null;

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
    if (place != null && isEnded) {
      _afterFrame(() => _clear(before, place, isTold: wasReadable));
    } else if (place != null && isGone) {
      _afterFrame(() {
        if (before.highlighted != place) return;
        before.loseReading(this, () => _endReading(before));
      });
    }
    if (!identical(next, before) && _hasToldItem) _afterFrame(_endToldItem);
    if (leftPick != null) _endLeftPick(leftPick, next);
    if (selected != null && isSelectedGone) {
      _afterFrame(() {
        if (next.selected != selected) return;
        next.losePick(this, () => _clearSelected(next, selected));
      });
    }
    _refresh();
    next.tellTieChange();
  }

  @override
  bool holds(StratumChartPlace place) => _holds(_map, place);

  @override
  bool isSameItem(StratumChartPlace a, StratumChartPlace b) {
    final map = _map;
    return map != null && _holds(map, b) && _isSame(map, a, b);
  }

  @override
  void readPlace(StratumChartPlace? place) {
    if (place == null) return _endLegendReading();
    runOutsideBuild(() {
      if (!_isDisposed) _readPlace(place, ChartReadSource.legend);
    });
  }

  /// Clears what a legend entry reads now, and nothing one has begun to read by
  /// the end of the frame, as when the app swaps the controller.
  void _endLegendReading() {
    final controller = _controller;
    final shown = controller.highlighted;
    if (shown == null || !isOwnReading || _source != ChartReadSource.legend) {
      return;
    }
    runOutsideBuild(() {
      if (!_isDisposed) _clear(controller, shown, isTold: true);
    });
  }

  @override
  void pickPlace(StratumChartPlace place) {
    final map = _map;
    if (map == null || !takesSelection) return;
    final hit = _hitOf(map, place);
    if (hit == null) return;
    if (_isSame(map, _controller.selected, place)) {
      return _controller.clearPick(orElse: _handlePickCleared);
    }
    _controller.pick(place, _handlePickCleared);
    _onSelectionChanged?.call(hit);
  }

  /// Reads the item at [index] for [source]; null clears what [source] reads,
  /// and leaves an item that anything else set.
  ///
  /// The app hears an item once, one it set itself too when [source] takes it
  /// over.
  void read(int? index, ChartReadSource source) =>
      runOutsideBuild(() => _read(index, source));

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
    if (_placeAt(index) case final place?) pickPlace(place);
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
      _endReading(_controller);
      return true;
    }
    if (selected != null && _shows(selected)) {
      _clearSelected(_controller, selected);
      return true;
    }
    return false;
  }

  bool _shows(StratumChartPlace place) => !_isLoading && _holds(_map, place);

  StratumChartPlace? _placeAt(int index) => switch (_map) {
    final map? when index < map.count => map.placeAt(index),
    _ => null,
  };

  void _read(int? index, ChartReadSource source) {
    final place = index == null ? null : _placeAt(index);
    if (index == null || place != null) _readPlace(place, source);
  }

  void _readPlace(StratumChartPlace? place, ChartReadSource source) {
    final map = _map;
    final shown = _controller.highlighted;
    if (place == null) {
      if (shown != null && isOwnReading && _source == source) {
        _clear(_controller, shown, isTold: true);
      }
      return;
    }
    if (map == null || !canRead || !_holds(map, place)) return;
    final isShown = _isSame(map, shown, place);
    final isTold = isShown && isOwnReading;
    final read = isShown ? shown! : place;
    _controller.takeOver(_handleReadingEnded);
    _ownPlace = read;
    _source = source;
    _controller.read(read, isByPointer: source.isPointer);
    // The controller tells nothing when only the source is new.
    _refresh();
    if (isTold) return;
    _hasToldItem = true;
    _onHighlightChanged?.call(_hitOf(map, place));
  }

  /// Clears the item read from [controller], whatever set it.
  ///
  /// The app that heard of it hears null; this chart's own for an item no chart
  /// read.
  void _endReading(StratumChartController controller) {
    final hadToldItem = _hasToldItem;
    controller.endReading(
      orElse: () {
        if (!hadToldItem) _tellNull();
      },
    );
  }

  /// Ends the item the app heard under a controller this chart has left, as
  /// that one tells this chart no more.
  void _endToldItem() {
    if (_hasToldItem && !isOwnReading) _tellNull();
  }

  /// Clears [place], which this chart read, from [controller], unless something
  /// else took it over.
  ///
  /// The app hears null only while this chart reads nothing: a legend entry may
  /// have begun to read through it on the controller it went over to.
  void _clear(
    StratumChartController controller,
    StratumChartPlace place, {
    required bool isTold,
  }) {
    if (controller.highlighted != place) return;
    if (controller.isDisposed || controller.isTakenFrom(_handleReadingEnded)) {
      if (!_hasToldItem) return;
    } else {
      controller.highlighted = null;
    }
    if (isTold && !isOwnReading) _tellNull();
  }

  /// Clears [place] from [controller], unless another one is selected by now.
  void _clearSelected(
    StratumChartController controller,
    StratumChartPlace place,
  ) {
    if (controller.isDisposed || controller.selected != place) return;
    controller.clearPick(orElse: _handlePickCleared);
  }

  /// Ends [pick], made on this chart, for its app when the chart went over to
  /// [next], unless that one holds the same item.
  void _endLeftPick(StratumChartPlace pick, StratumChartController next) {
    final map = _map;
    if (map != null && _isSame(map, next.selected, pick)) {
      return next.adoptPick(_handlePickCleared);
    }
    _afterFrame(_handlePickCleared);
  }

  void _tellNull() {
    _hasToldItem = false;
    _onHighlightChanged?.call(null);
  }

  void _attach(StratumChartController next) {
    if (identical(next, _controller)) return;
    _controller
      ..removeListener(_handleController)
      ..leave(_handleReadingEnded, _handlePickCleared)
      ..detachHost(this);
    // Only this chart holds it, and it may come back to it.
    _ownController.selected = null;
    _controller = next
      ..addListener(_handleController)
      ..attachHost(this);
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

  /// Tells the app that its pick is gone, whichever chart cleared or replaced
  /// it.
  void _handlePickCleared() => _onSelectionChanged?.call(null);

  void _refresh() {
    final view = _currentView();
    if (view == _view) return;
    _view = view;
    runOutsideBuild(() {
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

  static StratumChartHit? _hitOf(ChartReadMap map, StratumChartPlace place) =>
      switch (place) {
        StratumChartSeriesPlace(:final index) => map.hitOfSeries(index),
        _ => switch (map.indexOf(place)) {
          final index? => map.hitOf(index),
          null => null,
        },
      };

  /// Whether [a] and [b], one that [map] holds, mean one item of it.
  static bool _isSame(
    ChartReadMap map,
    StratumChartPlace? a,
    StratumChartPlace b,
  ) => switch (map.indexOf(b)) {
    final index? => map.indexOf(a) == index,
    null => a == b,
  };

  @override
  void dispose() {
    final controller = _controller
      ..removeListener(_handleController)
      ..leave(_handleReadingEnded, _handlePickCleared)
      ..detachHost(this);
    // A chart that leaves the page takes its mark off the charts that share
    // its controller.
    if (_ownPlace case final place? when isOwnReading) {
      _afterFrame(() => _clear(controller, place, isTold: false));
    }
    _isDisposed = true;
    _onHighlightChanged = null;
    _onSelectionChanged = null;
    entry.dispose();
    _ownController.dispose();
    hasFocus.dispose();
    focusNode.dispose();
    super.dispose();
  }
}

/// Runs [action] now, or after the frame while widgets build, as a listener it
/// tells may rebuild.
@internal
void runOutsideBuild(VoidCallback action) {
  final phase = SchedulerBinding.instance.schedulerPhase;
  if (phase == SchedulerPhase.persistentCallbacks) {
    _afterFrame(action);
  } else {
    action();
  }
}

void _afterFrame(VoidCallback action) =>
    SchedulerBinding.instance.addPostFrameCallback((_) => action());
