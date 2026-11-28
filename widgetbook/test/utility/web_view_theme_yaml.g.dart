// Generated from ../assets/themes/default/theme.yaml; do not edit.
// Keep the text between the quotes equal to that file;
// web_view_theme_yaml_test.dart fails while the two differ.

/// The package default theme yaml, for tests that run on the web,
/// where neither dart:io nor an asset bundle exists.
const defaultThemeYaml = r"""$schema: stratum-theme/v2.2.0
name: stratum-default

assets:
  splash-screen:                 # empty: no asset; the app decides
  loading:

space:
  10xl: 128
  11xl: 160
  12xl: 192
  13xl: 224
  14xl: 256
  2xl: 28
  2xs: 8
  3xl: 32
  3xs: 6
  4xl: 40
  4xs: 4
  5xl: 48
  5xs: 2
  6xl: 56
  7xl: 64
  8xl: 80
  9xl: 96
  lg: 20
  md: 16
  page-space: { watch: 16, mobile: 16, tablet: 16, desktop: 32, big-desktop: 32 }
  page-space-half: { watch: 8, mobile: 8, tablet: 8, desktop: 16, big-desktop: 16 }
  sm: 12
  xl: 24
  xs: 10
  zero: 0

radius:
  2xl: 16
  2xs: 4
  3xl: 20
  4xl: 24
  5xl: 32
  card-large: 24
  card-medium: 20
  card-small: 16
  full: 999
  ios: 42
  lg: 12
  md: 10
  samsung: 8
  sheet: 40
  sm: 8
  xl: 14
  xs: 6
  zero: 0

layouts:
  left-pane-width: { watch: 260, mobile: 260, tablet: 260, desktop: 260, big-desktop: 280 }
  max-width-content: 1000
  max-width-mobile: 480
  max-width-read: 720
  max-width-tablet: 1280
  min-width-desktop: 1280
  min-width-mobile: 320
  min-width-tablet: 480
  overlay-drawer-width: { watch: 400, mobile: 400, tablet: 400, desktop: 400, big-desktop: 450 }
  right-pane-width: { watch: 320, mobile: 320, tablet: 320, desktop: 320, big-desktop: 380 }

# Colors are quoted "#RRGGBB" or "#RRGGBBAA". Alpha comes LAST, as in Figma,
# CSS, and the W3C design tokens format: "#FF000014" is red at alpha 0x14.
# This is the reverse of Flutter's Color(0xAARRGGBB). Without quotes, yaml
# reads everything after "#" as a comment and the color becomes null.
palette:
  amber:
    50: "#FFFBEB"
    100: "#FEF3C6"
    200: "#FEE685"
    300: "#FFD230"
    400: "#FFBA00"
    500: "#FD9A00"
    600: "#E17100"
    700: "#BB4D00"
    800: "#973C00"
    900: "#7B3306"
    950: "#461901"
  blue:
    50: "#EFF6FF"
    100: "#DBEAFE"
    200: "#BEDBFF"
    300: "#8EC5FF"
    400: "#51A2FF"
    500: "#2B7FFF"
    600: "#155DFC"
    700: "#1447E6"
    800: "#193CB8"
    900: "#1C398E"
    950: "#162456"
  brand:
    50: "#EFF6FF"
    100: "#DBEAFE"
    200: "#BEDBFF"
    300: "#8EC5FF"
    400: "#51A2FF"
    500: "#2B7FFF"
    600: "#155DFC"
    700: "#1447E6"
    800: "#193CB8"
    900: "#1C398E"
    950: "#162456"
  cyan:
    50: "#ECFEFF"
    100: "#CEFAFE"
    200: "#A2F4FD"
    300: "#53EAFD"
    400: "#00D3F2"
    500: "#00B8DB"
    600: "#0092B8"
    700: "#007595"
    800: "#005F78"
    900: "#104E64"
    950: "#053345"
  emerald:
    50: "#ECFDF5"
    100: "#D0FAE5"
    200: "#A4F4CF"
    300: "#5EE9B5"
    400: "#00D492"
    500: "#00BC7D"
    600: "#009966"
    700: "#007A55"
    800: "#006045"
    900: "#004F3B"
    950: "#002C22"
  fuchsia:
    50: "#FDF4FF"
    100: "#FAE8FF"
    200: "#F6CFFF"
    300: "#F4A8FF"
    400: "#ED6AFF"
    500: "#E12AFB"
    600: "#C800DE"
    700: "#A800B7"
    800: "#8A0194"
    900: "#721378"
    950: "#4B004F"
  gray:
    50: "#F9FAFB"
    100: "#F3F4F6"
    200: "#E5E7EB"
    300: "#D1D5DC"
    400: "#99A1AF"
    500: "#6A7282"
    600: "#4A5565"
    700: "#364153"
    800: "#1E2939"
    900: "#101828"
    950: "#030712"
  green:
    50: "#F0FDF4"
    100: "#DCFCE7"
    200: "#B9F8CF"
    300: "#7BF1A8"
    400: "#05DF72"
    500: "#00C950"
    600: "#00A63E"
    700: "#008236"
    800: "#016630"
    900: "#0D542B"
    950: "#032E15"
  indigo:
    50: "#EEF2FF"
    100: "#E0E7FF"
    200: "#C6D2FF"
    300: "#A3B3FF"
    400: "#7C86FF"
    500: "#615FFF"
    600: "#4F39F6"
    700: "#432DD7"
    800: "#372AAC"
    900: "#312C85"
    950: "#1E1A4D"
  lime:
    50: "#F7FEE7"
    100: "#ECFCCA"
    200: "#D8F999"
    300: "#BBF451"
    400: "#9AE600"
    500: "#7CCF00"
    600: "#5EA500"
    700: "#497D00"
    800: "#3C6300"
    900: "#35530E"
    950: "#192E03"
  mauve:
    50: "#FAFAFA"
    100: "#F3F1F3"
    200: "#E7E4E7"
    300: "#D7D0D7"
    400: "#A89EA9"
    500: "#79697B"
    600: "#594C5B"
    700: "#463947"
    800: "#2A212C"
    900: "#1D161E"
    950: "#0C090C"
  mist:
    50: "#F9FBFB"
    100: "#F1F3F3"
    200: "#E3E7E8"
    300: "#D0D6D8"
    400: "#9CA8AB"
    500: "#67787C"
    600: "#4B585B"
    700: "#394447"
    800: "#22292B"
    900: "#161B1D"
    950: "#090B0C"
  neutral:
    50: "#FAFAFA"
    100: "#F5F5F5"
    200: "#E5E5E5"
    300: "#D4D4D4"
    400: "#A1A1A1"
    500: "#737373"
    600: "#525252"
    700: "#404040"
    800: "#262626"
    900: "#171717"
    950: "#0A0A0A"
  olive:
    50: "#FBFBF9"
    100: "#F4F4F0"
    200: "#E8E8E3"
    300: "#D8D8D0"
    400: "#ABAB9C"
    500: "#7C7C67"
    600: "#5B5B4B"
    700: "#474739"
    800: "#2B2B22"
    900: "#1D1D16"
    950: "#0C0C09"
  orange:
    50: "#FFF7ED"
    100: "#FFEDD4"
    200: "#FFD6A7"
    300: "#FFB86A"
    400: "#FF8904"
    500: "#FF6900"
    600: "#F54900"
    700: "#CA3500"
    800: "#9F2D00"
    900: "#7E2A0C"
    950: "#441306"
  pink:
    50: "#FDF2F8"
    100: "#FCE7F3"
    200: "#FCCEE8"
    300: "#FDA5D5"
    400: "#FB64B6"
    500: "#F6339A"
    600: "#E60076"
    700: "#C6005C"
    800: "#A3004C"
    900: "#861043"
    950: "#510424"
  purple:
    50: "#FAF5FF"
    100: "#F3E8FF"
    200: "#E9D4FF"
    300: "#DAB2FF"
    400: "#C27AFF"
    500: "#AD46FF"
    600: "#9810FA"
    700: "#8200DB"
    800: "#6E11B0"
    900: "#59168B"
    950: "#3C0366"
  red:
    50: "#FEF2F2"
    100: "#FFE2E2"
    200: "#FFC9C9"
    300: "#FFA2A2"
    400: "#FF6467"
    500: "#FB2C36"
    600: "#E7000B"
    700: "#C10007"
    800: "#9F0712"
    900: "#82181A"
    950: "#460809"
  rose:
    50: "#FFF1F2"
    100: "#FFE4E6"
    200: "#FFCCD3"
    300: "#FFA1AD"
    400: "#FF637E"
    500: "#FF2056"
    600: "#EC003F"
    700: "#C70036"
    800: "#A50036"
    900: "#8B0836"
    950: "#4D0218"
  sky:
    50: "#F0F9FF"
    100: "#DFF2FE"
    200: "#B8E6FE"
    300: "#74D4FF"
    400: "#00BCFF"
    500: "#00A6F4"
    600: "#0084D1"
    700: "#0069A8"
    800: "#00598A"
    900: "#024A70"
    950: "#052F4A"
  slate:
    50: "#F8FAFC"
    100: "#F1F5F9"
    200: "#E2E8F0"
    300: "#CAD5E2"
    400: "#90A1B9"
    500: "#62748E"
    600: "#45556C"
    700: "#314158"
    800: "#1D293D"
    900: "#0F172B"
    950: "#020618"
  stone:
    50: "#FAFAF9"
    100: "#F5F5F4"
    200: "#E7E5E4"
    300: "#D6D3D1"
    400: "#A6A09B"
    500: "#79716B"
    600: "#57534D"
    700: "#44403B"
    800: "#292524"
    900: "#1C1917"
    950: "#0C0A09"
  taupe:
    50: "#FBFAF9"
    100: "#F3F1F1"
    200: "#E8E4E3"
    300: "#D8D2D0"
    400: "#ABA09C"
    500: "#7C6D67"
    600: "#5B4F4B"
    700: "#473C39"
    800: "#2B2422"
    900: "#1D1816"
    950: "#0C0A09"
  teal:
    50: "#F0FDFA"
    100: "#CBFBF1"
    200: "#96F7E4"
    300: "#46ECD5"
    400: "#00D5BE"
    500: "#00BBA7"
    600: "#009689"
    700: "#00786F"
    800: "#005F5A"
    900: "#0B4F4A"
    950: "#022F2E"
  violet:
    50: "#F5F3FF"
    100: "#EDE9FE"
    200: "#DDD6FF"
    300: "#C4B4FF"
    400: "#A684FF"
    500: "#8E51FF"
    600: "#7F22FE"
    700: "#7008E7"
    800: "#5D0EC0"
    900: "#4D179A"
    950: "#2F0D68"
  yellow:
    50: "#FEFCE8"
    100: "#FEF9C2"
    200: "#FFF085"
    300: "#FFDF20"
    400: "#FCC800"
    500: "#EFB100"
    600: "#D08700"
    700: "#A65F00"
    800: "#894B00"
    900: "#733E0A"
    950: "#432004"
  zinc:
    50: "#FAFAFA"
    100: "#F4F4F5"
    200: "#E4E4E7"
    300: "#D4D4D8"
    400: "#9F9FA9"
    500: "#71717B"
    600: "#52525C"
    700: "#3F3F46"
    800: "#27272A"
    900: "#18181B"
    950: "#09090B"
  app: {}                        # the app's own ramps (open map)

color:
  light:
    background:
      color:
        blue: "{palette.blue.500}"
        brand: "{color.light.brand.normal}"
        cyan: "{palette.cyan.500}"
        emerald: "{palette.emerald.500}"
        fuchsia: "{palette.fuchsia.500}"
        gray: "{palette.gray.400}"
        indigo: "{palette.indigo.500}"
        lime: "{palette.lime.500}"
        negative: "{palette.red.500}"
        orange: "{palette.orange.500}"
        pink: "{palette.pink.500}"
        positive: "{palette.green.500}"
        purple: "{palette.purple.500}"
        rose: "{palette.rose.500}"
        sky: "{palette.sky.500}"
        teal: "{palette.teal.500}"
        violet: "{palette.violet.500}"
        warning: "{palette.amber.400}"
        yellow: "{palette.yellow.500}"
      control:
        input: "{transparent.white.100}"
        input-disabled: "{transparent.black.3}"
        input-outlined: "{transparent.white.100}"
        input-shaded: "{transparent.black.4}"
        popover: "{transparent.white.100}"
        popover-inverse: "{palette.gray.800}"
        progress: "{color.light.transparent.4-inverse}"
        skeleton-loading-1: "{transparent.black.3}"
        skeloton-loading-2: "{transparent.black.8}"
        tab: "{transparent.white.100}"
        tooltip: "{palette.gray.800}"
      default:
        normal: "{transparent.white.100}"
        normal-inverse: "{palette.gray.900}"
        surface: "#F5F6F7"
        surface-inverse: "#0D131F"
        surface-light: "#F8F9FA"
        surface-light-inverse: "#0A0F1A"
        surface-strong: "#F0F1F2"
        surface-strong-inverse: "#0E1521"
      muted:
        blue: "{palette.blue.200}"
        brand: "{palette.brand.200}"
        cyan: "{palette.cyan.200}"
        emerald: "{palette.emerald.200}"
        fuchsia: "{palette.fuchsia.200}"
        gray: "{palette.gray.200}"
        indigo: "{palette.indigo.200}"
        lime: "{palette.lime.200}"
        negative: "{palette.red.200}"
        orange: "{palette.orange.200}"
        pink: "{palette.pink.200}"
        positive: "{palette.green.200}"
        purple: "{palette.purple.200}"
        rose: "{palette.rose.200}"
        sky: "{palette.sky.200}"
        teal: "{palette.teal.200}"
        violet: "{palette.violet.200}"
        warning: "{palette.amber.200}"
        yellow: "{palette.yellow.200}"
      subtle:
        blue: "{palette.blue.50}"
        brand: "{palette.brand.50}"
        cyan: "{palette.cyan.50}"
        emerald: "{palette.emerald.50}"
        fuchsia: "{palette.fuchsia.50}"
        gray: "{palette.gray.100}"
        indigo: "{palette.indigo.50}"
        lime: "{palette.lime.50}"
        negative: "{palette.red.50}"
        orange: "{palette.orange.50}"
        pink: "{palette.pink.50}"
        positive: "{palette.green.50}"
        purple: "{palette.purple.50}"
        rose: "{palette.rose.50}"
        sky: "{palette.sky.50}"
        teal: "{palette.teal.50}"
        violet: "{palette.violet.50}"
        warning: "{palette.amber.50}"
        yellow: "{palette.yellow.50}"
    border:
      color:
        black: "{palette.gray.900}"
        blue: "{palette.blue.500}"
        brand: "{palette.brand.500}"
        cyan: "{palette.cyan.600}"
        emerald: "{palette.emerald.600}"
        fuchsia: "{palette.fuchsia.500}"
        gray: "{palette.gray.500}"
        indigo: "{palette.indigo.400}"
        lime: "{palette.lime.600}"
        negative: "{palette.red.500}"
        orange: "{palette.orange.600}"
        pink: "{palette.pink.500}"
        positive: "{palette.green.600}"
        purple: "{palette.purple.500}"
        rose: "{palette.rose.500}"
        sky: "{palette.sky.600}"
        teal: "{palette.teal.600}"
        violet: "{palette.violet.500}"
        warning: "{palette.amber.600}"
        white: "{transparent.white.100}"
        yellow: "{palette.yellow.700}"
      control:
        destructive: "#FF000005"
        shaded: "{transparent.black.2}"
        shaded-on-color: "{transparent.white.4}"
        solid: "{transparent.black.4}"
        solid-on-color: "{transparent.white.8}"
      default:
        active: "{transparent.black.30}"
        contrast: "{transparent.black.20}"
        hover: "{transparent.black.20}"
        inverse: "{transparent.white.10}"
        normal: "{transparent.black.10}"
        on-color: "{transparent.white.10}"
      muted:
        blue: "{palette.blue.400}"
        brand: "{palette.brand.400}"
        cyan: "{palette.cyan.500}"
        emerald: "{palette.emerald.400}"
        fuchsia: "{palette.fuchsia.400}"
        gray: "{palette.gray.400}"
        indigo: "{palette.indigo.400}"
        lime: "{palette.lime.500}"
        negative: "{palette.red.400}"
        orange: "{palette.orange.400}"
        pink: "{palette.pink.400}"
        positive: "{palette.green.500}"
        purple: "{palette.purple.400}"
        rose: "{palette.rose.400}"
        sky: "{palette.sky.400}"
        teal: "{palette.teal.500}"
        violet: "{palette.violet.400}"
        warning: "{palette.amber.500}"
        yellow: "{palette.yellow.500}"
      subtle:
        blue: "{palette.blue.300}"
        brand: "{palette.brand.300}"
        cyan: "{palette.cyan.300}"
        emerald: "{palette.emerald.300}"
        fuchsia: "{palette.fuchsia.300}"
        gray: "{palette.gray.200}"
        indigo: "{palette.indigo.300}"
        lime: "{palette.lime.300}"
        negative: "{palette.red.300}"
        orange: "{palette.orange.300}"
        pink: "{palette.pink.300}"
        positive: "{palette.green.300}"
        purple: "{palette.purple.300}"
        rose: "{palette.rose.300}"
        sky: "{palette.sky.300}"
        teal: "{palette.teal.300}"
        violet: "{palette.violet.300}"
        warning: "{palette.amber.300}"
        yellow: "{palette.yellow.300}"
    brand:
      active: "{palette.brand.700}"
      hover: "{palette.brand.600}"
      icon: "{palette.brand.500}"
      normal: "{palette.brand.500}"
      text: "{palette.brand.600}"
    button:
      destructive:
        active: "{palette.red.200}"
        hover: "{palette.red.100}"
        normal: "{palette.red.50}"
      filled:
        active: "{palette.gray.800}"
        hover: "{palette.gray.900}"
        normal: "{palette.gray.950}"
      primary:
        active: "{color.light.brand.active}"
        hover: "{color.light.brand.hover}"
        normal: "{color.light.brand.normal}"
      secondary:
        active: "{transparent.black.4}"
        hover: "{transparent.black.2}"
      shaded:
        active: "{transparent.black.8}"
        hover: "{transparent.black.6}"
        normal: "{transparent.black.4}"
    icon:
      color:
        blue: "{palette.blue.500}"
        brand: "{palette.brand.500}"
        cyan: "{palette.cyan.600}"
        emerald: "{palette.emerald.600}"
        fuchsia: "{palette.fuchsia.500}"
        gray: "{palette.gray.500}"
        indigo: "{palette.indigo.400}"
        lime: "{palette.lime.600}"
        negative: "{palette.red.500}"
        negative-on-color: "{palette.red.500}"
        orange: "{palette.orange.600}"
        pink: "{palette.pink.500}"
        positive: "{palette.green.600}"
        purple: "{palette.purple.500}"
        rose: "{palette.rose.500}"
        sky: "{palette.sky.600}"
        teal: "{palette.teal.600}"
        violet: "{palette.violet.500}"
        warning: "{palette.amber.600}"
        yellow: "{palette.yellow.700}"
      default:
        primary: "{transparent.black.80}"
        primary-inverse: "{transparent.white.100}"
        primary-on-color: "{transparent.white.100}"
        secondary: "{transparent.black.50}"
        tertiary: "{transparent.black.25}"
      on-color:
        amber: "{transparent.white.100}"
        blue: "{transparent.white.100}"
        brand: "{transparent.white.100}"
        cyan: "{transparent.white.100}"
        emerald: "{transparent.white.100}"
        fuchsia: "{transparent.white.100}"
        gray: "{transparent.white.100}"
        green: "{transparent.white.100}"
        indigo: "{transparent.white.100}"
        lime: "{transparent.white.100}"
        orange: "{transparent.white.100}"
        pink: "{transparent.white.100}"
        purple: "{transparent.white.100}"
        red: "{transparent.white.100}"
        rose: "{transparent.white.100}"
        sky: "{transparent.white.100}"
        teal: "{transparent.white.100}"
        violet: "{transparent.white.100}"
        yellow: "{transparent.white.100}"
    misc:
      highlight: "{palette.blue.200}"
      rating-emoji-parts: "{palette.gray.900}"
      scrollbar: "{transparent.black.20}"
      slider-disabled: "{palette.gray.400}"
    shadow:
      primary: "{transparent.black.15}"
      secondary: "{transparent.black.12}"
    state:
      hover: "{transparent.black.4}"
      hover-destructive: "#FF000014"
      hover-light: "{transparent.black.2}"
      hover-reverse: "{transparent.white.4}"
      hover-reverse-light: "{transparent.white.2}"
      hover-reverse-strong: "{transparent.white.6}"
      hover-strong: "{transparent.black.6}"
      press: "{transparent.black.6}"
      press-destructive: "#FF00001F"
      press-light: "{transparent.black.4}"
      press-reverse: "{transparent.white.6}"
      press-reverse-light: "{transparent.white.4}"
      press-reverse-strong: "{transparent.white.8}"
      press-strong: "{transparent.black.8}"
    text:
      color:
        blue: "{palette.blue.600}"
        brand: "{palette.brand.600}"
        cyan: "{palette.cyan.700}"
        emerald: "{palette.emerald.700}"
        fuchsia: "{palette.fuchsia.700}"
        indigo: "{palette.indigo.600}"
        lime: "{palette.lime.700}"
        negative: "{palette.red.700}"
        negative-on-color: "{palette.red.600}"
        orange: "{palette.orange.700}"
        pink: "{palette.pink.700}"
        positive: "{palette.green.700}"
        purple: "{palette.purple.600}"
        rose: "{palette.rose.700}"
        sky: "{palette.sky.700}"
        teal: "{palette.teal.700}"
        violet: "{palette.violet.600}"
        warning: "{palette.amber.700}"
        yellow: "{palette.yellow.700}"
      default:
        primary: "{transparent.black.80}"
        primary-inverse: "{transparent.white.100}"
        primary-on-color: "{transparent.white.100}"
        secondary: "{transparent.black.50}"
        secondary-inverse: "{transparent.white.40}"
        tertiary: "{transparent.black.25}"
        tertiary-inverse: "{transparent.white.25}"
      on-color:
        amber: "{transparent.white.100}"
        blue: "{transparent.white.100}"
        brand: "{transparent.white.100}"
        cyan: "{transparent.white.100}"
        emerald: "{transparent.white.100}"
        fuchsia: "{transparent.white.100}"
        gray: "{transparent.white.100}"
        green: "{transparent.white.100}"
        indigo: "{transparent.white.100}"
        lime: "{transparent.white.100}"
        orange: "{transparent.white.100}"
        pink: "{transparent.white.100}"
        purple: "{transparent.white.100}"
        red: "{transparent.white.100}"
        rose: "{transparent.white.100}"
        sky: "{transparent.white.100}"
        teal: "{transparent.white.100}"
        violet: "{transparent.white.100}"
        yellow: "{transparent.white.100}"
    transparent:
      0: "{transparent.white.0}"
      0-inverse: "{transparent.black.0}"
      1: "{transparent.white.1}"
      1-inverse: "{transparent.black.1}"
      10: "{transparent.white.10}"
      10-inverse: "{transparent.black.10}"
      100: "{transparent.white.100}"
      100-inverse: "{transparent.black.100}"
      12: "{transparent.white.12}"
      12-inverse: "{transparent.black.12}"
      15: "{transparent.white.15}"
      15-inverse: "{transparent.black.15}"
      16: "{transparent.white.16}"
      16-inverse: "{transparent.black.16}"
      17: "{transparent.white.17}"
      17-inverse: "{transparent.black.17}"
      18: "{transparent.white.18}"
      18-inverse: "{transparent.black.18}"
      19: "{transparent.white.19}"
      19-inverse: "{transparent.black.19}"
      2: "{transparent.white.2}"
      2-inverse: "{transparent.black.2}"
      20: "{transparent.white.20}"
      20-inverse: "{transparent.black.20}"
      25: "{transparent.white.25}"
      25-inverse: "{transparent.black.25}"
      3: "{transparent.white.3}"
      3-inverse: "{transparent.black.3}"
      30: "{transparent.white.30}"
      30-inverse: "{transparent.black.30}"
      35: "{transparent.white.35}"
      35-inverse: "{transparent.black.35}"
      4: "{transparent.white.4}"
      4-inverse: "{transparent.black.4}"
      40: "{transparent.white.40}"
      40-inverse: "{transparent.black.40}"
      45: "{transparent.white.45}"
      45-inverse: "{transparent.black.45}"
      5: "{transparent.white.5}"
      5-inverse: "{transparent.black.6}"
      50: "{transparent.white.50}"
      50-inverse: "{transparent.black.50}"
      6: "{transparent.white.6}"
      6-inverse: "{transparent.black.6}"
      60: "{transparent.white.60}"
      60-inverse: "{transparent.black.60}"
      70: "{transparent.white.70}"
      70-inverse: "{transparent.black.70}"
      8: "{transparent.white.8}"
      8-inverse: "{transparent.black.8}"
      80: "{transparent.white.80}"
      80-inverse: "{transparent.black.80}"
      90: "{transparent.white.90}"
      90-inverse: "{transparent.black.90}"
    app: {}                      # app colors; every name needs a dark value
  dark:
    background:
      color:
        blue: "{palette.blue.600}"
        brand: "{color.dark.brand.normal}"
        cyan: "{palette.cyan.600}"
        emerald: "{palette.emerald.600}"
        fuchsia: "{palette.fuchsia.600}"
        gray: "{palette.gray.500}"
        indigo: "{palette.indigo.600}"
        lime: "{palette.lime.600}"
        negative: "{palette.red.600}"
        orange: "{palette.orange.600}"
        pink: "{palette.pink.600}"
        positive: "{palette.green.600}"
        purple: "{palette.purple.600}"
        rose: "{palette.rose.600}"
        sky: "{palette.sky.600}"
        teal: "{palette.teal.600}"
        violet: "{palette.violet.600}"
        warning: "{palette.amber.500}"
        yellow: "{palette.yellow.600}"
      control:
        input: "{palette.gray.900}"
        input-disabled: "{transparent.white.3}"
        input-outlined: "{palette.gray.900}"
        input-shaded: "{transparent.white.5}"
        popover: "{palette.gray.800}"
        popover-inverse: "{transparent.white.100}"
        progress: "{color.dark.transparent.10-inverse}"
        skeleton-loading-1: "{transparent.white.7}"
        skeloton-loading-2: "{transparent.white.12}"
        tab: "{transparent.white.8}"
        tooltip: "{palette.gray.800}"
      default:
        normal: "{palette.gray.900}"
        normal-inverse: "{transparent.white.100}"
        surface: "#0D131F"
        surface-inverse: "#F5F6F7"
        surface-light: "#0A0F1A"
        surface-light-inverse: "#F8F9FA"
        surface-strong: "#0E1521"
        surface-strong-inverse: "#F0F1F2"
      muted:
        blue: "{palette.blue.900}"
        brand: "{palette.brand.900}"
        cyan: "{palette.cyan.900}"
        emerald: "{palette.emerald.900}"
        fuchsia: "{palette.fuchsia.900}"
        gray: "{palette.gray.700}"
        indigo: "{palette.indigo.900}"
        lime: "{palette.lime.900}"
        negative: "{palette.red.900}"
        orange: "{palette.orange.900}"
        pink: "{palette.pink.900}"
        positive: "{palette.green.900}"
        purple: "{palette.purple.900}"
        rose: "{palette.rose.900}"
        sky: "{palette.sky.900}"
        teal: "{palette.teal.900}"
        violet: "{palette.violet.900}"
        warning: "{palette.amber.900}"
        yellow: "{palette.yellow.900}"
      subtle:
        blue: "{palette.blue.950}"
        brand: "{palette.blue.950}"
        cyan: "{palette.cyan.950}"
        emerald: "{palette.emerald.950}"
        fuchsia: "{palette.fuchsia.950}"
        gray: "{palette.gray.800}"
        indigo: "{palette.indigo.950}"
        lime: "{palette.lime.950}"
        negative: "{palette.red.950}"
        orange: "{palette.orange.950}"
        pink: "{palette.pink.950}"
        positive: "{palette.green.950}"
        purple: "{palette.purple.950}"
        rose: "{palette.rose.950}"
        sky: "{palette.sky.950}"
        teal: "{palette.teal.950}"
        violet: "{palette.violet.950}"
        warning: "{palette.amber.950}"
        yellow: "{palette.yellow.950}"
    border:
      color:
        black: "{palette.gray.100}"
        blue: "{palette.blue.400}"
        brand: "{palette.brand.400}"
        cyan: "{palette.cyan.400}"
        emerald: "{palette.emerald.400}"
        fuchsia: "{palette.fuchsia.400}"
        gray: "{palette.gray.400}"
        indigo: "{palette.indigo.400}"
        lime: "{palette.lime.400}"
        negative: "{palette.red.400}"
        orange: "{palette.orange.400}"
        pink: "{palette.pink.400}"
        positive: "{palette.green.400}"
        purple: "{palette.purple.400}"
        rose: "{palette.rose.400}"
        sky: "{palette.sky.400}"
        teal: "{palette.teal.400}"
        violet: "{palette.violet.400}"
        warning: "{palette.amber.400}"
        white: "{palette.gray.900}"
        yellow: "{palette.yellow.400}"
      control:
        destructive: "{transparent.white.4}"
        shaded: "{transparent.white.4}"
        shaded-on-color: "{transparent.white.4}"
        solid: "{transparent.white.8}"
        solid-on-color: "{transparent.white.8}"
      default:
        active: "{transparent.white.30}"
        contrast: "{transparent.white.20}"
        hover: "{transparent.white.20}"
        inverse: "{transparent.black.10}"
        normal: "{transparent.white.10}"
        on-color: "{transparent.white.15}"
      muted:
        blue: "{palette.blue.700}"
        brand: "{palette.brand.700}"
        cyan: "{palette.cyan.700}"
        emerald: "{palette.emerald.700}"
        fuchsia: "{palette.fuchsia.700}"
        gray: "{palette.gray.500}"
        indigo: "{palette.indigo.600}"
        lime: "{palette.lime.700}"
        negative: "{palette.red.700}"
        orange: "{palette.orange.700}"
        pink: "{palette.pink.700}"
        positive: "{palette.green.700}"
        purple: "{palette.purple.700}"
        rose: "{palette.rose.700}"
        sky: "{palette.sky.700}"
        teal: "{palette.teal.700}"
        violet: "{palette.violet.700}"
        warning: "{palette.amber.700}"
        yellow: "{palette.yellow.700}"
      subtle:
        blue: "{palette.blue.800}"
        brand: "{palette.brand.800}"
        cyan: "{palette.cyan.800}"
        emerald: "{palette.emerald.800}"
        fuchsia: "{palette.fuchsia.800}"
        gray: "{palette.gray.900}"
        indigo: "{palette.indigo.800}"
        lime: "{palette.lime.800}"
        negative: "{palette.red.800}"
        orange: "{palette.orange.800}"
        pink: "{palette.pink.800}"
        positive: "{palette.green.800}"
        purple: "{palette.purple.800}"
        rose: "{palette.rose.800}"
        sky: "{palette.sky.800}"
        teal: "{palette.teal.800}"
        violet: "{palette.violet.800}"
        warning: "{palette.amber.800}"
        yellow: "{palette.yellow.800}"
    brand:
      active: "{palette.brand.800}"
      hover: "{palette.brand.700}"
      icon: "{palette.brand.500}"
      normal: "{palette.brand.600}"
      text: "{palette.brand.500}"
    button:
      destructive:
        active: "{palette.red.900}"
        hover: "{palette.red.800}"
        normal: "{palette.red.700}"
      filled:
        active: "{palette.blue.200}"
        hover: "{palette.blue.100}"
        normal: "{palette.blue.50}"
      primary:
        active: "{color.dark.brand.active}"
        hover: "{color.dark.brand.hover}"
        normal: "{color.dark.brand.normal}"
      secondary:
        active: "{transparent.white.8}"
        hover: "{transparent.white.4}"
      shaded:
        active: "{transparent.white.14}"
        hover: "{transparent.white.12}"
        normal: "{transparent.white.10}"
    icon:
      color:
        blue: "{palette.blue.400}"
        brand: "{palette.brand.400}"
        cyan: "{palette.cyan.400}"
        emerald: "{palette.emerald.400}"
        fuchsia: "{palette.fuchsia.400}"
        gray: "{palette.gray.400}"
        indigo: "{palette.indigo.400}"
        lime: "{palette.lime.400}"
        negative: "{palette.red.400}"
        negative-on-color: "{color.dark.icon.default.primary-on-color}"
        orange: "{palette.orange.400}"
        pink: "{palette.pink.400}"
        positive: "{palette.green.400}"
        purple: "{palette.purple.400}"
        rose: "{palette.rose.400}"
        sky: "{palette.sky.400}"
        teal: "{palette.teal.400}"
        violet: "{palette.violet.400}"
        warning: "{palette.amber.400}"
        yellow: "{palette.yellow.400}"
      default:
        primary: "{transparent.white.100}"
        primary-inverse: "{palette.gray.800}"
        primary-on-color: "{transparent.white.90}"
        secondary: "{transparent.white.60}"
        tertiary: "{transparent.white.25}"
      on-color:
        amber: "{transparent.white.100}"
        blue: "{transparent.white.100}"
        brand: "{transparent.white.100}"
        cyan: "{transparent.white.100}"
        emerald: "{transparent.white.100}"
        fuchsia: "{transparent.white.100}"
        gray: "{transparent.white.100}"
        green: "{transparent.white.100}"
        indigo: "{transparent.white.100}"
        lime: "{transparent.white.100}"
        orange: "{transparent.white.100}"
        pink: "{transparent.white.100}"
        purple: "{transparent.white.100}"
        red: "{transparent.white.100}"
        rose: "{transparent.white.100}"
        sky: "{transparent.white.100}"
        teal: "{transparent.white.100}"
        violet: "{transparent.white.100}"
        yellow: "{transparent.white.100}"
    misc:
      highlight: "{palette.blue.900}"
      rating-emoji-parts: "{transparent.white.40}"
      scrollbar: "{transparent.white.20}"
      slider-disabled: "{palette.gray.500}"
    shadow:
      primary: "{transparent.black.45}"
      secondary: "{transparent.black.35}"
    state:
      hover: "{transparent.white.4}"
      hover-destructive: "{transparent.white.6}"
      hover-light: "{transparent.white.2}"
      hover-reverse: "{transparent.black.4}"
      hover-reverse-light: "{transparent.black.2}"
      hover-reverse-strong: "{transparent.black.6}"
      hover-strong: "{transparent.white.6}"
      press: "{transparent.white.6}"
      press-destructive: "{transparent.white.10}"
      press-light: "{transparent.white.4}"
      press-reverse: "{transparent.black.6}"
      press-reverse-light: "{transparent.black.4}"
      press-reverse-strong: "{transparent.black.8}"
      press-strong: "{transparent.white.8}"
    text:
      color:
        blue: "{palette.blue.400}"
        brand: "{palette.brand.400}"
        cyan: "{palette.cyan.400}"
        emerald: "{palette.emerald.400}"
        fuchsia: "{palette.fuchsia.400}"
        indigo: "{palette.indigo.400}"
        lime: "{palette.lime.400}"
        negative: "{palette.red.400}"
        negative-on-color: "{color.dark.text.default.primary-on-color}"
        orange: "{palette.orange.400}"
        pink: "{palette.pink.400}"
        positive: "{palette.green.400}"
        purple: "{palette.purple.400}"
        rose: "{palette.rose.400}"
        sky: "{palette.sky.400}"
        teal: "{palette.teal.400}"
        violet: "{palette.violet.400}"
        warning: "{palette.amber.400}"
        yellow: "{palette.yellow.400}"
      default:
        primary: "{transparent.white.100}"
        primary-inverse: "{transparent.black.80}"
        primary-on-color: "{transparent.white.100}"
        secondary: "{transparent.white.60}"
        secondary-inverse: "{transparent.black.50}"
        tertiary: "{transparent.white.25}"
        tertiary-inverse: "{transparent.black.25}"
      on-color:
        amber: "{transparent.white.100}"
        blue: "{transparent.white.100}"
        brand: "{transparent.white.100}"
        cyan: "{transparent.white.100}"
        emerald: "{transparent.white.100}"
        fuchsia: "{transparent.white.100}"
        gray: "{transparent.white.100}"
        green: "{transparent.white.100}"
        indigo: "{transparent.white.100}"
        lime: "{transparent.white.100}"
        orange: "{transparent.white.100}"
        pink: "{transparent.white.100}"
        purple: "{transparent.white.100}"
        red: "{transparent.white.100}"
        rose: "{transparent.white.100}"
        sky: "{transparent.white.100}"
        teal: "{transparent.white.100}"
        violet: "{transparent.white.100}"
        yellow: "{transparent.white.100}"
    transparent:
      0: "{transparent.black.0}"
      0-inverse: "{transparent.white.0}"
      1: "{transparent.black.1}"
      1-inverse: "{transparent.white.1}"
      10: "{transparent.black.10}"
      10-inverse: "{transparent.white.10}"
      100: "{transparent.black.100}"
      100-inverse: "{transparent.white.100}"
      12: "{transparent.black.12}"
      12-inverse: "{transparent.white.12}"
      15: "{transparent.black.15}"
      15-inverse: "{transparent.white.15}"
      16: "{transparent.black.16}"
      16-inverse: "{transparent.white.16}"
      17: "{transparent.black.17}"
      17-inverse: "{transparent.white.17}"
      18: "{transparent.black.18}"
      18-inverse: "{transparent.white.18}"
      19: "{transparent.black.19}"
      19-inverse: "{transparent.white.19}"
      2: "{transparent.black.2}"
      2-inverse: "{transparent.white.2}"
      20: "{transparent.black.20}"
      20-inverse: "{transparent.white.20}"
      25: "{transparent.black.25}"
      25-inverse: "{transparent.white.25}"
      3: "{transparent.black.3}"
      3-inverse: "{transparent.white.3}"
      30: "{transparent.black.30}"
      30-inverse: "{transparent.white.30}"
      35: "{transparent.black.35}"
      35-inverse: "{transparent.white.35}"
      4: "{transparent.black.4}"
      4-inverse: "{transparent.white.4}"
      40: "{transparent.black.40}"
      40-inverse: "{transparent.white.40}"
      45: "{transparent.black.45}"
      45-inverse: "{transparent.white.45}"
      5: "{transparent.black.5}"
      5-inverse: "{transparent.white.5}"
      50: "{transparent.black.50}"
      50-inverse: "{transparent.white.50}"
      6: "{transparent.black.6}"
      6-inverse: "{transparent.white.6}"
      60: "{transparent.black.60}"
      60-inverse: "{transparent.white.60}"
      70: "{transparent.black.70}"
      70-inverse: "{transparent.white.70}"
      8: "{transparent.black.8}"
      8-inverse: "{transparent.white.8}"
      80: "{transparent.black.80}"
      80-inverse: "{transparent.white.80}"
      90: "{transparent.black.90}"
      90-inverse: "{transparent.white.90}"
    app: {}
  highContrastLight:              # overlay on light: the focus ring at 3:1
    border:
      subtle:
        blue: "{palette.blue.600}"
  highContrastDark:               # overlay on dark: the focus ring at 3:1
    border:
      subtle:
        blue: "{palette.blue.400}"

typography:
  fonts:                         # font key: physical family plus its own tuning
    inter:       { family: "Google/Inter" }
    geist:       { family: "Google/Geist" }
    geist-mono:  { family: "Google/Geist Mono" }
    roboto-mono: { family: "Google/Roboto Mono" }
    kanit:       { family: "Google/Kanit" }

  families:                      # per locale tag: type to font key
    default:
      header: inter
      paragraph: inter
      body: inter
      table: inter                # table reads body's metrics; the family is its own
      number: { font: geist, mono: geist-mono }
      code: roboto-mono
      mono: roboto-mono          # theme-wide mono for types without their own
    th:                          # Thai prose; number and code keep their Latin fonts
      header: kanit
      paragraph: kanit
      body: kanit
      table: kanit

  scaleByWindowSize: { watch: 0, mobile: 0, tablet: 0.5, desktop: 1, big-desktop: 2 }

  types:
    header:
      weight: 600
      sizes:
        s56: { spaceHeight: 16, letterSpacing: "-2.4%" }
        s36: { spaceHeight: 12, letterSpacing: "-2%" }
        s24: { spaceHeight: 10, letterSpacing: "-1.4%" }
        s20: { spaceHeight: 8,  letterSpacing: "-1.2%" }
        s18: { spaceHeight: 6,  letterSpacing: "-1%" }
        s14: { spaceHeight: 6,  letterSpacing: "0.6%" }
        s12: { spaceHeight: 8,  letterSpacing: "1.8%" }
    paragraph:
      weight: 400
      sizes:
        s20: { spaceHeight: 12, letterSpacing: "-1%" }
        s18: { spaceHeight: 12, letterSpacing: "-1%" }
        s16: { spaceHeight: 10, letterSpacing: "0%" }
        s14: { spaceHeight: 10, letterSpacing: "0.2%" }
    body:
      weight: 400
      sizes:
        s18: { spaceHeight: 10, letterSpacing: "-1%" }
        s16: { spaceHeight: 8,  letterSpacing: "-1%" }
        s14: { spaceHeight: 10, letterSpacing: "-0.6%" }
        s12: { spaceHeight: 4,  letterSpacing: "0.5%" }
        s10: { spaceHeight: 6,  letterSpacing: "0.8%" }
    number:
      weight: 600
      sizes:
        s36: { spaceHeight: 12 }
        s24: { spaceHeight: 8 }
        s18: { spaceHeight: 6 }
        s16: { spaceHeight: 8 }
        s14: { spaceHeight: 10 }
        s12: { spaceHeight: 4 }
        s10: { spaceHeight: 6 }
    code:
      weight: 400
      sizes:
        s18: { spaceHeight: 6 }
        s16: { spaceHeight: 8 }
        s14: { spaceHeight: 10 }
        s12: { spaceHeight: 4 }

animation:
  duration:
    default: fast            # the level animation.defaultStyle takes
    micro: 30                # milliseconds
    veryFast: 75
    fast: 125
    normal: 200
    slow: 300
    verySlow: 400
  reverseDuration: 64%       # reverse = forward x 64%: fast 125 ms gives 80 ms
  transition:                # a page transition type for each window size
    watch: platform          # platform: Flutter's own page motion for the platform
    mobile: platform
    tablet: platform
    desktop: platform
    big-desktop: platform
  curve:                     # a Flutter Curves name, or "cubic(a, b, c, d)" as Figma and CSS write it
    standard: easeInOutSine  # forward and reverse of every level
    enter: easeOut           # forward of animation.appear
    exit: easeIn             # reverse of animation.appear
  presence: sizeAndFade      # the Show widget's transition when an instance names none
  swap: crossFade            # the Swap widget's transition when an instance names none

opacity:
  disabled: 0.5              # a disabled component's opacity, from 0 to 1
  scrim: 0.5                 # a modal layout's background scrim, from 0 to 1

border:                      # border widths in logical pixels, the Figma Border collection
  sm: 0.5
  md: 1                      # the usual width
  lg: 1.5

shadow:                      # Figma shadow/<n>: each level's layers in the Figma effects order
  "1":
    - {x: 0, y: 1, blur: 2, spread: 0, color: "{color.shadow.secondary}"}
    - {x: 0, y: 0, blur: 1, spread: 0, color: "{color.shadow.primary}"}
  "2":
    - {x: 0, y: 4, blur: 8, spread: 0, color: "{color.shadow.secondary}"}
    - {x: 0, y: 0, blur: 1, spread: 0, color: "{color.shadow.primary}"}
  "3":
    - {x: 0, y: 8, blur: 16, spread: 0, color: "{color.shadow.secondary}"}
    - {x: 0, y: 0, blur: 1, spread: 0, color: "{color.shadow.primary}"}
  "4":
    - {x: 0, y: 12, blur: 24, spread: 0, color: "{color.shadow.secondary}"}
    - {x: 0, y: 0, blur: 1, spread: 0, color: "{color.shadow.primary}"}
  "5":
    - {x: 0, y: 24, blur: 32, spread: 0, color: "{color.shadow.secondary}"}
    - {x: 0, y: 0, blur: 1, spread: 0, color: "{color.shadow.primary}"}
  "6":
    - {x: 0, y: 40, blur: 64, spread: 0, color: "{color.shadow.secondary}"}
    - {x: 0, y: 0, blur: 1, spread: 0, color: "{color.shadow.primary}"}

blur:                        # Figma blur/<n>: a background blur radius; sigma is radius / 2
  "1": 4
  "2": 8
  "3": 16
  "4": 24
  "5": 40
  "6": 80

system:                      # the look of the status bar and the navigation bar
  light:
    statusBarIcons: auto     # auto, light, or dark; auto picks against the fill under the bar
    statusBarColor: "#00000000"            # transparent: the page paints edge to edge
    statusBarContrast: false               # Android 10+: no scrim behind a transparent status bar
    navigationBarIcons: auto
    navigationBarColor: "#00000000"
    navigationBarDividerColor: "#00000000"
    navigationBarContrast: true            # Android 10+: the scrim behind the three-button bar
    appSwitcherColor: "{color.light.background.default.normal}"   # the page background
  dark:
    statusBarIcons: auto
    statusBarColor: "#00000000"
    statusBarContrast: false
    navigationBarIcons: auto
    navigationBarColor: "#00000000"
    navigationBarDividerColor: "#00000000"
    navigationBarContrast: true
    appSwitcherColor: "{color.dark.background.default.normal}"
  highContrastLight: {}      # partial overlays on light and dark, as in color
  highContrastDark: {}

focus:                       # the focus ring's level 0, the Figma FocusBorder look
  light:
    outside:                 # every interaction the user does not type into
      color: "{color.light.border.subtle.blue}"
      width: 3
      gap: 2
    inside:                  # form components the user types into; no gap, it never applies inward
      color: "{color.light.border.default.normal}"
      width:
        hovered: 3
        focused: 2
  dark:
    outside:
      color: "{color.dark.border.subtle.blue}"
      width: 3
      gap: 2
    inside:
      color: "{color.dark.border.default.normal}"
      width:
        hovered: 3
        focused: 2
  highContrastLight: {}      # partial overlays on light and dark, as in color
  highContrastDark: {}

component:                   # the theme's widget sizes
  default-size: medium
  caret:
    side: { extra-tiny: 8, tiny: 10, small: 14, medium: 16, large: 20, huge: 24, extra-huge: 32 }
  spinner:
    side: { extra-tiny: 8, tiny: 16, small: 24, medium: 40, large: 48, extra-huge: 96 }
    stroke: { extra-tiny: 1, tiny: 2, small: 2, medium: 3, large: 4, extra-huge: 5 }
    inset: { extra-tiny: 0, tiny: 2, small: 4, medium: 4, large: 4, extra-huge: 4 }
    pie-outline: { extra-tiny: 1, tiny: 1, small: 1, medium: 2, large: 2, extra-huge: 3 }
    pie-segment: { extra-tiny: 6, tiny: 8, small: 12, medium: 24, large: 32, extra-huge: 76 }
    glyph: { extra-tiny: 8, tiny: 16, small: 24, medium: 20, large: 24, extra-huge: 24 }
    label-gap: { extra-tiny: 4, tiny: 0, small: 0, medium: 0, large: 2, extra-huge: 4 }
  skeleton:
    shimmer-duration: 1250   # milliseconds one shimmer sweep takes
    shimmer-band: 80%        # the share of the sweep the dark band of the shimmer covers
  text-skeleton:
    row-height: { s10: 16, s12: 16, s14: 24, s16: 24, s18: 28, s20: 34, s24: 48, s36: 48, s56: 72 }
  progress-bar:
    thickness: { small: 2, medium: 8, large: 24 }
    radius: { small: 0, medium: 6, large: 8 }
  indeterminate-progress-bar:
    cycle: 1800              # milliseconds one cycle of the two moving segments takes
  buffering-bar:
    cycle: 400               # milliseconds the stripes take to move one stripe period

illustrations:               # the svg files a theme names, and the role colors they paint in
  files: {}                  # empty: a theme adds each illustration name; a value is a path, or a { light, dark } pair
  roles:
    ink: "{color.text.default.primary}"
    accent: "{color.brand.normal}"
    fill: "{color.background.default.surface}"

extensions: {}
""";
