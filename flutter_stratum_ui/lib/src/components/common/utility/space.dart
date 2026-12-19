import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

class Space {
  new _();

  static Widget get empty => const SizedBox(); //
  static Widget get shrink => const SizedBox.shrink(); //
  static Widget get expand => const SizedBox.expand(); //

  static Widget box(double gap) => SizedBox(width: gap, height: gap);

  static Widget get boxZero => const SizedBox.shrink(); //
  static Widget get box2 => const SizedBox(width: 2.0, height: 2.0); //
  static Widget get box4 => const SizedBox(width: 4.0, height: 4.0); //
  static Widget get box6 => const SizedBox(width: 6.0, height: 6.0); //
  static Widget get box8 => const SizedBox(width: 8.0, height: 8.0); //
  static Widget get box10 => const SizedBox(width: 10.0, height: 10.0); //
  static Widget get box12 => const SizedBox(width: 12.0, height: 12.0); //
  static Widget get box16 => const SizedBox(width: 16.0, height: 16.0); //
  static Widget get box20 => const SizedBox(width: 20.0, height: 20.0); //
  static Widget get box24 => const SizedBox(width: 24.0, height: 24.0); //
  static Widget get box28 => const SizedBox(width: 28.0, height: 28.0); //
  static Widget get box32 => const SizedBox(width: 32.0, height: 32.0); //
  static Widget get box40 => const SizedBox(width: 40.0, height: 40.0); //
  static Widget get box48 => const SizedBox(width: 48.0, height: 48.0); //
  static Widget get box56 => const SizedBox(width: 56.0, height: 56.0); //
  static Widget get box64 => const SizedBox(width: 64.0, height: 64.0); //
  static Widget get box80 => const SizedBox(width: 80.0, height: 80.0); //
  static Widget get box96 => const SizedBox(width: 96.0, height: 96.0); //
  static Widget get box128 => const SizedBox(width: 128.0, height: 128.0); //
  static Widget get box160 => const SizedBox(width: 160.0, height: 160.0); //
  static Widget get box192 => const SizedBox(width: 192.0, height: 192.0); //
  static Widget get box224 => const SizedBox(width: 224.0, height: 224.0); //
  static Widget get box256 => const SizedBox(width: 256.0, height: 256.0); //

  static Widget gap(double gap) => Gap(gap); //
  static Widget get gapZero => const Gap(0.0); //
  static Widget get gap2 => const Gap(2.0); //
  static Widget get gap4 => const Gap(4.0); //
  static Widget get gap6 => const Gap(6.0); //
  static Widget get gap8 => const Gap(8.0); //
  static Widget get gap10 => const Gap(10.0); //
  static Widget get gap12 => const Gap(12.0); //
  static Widget get gap16 => const Gap(16.0); //
  static Widget get gap20 => const Gap(20.0); //
  static Widget get gap24 => const Gap(24.0); //
  static Widget get gap28 => const Gap(28.0); //
  static Widget get gap32 => const Gap(32.0); //
  static Widget get gap40 => const Gap(40.0); //
  static Widget get gap48 => const Gap(48.0); //
  static Widget get gap56 => const Gap(56.0); //
  static Widget get gap64 => const Gap(64.0); //
  static Widget get gap80 => const Gap(80.0); //
  static Widget get gap96 => const Gap(96.0); //
  static Widget get gap128 => const Gap(128.0); //
  static Widget get gap160 => const Gap(160.0); //
  static Widget get gap192 => const Gap(192.0); //
  static Widget get gap224 => const Gap(224.0); //
  static Widget get gap256 => const Gap(256.0); //

  ///==============///

  static EdgeInsets insetAll(double value) => EdgeInsets.all(value);

  static EdgeInsets insetOnly({
    double left = 0.0,
    double top = 0.0,
    double right = 0.0,
    double bottom = 0.0,
  }) => EdgeInsets.only(left: left, top: top, right: right, bottom: bottom);

  static EdgeInsets insetSymmetric({
    double horizontal = 0.0,
    double vertical = 0.0,
  }) => EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);

  static EdgeInsets get insetZero => EdgeInsets.zero; //
  static EdgeInsets get insetAll2 => const EdgeInsets.all(2.0); //
  static EdgeInsets get insetAll4 => const EdgeInsets.all(4.0); //
  static EdgeInsets get insetAll6 => const EdgeInsets.all(6.0); //
  static EdgeInsets get insetAll8 => const EdgeInsets.all(8.0); //
  static EdgeInsets get insetAll10 => const EdgeInsets.all(10.0); //
  static EdgeInsets get insetAll12 => const EdgeInsets.all(12.0); //
  static EdgeInsets get insetAll16 => const EdgeInsets.all(16.0); //
  static EdgeInsets get insetAll20 => const EdgeInsets.all(20.0); //
  static EdgeInsets get insetAll24 => const EdgeInsets.all(24.0); //
  static EdgeInsets get insetAll28 => const EdgeInsets.all(28.0); //
  static EdgeInsets get insetAll32 => const EdgeInsets.all(32.0); //
  static EdgeInsets get insetAll40 => const EdgeInsets.all(40.0); //
  static EdgeInsets get insetAll48 => const EdgeInsets.all(48.0); //
  static EdgeInsets get insetAll56 => const EdgeInsets.all(56.0); //
  static EdgeInsets get insetAll64 => const EdgeInsets.all(64.0); //
  static EdgeInsets get insetAll80 => const EdgeInsets.all(80.0); //
  static EdgeInsets get insetAll96 => const EdgeInsets.all(96.0); //
  static EdgeInsets get insetAll128 => const EdgeInsets.all(128.0); //
  static EdgeInsets get insetAll160 => const EdgeInsets.all(160.0); //
  static EdgeInsets get insetAll192 => const EdgeInsets.all(192.0); //
  static EdgeInsets get insetAll224 => const EdgeInsets.all(224.0); //
  static EdgeInsets get insetAll256 => const EdgeInsets.all(256.0); //

  // Note: EdgeInsets extends EdgeInsetsGeometry, so insetAll* methods above
  // can be used where EdgeInsetsGeometry is expected

  ///==============///

  static EdgeInsets get insetVerticalZero => EdgeInsets.zero; //
  static EdgeInsets get insetVertical2 =>
      const EdgeInsets.symmetric(vertical: 2.0); //
  static EdgeInsets get insetVertical4 =>
      const EdgeInsets.symmetric(vertical: 4.0); //
  static EdgeInsets get insetVertical6 =>
      const EdgeInsets.symmetric(vertical: 6.0); //
  static EdgeInsets get insetVertical8 =>
      const EdgeInsets.symmetric(vertical: 8.0); //
  static EdgeInsets get insetVertical10 =>
      const EdgeInsets.symmetric(vertical: 10.0); //
  static EdgeInsets get insetVertical12 =>
      const EdgeInsets.symmetric(vertical: 12.0); //
  static EdgeInsets get insetVertical16 =>
      const EdgeInsets.symmetric(vertical: 16.0); //
  static EdgeInsets get insetVertical20 =>
      const EdgeInsets.symmetric(vertical: 20.0); //
  static EdgeInsets get insetVertical24 =>
      const EdgeInsets.symmetric(vertical: 24.0); //
  static EdgeInsets get insetVertical28 =>
      const EdgeInsets.symmetric(vertical: 28.0); //
  static EdgeInsets get insetVertical32 =>
      const EdgeInsets.symmetric(vertical: 32.0); //
  static EdgeInsets get insetVertical40 =>
      const EdgeInsets.symmetric(vertical: 40.0); //
  static EdgeInsets get insetVertical48 =>
      const EdgeInsets.symmetric(vertical: 48.0); //
  static EdgeInsets get insetVertical56 =>
      const EdgeInsets.symmetric(vertical: 56.0); //
  static EdgeInsets get insetVertical64 =>
      const EdgeInsets.symmetric(vertical: 64.0); //
  static EdgeInsets get insetVertical80 =>
      const EdgeInsets.symmetric(vertical: 80.0); //
  static EdgeInsets get insetVertical96 =>
      const EdgeInsets.symmetric(vertical: 96.0); //
  static EdgeInsets get insetVertical128 =>
      const EdgeInsets.symmetric(vertical: 128.0); //
  static EdgeInsets get insetVertical160 =>
      const EdgeInsets.symmetric(vertical: 160.0); //
  static EdgeInsets get insetVertical192 =>
      const EdgeInsets.symmetric(vertical: 192.0); //
  static EdgeInsets get insetVertical224 =>
      const EdgeInsets.symmetric(vertical: 224.0); //
  static EdgeInsets get insetVertical256 =>
      const EdgeInsets.symmetric(vertical: 256.0); //

  // Note: insetVertical* methods above can be used where
  // EdgeInsetsGeometry is expected

  ///==============///

  static EdgeInsets get insetHorizontalZero => EdgeInsets.zero; //
  static EdgeInsets get insetHorizontal2 =>
      const EdgeInsets.symmetric(horizontal: 2.0); //
  static EdgeInsets get insetHorizontal4 =>
      const EdgeInsets.symmetric(horizontal: 4.0); //
  static EdgeInsets get insetHorizontal6 =>
      const EdgeInsets.symmetric(horizontal: 6.0); //
  static EdgeInsets get insetHorizontal8 =>
      const EdgeInsets.symmetric(horizontal: 8.0); //
  static EdgeInsets get insetHorizontal10 =>
      const EdgeInsets.symmetric(horizontal: 10.0); //
  static EdgeInsets get insetHorizontal12 =>
      const EdgeInsets.symmetric(horizontal: 12.0); //
  static EdgeInsets get insetHorizontal16 =>
      const EdgeInsets.symmetric(horizontal: 16.0); //
  static EdgeInsets get insetHorizontal20 =>
      const EdgeInsets.symmetric(horizontal: 20.0); //
  static EdgeInsets get insetHorizontal24 =>
      const EdgeInsets.symmetric(horizontal: 24.0); //
  static EdgeInsets get insetHorizontal28 =>
      const EdgeInsets.symmetric(horizontal: 28.0); //
  static EdgeInsets get insetHorizontal32 =>
      const EdgeInsets.symmetric(horizontal: 32.0); //
  static EdgeInsets get insetHorizontal40 =>
      const EdgeInsets.symmetric(horizontal: 40.0); //
  static EdgeInsets get insetHorizontal48 =>
      const EdgeInsets.symmetric(horizontal: 48.0); //
  static EdgeInsets get insetHorizontal56 =>
      const EdgeInsets.symmetric(horizontal: 56.0); //
  static EdgeInsets get insetHorizontal64 =>
      const EdgeInsets.symmetric(horizontal: 64.0); //
  static EdgeInsets get insetHorizontal80 =>
      const EdgeInsets.symmetric(horizontal: 80.0); //
  static EdgeInsets get insetHorizontal96 =>
      const EdgeInsets.symmetric(horizontal: 96.0); //
  static EdgeInsets get insetHorizontal128 =>
      const EdgeInsets.symmetric(horizontal: 128.0); //
  static EdgeInsets get insetHorizontal160 =>
      const EdgeInsets.symmetric(horizontal: 160.0); //
  static EdgeInsets get insetHorizontal192 =>
      const EdgeInsets.symmetric(horizontal: 192.0); //
  static EdgeInsets get insetHorizontal224 =>
      const EdgeInsets.symmetric(horizontal: 224.0); //
  static EdgeInsets get insetHorizontal256 =>
      const EdgeInsets.symmetric(horizontal: 256.0); //

  // Note: insetHorizontal* methods above can be used where
  // EdgeInsetsGeometry is expected

  ///==============///

  static EdgeInsets get insetLeftZero => EdgeInsets.zero; //
  static EdgeInsets get insetLeft2 => const EdgeInsets.only(left: 2.0); //
  static EdgeInsets get insetLeft4 => const EdgeInsets.only(left: 4.0); //
  static EdgeInsets get insetLeft6 => const EdgeInsets.only(left: 6.0); //
  static EdgeInsets get insetLeft8 => const EdgeInsets.only(left: 8.0); //
  static EdgeInsets get insetLeft10 => const EdgeInsets.only(left: 10.0); //
  static EdgeInsets get insetLeft12 => const EdgeInsets.only(left: 12.0); //
  static EdgeInsets get insetLeft16 => const EdgeInsets.only(left: 16.0); //
  static EdgeInsets get insetLeft20 => const EdgeInsets.only(left: 20.0); //
  static EdgeInsets get insetLeft24 => const EdgeInsets.only(left: 24.0); //
  static EdgeInsets get insetLeft28 => const EdgeInsets.only(left: 28.0); //
  static EdgeInsets get insetLeft32 => const EdgeInsets.only(left: 32.0); //
  static EdgeInsets get insetLeft40 => const EdgeInsets.only(left: 40.0); //
  static EdgeInsets get insetLeft48 => const EdgeInsets.only(left: 48.0); //
  static EdgeInsets get insetLeft56 => const EdgeInsets.only(left: 56.0); //
  static EdgeInsets get insetLeft64 => const EdgeInsets.only(left: 64.0); //
  static EdgeInsets get insetLeft80 => const EdgeInsets.only(left: 80.0); //
  static EdgeInsets get insetLeft96 => const EdgeInsets.only(left: 96.0); //
  static EdgeInsets get insetLeft128 => const EdgeInsets.only(left: 128.0); //
  static EdgeInsets get insetLeft160 => const EdgeInsets.only(left: 160.0); //
  static EdgeInsets get insetLeft192 => const EdgeInsets.only(left: 192.0); //
  static EdgeInsets get insetLeft224 => const EdgeInsets.only(left: 224.0); //
  static EdgeInsets get insetLeft256 => const EdgeInsets.only(left: 256.0); //

  // Use SpaceDirectional.insetStart* for RTL-aware start padding

  ///==============///

  static EdgeInsets get insetRightZero => EdgeInsets.zero; //
  static EdgeInsets get insetRight2 => const EdgeInsets.only(right: 2.0); //
  static EdgeInsets get insetRight4 => const EdgeInsets.only(right: 4.0); //
  static EdgeInsets get insetRight6 => const EdgeInsets.only(right: 6.0); //
  static EdgeInsets get insetRight8 => const EdgeInsets.only(right: 8.0); //
  static EdgeInsets get insetRight10 => const EdgeInsets.only(right: 10.0); //
  static EdgeInsets get insetRight12 => const EdgeInsets.only(right: 12.0); //
  static EdgeInsets get insetRight16 => const EdgeInsets.only(right: 16.0); //
  static EdgeInsets get insetRight20 => const EdgeInsets.only(right: 20.0); //
  static EdgeInsets get insetRight24 => const EdgeInsets.only(right: 24.0); //
  static EdgeInsets get insetRight28 => const EdgeInsets.only(right: 28.0); //
  static EdgeInsets get insetRight32 => const EdgeInsets.only(right: 32.0); //
  static EdgeInsets get insetRight40 => const EdgeInsets.only(right: 40.0); //
  static EdgeInsets get insetRight48 => const EdgeInsets.only(right: 48.0); //
  static EdgeInsets get insetRight56 => const EdgeInsets.only(right: 56.0); //
  static EdgeInsets get insetRight64 => const EdgeInsets.only(right: 64.0); //
  static EdgeInsets get insetRight80 => const EdgeInsets.only(right: 80.0); //
  static EdgeInsets get insetRight96 => const EdgeInsets.only(right: 96.0); //
  static EdgeInsets get insetRight128 => const EdgeInsets.only(right: 128.0); //
  static EdgeInsets get insetRight160 => const EdgeInsets.only(right: 160.0); //
  static EdgeInsets get insetRight192 => const EdgeInsets.only(right: 192.0); //
  static EdgeInsets get insetRight224 => const EdgeInsets.only(right: 224.0); //
  static EdgeInsets get insetRight256 => const EdgeInsets.only(right: 256.0); //

  // Use SpaceDirectional.insetEnd* for RTL-aware end padding

  ///==============///

  static EdgeInsets get insetTopZero => EdgeInsets.zero; //
  static EdgeInsets get insetTop2 => const EdgeInsets.only(top: 2.0); //
  static EdgeInsets get insetTop4 => const EdgeInsets.only(top: 4.0); //
  static EdgeInsets get insetTop6 => const EdgeInsets.only(top: 6.0); //
  static EdgeInsets get insetTop8 => const EdgeInsets.only(top: 8.0); //
  static EdgeInsets get insetTop10 => const EdgeInsets.only(top: 10.0); //
  static EdgeInsets get insetTop12 => const EdgeInsets.only(top: 12.0); //
  static EdgeInsets get insetTop16 => const EdgeInsets.only(top: 16.0); //
  static EdgeInsets get insetTop20 => const EdgeInsets.only(top: 20.0); //
  static EdgeInsets get insetTop24 => const EdgeInsets.only(top: 24.0); //
  static EdgeInsets get insetTop28 => const EdgeInsets.only(top: 28.0); //
  static EdgeInsets get insetTop32 => const EdgeInsets.only(top: 32.0); //
  static EdgeInsets get insetTop40 => const EdgeInsets.only(top: 40.0); //
  static EdgeInsets get insetTop48 => const EdgeInsets.only(top: 48.0); //
  static EdgeInsets get insetTop56 => const EdgeInsets.only(top: 56.0); //
  static EdgeInsets get insetTop64 => const EdgeInsets.only(top: 64.0); //
  static EdgeInsets get insetTop80 => const EdgeInsets.only(top: 80.0); //
  static EdgeInsets get insetTop96 => const EdgeInsets.only(top: 96.0); //
  static EdgeInsets get insetTop128 => const EdgeInsets.only(top: 128.0); //
  static EdgeInsets get insetTop160 => const EdgeInsets.only(top: 160.0); //
  static EdgeInsets get insetTop192 => const EdgeInsets.only(top: 192.0); //
  static EdgeInsets get insetTop224 => const EdgeInsets.only(top: 224.0); //
  static EdgeInsets get insetTop256 => const EdgeInsets.only(top: 256.0); //

  // Note: insetTop* methods above can be used where EdgeInsetsGeometry
  // is expected

  ///==============///

  static EdgeInsets get insetBottomZero => EdgeInsets.zero; //
  static EdgeInsets get insetBottom2 => const EdgeInsets.only(bottom: 2.0); //
  static EdgeInsets get insetBottom4 => const EdgeInsets.only(bottom: 4.0); //
  static EdgeInsets get insetBottom6 => const EdgeInsets.only(bottom: 6.0); //
  static EdgeInsets get insetBottom8 => const EdgeInsets.only(bottom: 8.0); //
  static EdgeInsets get insetBottom10 => const EdgeInsets.only(bottom: 10.0); //
  static EdgeInsets get insetBottom12 => const EdgeInsets.only(bottom: 12.0); //
  static EdgeInsets get insetBottom16 => const EdgeInsets.only(bottom: 16.0); //
  static EdgeInsets get insetBottom20 => const EdgeInsets.only(bottom: 20.0); //
  static EdgeInsets get insetBottom24 => const EdgeInsets.only(bottom: 24.0); //
  static EdgeInsets get insetBottom28 => const EdgeInsets.only(bottom: 28.0); //
  static EdgeInsets get insetBottom32 => const EdgeInsets.only(bottom: 32.0); //
  static EdgeInsets get insetBottom40 => const EdgeInsets.only(bottom: 40.0); //
  static EdgeInsets get insetBottom48 => const EdgeInsets.only(bottom: 48.0); //
  static EdgeInsets get insetBottom56 => const EdgeInsets.only(bottom: 56.0); //
  static EdgeInsets get insetBottom64 => const EdgeInsets.only(bottom: 64.0); //
  static EdgeInsets get insetBottom80 => const EdgeInsets.only(bottom: 80.0); //
  static EdgeInsets get insetBottom96 => const EdgeInsets.only(bottom: 96.0); //
  static EdgeInsets get insetBottom128 =>
      const EdgeInsets.only(bottom: 128.0); //
  static EdgeInsets get insetBottom160 =>
      const EdgeInsets.only(bottom: 160.0); //
  static EdgeInsets get insetBottom192 =>
      const EdgeInsets.only(bottom: 192.0); //
  static EdgeInsets get insetBottom224 =>
      const EdgeInsets.only(bottom: 224.0); //
  static EdgeInsets get insetBottom256 =>
      const EdgeInsets.only(bottom: 256.0); //

  // Note: insetBottom* methods above can be used where
  // EdgeInsetsGeometry is expected
}
