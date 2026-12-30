/// How a line chart joins the points of its lines.
enum StratumLineCurve {
  /// A straight line from each point to the next.
  linear,

  /// Each value held level until the next point, then a jump to that one.
  step,
}
