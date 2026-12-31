# Display

## Icon and logo

**When to use and not:** Draw one Figma mono glyph by its name in the thin, light, regular, bold, or fill weight with `Icon`, or in the duotone weight with `StratumDuotoneIcon`; not for a flag or a
Thai bank logo (draw those with `StratumArtworkImage`, never with `Icon`: a font glyph holds one color), nor for a
brand or payment mark, a glyph looked up by a name string at run time, or the Figma Icon component (the glyph in a
sized and styled badge), none of which ship yet.

**Short example:** `Icon(PhosphorIconsRegular.bell, semanticLabel: 'Notifications')` draws Bell in the regular weight;
`StratumDuotoneIcon(PhosphorIconsDuotone.bell, semanticLabel: 'Notifications')` draws it in the duotone weight;
`StratumArtworkImage(StratumCircleFlags.thailand, semanticLabel: 'Thailand')` draws the Thailand circle flag.

**Key props:** `PhosphorIconsRegular.<name>` is a `const IconData`; pass it to Flutter's `Icon`. For a flag or logo, pass
a `StratumArtwork` constant to `StratumArtworkImage(artwork, size:, semanticLabel:)`, or to
`StratumArtworkImage.decorative(artwork, size:)` beside text that names it.

- **`PhosphorIconsThin`, `PhosphorIconsLight`, `PhosphorIconsRegular`, `PhosphorIconsBold`, `PhosphorIconsFill`,
  `PhosphorIconsDuotone`** — one holder class per weight, each with one static constant per Figma glyph set, named by the
  set name in lowerCamelCase with no weight suffix (`PhosphorIconsRegular.bell`, `PhosphorIconsLight.bell`,
  `PhosphorIconsFill.xSquare`). A `PhosphorIconsDuotone` constant is a `PhosphorDuotoneIconData` (a `back` and a `front`
  layer), which `Icon` does not take; draw it with `StratumDuotoneIcon`. A name the set does not hold fails the build; the weight is the holder, never a
  suffix on the name, and the sets `fileSearch`, `close`, `archiveTray`, `folderNotch`, `folderNotchMinus`, and
  `folderNotchPlus` are gone (use `fileMagnifyingGlass`, `x`, `trayArrowDown`, `folderSimple`, `folderSimpleMinus`, and
  `folderSimplePlus`). A release build carries only the glyphs your code names, so name each glyph as a constant, never
  by a string. Material is still imported as before; only the Material glyphs the package drew are gone.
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
- **`StratumDuotoneIcon`** — `StratumDuotoneIcon(PhosphorIconsDuotone.bell, size:, color:, secondaryColor:,
  secondaryOpacity:, semanticLabel:)` draws a duotone glyph as its back layer under its front layer at one `size`. The
  front layer takes `color`, else the nearest `IconTheme`'s color (the theme's primary icon color under the Stratum
  theme). The back layer takes `secondaryColor`, else the front layer's color, at its own alpha times `secondaryOpacity`
  (`0.2` by default, so a 0.5-alpha color gives 0.1); the fade is color alpha, never an opacity layer, so a long grid
  stays smooth. `size` null takes the nearest `IconTheme`'s size (24 px under the Stratum theme, whatever the text
  scale). A mirror-list glyph flips both layers under right-to-left text. `semanticLabel` reads once for both layers;
  with none the glyph adds no node. A glyph with no back layer in its file (such as `PhosphorIconsDuotone.wifiNone`)
  draws its front layer alone, with no error.
- **Default look** — under the Stratum theme, a glyph that sets no color or size draws at 24 px in the theme's primary
  icon color (`icon.default.primary`), and the text scale never resizes it. A color or size set on the `Icon`, or on a
  nearer `IconTheme`, wins.
- **Right-to-left** — a glyph on the mirror list (every set whose name holds the word `left` or `right`, such as
  `PhosphorIconsRegular.arrowLeft`, except `mouse-left-click` and `mouse-right-click`, which are physical) flips under right-to-left text; every other glyph draws the same in both directions.
- **Screen reader** — a glyph says its `semanticLabel` when you pass one and nothing otherwise; a glyph with no label
  inside a labeled control adds nothing to what the control reads.
- **The package's own components** — the toast kinds (`PhosphorIconsFill.checkCircle`, `.info`, `.warning`,
  `.warningDiamond`) and the close buttons of the toast, modal layout, and page layout (`PhosphorIconsRegular.x`) draw these
  glyphs; a look you pass to the toast host draws your own.
- **Release size** — the weights an app names no glyph of stay out of a release build only when the app builds
  `StratumThemeApplication`; an app that skips it ships each unnamed weight whole.

**Variants:** Thin, light, regular, bold, fill, and duotone weights.

**Slots:** —

**Responsive props:** —

**Accessibility:** A glyph is silent unless the caller passes `semanticLabel`. `StratumArtworkImage` reads its
`semanticLabel`, else the artwork's name, and is silent only as `StratumArtworkImage.decorative`; the control that holds
one sets its tap target and role.

**Related:** Toast, modal layout, and page layout draw these glyphs for their kinds and close buttons.

**Catalog path:** Display / Icons & Logos / Icons, Country flags, and Payment

## Icon

**When to use and not:** Lead a list or menu row with a glyph in a sized tile, or tint or fill the tile so a glyph
stands out, such as a settings category: `StratumIcon`. Not a bare glyph beside text (draw `Icon` alone), a real flag
(use `StratumArtworkImage`), or a person or organization shown on its own (use an avatar). Glyph, emoji, and square or
circle avatar (short code, such as a country code, or a person's picture as a lead) content.

**Short example:** `StratumIcon(content: StratumIconContent.icon(PhosphorIconsRegular.gear, filled: PhosphorIconsFill.gear), label: 'Settings', style: StratumIconStyle.subtle, size: WidgetSize.large)`;
beside a row's own label, `StratumIcon.decorative(content: StratumIconContent.icon(PhosphorIconsRegular.bell))`.

**Key props:**

- **`content`** — a `StratumIconContent`; `StratumIconContent.icon(glyph, filled:)` takes the regular-weight glyph and
  its optional fill-weight twin. A tile style draws `filled`, and the regular glyph when `filled` is null.
  `StratumIconContent.emoji('😀')` takes one emoji, drawn as text in the platform's emoji font at the step's
  `ghostEmoji` size, or `tileEmoji` on a subtle or filled tile; the text scale never resizes it.
  `StratumIconContent.squareAvatar(initials: 'TH', color: StratumBadgeColor.blue)` nests a decorative
  `StratumSquaredAvatar`, and `StratumIconContent.circleAvatar(...)` a decorative `StratumCircleAvatar` (color default
  blue), sized to the box side: a subtle avatar under ghost and subtle, a filled one under filled. A given `image`
  (an `ImageProvider`) replaces the initials, which show while it loads and when it fails to load. The box itself is
  bare under every style (no fill, border, or padding), since the avatar paints its own look. At the `tiny` and `small`
  steps (also `extraTiny`) only the first grapheme of `initials` shows.
- **`label`** — the icon's screen-reader name, required in the main form; `.decorative` takes none. An empty `label`, emoji, or
  avatar `initials` fails an assert in a debug build.
- **`style`** — `StratumIconStyle.ghost` (default, the glyph alone in the primary icon color), `subtle` (a brand tint
  with a hairline border), or `filled` (a solid brand fill with a hairline border).
- **`size`** — `tiny` 16, `small` 20, `medium` 24, `large` 32, `huge` 48, or `extraHuge` 64 px square (null takes the
  theme default); `extraTiny` draws the tiny step. The box never fills its parent.
- **`customSize`** — a side in px for both axes (null draws the step); the box, a ghost glyph, and an avatar take it, and
  the content takes the largest step that fits it (the tiny step below 16 px). The text scale never resizes the box. A
  `customSize` wins over a `metrics` `side`.
- **`customStyle`** — a `StratumIconCustomStyle` with `background`, `foreground`, `borderColor`, and `radius`; each
  non-null field replaces the theme value. A ghost icon takes `foreground` only; avatar content ignores it, since the
  avatar paints its own look.
- **`metrics`** — a `StratumIconMetrics` (from `StratumIconMetrics.of(size)` and `copyWith`) that sets this icon's own
  `side`, `tileGlyph`, `ghostEmoji`, `tileEmoji`, and `padding` over its step's; null draws the step. The corner radius
  follows the theme's `radius` token of the step. A `customSize` wins over its `side`.

**Variants:** `style` ghost, subtle, and filled; `size` the six steps above.

**Slots:** —

**Responsive props:** —

**Accessibility:** The main form reads as one image named by `label`; the glyph is never read on its own. The
decorative form adds no node. The tile takes no tap, focus, or hover: the row that holds it owns them.

**Related:** `StratumArtworkImage` draws a flag or a logo; the avatars draw a person or an organization.

**Catalog path:** Display / Icons & Logos / Icon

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
illustration (use a theme asset slot), or a decorative icon (use a `PhosphorIcons<Weight>` glyph).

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

**Related:** `StratumIllustrationName` names the art; `StratumThemeAssetView` shows a theme's asset slots:
`splashScreen`, `loading`, and `logo`.

**Catalog path:** Display / Illustration

## Image placement and ratio

**When to use and not:** Place a picture from any `ImageProvider` in a box of a Figma ratio, cropped to cover it; not for
a playable clip, a QR code, or a person's profile photo.

**Short example:** `StratumImage(image: StratumNetworkImage(url), semanticLabel: 'Beach at dusk', ratio:
StratumMediaRatio.r16x9)` in a 320 px wide parent draws a 320 by 180 px box.

**Key props:**

- **`image`** — any `ImageProvider`: an asset, `StratumNetworkImage(url)` for a web address, or bytes in memory;
  null draws the box with no picture. The picture decodes at the box's size in device pixels, never at the file's full
  size, and is never stretched.
- **Picture size limit** — as in [Media viewer](#media-viewer), every component that draws a picture, avatar, chat, and
  theme assets included, shows its failed look for a header over 256 MiB decoded; a moving picture under it still plays.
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
  `StratumIconButtonCustomStyle`, lays its fields over the look the close button takes from the picture. A `background`
  or `foreground` set there wins over that look, and you answer for its contrast; leave both null to keep 4.5:1. On an
  opaque `background` with no `foreground` the X is on-color white; on a translucent one it follows the picture.
- **`metrics`** — a `StratumMediaMetrics` (`iconSize`, `gap`, `closeInset`) this picture draws in place of the one step
  it has; null draws that step, copy it with `StratumMediaMetrics.of(WidgetSize.medium).copyWith(...)`. A
  `customStyle`'s own `iconSize`, `gap`, or `closeInset` wins field by field. On a touch platform the close
  button still sits at least 12 px in, so its tap target stays inside the box.
- **`spinnerMetrics`** — a `StratumSpinnerMetrics` the loading spinner draws in place of its large step; null draws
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
  large spinner. One hash decodes once and is cached by its content, so list rows stay cheap.
- **`loadingLook`** — a `StratumMediaLoadingLook`, `spinner` by default: the preview above, else the `placeholder`, else
  the plain surface with a centered, not colored, large indeterminate spinner. `skeleton` fills the box with one
  shimmer and ignores the hash. Inside an enabled skeleton mode the whole box is one skeleton shape on the mode's shared
  shimmer. Reduced motion stops the spinner on a still arc and the shimmer on its base color.
- **`loading`** — true with no picture (`image` null) shows the loading look too. Over a shown picture, such as one your
  app uploads, it keeps the picture and blurs it, with no spinner in either `loadingLook`; the close button and any
  child stay sharp, and clearing the flag shows the picture sharp again. Over a failed picture the failed look, or the
  `placeholder`, stays with the large spinner centered on it. Nothing blurs while `loading` is false. A screen reader
  reads the alt text alone while the picture loads or shows, or the flag is set over a shown picture; the spinner, the
  skeleton, and the preview add no node and make no announcement. Each busy Image pays for one blur layer, so put many
  of them in a lazy list (`ListView.builder` or `GridView.builder`), never a plain `Column` of every row.
- **`StratumMediaLoadingLook`** — `spinner` (the default) or `skeleton`, for `loadingLook`.
- **`onRemove`** — a `VoidCallback`; set, the box shows one small shaded close button with the X glyph, 24 px drawn,
  12 px in from the top-end corner on Android and iOS (the theme's `media.close-inset` when larger), 8 px on desktop and web (top-left under right-to-left text, the glyph unmirrored). A tap, Enter, or Space runs
  it, also while `loading` holds or the picture failed; unset shows no button. The button reads the picture under it by
  itself, so wrap no `MediaGround` around the Image for it: a black X on a faint fill where the picture is bright, a white
  X on a strong fill anywhere else, while the picture loads, and once it failed. With a null `image` it is an on-color X
  on the shaded fill, a `placeholder` or not. Focused over a picture it shows a white and a black ring line. The button is
  the Image's one Tab stop and its tap target grows to the platform minimum without growing its drawn size. It shows
  `removeLabel` as its tooltip.
- **`removeLabel`** — the close button's name for a screen reader, read as a button; null reads the built-in
  "Remove photo" (English or Thai), and an empty text stops a debug build. Name what it removes, such as "Remove
  cover".
- **`themeMode`** — a `ThemeMode` the box, its placeholder, spinner, skeleton, and close button follow; null (the
  default) follows the nearest mode a component was given, else the app's.

## Web picture source

**When to use and not:** Give any Stratum widget that takes an `ImageProvider` a picture from a web address, with a
copy kept for the next visit; not for an asset or bytes in memory (use `AssetImage` or `MemoryImage`), and not for
the framework's `NetworkImage`, which keeps no copy of its own.

**Short example:** `StratumImage(image: StratumNetworkImage(url), semanticLabel: 'Beach at dusk')`; for a signed
address, `StratumNetworkImage(url, cacheKey: 'beach-42')`; for a private server,
`StratumNetworkImage(url, headers: {'Authorization': 'Bearer $token'})`.

**Key props:**

- **`url`** — the picture's web address; it is an `ImageProvider`, so it goes wherever `image`, `poster`, `logo`, or a
  media viewer item takes one. Device platforms keep a copy on disk (at most 200 pictures; one unused for 30 days is
  dropped); web uses the browser's cache.
- **`cacheKey`** — pass it when the address carries a token that changes (a signed address): addresses with the same
  `cacheKey` share one copy. The copy is keyed by `cacheKey` or `url`, never by `headers`: when the headers differ per
  user, give each user their own `cacheKey`. On web, a picture with no `headers` keeps the browser's cache, keyed by
  address, so `cacheKey` has no effect; with `headers`, `cacheKey` keys the in-session store. Leave it null otherwise.
- **`headers`** — pass them when the server needs them, such as a bearer token; they are sent on each download. On web
  they force a plain HTTP fetch, so the browser's image cache is skipped, and the server must allow those headers
  through CORS. A picture fetched with headers is still stored on disk without encryption: for a private picture that
  must stay off disk, pass another image source.
  They follow cross-origin redirects: send a credential in `Authorization` (a cross-origin hop drops it) or point `url`
  at the final host.
- No other cache setting exists; wire no cache package or cache folder of your own.

## QR code

**When to use and not:** Draw text your backend sends, such as a link or a ticket number, as a QR code a phone camera
reads; not for product numbers in bars, and not for a picture (use `StratumImage`).

**Short example:** `StratumQrCode(data: ticket.link)` draws a 200 px white card holding the code;
`StratumQrCode(data: ticket.link, customSize: 160)` draws it 160 px wide and 160 px high.

**Key props:**

- **`data`** — the text to encode. Null, empty, or longer than a QR code holds shows the error look; it never throws.
  A rebuild with the same data does not encode it again.
- **`logo`** — any `ImageProvider`, drawn at the center of the code. It takes at most 20% of the card's width, the quiet
  zone included, 40 px on a 200 px card, so a larger image shrinks to that and a smaller one keeps its size. A short
  text takes less: 10%, 15%, and 18.5% at QR versions 1 to 3, and 19% at version 13. The code draws no module within one
  module of that square, and a logo raises the error correction from level M to H so the code still scans. Null draws
  no logo. A logo that fails, or whose header declares over 256 MiB decoded, draws nothing and the code still
  scans.
- **`customSize`** — one value that sets both sides of the white card, modules and their quiet zone together; null is
  200 px, and a value below 120 draws at 120 px. A parent that gives less room shrinks the card, still
  square, while the state text and Refresh button keep their size. A value that is not finite stops a debug build.
- **Card** — the code draws as dark modules that join their neighbours, on a white card with the theme's `radius.lg`
  corners and a quiet zone of 4 modules. The colors are fixed in every theme and mode, so a dark app theme never
  inverts the code, and `themeMode` changes nothing on the card.
- **`loading`** — true shows a skeleton the size of the card, and wins over every other state.
- **`expired`** — true dims and blurs the code and shows "Code expired" over it. Pass `expiredText` to replace the text.
- **`onRefreshPressed`** — adds a Refresh button to the expired look; null draws none. Pass `refreshLabel` to replace
  its label.
- **`errorText`** — replaces the built-in "Can't show code" of the error look.
- **Strings** — `semanticLabel` replaces the name a screen reader reads for the code (built-in "QR code"); `expiredText`,
  `refreshLabel`, and `errorText` replace the text on screen and as read, the expired announcement included. A prop
  left null reads the built-in entry, Thai under a Thai app and English otherwise, so one prop leaves the others
  built-in.

**Related:** `StratumImage` for a picture.

## Barcode

**When to use and not:** Draw a product, coupon, or parcel number your backend sends as bars a scanner reads, with its
text under them; not for a link or a ticket (use `StratumQrCode`).

**Short example:** `StratumBarcode(data: coupon.code)` fills its parent's width with code128 bars 80 px high and the
text under them; `StratumBarcode(data: product.ean, type: StratumBarcodeType.ean13, customWidth: 240)` draws an EAN-13
240 px wide.

**Key props:**

- **`data`** — the text or number to encode. Null, empty, or data the picked type cannot hold, such as an EAN-13 with a
  wrong check digit or the wrong number of digits, or Thai letters or an emoji in `code128`, shows the error look; it
  never throws. An EAN-13, EAN-8, or UPC-A number one digit short gets its check digit added, and the text shows it.
- **`type`** — a `StratumBarcodeType`, `code128` by default: `code128`, `ean13`, `ean8`, `upcA`, `upcE`, `code39`,
  `code93`, `itf`, `itf14`, or `codabar`.
- **`showText`** — true by default; shows the data as text under the bars in the body token, under the light theme, and
  it grows with the text scale while the bars keep their size. False draws the bars alone.
- **`customWidth`** — the card's width; null fills the parent's width. A parent with no width limit, such as a `Row`,
  gives the bars 2 px per narrowest bar, quiet zones included. A parent with less room shrinks the card.
- **`customHeight`** — the bars' height alone; null is 80 px. The box grows taller for the text, so the card is taller
  than this value.
- **Card** — dark bars on a white card with the theme's `radius.lg` corners and a quiet zone of 10 narrowest bars on
  each end. The colors are fixed in every theme and mode, so a dark app theme never inverts the code, and `themeMode`
  changes nothing on the card.
- **`loading`** — true shows one skeleton as high as the code, the text line included, and wins over every other state.
- **`expired`** — true dims and blurs the code and shows "Code expired" over it. Pass `expiredText` to replace the text.
- **`onRefreshPressed`** — adds a Refresh button to the expired look; null draws none. Pass `refreshLabel` to replace
  its label.
- **`errorText`** — replaces the built-in "Can't show code" of the error look.
- **Strings** — `semanticLabel` replaces the name a screen reader reads for the code (built-in "Barcode"); `expiredText`,
  `refreshLabel`, and `errorText` replace the text on screen and as read, the expired announcement included. A prop
  left null reads the built-in entry, Thai under a Thai app and English otherwise, so one prop leaves the others
  built-in.

**Related:** `StratumQrCode` for a link or a ticket.

## Video poster box

**When to use and not:** Hold a clip's poster in the same box as `StratumImage`, with a placeholder while the clip has no
poster; not for a still picture (use `StratumImage`) or a QR code. It plays nothing on its own: a player goes in `child`.

**Short example:** `StratumVideo(poster: StratumNetworkImage(posterUrl), semanticLabel: 'Product tour', ratio:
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
- **`onRemove`** — the close button as on `StratumImage`, drawn above the child and every other layer. It reads the
  `poster` as there; with a `child` it always shows the white X on the strong fill, `poster` or none, and the child's own
  buttons keep their look. With no child it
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
- **`StratumKey.primary()`** — the platform's main shortcut modifier: Command on macOS and iOS (a browser on either
  included), Control on every other platform. The cap draws, speaks, and matches the key it stands for; a `label`
  replaces its text as on any modifier.
- **`StratumKey.character(String, {logicalKey})`** — a key by its character, case ignored. These spellings name their own
  keys: `Esc` or `Escape`; `Space` or a single space; `↑`, `↓`, `←`, `→`; `Return`, `Enter`, or `↵`; `Backspace` or
  `⌫`. A key also matches the character it types, so `StratumKey.character('?')` runs and sinks on Shift and /.
  `logicalKey` names the key for a press that types no such character, such as
  `StratumKey.character('1', logicalKey: LogicalKeyboardKey.numpad1)` for the keypad `1` alone. An empty character
  asserts in debug builds.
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

**Short example:** `const StratumShortcut(keyboardKey: StratumKey.character('K'))`; the cap sinks while the user holds K. For a cap that
stays still, `const StratumShortcut(keyboardKey: StratumKey.character('K'), pressesOnKey: false)`.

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
- **`pressesOnKey`** — true (default) sinks a `button` cap by its depth while its hardware key is down, and drops its
  shadow; a modifier matches either side, and a dimmed cap stays up. False, or a `subtle` cap, adds no keyboard handler.
  All caps share one handler, and the cap never handles a key event, so the app's shortcuts and a focused field get
  every key.
  While a person types in a focused text field, with no Command, Control, or Alt down, no cap sinks.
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
- **`pressesOnKey`** — true (default) sinks each `button` cap while its hardware key is down, so holding Command and S
  sinks both. In a group with a modifier, any other cap sinks only while every modifier of the group is down too, so
  typing its letter moves nothing; a modifier held alone sinks its cap, and a dimmed cap stays up. No cap sinks while a
  person types in a focused text field with no Command, Control, or Alt down. It never handles a key event. False adds no
  keyboard handler.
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
`darkKeys: true`. The cap sinks while the user holds Command; add `pressesOnKey: false` for one that stays still.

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
- **`pressesOnKey`** — true (default) sinks the cap 4 px while its hardware key is down, with its shadow gone, unless it
  is dimmed or a person is typing in a focused text field with no Command, Control, or Alt down; it never handles a key
  event. False adds no keyboard handler.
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
- **`pressesOnKey`** — true (default) sinks each cap 4 px while its hardware key is down, with its shadow gone. In a
  group with a modifier, any other cap sinks only while every modifier of the group is down too; a dimmed cap stays up,
  and no cap sinks while a person types in a focused text field. It never handles a key event. False adds no keyboard
  handler.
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
  narrower than its lead, padding, gaps, and close button plus the label's widest grapheme. It keeps the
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

**Short example:** `StratumTag(label: 'Jane Cooper', onRemove: () => setState(() => removed = true))`; with a lead,
`StratumTag(label: 'Design', lead: StratumIconContent.icon(PhosphorIconsRegular.star))`.

**Key props:**

- **`label`** — the picked value as the user knows it; empty asserts in debug builds. A label that does not fit ends in
  an ellipsis on one line, and wraps once the platform enlarges text.
- **`variant`** — `StratumTagVariant.shaded` (default), `outline`, or `ghost`.
- **`lead`** — a `StratumIconContent` before the label: a glyph, an emoji, or a square or circle avatar. The tag draws it
  as a decorative `StratumIcon` at the Icon step its size picks (24 px on a large tag, 16 px on a medium or small one)
  and hides it from the screen reader. **`leadStyle`** — `StratumIconStyle.ghost` (default), `subtle`, or `filled`. A
  chip style's `iconColor` tints a ghost glyph lead only; an avatar, an emoji, and a subtle or filled lead keep the
  Icon's own colors.
- **`maxLines`** — the label's line limit, with an ellipsis; null follows the text scale.
- **`onRemove`** — shows a close button, one Tab stop; the app removes the item. Activating it announces "Removed
  {label}", then calls `onRemove`.
- **`removeLabel`** — the close button's name; null reads "Remove {label}". Empty asserts in debug builds.
- **`size`** — `small`, `medium`, or `large` (null takes the theme default). **`disabled`** — reports disabled.
- **`customWidth`** — the width in logical px, finite and above 0, with the label centered. A narrower width wraps the
  label and grows the chip taller; `maxLines` wraps up to its limit and then ends in an ellipsis. The chip never draws
  narrower than its lead, padding, gaps, and close button plus the label's widest grapheme. It keeps the
  `size` step: only `customHeight` picks the inner step. A `customStyle` box width wins over it.
- **`customHeight`** — the least height in logical px, finite and above 0; wins over `size`. The chip grows past it with its
  text, and every other part keeps the largest step that fits it (the smallest step below it). The close button keeps its
  area. A `customStyle` box height wins over it.
- **`metrics`** — a `StratumTagMetrics` (`height`, `leadGap`, `closeGap`, `labelPaddingStart`, `labelPaddingEnd`,
  `leadStep`, `closeBox`, `closePaddingStart`, `closePaddingEnd`) this tag draws in place of its step's; null draws the
  step. A custom width or height sets the box and `metrics` the rest; a `customStyle` wins over both. The padding
  follows the theme's `space` tokens and the label size its body type scale.
- **`closeButtonMetrics`** — a `StratumBadgeCloseButtonMetrics` for the close glyph; null draws the step. Its `box` has no
  effect on a tag, which draws the `closeBox` of `metrics`. The tap area is a 24 px square, or the drawn box when larger,
  centered on the glyph, which sits off the box center where the tag's close paddings differ, at every chip height.
- **`customStyle`** — a `StratumChipStyle` (`box`, `labelColor`, `iconColor`) laid over the theme look, after the
  app-wide default for `StratumTag`. The close glyph rests at 0.6 opacity, under 3:1; set `iconColor` to a color that
  passes at that opacity.

**Variants:** `variant` outline, shaded, and ghost; `size` small, medium, and large.

**Slots:** —

**Responsive props:** —

**Accessibility:** One node that reads the label; the lead is hidden. The close button reads "Remove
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

**Short example:** `StratumCircleAvatar(name: 'Jane Cooper', image: StratumNetworkImage('https://example.com/jane.png'))`;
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
rest on the circle at 45 degrees, on a squared box on its corner, each inside a 2 px cut-out in the theme's page
background color.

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

## Divider

**When to use and not:** Separate rows, fields, or groups with a thin quiet line across the parent, optionally with a
word or a widget on it, such as "Or" between two sign-in methods; not the resize handle between a page's side pane and
its content (use the page layout's side divider).

**Short example:** `const StratumDivider()`; with a word, `StratumDivider(addon: StratumDividerAddon.caption('Or'))`;
down a row, `StratumDivider(axis: Axis.vertical)` inside a `RowLayout` of a bounded height.

**Key props:**

- **`axis`** — `Axis.horizontal` (default) spans the parent's width and needs a bounded width; `Axis.vertical` spans its
  height and needs a bounded height, such as a row inside an `IntrinsicHeight` or a box with a fixed height.
- **`addon`** — a `StratumDividerAddon`, or null for the bare 1 px line in the theme's default border color.
  `StratumDividerAddon.caption(text, place: ...)` (a `StratumDividerCaption`) puts text on the line at a
  `StratumDividerCaptionPlace`: `center` (default), `start`, or `end`, with the line on the open sides; on a horizontal
  divider start is the leading side, so right-to-left swaps start and end, and on a vertical one start is the top in
  every direction. A long caption wraps once the parent's width ends. `StratumDividerAddon.slot(child)` (a
  `StratumDividerSlot`) holds your widget at the center between two lines; it keeps its own size, tap, and label, and a
  child wider than the parent overflows it.
- **`customStyle`** — a `WidgetStyle` laid over the theme look: its `backgroundColor` colors every line segment, and
  every other field, such as `width` or `margin`, styles the divider as a whole.

**Variants:** `axis` horizontal or vertical; `addon` none, caption (three places), or slot.

**Slots:** `StratumDividerAddon.slot(child)`: any widget, at the center of the line.

**Responsive props:** —

**Accessibility:** The line adds no node to the semantics tree, takes no focus, and runs no motion. A caption reads as
one text node, and a slot child keeps its own semantics.

**Related:** The page layout's side divider is the draggable edge between panes.

**Catalog path:** Display / Divider

## AddressText

**When to use and not:** Show a long code that people check by its ends or compare, such as a wallet address, a bank
account number, a parcel number, or a transaction code. Not for an amount, nor for source code or a command. Do not
shorten a code on the screen that confirms a transfer, since two addresses can share both ends.

**Short example:** `const StratumAddressText('0x6885f05b7DD75c45812Bb8828c0F3E5592a74123', prefix: '0x', name: 'Wallet
address')` shows `0x6885…4123`; `const StratumAddressText('123-4-56789-0', startLength: 0, endLength: 6, layout:
StratumAddressTextLayout.full)` shows the whole number. A press copies the whole code, never the short form.

**Key props:**

- **`code`** — the whole code, the first argument. An empty one stops a debug build and draws nothing in release.
- **`layout`** — a `StratumAddressTextLayout`: `short` (default) shows the prefix, the start, `…`, and the end; `full`
  shows the whole code on one line and, with too little room, puts `…` just before the end. A code with nothing left to
  cut shows whole. With less room than the short form, the start is cut next, then the prefix; the end is never cut.
- **`fontSize`** — `FontSize.s10`, `s12`, `s14`, or `s16` (default). Any other size stops a debug build; release takes
  the nearest.
- **`prefix`** — the part drawn light in front, such as `0x`; not drawn apart when the code does not start with it.
- **`startLength`**, **`endLength`** — how many characters are strong at each end, 4 by default. A start of 0 draws no
  strong start; the end is at least 1.
- **`showCopyButton`** — false by default; true puts a tiny copy button after the code. While a mouse is connected the
  button keeps its place and shows on hover, on keyboard focus, and after a copy, so nothing moves. With no mouse, as on
  a phone, it takes no place, since a tap on the code copies; it always shows there when `copiesOnPress` is false.
- **`copiesOnPress`** — true by default: a press on the code copies it. In a row that opens something, pass false: with
  the button, the button alone copies and the row takes every other press; with no button, the code is plain text that
  takes no press and no focus.
- **`name`** — what the code is, read before it and named by the copy action, such as "Copy Wallet address".
- **`onCopied`**, **`onCopyFailed`** — run once the clipboard took or refused the code; the second gets the error. A web
  page without HTTPS has no clipboard, so every copy fails there. Neither runs when the code changed or left the
  screen before the clipboard answered. Show no message of your own, as the widget already does.
- **`copyLabel`**, **`copiedLabel`**, **`copyFailedLabel`** — replace the built-in "Copy" (with the name), "Copied", and
  "Copy failed", in English or Thai.
- **`customStyle`** — a `WidgetStyle` laid over the box around the code and its button.
- An empty `prefix`, `name`, or label text stops a debug build; pass null to leave it out.

**Variants:** `layout` short and full; `fontSize` the four sizes.

**Slots:** —

**Responsive props:** —

**After a copy:** "Copied" shows for 1.5 s in a tooltip at the code, with a check on the button, or "Copy failed" with no
check. It outlasts the pointer and the focus; Escape, another tooltip, or the code leaving the screen closes it. Another
press starts the time again.

**Accessibility:** The screen reader reads the name, then the whole code character by character, however little shows, as
a button whose action is the copy; it hears "Copied" or "Copy failed", and focus does not move. The code and its button
are one Tab stop, and Enter or Space copies. With `copiesOnPress` false the code reads as plain text and the button is a
control of its own. The press target takes the platform's least size in the layout, 44 px on iOS, 48 on Android, and 24
on desktop and web, so leave no gap for it yourself. A cut code shows whole in a tooltip on a pointer rest, a long press,
or keyboard focus, its own or that of a row around a plain code; the tooltip needs an `Overlay` above. A cut code joins
no text selection, so a selection never copies the short form; a whole one does, unless it holds right-to-left letters
or digits. In right-to-left text the code still runs left to right, stands at the start edge, and has its button on the
end side. The platform's bold text setting draws every part bold.

**Related:** `StratumFile` shortens a file name and keeps its extension.

**Catalog path:** Display / Text and Number / Address text

## File

**When to use and not:** Show an attachment or a download as a mark beside its name, such as a row in an upload list;
not an image the user should see (use `StratumImage`). `StratumFileIcon` is the mark alone, with no name.

**Short example:** `const StratumFile(name: 'budget.xlsx', details: '2.4 MB · 3 May')`; as a button,
`StratumFile(name: 'Contract.pdf', onPressed: open)`.

**Key props:**

- **`name`** — the file name, such as `budget.xlsx`. The extension after the last dot, compared without case, picks the
  mark: a known one shows that format's label in its color (PDF, DOCX, XLSX, and so on). Any other name shows the glyph
  of `kind`, or the plain file glyph when `kind` is null. A long name shortens in the middle on one line and keeps its
  extension, and the shortened name shows in full, extension included, in a tooltip on a pointer rest, on a pressable
  item's keyboard focus, or on a long press, which never presses the item. The tooltip needs an `Overlay` above the
  file, as an app's `MaterialApp` or `WidgetsApp` gives. Hidden and text-direction characters are never shown or read,
  and a name with nothing visible left shows the kind word, so pass a stranger's file name as it is.
- **`kind`** — a `StratumFileKind`: `bitmap`, `vector`, `video`, `docs`, `spreadsheet`, `music`, `code`, or `other`; the
  glyph and tint of a name with no format mark.
- **`style`** — a `StratumFileStyle`: `outline` (default, a tile that is white in every theme, with a hairline),
  `shaded` (a tinted tile with the label on a solid chip), or `accent` (a tile filled with the format's color). It has
  no effect at the small steps.
- **`details`** — the line under the name, such as a size and date, shown as given and wrapped at a large text scale;
  null or blank hides it.
- **`size`** — `extraTiny`, `tiny`, and `small` draw the small step, the kind's glyph alone (20 px) with the name in the
  small text; `medium` and up draw the 32 by 40 tile. **`customHeight`** — the mark's height in logical px; the width keeps
  the step's ratio, and it picks the step. It sets no width.
- **`metrics`** — a `StratumFileMetrics` (`markWidth`, `markHeight`, `isGlyphOnly`; `StratumFileMetrics.of(size)` and
  `copyWith`) this file draws in place of its step's.
- **`onPressed`** — makes the whole row one button: a focus ring, one Tab stop, Enter or Space to press. Null leaves the
  row inert. While `loading`, the row takes no tap and no focus, and a row that held focus takes it back when loading
  ends.
- **`loading`** — a skeleton of the mark and the name on one shimmer, fading to the file on the theme's `normal` motion
  and swapping at once under reduced motion.
- **`kindLabel`**, **`semanticsLabel`**, **`loadingLabel`** — replace the built-in kind word, the whole-row reading, and
  the loading word; null or blank reads the built-in text.
- **`customStyle`** — a `WidgetStyle` laid over the row's theme look.

**Variants:** `style` outline, shaded, and accent; `size` the two steps; `loading`.

**Slots:** —

**Responsive props:** —

**Accessibility:** The row reads as one node, "name, kind word, details", with the whole name even when a narrow row
shortens it; the kind word is built in, in English and Thai, and the mark is hidden. With `onPressed` it reads as one
button. While loading it reads the loading word. The name measures at the platform's bold text weight.

**Related:** `StratumFileIcon(file: 'report.pdf')` draws only the mark of a name or a bare extension (`outline` or
`shaded`; `accent` is refused; an unknown extension draws a blank page), decorative unless `semanticsLabel` is given, and `loading` draws its skeleton;
`StratumImage` shows a content picture.

**Catalog path:** Display / File / File, File Icon

## Steps

**When to use and not:** Show where the user is in a short, ordered flow, such as a checkout, as a mark per step joined
by connectors; not a flow with no fixed order (use tabs or a list).

**Short example:**
`StratumSteps(steps: [StratumStep(title: 'Cart', status: StratumStepStatus.completed), StratumStep(title: 'Shipping',
status: StratumStepStatus.current), StratumStep(title: 'Payment')])`.

**Key props:**

- **`steps`** — the `StratumStep`s in order; a step reads its axis, size, and position from the `StratumSteps` above it,
  so it only draws inside one.
- **`axis`** — `Axis.horizontal` (default) puts the steps in columns of equal width, the mark above its title, and
  fills the width; each column needs at least the mark's side. `Axis.vertical` stacks them with the connector down the
  mark column. Both need a bounded width.
- **`size`** and **`style`** — Figma draws `large` with `StratumStepStyle.number` (default) or `icon`, `medium` with
  `icon` or `dot`, and `small` with `dot` or `icon`. Marks are 24 px (large number), 40 (large icon), 24 (medium icon), 8 (dots), and 16 (small icon). Any other pair stops a debug
  build, and a release build draws the size's first style. **`customSize`** — the mark's side; the title text and gaps
  take the largest step whose mark fits it, else the smallest.
- **`colored`** — true (default) takes the brand look; false the neutral, black look.
- **`StratumStep.title`** — the step's name; **`subtitle`** above it and **`description`** under it are optional;
  **`content`** is a widget under the text, as wide as the text column.
- **`StratumStep.status`** — a `StratumStepStatus`: `incomplete` (default), `current`, `completed` (a check, and a
  colored connector after it; under the icon style at the medium and small sizes, a check badge on the icon's
  bottom-end corner instead), or `disabled` (faded).
- **`StratumStep.icon`** — what the icon style shows; null shows a chat bubble. **`loading`** swaps the mark for a
  spinner, and **`feedbackState`** takes only `FeedbackState.warning` or `negative`: the icon style shows its own icon
  in the feedback color, the number and dot styles draw a circle icon (`PhosphorIconsFill.warningCircle`,
  `PhosphorIconsFill.xCircle`, and `PhosphorIconsFill.checkCircle` for a completed step), never a text glyph, so a theme font cannot change it: 16 px
  on the number style, 14 px on the dot style. A dot step's spinner is 16 px. On the horizontal axis a dot step with a
  sign or a spinner takes a 14 px mark slot, so its connector starts 16 px in (a plain dot's starts 10 px in); the sign
  is drawn past the 8 px dot and the row height stays 8. Loading wins over feedback, and feedback
  over status. The icon style with a warning or negative state needs a `description` naming the problem; a debug build
  asserts without one.
- **`StratumStep.onPressed`** — null (default) keeps a display-only step; set, the step's mark and text are one press
  target that moves the user to that step. A disabled or loading step takes no press even with it set, and `content`
  stays outside the target. A pressable step grows to the platform touch target (48 px tall on Android, 44 on iOS, 24 on
  desktop and web), as `StratumFile` does, so make every step of one list pressable, or none, when even spacing matters.
  On the horizontal axis each pressable step also needs a column as wide as that touch target, so a list of 8 steps
  wants at least 384 px on Android; a narrower column is still one target at its own width, so keep each column at 24 px or more.
- **`statusLabel`**, **`stateLabel`**, **`positionLabel`**, **`semanticsLabel`** — replace the built-in status word,
  loading or feedback word, position phrase, and whole-step reading.
- **`StratumStepsMetrics`** — the lengths of one size and style step (`markSide`, `connectorThickness`, gaps, title
  type); `StratumStepsMetrics.of(size, style)` gives Figma's, and `stylesOf(size)` lists what a size draws.
- **`customStyle`** — a `WidgetStyle` laid over the list's theme look.

**Variants:** `axis` two; `style` number, icon, and dot; `size` large, medium, small; `colored`; five states of a step.

**Slots:** `StratumStep.content`: any widget under the step's text.

**Responsive props:** —

**Accessibility:** The steps read as a list and each step as one item, such as "Step 2 of 4, Shipping, current"; the
mark and connectors are hidden. A step with `onPressed` reads as one button with that label and takes focus in step
order, a tap, Enter, and Space (a disabled or loading one reads as a disabled button with no focus); a step without it
adds no Tab stop. A status change crossfades the mark and recolors the connector, at once under reduced motion; a
loading step holds a still arc. Completed and loading show a glyph or a word besides color: a completed medium or small icon step
adds the check badge on its icon. Under the number and dot styles warning and error do too, and under the icon style
the description states the problem.

**Related:** `StratumSpinner` for a standalone waiting mark.

**Catalog path:** Display / Steps

## Chart and graph

**When to use and not:** Plot values over a period as lines (`StratumLineChart`), as bars (`StratumBarChart`), or as the
parts of one whole (`StratumPieChart`, or `StratumShareBar` where a pie has no room); `StratumChartBarItem` is a single share from 0 to 100 percent,
`StratumChartLegend` names a series, `StratumChartArrowDiff` shows a change, `StratumSparkline` shows which way a
number has moved, beside the number or in a table row, and `StratumTrendText` says how far it moved and since when, under
a main number. Not a table of exact figures.

**Short example:**
`StratumLineChart(series: [StratumLineSeries(points: [StratumLinePoint(date: DateTime(2026, 3, 1), value: 4),
StratumLinePoint(date: DateTime(2026, 3, 9), value: 9)], color: ColorEnum.brand, label: 'Orders')], from:
DateTime(2026, 3, 1), to: DateTime(2026, 3, 31))`; a bar chart takes `bars: [StratumBar(label: 'Mon', value: 4)]`, a pie
chart `slices: [StratumPieSlice(label: 'Direct', value: 28, color: ColorEnum.brand)]`.

**Key props:**

- **`StratumLineChart.series`** — the `StratumLineSeries` to draw: its `points` (each a `StratumLinePoint` with a `date`
  inside the period and a `value`), `color`, `showArea` (a fading fill under the line), and `label`, which names the
  line in the card of a date, and to a screen reader when the chart has two or more (null shows the value alone and
  reads "Series 1", "Series 2"; an empty label asserts).
  **`from`** and **`to`** — the first and last day of the period, which runs from the start of `from` to the end of `to`: a
  point at any hour of the `to` day is inside and sits by its time of day; a point outside the period fails a debug
  assert and is left out in release. Series
  share one value range that spans every value and zero.
- **`StratumLineChart.curve`** — a `StratumLineCurve` for every line of the chart: `linear` (the default), or `step` for
  a value that holds until it changes, such as a balance or a price. In steps the line and its fill stay level until
  the next point, then jump; the last value runs on to the end of the period, or of today's day when `today` marks it,
  and the `showDiff` marker stands at that end. One point draws a level line.
- **`StratumLineChart.showDots`** (default `false`) — a dot in the line's color at each change: in steps each point
  whose value differs from the one before, else each point but the first. None draw while loading.
- **`StratumLinePoint.pinnedLabel`** — words that stay by one point with no pointer, for the one or two points that need
  a reason: `StratumLinePoint(date: DateTime(2026, 3, 21), value: 1220, pinnedLabel: StratumChartPointLabel(text:
  r'+$1,000 auto top-up', color: StratumTrendColor.positive))`. Write the signed amount, then the event, in about four
  words; an empty `text` asserts. `color` is a `StratumTrendColor`: `positive`, `negative`, or `neutral` (the default),
  by what the event means to the reader. The words stand above a dot of their own, or below it with no room above, on
  one line that ends in an ellipsis when wider than the plot. When they would meet the words of an earlier point, the
  `showDiff` marker, or the today card on both sides, they hide and the dot stays; a screen reader reads them all the
  same. Words that would lie on the dot of another label move to the other side of their own when it is clear. None
  draw while loading.
- **`StratumBarChart.bars`** — `StratumBar`s in order: `label` (it heads the bar's card and leads the reading), `value`, and an
  optional `color` over the chart's **`color`** (default `brand`). **`from`** and **`to`** name the period the bars
  cover. A negative bar hangs down; a value that is not finite draws as zero. **`showBackground`** (default `false`)
  draws a gray track as tall as the plot behind each bar. Each bar takes 70% of its place, 12 px at least and
  **`maxBarWidth`** (default `40`, a finite number above 0) at most; bars too many for 12 px narrow down instead.
  The loading bars take the same widths.
- **`StratumBar.downValue`** — a second amount that hangs down from the zero line in the same place, such as an
  expense under an income: `StratumBar(label: 'May 2026', value: 7000, downValue: 4000)`. Give both amounts at or
  above zero (below zero asserts, and draws as zero in release); the axis counts the lower half below zero, and one
  track stands behind both. Its color is the bar's **`downColor`**, else the chart's **`downColor`** (default
  `red`). **`seriesLabel`** and **`downSeriesLabel`** name the two amounts in the card and to a screen reader, as "May 2026, Income
  7,000, Expense 4,000"; with null it reads the amounts alone, the up one first, and an empty text asserts.
- **`StratumPieChart.slices`** — `StratumPieSlice`s (`label`, `value`, `color`) drawn as a donut, clockwise from three
  o'clock; a slice of zero, negative, or non-finite value draws nothing. It reads and selects as a line or bar chart
  does, with the same `showHover`, `tooltip`, `controller`, `onHighlightChanged`, `onSelectionChanged`, `readerLabel`,
  and `formatValue`. The slice at the pointer's angle is read, and the hole reads nothing. It stays full while the others
  fade to 40%; the selected one does too, and is thicker toward the center. The place of
  a slice is `StratumChartPlace.slice(index)`, with the index in `slices`, also for its `StratumChartLegend` entry. **`customSize`** sets the side of the round
  chart.
  - **`StratumPieSlice.parts`** — what a slice is made of, `StratumChartPart`s (`label`, `value`, and `parts` once
    more): `StratumPieSlice(label: 'Food', value: 12000, color: ColorEnum.blue, parts: [StratumChartPart(label:
    'Groceries', value: 7000), StratumChartPart(label: 'Eating out', value: 5000)])`. The parts stand in a second ring
    inside the slice's angles, in shades of its color, and their own parts in a third ring; a slice with none leaves its
    place there empty, and pointing there reads that slice. The values of the parts add up to their item's, else a debug
    build stops, as it does on a fourth level.
  - The place of a part is `.slice(index, part: 1)`, and of a part of that one `.slice(index, part: 1, subpart: 0)`. The
    part read stays full, with the slice it belongs to and the parts it holds, while the others fade; a selected part
    alone is thicker. The center or the card names the part alone, with the slice's `icon` in the part's shade. Legend
    entries name the slices: one looks read while a part of its slice is read or selected, and a tap on it selects the
    slice.
- **`StratumPieChart.detail`** — a `StratumPieDetail`, where the chart names the slice read, or with none read the
  selected one: `center` (the default) in the hole of the ring, or `tooltip` in a card above the ring, never both. The
  center shows the slice's `icon` (`StratumPieSlice(label: 'Food', value: 12000, color: ColorEnum.blue, icon:
  Icon(PhosphorIconsRegular.forkKnife))`, drawn in the slice's color), its label, its value, and its share. The card
  shows **`periodLabel`** (`periodLabel: 'March 2026'`; an empty text asserts), the label, and the value.
- **`StratumPieChart.center`** — a `StratumPieCenter` for the hole of the ring: `center: StratumPieCenter(label:
  'Total', value: 24000)`. It shows nothing with `StratumPieDetail.tooltip`, while `loading`, and with no data.
  - **`label`** and **`value`** — what shows while no slice is read or selected; `formatValue` words the value, and an
    empty label asserts. Without them the hole is empty at rest. A screen reader skips them, so put a total into
    `semanticsLabel` too.
  - **`size`** — `WidgetSize.small`, `medium`, or `large`, meant for a hole of about 112, 200, and 280 px (the hole is
    80% of the side with one ring, 63% with two, and 43% with three). Leave it out: the chart takes the largest one in which its widest value clears the ring,
    one for all slices, and steps down for larger text. When none fits, the card names the slice instead, so keep
    `tooltip` and an `Overlay`, or shorten the values with `formatValue`. A size you set stays, even where a value is
    cut.
  - **`showPercent`** (default `true`) — shows the share; the small size never does.
  - Stack no words of your own in the hole: the chart draws there too. Move them to `center`, or set
    `detail: StratumPieDetail.tooltip`.
  - **`slotBuilder`** — a widget of your own in place of the lines, for each slice and, with a null hit, at rest;
    return null to keep the lines, or the card where they have no room: `slotBuilder: (context, hit) => hit == null ?
    null : SliceDetail(place: hit.place)`. It is to look at only: no pointer, no focus, and a screen reader skips it. It
    is cut at the ring.
- **Line and bar grid** — **`layout`** a `StratumChartLayout` (`full`, or `compact` with fewer rows and no numbers);
  **`showNumbers`**, **`showGridRows`**, **`showBaseRow`**, **`showTopDates`** and **`showBottomDates`** (the first and
  last date, one row above and one below the plot); **`formatValue`** words the numbers and the reading, such as with a
  unit; **`customHeight`** replaces the frame's default height (`StratumChartMetrics` `fullHeight` 268, `fullMirroredHeight` 474,
  `compactHeight` 150, `compactMirroredHeight` 300; a value below zero, or a `downValue` above it, picks the mirrored height, so the data's sign
  sets the direction and a data change across zero changes the height at once). The frame
  keeps that height and never grows: a date label shows two lines at most and ends in an ellipsis; the change marker
  gives way in a frame shorter than its percent, whether `customHeight` or the parent's tight height sets it, and the
  summary still reads the change; when the date rows would leave the plot under half the frame, or the today card would
  cover them, the top date row hides first, then the bottom one.
- **`today`** (line and bar) — a day to mark inside the period with a dashed line, an arrowhead, and a card;
  **`todayLabel`** replaces the word. With no room up to the plot's end edge the card sits below the line, or above it
  with no room below. On a zero line at the plot's bottom the card stays centered on the line,
  moving up only as far as needed to stay clear of the bottom dates. A bar chart with one bar a day ends the line at the
  middle of today's bar.
- **`showDiff`** (line, default `false`) — marks the change of the first series from its start value to its last value:
  a dashed arrow from the level of the one to the level of the other, so its length is the difference on the axis, and
  the signed percent at the tip end, its box starting at the tip. The start is the first point in the period, or **`compareValue`** when given (such as
  last month's value); without `showDiff` only the change in the card counts from `compareValue`. The value range takes in the start and keeps room for the
  percent so it crosses no line, which may add ticks, below zero too; the frame height does not change, and a chart
  with values below zero keeps its axis symmetric. When a
  line leaves the percent no room beside the tip, it sits at the foot end, so it stays at the arrow; with lines across
  both ends it takes the one it moves less from. A short chart gives up date rows for that room. One too short even
  without them (under about 50 px with values below zero and 25 px without at normal text size,
  90 px and 45 px at twice that) keeps its axis, and the
  percent may then meet the line. The percent keeps clear of the series lines, not of the today line or its card. A
  change too short for the arrow's head shows the percent alone. No point, one point with no `compareValue`, and a start of 0 or
  one that is not finite draw none.
- **`threshold`** (line and bar) — a `StratumChartThreshold` that draws a dashed line across the plot at a value that
  matters: `StratumChartThreshold(value: 250, label: r'Auto top-up at $250')`. The `label` stands on one line above the
  line's start, or below it with no room above, and ends in an ellipsis when cut; null draws the line alone. `color` is
  a `StratumChartThresholdColor`: `warning` (the default) for a point that needs care, `negative` for a limit nobody
  should cross, `positive` for a goal, `brand` for a line in the app's own color, `neutral` for a plain comparison.
  The color says nothing by itself, so let the label name the line. The value range grows by whole ticks to take the
  value in, and a value below zero mirrors the axis. A value that is not finite, no data, and `loading` draw none. The
  summary ends with the label, or "Threshold 250" without one, where **`thresholdLabel`** replaces the word; an empty
  text asserts. The percent of `showDiff` takes the other end of its arrow when it would lie on this label and is clear
  there; it does not keep clear of the line itself.
- **`loading`**, **`loadingLabel`**, **`noDataLabel`** — a shimmer plot held still under reduced motion, and the words
  read while loading and with no data; the grid still draws, empty.
- **`chartTypeLabel`**, **`semanticsLabel`** (and **`upLabel`**, **`downLabel`** on the line chart) — replace the type
  word, the whole summary, and the change phrases; an empty text asserts.
- **`readerLabel`** (line and bar) — the name of the node a screen reader steps through the items with, in place of
  "Read values": `readerLabel: 'Daily sales'`; an empty text asserts.
- **`showHover`** (line and bar, default `true`) — a pointer reads the chart with no setup. A mouse reads the item it rests
  on: on a line chart the nearest date (in steps, the last date before it), on a bar chart the bar whose place it is
  over. A finger or a pen reads by a tap or a sideways drag, with a light haptic tick at each new item, and what it read
  stays until a press elsewhere, a scroll of the page, or data without it. A date gets a dashed line and a dot on each
  line with a value there; a bar gets a gray band behind it; `tooltip` adds a small card. A tap still reaches a parent's own `onTap` and a vertical
  drag scrolls the page, while a sideways drag stays with the chart, not with a swipe page around it. The keys read too,
  as under Accessibility, and a mouse on a tied `StratumChartLegend` entry reads its item. `false` turns all of this
  off, the legend entry too. A chart that only reads shows the arrow cursor, also inside a card that shows the hand. While `loading` and with no data nothing is read.
- **`tooltip`** (line and bar, default `StratumChartTooltip()`) — the small card by the item read, which the chart fills
  and places. A line chart shows the date as its axis does (with the time when two points share a day), a row for each
  line with a value there, and with one line the change from `compareValue`, else from the first point; a bar chart shows
  the bar's label and its value, or both amounts. Name the one line or the bars too (`StratumLineSeries.label`,
  `seriesLabel`), or the row shows its dot and value alone. The words of a `pinnedLabel` come last when the chart hides
  them or the card covers them. The card stands beside the item for a mouse, a key, a screen reader, and an item the app sets, and above the
  plot for a finger and on a `compact` chart; it lies over the page in the nearest `Overlay`, so no scroll view cuts it,
  and with no `Overlay` none shows. Null shows no card, while the marks and `onHighlightChanged` work as before.
  - **`showDate`**, **`showChange`** (default `true`) — leave out the first line or the change.
  - **`formatDate`**, **`formatChange`** — word the date and the change in percent; the chart's `formatValue` words the
    values.
  - **`slotBuilder`** — a widget of your own under the values of each item, null for none:
    `tooltip: StratumChartTooltip(slotBuilder: (context, hit) => DayDetail(day: hit.date))`. It is to look at only: no
    pointer, no focus, and a screen reader skips it, so keep an action or a fact found nowhere else out of it. It gets
    the card's width; wrap one that sizes itself by a `LayoutBuilder` in a `SizedBox` with a width.
- **`onHighlightChanged`** (line and bar) — called with the `StratumChartHit` a pointer, a key, or a screen reader reads and with null when it clears:
  `onHighlightChanged: (hit) => setState(() => _read = hit)`. New values of the same item call nothing. Of two charts on
  one `controller`, the one that read hears null when the other one reads instead or Escape clears the item. Escape
  on an item the app set calls with null too. A chart that leaves the page calls nothing.
- **`onSelectionChanged`** (line and bar) — lets the user pick an item, and is called with its `StratumChartHit`, or with
  null when the pick clears: `onSelectionChanged: (hit) => setState(() => _picked = hit)`, then show your own detail of
  `_picked`. A click, a tap, Enter, Space, or a screen reader's double tap picks; the same again, Escape, or data without
  the item clears. A picked date has a solid line and a ring around each dot; a picked bar has a stronger band and the
  other bars fade to 40%. The card names the picked item while no other one is read. With the callback the chart takes
  the tap, so a parent's own `onTap` does not run; leave it null inside a card that opens on a tap. With
  `showHover: false` a tap still picks and the keys still move the mark, with no card, and `onHighlightChanged`
  hears only null, when an item the app set ends by Escape or by data without it. A
  chart that leaves the page, as behind a "Chart / Table" switch, calls nothing and forgets its pick: give it a
  `controller` to keep `_picked` and the chart the same.
- **`controller`** (line and bar) — a `StratumChartController`, for an app that sets the item itself
  (`controller.highlighted = StratumChartPlace.date(point.date)`, the exact moment of a point: with points at 14:30 the
  day alone shows nothing) or gives one to two charts, which then mark the same item,
  or to a chart and its `StratumChartLegend` entries. An item that new data takes from one of two charts stays while the other has it. A
  place the app sets shows with `showHover: false` too and calls no `onHighlightChanged` until a pointer, a key, or a screen reader takes it over, or it ends;
  a place the data lacks shows nothing. Each of the two charts shows its own card. `controller.selected` picks an item the
  same way: its look shows with no `onSelectionChanged` too, and setting it calls none. A pick on one of two charts shows
  on both and calls back on that one alone, with null too when the other one clears it or picks another item.
- **`StratumChartController`** — holds the `highlighted` and the `selected` item of a chart, each a `StratumChartPlace`
  or null, and tells its listeners when one changes; make it in a `State` and dispose of it there. A `selected` item
  shows its mark, and its card while none is read and `showHover` is on. A place is `StratumChartPlace.date(date)` on a line chart, `.bar(index)`,
  `.slice(index, part: 1, subpart: 0)` (a `subpart` with no `part` asserts), or `.series(index)` for a whole line, with
  each index as the app gave the data; places with equal fields are equal. `StratumChartHit` is a place with its
  `date`, `label`, and `values`, each a `StratumChartHitValue` (`seriesIndex`, `seriesLabel`, `index`, `value`,
  `color`, `change` in percent, `share` from 0 to 1). For a part of a slice or a share `index` is its index among the
  parts it stands with, and `color` its category's, not the shade it draws in.
- **`StratumChartLegend`** — `label`, an optional `value` text you format, `color`, `size`, `loading`: a dot in the
  series color, the label, and the value; one per series beside the chart. `size` is `WidgetSize.small` (the default,
  12 px text) or `WidgetSize.medium` (14 px text and a 12 px dot), for a large chart or reading from farther away.
  `customWidth` sets the width and `customHeight` the least height, which the entry grows past with its text; a height of
  24 px or more draws the medium step.
  - **`controller`** and **`place`** — tie the entry to a line, bar, or pie chart or a share bar: give both the chart's
    `controller`, and the entry the item it stands for, `.bar(index)`, `.slice(index)` for a slice or a share, or
    `.series(index)` for a whole line. One without the other asserts.
    `StratumChartLegend(label: 'Income', color: ColorEnum.blue, controller: _chart, place: const
    StratumChartPlace.series(0))`. A mouse on the entry or on the item lights both, and the other tied entries fade to
    40%; an entry of a line fades the other lines too. A read date fades no entry, as it holds every line. The entry of
    the selected item has a border. Both callbacks of the chart hear a line as a `StratumChartHit` with its `label` and
    all of its points.
  - When a chart on the controller has an `onSelectionChanged`, a tap on the entry selects the item and the same again
    clears it; the first such chart with the item hears it, so write no `onTap` of your own around the entry. The entry then takes
    44 px on iOS, 48 px on Android, and 24 px elsewhere at the least, so leave the row that room.
- **`StratumChartArrowDiff`** — `percent` (finite, such as 1.54): a dashed arrow, rising in the positive color or
  falling in the negative one, with the signed text; a change that rounds to zero draws no arrow. `upLabel`,
  `downLabel`, `noChangeLabel` replace the reading. On its own the arrow is `StratumChartArrowDiff.arrowHeight` (54)
  tall, since it has no axis; a line chart's `showDiff` marker draws its own length.
- **`StratumChartBarItem`** — `percent` (0 to 100), `color`, `showBackground` (the gray track), `selected`, `loading`,
  and `customWidth` (12 to 40 px; unset, 12 px or the width the parent gives).
- **`StratumSparkline`** — `values` (the real values, first to last: the lowest sits at the bottom, equal values or one
  value draw a flat line in the middle, a value that is not finite is left out, and no value draws nothing in the same
  box), `trendColor` (`StratumTrendColor.positive`, `negative`, or `neutral`, the default: whether the move is good, not
  which way it goes), `size` (`WidgetSize.medium`, 32 by 12 px, or `small`, 24 by 9 px, both sides in `StratumSparklineMetrics.of(size)`), `customWidth` (the length; the
  stroke stays 1.5 px), and `semanticsLabel` (without it a screen reader skips the line). Right-to-left text runs it
  from the right. It has no axis, label, card, or motion.
- **`StratumTrendText`** — a mark, a signed number, and a note on one line: `StratumTrendText(number:
  StratumNumberText(8, suffix: '%', decimals: 0), values: costs, trendColor: StratumTrendColor.negative, note: 'vs last
  month')`. `number` is a `StratumNumberText`, a value or a `.formatted` one with its `sign`; the trend reads its
  value, unit, words, `isCompact`, `isApproximate`, `isHidden`, and `loading`, and sets the size, color, mono font, sign,
  and arrow itself. The number's `fontSize`, `textColor`, `isMono`, `signDisplay`, `showTrend`, `isRolling`, `isSelectable`,
  `themeMode`, and `customStyle` are not read, so it never rolls. A range asserts. `mark` is a `StratumTrendMark`: `line` (the default) through `values`, and nothing
  when there are none; `arrow`, which follows the number's sign; or `none`. `trendColor` colors the mark and the number
  together by whether the move is good; a number that shows as zero is neutral, with no sign and no arrow, and a
  `.formatted` number with no `sign` asserts in the positive and negative colors. `fontSize` is `FontSize.s14` (the
  default), `s12`, or `s10`; any other asserts. `style` is a `StratumTrendTextStyle`: `ghost` (the default) is text for
  lists and tables, `subtle` a tinted badge for a card, and `filled` a solid badge for the one change that must stand
  out; an arrow sits in the badge and a line stays outside. The `note` goes to the next line when there is no room, and an
  empty one asserts. For a missing earlier period give a null value, never 0: it shows `--` and the note. `loading`
  shows one skeleton bar. A compact number opens no tooltip here.
- **`StratumShareBar.shares`** — 2 to 6 `StratumShare`s (`label`, `value`, `color`), drawn as one low bar from the
  start side in the order given: `StratumShareBar(shares: [StratumShare(label: 'Food', value: 4800, color:
  ColorEnum.blue), StratumShare(label: 'Rent', value: 12000, color: ColorEnum.violet)])`. Give amounts; the bar works
  out the shares. More than six assert, so group the smallest into one named "Other". A part stays at least 8 px
  wide while there is room, and a value that is zero, negative, or not finite draws nothing. `size` is the height:
  `WidgetSize.small` 8 px, `medium` 16 px (the default), or `large` 32 px, as in `StratumShareBarMetrics.of(size)`. The
  bar fills its parent's width, which must be bounded, unless `customWidth` sets the length; `customHeight` sets the height. `formatValue` words the
  values in the card and for a screen reader, and `loading`, `loadingLabel`, `noDataLabel`, `chartTypeLabel`, and `semanticsLabel`
  work as on the charts. It draws no legend, so put a `StratumChartLegend` for each share beside it. For progress use
  `StratumProgressBar`, or `StratumSegmentedBar` for stages.
  - **`StratumShare.parts`** — what a share is made of, 1 to 6 `StratumChartPart`s (`label`, `value`, and `parts` once
    more): `StratumShare(label: 'Food', value: 12000, color: ColorEnum.blue, parts: [StratumChartPart(label:
    'Groceries', value: 7000), StratumChartPart(label: 'Eating out', value: 5000)])`. The parts stand in a second row
    inside the share's width, in shades of its color, and their own parts in a third row; a share with none leaves its
    place there empty. Each row is as high as `size` says, 4 px from the next, so the bar is 20, 36, or 68 px high with
    two rows and 32, 56, or 104 px with three, while `customHeight` is the height of the whole bar. The values of the
    parts add up to their parent's, else a debug build stops, as it does on a seventh part in one parent and on a
    fourth level.
  - It reads and selects as a line or bar chart does, with the same `showHover`, `tooltip`, `controller`,
    `onHighlightChanged`, `onSelectionChanged`, and `readerLabel`. The part read stays full, with the share it belongs to
    and the parts it holds, while the others fade to 40%; the selected part does too, and is 2 px taller above and
    below, over whatever is there. The card stands above the top row, or below the last one with no room above, and
    shows **`periodLabel`** (`periodLabel: 'March 2026'`; an empty text asserts), the part's label, and its value.
  - A share's place is `StratumChartPlace.slice(index)`, with the index in `shares`; a part of it is
    `.slice(index, part: 1)`, and a part of that one `.slice(index, part: 1, subpart: 0)`. Give the bar and
    its legend entries one `controller`: `StratumChartLegend(label: 'Food', color: ColorEnum.blue, controller: _chart, place: const
    StratumChartPlace.slice(0))`. The entries name the shares: one looks read while a part of its share is read or
    selected, and a tap on it selects the share.
  - Under `StratumApplication` a finger or a mouse finds a low bar in a strip 44 px high on iOS, 48 on Android, and 24
    elsewhere. The strip takes no room, and a button inside it keeps its own taps. Elsewhere wrap the page in a
    `HitOnlyRegion`, or only the bar itself takes a touch.
- **`themeMode`** (line, bar, and pie chart, share bar, legend, sparkline, trend text) — a `ThemeMode` the widget, its
  card, and its center follow in place of the ambient one, such as `ThemeMode.dark` on a dark card in a light app. Give
  a chart and its legend entries the same one.
- **`customStyle`** — a `WidgetStyle` laid over each widget's theme look; on a sparkline `foregroundColor` colors the
  line.

**Variants:** `color` any `ColorEnum` hue; line, area, steps, dots, pinned labels in three colors, and several lines;
bars with a negative value or a `downValue`; a threshold in five colors; full and compact layout; loading and no data.

**Slots:** —

**Responsive props:** —

**Accessibility:** A line or bar chart reads as one image: the type word, the period, the today word with its weekday
and day when it marks today, the latest value, the change, and the threshold, over one node per bar or point (with more than 32,
neighboring points share a node read as first and last date, low, high, and last value); the words pinned to a point come
after its value, and a shared node reads all of its points' words; points on one day read their time of day, and each
series of two or more reads its own summary node. With no data it reads the no-data word, then today when marked. A pie reads its type word over one node per drawn slice, such as "Food, 12,000, 50%", its value and its share, and a slice under 1%
reads "<1%"; a part of a slice reads right after it with both names, "Food, Eating out, 4,080, 17%"; with more than 32
drawn slices and parts, neighbors share a node that reads each one in order. A share
bar reads "Share bar" over one node per part with its name, value, and share, such as "Food, 4,800, 20%"; a part of a
share reads right after it with both names, "Food, Eating out, 4,080, 17%". It takes the keys, the adjustable node, and the
picks described below as a bar chart does, and with more than one row Down reads the first part of the item read and Up
the item it belongs to. A trend text
reads one phrase, such as "Up 10 percent, vs last month", with its mark silent; its `semanticsLabel` replaces the phrase,
but not for a hidden or loading number.
Color never carries the meaning alone: pair each series with a `StratumChartLegend` or a label beside the chart. A line
or bar chart with something to read is one Tab stop with the focus ring. Left and Right read the item on that side of the
screen (with none read, Right takes the first item and Left the last; right-to-left text turns both around), Home and End
the first and the last, and Escape clears the item read, then the selected one. With `onSelectionChanged`, Enter and
Space pick the item read or clear the picked one. Every other key, and Escape after that, goes on to the page, but with a screen reader on Up reads the next item and Down
the one before. What the keys read clears when the focus leaves or the reader presses elsewhere. A pie
chart takes the same keys, where Right is the next slice and Left the one before, the adjustable node, and the picks;
with more than one ring Up and Down move between them as between the rows of a share bar. All charts hold still under reduced motion. What a pointer, a key, or a screen reader reads
is marked and named in a card, or in a pie's center, and handed to the app; Escape clears it. A screen reader skips the card
and a pie's center and reads the values from the nodes above. Right after the summary it finds one adjustable node, "Read values", which is the same
stop: a swipe up reads the next item and a swipe down the one before, all of them even with 365 dates, each with its
mark and card, as "Mar 21, 2026, 4.4, up 33.33 percent". What it read clears when the reader leaves the node. `showHover: false`
takes the node away, unless the chart takes a pick. With `onSelectionChanged` a double tap on that node picks the item it
reads, and the node of one bar or point is a button that picks it; both say "selected". A node that neighboring points
share does neither. A `StratumChartLegend` tied to a chart that takes a pick is a Tab stop and a button that says
"selected"; Enter and Space pick its item or clear it. At a large text size the names in the card wrap and it grows.

**Related:** `StratumBarChart` for values side by side, `StratumLineChart` for change over time, `StratumPieChart` for
parts of one whole, `StratumShareBar` for the same in a low bar, `StratumChartBarItem` for one share.

**Catalog path:** Display / Chart & Graphs / Line chart, Bar chart, Pie chart, Share bar, Chart legend, Chart arrow diff, Chart bar item, Sparkline, Trend text

## Avatar group

**When to use and not:** Show the people who share one item, such as the assignees of a task or the people in a shared
file, as an overlapping row of circle avatars with a button counting the rest. Not for one person (use
`StratumCircleAvatar`), nor where the viewer must scan each person by name or rank.

**Short example:** `StratumAvatarGroup(members: [StratumAvatarGroupMember(name: 'Jane Cooper'),
StratumAvatarGroupMember(name: 'Wipa Rattanakorn')], total: 12, size: WidgetSize.small, label: '12 assignees',
onPressed: openTeam)`.

**Key props:**

- **`members`** — required; the people to draw, in reading order, each a `StratumAvatarGroupMember` with the circle
  avatar's `name`, `initials`, `image`, `style`, and `color` (same meaning and defaults) and its own `onPressed`.
- **`maxAvatars`** — the most avatars the row shows; null by default, which fills the parent's width with as many members
  as fit, building only the members the window's width holds, so a parent wider than the window shows what the window
  holds (a parent of unbounded width asserts in debug and, in release, lays the row out the width of 5 members and the
  button: fewer show when the window holds fewer, and 6 when there are exactly 6). Set, it is at least 1 (a debug
  build asserts otherwise). Fewer show when the parent's width runs out; the row never wraps and never overflows its
  parent.
- **`total`** — the number of people in the group, `members` included; null counts `members` alone, and a value below
  `members.length` asserts in debug (a release build counts `members`). Use it when you load only the first page of
  people.
- **Overflow count** — every person the row does not draw: `total` (else `members.length`, and never fewer than
  `members.length`) minus the avatars shown, so a cut by `maxAvatars` or by width counts too. It reads `+N`, `99+` above 99, and dots at the tiny sizes, where a number
  does not fit. With `members` empty and `total` null or 0 the group draws nothing and adds no node.
- **`showOverflow`** — default true; false draws no count button but still reads the hidden count to a screen reader.
- **`label`** — the group's name, such as `'5 assignees'`; null reads the built-in "N people", or "1 person" for one (counting `total`,
  else `members`). **`overflowLabel`** — the count button's name, such as `'Show 9 more people'`; null reads the built-in
  "Show N more people", or "Show 1 more person" for one. The built-in names follow the app's locale; an empty string asserts in debug: pass null.
- **`onPressed`** — the group's press, for opening the full list of people. Where a member's own tap area would fall
  under 24 px (its side, or the strip of it the next avatar leaves uncovered) it makes the whole row one button named
  by the group's name, one Tab stop with a focus ring hugging the row: at `extraTiny`, `tiny`, and `small`, and at any
  size whose `metrics` or `customHeight` leaves the avatars that small or that overlapped. Elsewhere it makes the count
  button pressable. Null leaves the count as plain text that takes no press and no focus.
- **`StratumAvatarGroupMember.onPressed`** — a press on one avatar, only where the row is not one target (from `medium`
  up at the default steps); where it is, the avatars overlap too tightly for a tap target of their own, so a member's
  `onPressed` draws no press and the group's `onPressed` is the one target. Each pressable member takes Tab.
- **`size`** — `extraTiny` (drawn as `tiny`), `tiny`, `small`, `medium`, `large`, `huge`, or `extraHuge` (null takes the
  theme default); the row's height is its avatars' box plus both rings.
- **`disabled`** — dims each avatar and the count button once, takes no press and no focus, and reads each
  avatar as disabled.
- **`customHeight`** — the group's height in logical px, rings included; wins over `size`, and must be above twice the
  ring width (a debug build asserts otherwise). The avatars and the count button take what the rings leave, and the
  inner parts keep the largest step whose box, with the ring `metrics` sets, fits.
- **`customWidth`** — the group's box width in logical px; the row cuts its members to it as it does to a parent's
  width. A parent with a tight width, such as a list, wins over it.
- **`metrics`** — a `StratumAvatarGroupMetrics` (from `StratumAvatarGroupMetrics.of(size)` and `copyWith`) that sets this
  group's `ringWidth` and `gap` over its step's; `gap` is negative, so each avatar overlaps the one before (a debug
  build asserts `gap` below 0 and `ringWidth` at least 0). Null draws the step.
- **`customStyle`** — a `StratumAvatarGroupStyle` laid over the app-wide group style, field by field, then the theme's;
  its one field, `overflowTextColor`, sets the count's text color.
- **App-wide style** — register one under `componentPartDefaults`, keyed by `StratumAvatarGroup`:
  `{StratumAvatarGroup: StratumAvatarGroupStyle(overflowTextColor: ...)}`. The group reads no entry of the `styles`
  map, so one registered there throws in a debug build.

**Variants:** `size` the six steps above; with or without the count button; pressable or plain; disabled. Each avatar
and the count button sit in a ring of the theme's page background color, and each later one paints over the one
before.

**Slots:** —

**Responsive props:** The row cuts by its parent's width, and by `maxAvatars` when set, and the count follows in the same
frame. In right to left the row mirrors: the first member sits at the right and each later one overlaps it leftward,
and a one-button row's focus ring and tap area sit at its leading edge.

**Accessibility:** The group reads as one node named by `label`, else "N people"; each shown avatar reads its member's
name, and the count button reads `overflowLabel`, else "Show N more people", as a button when `onPressed` is set. At
the one-target sizes the row is one button and its avatars add no node of their own. The count's secondary text on its
surface fill is under 4.5:1 in the default theme, a look, not a contrast pass: set `customStyle`'s `overflowTextColor`
to a color that passes. The count button is pressable only at a side of 24 px or more, so its own box is its tap area,
and the one-button row keeps a tap area of at least 24 by 24 px: a declared exception to the platform tap-target
minimums.

**Related:** `StratumCircleAvatar` is the single avatar the group draws; `StratumAvatarGroupMember` and
`StratumAvatarGroupMetrics` are public models.

**Catalog path:** Display / Avatar group

## Media viewer

**When to use and not:** Open one full-screen viewer for the pictures, clips, and files of a chat or a gallery, with
zoom, paging, ready actions, and your own; not for a picture inside a screen (use `StratumImage`), and not to play a clip
or a sound without a `playbackFactory`, since a video item then shows its poster and a video or audio file its file mark.

**Short example:** `showMediaViewer(context, items: [MediaViewerItem.image(AssetImage(path), tag: 'a')],
actions: [MediaViewerAction(icon: icon, label: 'Share', onPressed: share)])` opens the viewer over the app and completes
when it closes.

**Key props:**

- **`showMediaViewer`** — the call that opens the viewer as a route over the whole window: `items` (at least one),
  `initialIndex` (0 by default), `actions`, `previewers` (none by default), `playbackFactory`, `startFirstClip`,
  `playerLabels`, and the label overrides
  `semanticLabel`, `zoomInLabel`, `zoomOutLabel`,
  `nextLabel`, `previousLabel`, `moreLabel`, `videoBadgeLabel`, and `positionLabelBuilder`, which also receives a file
  item and words its position as "File 3 of 10" by default. File and ready-action strings take `savedLabel`,
  `copiedLabel`, `noAppLabel`, `actionFailedLabelBuilder` and `actionUnsupportedLabelBuilder` (each from the action's name), `emptyFileLabel`,
  `tooLongLabel`, `cannotPreviewLabel`, `fileFailedLabel` (the card's line "The file couldn't be opened." for a file that
  arrived), `loadFailedLabel` (its line "Couldn't load the file. Try again." over Retry, for one that did not),
  `openWithLabel`, `retryLabel`, and `pdfPageLabelBuilder` (from the page and the page count). A null label reads the
  built-in text in the app's language, English or Thai. It opens on the root navigator; `useRootNavigator: false` keeps
  it in the nearest one. An empty list stops a debug build and opens nothing in a release build; an index outside the list stops a debug build and falls to the nearest valid one in a
  release build. While a viewer on the same navigator opens or closes, the call opens nothing and completes at once.
- **`MediaViewerItem`** — `MediaViewerItem.image(picture, ...)` or `MediaViewerItem.video(poster, ...)`, each with an
  optional `preview` (a ThumbHash or a small `ImageProvider` shown alone until the picture arrives; with none drawn
  for 300 ms, the page shows a spinner, but not while it holds a picture flown from the opener), `caption`, `title` and
  `subtitle` (plain strings, such as a sender and a send time), `semanticLabel`, `tag`, and `pictureSize`. Items take any
  `ImageProvider`; for a picture from a web address, pass `StratumNetworkImage(url)`, which keeps its own copy.
  `MediaViewerItem.file(file, cover: ...)` is a file item with the same optional parts; with no `cover` it has no
  picture. An image or a video item may also take `file:`. A video item and a file item also take `source` (a
  `MediaSource`, which the engine streams; with none, the item's file plays), `captionTracks` (a list of
  `MediaCaptionTrack`, none by default), and `initialCaptionTrack` (captions start off with none). Only a video item and
  a video or audio file use these three; a PDF, text, or image file ignores them. With both a `source` and a file, the
  source plays, and the file still serves the actions, such as Download and Share.
- **Clips** — with a `playbackFactory`, a video item that has a `source` or a file, and a video or audio file item, play
  in place; a video item with neither shows its poster. A clip starts on a press of play; `startFirstClip: true` starts the clip the viewer opens on. A `MediaPlaybackFactory` is
  `createVideo(source)`, which returns a `VideoPlaybackController`, and `createAudio(source)`, which returns a
  `MediaPlaybackController`; the viewer disposes of each controller it asks for. `playerLabels`, one
  `MediaPlayerLabels` with a field per word, replaces words of the players. The package `flutter_stratum_ui_media` has
  the factory ready: `playbackFactory: const MediaFilePlaybackFactory()`, from
  `package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart`; write your own `MediaPlaybackFactory` to bring
  another engine. With no factory, a video shows its poster and
  an audio file its cover or its file mark.
  A video shows its poster and one play button in its middle, which spins until the clip moves; the control bar of
  `StratumVideoPlayer`, in its faded style and large, then comes over the caption and the thumbnails. The bar offers
  speeds, the item's `captionTracks`, and full screen, whose way back lands on the same item. While a video plays, the
  bar and the viewer's own controls hide as one after 3 s with no pointer move, tap, or key, or as the mouse leaves the
  window, and any of those brings both back; a tap by finger shows or hides both, and pauses nothing. A click by mouse
  plays or pauses the video, also before its first play, and shows both; the two clicks of a double click, which zooms,
  leave it as it was. A click on a sound's page or a picture shows or hides the viewer's controls. Neither hides by
  itself while the clip does not play, a menu is open, a control has the focus that keys moved there, or a screen reader
  runs; a tap on a paused clip still hides both. Zoom, paging, and drag to
  close work as on a picture. Inside the viewer a drag that starts on the scrubber or the volume slider stays with
  it, also across its axis. An audio file shows its cover, or its file mark, over a small `StratumInlineAudioPlayer`, and does
  not zoom; in a short window the cover shrinks from 200 to 96 px for the player, then stands at the player's
  start side, and leaves the player alone where that has no room either. The
  factory is asked at the first play, never on arrival; one that throws shows the player's failure with Retry, which asks
  it again, and the error is reported through `FlutterError.reportError`, marked `silent`. A clip stops as the viewer pages away, deletes
  it, or closes, and starts over on the next visit. A loader that runs or throws shows the player's own spinner or
  failure with Retry; bytes, or a loader, over 100 MiB show the cannot-preview card.
- **`MediaViewerFile`** — the file an item carries: `MediaViewerFile.bytes(bytes, name:)`,
  `MediaViewerFile.path(path, name:)`, or `MediaViewerFile.load((onProgress) async => bytes, name:)`, each with an
  optional `mimeType` and `byteSize`. The viewer reads a path or calls a loader only when something needs the file.
  Never build a path from a stranger's input, and resolve links first: an action saves whatever the path leads to.
  The viewer keeps the item in view and one neighbor each side, and other loaded files within a 64 MiB cap, least
  recently viewed dropped first; a dropped file loads again when its page shows. Bytes you pass in are never dropped.
  No page previews a file over 100 MiB: by `byteSize`, or a path file's length off the web, it shows the cannot-preview
  card and reads nothing, and a loader that returns more shows the card too. With a `playbackFactory`, a clip on a local
  path has no limit off the web, since the engine reads it from the disk as it plays. Actions take any size. Bound the download
  of your own loader, and pass `byteSize` when you know it.
- **`canDecodeMediaPicture(bytes)`** — true when the header names a picture (PNG, JPEG, GIF, WebP, BMP, HEIF still)
  within the viewer's 256 MiB decode budget, and false for an AVIF, for any other format, and for an animated PNG
  with a frame outside its canvas or frames that together pass the budget; ask it before you decode a stranger's picture yourself.
  It reads the header alone, and macOS and iOS can find a bigger picture behind a small header, so check the size in the
  `getTargetSize` callback of your decode as well.
- **`cleanFileName(name)`** — a stranger's file name without control, hidden, and text-direction characters, a line
  break or a run of spaces cut to one space, and half of a character replaced by U+FFFD; empty when nothing visible is left. The card shows and reads its file's
  name this way, cut in the middle past 255 characters, or the kind of file when the name is empty. Call it before your
  own screen shows such a name.
- **`previewKindOf(file)`** — returns the `MediaViewerPreviewKind` the viewer previews a file as: `image`, `pdf`,
  `text`, `video`, `audio`, or `none`. Any `mimeType` but an empty, `application/octet-stream`, or
  `binary/octet-stream` one decides, an unknown one too (`application/zip` is `none` whatever the name); those three
  fall through to the extension of the cleaned `name` (see `cleanFileName`). `html`, `eps`, and `svg` are `none`: the viewer never parses an SVG, so an
  SVG file shows the cannot-preview card.
- **File pages** — what a file item shows follows `previewKindOf`. An `image` file decodes and zooms like a picture.
  A UTF-8 `text` file shows as selectable text that scrolls and zooms, in a centered column no wider than the theme's
  reading width (`layouts.maxWidthRead`), its first 512 KiB followed by a line saying the
  file is too long (`tooLongLabel`) when there is more; an empty one reads "Empty file" (`emptyFileLabel`), and bytes
  that are not UTF-8 show the cannot-preview card. A `video` or `audio` file plays with a `playbackFactory`, as
  **Clips** says; with none it shows its file mark, or its `cover`, and plays nothing. A `pdf` file shows its pages when `previewers` lists a PDF previewer. Every other file, and a `pdf` with no previewer, shows the cannot-preview card: the file mark, the
  name, the size when known, and "Cannot preview" (`cannotPreviewLabel`). Only an image, a text file, or a file a
  previewer takes loads for its page, once the pager rests or stands still; a clip's loader runs at the first press of
  play, and never when the item has a `source`. The page shows the item's `cover`, else its `preview`,
  from its first frame. Once a load has run for 300 ms, a spinner shows over the `cover`, or on black when neither has drawn, never over a `preview`; it
  draws the loader's progress when it reports one, and a screen reader hears once that the file loads. A load that ends sooner shows and tells nothing; the card shows at once and calls no loader. The zoom
  commands are off on the card, on a file mark, and while a file loads. A load that fails shows the card with "Couldn't load
  the file. Try again." and a Retry button. Each
  failed load is also reported once through `FlutterError.reportError`, marked `silent`; none of the thrown text
  reaches the screen. An image or a video item that also has `file:` draws its picture, and the file serves its
  actions.
- **`previewers`** — a `List<MediaViewerPreviewer>` for the kinds the viewer cannot show itself (`pdf` and `none`); the
  first whose `canPreview(kind)` is true shows the file. For a PDF, list `MediaViewerPdfPreviewer()` from the opt-in
  package `flutter_stratum_ui_media_actions`: `previewers: const [MediaViewerPdfPreviewer()]`. It shows the pages in one
  vertical scroll and runs no script, form action, or link of the file. A page reads "Page 2 of 9"
  (`pdfPageLabelBuilder`), and a later page shows that phrase until it has drawn; until the first has, the item's `preview`
  stays, as wide as that page and at its top, or the spinner with no `preview`. A locked, broken, or empty PDF shows the card with
  its failure line and no Retry. A file built to stall the PDF engine shows the card after 15 seconds, and then no PDF
  opens until the engine finishes or the app restarts. Its memory can grow meanwhile until a phone's system ends the
  app, so check a stranger's PDF on a server first. PDFium reads the file inside the app with no sandbox, so keep
  `pdfrx` current. Even the newest `pdfrx` (3.8.2) holds a PDFium with published flaws, so until it ships a fixed one,
  list the previewer only for files from people your app trusts, or check them on a server first. The package's README lists the limits, the build needs, and the web
  files.
- **`MediaViewerPreviewer`** — extend it to show another kind: `canPreview(kind)` and `build(context, request)`. When
  either throws, the viewer shows the card and reports the error through `FlutterError.reportError`. The
  `MediaViewerPreviewRequest` holds `bytes`, `file`, `isInView`, `view` (notifies as the pages move or zoom),
  `pageLabel(page, count)`, `loading()`, and `cannotPreview(error)`, which shows the
  card and reports the error once, marked `silent`, so report it nowhere else. Its `pages(count:, aspectRatioOf:, pageBuilder:, ready:)`,
  a `MediaViewerPageScroll`, builds the viewer's own page scroll with its zoom, keys, scrollbar, and drag to close;
  `aspectRatioOf(index)` is width over height, and your `pageBuilder` only fills each page's box. Pass `ready`, a `Future<void>` that ends when the first page has drawn
  or cannot, to keep the item's `preview`, or the spinner with none, up until then (the pages are laid out but not painted, so do not end it
  from a painter); without it the pages show at once. Optionally call
  `offerThumbnail((box) async => image)` once the file is open to give the strip a small `ui.Image` that covers `box`
  device pixels: the viewer runs the draw while the page is mounted, keeps the picture until it closes, and disposes it.
  Return a picture of its own on each call, or null for none.
- **Thumbnails that load** — until its image, poster, or `cover` loads, a thumbnail shows the item's `preview`, or, with
  none or until that loads, a picture, film strip, or music note icon on a gray ground. Build nothing for it.
- **Thumbnails of file items** — a file item with a `cover` shows it in the strip. With none, the strip shows the file's
  own small picture once there is one, else the item's `preview` (a ThumbHash), else the file mark. An `image` file in
  memory or at a path gives its picture once the viewer has opened; one behind a loader gives it once its page or an
  action has loaded it, since the strip never calls a loader, so pass a `preview` for those. A PDF gives its first page
  once its own page has opened it. A `video` or `audio` file keeps its `preview` or mark.
- **Picture size limit** — a picture whose header declares a decoded size over 256 MiB (width × height × 4 bytes), or
  whose header the engine cannot read, decodes nothing: an image item shows the failed look, and a file shows the
  cannot-preview card with no Retry. An in-memory picture, such as a file, is checked first by reading its PNG, JPEG,
  GIF (up to its first frame), WebP, BMP, HEIF still, or AVIF still header. A file whose header that read cannot make
  out, an AVIF, a HEIF image sequence, or any other format shows the cannot-preview card on every platform, as does a
  GIF whose graphic control or loop count block has a length browsers read apart. A `MemoryImage` of a known format
  whose header that read cannot make out is left to the engine, except on the web and for HEIF on Android, where
  nothing checks the size before the decode. An animated PNG with a frame bigger than its canvas or outside it, or
  whose frames together hold more than 256 MiB, is refused everywhere the header is read. On the web that is the only
  check: any other picture decodes unchecked there. A picture of more than one frame, such as an animated GIF, whose header is wider or taller than
  the zoom range needs also shows the failed look or the card, since shrinking it would still hold every frame; on
  the web that rule applies only to an in-memory picture in a format the header reader knows.
- **`tag`** — a widget on the opener's screen wrapped in a `SharedElement` with the same tag makes the
  viewer enlarge from it, on the picture that widget already draws, and shrink back to the item in view. The flight
  starts from that widget's look, which a Stratum picture component gives it (else set `borderRadius` and `fit` on the
  `SharedElement`), and morphs to the contained picture with square corners on a straight line; the close lasts as
  long as the open. A file with no cover flies its mark only while the viewer's page shows that mark: on the
  cannot-preview card, and on a video or audio file's page. With a `playbackFactory` such a file flies only its cover. The black ground and the controls fade in and out around
  the item; with no tag or no such widget, the item shows at once on open and fades on close. A file page with no cover
  that no mark flies to, such as one that shows the file's content, fades in with the ground and out on close. The viewer needs no router setup. The
  flight rules are in
  [style.md](style.md) (Fly one element between two pages).
- **`pictureSize`** — the real picture's size in logical px, so the flight aims at the picture's rect from its first
  frame; left null, the flight reads the size once the picture has decoded.
- **`MediaViewerAction`** — `MediaViewerAction(icon:, label:, onPressed:)` makes a `MediaViewerAppAction`; the first
  two actions draw as icon
  buttons on the top bar, after the zoom buttons in a wide window and after the back arrow and title in a compact one
  (window class mobile or watch, under 600 px on the short side). The others sit by icon and label in a More menu
  (named by `moreLabel`), which shows once there are three or more actions. In a compact window, on any platform, the
  zoom commands sit in that menu too, so More always shows there, and
  the menu opens as the popup menu's bottom sheet. `onPressed` receives the item in view. The viewer saves, shares,
  forwards, and deletes nothing unless you list an action that does: your own, or a ready one.
- **`MediaViewerAction.ready(action)`** — lists a ready action in the same `actions` list. Extend
  `MediaViewerReadyAction` to write one: set `role`, `icon`, `builtInLabel(labels)`, `canRun(item)`, and `run(run)`,
  and optionally `label`, `successText(labels)`, and `needsFile` (true by default). `run` gets a
  `MediaViewerActionRun` (`context`, `item`, `file()`, and `anchor`, the pressed button's rect) and returns a
  `MediaViewerActionOutcome`: `done()`, `cancelled()`, `failed(error)`, `unsupported()` (the file does not fit the action), or `noApp()`; it never
  throws one. The top bar
  hides an action the item in view cannot take (it needs a file the item lacks, or `canRun` is false), with no gap,
  never disabled, and counts the first two it can take, so the bar changes as the page settles.
  List the ready actions as Download, Share, Copy, Open with, then your own, with Delete last, so Download and Share take
  the bar's two places on every item whose file they can run on.
  `MediaViewerAction.ready` makes a `MediaViewerReadyEntry`; `role` is a `MediaViewerReadyRole`:
  `delete` removes the item from the viewer on success, `openWith` also draws a button on the page, and `share` adds
  nothing. While a ready action
  runs, its button, or its More row, shows a spinner and reads as busy, and a second press does nothing. When it
  ends, a Toast (the medium look on a phone, else the theme's default size) tells the outcome: the action's
  own `successText` with a check icon, else "Saved" (`savedLabel`) for a
  `download` role and "Copied" (`copiedLabel`) for a `copy` role, and none for any other role; "Download failed. Try
  again." with Retry for `failed()`, "Download doesn't work with this file." with no Retry for `unsupported()`,
  and "No app opens this file" for `noApp()`; `cancelled()` shows nothing. A success shows as the compact
  notice (`StratumToastLayout.compact`), with no close button, so keep a `successText` to a few words (a longer one
  wraps); every other outcome shows as the inline row. A `StratumToastHost` must sit above the
  viewer, which `StratumApplication` installs by default; without one the action still runs with no Toast, and a debug build
  reports the missing host.
  `item.file` reads the item's file, null on an image or video item with none; `builtInLabel` and `successText` get
  `StratumLabels`, the built-in texts in the app's language.
- **`MediaViewerActions.download()`** — from the opt-in package `flutter_stratum_ui_media_actions` (same repository,
  path `flutter_stratum_ui_media_actions`): saves the item's file to the gallery or Downloads on Android, to Photos or
  the document picker on iOS, through a Save As dialog on desktop, and as a browser download on the web. It shows on an
  item with a file, and `label` replaces "Download". It cleans the file's name, adds the right extension to a picture,
  video, audio, or PDF file that carries one of another kind, and marks a file saved on Windows as downloaded. Its README lists the
  iOS, Android, and macOS setup.
- **`MediaViewerActions.share()`** — from the same package: opens the platform's share sheet with a copy of the item's
  file, at the pressed button, or at More when Share sits in the menu. It hides on Linux and for a file the browser
  says it cannot share, and shows for every other file, programs and names with no extension included, since a sheet runs
  nothing. Chrome may say it can share a type and then refuse it, and Windows before 10 version 1809 shares no files: there
  Share shows and ends in the "Share doesn't work with this file." Toast.
  A shared file and a closed sheet show no Toast. On the web a file that loads for longer than the browser counts the
  press ends in the error Toast, whose Retry shares the file already loaded; it never becomes a download. `label`
  replaces "Share". The copy stays for the receiving app, so `MediaViewerActions.removeOpenedCopies()` removes it as
  well; do not call that right after a share. Its README lists the iOS key.
- **`MediaViewerActions.copy()`** — from the same package: copies a picture file as a picture (PNG on every
  platform; Android and iOS copy one over 16 megapixels smaller, and
  off the web no side passes 8192 pixels) and a UTF-8 text file as text, up to 256 KiB on
  Android and 8 MiB elsewhere. In an app it shows on every file item and copies any other file as the file itself, so it
  pastes into a folder or another app: a PDF, a clip, a document, a program, a longer text or one that is not UTF-8, a
  picture that does not decode, and every picture on Linux. The clipboard points at a private copy, removed at the next
  Copy of a file, by `MediaViewerActions.removeOpenedCopies()`, and after a day, so do not call that right after a copy.
  On the web it shows for a picture or a text only, never on a page the browser gives no clipboard (plain `http` from
  another machine), and hides for a text known to be too long, so pass `byteSize`; a longer text, an empty one, one that is
  not UTF-8, and a picture that does not decode end there in the "Copy doesn't work with this file." Toast. `label` replaces "Copy".
  Android needs the file provider its README lists, and an app with a pub.dev `pasteboard` of its own needs the
  `dependency_overrides` line there.
- **`MediaViewerActions.openWith()`** — from the same package: opens a copy of the item's file in another app, on
  Android in the person's default app for the type its extension names when one is set, else from the system's list of
  apps; on iOS in a preview with a share button first, or from the "Open in" menu for a type with no preview; and in
  the default app on desktop. On the web it opens the file in a new tab instead and reads "Open in new tab"
  (`label` or `openWithLabel` still replaces that), for a picture (JPEG, PNG, GIF, WebP), a PDF, text, or video or audio the
  browser may play (Chrome plays no `.mov`, `.avi`, or `.opus`), never HTML or SVG; text of any kind shows as plain text. A picture or a PDF that does not start as one ends in the
  "doesn't work with this file" Toast, and a tab the browser blocks in the error Toast with Retry. In an app it hides for
  a file that runs, installs, or leads to a program on any
  platform (`.exe`, `.js`, `.sh`, `.apk`, and the like). On Linux it shows only for known document, picture, video, and
  audio extensions. Elsewhere web pages and SVG pictures do open, and so do Office documents that can hold macros
  (`.docm`, `.xlsm`); the old `.doc`, `.xls`, and `.ppt`, and `.odt`, `.ods`, and `.odp`, can hold them too and open on
  Linux as well. Refuse those yourself when they come from people your app does not trust. It also hides for a file whose name ends up with no
  extension, whatever `mimeType` says when the package knows no extension for it; a known one adds its own first
  (`invoice` sent as `image/png` opens as `invoice.png`). Download still saves such a file. Listed, it also shows as a
  button on the page, the same run as the one on the bar: on the cannot-preview card (before Retry), under the mark of
  a video or audio file with no cover, and after a text cut short. Any ready action whose `role` is `openWith` gets
  that button. Its name is its own `label`, else `openWithLabel`, else "Open with". What the reader edits in the other
  app does not come back. Its README lists the Android permissions to remove. The opened copy outlives its item, so call
  `MediaViewerActions.removeOpenedCopies()` at app start, at sign-out, and after a delete.
- **`MediaViewerDeleteAction`** — the ready Delete action:
  `MediaViewerAction.ready(MediaViewerDeleteAction(onDelete: (item) async => await remove(item)))`. `onDelete` deletes
  the item in your data and returns true when it did. With `confirm` on (the default) the press first opens a modal
  that asks `promptLabel` (built-in "Delete this item?") with a destructive Delete button and a Cancel button, focus
  on Cancel; Esc or Cancel keeps the item, and `confirm: false` runs `onDelete` at once. On true the viewer removes
  the item from its own copy of the list, so your list stays yours, and shows the next item, else the previous one,
  and closes when none is left; a success shows no Toast, and a screen reader hears the position of the item now in
  view. A false result or a throw keeps the item and shows the
  error Toast, whose Retry runs `onDelete` again with no second confirm. `label` replaces the "Delete" name on the
  button and in the modal. It takes no file, so any item shows it.

**Variants:** image, video, or file item; with or without a preview, caption, title, subtitle, and tag.

**Slots:** —

**Responsive props:** The viewer fills the window, notch and system bars included, and keeps its controls inside the
safe area. On Android and iOS the status bar hides with the chrome and shows with it, and the app's own bar mode returns
when the viewer closes; with a screen reader on, the chrome and the status bar stay.

**Accessibility:** The viewer reads as a modal route, then one node per item (an image, or a named node holding a
file's text or card), and the item in view offers next, previous, zoom in, zoom out, and close as custom actions, each
while it can work. A clip that plays is one group with the item's name and those actions, and its play button, track, and
other controls follow it; Tab reaches them between the top bar and the previous button. Your actions and the ready ones are not among them: they stay buttons. Every drag or pinch has a
button or key, and Esc closes it. On a text page Up and Down scroll the text; on a PDF page they scroll too, and
PageUp and PageDown step to the previous and next page. When the wait for a file in view ends, a screen reader hears
the item's name, or the card's lines when there is nothing to show. At 1x a trackpad swipe moves the item
with the fingers and, once they lift, moves one item when it travelled 50 logical px and ended moving the same way, went
past 650 logical px per second, or is a flick that momentum follows; else it settles back, and a mostly vertical swipe
moves no item. Quick swipes move one item each, by trackpad, touch, or mouse drag. A swipe pages wherever it starts, the
side buttons and bars included; a slider you put in a previewer or among the actions keeps its own drag. One turn of a
mouse wheel moves one item, however many notches it has, and Shift with the wheel pages on a text too. The
counter, title, caption, actions, and strip change as soon as the viewer heads to an item, and the clip it leaves stops
and loses its bar and keys; the new item's file, clip, and spoken name wait until the page rests. A zoomed item pans on the wheel or trackpad, and a long caption or the strip takes the
wheel over it. The strip keeps the current thumbnail
at the middle of the viewer; dragging it (a finger, a stylus, or the mouse's primary button), flinging it, or wheeling
it makes the thumbnail under the middle the item in view at once, and on release it settles on the nearest thumbnail.
Every gap between two thumbnails is 6 px, the current one's included. The previous and next buttons stay off the picture
for a finger or a stylus. They show while a mouse or trackpad moves over the viewer and fade after 3 s of rest or when
it leaves. They stay, and so do a playing clip's controls, while the pointer rests on one, show while focus that keys
moved is on one, and always show with a screen reader on. A hidden button takes no tap, keeps its place in the Tab
order, and still takes a press from assistive technology. They stand at half the height of
the viewer, keep one inset and a dark round ground on every item, clear of a scrollbar. The pointer keeps the arrow over
the item, whose tap hides or shows the chrome; the buttons and the thumbnails show the clickable pointer. The chrome
draws in the dark theme on black whatever the app's theme mode, and reduced motion opens with the item in place as the
ground and controls fade, and jumps paging, zoom, and the strip.

**Related:** `StratumImage` and `StratumVideo` draw the thumbnails you open it from; `StratumMediaAttachment` is the
chat tile whose `onMediaPressed` your app wires to `showMediaViewer`; the tile opens nothing on its own.
`StratumMediaPreview` is the small picture or clip that opens the viewer by itself.

**Catalog path:** Display / Media viewer / Media viewer

## Media preview

**When to use:** `StratumMediaPreview` shows one picture, clip, or file at a small size, from the same `MediaViewerItem`
the media viewer takes: a file in an upload row, or the picture or clip of a popover, rich tooltip, or marketing modal.
A press opens the viewer on that one item. For an attachment in a sent message use the chat attachments, and for a picture in
page content that never opens use `StratumImage` or `StratumVideo`.

**Short example:**

```dart
StratumMediaPreview(
  item: MediaViewerItem.file(MediaViewerFile.bytes(bytes, name: 'report.pdf')),
  fileName: 'report.pdf',
)
```

**Key props:**

- **`item`** — required; it decides the look. An image, or a file with a `cover`, draws the picture cropped to cover
  the box; a video adds a play glyph. A file with no cover draws by its preview kind: audio a music glyph, a text file
  its first lines, and any other file its format's mark. The first lines show only for UTF-8 bytes in memory
  (`MediaViewerFile.bytes`), read from the first 4,096 bytes; a file on a path or behind a loader is never read for its
  look, and it draws its mark, as empty or non-text bytes do.
- **`fileName`** — null shows no name; set, it stays on one line at the bottom, cut in the middle so the ending shows,
  with hidden and text-direction characters dropped.
- **`ratio`** — a `StratumMediaRatio`, square by default; it gives the height from the parent's width.
  `customWidth` and `customHeight` replace those sides, and with both set the preview fills that box.
- **`semanticLabel`** — what the preview shows, in words.
- **A press** — an item and nothing more is the default use: a tap, a click, Enter, or Space opens the viewer on that
  one item, and an item with no `tag` still enlarges from the preview when both draw the same thing: its picture, or
  its file mark. A text file, an audio file with no cover, and a file mark whose page shows content fade instead.
- **`playbackFactory`** — a press on a video or audio item with a `source` or a file opens the viewer and the clip
  starts at once, such as with `const MediaFilePlaybackFactory()` from `flutter_stratum_ui_media`. Null plays nothing,
  and it changes nothing for any other item or with `onPressed` set.
- **`onPressed`** — runs in place of the viewer. Pass it for a PDF, viewer actions, or several items. A PDF needs
  `showMediaViewer(context, items: [item], previewers: const [MediaViewerPdfPreviewer()])`, from
  `flutter_stratum_ui_media_actions`. Set the item's `tag` there, so it still enlarges from the preview.
- **`opensViewer`** — false shows the picture with no hover or press look and no Tab stop. It needs a name and refuses
  `onPressed`; a debug build asserts.
- **`openLabel`** — replaces the whole phrase a screen reader reads for the button, name included.
- **`loading`** — true while the app works on the file: a picture or clip blurs, a text shows skeleton rows, and a bar
  shows on every kind. `fileName` hides, and a press opens nothing. A picture that is only decoding shows the item's
  `preview` blurred, else a shimmer, with no bar.
- **`progress`** — the share done, from 0 to 1, held to the nearest end; null or NaN moves the bar with no end, and
  reduced motion holds it still.
- **A picture that cannot be shown** — draws "Cannot preview", keeps `fileName` under it, and a press opens nothing.
  Where the whole phrase has no room, a picture glyph takes its place; a screen reader still reads the words.
  `loading` wins over it.
- **`onRemove`** — null shows no remove button; set, the button at the top end corner runs it and never opens the
  viewer, in every state. Give a preview with a remove button 48 px or more on its short side, so a press in the
  middle still opens it. The button reads the item's picture by itself, so wrap no `MediaGround` around the preview for
  it: a black X on a faint fill where the picture is bright, a white X on a strong fill anywhere else, while the picture
  loads, while `loading` holds, and once it failed. Focused over a picture it shows a white and a black ring line. An
  item with no picture, such as a file tile, keeps a theme-colored X on the shaded fill, on a `MediaGround` too.
- **`removeLabel`** replaces the remove button's whole phrase. **`loadingLabel`** and **`cannotPreviewLabel`** replace
  their word only; the name and the percent stay, and `cannotPreviewLabel` also replaces the drawn text.

**Variants:** picture, video, audio, text, or file, by the item.

**Slots:** —

**Responsive props:** None; it fills the width it is given.

**Accessibility:** A screen reader reads one button, "Open picture, <name>", "Open video, <name>", "Open audio,
<name>", or "Open file, <name>"; the item's real kind picks the word, so a PDF with a cover is a file. A press that
starts a clip reads "Play video, <name>" or "Play audio, <name>"; `openLabel` replaces that phrase too. With
`opensViewer` false it reads one image named `<name>`. The name is `semanticLabel`, else the item's `semanticLabel`,
else the shown `fileName`, else the file's own name, even when none shows; with no name the button reads "Open picture"
alone. Name a picture by what it shows.

While loading or failed the button reads as disabled and keeps its Tab stop; its name ends in ", Loading", with the
percent when `progress` is set, or ", Cannot preview". The remove button follows the preview for Tab and a screen
reader and reads "Remove <name>"; with no name it reads "Remove photo", "Remove video", or "Remove file".

**Related:** `showMediaViewer` shows the same item full screen; `StratumImage` and `StratumVideo` draw page content.

**Catalog path:** Display / Media viewer / Media preview

## NumberText

**When to use and not:** Show an amount, a percent, or a quantity the reader compares or acts on, such as a balance or a
daily change. Not a count of unread items (use `StratumCounter`), and not a wallet address, an account number, or a
code.

**Short example:** `StratumNumberText(12500, prefix: '฿', unitLabel: 'baht')`;
`StratumNumberText(1.25, suffix: '%', textColor: StratumNumberTextColor.positive, showTrend: true)`;
`StratumNumberText.range(10000, 20000, prefix: '฿', decimals: 0)`.

**Key props:**

- **`value`** — written in the locale's digits and marks. Null, NaN, and infinity show `--`, as does a range with a
  missing end.
- **`StratumNumberText.formatted`** — takes `number`, `decimal` (mark included, such as `.00`), and `sign` as the app
  wrote them, for an exact amount a double cannot hold. `StratumNumberSign` is `plus` or `minus`.
- **`StratumNumberText.range`** — takes two values and shows both with `prefix` and `suffix`. It has no trend.
- **`decimals`** — 2 by default; keep one count for a whole column. **`isCompact`** shows the locale's short form with
  at most one decimal, such as `1.2K`, drawn as large as the digits and in their color, and a screen reader still hears
  the full number.
  When the short form has a unit, `1K` for 1000 included, or drops a digit other than 0, a mouse rest, a long press, or
  the keyboard focus of the control around the number shows the full form in a tooltip, such as `฿1,234.00`. The number
  takes no Tab stop of its own.
- **`signDisplay`** — a `StratumNumberSignDisplay`: `negativeOnly` (default) shows a minus below zero, `always` adds a
  plus above zero, and `never` shows neither. A number that rounds to zero shows no sign.
- **`fontSize`** — a `FontSize`, `s16` by default. The sign, `prefix`, decimals, and `suffix` take a smaller size on the
  same baseline.
- **`textColor`** — a `StratumNumberTextColor`: `primary` (default, with the small parts in the secondary color),
  `secondary`, `tertiary`, `positive`, or `negative`. The last two need a sign or an arrow beside them; a debug build
  asserts without one. A zero always takes the primary look.
- **`showTrend`** — an arrow before the number, up above zero and down below, whatever the color. A zero has none, nor
  has a `formatted` number with no `sign`.
- **`showSuffixSpace`** — a gap before a unit in letters, such as `BTC`; leave it off for `%`. **`isApproximate`** puts
  `~` first. **`isMono`** draws every part in the number type's mono font; digits line up with or without it.
- **`isHidden`** — four dots in place of the digits, as many for every value. `prefix` and `suffix` stay; the sign,
  decimals, compact unit, `~`, and arrow go, and the color is primary.
- **`isRolling`** — off by default; when `value` changes, each changed digit rolls to its new one, up as the number
  grows and down as it falls, over the theme's normal duration. Only the default constructor takes it. The first value
  never rolls, nor does a number that becomes hidden, shown, loading, or missing. With reduced motion the new value
  shows at once.
- **`isSelectable`** — on by default, on all three constructors; a mouse drag selects a part of the number, and a double
  click, a triple click, or a touch long press all of it. Copy takes the text shown: `1.2M` for a compact number, the
  dots for a hidden one, and the new number while its digits roll. The trend arrow is not copied. A touch long press
  selects nothing where it does something else: on a compact number that is cut, in a list item that it moves, and in a
  tooltip container that it opens; a mouse still selects there. Set it to `false` in a press handler of your own,
  such as a `GestureDetector`, whose mouse click and touch long press the number takes. Inside a Stratum control or a
  chat message with `onLongPress` the press goes to that widget. In a page's `SelectionArea` the number
  joins that selection. None of these needs the option.
- **`loading`** — a skeleton as high as the number's line and as wide as `฿10,000.00` at that size. It wins over
  `isHidden`, which wins over a missing value.
- **`customStyle`** — a `WidgetStyle` for the box around the number.
- An empty text in any prop stops a debug build; pass null to leave it out.

**Variants:** a value, a written number, or a range; ten sizes; five colors.

**Slots:** —

**Responsive props:** None; it hugs its content on one line and never wraps. A number wider than its place shrinks
whole, and its baseline stays on the line of the text beside it.

**Accessibility:** One node with no role, read as about, direction, number, then unit, such as "Up 1.25 percent".
`unitLabel` names the unit ("baht"); without it `%` reads "percent" and any other `suffix`, else `prefix`, reads as
written. The words are built in, in English and Thai; `minusLabel`, `plusLabel`, `upLabel`, `downLabel`, `aboutLabel`,
`percentLabel`, `rangeLabel`, and `noDataLabel` replace one each, and `semanticsLabel` the whole phrase. A hidden
number reads "Amount hidden" and a loading one "Loading", and neither reads `semanticsLabel`; `hiddenLabel` and
`loadingLabel` replace those words. It takes no focus. In right-to-left text the parts keep their order and the number sits at the start edge.

**Related:** `StratumChartArrowDiff` marks a change inside a chart; `StratumCounter` counts items on an icon.

**Catalog path:** Display / Text and Number / Number text

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumCodeSnippet` (Code snippet): planned
- `StratumTable` (Table): planned
