import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';

/// A chart that shows a controller's items.
@internal
abstract interface class ChartControllerHost {
  /// Whether an item can be read here now.
  bool get takesReading;

  /// Whether an item can be picked here now.
  bool get takesSelection;

  /// Whether the chart's data, the last one while it loads, has the item or the
  /// whole series at [place].
  bool holds(StratumChartPlace place);

  /// Reads the item at [place] for a legend entry; null clears what an entry
  /// reads here, and leaves an item that anything else read.
  void readPlace(StratumChartPlace? place);

  /// Picks the item at [place], or clears it when it is the picked one.
  void pickPlace(StratumChartPlace place);
}

/// Holds which item of a chart is read and which one is selected, for the
/// charts and the legend entries that share it.
///
/// The app that makes one disposes of it. A change of either tells the
/// listeners; an equal place changes nothing.
class StratumChartController extends ChangeNotifier {
  new({this._selected});

  StratumChartPlace? _highlighted;
  StratumChartPlace? _selected;
  bool _isReadByChart = false;
  bool _isReadByPointer = false;
  bool _isDisposed = false;
  VoidCallback? _onReadingEnded;
  VoidCallback? _onPickCleared;

  /// The charts on this controller, the one attached first first.
  final List<ChartControllerHost> _hosts = [];

  /// The places the legend entries on this controller stand for.
  final List<StratumChartPlace> _entryPlaces = [];
  final _TieChanges _tieChanges = _TieChanges();

  /// Whether the app disposed of this controller, so nothing may change it.
  @internal
  bool get isDisposed => _isDisposed;

  /// The item that is read, or null for none.
  StratumChartPlace? get highlighted => _highlighted;

  set highlighted(StratumChartPlace? place) {
    if (place == _highlighted) return;
    _highlighted = place;
    _isReadByChart = false;
    _isReadByPointer = false;
    notifyListeners();
  }

  /// Whether a mouse or a finger on some chart reads [highlighted], which no
  /// screen reader is told.
  @internal
  bool get isReadByPointer => _isReadByPointer;

  /// Whether a chart's own input set [highlighted], not the app.
  @internal
  bool get isReadByChart => _isReadByChart;

  /// Sets [highlighted] for one chart's own input.
  @internal
  void read(StratumChartPlace place, {required bool isByPointer}) {
    _isReadByChart = true;
    if (place == _highlighted && isByPointer == _isReadByPointer) return;
    _highlighted = place;
    _isReadByPointer = isByPointer;
    notifyListeners();
  }

  /// The item that is selected, or null for none.
  StratumChartPlace? get selected => _selected;

  set selected(StratumChartPlace? place) {
    if (place == _selected) return;
    _selected = place;
    _onPickCleared = null;
    notifyListeners();
  }

  /// Sets [selected] for one chart's own input. [onCleared] is called when any
  /// chart clears the pick.
  @internal
  void pick(StratumChartPlace place, VoidCallback onCleared) {
    _selected = place;
    _onPickCleared = onCleared;
    notifyListeners();
  }

  /// Clears [selected], and tells the chart that picked it, or [orElse] when
  /// none did or it has left.
  @internal
  void clearPick({required VoidCallback orElse}) {
    final onCleared = _onPickCleared ?? orElse;
    selected = null;
    onCleared();
  }

  /// Makes one chart's own input the reader of [highlighted]. [onReadingEnded]
  /// is called when another chart takes over, or ends the reading.
  @internal
  void takeOver(VoidCallback onReadingEnded) {
    final before = _onReadingEnded;
    if (before == onReadingEnded) return;
    _onReadingEnded = onReadingEnded;
    before?.call();
  }

  /// Clears [highlighted], and tells the chart that read it.
  @internal
  void endReading() {
    highlighted = null;
    _onReadingEnded?.call();
  }

  /// Forgets the chart that gave [onReadingEnded] and [onPickCleared], when it
  /// leaves.
  @internal
  void leave(VoidCallback onReadingEnded, VoidCallback onPickCleared) {
    if (_onReadingEnded == onReadingEnded) _onReadingEnded = null;
    if (_onPickCleared == onPickCleared) _onPickCleared = null;
  }

  /// Tells when the charts or the legend entries on this controller change, or
  /// what one of the charts holds or takes; after the frame, once.
  @internal
  Listenable get tieChanges => _tieChanges;

  @internal
  void attachHost(ChartControllerHost host) {
    _hosts.add(host);
    tellTieChange();
  }

  @internal
  void detachHost(ChartControllerHost host) {
    _hosts.remove(host);
    tellTieChange();
  }

  @internal
  void attachEntry(StratumChartPlace place) {
    _entryPlaces.add(place);
    tellTieChange();
  }

  @internal
  void detachEntry(StratumChartPlace place) {
    _entryPlaces.remove(place);
    tellTieChange();
  }

  @internal
  void tellTieChange() => _tieChanges.tellAfterFrame();

  /// The chart a pick on the entry of [place] is made on: of those that hold it
  /// and take a selection, the one attached first.
  @internal
  ChartControllerHost? hostFor(StratumChartPlace place) => _hosts
      .where((host) => host.takesSelection && host.holds(place))
      .firstOrNull;

  /// The chart the entry of [place] reads through, chosen as [hostFor] does.
  @internal
  ChartControllerHost? readerFor(StratumChartPlace place) => _hosts
      .where((host) => host.takesReading && host.holds(place))
      .firstOrNull;

  /// Whether a chart on this controller has the item at [place].
  @internal
  bool isHeld(StratumChartPlace place) =>
      _hosts.any((host) => host.holds(place));

  /// Whether the item read or the one selected has a legend entry of its own,
  /// so that the other entries fade.
  @internal
  bool get lightsEntry =>
      _hasEntry(_highlighted) ||
      _hasEntry(_selected) ||
      _entryPlaces.any(isPartLit);

  /// Whether a part of the category at [place] is read or selected, on any
  /// level below it.
  @internal
  bool isPartLit(StratumChartPlace place) =>
      _isPartOf(place, _highlighted) || _isPartOf(place, _selected);

  bool _isPartOf(StratumChartPlace category, StratumChartPlace? place) =>
      category is StratumChartSlicePlace &&
      place is StratumChartSlicePlace &&
      category.part == null &&
      place.part != null &&
      place.index == category.index &&
      isHeld(place);

  bool _hasEntry(StratumChartPlace? place) =>
      place != null && _entryPlaces.contains(place) && isHeld(place);

  @override
  void dispose() {
    _isDisposed = true;
    _tieChanges.dispose();
    super.dispose();
  }
}

/// Tells its listeners after the frame, once for all changes of that frame.
class _TieChanges extends ChangeNotifier {
  bool _isWaiting = false;

  void tellAfterFrame() {
    if (_isWaiting || !hasListeners) return;
    _isWaiting = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isWaiting = false;
      if (hasListeners) notifyListeners();
    });
  }
}
