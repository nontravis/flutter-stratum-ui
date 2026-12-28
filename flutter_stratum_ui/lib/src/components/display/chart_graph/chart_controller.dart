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
  bool _isDisposed = false;

  /// Whether the app disposed of this controller, so nothing may change it.
  @internal
  bool get isDisposed => _isDisposed;

  /// The item that is read, or null for none.
  StratumChartPlace? get highlighted => _highlighted;

  set highlighted(StratumChartPlace? place) {
    if (place == _highlighted) return;
    _highlighted = place;
    notifyListeners();
  }

  /// The item that is selected, or null for none.
  StratumChartPlace? get selected => _selected;

  set selected(StratumChartPlace? place) {
    if (place == _selected) return;
    _selected = place;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
