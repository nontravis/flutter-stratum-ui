# Display (CO-04)

## Icon and logo

**When to use and not:** Draw one Figma mono glyph by its name in the regular, light, or fill weight; not for a logo,
flag, payment, bank, or brand mark, a glyph looked up by a name string at run time, or the Figma Icon component (the
glyph in a sized and styled badge), none of which ship yet.

**Short example:** `Icon(StratumIcons.bell, semanticLabel: 'Notifications')` draws Bell in the regular weight.

**Key props:** `StratumIcons.<name>` is a `const IconData`; pass it to Flutter's `Icon`.

- **`StratumIcons`** — one static constant per Figma glyph set and weight: the set name in lowerCamelCase for the
  regular weight (`StratumIcons.bell`, `StratumIcons.xSquare`), then `Light` or `Fill` appended for the other two
  (`StratumIcons.bellLight`, `StratumIcons.bellFill`). A name the set does not hold fails the build. A release build
  carries only the glyphs your code names, so name each glyph as a constant, never by a string. Material is still
  imported as before; only the Material glyphs the package drew are gone.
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

**Accessibility:** Silent unless the caller passes `semanticLabel`; the control that holds a glyph sets its tap
target and role.

**Related:** Toast, modal layout, and page layout draw these glyphs for their kinds and close buttons.

**Catalog path:** Display / Icons

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- CO-04-01 Avatar: planned (stratum-display-base)
- CO-04-02 Avatar group: planned (stratum-display-composite)
- CO-04-03 Badge and tag: planned (stratum-display-base)
- CO-04-04 Chart and graph: planned (stratum-display-composite)
- CO-04-05 Code snippet: planned (stratum-display-composite)
- CO-04-06 Divider: planned (stratum-display-base)
- CO-04-07 File: planned (stratum-display-composite)
- CO-04-09 Illustration: planned (stratum-display-base)
- CO-04-10 Image and video placeholder: planned (stratum-display-composite)
- CO-04-11 Shortcut: planned (stratum-display-base)
- CO-04-12 Step: planned (stratum-display-composite)
- CO-04-13 Table: planned (stratum-display-composite)
