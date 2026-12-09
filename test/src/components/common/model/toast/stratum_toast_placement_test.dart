import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StratumToastPlacement.float has value equality and '
      'copyWith', () {
    // Built at run time from a parameter, so no const canonicalization
    // makes them one instance and the check reads `==`, not identity.
    StratumToastPlacement make(StratumToastCorner corner) =>
        StratumToastPlacement.float(corner);
    final a = make(StratumToastCorner.bottomStart);
    final b = make(StratumToastCorner.bottomStart);
    expect(identical(a, b), isFalse);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    final c = (a as StratumToastFloat).copyWith(
      corner: StratumToastCorner.topEnd,
    );
    expect(c.corner, StratumToastCorner.topEnd);
  });

  test('StratumToastPlacement.solid has value equality and '
      'copyWith', () {
    // Built at run time from a parameter, so no const canonicalization
    // makes them one instance and the check reads `==`, not identity.
    StratumToastPlacement make(StratumToastEdge edge) =>
        StratumToastPlacement.solid(edge);
    final a = make(StratumToastEdge.bottom);
    final b = make(StratumToastEdge.bottom);
    expect(identical(a, b), isFalse);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    final c = (a as StratumToastSolid).copyWith(edge: StratumToastEdge.top);
    expect(c.edge, StratumToastEdge.top);
  });
}
