import 'dart:ui';

import 'package:flutter_stratum_ui/src/themes/illustration/illustration_color_mapper.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_test/flutter_test.dart';

const _inkKey = Color(0xFF000000);
const _accentKey = Color(0xFFFF00FF);
const _fillKey = Color(0xFF00FFFF);

const _colorSets = <String, StratumIllustrationRoles>{
  'light': StratumIllustrationRoles(
    ink: Color(0xCC111111),
    accent: Color(0xFFD81B60),
    fill: Color(0xFFE3F2FD),
  ),
  'dark': StratumIllustrationRoles(
    ink: Color(0xCCEEEEEE),
    accent: Color(0xFFF48FB1),
    fill: Color(0xFF1E2A38),
  ),
  'high-contrast light': StratumIllustrationRoles(
    ink: Color(0xFF000000),
    accent: Color(0xFFA00037),
    fill: Color(0xFFFFFFFF),
  ),
  'high-contrast dark': StratumIllustrationRoles(
    ink: Color(0xFFFFFFFF),
    accent: Color(0xFFFFB3C7),
    fill: Color(0xFF000000),
  ),
};

Color _map(IllustrationColorMapper mapper, Color color) =>
    mapper.substitute(null, 'path', 'fill', color);

void main() {
  group('each key color maps to its role under', () {
    for (final entry in _colorSets.entries) {
      test(entry.key, () {
        final mapper = IllustrationColorMapper(entry.value);
        final roles = entry.value;

        expect(_map(mapper, _inkKey), roles.ink.withValues(alpha: roles.ink.a));
        expect(_map(mapper, _accentKey), roles.accent);
        expect(_map(mapper, _fillKey), roles.fill);
      });
    }
  });

  test('a key in another written form maps the same', () {
    final roles = _colorSets['light']!;
    final mapper = IllustrationColorMapper(roles);

    final translucentInk = _map(mapper, const Color(0xF2000000));

    expect(
      translucentInk.toARGB32() & 0x00FFFFFF,
      roles.ink.toARGB32() & 0x00FFFFFF,
    );
  });

  test('a mapped alpha is the role alpha times the key alpha', () {
    final roles = _colorSets['light']!;
    final mapper = IllustrationColorMapper(roles);

    final mapped = _map(mapper, const Color(0x80FF00FF));

    expect(mapped.a, closeTo(roles.accent.a * (0x80 / 255), 0.005));
    expect(
      mapped.toARGB32() & 0x00FFFFFF,
      roles.accent.toARGB32() & 0x00FFFFFF,
    );
  });

  test('any other color passes through', () {
    final mapper = IllustrationColorMapper(_colorSets['dark']!);

    const other = Color(0xFF123456);

    expect(_map(mapper, other), other);
  });

  test('two mappers of equal roles are equal', () {
    final a = IllustrationColorMapper(_colorSets['light']!);
    final b = IllustrationColorMapper(
      StratumIllustrationRoles(
        ink: _colorSets['light']!.ink,
        accent: _colorSets['light']!.accent,
        fill: _colorSets['light']!.fill,
      ),
    );

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(IllustrationColorMapper(_colorSets['dark']!)));
  });
}
