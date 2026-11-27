# Display

## Icon and logo

**When to use and not:** Draw one Figma mono glyph by its name in the regular, light, or fill weight; not for a flag or a
Thai bank logo (draw those with `StratumArtworkImage`, never with `Icon`: a font glyph holds one color), nor for a
brand or payment mark, a glyph looked up by a name string at run time, or the Figma Icon component (the glyph in a
sized and styled badge), none of which ship yet.

**Short example:** `Icon(StratumIcons.bell, semanticLabel: 'Notifications')` draws Bell in the regular weight;
`StratumArtworkImage(StratumCircleFlags.thailand, semanticLabel: 'Thailand')` draws the Thailand circle flag.

**Key props:** `StratumIcons.<name>` is a `const IconData`; pass it to Flutter's `Icon`. For a flag or logo, pass
a `StratumArtwork` constant to `StratumArtworkImage(artwork, size:, semanticLabel:)`.

- **`StratumIcons`** — one static constant per Figma glyph set and weight: the set name in lowerCamelCase for the
  regular weight (`StratumIcons.bell`, `StratumIcons.xSquare`), then `Light` or `Fill` appended for the other two
  (`StratumIcons.bellLight`, `StratumIcons.bellFill`). A name the set does not hold fails the build. A release build
  carries only the glyphs your code names, so name each glyph as a constant, never by a string. Material is still
  imported as before; only the Material glyphs the package drew are gone.
- **`StratumCircleFlags`, `StratumRectangleFlags`, `StratumBankLogos`** — one static `const StratumArtwork` per flag
  shape and per Thai bank logo, named from the Figma file name in lowerCamelCase (`StratumCircleFlags.thailand`,
  `StratumRectangleFlags.unitedKingdom`, `StratumBankLogos.kbank`). A name a set does not hold fails the build, and a
  release build carries only the constants your code names. `StratumArtworkImage` draws them.
- **Find by code** — `StratumCircleFlags.byCode('th')` and `StratumRectangleFlags.byCode('TH')` return the flag of an
  ISO 3166-1 alpha-2 code in any letter case (`'EU'` and `'GB-ENG'` name `europe` and `england`);
  `StratumBankLogos.byCode('004')` takes the exact three-digit string, so `'4'` finds nothing. A code that names
  nothing, or holds a space, returns null and you pick the fallback (`StratumBankLogos.none` for a bank). `earth` has no
  code, so only its name places it. A release build keeps every member that holds a code once any `byCode` is called (`earth` and `none` drop out); name the
  constants instead when you need only a few.
- **List a set** — `StratumCircleFlags.all`, `StratumRectangleFlags.all` (the same 252 flags in each shape), and
  `StratumBankLogos.all` (every bank but the `none` fallback) are `const` lists for a picker.
- **`StratumArtwork`** — the value one constant holds: `name`, `code` (a country code, or the three-digit Bank of
  Thailand bank code; null for `StratumCircleFlags.earth` and `StratumBankLogos.none`), `thaiName`, `englishName`, and
  the compiled vector `data`. `artwork.displayName(locale)` returns the Thai name under a Thai locale (any script or
  country) and the English name under any other, so a picker row needs no name list of your own.
- **`StratumArtworkImage`** — draws one `StratumArtwork` in its own colors, a flag with its 10 % black ring or border
  and a bank logo on its own tile. `size` is the side in logical pixels and defaults to 24 (`StratumArtworkImage.defaultSize`); the text scale never
  resizes it. It reads no `IconTheme` and no theme color, so a nearer icon color, size, or opacity changes nothing,
  and it never mirrors under right-to-left text. `semanticLabel` makes it an image for a screen reader (pass
  `artwork.englishName` or `artwork.thaiName` for the built-in name); with none it is silent, so a picker row reads
  its own text alone. For a look of your own, put your own widget in its place.
- **Default look** — under the Stratum theme, a glyph that sets no color or size draws at 24 px in the theme's primary
  icon color (`icon.default.primary`), and the text scale never resizes it. A color or size set on the `Icon`, or on a
  nearer `IconTheme`, wins.
- **Right-to-left** — a glyph on the mirror list (every set whose name holds the word `left` or `right`, such as
  `StratumIcons.arrowLeft`) flips under right-to-left text; every other glyph draws the same in both directions.
- **Screen reader** — a glyph says its `semanticLabel` when you pass one and nothing otherwise; a glyph with no label
  inside a labeled control adds nothing to what the control reads.
- **The package's own components** — the toast kinds (`StratumIcons.checkCircle`, `.info`, `.warning`,
  `.warningCircle`) and the close buttons of the toast, modal layout, and page layout (`StratumIcons.x`) draw these
  glyphs; a look you pass to the toast host draws your own.

**Variants:** Regular, light, and fill weights.

**Slots:** —

**Responsive props:** —

**Accessibility:** Silent unless the caller passes `semanticLabel`, for a glyph and for `StratumArtworkImage`; the
control that holds one sets its tap target and role.

**Related:** Toast, modal layout, and page layout draw these glyphs for their kinds and close buttons.

**Catalog path:** Display / Icons & Logos / Icons, Country flags, and Payment

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumAvatar` (Avatar): planned
- `StratumAvatarGroup` (Avatar group): planned
- `StratumBadgeAndTag` (Badge and tag): planned
- `StratumChartAndGraph` (Chart and graph): planned
- `StratumCodeSnippet` (Code snippet): planned
- `StratumDivider` (Divider): planned
- `StratumFile` (File): planned
- `StratumIllustration` (Illustration): planned
- `StratumImageAndVideoPlaceholder` (Image and video placeholder): planned
- `StratumShortcut` (Shortcut): planned
- `StratumStep` (Step): planned
- `StratumTable` (Table): planned
