import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/reader.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';

/// The `$schema` line every theme file starts with.
const schemaLine = r'$schema: stratum-theme/v2.0.0';

/// A layer file: [body] below the `$schema` line, so the first line of
/// [body] is line 2 of the file.
String layer(String body) => '$schemaLine\n$body';

/// The `$schema` line of a file that takes the `v2.1` keys.
const schemaLineV21 = r'$schema: stratum-theme/v2.1.0';

/// A layer file like [layer], with the `v2.1` `$schema` line.
String layerV21(String body) => '$schemaLineV21\n$body';

/// The `$schema` line of a file that takes the `v2.4` keys.
const schemaLineV24 = r'$schema: stratum-theme/v2.4.0';

/// A layer file like [layer], with the `v2.4` `$schema` line.
String layerV24(String body) => '$schemaLineV24\n$body';

/// The `$schema` line of a file that takes the `v2.5` keys.
const schemaLineV25 = r'$schema: stratum-theme/v2.5.0';

/// A layer file like [layer], with the `v2.5` `$schema` line.
String layerV25(String body) => '$schemaLineV25\n$body';

/// The `$schema` line of a file that takes the `v2.6` keys.
const schemaLineV26 = r'$schema: stratum-theme/v2.6.0';

/// A layer file like [layer], with the `v2.6` `$schema` line.
String layerV26(String body) => '$schemaLineV26\n$body';

/// The `$schema` line of a file that takes the `v2.7` keys.
const schemaLineV27 = r'$schema: stratum-theme/v2.7.0';

/// A layer file like [layer], with the `v2.7` `$schema` line.
String layerV27(String body) => '$schemaLineV27\n$body';

/// The `$schema` line of a file that takes the `v2.11` keys.
const schemaLineV211 = r'$schema: stratum-theme/v2.11.0';

/// A layer file like [layer], with the `v2.11` `$schema` line.
String layerV211(String body) => '$schemaLineV211\n$body';

/// The small package default most config tests parse over. Line 2 is
/// `name: base`.
const baseYaml = r'''
$schema: stratum-theme/v2.1.0
name: base
assets:
  splash-screen:
  loading:
  logo:
space:
  md: 16
  lg: 20
  gutter: { mobile: 16, desktop: 32 }
radius:
  sm: 8
layouts:
  max-width-read: 720
palette:
  brand:
    500: "#3B82F6"
    600: "#2563EB"
    700: "#1D4ED8"
  gray:
    950: "#030712"
  app: {}
color:
  light:
    brand:
      normal: "{palette.brand.500}"
      hover: "{palette.brand.600}"
    button:
      primary:
        normal: "{color.light.brand.normal}"
    background:
      control:
        input-disabled: "{transparent.black.3}"
    transparent:
      0: "{transparent.white.0}"
    app: {}
  dark:
    brand:
      normal: "{palette.brand.600}"
      hover: "{palette.brand.700}"
    button:
      primary:
        normal: "{color.dark.brand.normal}"
    background:
      control:
        input-disabled: "{transparent.white.3}"
    transparent:
      0: "{transparent.black.0}"
    app: {}
  highContrastLight: {}
  highContrastDark: {}
typography:
  fonts:
    inter: { family: Inter }
  families:
    default:
      header: inter
      paragraph: inter
      number: inter
      code: inter
      body: inter
      table: inter
  types:
    header: { weight: 600, sizes: { s16: { spaceHeight: 8 } } }
    paragraph: { weight: 400, sizes: { s16: { spaceHeight: 8 } } }
    number: { weight: 600, sizes: { s16: { spaceHeight: 8 } } }
    code: { weight: 400, sizes: { s16: { spaceHeight: 8 } } }
    body: { weight: 400, sizes: { s16: { spaceHeight: 8 } } }
extensions: {}
animation:
  duration:
    default: fast
    micro: 30
    veryFast: 75
    fast: 100
    normal: 200
    slow: 300
    verySlow: 400
    macro: 600
    transition: verySlow
  reverseDuration: 64%
  transition:
    watch: platform
    mobile: platform
    tablet: platform
    desktop: platform
    big-desktop: platform
  curve:
    standard: easeInOutSine
    enter: easeOut
    exit: easeIn
    chat: "cubic(0.199, 0.011, 0.279, 0.910)"
    emphasizedOut: easeOutQuint
    overshoot: "cubic(0.34, 1.56, 0.64, 1)"
    change: ease
  spring:
    swipeSnap: { stiffness: 1500, dampingRatio: 1, mass: 1 }
    swipeFill: { stiffness: 400, dampingRatio: 0.5, mass: 1 }
    pageSnap: { stiffness: 900, dampingRatio: 1, mass: 1 }
  presence: sizeAndFade
  swap: crossFade
opacity:
  light: { disabled: 0.5, scrim: 0.5 }
  dark: { disabled: 0.5, scrim: 0.5 }
  highContrastLight: {}
  highContrastDark: {}
border:
  sm: 0.5
  md: 1
  lg: 1.5
shadow:
  "1":
    - {x: 0, y: 1, blur: 2, spread: 0, color: "{color.brand.hover}"}
    - {x: 0, y: 0, blur: 1, spread: 0, color: "#00000026"}
  "2": []
  "3": []
  "4": []
  "5": []
  "6": []
blur:
  "1": 4
  "2": 8
  "3": 16
  "4": 24
  "5": 40
  "6": 80
system:
  light:
    statusBarIcons: auto
    statusBarColor: "#00000000"
    statusBarContrast: false
    navigationBarIcons: auto
    navigationBarColor: "#00000000"
    navigationBarDividerColor: "#00000000"
    navigationBarContrast: true
    appSwitcherColor: "{color.light.brand.normal}"
  dark:
    statusBarIcons: auto
    statusBarColor: "#00000000"
    statusBarContrast: false
    navigationBarIcons: auto
    navigationBarColor: "#00000000"
    navigationBarDividerColor: "#00000000"
    navigationBarContrast: true
    appSwitcherColor: "{color.dark.brand.normal}"
  highContrastLight: {}
  highContrastDark: {}
focus:
  light:
    outside: { color: "{color.light.brand.normal}", width: 3, gap: 2 }
    inside: { color: "{color.light.brand.hover}", width: { hovered: 3, focused: 2 } }
  dark:
    outside: { color: "{color.dark.brand.normal}", width: 3, gap: 2 }
    inside: { color: "{color.dark.brand.hover}", width: { hovered: 3, focused: 2 } }
  highContrastLight: {}
  highContrastDark: {}
''';

/// [baseYaml] with the default `component` group: `default-size: medium`
/// and `disabled-grayscale: false`.
final String componentBaseYaml = baseYaml.replaceFirst(
  'extensions: {}',
  'component:\n'
      '  default-size: medium\n'
      '  disabled-grayscale: false\n'
      'extensions: {}',
);

/// [componentBaseYaml] with the four timing values of the package default.
final String componentTimingBaseYaml = componentBaseYaml.replaceFirst(
  'extensions: {}',
  '  skeleton:\n'
      '    shimmer-duration: 1250\n'
      '    shimmer-band: 80%\n'
      '  indeterminate-progress-bar:\n'
      '    cycle: 1800\n'
      '  buffering-bar:\n'
      '    cycle: 400\n'
      'extensions: {}',
);

/// [baseYaml] with `media-plate` in the light and the dark `opacity` set.
final String mediaPlateBaseYaml = baseYaml
    .replaceFirst(
      'light: { disabled: 0.5, scrim: 0.5 }',
      'light: { disabled: 0.5, scrim: 0.5, media-plate: 0.6 }',
    )
    .replaceFirst(
      'dark: { disabled: 0.5, scrim: 0.5 }',
      'dark: { disabled: 0.5, scrim: 0.5, media-plate: 0.6 }',
    );

/// The folder of the package default in [sources].
const baseFolder = 'packages/flutter_stratum_ui/assets/themes/default';

/// [base] as the source `base`, then each of [layers] as `layer1`,
/// `layer2`, and so on, each in the folder `themes/<id>`.
List<StratumThemeSource> sources(
  List<String> layers, {
  String base = baseYaml,
}) => [
  StratumThemeSource(id: 'base', folder: baseFolder, yaml: base),
  for (final (index, yaml) in layers.indexed)
    StratumThemeSource(
      id: 'layer${index + 1}',
      folder: 'themes/layer${index + 1}',
      yaml: yaml,
    ),
];

/// A [ThemeErrors] for [sources].
ThemeErrors errorsFor(List<StratumThemeSource> sources) =>
    ThemeErrors([for (final source in sources) source.id]);

/// Each error as `<source> <path>: <message> [<key>]`, in the order of
/// `ThemeErrors.sorted`; the root path shows as `(root)`.
List<String> problems(ThemeErrors errors) => [
  for (final error in errors.sorted) _describe(error),
];

String _describe(StratumThemeFormatError error) {
  final path = error.path.isEmpty ? '(root)' : error.path;
  return '${error.source} $path: ${error.message} [${error.code.key}]';
}
