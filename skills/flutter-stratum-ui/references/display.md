# Display

## Icon and logo

**When to use and not:** Draw one Figma mono glyph by its name in the regular, light, or fill weight; not for a flag or a
Thai bank logo (draw those with `StratumArtworkImage`, never with `Icon`: a font glyph holds one color), nor for a
brand or payment mark, a glyph looked up by a name string at run time, or the Figma Icon component (the glyph in a
sized and styled badge), none of which ship yet.

**Short example:** `Icon(StratumIcons.bell, semanticLabel: 'Notifications')` draws Bell in the regular weight;
`StratumArtworkImage(StratumCircleFlags.thailand, semanticLabel: 'Thailand')` draws the Thailand circle flag.

**Key props:** `StratumIcons.<name>` is a `const IconData`; pass it to Flutter's `Icon`. For a flag or logo, pass
a `StratumArtwork` constant to `StratumArtworkImage(artwork, size:, semanticLabel:)`, or to
`StratumArtworkImage.decorative(artwork, size:)` beside text that names it.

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
  and it never mirrors under right-to-left text. It reads as an image: `semanticLabel` when you pass one, else the
  artwork's name in the app's language (Thai under a Thai locale, English otherwise), so an unlabeled flag still says
  "Thailand". An empty `semanticLabel` stops a debug build. `StratumArtworkImage.decorative(artwork, size:)` adds no
  node: use it only beside text that already names the artwork, such as a picker row. It replaces the old silent
  `StratumArtworkImage(artwork)`. For a look of your own, put your own widget in its place.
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

**Accessibility:** A glyph is silent unless the caller passes `semanticLabel`. `StratumArtworkImage` reads its
`semanticLabel`, else the artwork's name, and is silent only as `StratumArtworkImage.decorative`; the control that holds
one sets its tap target and role.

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

**Short example:** `StratumIllustration(StratumIllustrationName.noConnection, width: 240, semanticLabel: 'No
connection')` draws the file the active theme sets at `illustrations.files.no-connection`, 240 px wide with its own
ratio, and reads as an image named "No connection". `StratumIllustration.decorative(StratumIllustrationName.noConnection,
width: 240)` draws the same art for a screen reader to skip.

**Key props:**

- **`name`** — a `StratumIllustrationName`: a standard constant or `StratumIllustrationName('empty-cart')` for your own
  key.
- **`semanticLabel`** — required: the text a screen reader reads with the art as an image; an empty string stops a debug
  build. Use `StratumIllustration.decorative` instead for art whose meaning the words beside it already give; it takes no
  label and adds no screen-reader node.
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
  of `width` by `height` (nothing when no size is given), which reads as the same labeled image as the art would (a
  decorative one adds no node). A debug build also reports a `FlutterError` that names the missing key and the theme's
  `illustrations.files`; add that key to the theme to fix it. A release build reports nothing and keeps the screen
  running.

**Variants:** —

**Slots:** —

**Responsive props:** —

**Accessibility:** Not interactive and not in the Tab order. It reads as an image with its `semanticLabel` in every look,
the empty box and the art not yet parsed included; `StratumIllustration.decorative` adds no screen-reader node.

**Related:** `StratumIllustrationName` names the art; `StratumThemeAssetView` shows a theme's animated asset slots.

**Catalog path:** Display / Illustration

## Image placement and ratio

**When to use and not:** Place a picture from any `ImageProvider` in a box of a Figma ratio, cropped to cover it; not for
a playable clip, a QR code, or a person's profile photo.

**Short example:** `StratumImage(image: NetworkImage(url), semanticLabel: 'Beach at dusk', ratio:
StratumMediaRatio.r16x9)` in a 320 px wide parent draws a 320 by 180 px box.

**Key props:**

- **`image`** — any `ImageProvider`: an asset, a network address, bytes in memory, or the caching source your app uses;
  null draws the box with no picture. The picture decodes at the box's size in device pixels, never at the file's full
  size, and is never stretched.
- **`semanticLabel`** — the alt text a screen reader reads once, as an image, whether the picture loads, shows, is
  missing, or fails; the node carries no value and no state. While the empty or failed look shows, the same node reads
  the look's visible label after the alt text, such as "Beach at dusk" then "Image unavailable", whole at any text scale.
  Beside a `placeholder` the node's name is the alt text with no look label after it.
- **`StratumImage.decorative`** — the same parameters minus `semanticLabel`, for a picture beside text that already says
  what it shows: it adds no image node, and screen readers skip it, and it is the one silent form. An empty
  `semanticLabel` stops a debug build. Give every other picture alt text.
- **`ratio`** — a `StratumMediaRatio`, `square` by default: `square` (1 : 1), `golden` (1.618 : 1), `a4` (297 : 210),
  `letter` (11 : 8.5), `r21x9`, `r2x1`, `r16x9`, `r16x10`, `r3x2`, `r4x3`, and `r5x4`, each the landscape width to
  height. `ratio.aspectOf(portrait: true)` gives the swapped value.
- **`portrait`** — true swaps the ratio's width and height; a `square` box stays square.
- **Placement** — the box fills the parent's width and takes the height its ratio gives, ± 1 px. In a parent of
  unbounded width, such as a `Row`, it takes the parent's height and the width its ratio gives for it. A parent
  unbounded on both sides fails a debug assertion, as `AspectRatio` does. A zero-width parent lays the box out 0 by 0.
- **`customStyle`** — a `StratumMediaStyle`; its `background` and `borderRadius` replace the theme's surface and radius, and its
  `iconColor`, `iconSize`, `labelStyle`, and `gap` restyle the placeholder icon and label. Its `closeButton`, a
  `StratumIconButtonCustomStyle`, lays its fields over the close button's shaded look. The shaded look's translucent
  fill can leave its glyph under 3:1 over some pictures; give `closeButton` an opaque `background` and a matching
  `foreground` to pass.
- **`metrics`** — a `StratumMediaMetrics` (`iconSize`, `gap`, `closeInset`) this picture draws in place of the one step
  it has; null draws that step, copy it with `StratumMediaMetrics.of(WidgetSize.medium).copyWith(...)`. A
  `customStyle`'s own `iconSize`, `gap`, or `closeInset` wins field by field. On a touch platform the close
  button still sits at least 12 px in, so its tap target stays inside the box.
- **`spinnerMetrics`** — a `StratumSpinnerMetrics` the loading spinner draws in place of its medium step; null draws
  the step.
- **`label`** — the text under the placeholder icon. With no picture it shows the icon above `label`, or the icon alone
  when `label` is null. When the picture fails, the icon shows above `label`, else above the built-in "Image
  unavailable" (English or Thai). `label` wins over the built-in string, and an empty `label` stops a debug build: pass
  null for the built-in text. The label wraps at any text scale; the icon hides once icon, gap, and label together are
  taller than the box, and the box keeps its ratio's size. Beside a `placeholder` it shows nothing.
- **`showLabel`** — true by default; false hides the label text of the empty look while the image node still reads it
  after the alt text; `StratumImage.decorative` adds no node, so it then reads nothing. The failed look always draws
  its text, so a failure never shows the icon alone. Beside a `placeholder` it does nothing.
- **`showIcon`** — true by default; false hides the placeholder icon, empty or failed. While `loading` holds with no
  picture, the icon and the label hide behind the loading look. Beside a `placeholder` it does nothing.
- **`placeholder`** — any widget, such as initials; it stands in while no picture shows: empty, waiting with no
  decodable ThumbHash under `spinner`, and failed. `label` and `showIcon` then do nothing. It adds no semantics node
  and takes no focus or tap.
- **`thumbHash`** — the base64 ThumbHash your server returns beside the picture's address; the package never encodes
  one. While the picture loads, with `loadingLook` `spinner`, the box shows the blurred preview the hash holds and no
  spinner. With a `placeholder` and no hash, or one that does not decode, the placeholder shows instead, with no
  spinner. Without a `placeholder`, null, empty, or a hash that does not decode shows the plain surface with the
  medium spinner. One hash decodes once and is cached by its content, so list rows stay cheap.
- **`loadingLook`** — a `StratumMediaLoadingLook`, `spinner` by default: the preview above, else the `placeholder`, else
  the plain surface with a centered, not colored, medium indeterminate spinner. `skeleton` fills the box with one
  shimmer and ignores the hash. Inside an enabled skeleton mode the whole box is one skeleton shape on the mode's shared
  shimmer. Reduced motion stops the spinner on a still arc and the shimmer on its base color.
- **`loading`** — true with no picture (`image` null) shows the loading look too. Over a shown picture, such as one your
  app uploads, it keeps the picture and blurs it, with no spinner in either `loadingLook`; the close button and any
  child stay sharp, and clearing the flag shows the picture sharp again. Over a failed picture the failed look, or the
  `placeholder`, stays with the medium spinner centered on it. Nothing blurs while `loading` is false. A screen reader
  reads the alt text alone while the picture loads or shows, or the flag is set over a shown picture; the spinner, the
  skeleton, and the preview add no node and make no announcement. Each busy Image pays for one blur layer, so put many
  of them in a lazy list (`ListView.builder` or `GridView.builder`), never a plain `Column` of every row.
- **`StratumMediaLoadingLook`** — `spinner` (the default) or `skeleton`, for `loadingLook`.
- **`onRemove`** — a `VoidCallback`; set, the box shows one small shaded close button with the X glyph, 24 px drawn,
  12 px in from the top-end corner on Android and iOS (the theme's `media.close-inset` when larger), 8 px on desktop and web (top-left under right-to-left text, the glyph unmirrored). A tap, Enter, or Space runs
  it, also while `loading` holds or the picture failed; unset shows no button. The button is the Image's one Tab stop
  and its tap target grows to the platform minimum without growing its drawn size.
- **`removeLabel`** — the close button's name for a screen reader, read as a button; null reads the built-in
  "Remove photo" (English or Thai), and an empty text stops a debug build. Name what it removes, such as "Remove
  cover".
- **`themeMode`** — a `ThemeMode` the box, its placeholder, spinner, skeleton, and close button follow; null (the
  default) follows the app's.

## Video poster box

**When to use and not:** Hold a clip's poster in the same box as `StratumImage`, with a placeholder while the clip has no
poster; not for a still picture (use `StratumImage`) or a QR code. It plays nothing on its own: a player goes in `child`.

**Short example:** `StratumVideo(poster: NetworkImage(posterUrl), semanticLabel: 'Product tour', ratio:
StratumMediaRatio.r16x9)` in a 320 px wide parent draws a 320 by 180 px box.

**Key props:**

- **`semanticLabel`** — required: what the clip shows, read after the kind word as one image node, such as "Video,
  Product tour"; Video has no decorative form, and an empty name stops a debug build. While the poster fails, the same
  node reads the failed label after the name.
- **`kindLabel`** — the word read before the name; null reads the built-in "Video" (English or Thai), and an empty
  text stops a debug build.
- **`child`** — any widget, such as a player. It draws above the poster or its ThumbHash preview and below the spinner.
  With a child the screen reader reads one group, kind word then name, and then reaches the child's own controls in
  order, with Tab doing the same; with no child it reads one image node. The child fills the box: position content
  inside it, and never pass a `Positioned` as the child.
- **`poster`** — any `ImageProvider`; null draws the placeholder. The box, `ratio`, `portrait`, `thumbHash`,
  `loadingLook`, `loading`, the fade-in, the busy blur, `customStyle`, and `themeMode` behave as for `StratumImage`.
- **`showIcon`** — true by default; false hides the FilmStrip icon, empty or failed.
- **`label`** — the failed text. With no poster the FilmStrip icon shows alone, centered. When the poster fails, the icon
  shows above `label`, else above the built-in "Video unavailable" (English or Thai), and a ThumbHash preview leaves.
  An empty `label` stops a debug build: pass null for the built-in text.
- **`onRemove`** — the close button as on `StratumImage`, drawn above the child and every other layer. With no child it
  is the Video's one Tab stop; with a child, Tab reaches it first, then the child's own controls. The Video orders its
  own focus, so a `FocusTraversalOrder` above it does not reorder those two.
- **`removeLabel`** — the close button's name; null reads the built-in "Remove video" (English or Thai), and an empty
  text stops a debug build.
- **`metrics`** and **`spinnerMetrics`** — as on `StratumImage`: a `StratumMediaMetrics` for the placeholder icon size,
  its gap, and the close inset, and a `StratumSpinnerMetrics` for the loading spinner; null draws each step.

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

**Inline in text:** `StratumShortcut`, `StratumShortcutGroup`, `StratumLargeShortcut`, and
`StratumLargeShortcutGroup` each sit in a `WidgetSpan` of `Text.rich` as is: the paragraph scales the whole cap,
depth included, with the text scale once, and the cap adds none.

## Shortcut

**When to use and not:** Show one keyboard key as a key cap, beside a menu item or tooltip, or in your own key layout;
not two or more keys that read as one combination or a key on a dark surface (use `StratumShortcutGroup`),
nor a single key a screen mainly teaches (use `StratumLargeShortcut`), nor a combination it mainly teaches (use
`StratumLargeShortcutGroup`). It never binds or runs the shortcut: the app's own `Shortcuts` and `Actions` do that.

**Short example:** `const StratumShortcut(keyboardKey: StratumKey.character('K'))`; for a cap that sinks while the user
holds Command, `const StratumShortcut(keyboardKey: StratumKey.command(), pressesOnKey: true)`.

**Key props:**

- **`keyboardKey`** — a `StratumKey` (see Shortcut key); named so because `key` is the widget's own key. A key's `label`
  replaces the cap's text and spoken name.
- **`style`** — `StratumShortcutStyle.button` (default) stands raised on a 2 px depth with a drop shadow;
  `subtle` is flat and never sinks.
- **`size`** — `small`, `medium`, or `large` (null takes the theme default): a 16, 20, or 24 px cap under the default
  theme. A one-character cap stays at least as wide as it is tall, also
  when text scales; more characters hug their text.
- **`customWidth`** — the cap width in logical px, finite and above 0, with the text centered. A key of several
  characters wraps its text in it and the cap grows taller; one glyph cannot wrap, so it keeps the cap at least as wide
  as the glyph. An `onPressed` cap keeps its platform tap target at every width.
- **`customHeight`** — the whole cap height in logical px, depth included, finite and above 0; wins over `size`. The face
  takes what the depth leaves, and the glyph, padding, radius, and depth follow the largest step that fits it; a size
  below the smallest step takes the smallest.
- **`pressesOnKey`** — true sinks a `button` cap by its depth while its hardware key is down, and drops its shadow; a
  modifier matches either side. False, the default, or a `subtle` cap adds no keyboard handler. The cap never handles
  a key event, so the app's shortcuts and a focused field get every key; leave it off for menu hints beside a text field.
- **`onPressed`** — a tap, Enter, or Space runs it; the cap then takes focus, shows the focus ring, sinks while pressed,
  and grows its target to 44 px on iOS, 48 px on Android, and 24 px on desktop and web. Null takes no focus and no tap.
- **`state`** — `FullWidgetState.pressed` fixes the sunk look, for previews; the package exports `FullWidgetState`.
- **`disabled`** — dims the cap and reports it disabled; with `onPressed` it also refuses taps, keys, and focus.
- **`semanticLabel`** — what a screen reader reads in place of the key's name.
  `''` trips an assert in debug (a release build keeps it as given), and `ExcludeSemantics` drops the node.
- **`customStyle`** — a `WidgetStyle` laid over the cap's theme look, after the app-wide default for `StratumShortcut`;
  a raised cap adds its depth to any margin you set and owns its pressed shadow, so it still sinks. It sets no glyph
  color: the glyph takes the theme's text tokens.
- **`metrics`** — a `StratumShortcutMetrics` (`side`, `glyph`, `depth`, `inset`) this cap draws in place of its step's;
  null draws the step, and `StratumShortcutMetrics.of(WidgetSize.medium).copyWith(glyph: 20)` retunes one value. A custom
  width or height sets the box and `metrics` the rest; a `customStyle` wins over both. The corner radius is not in it:
  it follows the theme's `radius.xs` (small, medium) and `radius.sm` (large).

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
`StratumLargeShortcutGroup`). It never binds or runs the shortcut: the app's own `Shortcuts` and `Actions` do that.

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
  apart.
- **`customWidth`** — the row width in logical px, finite and above 0. The caps keep their own width and sit centered in
  each line; a row narrower than its caps wraps them onto the next line in key order, as a narrow parent does. A
  `customStyle` width wins over it.
- **`customHeight`** — the whole cap height in logical px, depth included, finite and above 0; wins over `size`. The face
  takes what the depth leaves, and the glyph, padding, radius, depth, and gap follow the largest step that fits it; a
  size below the smallest step takes the smallest. It goes to every cap.
- **`onColor`** — true gives every cap the look drawn for a dark or brand surface: a 12 % white fill, an on-color
  border, and an on-color glyph.
- **`pressesOnKey`** — true sinks each `button` cap while its hardware key is down, so holding Command and S sinks both;
  it never handles a key event. False, the default, adds no keyboard handler.
- **`semanticLabel`** — what a screen reader reads in place of the joined key names.
  `''` trips an assert in debug (a release build keeps it as given), and `ExcludeSemantics` drops the node.
- **`customStyle`** — a `WidgetStyle` laid over the row box (for example a fill or padding behind the caps), after the
  app-wide default for `StratumShortcutGroup`; the caps keep the theme look.
- **`metrics`** — a `StratumShortcutGroupMetrics` (`gap`) this group draws in place of its step's; null draws the step,
  and `StratumShortcutGroupMetrics.of(WidgetSize.medium).copyWith(gap: 12)` retunes the gap.
- **`shortcutMetrics`** — a `StratumShortcutMetrics` (see Shortcut) every cap of the group draws in place of its step's;
  null draws the step.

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

**When to use and not:** Show one keyboard key as a large key cap in your own layout, such as a keyboard map in an
onboarding step; not two or more keys that read as one combination (use `StratumLargeShortcutGroup`), nor a key beside
an action label such as a menu item or tooltip (use `StratumShortcut`). It never binds or runs the shortcut: the app's
own `Shortcuts` and `Actions` do that.

**Short example:** `const StratumLargeShortcut(keyboardKey: StratumKey.command())`; on a dark surface, add
`darkKeys: true`; for a cap that sinks while the user holds Command, add `pressesOnKey: true`.

**Key props:**

- **`keyboardKey`** — a `StratumKey` (see Shortcut key); named so because `key` is the widget's own key. A modifier cap
  shows its glyph above its word in lower case ("command"), and a key's `label` shows as given in place of the word; a
  character cap shows its character.
- **`customWidth`** — the cap width in logical px, finite and above 0, in place of the drawn minimum width, with the text
  centered. A word, or a character key of several characters, wraps in it and the cap grows taller; a glyph
  cannot wrap, so it keeps the cap at least as wide as the glyph and its side insets. An `onPressed` cap keeps its platform tap target at
  every width.
- **`customHeight`** — the whole cap height in logical px, depth included, finite and above 0. The face takes what the
  4 px depth leaves; the text and depth stay as drawn, and the cap grows past it with its content.
- **`darkKeys`** — true draws a black cap with white text; false (default) a light cap with dark text, which the default
  dark theme draws dark with light text. The app's theme mode never picks it: each look's tokens resolve in the app's
  current mode.
- **`state`** — `FullWidgetState.pressed` fixes the sunk look, for previews; the package exports `FullWidgetState`.
- **`disabled`** — dims the cap and reports it disabled; with `onPressed` it also refuses taps, keys, and focus.
- **`pressesOnKey`** — true sinks the cap 4 px while its hardware key is down, with its shadow gone; it never handles
  a key event. False, the default, adds no keyboard handler.
- **`onPressed`** — a tap, Enter, or Space runs it; the cap then takes focus, shows the focus ring, sinks while pressed,
  and grows its target to the platform minimum. Null takes no focus and no tap.
- **`semanticLabel`** — what a screen reader reads in place of the key's name.
  `''` trips an assert in debug (a release build keeps it as given), and `ExcludeSemantics` drops the node.
- **`customStyle`** — a `WidgetStyle` laid over the cap's theme look, after the app-wide default for
  `StratumLargeShortcut`; the cap adds its depth to any margin you set and owns its pressed shadow, so it still sinks.
- **`metrics`** — a `StratumLargeShortcutMetrics` (`depth`, `height`, `characterSize`, `shiftMinWidth`,
  `controlMinWidth`, `optionMinWidth`, `commandMinWidth`) this cap draws in place of the one step; null draws the step,
  and `StratumLargeShortcutMetrics.of(WidgetSize.medium).copyWith(characterSize: 32)` retunes one value. A custom width
  or height sets the box and `metrics` the rest; a `customStyle` wins over both. The corner radius follows the theme's
  `radius.md`.

The widget takes no `size`: the cap height, depth, character size, and the modifier cap's minimum width come from the
one large step of `StratumLargeShortcutMetrics`. Under the default theme the cap stands 52 px tall: a
48 px face and 4 px of depth. A larger text scale widens the cap past its minimum width instead of clipping its word.

**Variants:** `darkKeys` off and on; pressed while its key is held, while pressed by pointer or key with `onPressed`, or
by `state`; disabled with `onPressed`.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node that reads the key's name in words ("Command" for the command glyph); a key's `label` or
`semanticLabel` replaces it. With `onPressed` a button that Tab reaches and Enter, Space, or a tap runs. The pressed
look is never announced. The sink runs on the theme's `veryFast` level and jumps under reduced motion. The glyph, word,
and cap grow with the text scale; the depth stays. Both looks pass text contrast in every bundled theme: in a dark theme
the light cap turns dark, since the dark set's `keycap.light-*` colors are dark, so its light text reads. An app theme
that sets its own dark `keycap.light-top` and `keycap.light-bottom` keeps them dark enough for its light text.

**Related:** `StratumLargeShortcutGroup` shows a combination on a plate; `StratumKey` names the key.

**Catalog path:** Display / Large shortcut

## LargeShortcutGroup

**When to use and not:** Show a keyboard shortcut as large key caps where learning it is the main point: an onboarding
step, an empty state, a feature callout, or a shortcut reference panel; not beside a menu item or in a table cell (use
`StratumShortcutGroup`), nor one large cap in your own layout (use `StratumLargeShortcut`). Keep it to five keys or fewer, and pair
it with text that names the action. It never binds or runs the shortcut: the app's own `Shortcuts` and `Actions` do
that.

**Short example:** `const StratumLargeShortcutGroup(keys: [StratumKey.command(), StratumKey.character('K')])`; on a dark
surface, add `darkKeys: true, showBackground: false`.

**Key props:**

- **`keys`** — a `List<StratumKey>` (see Shortcut key), one cap each, in the list's order. A modifier cap shows its glyph
  above its word in lower case ("command"), and a key's `label` shows as given in place of the word; a character cap
  shows its character. An empty list builds nothing and asserts in debug builds. The row mirrors under right-to-left
  text, so the first key sits rightmost.
- **`customWidth`** — the row width in logical px, finite and above 0. The caps keep their own width and sit centered in
  each line; a row narrower than its caps wraps them onto the next line in key order. The plate keeps hugging the caps,
  centered in the row, so it draws no empty band. A `customStyle` width wins over it and sizes the row.
- **`customHeight`** — the whole height of every cap in logical px, depth included, finite and above 0. The plate hugs the
  caps and keeps its own padding; the text and depth stay as drawn, and a cap grows past it with its content.
- **`showBackground`** — true (default) draws the plate behind the caps.
- **`darkKeys`** — true draws black caps with white text; false (default) light caps with dark text, which the default
  dark theme draws dark with light text. The app's theme mode never picks it: each look's tokens resolve in the app's
  current mode.
- **`pressesOnKey`** — true sinks each cap 4 px while its hardware key is down, with its shadow gone; it never handles a
  key event. False, the default, adds no keyboard handler.
- **`semanticLabel`** — what a screen reader reads in place of the joined key names.
  `''` trips an assert in debug (a release build keeps it as given), and `ExcludeSemantics` drops the node.
- **`customStyle`** — a `WidgetStyle` laid over the plate (or over the bare row without `showBackground`), after the
  app-wide default for `StratumLargeShortcutGroup`; the caps keep the theme look.
- **`largeShortcutMetrics`** — a `StratumLargeShortcutMetrics` (see LargeShortcut) every cap of the group draws in place
  of the one step; null draws the step.

The widget takes no `size`: the cap height, depth, character size, and the modifier caps' minimum widths come from the
one large step of `StratumLargeShortcutMetrics`. A larger text scale widens a cap past its minimum width
instead of clipping its word.
Caps that do not fit the width wrap onto the next line in key order, with the same gap, inside the one plate; a cap
never shrinks below its drawn size or clips. Under the default theme the group stands 64 px tall with its plate.

**Variants:** `darkKeys` off and on; `showBackground` on and off.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node that reads the key names joined by spaces ("Command K"); a key's `label` replaces its name,
and `semanticLabel` the whole phrase. The caps take no focus and no tap, and the pressed look is never announced. The
sink runs on the theme's `veryFast` level and jumps under reduced motion. The glyphs, words, and caps grow with the text
scale; the depth stays. Both looks pass text contrast in every bundled theme: in a dark theme the light caps turn dark,
since the dark set's `keycap.light-*` colors are dark, so their light text reads. An app theme that sets its own dark
`keycap.light-top` and `keycap.light-bottom` keeps them dark enough for its light text.

**Related:** `StratumShortcutGroup` shows a compact combination; `StratumLargeShortcut` shows one large cap;
`StratumKey` names each key.

**Catalog path:** Display / Large shortcut group

## Badge

**When to use and not:** Label the status or category of a record in a compact lozenge, such as "In review", in a card,
list item, or table row; not a number (use `StratumCounter`), nor a value the user picked (use `StratumTag`).

**Short example:** `const StratumBadge(label: 'In review', color: StratumBadgeColor.amber)`; to let the user remove it,
add `onRemove: () => setState(() => removed = true)`.

**Key props:**

- **`label`** — the text, one or two words in sentence case; empty asserts in debug builds. A label that does not fit
  ends in an ellipsis on one line, and wraps once the platform enlarges text.
- **`variant`** — `StratumBadgeVariant.filled` (default), `outline`, `subtle`, or `ghost` (hue text only).
- **`color`** — a `StratumBadgeColor`: one of the 19 hues (`brand` is the default), `black`, or `white`. `black` and
  `white` draw a dark and a light look that swap in a dark theme, except `white` in `outline`, `subtle`, and `ghost`,
  which is for a dark or colored surface and stays white in a light and a dark theme. `StratumBadgeColor.fromSeed(id)`
  gives a stable hue for a seed (an id beats a name): one of 18 hues, never gray, black, or white.
- **`icon`** — a widget before the label; the badge sizes it and hides it from the screen reader.
- **`maxLines`** — the label's line limit, with an ellipsis; null follows the text scale.
- **`onRemove`** — shows a close button, one Tab stop; the app removes the item. Activating it announces "Removed
  {label}", then calls `onRemove`.
- **`removeLabel`** — the close button's name; null reads "Remove {label}". Empty asserts in debug builds.
- **`size`** — `small`, `medium`, or `large` (null takes the theme default). **`disabled`** — reports disabled.
- **`customWidth`** — the width in logical px, finite and above 0, with the label centered. A narrower width wraps the
  label and grows the chip taller; `maxLines` wraps up to its limit and then ends in an ellipsis. The chip never draws
  narrower than its icon or avatar, padding, gaps, and close button plus the label's widest grapheme. It keeps the
  `size` step: only `customHeight` picks the inner step. A `customStyle` box width wins over it.
- **`customHeight`** — the least height in logical px, finite and above 0; wins over `size`. The chip grows past it with its
  text, and every other part keeps the largest step that fits it (the smallest step below it). The close button keeps its
  area. A `customStyle` box height wins over it.
- **`metrics`** — a `StratumBadgeMetrics` (`height`, `labelPadding`, `ghostIconSpace`, `icon`) this badge draws in
  place of its step's; null draws the step, and `StratumBadgeMetrics.of(WidgetSize.large).copyWith(icon: 24)` retunes
  one value. A custom width or height sets the box and `metrics` the rest; a `customStyle` wins over both. What the
  Figma set binds to a theme token is not in it: the corner radius follows the theme's `radius.xs` (small, medium) and
  `radius.sm` (large, huge), the padding and gap its `space` tokens, and the label size its body type scale.
- **`closeButtonMetrics`** — a `StratumBadgeCloseButtonMetrics` (`glyph`, `box`) for the close button; null draws the
  step. The tap area is a 24 px square, or the drawn `box` when larger, at every chip height.
- **`customStyle`** — a `StratumChipStyle` (`box`, `labelColor`, `iconColor`) laid over the theme look, after the app-wide
  default for `StratumBadge`. Set `labelColor` or `iconColor` where the theme's text measures under 4.5:1.

**Variants:** `variant` filled, outline, subtle, and ghost; `color` the 19 hues, black, and white; `size` small, medium,
and large.

**Slots:** `icon`.

**Responsive props:** —

**Accessibility:** One node that reads the label; the icon is hidden. The close button reads "Remove {label}". The label,
never the color, carries the meaning: keep one color per meaning. On most hues the filled text, and the gray label of
the other looks, measure under 4.5:1; a filled badge draws a text shadow as a look, not a pass.

**Related:** `StratumCounter` shows a number; `StratumTag` shows a picked value; `StratumStatusIndicator` shows a status
with a dot.

**Catalog path:** Display / Badge

## Counter

**When to use and not:** Show a number as a compact badge, such as unread messages or active filters, on a navigation
item, inbox, or bell; not text (use `StratumBadge`), a removable pick (use `StratumTag`), or presence with no count
(use `StratumStatusDot`).

**Short example:** `const StratumCounter(count: 3, semanticsLabel: '3 unread messages')`.

**Key props:**

- **`count`** — the number to show; a negative number shows as given.
- **`max`** — the largest number shown in full (default 99, above zero); a `count` above it reads `"$max+"`.
- **`variant`** — `StratumCounterVariant.filled` (default), `subtle`, or `outline`.
- **`color`** — a `StratumBadgeColor`: a hue (`brand` is the default), `black`, or `white`. `white` in `subtle` and
  `outline` is for a dark or colored surface and stays white in a light and a dark theme.
  `StratumBadgeColor.fromSeed(id)` gives a stable hue for a seed (an id beats a name): one of 18 hues, never gray,
  black, or white.
- **`size`** — `small`, `medium`, or `large` (null takes the theme default). It is a circle at one or two characters
  and a pill for wider text.
- **`customWidth`** — the least width in logical px, finite and above 0, with the digits centered. The box never draws
  narrower than its height, so it stays a circle or a pill, and it widens to hold its digits. It keeps the `size` step:
  only `customHeight` picks the inner step. A `customStyle` box width wins over it.
- **`customHeight`** — the height in logical px, finite and above 0; wins over `size`. The digits and padding keep the
  largest step that fits it (the smallest step below it), and the box still widens under enlarged text. A
  `customStyle` box height wins over it.
- **`themeMode`** — a `ThemeMode` the counter follows in place of the ambient one; null follows the ambient theme.
- **`semanticsLabel`** — what a screen reader reads in place of the shown text; empty asserts in debug builds.
- **`metrics`** — a `StratumCounterMetrics` (`height`) this counter draws in place of its step's; null draws the step,
  and `StratumCounterMetrics.of(WidgetSize.large).copyWith(height: 32)` retunes it. A custom width or height sets the
  box and `metrics` the rest; a `customStyle` wins over both. The padding follows the theme's `space` tokens and the
  label size its body type scale, so they are not in it.
- **`customStyle`** — a `StratumChipStyle` (`box`, `labelColor`, `iconColor`) laid over the theme look, after the
  app-wide default for `StratumCounter`.

**Variants:** `variant` filled, subtle, and outline; `color` the 19 hues, black, and white; `size` small, medium, and
large.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node that reads the shown text, or `semanticsLabel`. It takes no focus and no tap. On most hues
the filled text, and the gray text of the subtle and outline looks, measure under 4.5:1; set `customStyle.labelColor` to
a color that passes.

**Related:** `StratumBadge` labels with text; `StratumStatusDot` signals presence without a number.

**Catalog path:** Display / Counter

## Tag

**When to use and not:** Show one value the user picked, often a person, ready to be removed: inside a multi-select field
or a filter bar; not a status or category on a record (use `StratumBadge`), nor a number (use `StratumCounter`).

**Short example:** `StratumTag(label: 'Jane Cooper', onRemove: () => setState(() => removed = true))`.

**Key props:**

- **`label`** — the picked value as the user knows it; empty asserts in debug builds. A label that does not fit ends in
  an ellipsis on one line, and wraps once the platform enlarges text.
- **`variant`** — `StratumTagVariant.shaded` (default), `outline`, or `ghost`.
- **`icon`** — a widget before the label, shown when there is no `avatar`. **`avatar`** — a widget before the label in
  place of `icon`. The tag sizes both and hides both from the screen reader.
- **`maxLines`** — the label's line limit, with an ellipsis; null follows the text scale.
- **`onRemove`** — shows a close button, one Tab stop; the app removes the item. Activating it announces "Removed
  {label}", then calls `onRemove`.
- **`removeLabel`** — the close button's name; null reads "Remove {label}". Empty asserts in debug builds.
- **`size`** — `small`, `medium`, or `large` (null takes the theme default). **`disabled`** — reports disabled.
- **`customWidth`** — the width in logical px, finite and above 0, with the label centered. A narrower width wraps the
  label and grows the chip taller; `maxLines` wraps up to its limit and then ends in an ellipsis. The chip never draws
  narrower than its icon or avatar, padding, gaps, and close button plus the label's widest grapheme. It keeps the
  `size` step: only `customHeight` picks the inner step. A `customStyle` box width wins over it.
- **`customHeight`** — the least height in logical px, finite and above 0; wins over `size`. The chip grows past it with its
  text, and every other part keeps the largest step that fits it (the smallest step below it). The close button keeps its
  area. A `customStyle` box height wins over it.
- **`metrics`** — a `StratumTagMetrics` (`height`, `innerGap`, `labelPaddingStart`, `labelPaddingEnd`,
  `iconPaddingStart`, `icon`, `avatar`, `closeBox`, `closePaddingStart`, `closePaddingEnd`) this tag draws in place of
  its step's; null draws the step. A custom width or height sets the box and `metrics` the rest; a `customStyle` wins
  over both. The padding and the avatar gap follow the theme's `space` tokens and the label size its body type scale.
- **`closeButtonMetrics`** — a `StratumBadgeCloseButtonMetrics` for the close glyph; null draws the step. Its `box` has no
  effect on a tag, which draws the `closeBox` of `metrics`. The tap area is a 24 px square, or the drawn box when larger,
  centered on the glyph, which sits off the box center where the tag's close paddings differ, at every chip height.
- **`customStyle`** — a `StratumChipStyle` (`box`, `labelColor`, `iconColor`) laid over the theme look, after the
  app-wide default for `StratumTag`. The close glyph rests at 0.6 opacity, under 3:1; set `iconColor` to a color that
  passes at that opacity.

**Variants:** `variant` outline, shaded, and ghost; `size` small, medium, and large.

**Slots:** `icon`, `avatar`.

**Responsive props:** —

**Accessibility:** One node that reads the label; the icon and avatar are hidden. The close button reads "Remove
{label}". Moving focus on after a removal is the app's or the field's job.

**Related:** `StratumBadge` labels a record; `StratumCounter` shows a number.

**Catalog path:** Display / Tag

## StatusDot

**When to use and not:** Show the smallest presence signal, a plain dot with no visible text, beside a name in a dense
list; not a dot that must read on its own (use `StratumStatusIndicator`), a count (use `StratumCounter`), nor a ring on
an avatar. `semanticsLabel` names the status; beside text that already says it, use `StratumStatusDot.decorative`.

**Short example:** `const StratumStatusDot(color: ColorEnum.green, semanticsLabel: 'Online')`; with text beside it,
`const StratumStatusDot.decorative(color: ColorEnum.green)`.

**Key props:**

- **`color`** — a `ColorEnum` hue (default `brand`); the dot takes the theme's icon color of it.
- **`semanticsLabel`** — required; what a screen reader reads, such as "Online". Empty asserts in debug builds.
  `StratumStatusDot.decorative` takes no label and adds no node.
- **`size`** — changes nothing: the dot draws its one Figma side at every size, and a null `size` draws that side too.
- **`customSize`** — the side in logical px, finite and above 0; wins over `size`. The dot stays a circle of that side.
- **`metrics`** — a `StratumStatusDotMetrics` (`side`) this dot draws in place of the step's; null draws the step, and
  `StratumStatusDotMetrics.of(WidgetSize.medium).copyWith(side: 12)` retunes it. A `customSize` sets the box, and a
  `customStyle` wins over both.
- **`customStyle`** — a `WidgetStyle` laid over the dot's theme look, after the app-wide default for `StratumStatusDot`.

**Variants:** `color` any `ColorEnum` hue.

**Slots:** —

**Responsive props:** —

**Accessibility:** Hidden from the screen reader unless `semanticsLabel` is set. It takes no focus and no tap, and color
alone never carries the meaning.

**Related:** `StratumStatusIndicator` pairs the dot with a label; `StratumCounter` shows a number.

**Catalog path:** Display / Status dot

## StatusIndicator

**When to use and not:** Pair a status dot with a short label so a status that stands alone reads without color, in a
settings panel, detail view, or empty screen; not where nearby text already names the status (use `StratumStatusDot`).

**Short example:** `const StratumStatusIndicator(label: 'Online')`; for a different hue,
`const StratumStatusIndicator(label: 'Offline', color: ColorEnum.gray)`.

**Key props:**

- **`label`** — the status in one or two words of sentence case; empty asserts in debug builds. A label that does not
  fit ends in an ellipsis on one line, and wraps once the platform enlarges text.
- **`variant`** — `StratumStatusIndicatorVariant.outline` (default, a bordered pill) or `ghost` (no box).
- **`color`** — a `ColorEnum` hue for the dot (default `green`).
- **`dotPosition`** — `StratumDotPosition.start` (default) or `end`; both mirror under right-to-left text.
- **`maxLines`** — the label's line limit, with an ellipsis; null follows the text scale.
- **`size`** — `small`, `medium`, or `large` (null takes the theme default).
- **`customWidth`** — the width in logical px, finite and above 0, with the dot and label centered. A narrower width
  wraps the label and grows the indicator taller; `maxLines` wraps up to its limit and then ends in an ellipsis. The
  indicator never draws narrower than its dot, padding, and gap plus the label's widest grapheme. It keeps the `size`
  step: only `customHeight` picks the inner step. A `customStyle` box width wins over it.
- **`customHeight`** — the least height in logical px, finite and above 0; wins over `size`. The indicator grows past it
  with its text, and the label, padding, gap, and dot keep the largest step that fits it (the smallest step below it).
- **`metrics`** — a `StratumStatusIndicatorMetrics` (`height`) this indicator draws in place of its step's; null draws
  the step. A custom width or height sets the box and `metrics` the rest; a `customStyle` wins over both. The padding
  and gap follow the theme's `space` tokens and the label size its body type scale, so they are not in it.
- **`statusDotMetrics`** — a `StratumStatusDotMetrics` for the dot; the dot and the space the indicator holds for it
  both take its `side`, so a larger dot never overlaps the label. Null draws the step.
- **`customStyle`** — a `StratumChipStyle` (`box`, `labelColor`) laid over the theme look, after the app-wide default for
  `StratumStatusIndicator`; its `iconColor` does not apply, since the dot takes its hue from `color`.

**Variants:** `variant` outline and ghost; `dotPosition` start and end; `color` any `ColorEnum` hue; `size` small,
medium, and large.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node that reads the label; the dot is hidden, so the status is not read twice. Give each status its
own word, even when two share a hue. It takes no focus and no tap.

**Related:** `StratumStatusDot` is the bare dot; `StratumBadge` labels a record.

**Catalog path:** Display / Status indicator

## Avatar

**When to use and not:** Show who someone is as a photo or initials: `StratumCircleAvatar` for a person in a comment,
mention, message, account menu, or feed; `StratumSquaredAvatar` for an organization, workspace, team, bot, or
integration. Not a picture that is content, such as a photo in a card (use `StratumImage`).

**Short example:** `StratumCircleAvatar(name: 'Jane Cooper', image: NetworkImage('https://example.com/jane.png'))`;
for a team, `const StratumSquaredAvatar(name: 'Acme workspace', style: StratumAvatarStyle.filled)`.

**Key props:**

- **`name`** — the full name; the initials come from the first letter of its first and last words (Latin upper-cased,
  Thai leading vowels skipped). **`initials`** — letters that replace them. Both optional; null or a blank `name` reads
  the built-in label "Avatar" instead, pressable or not. An empty `name`, `initials`, `statusLabel`, or `badgeLabel`
  asserts in debug (a release build keeps it as given): pass null.
- **`image`** — any `ImageProvider`. While it loads, and when it fails, the initials show; no spinner or error icon. A
  new provider never shows the last picture while it loads.
- **`style`** — `StratumAvatarStyle.image` (default, the picture), `subtle` (initials on a tint), or `filled`
  (initials on a solid fill).
- **`color`** — a `StratumBadgeColor` for the initials' look: a hue (null gives `brand`), `black`, or `white` (for a
  dark or colored surface). A shown picture ignores it. `StratumBadgeColor.fromSeed(id)` gives a stable hue per id.
- **`size`** — `tiny` 16, `small` 24, `medium` 32, `large` 48, `huge` 64, or `extraHuge` 96 px square (null takes the
  theme default); the box never fills its parent. `tiny` shows one letter.
- **`customSize`** — the box side in logical px, finite and above 0; wins over `size`. The picture and the skeleton fill
  the box, and every other part keeps the largest step that fits it (the tiny step below 16); on a circle, the dot
  and count marks follow its edge, so they move with the box.
- **`statusRingColor`** — a `StratumBadgeColor` (hues, `black`, `white`) for a ring drawn outside the box in its
  outline; the box keeps its size. **`statusDotColor`** — a `ColorEnum` hue for a dot at the bottom end, in a white
  cut-out. **`statusLabel`** — the status in words, such as `'online'`; required with either, with a non-blank
  character, or a debug build asserts; `.decorative` needs none.
- **`badgeCount`** — above zero, a red counter at the top end from `large` up (`99+` past 99), a red dot below;
  null, zero, or a negative count shows nothing. **`badgeLabel`** — words read in place of the built-in "N new".
- **`.decorative`** — `StratumCircleAvatar.decorative(...)` and `StratumSquaredAvatar.decorative(...)` take the same
  props but `onPressed`, and add no node for the screen reader, ring, dot, and count included, for a name already shown
  beside it; a disabled one leaves no disabled node. A pressable decorative avatar cannot be written: put the press on
  the control beside the name.
- **`onPressed`** — makes the avatar pressable: a hover and a press overlay in its look (fading on the theme's `fast`
  level, jumping under reduced motion), a focus ring in the box's shape (outside the status ring when one is set), one
  Tab stop, and Enter or Space to press. With no `name`, or a blank one, the screen reader reads the built-in label
  "Avatar" (Thai "รูปโปรไฟล์") as the button's name, and the status and count phrase follow it. The tap area is exactly
  the box at every size and on every platform, never grown toward the 44, 48, or 24 px tap-target minimums; keep
  pressable avatars apart, or give a whole row one tap target. Null takes no tap, hover, press, or focus.
- **`disabled`** — draws at the theme's disabled opacity, takes no tap or key, and reads as disabled.
- **`state`** — `FullWidgetState.hovered` or `pressed` draws that overlay on a pressable avatar, as Figma's variants do.
- **`customStyle`** — a `StratumChipStyle` laid over the theme look, after the app-wide default for the widget:
  `box` for the box, `labelColor` for the initials, `iconColor` for the person icon.
- **`metrics`** — a `StratumAvatarMetrics` (from `StratumAvatarMetrics.of(size)` and `copyWith`) that sets this
  avatar's own `side`, person `icon`, `statusDot`, `cutOut`, `ringGap`, `ringWidth`, and `circleDotInset` and
  `circleBadgeInset` over its step's; null draws the step. `customSize` sets the box over it, and `customStyle` wins
  over both. The corner radius, the squared ring's radius, and the initials' text style are not in it: they follow
  the theme's `radius` and typography tokens.
- **`counterMetrics`** — a `StratumCounterMetrics` for the red corner counter drawn from `large` up with a
  `badgeCount`; null draws the counter's own small step. Below `large` the count is a dot and the param draws nothing.
- **`imageMetrics`** — a `StratumMediaMetrics` passed to the avatar's picture. The picture always draws the avatar's
  own initials or icon while it loads or fails, never a spinner or a close button, so it changes nothing visible today;
  null draws the picture's own step.

**Variants:** `style` image, subtle, and filled; `color` the 19 hues, black, and white; `size` the six sizes above.
`StratumSquaredAvatar`'s corner radius follows `size`; `StratumCircleAvatar` is round. The ring, dot, and badge sit
outside the layout, mirror in right to left, and never take a tap: a tap on the dot or badge where it covers the box
presses the avatar, and a tap on the ring, which lies outside the box, never does. On a circle the dot and badge
rest on the circle at 45 degrees, on a squared box on its corner.

**Slots:** —

**Responsive props:** —

**Accessibility:** Filled hue initials draw `primary-on-color` over the theme's text shadow; that is a look, not a
contrast pass (on most hues under 4.5:1), as are the gray subtle initials, so set `customStyle`'s `labelColor` to a
color that passes. One screen reader node reads the name, `statusLabel`, and the count phrase as an image, or as a
button with `onPressed`, such as "Jane Cooper, online, 6 new" (Thai "6 รายการใหม่"); the phrase reads the full count.
With no name, status, or count it reads the built-in label "Avatar", as an image or a button. A pressable avatar's tap
area is a declared exception to the platform tap-target minimums. The initials keep their size at any system text size.
With no picture and no name it shows a person icon. In a skeleton mode the box draws as one skeleton shape in its own
outline, with no ring, dot, or badge.

**Related:** `StratumImage` shows a content picture; `StratumBadgeColor` is shared with `StratumBadge` and
`StratumCounter`.

**Catalog path:** Display / Avatar

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumAvatarGroup` (Avatar group): planned
- `StratumChartAndGraph` (Chart and graph): planned
- `StratumCodeSnippet` (Code snippet): planned
- `StratumDivider` (Divider): planned
- `StratumFile` (File): planned
- `StratumStep` (Step): planned
- `StratumTable` (Table): planned
