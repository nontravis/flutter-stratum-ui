import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart'
    show PageAreasController;

/// Tells the page-areas registry when its route is pushed, popped, and
/// disposed, so a notice recomputes its margin against the screen while
/// this route covers a page whose own route stays current.
mixin PageAreasWake<T> on ModalRoute<T> {
  /// The registry above the opener; null with none.
  PageAreasController? pageAreas;

  @override
  TickerFuture didPush() {
    pageAreas?.modalOpened(this);
    return super.didPush();
  }

  /// Forgets this route only once it pops, since a back that removes a
  /// local history entry inside it leaves it open.
  @override
  bool didPop(T? result) {
    final popped = super.didPop(result);
    if (popped) pageAreas?.modalClosed(this);
    return popped;
  }

  @override
  void dispose() {
    pageAreas?.modalClosed(this);
    super.dispose();
  }
}
