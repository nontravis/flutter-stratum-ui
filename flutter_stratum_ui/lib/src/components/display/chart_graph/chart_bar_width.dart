import 'dart:math' as math;

import 'package:meta/meta.dart';

/// The least width a bar keeps while its place allows it.
@internal
const double minChartBarWidth = 12;

/// The widest a bar draws unless the app asks for another cap.
@internal
const double maxChartBarWidth = 40;

const double _barShare = 0.7;
const double _minGap = 2;

/// The width of a bar in a place [slot] px wide.
@internal
double chartBarWidth(double slot, {double maxWidth = maxChartBarWidth}) {
  final share = slot * _barShare;
  return math.min(_uncapped(slot, share), maxWidth);
}

/// The ranges from the widest place down; they meet without a jump.
double _uncapped(double slot, double share) {
  final withMinGap = slot - _minGap;
  if (share >= minChartBarWidth) return share;
  if (withMinGap >= minChartBarWidth) return minChartBarWidth;
  if (withMinGap >= share) return withMinGap;
  return share;
}
