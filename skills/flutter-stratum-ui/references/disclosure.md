# Disclosure

## Accordion

**When to use and not:** Keep secondary content, such as advanced settings or a filter list, closed until the user asks
for it. Plain text alone takes `StratumAccordion.text`; a multi-level hierarchy takes a tree view, and hiding the only
way to finish a task inside a closed section is a mistake.

- **`StratumAccordion`** — add `StratumAccordion(label: 'Shipping options', body: <the widget the section shows>)`.
  `StratumAccordion.text(label: 'Can I change my address?', content: 'Yes, until the parcel leaves.')` draws a string
  as the body in the section's own text style. `label` is required and an empty `label`, `content`, `helperText`,
  `helperEndText`, `expandedLabel`, `collapsedLabel`, or `loadingLabel` asserts in debug builds. The section fills the
  width its parent gives; `customWidth` sets another. A `StratumAccordionStyle` (`simple`, `outline`, or `shaded`;
  default `simple`) draws at one of three sizes held in code by `StratumAccordionMetrics`: `large` with a 66 px header
  with a helper text, `medium` 52 px, `small` 40 px. The header hugs its content between a top and bottom padding of 12,
  6, and 4 px, so one with only a label is 48, 36, and 24 px, and the caret, icon, spinner, and end text pin to the
  top padding. A null `size` draws `large`, whatever the theme's default size, and any other explicit `size` asserts.
  The header grows with a larger text scale and to the platform tap target, so the small header is 48 px tall on Android
  and 44 px on iOS. `customHeight` picks the largest
  step it fits and sets the header height, never below the small header.
- **Open and closed** — a tap, a click, Enter, or Space on the header toggles the section and focus stays on it.
  Pass `expanded` to own the state: the section then shows that value and reports each request through
  `onExpansionChanged(bool)` without changing itself, so a parent that ignores the callback keeps the section as it
  is. Leave `expanded` null and the section keeps its own state, starting from `initiallyExpanded` (default closed);
  a `PageStorageKey` on it keeps that state when a lazy list scrolls it away and back. The body opens with a size and
  fade on the theme's default motion level and the caret turns a quarter turn on that same level; under reduced
  motion the size change and the caret turn land in one frame, while the body fade and the hover and press overlay keep
  their durations. A closed body takes no Tab stop and is hidden from a screen reader.
- **Header parts** — `helperText` sits under the label and `helperEndText` at the header end (null hides each; when the end text
  does not fit beside the label's texts, at a larger text scale or in a narrow header, it moves under them and wraps
  inside the width). `icon` shows before the label, `caretSide`
  (`StratumAccordionCaretSide.start`, the default, or `end`) places the caret, and both mirror under right-to-left text.
  `loading: true` draws a spinner before a caret at the end, or as the last part with the caret at the start, while the header
  still toggles; `disabled: true`, or a `StratumDisabled` above, ignores a tap, takes no Tab stop, and keeps the open
  state. `disabled: true` draws the normal look faded as one to the theme's disabled opacity. Under a disabled
  `StratumDisabled` ancestor that fades, the ancestor's fade is the one dim; under one that does not fade (`dims: false`
  or `opacity: 1`) the section draws its normal look and still ignores input. On an outline or shaded header a hover
  or press draws a light overlay, rounded at the top corners only while the section is open; a simple header draws
  none. `state` (forces the hovered or pressed look for a preview; a look only, it takes no input) draws that overlay
  without a pointer. A parent that stops passing `expanded` leaves the section in the state it last showed.
- **Screen reader** — the header reads as a button named by `label`, with the helper texts as its hint and
  "Expanded" or "Collapsed" as its value; `expandedLabel` and `collapsedLabel` replace those built-in words. While
  `loading`, a live region announces the built-in loading label, or `loadingLabel`.
- **Text body** — `StratumAccordion.text` lines its text under the label of a simple or outline section, after the
  caret and icon spacers, with 16 px on the right; a shaded section pads its panel at the sides by 16, 12, and 8 px.
- **`StratumAccordionCustomStyle`** — `StratumAccordionCustomStyle(background: ..., borderColor: ..., foreground: ...,
  helperColor: ...)` sets this section's own colors; each field left null keeps the themed value. `foreground` colors the label, icon, and
  caret, never the content of `StratumAccordion.text`, which keeps the themed primary text color. The themed helper
  text color measures under 4.5:1 on the page in the light theme, so set `helperColor` to a color that passes on your
  surface when the section shows helper text.

**Short example:** `StratumAccordion(label: 'Shipping options', body: <the widget the section shows>)`

**Key props:** `label`, `body`, `content`, `helperText`, `helperEndText`, `icon`, `caretSide`, `expanded`,
`onExpansionChanged`, `initiallyExpanded`, `expandedLabel`, `collapsedLabel`, `loadingLabel`, `style`, `size`,
`customWidth`, `customHeight`, `state`, `disabled`, `loading`, `themeMode`, and `customStyle`, each described above.

**Variants:** `style` (three) at `size` large, medium, and small; closed, open, disabled, loading, hovered, and pressed; the
caret at the start or the end; a widget body or a text body.

**Slots:** `body` (any widget) and `icon`.

**Responsive props:** —

**Accessibility:** One button node reads `label`, the helper texts as its hint, and the open or closed state as its
value. Tab reaches the header; Enter and Space toggle it. The open state shows in the caret turn and the visible body,
never in color alone. A closed body is out of the Tab order and the screen reader's reach. The header wraps its texts
and grows at a larger text scale.

**Related:** `StratumInkWell` is its tap surface; `StratumCaret` is drawn inside it; `StratumDisabled` carries the
disabled look.

**Catalog path:** Disclosure / Accordion / Accordion (the slot `body` form); the `StratumAccordion.text` form is
Disclosure / Accordion / Text accordion

## Accordion group

**When to use and not:** Show several related sections as one list, such as an FAQ or a settings category. One
section that collapses takes a single `StratumAccordion`; a multi-level hierarchy takes a tree view.

- **`StratumAccordionGroup`** — add `StratumAccordionGroup(children: [StratumAccordion.text(label: ..., content: ...),
  ...])`. It shows one row per child, in order, with no cap, and an empty list draws nothing. Each row stays an
  independent `StratumAccordion` with its own open state, so any number stay open at once and opening one never closes
  another. Put a heading above the group: it has no role of its own.
- **Style and size** — the group's `style` and `size` apply to every row and win over a row's own, as do its width and
  header height, so a row's own `customWidth` and `customHeight` are ignored under a group; set them on the group. A null `style` draws `simple` rows and a null `size` `large`, whatever the theme's default size; an explicit size other than
  `large`, `medium`, or `small` asserts in debug builds. `StratumAccordionStyle.outline` joins the rows in one bordered
  box with a 1 px line between rows and no border on a row. `simple` rows sit 1 px apart; `shaded` rows sit 8, 6, and 4
  px apart at `large`, `medium`, and `small`.
- **Width and height** — the group fills the width its parent gives; `customWidth` sets another. `customHeight` picks
  the largest size whose header fits it, for every row.
- **Keyboard** — Tab reaches each header in row order and enters an open row's body before the next header; Enter or
  Space toggles the focused row. `disabled: true` takes every row out of the Tab order and fades the whole group once to
  the theme's disabled opacity, unless a disabled `StratumDisabled` ancestor already fades it: then its fade is the one dim.
  A `StratumAccordion` placed inside a row's body stands alone: it keeps its own style and size.
  `themeMode` picks the theme of the group's border, corners, and gaps.

**Short example:** `StratumAccordionGroup(style: StratumAccordionStyle.outline, children: [<the rows>])`

**Key props:** `children`, `style`, `size`, `customWidth`, `customHeight`, `disabled`, `themeMode`, `windowSize`.

**Variants:** `style` (three) at `size` large, medium, and small.

**Slots:** `children` (`StratumAccordion` rows).

**Responsive props:** —

**Accessibility:** Each header is a button that reads its open or closed state; the group adds no node. Tab order
follows the rows. The open state shows in each caret and body, never in color alone.

**Related:** `StratumAccordion` is its row, `StratumAccordion.text` its usual child.

**Catalog path:** Disclosure / Accordion / Accordion group
