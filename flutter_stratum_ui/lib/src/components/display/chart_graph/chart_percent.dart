/// [percent] rounded to the two decimals a chart change shows, or 0 when it
/// is not a finite number.
///
/// A value that rounds to 0 is the no-change case, so a caller never draws a
/// signed "0.00%"; a NaN or infinite value reads as no change rather than
/// throwing in a release build, where the constructor's assert is off.
///
/// Internal: no barrel exports this file.
double roundedChartPercent(double percent) {
  if (!percent.isFinite) return 0;
  return (percent.abs() * 100).round() / 100;
}
