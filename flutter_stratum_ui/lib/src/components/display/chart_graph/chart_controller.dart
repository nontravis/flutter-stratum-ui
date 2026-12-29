import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';

/// Holds which item of a chart is read and which one is selected.
///
/// The app that makes one disposes of it. A change of either tells the
/// listeners; an equal place changes nothing.
class StratumChartController extends ChangeNotifier {
  new({this._selected});

  StratumChartPlace? _highlighted;
  StratumChartPlace? _selected;
  bool _isReadByPointer = false;
  bool _isDisposed = false;
  VoidCallback? _onReadingEnded;
  VoidCallback? _onPickCleared;

  /// Whether the app disposed of this controller, so nothing may change it.
  @internal
  bool get isDisposed => _isDisposed;

  /// The item that is read, or null for none.
  StratumChartPlace? get highlighted => _highlighted;

  set highlighted(StratumChartPlace? place) {
    if (place == _highlighted) return;
    _highlighted = place;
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

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
