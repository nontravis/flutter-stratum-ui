import 'package:stratum_icons_tool/artwork_mask.dart';
import 'package:test/test.dart';

String _svg(String mask) =>
    '<svg width="24" height="24" xmlns="http://www.w3.org/2000/svg">'
    '<g clip-path="url(#c)">$mask'
    '<g mask="url(#m)"><path d="M0 0h24v24H0z" fill="#D80027"/></g></g></svg>';

String _luminance(String shapes) =>
    '<mask id="m" style="mask-type:luminance" maskUnits="userSpaceOnUse" '
    'x="0" y="0" width="24" height="24">$shapes</mask>';

String _alpha(String shapes) =>
    '<mask id="m" style="mask-type:alpha" maskUnits="userSpaceOnUse" '
    'x="0" y="0" width="24" height="24">$shapes</mask>';

const _white =
    '<path d="M0 12A12 12 0 1 1 24 12A12 12 0 1 1 0 12Z" '
    'fill="white"/>';

void main() {
  test('a luminance mask of opaque white fills compiles as an alpha mask', () {
    expect(maskAsAlpha(_svg(_luminance(_white))), _svg(_alpha(_white)));
    expect(
      maskAsAlpha(_svg(_luminance('$_white$_white'))),
      _svg(_alpha('$_white$_white')),
    );
  });

  test('any other luminance mask is left unchanged', () {
    final cases = [
      _luminance('<path d="M0 0h24v24H0z" fill="#808080"/>'),
      _luminance('<path d="M0 0h24v24H0z" fill="white" opacity="0.5"/>'),
      _luminance('<path d="M0 0h24v24H0z" fill="white" fill-opacity="0.5"/>'),
      _luminance('<path d="M0 0h24v24H0z" fill="white" stroke="black"/>'),
      _luminance('<g><path d="M0 0h24v24H0z" fill="white"/></g>'),
      _luminance('<path d="M0 0h24v24H0z"/>'),
      _luminance(''),
      _alpha(_white),
    ];
    for (final mask in cases) {
      expect(maskAsAlpha(_svg(mask)), _svg(mask), reason: mask);
    }
  });

  test('each mask of a file is judged on its own', () {
    final grey = _luminance('<path d="M0 0h24v24H0z" fill="#808080"/>');
    final svg = '${_svg(_luminance(_white))}$grey';

    expect(maskAsAlpha(svg), '${_svg(_alpha(_white))}$grey');
  });
}
