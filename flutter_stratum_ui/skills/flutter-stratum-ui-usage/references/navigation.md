# Navigation

## Breadcrumb

**When to use and not:** Show where a page sits in a deep hierarchy, one section per level from the root to the
current page; for the steps of a task, use a stepper instead.

**Short example:**

```dart
StratumBreadcrumb(
  items: [
    StratumBreadcrumbItem(label: 'Home', onPressed: goHome),
    StratumBreadcrumbItem(label: 'Projects', onPressed: goProjects),
    const StratumBreadcrumbItem(label: 'Stratum'),
  ],
)
```

**Key props:** `items` (required), `separator`, `semanticsLabel`, `currentPageLabel`, `size`, `customWidth`,
`customHeight`, and `metrics`.

- **`StratumBreadcrumbItem`** — one section: `label` (required, not empty), `onPressed`, `icon`, and `disabled`. The
  last item is the page shown, so its `onPressed` and `disabled` are ignored. An earlier section with an `onPressed`
  is a link; one without it is plain text with no hover, press, or focus.
- An empty `items` draws nothing.
- In a parent narrower than the row, the middle labels shrink first, each to at least an ellipsis, then the first
  and last labels shrink to a minimum; past that the row scrolls sideways, so every section stays reachable.
  `customWidth` sets the width in px; without it the breadcrumb fills the width its parent gives.
- A cut label shows its full text in a tooltip on a pointer rest, on a link's keyboard focus, or on a long press; the
  page shown and a plain section open on a rest or a long press only. A long press never follows the link. The tooltip
  needs an `Overlay` above the breadcrumb, as an app's `MaterialApp` or `WidgetsApp` gives.

**Variants:** Three separators and the drawn size steps.

- **`StratumBreadcrumbSeparator`** — `const StratumBreadcrumbSeparator.arrow()` (the default, a caret that points
  left under right-to-left text), `.slash()`, or `.text('>')` for your own mark (not empty).
- `size` picks the step; `customHeight` sets the height of each section link in px, and its text, icon, padding, and
  gap take the largest step that fits it. `metrics` (`StratumBreadcrumbMetrics`) replaces the lengths of the step for
  one breadcrumb, below a custom height.

**Slots:** `icon` on an item draws before its label, sized and colored by the breadcrumb.

**Responsive props:** `customWidth` and the shrink-then-scroll rule above.

**Accessibility:** The breadcrumb reads as a navigation region named `semanticsLabel` (else the built-in label);
each earlier section with an `onPressed` reads as a link by its full label, and the last reads as plain text that
ends with `currentPageLabel` (else the built-in current page marker).

**Related:** Use a stepper for the steps of a task; use tabs to switch views in one place.

**Catalog path:** Navigation / Breadcrumb

## Tabs

**When to use and not:** Switch between views that share one place on screen; for views in a fixed order, use a
stepper instead. The bar draws only itself: place each tab's content yourself.

**Short example:**

```dart
StratumTabs(
  items: const [
    StratumTabItem(label: 'Overview'),
    StratumTabItem(label: 'Activity', closable: true),
  ],
  selectedIndex: index,
  onSelected: (value) => setState(() => index = value),
  onClose: (value) => setState(() => close(value)),
)
```

**Key props:** `items` and `selectedIndex` (both required), `style`, `direction`, `iconPosition`, `size`,
`customWidth`, `customHeight`, `metrics`, `onSelected`, `onClose`, `closeButtonLabel`, and `positionLabel`.

- The bar is controlled: you own the list and the index. A tap on a tab calls `onSelected` with its index. A tap on
  a close button calls `onClose` with the tab's index, then `onSelected` with the index to select in the list
  without the closed tab, unless the selection needs no change. A closable tab acts on its close button only while
  `onClose` is set.
- A negative `selectedIndex` asserts in debug builds; an index past the last tab selects the last one.
- **`StratumTabItem`** — `label` (required, not empty), `closable`, `badge`, `icon`, `disabled`, `showLabel`, and
  `semanticsLabel`. A tab with `showLabel` false draws no label text and needs a `semanticsLabel`, which a screen
  reader reads in place of `label` when set. A closable tab draws a close glyph after its label; `badge` is a slot
  for a counter or badge, drawn after the label and before the glyph. A bar with its icons on top draws neither
  part, and a debug build asserts on an item that sets one.
- The selected tab's mark moves to the new tab with a slide on the theme's `fast` level, and jumps under reduced
  motion.
- The close glyph is a 7 px cross; its box is 16 px at small and 24 px at medium and large, and its hit area is at
  least the platform's tap size, centered on the glyph.

**Variants:** Four styles, two directions, and two icon positions.

- **`StratumTabsStyle`** — `filled` (the default; tabs on a shaded track, the selected one a bordered card),
  `underline` (bare tabs, the selected one underlined), `outline` (tabs joined into one outlined strip), and
  `shaded` (separate tabs, the selected one with a quiet fill and border). In an outline bar the first tab rounds
  its start corners and the last its end corners, so right-to-left text mirrors them; in a vertical outline bar the
  first tab rounds its two top corners and the last its two bottom corners; a lone tab rounds all four.
- **`StratumTabsDirection`** — `horizontal` (the default) or `vertical`, which stacks the tabs in a column. A
  vertical bar takes no `underline` style: a debug build asserts and a release build draws filled. A vertical bar
  is one column wide and its tabs fill it; a tab's label wraps inside the column and grows the tab taller, and its
  content starts at the start edge of the tab.
- **`StratumTabIconPosition`** — `start` (the default, the icon before the label) or `top` (the icon above it,
  each centered on the tab; a vertical column is narrower then).
- `customHeight` sets the height of each tab in px, and its text, padding, and corners take the largest step that
  fits it; `customWidth` replaces the width the direction gives. `metrics` (`StratumTabsMetrics`) replaces the
  lengths of the step for one bar; a vertical bar reads `verticalTabHeight`, `verticalTabGap`, and
  `verticalColumnWidth`.

**Slots:** `icon` and `badge` on an item.

**Responsive props:** `size` picks the step; `customWidth` and `customHeight` set the bar's own lengths.

**Accessibility:** The bar reads as a tab bar and each tab as one tab with its label, its place, its badge, and
whether it is selected and enabled; a close button reads apart from its tab. `closeButtonLabel` replaces the
built-in close label and `positionLabel` builds the place text such as "tab 2 of 5"; neither may be empty.

**Related:** Place each tab's content beside the bar; a stepper fits views in a fixed order.

**Catalog path:** Navigation / Tabs

## Tree view

**When to use and not:** Browse a nested set such as folders or categories as indented rows the user opens and
closes; for a flat set, use a list instead.

**Short example:**

```dart
SizedBox(
  height: 320,
  child: StratumTreeView(
    nodes: const [
      StratumTreeNode(
        id: 'docs',
        label: 'Docs',
        children: [StratumTreeNode(id: 'readme', label: 'README')],
      ),
    ],
    expandedIds: expanded,
    selectedId: selected,
    onSelected: (id) => setState(() => selected = id),
    onExpandChanged: (id, open) => setState(
      () => expanded = open ? {...expanded, id} : ({...expanded}..remove(id)),
    ),
  ),
)
```

**Key props:** `nodes` (required), `expandedIds`, `selectedId`, `showGuideLines`, `size`, `customWidth`,
`customHeight`, `metrics`, `onSelected`, `onExpandChanged`, `loadingLabel`, `levelLabel`, `positionLabel`,
`expandedLabel`, and `collapsedLabel`.

- The tree is controlled: a row is open when its id is in `expandedIds` and selected when its id is `selectedId`, so
  fresh node objects with the same ids keep both. A change of `expandedIds` opens and closes rows with a slide on
  the theme's `normal` level, a jump under reduced motion.
- A tap on an expandable row's body selects it, through `onSelected`, and then asks `onExpandChanged` to toggle it;
  a tap on its chevron only toggles. Enter acts on the tracked row as a tap on its body does.
- **`StratumTreeNode`** — `id` (required, unique in the tree, not empty), `label` (required, not empty),
  `trailingCaption`, `bottomCaption`, `icon`, `disabled`, `expandable`, `loading`, and `children`. An `expandable`
  node shows its chevron before it has `children`, so you can fetch them when the user opens it; a `loading` node
  draws a spinner at the end of its row.
- A label or `bottomCaption` cut short shows its full text in a tooltip on a pointer rest or a long press; on the
  row's keyboard focus the label's opens when the label is cut, else the cut caption's. A `trailingCaption` opens
  none. A long press never selects the row. The tooltip needs an `Overlay` above the tree, as an app gives.
- The tree scrolls its own rows and only rows on screen build, so its parent must bound its height: a debug build
  asserts otherwise. It takes the full width its parent gives, or `customWidth` in px.
- Keyboard: the tree is one Tab stop that tracks one row. The up and down arrows move to the previous and next
  enabled row, the right arrow opens a closed row or enters an open one, and the left arrow closes an open row or
  returns to its parent; both swap under right-to-left.

**Variants:** With or without guide lines, and the drawn size steps.

- `showGuideLines` paints a guide line in each level of the indent.
- `customHeight` sets the height of every row in px, and the text, captions, icon, chevron, level space, padding,
  and gap take the largest step that fits it. `metrics` (`StratumTreeViewMetrics`) replaces the lengths of the step
  for one tree, below a custom height.

**Slots:** `icon`, `trailingCaption`, and `bottomCaption` on a node.

**Responsive props:** `customWidth` and `customHeight`; the tree scrolls inside the height its parent gives. Its rows
pad by the media padding above and below, as a layout scroll view does, so the last row ends clear of a page's
floating `bottom` and an arrow keeps the tracked row between those insets; wrap the tree in
`MediaQuery.removePadding(context: context, removeTop: true, removeBottom: true, child: ...)` where it sits away from
the screen edges.

**Accessibility:** Each row reads as a list item with its text, captions, level, position, and open state; a
loading row reads the loading label too, and the selected row reads as selected. A screen reader gets the open or
close action on an enabled expandable row. `levelLabel`, `positionLabel`, `expandedLabel`, `collapsedLabel`, and
`loadingLabel` replace the built-in texts; none may be empty.

**Related:** A breadcrumb shows the path to one page of a hierarchy; a tree shows the hierarchy itself.

**Catalog path:** Navigation / Tree view

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumSideNavigation` (Side navigation): planned
- `StratumTopAndBottomNavigation` (Top and bottom navigation): planned
- `StratumTopNavigation` (TopNavigation): planned
- `StratumPagination` (Pagination): planned
