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

## Illustration name

**When to use and not:** Name one illustration by its theme key, for `StratumIllustration` to draw.

**Short example:** `StratumIllustrationName.badGateway` names the standard Bad gateway art;
`StratumIllustrationName('empty-cart')` names your own art set under that key.

**Key props:**

- **`StratumIllustrationName.<name>`** — one `const` per standard Figma illustration, the frame name in lowerCamelCase
  (`.badGateway`, `.pageNotFound`, `.welcome`); its `key` is the kebab-case theme key (`bad-gateway`).
- **`StratumIllustrationName('<key>')`** — a name built from any other kebab-case key a theme sets under
  `illustrations.files`; two names with the same key are equal.

## Illustration

**When to use and not:** Place the art your theme sets for an illustration name, on an empty, error, or success screen;
not for art the package ships (it ships none: your theme names every file under `illustrations.files`), an animated
illustration (use a theme asset slot), or a decorative icon (use `StratumIcons`).

**Short example:** `StratumIllustration(StratumIllustrationName.noConnection, width: 240)` draws the file the active
theme sets at `illustrations.files.no-connection`, 240 px wide with its own ratio.

**Key props:**

- **`name`** — a `StratumIllustrationName`: a standard constant or `StratumIllustrationName('empty-cart')` for your own
  key.
- **`semanticLabel`** — the text a screen reader reads with the art as an image; null (the default) or an empty string
  leaves the art silent and out of the reader's way. Pass it when the art carries meaning, and keep a heading beside it.
- **`width`, `height`** — none draws the art's own size, shrunk to fit a smaller space; one gives that side and the other
  follows the art's ratio; both fit the art inside that box, centered. The ratio never changes.
- **Theme files** — a theme sets `illustrations.files.<key>` to one path or a `light` and `dark` pair; the topmost theme
  layer that sets a key wins whole, and a theme zip's files draw from the zip.
- **One file** — paints its black, `#FF00FF`, and `#00FFFF` in the theme's `illustrations.roles` ink, accent, and fill
  colors for the active color set; every other color paints as drawn.
- **A pair** — draws its `light` file under the light and high-contrast light sets and its `dark` file under the other
  two, every color as drawn.
- **Layout** — it never mirrors under right-to-left text and never scales with the text scale. A high-contrast set's
  first use draws an empty box of the art's size, then the art, with no spinner.
- **Missing art** — a name the active theme sets no file for, or a file that fails to load or parse, draws an empty box
  of `width` by `height` (nothing when no size is given), which screen readers skip. A debug build also reports a
  `FlutterError` that names the missing key and the theme's `illustrations.files`; add that key to the theme to fix it.
  A release build reports nothing and keeps the screen running.

**Variants:** —

**Slots:** —

**Responsive props:** —

**Accessibility:** Not interactive and not in the Tab order. With a `semanticLabel` it reads as an image with that label;
without one it adds no screen-reader node.

**Related:** `StratumIllustrationName` names the art; `StratumThemeAssetView` shows a theme's animated asset slots.

**Catalog path:** Display / Illustration

## Shortcut key

**When to use and not:** Name one hardware key for a shortcut cap to draw: a modifier or a character.

**Short example:** `StratumKey.command()` and `StratumKey.character('K')` name the Command and K keys;
`StratumKey.control(label: 'Ctrl')` shows "Ctrl".

**Key props:**

- **`StratumKey.shift()`, `.control()`, `.option()`, `.command()`** — a modifier; either side of the keyboard matches.
- **`StratumKey.character(String, {logicalKey})`** — a key by its character, case ignored. These spellings name their own
  keys: `Esc` or `Escape`; `Space` or a single space; `↑`, `↓`, `←`, `→`; `Return`, `Enter`, or `↵`; `Backspace` or
  `⌫`. `logicalKey` names the key for any other character. A shifted symbol or a keypad key matches only through
  `logicalKey`, since a key's own label is its unshifted character:
  `StratumKey.character('?', logicalKey: LogicalKeyboardKey.slash)`, or `LogicalKeyboardKey.numpad1` for a keypad
  `1`. An empty character asserts in debug builds.
- **`label`** — every factory takes one; it replaces the cap's visible text and spoken name, and never changes which key
  matches. An empty label asserts in debug builds.
- **`StratumShortcutStyle`** — `button` (a raised cap) or `subtle` (a flat cap).

**Accessibility:** A screen reader reads the key's name in words ("Command", "Escape", "Up arrow"), in English under every
locale; a `label` replaces it.

**Inline in text:** `StratumShortcut`, `StratumShortcutGroup`, and `StratumLargeShortcut` each sit in a `WidgetSpan` of
`Text.rich` as is: the paragraph scales the whole cap, depth included, with the text scale once, and the cap adds none.

## Shortcut

**When to use and not:** Show one keyboard key as a key cap, beside a menu item or tooltip, or in your own key layout;
not two or more keys that read as one combination or a key on a dark surface (use `StratumShortcutGroup`),
nor the shortcut a screen mainly teaches (use `StratumLargeShortcut`). It never binds or runs the shortcut:
the app's own `Shortcuts` and `Actions` do that.

**Short example:** `const StratumShortcut(keyboardKey: StratumKey.character('K'))`; for a cap that sinks while the user
holds Command, `const StratumShortcut(keyboardKey: StratumKey.command(), pressesOnKey: true)`.

**Key props:**

- **`keyboardKey`** — a `StratumKey` (see Shortcut key); named so because `key` is the widget's own key. A key's `label`
  replaces the cap's text and spoken name.
- **`style`** — `StratumShortcutStyle.button` (default) stands raised on a 2 px depth with a drop shadow;
  `subtle` is flat and never sinks.
- **`size`** — `small`, `medium`, or `large` (null takes the theme default): a 16, 20, or 24 px cap under the default
  theme, from the theme's `component.shortcut` ladders. A one-character cap stays at least as wide as it is tall, also
  when text scales; more characters hug their text.
- **`pressesOnKey`** — true sinks a `button` cap by its depth while its hardware key is down, and drops its shadow; a
  modifier matches either side. False, the default, or a `subtle` cap adds no keyboard handler. The cap never handles
  a key event, so the app's shortcuts and a focused field get every key; leave it off for menu hints beside a text field.
- **`onPressed`** — a tap, Enter, or Space runs it; the cap then takes focus, shows the focus ring, sinks while pressed,
  and grows its target to 44 px on iOS, 48 px on Android, and 24 px on desktop and web. Null takes no focus and no tap.
- **`state`** — `FullWidgetState.pressed` fixes the sunk look, for previews; the package exports `FullWidgetState`.
- **`disabled`** — with `onPressed`, refuses taps and keys and reports disabled.
- **`semanticLabel`** — what a screen reader reads in place of the key's name.
- **`customStyle`** — a `WidgetStyle` laid over the cap's theme look, after the app-wide default for `StratumShortcut`;
  a raised cap adds its depth to any margin you set and owns its pressed shadow, so it still sinks. It sets no glyph
  color: the glyph takes the theme's text tokens.

**Variants:** `style` button and subtle; `size` small, medium, and large; pressed while its key is held, while
pressed by pointer or key with `onPressed`, or by `state`.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node that reads the key's name in words ("Command" for ⌘); with `onPressed` a button that Tab
reaches and Enter, Space, or a tap runs. The pressed look is never announced. The sink runs on the theme's `veryFast`
level and jumps under reduced motion, while the shadow fades. The glyph and the cap grow with the text scale; the depth
stays. Both looks' secondary glyph, on the raised look's 6 % fill and on the subtle look's shaded fill, measures under
4.5:1 on the light and high-contrast light surfaces, as Figma draws it; an app that needs AA there sets an opaque
`text.default.secondary` in its theme.

**Related:** `StratumKey` names the key; `StratumShortcutStyle` picks the look.

**Catalog path:** Display / Shortcut

## ShortcutGroup

**When to use and not:** Show a full keyboard shortcut as one row of key caps read as one action, beside a menu item,
tooltip, or command palette entry, or any hint on a dark or brand surface, even a single key (set `onColor`); not one
key alone on a regular surface (use `StratumShortcut`), nor the shortcut a screen mainly teaches (use
`StratumLargeShortcut`). It never binds or runs the shortcut: the app's own `Shortcuts` and `Actions` do that.

**Short example:**
`const StratumShortcutGroup(keys: [StratumKey.command(), StratumKey.shift(), StratumKey.character('P')])`; in a menu
row, add `style: StratumShortcutStyle.subtle`.

**Key props:**

- **`keys`** — a `List<StratumKey>` (see Shortcut key), one cap each, in the list's order; list only the keys to show,
  ordered by platform convention with the action key last. An empty list builds nothing and asserts in debug builds.
  The row mirrors under right-to-left text, so the first key sits rightmost. Caps that do not fit the width wrap onto
  the next line in key order, with the same gap; a cap never shrinks or clips.
- **`style`** — `StratumShortcutStyle.button` (default) or `subtle`, for every cap; use `subtle` in dense menu rows.
- **`size`** — `small`, `medium`, or `large` (null takes the theme default), for every cap; the caps sit 2, 3, or 4 px
  apart under the default theme, from the theme's `component.shortcut-group.gap` ladder.
- **`onColor`** — true gives every cap the look drawn for a dark or brand surface: a 12 % white fill, an on-color
  border, and an on-color glyph.
- **`pressesOnKey`** — true sinks each `button` cap while its hardware key is down, so holding Command and S sinks both;
  it never handles a key event. False, the default, adds no keyboard handler.
- **`semanticLabel`** — what a screen reader reads in place of the joined key names.
- **`customStyle`** — a `WidgetStyle` laid over the row box (for example a fill or padding behind the caps), after the
  app-wide default for `StratumShortcutGroup`; the caps keep the theme look.

**Variants:** `style` button and subtle; `size` small, medium, and large; `onColor` off and on.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node that reads the key names joined by spaces ("Command Shift P"); a key's `label` replaces its
name, and `semanticLabel` the whole phrase. The caps take no focus and no tap, and the pressed look is never announced.
The sink runs on the theme's `veryFast` level and jumps under reduced motion. The glyphs and caps grow with the text
scale; the depth stays. Both looks' secondary glyph measures under 4.5:1 on the light and high-contrast light surfaces,
as Figma draws it; an app that needs AA there sets an opaque `text.default.secondary` in its theme. The `onColor` glyph
passes on a dark surface but measures under 4.5:1 on the default theme's `brand.normal` surface, as Figma draws it; an
app that needs AA there sets a darker `brand.normal` in its theme.

**Related:** `StratumShortcut` shows one key; `StratumKey` names each key.

**Catalog path:** Display / Shortcut group

## LargeShortcut

**When to use and not:** Show a keyboard shortcut as large key caps where learning it is the main point: an onboarding
step, an empty state, a feature callout, or a shortcut reference panel; not beside a menu item or in a table cell (use
`StratumShortcutGroup`), nor one cap in your own layout (use `StratumShortcut`). Keep it to five keys or fewer, and pair
it with text that names the action. It never binds or runs the shortcut: the app's own `Shortcuts` and `Actions` do
that.

**Short example:** `const StratumLargeShortcut(keys: [StratumKey.command(), StratumKey.character('K')])`; on a dark
surface, add `darkKeys: true, showBackground: false`.

**Key props:**

- **`keys`** — a `List<StratumKey>` (see Shortcut key), one cap each, in the list's order. A modifier cap shows its glyph
  above its word in lower case ("command"), and a key's `label` shows as given in place of the word; a character cap
  shows its character. An empty list builds nothing and asserts in debug builds. The row mirrors under right-to-left
  text, so the first key sits rightmost.
- **`showBackground`** — true (default) draws the plate behind the caps.
- **`darkKeys`** — true draws black caps with white text; false (default) light caps with dark text, which the default
  dark theme draws dark with light text. The app's theme mode never picks it: each look's tokens resolve in the app's
  current mode.
- **`pressesOnKey`** — true sinks each cap 4 px while its hardware key is down, with its shadow gone; it never handles a
  key event. False, the default, adds no keyboard handler.
- **`semanticLabel`** — what a screen reader reads in place of the joined key names.
- **`customStyle`** — a `WidgetStyle` laid over the plate (or over the bare row without `showBackground`), after the
  app-wide default for `StratumLargeShortcut`; the caps keep the theme look.

The widget takes no `size`: the cap height, depth, character size, and the modifier caps' minimum widths come from the
theme's `component.large-shortcut` ladders at the default size. A larger text scale widens a cap past its minimum width
instead of clipping its word.
Caps that do not fit the width wrap onto the next line in key order, with the same gap, inside the one plate; a cap
never shrinks below its drawn size or clips.

**Variants:** `darkKeys` off and on; `showBackground` on and off.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node that reads the key names joined by spaces ("Command K"); a key's `label` replaces its name,
and `semanticLabel` the whole phrase. The caps take no focus and no tap, and the pressed look is never announced. The
sink runs on the theme's `veryFast` level and jumps under reduced motion. The glyphs, words, and caps grow with the text
scale; the depth stays. Both looks pass text contrast in every bundled theme: in a dark theme the light caps turn dark,
since the dark set's `keycap.light-*` colors are dark, so their light text reads. An app theme that sets its own dark
`keycap.light-top` and `keycap.light-bottom` keeps them dark enough for its light text.

**Related:** `StratumShortcutGroup` shows a compact combination; `StratumKey` names each key.

**Catalog path:** Display / Large shortcut

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumAvatar` (Avatar): planned
- `StratumAvatarGroup` (Avatar group): planned
- `StratumBadgeAndTag` (Badge and tag): planned
- `StratumChartAndGraph` (Chart and graph): planned
- `StratumCodeSnippet` (Code snippet): planned
- `StratumDivider` (Divider): planned
- `StratumFile` (File): planned
- `StratumImageAndVideoPlaceholder` (Image and video placeholder): planned
- `StratumStep` (Step): planned
- `StratumTable` (Table): planned
