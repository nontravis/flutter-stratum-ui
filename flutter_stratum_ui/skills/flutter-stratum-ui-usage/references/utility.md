# Utilities

## Slot

**When to use and not:** Mark the place in a layout under construction where a widget will go: `StratumSlot` draws a
dashed purple outline with "❖" and its name centered. It takes no child; put the real widget in its place once that
widget exists. A release build keeps the slot's size but paints and reads nothing, unless the app sets the static
`StratumSlot.alwaysVisible` (default `false`) to `true`: then a release build draws, reads, and selects every slot as a
debug build does. Set it in the app's code before `runApp`.

**Short example:** `StratumSlot(name: 'Avatar', width: 120, height: 48)` shows "❖ Avatar" centered in a 120 by 48 area
inside the outline.

**Key props:** `name` (default `'Slot'`; an empty name asserts in debug builds), `width` and `height` (the area
inside the padding), and `padding` (between the outline and that area, default 12 on every side).

**Variants:** —

**Slots:** —

**Responsive props:** —

**Accessibility:** —

**Related:** Placeholder page marks a whole screen not built yet.

**Catalog path:** Utility / Slot

## Web view

**When to use and not:** Show a web page or the app's own HTML in place and exchange messages with a page the app
trusts; not for third-party embeds, scripts the app injects into the page, cookies, a user agent, load progress, zoom,
file upload, or a built-in loading indicator.

**Short example:** `StratumWebView(source: StratumWebViewSource.url(Uri.parse('https://example.com/help')))`

**Key props:** `source` (required), `controller`, `allowedOrigins`, `javaScriptEnabled`, `onMessage`,
`onNavigationRequest`, `onPageStarted`, `onPageFinished`, and `onError`.

- **`StratumWebView`** — shows a URL page or the app's own HTML (`StratumWebViewSource.url`, `.html`) on Android,
  iOS, macOS, Windows, Linux, and the web, driven by an optional `StratumWebViewController`.
  Bridge: list the page origins you trust in `allowedOrigins` (empty closes the bridge, HTML included). A page calls
  `StratumBridge.postMessage(data)`; `onMessage` gets the text and the origin of the page that sent it, `null` for
  your HTML; answer the sender with `controller.reply(message, data)`: it reaches only the page or HTML document
  that sent the message, and throws `StateError` once the view shows another origin or that document is gone
  (`ArgumentError` for a message the controller did not deliver). Two limits on that guarantee: on the web, after
  an in-frame link to another origin the check still passes on stale history and the browser drops the reply
  silently with no throw; and on the web, a reply to your own HTML after a link away inside it resolves the same
  way, without delivering the data. `controller.postMessage(data, targetOrigin: origin)` names a recipient origin
  the same way; `postMessage(data)` sends to whatever page is shown. Your HTML
  connects its bridge when its bootstrap script runs: a `postMessage` before that throws `StateError` on every
  platform, so wait for the page's first message instead of sending right after `loadHtml`. On iOS and macOS a
  `reload()` of your HTML shows an empty page and the bridge stays closed until the next `loadHtml`.
  Native code: the package ships Android (Kotlin, AndroidX WebKit) and iOS and macOS (Swift) code that names the
  sender of each page message, so only the top-level page's messages pass, even one sent before `onPageStarted`; an
  app needs no setup of its own. On Android a system WebView without `WEB_MESSAGE_LISTENER` or
  `JS_INJECTION_IN_FRAME_AND_WORLD` keeps the bridge off, and every `postMessage` throws `StateError`. On Android a
  send to your HTML reaches only the document that connected the bridge; once that document leaves, the next one
  gets nothing and the send throws `StateError`. On Windows and Linux the plugin names the sending document, so
  only the top-level page's messages pass, each with its sender's origin; Linux drops a message from a document
  with an opaque origin, a page its server sandboxes included, but Windows names only the document's address: an
  allowed origin there vouches for every top-level document served at its addresses, a sandboxed one included, so
  allow no origin that serves sandboxed untrusted HTML.
  Web: `onMessage`'s origin names the page that sent the message, even a URL page the view has moved away from, and
  `currentUrl()` reports the requested URL until the frame finishes loading it. On the web, load only content the app
  trusts on the app's own origin: such a page runs with the app's privileges.

**Variants:** `StratumWebViewSource.url` for a page at an `http` or `https` address, `.html` for an HTML string;
`loadUrl` throws `ArgumentError` for any other scheme.

**Slots:** —

**Responsive props:** —

**Accessibility:** Stratum's own frame and controls meet WCAG 2.2 AA; the page's content, from the app or a third party,
is outside that.

**Related:** Web zoom leaves the page inside the web view unzoomed. On the web, a Stratum overlay above the web view
takes no pointer input; the Overlay components own that.

**Catalog path:** Utility / Web view

## Caret

**When to use and not:** Show which way a disclosure, select, or dropdown points; it is not a navigation arrow.

- **`StratumCaret`** — the Figma `Caret` glyph that marks a disclosure, select, or dropdown as open or closed; for
  navigation between pages or sections, use a dedicated arrow or chevron icon instead. Key parameters: `direction`
  (`StratumCaretDirection.down`, the default, `.up`, `.start`, `.end`: `start` and `end` follow the text direction,
  so `end` points right in a left-to-right app and left in a right-to-left app), `style` (a `StratumCaretGlyph`:
  `StratumCaretGlyph.regular`, the default, a 1.5 px round chevron; `.light`, 1.0 px; in a box of 12 px or less both draw the design's 7 by 3.5 chevron, 1 px wide with flat caps, scaled by side over 12; `.fill`, a solid triangle),
  `size` (a `WidgetSize`; the side is the caret's own, `extraTiny` 8 px to `extraHuge` 32 px and `medium` 16 px, read as
  `StratumCaretMetrics.of(size).side`; null takes the theme's default widget size for the current window size) or
  `customSize` (sets both `customWidth` and `customHeight`: any side in logical pixels, must be finite and above 0),
  `metrics` (a `StratumCaretMetrics`, such as `StratumCaretMetrics.of(WidgetSize.large).copyWith(side: 12)`, that
  replaces the side for this caret alone; `customSize` still wins), and `color` (a `ColorEnum`: the theme's
  `icon.color.<name>` token, with `red`, `green`, and `amber` reading `negative`, `positive`, and `warning`; else
  `icon.default.primary`) or `customColor` (any color, as given). Above 12 px the line width stays
  the same at every size, and the glyph sits centered in its square box and never stretches. Change
  `direction` to turn it: it turns the short way over the theme's `fast` level, a half turn back the way the last
  half turn came, and shows the new direction at once under reduced motion or when the text direction flips. It
  adds nothing to the semantics tree: announce expanded or collapsed on the component that holds it. It takes no
  `state`, `feedbackState`, `loading`, or `windowSize`; `customStyle` takes a `StratumCaretStyle`, the 16
  `WidgetStyle` fields its childless box shows (no `padding`, `alignment`, `clipBehavior`, `foregroundBlur`, or min
  and max sizes), and styles the box, never the glyph: a `width` or `height` grows the box past its side, the glyph
  keeps its size and sits centered, and the box never shrinks below the glyph. `componentPartDefaults: (theme) =>
  {StratumCaret: StratumCaretStyle(...)}` restyles every caret's box; a `componentDefaults` entry under
  `StratumCaret` fails a debug assert.

**Short example:** `StratumCaret(direction: StratumCaretDirection.up, style: StratumCaretGlyph.fill)`

**Key props:** `direction`, `style`, `size` or `customSize`, `color` or `customColor`, and `customStyle`, each described
under When to use and not.

**Variants:** Three glyphs, `StratumCaretGlyph.regular`, `.light`, and `.fill`, in four directions,
`StratumCaretDirection.down`, `.up`, `.start`, and `.end`.

**Slots:** —

**Responsive props:** None: it takes no `windowSize`; `start` and `end` follow the text direction.

**Accessibility:** It adds nothing to the semantics tree, so the component that holds it announces expanded or
collapsed; under reduced motion it shows the new direction at once.

**Related:** The Disclosure components and Dropdown are the components a caret marks open or closed.

**Catalog path:** Utility / Caret

## Select background

**When to use and not:** Paint the chosen-item surface behind a row, tile, or segment that is selected; not for a
standalone action with its own pressed look (use a button), and not for hover or keyboard focus (use the focus ring).

- **`StratumSelectBackground`** — `StratumSelectBackground(isSelected: chosen, child: row)` paints a rounded surface
  behind `child` while `isSelected` is `true` and nothing while `false`. The surface fills `child`'s box, so it grows
  with the content and with larger text. `style` (a `StratumSelectBackgroundStyle`: `.solid`, the default, draws a 1 px
  shaded control border inside the surface; `.outline` draws a 1 px brand border outside it, a shape cue beside the
  fill; the holder leaves 1 px of room around an outline item, or a clip such as a scroll view or `ClipRRect` cuts the
  border) and `color` (the shared `ColorEnum` prop: `ColorEnum.brand` or null fills the subtle brand background,
  `ColorEnum.gray` fills the press tone; any other value fails an assertion in a debug build and draws brand in a
  release build) pick the look. The surface fades in and out over the theme's default motion with
  `Curves.easeInOutSine`, and changes at once under reduced motion. While `isSelected` is `true` the surface marks
  `child` selected for a screen reader; it adds no Tab stop and binds no key, so the item that holds it takes focus
  and input. A `child` of several semantics nodes merges into one node, so wrap one item, not a group of controls. `customStyle` (a `WidgetStyle`) merges over
  the surface's own look, so every field it sets wins and every other field keeps its default; set `backgroundColor`
  there when a text ratio of 4.5:1 is needed on a custom fill. It forwards `themeMode` but no `disabled`, `loading`,
  or size: the holder owns those.

**Short example:** `StratumSelectBackground(isSelected: true, style: StratumSelectBackgroundStyle.outline, child: Text('Monthly'))`

**Key props:** `isSelected`, `child`, `style`, `color`, and `customStyle`, each described under When to use and not.

**Variants:** Two styles, `StratumSelectBackgroundStyle.solid` and `.outline`, in two colors, `ColorEnum.brand` and
`ColorEnum.gray`.

**Slots:** `child`, the content the surface sits behind.

**Responsive props:** None: the surface follows its child's size.

**Accessibility:** The fill alone is color-only meaning, so add a second cue in the child, such as a check icon; the
surface sets the selected flag on its child for a screen reader and shows at once under reduced motion.

**Related:** Focus ring shows keyboard focus on the same item; a list or grid component holds the rows it wraps.

**Catalog path:** Utility / SelectBackground

## Web zoom

**When to use and not:** Let the EndUser pinch to zoom and pan a web app to read small text and controls; not for the
page inside a web view, and not on the other five platforms.

- **`StratumWebZoom`** — wrap a web app, or the part of it to zoom, in `StratumWebZoom(child: app)`. On the web the
  EndUser pinches, on a touch screen or a trackpad, to zoom between `minScale` (default 1.0, so the app never shrinks
  below its own layout) and `maxScale` (default 2.5), pans the zoomed app, and sees it clipped to the zoom's bounds.
  A double tap, by touch or stylus, zooms in to twice `minScale` (at most `maxScale`) about the tapped point; when
  the app is zoomed in at all, by a double tap or a pinch, a double tap returns it to `minScale`. The double tap
  zooms only on a spot where nothing inside the child takes a tap: a button, a link, a text field, a slider, or a
  `SelectionArea` inside the child keeps its taps and the scale stays. Nested zooms: only the innermost one acts. A
  tap handler around the zoom, such as a keyboard-dismiss `GestureDetector(onTap:)` or a page-wide `SelectionArea`,
  still gets each tap. It never blocks the zoom on a spot where only a scroll view, or nothing, lies inside the
  child, since a scroll view's drag takes no tap; over a tap target inside the child, such as a button, it keeps the
  tap and the scale stays. Under any gesture detector
  around the zoom, such as that handler, a scroll view around the zoom, or an outer web zoom, a slider inside the
  child no longer blocks the zoom. The mouse wheel never zooms and keeps scrolling the list under the
  pointer. While the app is not zoomed in, a mouse drag stays with the child too. On Android, iOS, macOS, Windows,
  and Linux it builds the child alone. A `maxScale` below `minScale`, or a `minScale` of 0 or less, fails an
  assertion in debug builds on every platform. It does not zoom the page inside a `StratumWebView`.

**Short example:** `StratumWebZoom(maxScale: 3, child: app)`

**Key props:** `minScale` (default 1.0) and `maxScale` (default 2.5).

**Variants:** —

**Slots:** `child`: the app, or the part of it to zoom.

**Responsive props:** —

**Accessibility:** It adds no semantics and no focus stop, and it handles no key: the browser's own zoom keys
(`Ctrl`/`Cmd` with `=`, `-`, `0`) stay the keyboard way to zoom. The double tap is the single-pointer way to zoom.
The double tap eases to its scale over the theme's default motion. New limits that leave the zoom outside them ease
it to the nearest limit. Under reduced motion both jump to the target at once.

**Related:** Web view keeps its page unzoomed inside the zoomed app.

**Catalog path:** Utility / Web zoom

## Planned

—
