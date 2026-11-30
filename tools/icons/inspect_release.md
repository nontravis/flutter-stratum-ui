# Inspect the glyphs a release build ships

A release build must carry only the glyphs the app names or a package component it uses draws. This inspection counts
the glyphs of each icon font in a web release build of the probe app `test_app/lib/icons_release_probe.dart`.

## Steps

Run the three builds from `test_app/`, one per probe, each redirected to a log:

    flutter build web --release -t lib/icons_release_probe.dart --dart-define=PROBE=names
    flutter build web --release -t lib/icons_release_probe.dart --dart-define=PROBE=component
    flutter build web --release -t lib/icons_release_probe.dart --dart-define=PROBE=media

Count the glyphs after each build, from `tools/icons/`:

    dart run bin/count_glyphs.dart ../../test_app/build/web/assets/packages/flutter_stratum_ui/assets/fonts/icons/*

Each output line is `<glyph count>` then the font path. A subset font holds the kept glyphs plus the anchor glyph,
`.notdef`, and the space Flutter adds so the web can measure the font height, so a count is the kept glyphs plus 3.
Flutter copies a declared icon font whole when the build records no glyph of it (flutter/flutter#191733); each weight
holds one empty anchor glyph that the package always names, so no weight is copied whole any more. A copied-whole font
shows its full count (1258 in each weight).

## What each probe must show

- `names`: the probe places `star` (Regular), `heartLight` (Light), and `bellFill` (Fill), and uses no package
  component that draws a glyph. Each font is subset to the named glyph, the anchor, `.notdef`, and space: 4.
- `component`: the probe shows one notice and names no glyph. The notice draws 5 Regular glyphs, so Regular is 8 (5,
  the anchor, `.notdef`, space). Light and Fill record only the anchor: 3 each.
- `media`: the probe shows one `StratumImage` with `onRemove` and one `StratumVideo`, and names no glyph. The close
  button draws one Regular glyph (`x`), and the empty Image and Video draw two Fill glyphs (`imageFill`,
  `filmStripFill`). Regular is 4 (1, the anchor, `.notdef`, space), Fill is 5 (2 plus the same 3), Light records only
  the anchor: 3.

Build each probe on its own: a build holds one probe, and `build/` is overwritten by the next.

## Results

| Probe | Font | Glyph count | Expected if subset | Expected if copied whole |
|---|---|---|---|---|
| names | StratumIconsRegular | 4 | 4 | 1258 |
| names | StratumIconsLight | 4 | 4 | 1258 |
| names | StratumIconsFill | 4 | 4 | 1258 |
| component | StratumIconsRegular | 8 | 8 | 1258 |
| component | StratumIconsLight | 3 | 3 | 1258 |
| component | StratumIconsFill | 3 | 3 | 1258 |
| media | StratumIconsRegular | 4 | 4 | 1258 |
| media | StratumIconsLight | 3 | 3 | 1258 |
| media | StratumIconsFill | 5 | 5 | 1258 |

Recorded on a web release build of `test_app`: every weight is subset, and a weight the app names no glyph of keeps
only the anchor, `.notdef`, and space.
