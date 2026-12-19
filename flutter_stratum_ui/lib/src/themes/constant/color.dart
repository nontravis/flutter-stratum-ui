import 'dart:math';

enum ColorEnum {
  gray,
  brand,
  blue,
  red,
  green,
  amber,
  violet,
  teal,
  orange,
  yellow,
  lime,
  emerald,
  cyan,
  sky,
  indigo,
  purple,
  fuchsia,
  pink,
  rose,
}

ColorEnum get randomColor =>
    ColorEnum.values[Random().nextInt(ColorEnum.values.length)];
