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

  /// Whether [a] and [b] name one item here, as two dates of one moment do.
  bool isSameItem(StratumChartPlace a, StratumChartPlace b);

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

  /// Whether a chart's own input set [highlighted], not the app.
  bool _isReadByChart = false;
  bool _isReadByPointer = false;
  bool _isDisposed = false;
  VoidCallback? _onReadingEnded;

  /// The charts whose app heard the pick that stands, the first one first.
  final Set<VoidCallback> _onPickCleared = {};

  /// What a chart's data lost while another chart still had it.
  _LostItem? _lostReading;
  _LostItem? _lostPick;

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
    _lostReading = null;
    _isReadByChart = false;
    _isReadByPointer = false;
    notifyListeners();
  }

  /// Whether a mouse or a finger on some chart reads [highlighted], which no
  /// screen reader is told.
  @internal
  bool get isReadByPointer => _isReadByPointer;

  /// Sets [highlighted] for one chart's own input.
  @internal
  void read(StratumChartPlace place, {required bool isByPointer}) {
    _isReadByChart = true;
    if (place == _highlighted && isByPointer == _isReadByPointer) return;
    if (place != _highlighted) _lostReading = null;
    _highlighted = place;
    _isReadByPointer = isByPointer;
    notifyListeners();
  }

  /// The item that is selected, or null for none.
  StratumChartPlace? get selected => _selected;

  set selected(StratumChartPlace? place) {
    if (place == _selected) return;
    _selected = place;
    _lostPick = null;
    _onPickCleared.clear();
    notifyListeners();
  }

  /// Sets [selected] for one chart's own input, and tells every other chart
  /// whose app heard the pick it replaces. [onCleared] is called when any chart
  /// clears or replaces this one.
  @internal
  void pick(StratumChartPlace place, VoidCallback onCleared) {
    final before = {..._onPickCleared}..remove(onCleared);
    _selected = place;
    _lostPick = null;
    _onPickCleared
      ..clear()
      ..add(onCleared);
    notifyListeners();
    for (final tell in before) {
      tell();
    }
  }

  /// Clears [selected], and tells every chart whose app heard the pick, or
  /// [orElse] when none did or all have left.
  @internal
  void clearPick({required VoidCallback orElse}) {
    final heard = _onPickCleared.isEmpty ? {orElse} : {..._onPickCleared};
    selected = null;
    for (final tell in heard) {
      tell();
    }
  }

  /// Whether the app of the chart that gave [onCleared] heard the pick that
  /// stands.
  @internal
  bool isPickOf(VoidCallback onCleared) => _onPickCleared.contains(onCleared);

  /// Has [onCleared] called too once a chart clears or replaces [selected], for
  /// a chart that comes here with the same pick.
  @internal
  void adoptPick(VoidCallback onCleared) => _onPickCleared.add(onCleared);

  /// Makes one chart's own input the reader of [highlighted]. [onReadingEnded]
  /// is called when another chart takes over, or ends the reading.
  @internal
  void takeOver(VoidCallback onReadingEnded) {
    final before = _onReadingEnded;
    if (before == onReadingEnded) return;
    _onReadingEnded = onReadingEnded;
    before?.call();
  }

  /// Whether another chart than the one of [onReadingEnded] took the reading.
  @internal
  bool isTakenFrom(VoidCallback onReadingEnded) =>
      _onReadingEnded != null && _onReadingEnded != onReadingEnded;

  /// Clears [highlighted], and tells the chart that read it. [orElse] is called
  /// when no chart did, as the app set the item.
  @internal
  void endReading({required VoidCallback orElse}) {
    final wasReadByChart = _isReadByChart;
    highlighted = null;
    _onReadingEnded?.call();
    if (!wasReadByChart) orElse();
  }

  /// Forgets the chart that gave [onReadingEnded] and [onPickCleared], when it
  /// leaves.
  @internal
  void leave(VoidCallback onReadingEnded, VoidCallback onPickCleared) {
    if (_onReadingEnded == onReadingEnded) _onReadingEnded = null;
    _onPickCleared.remove(onPickCleared);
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
    if (_lostReading == null && _lostPick == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      // A chart that left has no app to tell any more.
      if (!_hosts.contains(_lostReading?.host)) _lostReading = null;
      if (!_hosts.contains(_lostPick?.host)) _lostPick = null;
      _clearLost();
    });
  }

  /// Calls [clear] for [highlighted], which the data of [host] lost, once no
  /// chart has it: now, or when the last one that has it leaves, but never once
  /// [host] has left too.
  @internal
  void loseReading(ChartControllerHost host, VoidCallback clear) {
    _lostReading = _LostItem(host, clear);
    _clearLost();
  }

  /// Does for [selected] what [loseReading] does for [highlighted].
  @internal
  void losePick(ChartControllerHost host, VoidCallback clear) {
    _lostPick = _LostItem(host, clear);
    _clearLost();
  }

  void _clearLost() {
    if (_isDisposed) return;
    final read = _highlighted;
    if (read != null && !isHeld(read)) {
      final lost = _lostReading;
      _lostReading = null;
      lost?.clearUnlessBack(read);
    }
    final picked = _selected;
    if (picked != null && !isHeld(picked)) {
      final lost = _lostPick;
      _lostPick = null;
      lost?.clearUnlessBack(picked);
    }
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
  ChartControllerHost? readerFor(StratumChartPlace place) =>
      _hosts.where((host) => _reads(host, place)).firstOrNull;

  /// Whether [host] is still on this controller and can read the item at
  /// [place].
  @internal
  bool canReadThrough(ChartControllerHost host, StratumChartPlace place) =>
      _hosts.contains(host) && _reads(host, place);

  bool _reads(ChartControllerHost host, StratumChartPlace place) =>
      host.takesReading && host.holds(place);

  /// Whether a chart on this controller has the item at [place].
  @internal
  bool isHeld(StratumChartPlace place) =>
      _hosts.any((host) => host.holds(place));

  /// Whether [a] and [b] name one item, by what the charts here hold.
  @internal
  bool isSameItem(StratumChartPlace? a, StratumChartPlace b) =>
      a == b || a != null && _hosts.any((host) => host.isSameItem(a, b));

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
      place != null &&
      _entryPlaces.any((entry) => isSameItem(place, entry)) &&
      isHeld(place);

  @override
  void dispose() {
    _isDisposed = true;
    _tieChanges.dispose();
    super.dispose();
  }
}

/// The item read or selected that the data of [host] lost, and how to [clear]
/// it.
class _LostItem {
  const new(this.host, this.clear);

  final ChartControllerHost host;
  final VoidCallback clear;

  /// Newer data may have given [host] the item at [place] back.
  void clearUnlessBack(StratumChartPlace place) {
    if (!host.holds(place)) clear();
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
