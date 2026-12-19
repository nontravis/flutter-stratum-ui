# Inspect the glyphs a release build ships

A release build must carry only the glyphs the app names or a package component it uses draws. This inspection counts
the glyphs of each of the seven icon fonts in web release builds of the probe app
`apps/test_app/lib/icons_release_probe.dart`, one build per probe.

## Fonts

`PhosphorThin`, `PhosphorLight`, `PhosphorRegular`, `PhosphorBold`, `PhosphorFill`, `PhosphorDuotone`, and
`PhosphorDuotoneBack`. A duotone glyph is a pair: the same codepoint in `PhosphorDuotone` (front) and
`PhosphorDuotoneBack` (back).

## Steps

Run each build from `apps/test_app/`, one probe at a time, each redirected to a log (a build takes 5 to 8 minutes):

    flutter build web --release -t lib/icons_release_probe.dart --dart-define=PROBE=<probe> > build.log 2>&1

with `<probe>` one of `names`, `component`, `media`, `duotone`, `frontonly`. Count the glyphs after each build, from
`tools/icons/`:

    dart run bin/count_glyphs.dart ../../../apps/test_app/build/web/assets/packages/flutter_stratum_ui/assets/fonts/icons/*

Each output line is `<glyph count>` then the font path. A build holds one probe and `build/` is overwritten by the next.

## Count rule

- Every font holds one empty anchor glyph that the package always names (through `StratumThemeApplication`), so Flutter
  never sees a font with no named glyph. A subset font keeps the named glyphs, the anchor, `.notdef`, and the space the
  web adds to measure the font height: count = named glyphs + 3. A weight with no named glyph keeps 3.
- A full font holds 1539 glyphs: `.notdef`, space, 1,530 sets, 6 empty fillers at the reserved codepoints of the
  removed sets, and the anchor. A full count (1539) means the font shipped whole.
- The subsetting holds only for an app that builds `StratumThemeApplication`: it names the anchors. An app that skips
  it ships each weight it names no glyph of whole, 1539 glyphs, until flutter/flutter#191733 is fixed.

## What each probe must show

- `names` (edge case: one weight of a glyph alone): the probe places `star` (Regular), `heart` (Light), and `bell`
  (Fill). Each of those three weights is 4 (1 + 3); the other four weights are 3.
- `component` (a component and no named glyph): the probe shows one toast and names no glyph. The toast draws 5 Regular
  glyphs, so Regular is 8 (5 + 3); every other weight is 3.
- `media` (components of two weights): the probe shows one `StratumImage` with `onRemove` and one `StratumVideo`. The
  close button draws one Regular glyph (`x`), the empty Image and Video draw two Fill glyphs (`PhosphorIconsFill.image`,
  `PhosphorIconsFill.filmStrip`). Regular is 4 (1 + 3), Fill is 5 (2 + 3); every other weight is 3.
- `duotone` (a duotone glyph): the probe places `PhosphorIconsDuotone.bell` alone. Both `PhosphorDuotone` and
  `PhosphorDuotoneBack` are 4 (1 + 3), and the five mono weights are 3.
- `frontonly` (a front-only duotone glyph): the probe places `PhosphorIconsDuotone.wifiNone` alone. Its back layer is
  an empty glyph at the same codepoint, so both duotone fonts are 4 and the five mono weights are 3.

`test/count_glyphs_test.dart` proves the subset rule for the named glyphs alone (named + `.notdef` + space) on each of
the seven built fonts with the `font-subset` tool the build runs; the release adds the anchor.

## Results

Recorded on web release builds of `apps/test_app` (glyph count per font):

| Font | names | component | media | duotone | frontonly |
|---|---|---|---|---|---|
| PhosphorThin | 3 | 3 | 3 | 3 | 3 |
| PhosphorLight | 4 | 3 | 3 | 3 | 3 |
| PhosphorRegular | 4 | 8 | 4 | 3 | 3 |
| PhosphorBold | 3 | 3 | 3 | 3 | 3 |
| PhosphorFill | 4 | 3 | 5 | 3 | 3 |
| PhosphorDuotone | 3 | 3 | 3 | 4 | 4 |
| PhosphorDuotoneBack | 3 | 3 | 3 | 4 | 4 |

Every count matches its expectation: every font is subset, a weight the app names no glyph of keeps only the anchor,
`.notdef`, and space, and a named duotone glyph appears in both duotone fonts.
