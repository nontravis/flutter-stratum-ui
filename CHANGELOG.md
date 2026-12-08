# Changelog

## Unreleased

- Breaking: `StratumRemoteThemeErrorCode.unsafeIllustration` is renamed `unsafeSvg` (catalog code `unsafe_svg`).
- Breaking: a remote theme zip's SVG files are capped at 128 KiB each, down from 1 MiB.
- Breaking: a remote theme zip's `assets:` slot SVG files (`splash-screen`, `loading`) now pass the same install rules
  as illustration files; a file that breaks one fails the install with `unsafe_svg`. A slot SVG holding `<style>`,
  `<image>`, or `<script>` is now refused.
- `showModalLayout` gains `dismissOnDrag` and `dismissOnTapOutside`, both default `true`.
- `StratumDisabled` gains `grayscale`: true draws a disabled subtree in gray as well as faded; null follows the theme.
- The theme schema moves to v2.6 and adds `component.disabled-grayscale` (default `false`) to gray every disabled
  component app-wide.
- A disabled component nested in another disabled one now fades once instead of twice.
- A disabled link draws its normal look in gray, faded; a disabled `LinkifiedText` grays only its links.
- A disabled accordion or accordion group fades as one, with no per-part disabled look.
- Breaking: `StratumLinkTextStyle.disabledColor` is removed; to fade a link without the gray, disable it through a
  wrapping `StratumDisabled(grayscale: false)` instead of its own `disabled`.
