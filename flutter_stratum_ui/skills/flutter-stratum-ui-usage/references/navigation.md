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
`customHeight`, `metrics`, and `endsAtParent`.

- **`StratumBreadcrumbItem`** — one section: `label`, `semanticLabel`, `onPressed`, `icon`, and `disabled`. Give a
  non-empty `label`, or an `icon` with a non-empty `semanticLabel` for a section that draws the icon alone; an item
  with neither fails a debug assert. With `endsAtParent` off, the last item is the page shown, so its `onPressed` and
  `disabled` are ignored. An earlier section with an `onPressed` is a link; one without it is plain text with no hover, press, or
  focus.
- `endsAtParent: true` ends the trail at a parent page, not the page shown: the last section is a link with its own
  `onPressed` and `disabled`, a Tab stop, the hover and press fills, and no `currentPageLabel` marker.
- An empty `items` draws nothing.
- In a parent narrower than the row, the middle labels shrink first, each to at least an ellipsis, then the first
  and last labels shrink to a minimum; past that the row scrolls sideways, so every section stays reachable.
  `customWidth` sets the width in px; without it the breadcrumb fills the width its parent gives.
- Its min intrinsic width is the width below which the row scrolls, and its max intrinsic width is its natural width,
  so a `Row`, `IntrinsicWidth`, or `Table` around it reads both.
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
ends with `currentPageLabel` (else the built-in current page marker). An icon-only section reads its
`semanticLabel` in place of the label.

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

**Key props:** `items` and `selectedIndex` (both required), `style`, `equalWidth`, `direction`, `iconPosition`,
`size`, `customWidth`, `customHeight`, `metrics`, `onSelected`, `onClose`, `closeButtonLabel`, and `positionLabel`.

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
- A tab keeps one size, selected or not: each label takes the room of its medium weight text, which the selected tab
  draws, so a selection moves no tab.
- `equalWidth` (false by default) makes every tab of a horizontal bar as wide as its widest one. With a
  `customWidth` that has room to spare, the tabs share it equally; tabs that outgrow the bar keep the widest width
  and the bar scrolls. A vertical bar ignores it.
- The selected tab's mark moves to the new tab with a slide on the theme's `fast` level, and jumps under reduced
  motion. An `outline` mark always jumps, and both tabs take their new fill and border at once; the bar still
  scrolls to the new tab with that motion.
- A bar that scrolls brings its selected tab to the middle, as far as the bar's two ends allow. In a bar wider than
  that tab, the tabs on both sides of it show; a disabled one takes no click. A bar that fits does not move.
- In a bar that scrolls, after a press that selects a tab, a second press on the same spot within the double-click time does nothing, on a
  tab or a close button. A key or a screen reader's tap is not held back.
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

**Key props:** `nodes` (required), `expandedIds`, `selectedId`, `showGuideLines`, `showExpandButton`,
`rowTapAction`, `size`, `customWidth`, `customHeight`, `metrics`, `onSelected`, `onExpandChanged`, `loadingLabel`,
`levelLabel`, `positionLabel`, `expandedLabel`, and `collapsedLabel`.

- The tree is controlled: a row is open when its id is in `expandedIds` and selected when its id is `selectedId`, so
  fresh node objects with the same ids keep both. A change of `expandedIds` opens and closes rows with a slide on
  the theme's `fast` level, a jump under reduced motion.
- A tap on an expandable row's body does one thing, by `rowTapAction`: it selects the row through `onSelected`, or
  asks `onExpandChanged` to toggle it. A tap on its chevron only toggles, and a tap on a row with no children selects
  it. With no `onSelected`, a tap on an expandable row toggles it under both values. Enter acts on the tracked row as
  a tap on its body does.
- Give every row of a tree an `icon`, or none, so the rows read alike. At rest the icon is what shows whether a folder
  is open, so pass a different icon for an open folder.
- **`StratumTreeNode`** — `id` (required, unique in the tree, not empty), `label` (required, not empty),
  `trailingCaption`, `bottomCaption`, `icon`, `disabled`, `expandable`, `loading`, and `children`. An `expandable`
  node can be opened before it has `children`, so you can fetch them when the user opens it; a `loading` node
  draws a spinner at the end of its row.
- A label or `bottomCaption` cut short shows its full text in a tooltip on a pointer rest or a long press; on the
  row's keyboard focus the label's opens when the label is cut, else the cut caption's. A `trailingCaption` opens
  none. A long press never selects the row. The tooltip needs an `Overlay` above the tree, as an app gives.
- The tree scrolls its own rows and only rows on screen build, so its parent must bound its height: a debug build
  asserts otherwise. It takes the full width its parent gives, or `customWidth` in px.
- Keyboard: the tree is one Tab stop that tracks one row. The up and down arrows move to the previous and next
  enabled row, the right arrow opens a closed row or enters an open one, and the left arrow closes an open row or
  returns to its parent; both swap under right-to-left.

**Variants:** The place of the expand button, what a row tap does, guide lines, and the drawn size steps.

- **`StratumTreeExpandButtonMode`** (`showExpandButton`) — `onHover`, the default: a row with an icon and sub items
  draws the icon at rest, and its chevron takes the icon's place while the row is hovered, pressed, or carries the
  keyboard focus ring. A row with sub items and no icon always shows its chevron, and a disabled row with an icon
  never does. `always`: the chevron and the icon stand side by side. On iOS and Android, in a browser too, the tree
  draws as `always` whatever you pass, since a touch pointer never hovers.
- **`StratumTreeRowTapAction`** (`rowTapAction`) — `select`, the default: a tap on an expandable row selects it and
  leaves it open or closed. `toggle`: the tap opens or closes it and does not call `onSelected`; use it where a folder
  holds no content of its own.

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

## Top navigation

**When to use and not:** Give every page one consistent top bar for its page-level controls; for the main
navigation in a side panel, use the side navigation instead. The bar draws only itself and keeps its look while
the content under it scrolls.

**Short example:** A modal-header-like bar with a title, a back control, and a close button. It pins the mobile
look with `windowSize`, since a desktop title bar at the normal position draws no close button.

```dart
StratumTopNavigation(
  type: StratumTopNavigationType.title,
  windowSize: WindowSize.mobile,
  title: 'Settings',
  onBack: () => Navigator.of(context).pop(),
  closeButton: StratumCloseButton(
    semanticLabel: 'Close settings',
    onPressed: dismiss,
  ),
)
```

**Key props:** `type`, `position`, `align`, `title`, `icon`, `brand`, `searchField`, `badge`, `breadcrumbs`, `sortButton`,
`filterButton`, `closeButton`, `minimizeButton`, `searchButton`, `infoButton`, `moreButton`, `showSubMenu`, `left`,
`center`, `right`, `onBack`, `onForward`, `backLabel`, `forwardLabel`, `fullWidth`, `primary`, and `windowSize`.
`breadcrumbs` holds the parent pages only: the desktop title look draws it after the back and forward controls,
then one trailing separator in the breadcrumb's own separator look, then the icon and the title, so leave the
current page out of it. The bar ends the trail at a parent link, so give every item, the last included, its
`onPressed`; the last one is a link too and reads no current page marker. With `breadcrumbs`, the title keeps its
own width and the breadcrumbs shrink and scroll first.

- A window of watch or mobile size draws the mobile look and a larger window the desktop look, from `windowSize`
  or the nearest window size scope.
- **Back control** — the `title` and `search` types draw it when `onBack` is set; `base` and `brand` draw none. The
  mobile look draws a back button, the desktop look a back and forward pair, and the right side position a close
  drawer button. `onForward` runs on the pair's forward half; null draws it disabled; on the mobile and right side looks, which draw
  no pair, `onForward` and `forwardLabel` are dropped. Without `onBack` nothing draws, and a given `onForward` or
  `forwardLabel` is dropped and reported.
- `backLabel` and `forwardLabel` replace the built-in Back and Next names; leave them null to follow the app's
  language.
- `showSubMenu` true draws a caret at the row's end; it only shows a sub menu exists and takes no press.
- `primary` true, the default, draws the bar at the top of the screen; pass `false` for a bar inside a modal or sheet,
  which trims the top inset and height floor of the mobile and right-side looks from 20 and 72 px to 12 and 64 px.
- `fullWidth` false stops the row at the theme's content width and centres it; true fills the bar. A capped row draws
  `minimizeButton` outside the row, 8 px in from the bar's start edge and centred in height; when the room there is
  short, the row moves toward the end just enough to clear it. A full-width bar draws it as the row's first part and
  pushes the rest along. Pass `minimizeButton` as a `StratumIconButton` with `style: StratumButtonStyle.ghost` and
  `size: WidgetSize.large`; any other look asserts in debug and still draws. A resize keeps focus and slot state.
- The bar draws its back control, the back and forward pair, the close-drawer control, and the `sortButton`,
  `filterButton`, and `closeButton` at their drawn size on every platform (40 px, the pair 80 px) and `minimizeButton`
  at its own 48 px,
  growing only each one's tap area and screen-reader node to the platform minimum, and keeps the paddings and heights
  Figma draws. The `left`, `center`, and `right` slots, the `searchButton`, `infoButton`, and `moreButton`, and the
  breadcrumbs keep their own platform tap target; a bar holding one taller than its row draws grows to hug it and
  clips nothing.
- Pass the bar in the page's top slot; it spans the width its parent gives, which must be bounded (inside a `Row`,
  wrap it in `Expanded`), and is at least as high as its look draws it. The drawn bar follows its content in any
  parent, with no wrapping: a slot child that fills its height does not stretch the bar, and one that forces an
  infinite height raises a layout error. A tight parent (`Expanded`, `Positioned.fill`) gives the box the parent's
  height, with the bar drawn at its top.
- `align: StratumTopNavigationAlign.center` puts the middle of a mobile `base` or `title` bar in the middle of the
  bar: the `center` slot at its own width, or the icon, title, badge, and info control together. `start`, the default,
  draws as before. A side that reaches into the middle part moves it just clear; with no place left, parts give up
  room as at `start`. A centered `title` bar draws no `sortButton` or `filterButton`, and every other look draws the
  `start` align; a debug build reports both.
- A bar with no `title` gives up room in a fixed order too, each part down to nothing before the next moves: the
  `center` from 200 px on the desktop looks (it keeps no floor on the mobile and right-side looks), then the `right`
  slot, then the `left` slot, each clipping its content. A search bar's field fills the room the other parts leave;
  in a short row the `right` slot gives up first, the field keeps its least width, and the end controls clip last. The brand
  part, the back and close-drawer controls, and the minimize button keep their size; the end controls of a search bar
  clip last. The center sits on the bar's middle when it fits between the others, else right after the start cell. A
  scroll view or other widget that fills its width in `left` or `right` needs a bounded width (a `SizedBox` with a
  width) for the center to show. A row too short for `left` or `right` at its own width asks it for its least intrinsic
  width, so a slot there holds no `LayoutBuilder`. A control clipped to nothing leaves the focus order and the screen
  reader.
- A bar that shows a `title` gives up room in its own fixed order, each part to its floor before the next moves:
  the breadcrumbs to their least width, then the desktop `center` from 200 px to 0, the `right` slot to its content's
  least width, then the title to its first four characters and an ellipsis. Only a row narrower than all of those
  clips the `right` slot, then the end controls off the row's end edge. The icon, logo, back control, badge, and info
  control keep their size. A row too short for `right` at its own width asks it for its least intrinsic width, so
  `right` there holds no `LayoutBuilder`. A control clipped to nothing leaves the focus order and the screen reader.

**Variants:** Four types and two positions.

- **`StratumTopNavigationType`** — `base` (only the slots), `brand` (a brand mark), `search` (a search field), and
  `title` (the page title).
- **`StratumTopNavigationPosition`** — `normal` (across the top, the default) or `rightSide` (above a side drawer
  on the right of the page). A mobile window ignores it.
- A part the chosen look does not draw is dropped, and a debug build reports each one in a single error that names
  the look; the bar still builds. Pick the look that draws the part:
  - `title` and `badge` and `infoButton` need the `title` type, or the mobile `brand` look; `icon` needs `title`.
  - `searchField` needs `search`; `brand` needs `brand`; a mobile `brand` bar draws `brand` as a 40 px logo.
  - `sortButton`, `filterButton`, `closeButton`, and `moreButton` need a `search` bar, or a mobile or right side
    `title` or mobile `brand` look; `searchButton` needs the same, except `search`.
  - `center` needs `base` (mobile or desktop), or the desktop normal `brand` or `title` look; it drops on `search`,
    the mobile `brand` and `title` looks, and the right side position.
  - `breadcrumbs` and `minimizeButton` need the desktop normal look: `minimizeButton` on `base`, `brand`, and
    `title`, `breadcrumbs` on `title` only.
  - `left` needs `base`, or the desktop `brand` look with no `brand` given; it drops on `title`, `search`, and
    the mobile `brand` look.
  - `showSubMenu` needs a mobile or right side `title`, `search`, or the mobile `brand` look.

**Slots:** Typed parts and free slots.

- Typed parts take one component each: `searchField` (`StratumTextInput`, kept as built; give it the outline style and the medium size, other
  values raise a debug report), `badge`
  (`StratumBadge`), `breadcrumbs` (`StratumBreadcrumb`), `sortButton`, `filterButton`, `closeButton`, and
  `minimizeButton`.
- Free slots take any widget: `left`, `center`, `right`, `icon`, `brand`, `searchButton`, `infoButton`, and
  `moreButton`.

**Responsive props:** `windowSize` picks the mobile or desktop look; `fullWidth` and the row's content width cap
set the bar's own width.

**Accessibility:** The bar reads as one container and its `title` as a heading cut to one line; the back control
reads by `backLabel` and the forward half by `forwardLabel`, each its built-in name when null.

**Related:** Use tabs to switch views under the bar; use a breadcrumb for the path to the page.

**Catalog path:** Navigation / Top and bottom navigation / Top navigation

## Title top navigation

**When to use and not:** Put `StratumTitleTopNavigation` at the top of a page, or of a surface such as a modal or a
drawer, when the bar names it: Back, the page's icon and title, and the actions of that page. For the brand or the
app's own navigation use `StratumTopNavigation`.

**Short example:** A page header with Back and a more button.

```dart
StratumTitleTopNavigation(
  title: 'Settings',
  onBack: () => Navigator.of(context).pop(),
  actions: StratumTopNavigationActions(
    moreButton: StratumIconButton(
      icon: Icons.more_horiz,
      semanticLabel: 'More',
      onPressed: openMore,
    ),
  ),
)
```

**Key props:** `backLabel`, `forwardLabel`, `breadcrumbs`, `icon`, `title`, `badge`, `infoButton`, `center`, `actions`,
`minimizeButton`, `position`, `align`, `fullWidth`, `primary`, `windowSize`, `themeMode`, `onBack`, and `onForward`.

- The bar spans the width its parent gives, which must be bounded: inside a `Row`, wrap it in `Expanded`.
- A window of watch or mobile size draws the phone look and a larger window the desktop look, from `windowSize` or the
  nearest window size scope. On a larger window `position: StratumTopNavigationPosition.rightSide` draws the right-side
  look, as in a drawer; a phone window ignores `position`.
- **Back control:** `onBack` shows it: a back button on the phone look, a close drawer button on the right side, and a
  back and forward pair on the desktop look. `onForward` runs on the pair's forward half; null draws it disabled.
  Without `onBack` nothing draws, `onForward` alone shows no pair. `backLabel` and `forwardLabel` replace the built-in
  Back and Next names.
- `breadcrumbs`, `center`, and `minimizeButton` show on the desktop look only; another look leaves them out with no
  report. `breadcrumbs` holds the parent pages only: the bar draws it after the back and forward pair, then one
  trailing separator, then the icon and the title, so leave the current page out of it. Give every item, the last
  included, its `onPressed`: the bar ends the trail at a parent link.
- An empty `title` counts as none. The desktop look draws a smaller title than the other two, and a hairline under
  the bar.
- The desktop look shows every given action at the end of its row, search, sort, filter, more, and close included.
- `align: StratumTopNavigationAlign.center` applies to the phone look only: the icon, title, badge, and info control
  sit together in the middle of the bar, and a title takes all the room between the two sides. A side that reaches into
  the middle moves them just clear. A centered title shows no sort or filter button, and a debug build names each one
  the app gave.
- Pass `minimizeButton` as a `StratumIconButton` with `style: StratumButtonStyle.ghost` and `size: WidgetSize.large`;
  a debug build reports any other look, and the button still draws. A capped row draws it outside the row, 8 px in from
  the bar's start edge; a full-width bar draws it as the row's first part.
- `primary` true, the default, draws the bar at the top of the screen; pass `false` inside a modal or sheet, which
  trims the top inset and height floor of the phone and right-side looks from 20 and 72 px to 12 and 64 px. The desktop
  look is at least 64 px high. `fullWidth` false stops the row at the theme's content width and centres it.
- A row too narrow for its parts gives up room in this order, each part to its floor before the next moves: the
  breadcrumbs to their least width, then the `center` from 200 px to 0, the `right` slot of the actions to its content's
  least width, then the title to its first four characters and an ellipsis. Only a row narrower than all of those clips
  the actions off the row's end. A bar with no title follows the same order without the title's step. The back control,
  icon, badge, and info control keep their size.

**Slots:** `breadcrumbs` (`StratumBreadcrumb`), `badge` (`StratumBadge`), `actions` (`StratumTopNavigationActions`),
and `minimizeButton` (`StratumIconButton`) are typed; `icon`, `infoButton`, and `center` take any widget.

**Accessibility:** The bar reads as one container and its `title` as a heading cut to one line; the back control reads
by `backLabel` and the forward half by `forwardLabel`, each its built-in name when null. A part clipped to nothing
leaves the focus order and the screen reader, and focus on Back moves to the Back control of a new look.

**Related:** Use the top navigation actions for the buttons at the end of the bar.

**Catalog path:** Navigation / Top and bottom navigation / Title top navigation

## Search top navigation

**When to use and not:** Put `StratumSearchTopNavigation` at the top of a search page, where the search field takes the
place of the page title on a phone or in a side panel. When search is one action beside a title, give the search button
to `StratumTitleTopNavigation` instead.

**Short example:** A product search page with Back, sort, and filter.

```dart
StratumSearchTopNavigation(
  searchField: StratumTextInput(
    label: 'Search products',
    placeholder: 'Name or code',
    size: WidgetSize.medium,
    onSubmitted: search,
  ),
  onBack: () => Navigator.of(context).pop(),
  actions: StratumTopNavigationActions(
    sortButton: StratumSortButton(semanticLabel: 'Sort', onPressed: sort),
    filterButton: StratumFilterButton(semanticLabel: 'Filter', onPressed: filter),
  ),
)
```

**Key props:** `searchField` (required), `backLabel`, `actions`, `position`, `fullWidth`, `primary`, `windowSize`,
`themeMode`, and `onBack`.

- The bar spans the width its parent gives, which must be bounded: inside a `Row`, wrap it in `Expanded`.
- At `position: StratumTopNavigationPosition.normal`, the default, every window draws the phone look; there is no
  desktop look. On a window larger than a phone `rightSide` draws the right-side look, as in a drawer; a phone window
  ignores `position`.
- **Back control:** `onBack` shows it: a back button, or a close drawer button on the right side. Without `onBack`
  nothing draws. `backLabel` replaces the built-in Back name.
- Give `searchField` the outline style and the medium size, or leave the size unset; a debug build reports any other
  look, and the field still draws.
- A debug build also reports a `searchButton` in `actions`, which the bar does not show.
- `primary` true, the default, draws the bar at the top of the screen; pass `false` inside a modal or sheet, which
  trims the top inset from 20 to 12 px and the height floor from 72 to 64 px. `fullWidth` false stops the row at the
  theme's content width and centres it.
- A row too narrow for its parts gives up room in this order: the field down to its least width, then the `right` slot
  of the actions, then the other actions off the row's end. Back keeps its size.
- The bar draws no hairline and no minimize button.

**Slots:** `searchField` (`StratumTextInput`) and `actions` (`StratumTopNavigationActions`) are typed.

**Accessibility:** The bar reads as one container with no heading; Back reads by `backLabel`, or its built-in name when
null. The field takes its screen-reader name from its `label`, which draws above the box and makes the bar higher; a
`placeholder` alone gives it no name. A part clipped to nothing leaves the focus order and the screen reader, and focus
on Back moves to the Back control of a new look.

**Related:** Use the title top navigation for a page named by a title.

**Catalog path:** Navigation / Top and bottom navigation / Search top navigation

## Top navigation actions

**When to use and not:** Put the icon actions of a page or search header at its end with this widget, such as in the
`right` slot of a phone `StratumTopNavigation`. Actions that finish a flow step belong in the bottom actions instead.

**Short example:** Sort, filter, and more on a list page.

```dart
StratumTopNavigation(
  windowSize: WindowSize.mobile,
  right: StratumTopNavigationActions(
    sortButton: StratumSortButton(semanticLabel: 'Sort', onPressed: sort),
    filterButton: StratumFilterButton(semanticLabel: 'Filter', onPressed: filter),
    moreButton: StratumIconButton(
      icon: Icons.more_horiz,
      semanticLabel: 'More',
      onPressed: openMore,
    ),
  ),
)
```

**Key props:** `searchButton`, `sortButton`, `filterButton`, `right`, `moreButton`, `closeButton`, `showSubMenu`,
`disabled`, and `themeMode`. The order is fixed: search, sort, filter, `right`, more, close, then the sub menu caret.
A part left out takes no space. Show at most three actions on a phone and put the rest in the more button, and give
every icon-only action a name of its purpose.

- `showSubMenu` true draws a caret at the end; it only shows a sub menu exists and takes no press.
- When the row is narrower than the actions, `right` clips first, then the buttons off the row's end. Each button
  clips on its own: a button clipped whole leaves the focus order and the screen reader, while one clipped in part keeps
  both. The `right` widget stays one part.
- `disabled` true takes every action out of focus and refuses its tap.

**Slots:** `sortButton` (`StratumSortButton`), `filterButton` (`StratumFilterButton`), and `closeButton`
(`StratumCloseButton`) are typed; `searchButton`, `right`, and `moreButton` take any widget.

**Accessibility:** Each button reads by its own name, in row order, and the caret has no screen-reader node. The sort,
filter, and close buttons draw 40 px and grow only their tap area and screen-reader node to the platform minimum;
`searchButton`, `right`, and `moreButton` keep their own tap target. Outside a Stratum bar or `StratumApplication`, wrap
the actions in `HitOnlyRegion`.

**Related:** Use the top navigation for the bar that holds these actions.

## Planned

Not built yet. To use one now, follow Planned or missing components in [SKILL.md](../SKILL.md).

- `StratumSideNavigation` (Side navigation): planned
- `StratumTopAndBottomNavigation` (Top and bottom navigation): planned
- `StratumPagination` (Pagination): planned
