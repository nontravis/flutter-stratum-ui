/// The 11 aspect ratios of the Figma Image and Video frames.
///
/// Each value names the landscape width to height; `portrait` swaps them.
enum StratumMediaRatio {
  /// 1 : 1.
  square(1, 1),

  /// 1.618 : 1.
  golden(1.618, 1),

  /// 297 : 210.
  a4(297, 210),

  /// 11 : 8.5.
  letter(11, 8.5),

  /// 21 : 9.
  r21x9(21, 9),

  /// 2 : 1.
  r2x1(2, 1),

  /// 16 : 9.
  r16x9(16, 9),

  /// 16 : 10.
  r16x10(16, 10),

  /// 3 : 2.
  r3x2(3, 2),

  /// 4 : 3.
  r4x3(4, 3),

  /// 5 : 4.
  r5x4(5, 4);

  new(this._width, this._height);

  final double _width;
  final double _height;

  /// The width divided by the height of a box of this ratio.
  ///
  /// [portrait] swaps the two sides; `square` stays square.
  double aspectOf({required bool portrait}) =>
      portrait ? _height / _width : _width / _height;
}
