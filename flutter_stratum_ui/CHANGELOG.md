# Changelog

## Unreleased

- Breaking: `StratumTopNavigation` is the brand and menu bar only, with a `.brand` constructor; the title and search
  bars are their own widgets.

  | Old public name | New public name |
  |---|---|
  | `StratumTopNavigationType.base` | `StratumTopNavigation(…)` |
  | `StratumTopNavigationType.brand` | `StratumTopNavigation.brand(…)` |
  | `StratumTopNavigationType.title` | `StratumTitleTopNavigation(…)` |
  | `StratumTopNavigationType.search` | `StratumSearchTopNavigation(…)` |
  | `StratumTopNavigation.type` | removed; the class or constructor says it |
  | `StratumTopNavigation.position` | `StratumTitleTopNavigation.position`, `StratumSearchTopNavigation.position` |
  | `.onBack`, `.backLabel` | the same names on the title and search bars |
  | `.onForward`, `.forwardLabel`, `.breadcrumbs`, `.icon`, `.title`, `.badge`, `.infoButton` | the same names on `StratumTitleTopNavigation` |
  | `.searchField` | `StratumSearchTopNavigation.searchField`, required |
  | `.searchButton`, `.sortButton`, `.filterButton`, `.moreButton`, `.closeButton`, `.showSubMenu` | the same names on `StratumTopNavigationActions` |
  | `.right` of a title or search bar | `StratumTopNavigationActions.right` |

  `StratumTopNavigationPosition` and `StratumTopNavigationAlign` stay.
- Look change: a `base` or `brand` bar with `position: StratumTopNavigationPosition.rightSide` has no replacement: pass
  no `position`; it draws the desktop look, with its hairline and insets, and shows the `center` and minimize button it
  left out before.
- Look change: a phone brand bar draws no title, logo box, or buttons of its own; give its name in `brand` and its
  buttons in `right`. It starts its brand 8 px from the edge, in place of 16 px, and now draws `center`.
- Look change: a crowded `StratumTopNavigation` gives up room from the center, then `left` or `brand`, then `right`.
- A part the window does not draw is left out of `StratumTopNavigation` with no debug error. A debug build still names
  the actions the other bars hide: the `searchButton` on `StratumSearchTopNavigation`, and the `sortButton` and
  `filterButton` on a centered phone `StratumTitleTopNavigation`.
- Look change: plain text an app puts in `left`, `brand`, `center`, or `right` of a bar, the actions' `right` included,
  draws on one line ending in an ellipsis; give the `Text` its own `maxLines` or `overflow` to change that. A tappable
  Stratum part, a button, or a checkbox label in a slot takes one line too. Under a Flutter `Material`, as a
  `TextButton`, set `maxLines: 1` yourself. Stratum menus, tooltips, popovers, modals, and form fields in a slot keep
  their own lines, as do the helper, error, and outcome text of a Stratum control, a step's subtitle and description, and
  the message of a media or code part that cannot show. A callout or an alert takes one line for its title and one for
  its body.
- Look change: a phone or right-side `StratumTitleTopNavigation` title with no icon starts 10 px after the way back,
  in place of 14 px, and a modal page header's title moves with it.
- Look change: a desktop `StratumTitleTopNavigation` with no title starts its breadcrumbs 12 px after Back and its
  `icon` group 12 px after the breadcrumbs, as with a title, so the `icon` draws after the breadcrumbs, not before them.
- Look change: a full-width desktop `StratumTopNavigation` or `StratumTitleTopNavigation` draws its minimize button
  18 px from the bar's start edge and starts the next part `space.pageSpace` after it. On a desktop window that button
  was 50 px from the edge and the next part now starts 98 px from it; on a tablet window, where `space.pageSpace` is
  20 px, the button was 38 px from the edge and the next part starts at 86 px.
- Look change: a desktop `StratumTitleTopNavigation` with no `icon` keeps 6 px before its title, or before its badge or
  info control when it has no title.
- Fix: a top navigation `center` squeezed to nothing takes no focus and no screen reader node.
- Fix: the automatic status bar icons take their color from the fill a top navigation bar paints, not from the page
  behind it.
- New: `StratumSearchTopNavigation`, the header of a search page, with Back, `searchField`, and `actions`. It draws the
  phone look at every window size at the normal position, with no desktop look, and it shows no search button from its
  actions.
- New: `StratumTitleTopNavigation`, the header of one page, with Back, the page's icon and title, and `actions`. A
  desktop bar shows its actions, a bar with no title keeps its icon, badge, and info button at their size and gives its
  breadcrumbs their own width, a part the window does not draw is left out with no debug report, and the desktop side
  inset is the same whether or not the bar is full width.
- Fix: in a crowded bar, each button of `StratumTopNavigationActions` that shows not at all now leaves the focus order
  and the screen reader by itself, and one that shows in part keeps both. Its `right` widget stays one part.
- On an iPhone with rounded screen corners and iOS 26 or later, a modal that names no type, such as one from
  `showAutoModal`, now opens as a floating modal. The package read the screen corner radius as 0 there, so it opened a
  bottom sheet. `showSheetModal` still opens a bottom sheet. The bottom corners of a sheet, a
  floating toast, and a page drawer now follow the screen corners there too.
- A strong warning `StratumAlert` or `StratumInlineAlert` now draws its title, description, icon, link, and close button
  in the light theme's colors in a dark theme too. The dark theme's near-white content was hard to read on its amber
  surface.
- An inline toast, `StratumInlineAlert`, or `StratumInlineCallout` whose whole message fits on one line beside its
  buttons now keeps them in one row. A message shorter than 120 px moved the buttons under it although the row had room.
- `StratumStateSection` and `StratumEmptyStateSection` take an `icon`, which replaces the kind's mark, the brand mark,
  and the plain magnifier. The state icon of the `search` kind now draws a neutral square and ring instead of the
  surface color.
- Every component that takes a shortcut now answers its keys for 100 ms. A button shows its pressed look, and so does a
  menu row that draws no key caps, or is too narrow to show them; a row or a tooltip that draws raised caps sinks them
  instead. The four dropdowns, the text input, and the tag input show the look of focus and take no focus. A disabled
  or loading component, and a shortcut that does not run, show nothing. An app sets nothing for it.
- When the keys of a shortcut move the focus, the component that gets it now shows its focus ring, as after Tab, also
  when the last input was a mouse click or a touch. This covers a dialog or a menu the shortcut opens. The ring stayed
  hidden before. The next pointer press hides it, and a Command or Control shortcut that leaves the focus
  where it was changes no ring; any other key shows it as before.
- Breaking: a raised key cap now sinks while its key is down, with nothing set: `StratumShortcut`, `StratumShortcutGroup`,
  `StratumLargeShortcut`, `StratumLargeShortcutGroup`, and the caps of menu rows and tooltips. `pressesOnKey` now
  defaults to `true`; set it to `false` to keep a cap still. In a group with a modifier, such as Command and C, the
  other cap sinks only while each modifier is down too, so typing the letter moves nothing; a modifier held alone sinks
  its cap. A dimmed cap does not sink, and no cap sinks while a person types in a focused text field: a letter, a digit, a
  symbol, Space, Enter, Tab, or Shift, with no Command, Control, or Alt down. The caps of a button, a dropdown, and a text field are subtle and stay still.
  The caps still take no key from the app.
- A person can now select and copy a `StratumNumberText`, whichever constructor makes it. A mouse drag selects a part of
  the number, a double click, a triple click, or a touch long press all of it, and the copy shortcut or Copy takes the
  text shown. The number shows the text cursor, and the highlight is the one of the text inputs. It adds no Tab stop.
  A touch long press selects nothing where it does something else: on a compact number that is cut it still opens the
  full number, in a list item it moves the item, and in a tooltip container it opens the tooltip.
- What changes in an app: a lone number now takes a mouse click, which also moves the keyboard focus to it, and a touch
  long press, so an `onTap` around it no longer hears that click, nor an `onLongPress` that long press. Around a number
  in such a handler of your own, set the new `isSelectable` to `false`. Inside a Stratum control every press still goes
  to the control, as in a chat message with `onLongPress` or `onSecondaryTap`. A mouse still selects a number in a list
  item or a tooltip container that a long press moves or opens. A touch tap, a scroll, or a swipe goes on as before. A
  number in a page's `SelectionArea` joins that selection, whatever `isSelectable` says.
- A copy of a `StratumNumberText` or a `StratumTrendText` now holds a space where `showSuffixSpace` draws a gap; it read
  `1,234.50USD`. It holds none of the invisible marks beside a right-to-left unit.
- A copy of a `StratumNumberText` now holds the new number whole while its digits roll, not digits out of order. The
  full number in the tooltip of a compact one no longer joins the selection of the page.
- The media viewer's texts and a sent chat bubble's flight no longer draw with a double underline, and neither do the
  texts of `StratumUpdateGate` screens and dialogs that bring no `Material` of their own. A bare text in the media viewer
  or the update gate takes the theme's text style, as one on a page does, no longer that of a `DefaultTextStyle` your app
  puts above them.
- `MediaViewerActions.copy()` in `flutter_stratum_ui_media_actions` shows on every file item in an app and puts the file
  itself on the clipboard: a PDF, a clip, a document, a text over the size limit or not UTF-8, a picture that does not
  decode, and on Linux every picture. A picture still copies as a picture and a text as text, and the web is unchanged.
  `removeOpenedCopies()` now removes the copied file too.
- `MediaViewerActions.copy()` in an app, and the preview of the iOS share sheet, no longer decode a picture that holds
  more than 256 MiB behind a header that names less. Copy puts the file itself on the clipboard.
- On the web, `MediaViewerActions.openWith()` now shows for a picture, a PDF, video, audio, and text, and opens the
  file in a new tab. It reads "Open in new tab", a new built-in label `mediaViewerOpenInNewTab`; the app's own `label`
  or `openWithLabel` still comes first. HTML and SVG never open there, and a video or audio type the browser cannot
  play hides the action.
- `flutter_stratum_ui_media_actions` takes `pasteboard` from its repository until a release holds file support on iOS and
  Android. An app with a `pasteboard` from pub.dev of its own needs a `dependency_overrides` line; see the package README.
- A picture whose header declares more than 256 MiB decoded now shows the failed look in every component that draws
  one, not only the media viewer and preview, and is left out of a `StratumQrCode` logo. So does an in-memory animated
  PNG, such as a file, with a frame bigger than its canvas or outside it, or whose frames together hold more than
  256 MiB. An in-memory picture whose header the package cannot read is left to the engine, but refused on the web, for
  HEIF on Android, and for a file the media viewer holds.
- A remote theme whose Lottie asset slot holds pictures over 256 MiB decoded, alone or together, or a file that is no
  picture the package reads, a sound included, is refused at install with the new
  `StratumRemoteThemeErrorCode.unsafeLottie` (catalog code `unsafe_lottie`). So is a Lottie file that is not plain
  JSON, that nests deeper than the player reads, or a `.lottie` zip the install cannot read.
- `StratumThemeAssetView` shows its placeholder for a Lottie file, bundled or remote, whose pictures together decode to
  more than 256 MiB. Off the web the engine gives each picture's size before any of them decodes, so a file whose header
  names a smaller picture than it holds is refused too.
- `StratumFile` shows and reads its `name` without hidden and text-direction characters, so a file name cannot pass for
  another type; a name with nothing visible left shows the kind word. The file marks of `StratumFileIcon`, the media
  viewer, the media preview, and the chat follow the cleaned name too, and so does `previewKindOf`.
- Fix: an app on `MaterialApp.router` keeps its router, and the pages it shows, when a rebuild of `StratumApplication`
  adds or removes `webZoom` or `updateGate`, or changes `notices`.
- Fix: when the back control of a `StratumTitleTopNavigation` or a `StratumSearchTopNavigation` holds focus and a
  change of window size or position swaps it for another control, the new one takes the focus. On the desktop back and
  forward pair of a title bar, the back half takes it.
- Fix: a floated audio player with `tiny` or `extraTiny` buttons counts the room of its Retry button as the button
  draws it, 8 px less than before.
- Look change: a `StratumButton` of size `extraTiny` draws the `tiny` step, 24 px high with its padding and corner
  radius, not the 32 px `small` step. `StratumButtonMetrics.of(WidgetSize.extraTiny)` gives the tiny step too.
- Behavior change: the media viewer's previous and next buttons show only for a mouse or trackpad that moves, for focus
  that keys moved onto one, and with a screen reader on. A finger or a stylus never sees them. While a mouse rests on
  one, both stay, and so do the controls of a playing clip.
- Fix: the media viewer's previous and next buttons stand at half the height of the viewer on every item, not above the
  bottom safe area. Where a short window makes a band reach them, they lie above it.
- Look change: the media viewer's top and bottom bands are 60% black, not 80%, and stay 80% under high contrast.
  Over a white picture the top bar's subtitle is then 3.2:1.
- Look change: a media viewer caption takes at most 200 px, or a third of the viewer's height where that is less, plus
  the bottom safe area, and its bottom fades to clear while text is hidden below.
- Look change: a `StratumQrCode` logo takes up to 20% of the card's width, 40 px on a 200 px card, not 20% of the
  modules' width. Versions 1, 2, 3, and 13 take 10%, 15%, 18.5%, and 19%.
- Fix: a `StratumBarcode` of type `itf14` drew a solid black box. It draws its bars inside a frame of one thickness.
- New `StratumTabs.equalWidth`: every tab of a horizontal bar is as wide as its widest one, and the tabs share a
  `customWidth` with room to spare. Off by default.
- New `StratumTopNavigationActions`: the icon actions at the end of a page or search header in one fixed order, search,
  sort, filter, your `right` widget, more, close, and the sub menu caret. A part left out takes no space. Its caret draws
  in the secondary icon color, `icon.default.secondary`.
- New `align` on `StratumTopNavigation` and `StratumTitleTopNavigation`: `StratumTopNavigationAlign.center` puts the
  center slot of a phone's brand and menu bar, or the icon, title, badge, and info control of its title bar, in the
  middle of the bar. The default, `start`, keeps the look.
- New `showFullLoading`: covers the whole app with the full loading layer while one task runs, then returns its value
  or throws its error.
- Look change: a menu row hides its shortcut keys when they would cut its label to less than half the row's width, as in
  a narrow menu or at a large text size. They come back when the row grows, the shortcut still runs, and the row's
  spoken name keeps the key names.
- Look change: a key cap draws ⌘, ⇧, ⌥, ⌃, the four arrows, ↵, and ⌫ as the package's own icons, the same on every
  platform, instead of a fallback font's characters. Cap sizes and spoken names stay; a test that found a cap by its
  symbol text no longer finds it.
- Look change: a `StratumLinkText` and an inline link draw one underline per line, in one shade from the first word
  through the outside-link icon. It was darker under the last word and the icon of an external link. The line sits
  lower, 0.42 em under the baseline and never past the bottom of the line box: the bottom row of a 24 px or 16 px line.
  The link's `Text` carries no `TextDecoration.underline`, so a test that read it there must read the painted line.
- Look change: a `StratumImage`, `StratumVideo`, or `StratumMediaPreview` in `StratumMarketingModal.media` draws square
  corners, so it fills its side and only the modal's own corners are round. A `borderRadius` in the `customStyle` of a
  `StratumImage` or `StratumVideo` still applies; a `StratumMediaPreview` has no such setting.
- New `showMarketingModal`: opens a `StratumMarketingModal` over the page, always with a backdrop, as a centered modal, a
  floating sheet, or a bottom sheet, as `showAutoModal` picks. Focus starts on a button, never on the text input. A
  screen reader reads a dialog named by the title and the description. A sheet draws the graphic on top, with media at
  its top edge, and shares its row in equal buttons. On a centered modal, `onClose` means the same as in a page: it
  alone runs at the close button, and the app closes the modal. With no `onClose` the button closes the modal with null.
  Inside another modal layout the modal draws its content alone, so that layout's close button applies and `onClose`
  never runs.
- New `StratumMarketingModal.layoutSize` and `showClose`. A card in a page still shows its close button only with
  `onClose`.
- Breaking: `StratumMarketingModal.customStyle` is a `ModalLayoutCustomStyle`. Pass the former `WidgetStyle` as its
  `surface`.
- Breaking: `StratumMarketingModal.customWidth`, `customHeight`, and `closeLabel` are gone. For a width use `layoutSize`,
  or `width` in the `surface` style; for a height use `minHeight` there. The close button reads the built-in label.
- Look change: a `StratumMarketingModal` in a page draws the surface, corners, and shadow of a centered modal. It is at
  most 400 px wide with the graphic on top, 600 px with an icon or an illustration beside the text, and 800 px with media
  beside it, where it was 560, 600, and 880 px.
- The close button of a `StratumMarketingModal` in a page shows no tooltip on hover or focus, as the close button of
  every other modal. A screen reader still reads its label.
- New `ModalLayout.showIndicatorSpace`, true by default. False starts the content of a bottom or a floating sheet at the
  sheet's top edge, as for a photo. The handle and the close button lie over it and take the look of the picture under
  them. A page pushed over it keeps the space, and a centered modal ignores it. Where a marketing modal's media lies under the status bar, the automatic bar icons follow the media, and
  they follow the sheet again once it scrolls away.
- A `ModalLayout` inside a page of another modal layout draws inline, with pages of its own. On a pushed page it drew
  that page in itself without end.
- A `StratumAlertModal` opened with `useRootNavigator: false` from a navigator inside a modal layout draws its own
  surface, width, and close button. It drew its content alone.
- Look change: the X of a centered `ModalLayout`, `StratumAlertModal` included, is one step darker, in the colors of
  `StratumModalCloseButton`: `icon.default.secondary`, and `icon.default.primary` on hover and press. It now holds 3:1 on
  the surface in every bundled theme.
- New theme tokens `space.modal-space` (24) and `space.modal-space-half` (12), the same on every window size.
  `StratumAlertModal` pads its sides and bottom by `modal-space`, so a theme changes modals in one place. It looks as
  before.
- Look change: on a tablet window `space.page-space` is 20 px, not 16, and `space.page-space-half` is 10 px, not 8, so
  the top navigation, the settings row, the bottom actions, and the media viewer's bars have more room at their sides.
  Set both tokens in your theme to keep the old values.
- Look change: a bottom sheet and a floating sheet no longer add 20 px under their content, so a sheet with your own
  body loses that room. Pad the body yourself, such as by `theme.space.modalSpace`, or set the padding of
  `ModalLayoutCustomStyle.surface`. A sheet stays at least as tall as its handle's tap target.
- Look change: a floating sheet's card sits above the home indicator instead of holding it inside.
- Look change: a corner of a floating sheet is never rounded by less than 38 px. On a screen rounded by less than 46 px
  the card was flatter.
- Fixed: the keyboard shortcut that moves focus into a notice reaches a toast that lies over a loading layer or a
  loading alert. Only a pointer reached it there.
- Breaking: `ModalLayoutStyle` (one `WidgetStyle` per part) is now `ModalLayoutCustomStyle`, and `ModalLayoutStyle` now
  names the enum, so old code that builds one stops compiling. `ModalLayoutType` is `ModalLayoutStyle`, its `floating`
  value is `float`, `ModalLayout.type` and `ModalLayoutScope.type` are `.style`, `resolveModalLayoutType` is
  `resolveModalLayoutStyle`, the `type:` argument of `modalContentWidth` and `modalCorners` is `style:`,
  `CardLayoutType` is `CardLayoutStyle`, and `CardLayout.type` is `CardLayout.style`.
- Breaking: `StratumBottomActionsPosition.horizontal` now means one row in equal parts and compiles unchanged, and
  `slot` left the enum. For the former wrapping row use `horizontalResponsive`, the new default. Pass the `slot` prop
  alone: a bar with a slot shows it whatever its `position`.
- `StratumBottomActionsPosition` adds `start`, `center`, and `end`, where each action is as wide as its content and the
  actions wrap. A bar with `horizontal` stacks every action when one does not fit its part.
- Look change: the least action width of a `horizontalResponsive` bar follows its size: 80, 100, 120, or 136 px from
  `small` to `huge`, and 120 with no size. It was 100. `StratumBottomActionsMetrics` holds these widths.
- Changing a bar's `position` now keeps each action's state.
- The buttons of a `StratumStateSection` or `StratumEmptyStateSection` keep their focus on the same action when the
  position changes or a neighboring action comes or goes. Focus could move to another action.
- A `horizontal` row under an unbounded width, as in a horizontal scroll view, gives every action the widest one's
  width.
- Breaking: `StratumAlertModalActionsPosition`, `StratumStateActionsPosition`, and
  `StratumMarketingModalActionsPosition` are gone. `actionsPosition` of `StratumAlertModal` and `StratumMarketingModal`,
  and `position` of `StratumStateActions.buttons`, take `StratumBottomActionsPosition`: `start`, `end`, and `center`
  keep their names, `fullWidth` is `horizontal`, and `fullWidthStacked` is `vertical`. All six values work in each.
- Look change: buttons of `StratumAlertModal` and `StratumMarketingModal` at `start`, `center`, or `end` that do not fit
  one row wrap with that alignment. They stacked at full width.
- Look change: a `StratumStateSection` or `StratumEmptyStateSection` row at `horizontal` stacks, primary on top, when
  one label is wider than its part.
- Look change: a `vertical` column of an alert modal, a marketing modal, or a state section is at most 400 px wide and
  centred. It filled the width.
- The cut-out around the status dot and badge of `StratumCircleAvatar` and `StratumSquaredAvatar`, and the ring around
  each member of `StratumAvatarGroup`, take `background.default.normal`, so a theme with its own page color gets rings
  that match it. They took `border.color.white`. In the default theme they look the same.
- Look change: in the default theme `border.color.white` is `palette.gray.200` in light, not white, and
  `border.color.black` is `palette.gray.200` in dark, not `palette.gray.100`. The white status ring of an avatar and the
  selected border of a Checkbox or Radio card or tile, outline style aside, follow. Set both tokens in your theme to keep
  the old values.
- New tiny size on `StratumButton`, 24 px high with a 16 px icon and 12 px type, and on `StratumCloseButton`, which
  gains a `size` parameter (`WidgetSize.medium` by default).
- Breaking: a `StratumButton` whose size resolves to `WidgetSize.tiny` draws 24 px high in place of the small step's
  32 px; its tap target still grows to the platform minimum. A `customHeight` under 32 also takes the tiny step.
  Pass `WidgetSize.small` to keep the old look.
- In a `MediaPlate`, a link takes the plate's black or white in place of the link color, with a whole underline that
  draws twice as thick on hover and press. An app's own link color still wins. `LinkifiedText` running text takes
  the plate's color too.
- Fixed: a toast in an app that does not fill its window, as in a side panel or a phone preview, takes its width and
  its place from the box it lies in, so it clears the page footer and centers in the page body there, where it could
  show 0 px wide or cover the footer. It also clears the footer of a page under a nested `StratumToastHost`, and a
  change of its content in an empty box throws nothing.
- `StratumMediaPreview` takes `playbackFactory`: a press on a video or audio preview opens the viewer with the clip
  started, and a screen reader reads "Play video" or "Play audio" with its name.
- On iOS 16 and later, an iPhone that lies flat, or is held upside down, now turns back to the way the app stood before
  a page locked its rotation, once that page closes: upright after a wide video in full screen, and sideways after an
  upright-only page opened from a sideways app. It stayed as the page had turned it until the phone was picked up. An
  app that locks itself one way keeps that way.
- A slider handle's screen reader node is now at least 24 px along the track and as tall as the touch area, on every
  slider and range slider.
- The row of text actions of a select tooltip gives a finger the whole 48 px node of each button.
- A `SharedElement` flight now ends before it moves when the page leaves its destination no place.
- `MediaSource.network` takes `isLive`, and `MediaPlaybackValue` has `isLive`. Set it for a live stream: the players
  show no times and take no seek, and the video settings menu offers no speed.
- New `MediaFilePlaybackFactory` in `flutter_stratum_ui_media`: the ready `MediaPlaybackFactory`, so
  `showMediaViewer(context, items: items, playbackFactory: const MediaFilePlaybackFactory())` plays the video and audio
  items.
- `showMediaViewer` and `MediaViewer` take `playbackFactory`, a new `MediaPlaybackFactory` that makes a clip's
  controller; `startFirstClip`; and `playerLabels`. `MediaViewerItem.video` and `MediaViewerItem.file` take `source`,
  `captionTracks`, and `initialCaptionTrack`.
- With a `playbackFactory`, the media viewer plays a video or audio item in its place, on a press of play. A video keeps
  its poster and one play button until the clip moves, then shows the large faded bar over the caption and the
  thumbnails; an audio file shows its cover or its file mark over a small inline player. The clip stops as the viewer
  pages away, deletes it, or closes. With no factory every item looks as before.
- While a video plays in the media viewer, the viewer's controls and the clip's bar hide and show as one, after 3 s with
  no use. Zoom, paging, and drag to close work as on a picture. Space, K, M, C, F, Up, and Down drive the clip, Left and
  Right still page, and the bar has a full screen button.
- New members of `StratumLabels` for media players, in English and Thai: the play, sound, position, settings, caption,
  and full screen words, the reading of a seek position and of a length of time, and "Audio unavailable".
- `StratumTrackHorizontal` and `StratumTrackVertical` take `keyStep`, the move of one arrow key or screen reader action
  apart from the drag's `step`; `semanticValueText`, the words a screen reader reads in place of `valueText`; and
  `showHandleOnlyInUse`, which hides the handles until a hover, the keyboard's focus, or a drag.
- New `MediaPlaybackController` and `VideoPlaybackController`, the controllers every media player takes its playback
  from. Extend one to bring an engine of your own; the package holds none. Both take a `source`; `pausesOthers`, by
  default true, so a start pauses the controller that plays; `captionTrack`; and `onCaptionChanged`. Their `value` is a
  `MediaPlaybackValue`, with a `MediaPlaybackPhase` and, after a failure, a `MediaPlaybackFailure`.
- New `AudioFileController` in the opt-in package `flutter_stratum_ui_media`: it plays an audio `MediaSource` on all
  six platforms, and on Android and iOS pauses for the background, a call, another app's sound, and disconnected
  headphones. The package now also depends on `audio_session` and `web`.
- New `VideoFileController` in `flutter_stratum_ui_media`: it plays a video `MediaSource` on Android, iOS, macOS,
  Windows, and the web, keeps the screen on while it plays, and on Android and iOS pauses as the audio controller does.
  A muted video takes no audio from another app there.
  With no video engine, as on Linux, it is failed with no retry. The package now also depends on
  `video_player_platform_interface` and `wakelock_plus_platform_interface`.
- New `MediaSource`, what a controller plays: `.network`, `.file`, `.asset`, or `.bytes`. A `switch` reads it by its
  cases `MediaNetworkSource`, `MediaFileSource`, `MediaAssetSource`, and `MediaBytesSource`.
- New `MediaCaptionTrack` and `MediaCaptionCue`, the captions an app gives a video.
- New `readCaptionTrack` in `flutter_stratum_ui_media`: it reads the text of an SRT or a WebVTT file into a
  `MediaCaptionTrack`.
- New `StratumInlineAudioPlayer`, one row that plays the audio of an article: a play button, a seek track, and the
  time, with loading, stall, failed, ended, and disabled looks. It takes `controller` and `semanticLabel`, and `labels`,
  `style`, `size`, `customStyle`, and `metrics`. A volume button mutes and, on a desktop or the web, opens a volume
  slider on hover or keyboard focus. With the focus inside, Space, K, M, and the arrows drive playback, and a screen
  reader reads the player as one group and hears the load and a failure once.
- New `StratumFloatedAudioPlayer`, a bar the app places over its pages for a long track: title and artist, back and
  next, play, a seek track with the time, and close. It takes `controller` and `semanticLabel`, and `track`, `artist`,
  `cover`, `thumbHash`, `showVolume`, `platform`, `labels`, `customWidth`, `disabled`, `themeMode`, `onBack`, `onNext`,
  `onClose`, `customStyle`, and `metrics`. At its own width of 840 px or more it draws one row with the cover and the
  volume, else a narrow layout with neither. A new title is told to a screen reader once.
- New `MediaPlayerLabels`, one value that replaces words of the media players; each word it leaves out stays the
  built-in one.
- New `StratumInlineAudioPlayerMetrics` and `StratumInlineAudioPlayerCustomStyle`, the inline audio player's lengths
  per size and its own look.
- New `StratumFloatedAudioPlayerPlatform`, `StratumFloatedAudioPlayerMetrics`, and
  `StratumFloatedAudioPlayerCustomStyle`, the floated audio player's two layouts, their lengths, and its own look.
- New `StratumVideoPlayer`, a video in a box of its own, whole on black, with the faded bar, the floating bar, or no
  controls. It takes `controller` and `semanticLabel`, and `poster`, `thumbHash`, `ratio`, `portrait`, `labels`,
  `style`, `size`, `customWidth`, `customHeight`, `disabled`, `themeMode`, `customStyle`, and `metrics`, with
  `captionTracks` and `speeds` for its settings menu. Its full screen button, or F, opens it over the whole app window
  with the same controller. Before its first play the picture has one play button in its middle and no bar; the bar
  comes as the clip moves, and full screen has it from the start. With the bar, a tap by finger shows or hides it and a
  click by mouse plays or pauses; with none both play or pause. While the clip plays, the controls hide after 3 s with
  no pointer move, tap, or key, or at once as the mouse leaves, and stay while it does not play, while the volume slider
  or the settings menu is open, while the keyboard's focus is on one, and while a screen reader runs. The scrubber takes
  the platform's minimum target above and below its rail. A narrow player drops the volume button first, then the
  settings button, then the duration; play, the scrubber, and the full screen button stay.
- New `StratumVideoPlayer.captionTracks`, `speeds`, and `defaultSpeeds`: a settings button opens a menu of speeds and
  captions, the current cue shows above the controls, and C turns captions on or off.
- New `StratumVideoPlayerStyle`, `StratumVideoPlayerMetrics`, and `StratumVideoPlayerCustomStyle`, the video
  player's three control styles, its lengths per size, and its own look.
- New `StratumShareBar`: one whole split into parts by share, in one low bar as wide as its parent. It takes 2 to 6
  `StratumShare`s, each with a `label`, a `value`, and a `color`, and is 8, 16, or 32 px high (`size`). A tiny part
  keeps 8 px while there is room, and a screen reader hears each part's true share. `StratumShareBarMetrics.of(size)`
  holds the height.
- `StratumShareBar` draws what a share is made of: its `parts` (`StratumChartPart`s) stand in a second row inside its
  width, in shades of its color, and their own parts in a third one. The bar is then 20, 36, or 68 px high with two
  rows and 32, 56, or 104 px with three; `customHeight` is the height of the whole bar. Reading a part keeps its share
  and its own parts in full color, Up and Down move between the rows, and the card names the part alone. A place is
  `StratumChartPlace.slice(index, part: 1)`, and the `StratumChartLegend` entry of the share looks read meanwhile. A
  debug build stops on more than six parts in one parent, on a fourth level, and on parts that do not add up to their
  parent's value.
- `StratumShareBar` reads a part under a pointer, by the keys, and with a screen reader, as the line and bar charts do,
  and takes the same `controller`, `showHover`, `tooltip`, `onHighlightChanged`, `onSelectionChanged`, and
  `readerLabel`. The other parts fade to 40%, and a selected part is 2 px taller above and below. The card stands above
  the bar, or below it with no room above, and opens with `periodLabel`. Under `StratumApplication` a low bar takes a
  touch in a strip of 44 px on iOS, 48 on Android, and 24 elsewhere, with no room taken in the layout. A
  `StratumChartLegend` ties to a part with `StratumChartPlace.slice(index)`.
- New `StratumTrendText`: how far a number moved, which way, and since when, on one line, such as a small line, "+10%",
  and "vs last month". `number` takes a `StratumNumberText`, `mark` (`StratumTrendMark`) draws a line through `values`,
  an arrow, or nothing, `trendColor` says whether the move is good, and `style` (`StratumTrendTextStyle`) puts the
  number in a badge. A screen reader hears one phrase, such as "Up 10 percent, vs last month".
- New `StratumSparkline`: a tiny line through real values, 32 by 12 px or 24 by 9 px (`size`), with `customWidth` for
  its length and `trendColor` to say whether the move is good. A screen reader skips it unless it has a
  `semanticsLabel`. `StratumSparklineMetrics.of(size)` holds the two sides.
- New `StratumNumberText`, an amount, percent, or quantity on one line with large digits and a small sign, decimals, and
  unit. It writes a value for the locale; `StratumNumberText.formatted` shows a number the app wrote, and
  `StratumNumberText.range` shows two ends as one phrase. `StratumNumberTextColor` picks its color. `isHidden` shows
  four dots and reads "Amount hidden", `loading` shows a skeleton, and a number wider than its place shrinks to fit.
  A compact number draws its decimals as large as its digits and in their color; with a unit such as `K`, or when it
  dropped a digit other than 0, it shows its full form in a tooltip.
  `isRolling` rolls the changed digits of a new value; it is off by default.
- New `StratumNumberSignDisplay`, when a number given as a value shows its sign, and `StratumNumberSign`, the sign of a
  number the app wrote as text.
- New `StratumAddressText`, which shows a long code such as a wallet address on one line with its ends strong:
  `0x6885…4123` in the `short` layout, or the whole code in the `full` one of `StratumAddressTextLayout`, cut just
  before its end when it does not fit. A cut code shows whole in a tooltip and joins no text selection.
  A press copies the whole code and shows "Copied" or "Copy failed" at the code for 1.5 s. `showCopyButton` adds a copy
  button, which shows on hover and focus while a mouse is connected, and `copiesOnPress: false` leaves the copy to it.
- `StratumLabels.mediaViewerCopied` is now `copiedLabel`, as the address text reads it too. New `copyItemLabel` and
  `copyFailedLabel`.
- New members of `StratumLabels`, which an app that extends it for its own language adds: `chartReaderLabel`,
  `chartThreshold`, and `chartTypeShareBar`.
- `StratumLabels.chartNoData` is now `noDataLabel`, as the number text reads it too. New `numberMinusLabel`,
  `numberPlusLabel`, `numberUpLabel`, `numberDownLabel`, `numberAboutLabel`, `numberRangeLabel`, `numberPercentLabel`,
  and `amountHiddenLabel`.
- The number type of the default theme has sizes 48 and 56, with lines of 64 and 72 px. Before, they took the line
  space of size 36 and printed a debug warning.
- Fixed: the error box of `StratumQrCode` is 80% of the card's side, 160 px on a card of 200, up from 75%.
- Fixed: in a parent wider than it is high, the error look of `StratumQrCode` stays square, as the code look does.
- The file name of `StratumMediaPreview` sits 6 px above the bottom of the preview, up from 4 px.
- Fixed: under high contrast in a light theme, `StratumMediaPreview` draws an audio file's name dark on a light fade,
  where white text was hard to read.
- Breaking: `StratumLineChart` draws its change marker only with `showDiff: true`; `compareValue` alone now draws
  nothing, so add `showDiff: true` to keep a marker. The arrow is no longer 54 px: it runs from the level of the start
  value (`compareValue`, or the first point of the first series) to the level of the last value, so its length is the
  real difference on the axis. A series of one point draws a marker only against `compareValue`. The value range takes in the start
  value and may widen so the percent covers no line. The percent sits at the arrow's tip, or at its foot when a line
  leaves no room there; a short chart gives up date rows for that room, and one too short
  even then keeps its axis, where the percent may meet the line.
- Breaking: the bars of `StratumBarChart` grow with their place, to 70% of it and up to 40 px, instead of stopping at
  12 px, and its loading bars follow the same widths. Pass `maxBarWidth: 12` to keep the old cap; a debug build
  stops when it is not a finite number above 0.
- `StratumBar` takes `downValue`, a second amount that hangs down from the zero line in the same place, and
  `downColor`. `StratumBarChart.downColor` (red) colors the rest, and `seriesLabel` and `downSeriesLabel` name the
  two amounts to a screen reader. A debug build stops when an amount of such a bar is
  below zero.
- `StratumLineChart` takes `curve`: `StratumLineCurve.step` holds each value until the next point, and the last one to
  the end of the period or of a marked today. `showDots` puts a dot at each change. Without them the chart looks as
  before.
- `StratumLineChart` and `StratumBarChart` take `threshold`, a `StratumChartThreshold` with a `value`, an optional
  `label`, and a `color`: a dashed line across the plot at that value, which the axis grows to take in. A screen reader
  hears its label last in the summary, or "Threshold 250" without one; `thresholdLabel` replaces that word.
- `StratumLinePoint` takes `pinnedLabel`, a `StratumChartPointLabel` with a `text` and a `color` (`StratumTrendColor`):
  words and a dot that stay by the point with no pointer. A screen reader hears the words after the point's value.
- New `StratumChartPlace`, which names one item of a chart: a date, a bar, a slice or a part of one, or a whole line; and
  `StratumChartHit`, that item with its label and its `StratumChartHitValue`s. `StratumChartController` holds the
  `highlighted` and the `selected` place and tells its listeners when either changes.
- `StratumLineChart` and `StratumBarChart` read a value under a pointer, on by default. A mouse reads the item it rests
  on; a finger or a pen reads by a tap or a sideways drag, with a light haptic tick at each new item. A date gets a
  dashed line and a dot on each line, a bar a gray band behind it. A tap still reaches the app's own parent and a
  vertical drag still scrolls the page, but a sideways drag that starts on a chart no longer moves a swipe page around
  it, and a chart that only reads shows the arrow cursor, also inside a card of the app that shows the hand. Pass
  `showHover: false` to turn this off.
- `StratumLineChart` and `StratumBarChart` take `onHighlightChanged`, called with the `StratumChartHit` that is read and
  with null when it clears, and `controller`, a `StratumChartController` that lets the app set the item read or two
  charts share it; when one of the two starts to read, the other one's callback hears null. Escape on an item the app
  set calls it with null too. A chart that leaves the page calls neither callback; give it a `controller` to keep the
  pick.
- `StratumLineChart` and `StratumBarChart` show a small card by the item that is read, on by default: its date or label, a
  row for each value, and on a chart of one line the change from the start. `tooltip` takes a `StratumChartTooltip`, which
  words or hides the date and the change and fills a slot with a widget of your own; pass `tooltip: null` for no card.
  The card needs an `Overlay` above the chart.
- `StratumLineChart` and `StratumBarChart` are a new Tab stop on the page, with the theme's focus ring, whenever they
  have something to read. Left and Right read the item on that side of the screen, Home and End the first and the last.
  Escape clears the item read, then the selected one, before it closes a dialog around the chart; all other keys go on to
  the page, but with a screen reader on Up reads the next item and Down the one before. What the keys read clears when the focus leaves or the reader presses elsewhere. `showHover: false` takes the
  Tab stop away.
- A screen reader steps through `StratumLineChart` and `StratumBarChart` item by item: right after the summary stands
  one adjustable node, "Read values", where a swipe up or down reads the next item or the one before with its mark and
  card, every one of them. It is the same stop the keys use. `readerLabel` replaces its name, and `showHover: false`
  takes it away.
- `StratumLineChart` and `StratumBarChart` take `onSelectionChanged`: a click, a tap, Enter, Space, or a screen reader's
  double tap selects an item, and the callback hears its `StratumChartHit`; the same again, Escape, or data without the
  item clears it, and the callback hears null. Of two charts on one `controller` the one the item was picked on hears
  both: null comes too when the other one clears it or picks another item. A selected date gets a solid line and a ring around each dot, a selected
  bar a stronger band while the other bars fade to 40%, and its card shows while no other item is read. With the callback
  the chart takes the tap, so a parent's own `onTap` does not run. With `showHover: false` too the chart is still a Tab
  stop: the keys and a screen reader move the mark alone, with no card. A place the app sets as `selected` on the
  `controller` shows the same look with no callback.
- `StratumPieChart` reads a slice under a pointer, by the keys, and with a screen reader, as the line and bar charts do,
  and takes the same `controller`, `showHover`, `tooltip`, `onHighlightChanged`, `onSelectionChanged`, and
  `readerLabel`. It is on by default and makes the chart a Tab stop; pass `showHover: false` to turn it off. The other
  slices fade to 40%, and a selected slice is thicker toward the center. `formatValue` words the values. A
  `StratumChartLegend` ties to a slice with `StratumChartPlace.slice(index)`.
- `StratumPieChart` names the slice that is read or selected in the center of its ring: its icon
  (`StratumPieSlice.icon`), name, value, and share. `center` takes a `StratumPieCenter`: a `label` and a `value` to show
  at rest, such as a total, a `size`, `showPercent`, and a `slotBuilder` for a widget of your own. The center has three
  sizes and takes the largest one that fits. When none fits, and with `detail: StratumPieDetail.tooltip`, a card above
  the ring names the slice instead, under the `periodLabel`. At rest a chart with no `center` looks as before. An app
  that stacks its own words in the hole moves them to `center`, or sets `detail: StratumPieDetail.tooltip`.
- A screen reader hears the value of a `StratumPieChart` slice before its share: "Direct, 28, 28%", no longer
  "Direct, 28%".
- Fixed: the node a screen reader finds for a `StratumPieChart` slice is a box inside that slice. It was a box around it,
  which covered other slices.
- `StratumPieChart` draws what a slice is made of: its `parts` (`StratumChartPart`s, each with a `label`, a `value`, and
  `parts` of its own) stand in a second ring inside its angles, in shades of its color, and their own parts in a third
  one. Each ring is then 8% of the side thick, so the center has less room; a chart with no parts looks as before.
  Reading a part keeps its slice and its own parts in full color, Up and Down move between the rings, and the center or
  the card names the part alone. A place is `StratumChartPlace.slice(index, part: 1)`, and the `StratumChartLegend`
  entry of the slice looks read meanwhile. A debug build stops on a fourth level and on parts that do not add up to
  their item's value.
- `StratumChartBarItem` takes `customWidth`, from 12 to 40 px; a debug build stops outside that range.
- `StratumLineChart`, `StratumBarChart`, `StratumPieChart`, and `StratumChartLegend` take `themeMode`, which the card and
  the pie's center follow too. Give a chart and its legend entries the same one.
- `StratumChartLegend` takes `size`: `WidgetSize.medium` draws a 12 px dot and 14 px text. Without it the entry
  looks as before. It also takes `customWidth`, and `customHeight` as its least height: the entry grows past it with its
  text. `StratumChartLegendMetrics` holds the lengths of the two steps.
- `StratumChartLegend` takes `controller` and `place`, which tie the entry to the `StratumLineChart`,
  `StratumBarChart`, `StratumPieChart`, or `StratumShareBar` on that controller; `StratumChartPlace.slice(index)` names a
  slice of a pie or a share of a bar. A mouse on the entry or on its item lights both, and the other tied entries fade
  to 40%. With `StratumChartPlace.series(index)` the entry lights a whole line and fades the others. When the chart has
  an `onSelectionChanged`, the entry is a button that selects the item, calls that callback, and takes at least the
  tap size of the platform. Without the two parameters the entry looks and acts as before.
- A chart that gets another `controller` while a pick made on it stands calls `onSelectionChanged` with null, unless the
  new one has the same item selected.
- New data without the item that is read or selected clears it only once no chart on the `controller` has it any more.
- Breaking: `StratumBarChart` draws no gray track behind its bars by default. Pass `showBackground: true` to keep the
  old look.
- Fixed: the bars of `StratumBarChart` paint nothing outside the plot while a value moves to the other side of zero,
  and the loading square of `StratumChartLegend` has rounded corners in place of a circle.
- Fixed: the expired look of `StratumQrCode` and `StratumBarcode` draws its icon in the warning color on a card with
  the large radius and a shadow. The error look draws its icon in the negative color in a square-cornered, stroked box
  in place of the white message card.
- Fixed: the slices of `StratumPieChart` keep their rounded corners beside the gap, which cut them off and left
  square, jagged ends. With very many slices the gap narrows, so a thin slice no longer vanishes.
- A vertical `StratumTabs` bar that scrolls draws no scrollbar on web and desktop, as a horizontal one already does.
- The previous and next buttons of the media viewer keep a dark round ground on every item, so they stay visible on a
  white picture or video.
- Fixed: a Toast at the bottom of the screen covered the caption and the thumbnail strip of an open media viewer. It now
  rests above them, as it does above a page's `footer`, and above the control bar of a video that has one. It takes the
  screen edge while the viewer's controls are hidden. Where that place would lie over the player of a sound, as in a
  short window, it rests under the top bar, or at the top of the window while the controls are hidden.
- Changed: a bottom Toast that does not fit between a page's header and what it rests above now rests right under the
  header, instead of covering it. It stays where it was when that place would be behind the keyboard, and on a page with
  no header. A media viewer's top bar counts as its header.
- Fixed: a `StratumToastHost` placed inside a page and wrapping a navigator of its own laid its notices over the `footer`
  of the pages in that navigator.
- New `MediaGround`, which lays content over a picture and reads the pixels under each spot, and
  `MediaGround.maybeOf(context)`, which gives a widget the `MediaGroundLook` for its own box: faint with black content
  on a bright part, strong with white content on any other part. A component that appears on it stays unseen, yet takes
  presses, focus, and the screen reader, until the picture held still and was read. It then fades in with its right look,
  or with the strong one after 250 ms. Until then every color of its `MediaGroundLook` is see-through.
- New `MediaGroundLook`, the colors a component takes from the picture it lies on: `fill`, `hoverFill`, `pressFill`,
  and `content`.
- New `MediaPlate`, which puts a fill behind a caption or a widget of your own on a `MediaGround`. Text and icons in it
  take the color that reads on the fill, and a button in it takes the plate's look; both fade with the plate. Outside a
  ground it shows its child alone.
- New `MediaGroundEnd`, which ends a media ground around an opaque surface the app draws itself. Opened surfaces,
  the boxes of form fields, and Stratum boxes with an opaque fill end it on their own, so what lies on them keeps its
  own colors; any other translucent fill ends nothing.
- On a `MediaGround`, a button with no opaque fill, and every `shaded` button, takes the look of the picture under it
  and fades between looks. Its badge, shortcut caps, busy mark, and divider follow the content color. Its border and
  hover bevel stay, and a `customStyle` color still wins. A button with an opaque `customStyle.background` takes no look:
  its content keeps the colors it has off a ground.
- A focused button on a `MediaGround`, an opaque one included, shows a white and a black line in place of the theme's
  and the app-wide ring colors. The ring keeps its width, gap, and placement, and a focus color on that one button
  still wins.
- The close button of `StratumImage` and `StratumVideo` takes the look of the picture under it: a black X on a faint
  fill where the picture is bright, a white X on a strong fill anywhere else, while the picture loads, once it failed, and
  over a Video's `child`. Focused, it shows a white and a black ring line. With no picture and no child it looks as before,
  and a color in `StratumMediaStyle.closeButton` still wins. On an opaque `background` there the X stays white.
- Breaking: on a translucent `background` in `StratumMediaStyle.closeButton` with no `foreground`, the X follows the
  picture in place of always white. Set a `foreground` with it to keep one color.
- The remove button of `StratumMediaPreview` takes the look of the preview's own picture the same way, in an app's
  `MediaGround` too: the strong look while the picture loads, while `loading` holds, and once it failed. An item with no
  picture keeps the look it had.
- The close button of `StratumMarketingModal` over `media` takes the look of the picture under it in place of the dark
  disc: a black X on a faint fill where the media is bright, a white X on a strong fill anywhere else. It takes its plain
  look back while the media is scrolled away from under it. New
  `StratumMarketingModal.closeButtonStyle` sets the button's own style; a color there wins.
- Breaking: `StratumTextStyle.colorRole` is nullable. Null means the recipe names no color; it still reads as
  `FontColor.primary`, and in a `MediaPlate` as the plate's content color. Add `.colorPrimary` to a recipe that must stay
  primary there.
- Breaking: the package needs Flutter 3.50.3 or later, because on 3.50.0 to 3.50.2 with Impeller on Vulkan
  `Image.toByteData` can read a snapshot before the GPU has drawn it.
- The theme schema moves to `stratum-theme/v2.11.0`: each `opacity` set takes `media-plate`, the fill at rest of the
  strong look on a picture, 0.6 in light and dark and 0.8 in both high-contrast sets in the package default. An earlier
  file that sets it is `unknown_key`, and a file without it takes the default's values. A
  `media-plate` outside 0.54 to 1 is `expected_opacity`. New getter `StratumOpacityTokens.mediaPlate`.
- Breaking: `StratumOpacityTokens.fromMap`, and a `StratumThemeConfig` built in code whose `opacity` sets lack
  `media-plate`, throw an `ArgumentError`.
- New `UnsavedChangesGuard`, which asks before a page with unsaved changes closes by a back button, the system back,
  Esc, or a closing control of a modal around it, and `UnsavedChangesController`, whose `hasUnsavedChanges` your app
  sets by comparing the values with the last saved ones, so a value typed back asks nothing. In a modal layout of
  several pages it asks only for a way out that closes the page with the changes. A page that closes asks once for the
  changes in every navigator inside it. For a router's own leave check, wire `onExit: (context, state) =>
  controller.confirmLeave()`: it shows the same alert, once, and catches the browser's back button in a web app with
  `go_router`. `auto_route` has no leave check, so nothing asks there when a page is left by another address or the
  browser's back. On the web, closing or reloading the tab with unsaved changes shows the browser's own question, whose
  text is fixed; some phones close with none. On a desktop, closing the last window of the app, or quitting it on macOS,
  asks with the same alert, and Leave closes the app. The setup reference of the usage skill has two sets of runner
  lines to add: for macOS, so that the red close button asks too and a minimized or hidden window comes to the front,
  and for Linux, which may keep an app that is drawing from crashing as it closes, an open Flutter bug. The macOS quit
  and the Linux close were tried only in a test app of its own, not with this package's code; the alert on Windows and
  the macOS lines have not been tried on a real window at all. Put the guard inside a page: with no `Navigator` above
  it, it fails an assertion in a debug build.
- A tab bar that scrolls now brings its selected tab to the middle, as far as the bar's ends allow, so a click on the
  tab beside it reaches the next ones. In such a bar, a second click on the same spot within the double-click time
  does nothing.
- The `outline` mark of `StratumFile` and `StratumFileIcon` is a white page in every theme, with the light theme's
  border, label, and glyph colors. A dark theme drew it on the page color. The media viewer's file mark follows.
- Fixed: the name of a button no longer comes up over the menu or panel a press on it just opened, as on the web with a
  screen reader. Escape there did nothing more; it now closes the menu, then the name that returns with the focus, and
  then reaches the page.
- Changed: a file with no cover flies its mark into and out of the media viewer only while the viewer's page shows
  that mark, as on the cannot-preview card and on a video or audio file's page. A text file, a previewed PDF, a picture
  file with no cover, and a preview of an audio file fade instead, and a text preview or an audio preview no longer
  sends a mark or glyph across the screen. A file page that no mark flies to, and that has no cover, now fades in with
  the black ground instead of showing at full strength from the first frame.
- Fixed: the plain glyph of a file whose kind is unknown was drawn at half its color's opacity.
- When an action in the media viewer succeeds, "Copied", "Saved", or the action's own success text shows as the compact
  notice. Every other outcome shows as the inline row.
- Changed: the marks and glyphs of video and document files (`MP4`, `DOCX`) take the theme's blue, not its brand
  color, so an app's own brand color no longer changes what they say.
- Fixed: a loading `StratumFile` draws the page with its cut corner and bars of the name's and details' own text
  sizes. The row now keeps its height when loading ends.
- Fixed: a sideways trackpad swipe or mouse wheel in the media viewer that began on a page with no zoom, such as a file
  that cannot preview or one still loading, moved any number of pages and then came back. It moves one page, as it does
  on a picture.
- New `StratumToastLayout.compact`: a short notice drawn as a pill as wide as its icon and message. With a title, a
  button, a link, or a solid placement it draws as the inline row. A compact notice that is not busy draws no close
  button and takes no swipe. Your own `StratumToastHost.builder` look now gets `compact` too, from the media viewer's
  success notices among others, so an exhaustive `switch` on `notice.layout` needs the new case.
- Breaking: `StratumAlert`, `StratumInlineAlert`, `StratumCallout`, `StratumInlineCallout`, and the Toast draw two new
  size steps. `WidgetSize.medium`, the usual default, and every smaller size draw Figma's medium look: a 20 px icon, a
  14 px title, `radius.md` corners, and in the cards the icon centered on the first line, buttons 32 px high, not 40,
  and tighter padding. The old medium look is now `size: WidgetSize.large`. `StratumToastMetrics.isSmallStep` is
  renamed `isMediumStep`.
- A notice icon takes the text shadow where the look gives its text one, on the strong info, negative, and positive
  looks.
- Fixed: the blur over the picture of a busy `StratumImage` or `StratumVideo` could fade it into the surface at its
  edges.
- Breaking: `StratumRichTooltip.image` changes type from `StratumImage?` to `StratumMediaPreview?`. A preview there
  takes no `fileName` and no `onRemove`. One that opens makes the tooltip behave as one with an action, a press on it
  leaves the tooltip open, and nothing closes the tooltip while a route such as the media viewer covers it.
- New `StratumMediaPreview`, a small preview of a picture, clip, or file that draws the same `MediaViewerItem` the
  media viewer takes, with an optional file name. A press opens the viewer on that one item, which enlarges from the
  preview; `onPressed` runs in its place, and `opensViewer: false` draws the picture alone. `loading` and `progress`
  show a bar over the file, a picture that cannot be shown says "Cannot preview", or draws a glyph in a box too small
  for the words, and `onRemove` adds a remove button.
- While a route covers an open `StratumPopoverContainer` popover, such as the media viewer, no press there closes it,
  and it is still open when the route closes. A press in the viewer closed a popover in a nested navigator, and opening
  its More menu closed any popover.
- Breaking: `StratumMenuItem` rows change three parts. `badgeCount` is renamed `badge`, on group headings too, and takes
  a `StratumMenuItemBadge`: pass `StratumMenuItemBadge.count(3)` for `badgeCount: 3`. `StratumMenuItemLead` is removed,
  and `lead` takes a `StratumIconContent`: `StratumMenuItemLead.icon(icon)` becomes `StratumIconContent.icon(icon)`,
  and `StratumMenuItemLead.avatar(name:, image:)` becomes `StratumIconContent.circleAvatar(initials:, image:)`, which
  takes the initials, not the name. `StratumMenuItem.action` drops `right`; only a group heading takes one now.
- A menu row's or group heading's `badge` can also show a short word, with `StratumMenuItemBadge.text('New')`, and its
  `lead` an emoji or a squared avatar, styled by the new `leadStyle`. `StratumMenuItem.groupHeading` gains `lead`,
  `leadStyle`, `right`, `submenu`, and `morePopover` with its `moreButtonLabel`, and an action row or a heading can hold
  a `submenu` and a `morePopover` together.
- In a menu row, a disabled checkbox, radio, or toggle no longer fades twice: it draws at 70 %, or at 20 % when checked.
  The submenu caret draws a lighter line, and the checkbox, radio, or toggle keeps its colors while the row is hovered,
  pressed, or highlighted, in the dropdown and `StratumCombobox` lists too.
- A checkbox or radio row of a menu draws its control first, then its `lead`, then its text, in place of the lead
  first. The option lists of `StratumDropdown`, `StratumTextDropdown`, `StratumIconDropdown`, and `StratumTagDropdown`
  draw the same rows, so an option's `icon` now stands after the radio or checkbox.
- The description of a toggle row in a menu now ends before the toggle, in place of running under it.
- `StratumMenuItem.checkbox`, `.radio`, and `.toggle` take `onContentPressed`. Set it to split the row by a line into two
  targets: the control sets the value as before, and the text runs `onContentPressed` and closes the menu. With null, the
  default, the row stays one target. Keys that reach a split row land on its control, and the Left and Right Arrow keys
  move focus between the control and the text.
- Resting the pointer on a menu row that starts loading before the rest ends no longer moves focus to the row once it is
  usable again.
- A click on a menu row or group heading with a submenu keeps focus in the submenu, however soon after the pointer
  arrives. A menu row still takes the focus of a resting pointer when another row goes, and never once it slid away.
- A pointer that comes back from an open submenu to its row, or comes to the row from outside the menu, moves focus to the
  row again. Only focus that went into the submenu while the pointer was on the row stays there.
- A menu that scrolls while the pointer rests on a row's more button no longer opens the row's submenu until the pointer
  moves.
- With a mouse and a pen over one menu, a pointer that crosses a row no longer ends the other one's rest.
- A key pressed while the pointer rests on a menu row now wins: focus stays where the key puts it, a submenu that Esc
  closed stays closed, and typing in a menu's text field keeps the field focused. The row takes focus again once the
  pointer moves. Shift, Ctrl, Alt, or Meta pressed alone changes nothing.
- Resting the pointer on a menu row that turns disabled before the rest ends no longer hides the focus border when a key
  later reaches the row.
- A menu's divider row is tighter at large: 12 px above and below the line in place of 16 px, 25 px high in all in
  place of 33 px. Medium and small do not change.
- The more button on a menu row or group heading draws three vertical dots, not horizontal ones, in the
  secondary icon color, not the primary one, and rounds its corners by `radius.sm`, not `radius.xs`.
- An anchored menu with no `customWidth` is at least 200 px wide at large, 180 px at medium, and 160 px at small, not
  200 px at every size; the `StratumCombobox`, `StratumTextDropdown`, and `StratumIconDropdown` lists follow. On iOS
  and Android the rows draw large, so it stays 200 px at every size.
- A toast card too narrow for its icon and a readable text column (200 px at large, 180 px at medium) now draws the
  icon above the text.
- Toasts match the Figma look more closely: the strong accent draws its 1 px ring, the medium accent's bar curves with
  the corners, and a strong notice with no kind draws readable buttons in the dark theme.
- A large `StratumInlineAlert` pads its start side by `space.sm`, not `space.md`, the same as its end side.
- At the default size an inline toast is at least 40 px high, not 48 px.
- `context.showToast` and `StratumToastNotice` gain `isBusy`, for work that still runs: the notice draws a spinner in
  its icon's place, a screen reader reads the loading label, and no close timer runs. Its close button and swipe work
  even with `showCloseable: false`.
- `context.showToast` and `StratumToastHostState.show` now return a `StratumToastController`. `update` replaces the
  notice's content in place and starts its close time again; `close` closes it, or takes it out of the solid queue.
  An outcome of a float notice behind others in a collapsed corner brings it to the front of its stack.
- A busy notice the user closed, or a 4th notice in its corner pushed out, shows its outcome as a new notice: the
  first `update` that is not busy.
- On Android a screen reader now reads each notice from a live region, as it does an alert, since Android deprecates the
  announcement the host sent before.
- New `StratumTrackHorizontal` and `StratumTrackVertical`, bare slider tracks for one value or, with `.range`, two, to
  place inside a control of your own, and `StratumHorizontalSlider` and `StratumVerticalSlider`, whole sliders with
  boundary labels, ticks, and, on the horizontal one, a label and helper text. All four take `metrics`, a
  `StratumSliderMetrics`, and `customStyle`: a `StratumTrackCustomStyle` on the tracks, a
  `StratumHorizontalSliderCustomStyle` or a `StratumVerticalSliderCustomStyle` on the sliders.
- Breaking: the getter `StratumColorTokens.misc.sliderDisabled` and the `byName` key `misc.slider-disabled` are gone. A
  theme file that sets `color.<set>.misc.slider-disabled` still loads and changes nothing; an alias that names it fails
  as `unknown_alias`.
- New `StratumAlertModal`, an alert that asks the user to confirm one decision or acknowledge one outcome, and
  `showAlertModal`, which opens it in the look the window and the screen corners pick.
- On web and desktop, a layout scroll view or scrolling box that scrolls sideways now shows the scrollbar while its
  content overflows, so a mouse with no sideways wheel reaches the rest. A plain Flutter scroll view shows none inside a
  layout view whose bar is on or `false`: use a layout view there, or wrap it in `StratumScrollbar`. Inside a
  `PageViewLayout` with no `showScrollbar`, a plain sideways view draws one. Pass `showScrollbar: false` to turn the bar off.
  The tab bar, the breadcrumb, the media viewer's thumbnails, and a page view show none, nor does the outer view of a
  `NestedScrollViewLayout`. An app's own `scrollBehavior` decides for itself.
- The sideways bar lies over the content, as a vertical one does. On a low row of controls, add bottom padding of the
  bar's thickness (8 px, 15 px under the macOS look, 16 px under Windows), or pass `showScrollbar: false`.
- A sideways layout view that your app wraps in `StratumScrollbar` now draws two bars: drop the wrapper, or pass
  `showScrollbar: false`.
- An app that passes `StratumScrollBehavior` to `MaterialApp` gets a Material scrollbar on each plain sideways scroll
  view on web and desktop, a scrollable Material `TabBar` included.
- On web and desktop, a chat code block keeps the bar below its code and the focus ring inside the block, which grows
  by 1 px, 8 px under the macOS look, or 9 px under Windows, also when the code fits. The composer's chip row grows by
  5 or 6 px under the macOS or Windows look, also when the chips fit.
- With the Windows look, a scrollbar end arrow turns a page view by one page, and holding
  it does not repeat.
- A scroll view no longer jumps to its start or drops its items' State when `focusable` changes. A view that holds
  focus as it stops taking focus keeps it until the next move and handles no key meanwhile.
- On web and desktop, a key that a scrolling area cannot use goes on to the area around it, else to the platform
  default: Page Up, Page Down, Home, and End while its content fits, and Page Up or Page Down once it rests at that end,
  so an inner list no longer traps them. The arrows on an area that fits keep their platform default. A held page key
  stops at the end of the area that took the press. On Android and iOS this holds only between areas that are all set
  `focusable: true`. A page view that takes keys and has no page count keeps End and moves nothing.
- On every platform, a scroll key pressed inside an open menu, drawer, sheet, modal, popover, tooltip, media viewer, or
  update dialog no longer scrolls the page behind it: Page Up, Page Down, Home, End, and an arrow that scrolls. That is
  a plain arrow on web, and elsewhere one with Ctrl, or with Cmd on macOS and iOS. Page Up, Page Down, and the arrow
  scroll the layer's primary scroll view, also from a control outside that view, such as a pinned button of a
  `StratumPopover` or a control above the body of a modal, and jump it under reduced motion. When the key would scroll
  the page and the layer has no such view, an app's own action for `ScrollIntent` is not run either.
- On web and desktop a scrolling area, a scrolling box included, is a Tab stop only while it can scroll, so Tab passes
  over content that fits. Pass `focusable: true` to keep the stop. `ScrollFocus.focusable` widens from `bool` to
  `bool?`, where null is the platform default.
- On web and desktop, when an open `StratumPopover` changes so that its content fits, focus moves from its scroll to its
  first control. It stayed on a scroll that could no longer move, or left the popover when its buttons were removed.
- On web and desktop, a `StratumPopover` that opens above its trigger no longer keeps drawing frames while nothing
  changes, nor does another scroll view that its parent lays out more than once in a frame.
- An open `StratumPopover` keeps its reading place when its buttons change or the window is resized, where it jumped to
  the top. It scrolls to a control only when the change hides the one that shows keyboard focus.
- A tall `StratumPopover` now opens at its top each time, where it scrolled down to a first control below the fold, or
  stood where it was left in a page under a `PageStorageKey`. With its first control out of view, focus starts on the
  popover itself on Android and iOS, and on its scroll on web and desktop. A first control that shows still takes focus,
  unless the buttons scroll with the content on web and desktop.
- Tab and Shift+Tab in an open popover or rich tooltip visit each control once, in reading order, wherever its scroll
  views stand. With a link far down the content of a `StratumPopover`, Tab went to the pinned buttons first, and the
  order changed as focus scrolled the content. From a control that a lazy list keeps alive off screen, they now scroll
  back to it and go on from there, as elsewhere.
- The scroll of a `StratumPopover` has a primary scroll controller of its own. On Android and iOS it used the page's, so
  a page that read its own offset there raised an error while a popover was open. On iOS a tap on the status bar no
  longer takes an open popover back to its top; it still does so for the page. In a popover you place without a
  container, a scroll key on a button no longer scrolls the page behind it on web and desktop, unless the popover itself
  sits inside the page's scrolling area.
- Breaking: `PrimaryScrollController.of` in the content of a `StratumPopover` throws on web and desktop too, where it
  gave the page's controller. Give a scrolling area in the content a controller of its own.
- When an open `StratumPopover` loses its last control, focus moves to the popover itself. When the button that has
  focus goes or turns disabled, focus moves to the popover's scroll on web and desktop while that can move, else to the
  popover itself, and never to another control, so a second Enter presses nothing. Focus left the popover before. If a
  dialog or another window has focus at that moment, focus moves once it comes back.
- A screen reader now also reads a scroll view's `semanticsLabel` when the view takes no focus: with `focusable: false`,
  and with `focusable` left null on Android and iOS. The label was dropped there before.
- Breaking: `StratumScrollbar.look` changes from `StratumScrollbarLook`, default `StratumScrollbarLook.custom`, to
  `StratumScrollbarLook?`, default null. A null `look` takes `customStyle.look`, then the app-wide `look`, then custom;
  the running platform never picks it.
- New `StratumScrollbarStyle.look`: set it under `StratumScrollbar` in `componentPartDefaults` to pick one scrollbar
  look for the whole app, the layout scroll views included.
- Under an app-wide macOS or Windows scrollbar look, `StratumTagInput` and `StratumTextArea` widen their end padding
  to the bar's 15 or 16 px, so the bar covers no tag or text. A multi-line `StratumTextInput` widens its end padding
  the same way where it draws a scrollbar, as on desktop platforms. A `StratumTextArea` with `maxLines: 1` scrolls
  sideways and grows its bottom padding instead. The `StratumPopupMenu`, dropdown, and `StratumCombobox` lists, in a
  popup or a sheet, widen theirs the same way where they draw a scrollbar, so the bar covers no row. The custom look
  keeps its paddings.
- A multi-line `StratumTextInput` on desktop draws the Stratum scrollbar on every page, in the default look too, where
  it drew the Material one outside a Stratum scroll view. The bar moved out into the gap beside the value, so it no
  longer touches the text, and no line moves.
- An unfocused multi-line `StratumTextInput` now scrolls its value by the wheel, a trackpad, and its scrollbar, which
  did nothing until the field had focus. A drag on the value still moves the page.
- A mouse press on the scrollbar of a focused `StratumTextInput`, `StratumTextArea`, or `StratumTagInput` now only
  scrolls and leaves focus, the caret, and the selection, where it dropped focus and moved the caret. A press or drag
  on the resize corner of a focused `StratumTextArea` keeps them too.
- On macOS and iOS, a right click at the caret of a text field focused by code now opens the selection menu, where a
  multi-line field opened nothing.
- The far arrow button of a Windows scrollbar now ends where its track ends when the scroll view has padding around it,
  and the macOS and Windows bars of a resizable `StratumTextArea` run down to its resize corner.
- A Windows scrollbar shorter than 54 px, such as the one of a one-row `StratumTagInput`, splits its length between its
  two arrow buttons and draws no thumb. The buttons overlapped below 36 px.
- A drag or a swipe that starts in the grown part of a tap target, outside the widget you see, now moves what it
  drags.
- A `StratumRating` removed while a finger or the mouse presses it no longer fails when the press lifts or is canceled.
- The scrollbar no longer paints a faint grey track edge on the Windows look, or on a custom bar with a track color.
- In dark mode, an opaque scrollbar thumb now grows lighter, not darker, on hover and drag.
- With reduced motion, the scrollbar thumb's color now fades on hover and drag; only its thickness jumps.
- Breaking: `StratumScrollbarMetrics` drops `thumbColor`, `trackColor`, `borderColor`, and `arrowColor`; it holds sizes
  only. Set a bar's thumb or track color with `customStyle`, or any of the colors with the `misc.scrollbar-*` theme
  roles. The macOS and Windows looks now paint those roles, so they follow the mode's colors.
- Breaking: `showModalLayout` is removed; no public function takes `ModalLayoutType` now. `showAutoModal` shows a
  centered modal at tablet width and above, else a floating or bottom sheet by the screen's corner radius, as
  `showModalLayout` did with no `type`; `showSheetModal`, `showFloatModal`, and `showCenterModal` show a bottom sheet, a
  floating sheet, and a centered modal at every window size. Replace a call with a `type:` by the function of that look
  and drop `type:`; `showCenterModal` has no `dismissOnDrag`.
- New `StratumNetworkImage(url, {cacheKey, headers})`, an `ImageProvider` that keeps a picture from a web address on
  device platforms (at most 200 pictures; one unused for 30 days is dropped), shows a stored one first, and refreshes it
  in the background; on web the browser's cache serves it. Every component that takes an `ImageProvider` takes it. The
  package now depends directly on `cached_network_image`, `cached_network_image_platform_interface`, and
  `flutter_cache_manager`; `cached_network_image` brings `sqflite`, a native plugin, into every app that uses the
  package.
- Breaking: the package moves into the `flutter_stratum_ui/` folder of the repository. A git dependency adds
  `path: flutter_stratum_ui` beside its `url:`:

  ```yaml
  # before
  flutter_stratum_ui:
    git:
      url: https://github.com/nontravis/flutter-stratum-ui.git

  # after
  flutter_stratum_ui:
    git:
      url: https://github.com/nontravis/flutter-stratum-ui.git
      path: flutter_stratum_ui
  ```
  A dependent pinned to a commit before the move keeps the old line without `path:` until it moves its ref past the
  move.
- Breaking: the agent skill `flutter-stratum-ui` is renamed `flutter-stratum-ui-usage` and now ships inside the
  package, at `flutter_stratum_ui/skills/flutter-stratum-ui-usage/`. An app installs it, and later updates it, from
  its project root:

  ```sh
  dart run skills@ get -p flutter_stratum_ui
  ```

  An app that copied the old `skills/flutter-stratum-ui/` folder deletes that copy after the install.
- A component's `windowSize` now covers its whole subtree: every per-window-size token, style override, and the Material
  text theme under it resolve for that size, `context.windowSize` and `context.deviceWindow.windowSize` return it, and
  a route it opens (a dialog, `showMenu`, a modal sheet) or a combobox list reads the size and theme where it mounts. A component with a
  `windowSize` needs no `WindowSizeScope` above it and does not rebuild when the window crosses a breakpoint.
- Breaking: `StratumRemoteThemeErrorCode.unsafeIllustration` is renamed `unsafeSvg` (catalog code `unsafe_svg`).
- Breaking: a remote theme zip's SVG files are capped at 128 KiB each, down from 1 MiB.
- Breaking: a remote theme zip's `assets:` slot SVG files (`splash-screen`, `loading`) now pass the same install rules
  as illustration files; a file that breaks one fails the install with `unsafe_svg`. A slot SVG holding `<style>`,
  `<image>`, or `<script>` is now refused.
- Breaking: a remote theme zip's SVG file that expands past 5,800 elements once every `<use>` and `url(#id)` reference
  resolves is refused with `unsafe_svg`. `install`, `preload`, and the `stratum_theme` `check` and `pack` commands
  refuse it, so a zip that installed before can now fail.
- Breaking: a remote theme zip's SVG file holding a self-closing `clipPath`, `symbol`, `mask`, or nested `svg` element
  is refused with `unsafe_svg`.
- Breaking: a remote theme zip's SVG file holding an element after its root element is refused with `unsafe_svg`.
- Breaking: `StratumInlineEditableText` now starts an edit on a double click, a double tap, or a long press; a single
  click or tap only focuses it and draws no focus ring until a key is pressed, and the mouse cursor over an enabled
  value is the text cursor. Enter, Space, and the screen reader's activate action still start it.
- `showModalLayout` gains `dismissOnDrag` and `dismissOnTapOutside`, both default `true`.
- A mouse now drags a `showModalLayout` sheet, on its handle and body, and drag-scrolls the scroll views in its body.
  A mouse press that moves 2 px or more on a control in the sheet becomes a drag, not a click, and a vertical mouse
  drag over a `SelectableText` or a multiline `TextField` in the body moves the sheet instead of selecting text; wrap
  the body in a `SelectionArea` to let a mouse select it, though a slow, purely vertical drag still moves the
  sheet. A route sheet's handle shows a grab cursor.
- A pointer tap on a `showModalLayout` sheet's handle no longer closes it while `dismissOnTapOutside` is true; the
  handle is for dragging. Enter or Space on the focused handle and the screen reader's dismiss action still close it,
  and with `dismissOnTapOutside: false`, or when no scrim is left to tap (a full-width sheet at the top), a tap on
  the handle closes the sheet.
- While a route bottom sheet is pulled up past its height, its surface color fills the band under its bottom edge
  (solid surfaces only).
- `ModalLayout.fullHeight` is renamed `reachesTop`: it states that a bottom sheet's top edge reaches the status bar.
- `StratumDisabled` gains `grayscale`: true draws a disabled subtree in gray as well as faded; null follows the theme.
- The theme schema moves to v2.6 and adds `component.disabled-grayscale` (default `false`) to gray every disabled
  component app-wide.
- The theme schema moves to v2.7 and adds the chat curves `animation.curve.chat`, `emphasizedOut`, `overshoot`, and
  `change` (defaults `cubic(0.199, 0.011, 0.279, 0.910)`, `easeOutQuint`, `cubic(0.34, 1.56, 0.64, 1)`, `ease`) and the
  springs `animation.spring.swipeSnap` (stiffness 1500, damping ratio 1, mass 1) and `swipeFill` (400, 0.5, 1). Read
  them as `StratumAnimation.chat`, `.emphasizedOut`, `.overshoot`, `.change`, `.swipeSnap`, and `.swipeFill`; a spring
  value outside stiffness 50 to 10,000, mass 0.1 to 10, or damping ratio 0.2 to 2, or one that is not a finite number, is
  `expected_spring`; a `cubic` curve's `b` and `d` must lie from -1 to 2, and `animation.reverseDuration` may not make
  a level's reverse run past 60,000 ms. New public surface: `StratumSpringConfig`,
  `StratumAnimationConfig.springs`, the `StratumAnimation` fields `chatCurve`, `emphasizedOutCurve`, `overshootCurve`,
  `changeCurve`, `swipeSnapSpring`, and `swipeFillSpring`, and the six getters above.
- A disabled component nested in another disabled one now fades once instead of twice.
- The theme schema moves to v2.9 and moves `opacity` into `light` and `dark` sets, each with `disabled` and `scrim`,
  with optional `highContrastLight` and `highContrastDark` overlays; a file below v2.9 keeps the flat `disabled` and
  `scrim`, which read as both sets. The bundled high-contrast themes darken the scrim to 0.7 and raise the tertiary
  icon tokens.
- Breaking: `StratumThemeConfig.opacity` changes from `Map<String, double>` to `Map<String, Map<String, double>>`, one
  map per set.
- The theme schema moves to v2.10 and adds the spring `animation.spring.pageSnap` (stiffness 900, damping ratio 1,
  mass 1), the settle of a pager, read as `StratumAnimation.pageSnap`; a file below v2.10 that sets it is `unknown_key`.
  New public surface: the `StratumAnimation` field `pageSnapSpring` and the getter `pageSnap`.
- Breaking: `StratumAnimation.fromConfig` throws an `ArgumentError` for a code-built `StratumAnimationConfig` whose
  `springs` map omits `pageSnap`; spread the default springs (`...config.springs`) to keep it.
- `CustomScrollViewLayout` gains `semanticChildCount`, the number of items its slivers hold for a screen reader's "n of
  m"; null keeps the count of `children`.
- `MediaViewerItem.image` and `MediaViewerItem.video` gain `title` and `subtitle`, read in the viewer's top bar.
- `showMediaViewer` gains `moreLabel`, the name of the top bar's More button. The viewer's bar now draws
  the first two actions as buttons and puts the others in a More menu; in a compact window, whatever the platform, the
  zoom buttons move into that menu too.
- The media viewer pages on a primary-button mouse drag at 1x, by the same rule as a touch drag (a third of the width or
  650 logical px per second), and a touch or mouse drag whose first move is long now pages too. A zoomed item still pans
  on a drag. The theme's scroll behavior is unchanged.
- A vertical mouse drag on the media viewer's item at 1x, or a touch drag whose first move is long, now closes the
  viewer by the same rule as a short touch drag. A zoomed item still pans on a drag.
- A tap on the media viewer's item now toggles the chrome no later than the double-tap timeout counted from the press,
  so a press's own length adds no wait; before, it waited the timeout after release. A double tap to zoom now needs its
  second press to come down within that timeout of the first press, not of its release, so a long first press leaves
  less time. The shared double-tap reader behind the web zoom times its window the same way.
- The media viewer's chrome now slides as it fades: the top bar, counter, and top band move 24 px up, and the caption,
  strip, and bottom band 24 px down, on the theme's normal motion duration; reduced motion jumps. On Android and iOS the
  system status bar now hides with the chrome and shows with it, and the app's own bar mode returns when the viewer
  closes; with a screen reader on, the chrome and the status bar stay.
- The media viewer's open no longer fades the whole page: the black ground and the controls fade in while the picture
  draws at full strength. An item that enlarges from the opener's widget flies on the picture that widget already
  shows, and the viewer loads that item's full picture and the strip's thumbnails only once the open ends, so the open
  fetches and decodes nothing. The close fades the ground out; an item no widget takes back fades out on its own, from
  full strength even when the close interrupts the open.
  The controls trail the ground: they fade in over the second half of the open and out within the first half of the
  close, so a translucent band never stacks on a half-faded ground.
- The media viewer's enlarge now starts from the opener's own look: the picture leaves the opener's widget at its rect,
  with its crop and corner radius, and morphs both to the viewer's contained picture with square corners. The close
  runs the same morph back from the contained picture, at the drag's offset when a drag closes it, drawn from the
  viewer's own decode rather than the thumbnail's. Both move on a straight line under any navigator, with no
  `HeroController` needed. The close now lasts as long as the open rather than the theme's shorter reverse duration.
  While a viewer opens or closes, `showMediaViewer` on the same navigator opens nothing and completes at once, so a tap
  during the close leaves the picture to land on the opener; a close during the open still shrinks the picture back
  from where it is.
- `StratumChatAttachmentMedia` gains `tag`: a tagged picture of a `StratumMediaAttachment` draws inside a `SharedElement`
  with that tag, so it flies into the media viewer item with the same `tag`; null joins no flight, and the "+N" tile
  never does.
- Breaking: the media viewer flies its items on `SharedElement` instead of Flutter's `Hero`. `MediaViewerItem.heroTag`
  is renamed `tag`, and the opener's widget is wrapped in `SharedElement(tag:)` instead of a `Hero`. `MediaViewerItem`
  gains `pictureSize`, the size in logical px of the item's picture when the app knows it, so the open aims at that
  picture's rect from its first frame.
- Shared element transitions: `SharedElement` flies a tagged widget between two pages under any navigator, go_router,
  auto_route, and nested navigators included, with no router setup. A tag with no partner leaves the route's own
  transition. `ContainerTransformRoute`, and `ContainerTransformPage` for a declarative router, grow a tagged card,
  list row, floating action button, or search field into its page over a scrim and shrink it back on a pop or back
  swipe. `DragToClose` lets a drag pull a page away and close it along the flight it arrived by, in the directions
  `DragToCloseDirection` names; both routes take it as `dragToClose`. With reduced motion each fades in place. New
  public surface: `SharedElement`, `ContainerTransformRoute`, `ContainerTransformPage`, `DragToClose`, and
  `DragToCloseDirection`.
- The media viewer's thumbnail strip now follows Telegram Android: the current thumbnail sits at the middle of the
  viewer whatever the item count, every other thumbnail is a 3:4 portrait crop with the theme's smallest corner radius,
  and the current one keeps the height and widens to its picture, at least 1.25 and at most 2 times the others' width.
  With no picture to take a shape from (a file mark, a failed picture, or one still loading) it is 8 to 7, 64 by 56 px
  in the default theme, and eases to its picture's shape when that arrives.
  A thumbnail whose picture still loads, with no `preview` that has loaded, shows an icon on a gray ground (a picture, a
  film strip for a video, a music note for a sound), and the picture fades in over it. After a delete, each thumbnail
  keeps its own picture, and none shows the deleted one's.
  Dragging the strip by finger, stylus, or the mouse's primary button, flinging it, or wheeling it makes the thumbnail
  under the middle the item in view at once, the pager jumping with no move animation and every thumbnail drawn at one
  width until the strip rests; on release, or when a wheel burst ends, it settles on the nearest thumbnail. A page the
  strip scrubs to draws its preview, or its thumbnail's picture, and loads its full picture only once the strip rests. A
  strip with all its thumbnails in view no longer centers as a group, every gap between two thumbnails, the current
  one's included, is 6 px on every platform, and a place is still at least as wide as the platform's tap target.
- A picture that loads after the placeholder it replaces now fades in over the placeholder, which stays fully opaque until
  the fade ends, instead of both fading on one curve, so the black ground no longer shows through mid-fade and the media
  viewer's first open no longer blinks. A picture that replaces a shown one dissolves the old one away over the new one.
- At 1x a trackpad swipe on the media viewer, on the web as well as a native pan, now moves the page with the fingers.
  Once they lift it moves one item when it travelled 50 logical px and ended moving the same way, went past 650 logical
  px per second, or is a flick, light or hard, that momentum follows; otherwise it settles back. That holds at any
  viewer width, so a slow swipe no longer settles back on a wide viewer, and the momentum after the lift moves nothing. A
  touch, stylus, or mouse drag keeps the third of the width. A mostly vertical trackpad swipe at 1x moves no page. A
  turn of a mouse wheel, however many notches it has, moves one page once it travels about 50 logical px or turns half a
  notch, in the way it travels, so one notch pages on every system and screen; one that moves no page, such as one toward the first item, leaves the rest of its travel free to page.
- Quick swipes on the media viewer now move one item each, however fast they follow each other, on a trackpad, by
  touch, and by a mouse drag. Each counts from the item the viewer is already heading to, and a swipe is heard while a
  key, a button, a thumbnail, or a wheel notch still moves the page. In browsers that say whether a wheel event is
  momentum, the viewer goes by that; in the others it tells a new swipe from the momentum of the last one by its pause
  and speed, where a light swipe right after another can still go unheard. A trackpad in Firefox, and in Chrome or Edge
  on Windows and Linux, now swipes like any other, and the page follows the fingers one to one on a scaled screen too.
- The media viewer's counter, title, caption, actions, and strip now change as soon as a swipe, key, or button moves the
  viewer to another item. The item's file, clip, and spoken name still wait until the page rests.
- A swipe now pages the media viewer from the side buttons, the bars, the gap between two pages, and a page that is on
  its way out. A slider keeps its own drag, and so do the strip and a zoomed item. Zoom in and Zoom out act on
  the item the controls name, though the page still moves to it.
- Shift with the mouse wheel now pages the media viewer on every item, a text included.
- A mouse click that slips up to 18 px now still presses the control, the link, or the item under it, where the pointer
  is, on the media viewer and on a page inside `DragToClose`, a button of an app's own previewer included. A drag that
  starts on a control starts past those 18 px, as a finger's does; any other starts as early as before. A control is what
  offers a screen reader a tap or a value to change, shows the click pointer, or is the track of a scrollbar. A mouse
  drag down or up on the media viewer's card for a file with no preview now closes the viewer however fast it starts.
- A mouse click that slips on a text field of the library inside `DragToClose` now focuses the field, on every platform.
  A mouse drag that starts on a text input, a tag input, a text area, a combobox, or a number input selects its text and
  no longer pulls the page, however slow it starts; one from a PIN input, which selects nothing, still does. A mouse
  that slides on the arrow of a Windows scrollbar no longer pulls the page either.
- While `StratumWebZoom` is not zoomed in, a mouse press stays with the app, so a click that slips a few px presses its
  button, in place of being taken for a pan.
- A media viewer title too tall for the top bar now scrolls through the bar's padding to both its edges, and a long
  caption with no strip below it scrolls through the safe area to the edge of the screen, in place of being cut short of
  them. The thumbnail strip scrolls to both sides of the screen past a notch the same way.
- A disabled link draws its normal look in gray, faded; a disabled `LinkifiedText` grays only its links.
- A disabled accordion or accordion group fades as one, with no per-part disabled look.
- Breaking: `StratumLinkTextStyle.disabledColor` is removed; to fade a link without the gray, disable it through a
  wrapping `StratumDisabled(grayscale: false)` instead of its own `disabled`.
- A slot row of a menu no longer cuts the corners off its content: the content is clipped at its own 6 px corner,
  4 px at small, in place of the row's larger one.
- At a larger text size, the checkbox, radio, and lead of a menu row now stay centered on the label's first line, as the
  toggle does, in place of standing above it.
- At a larger text size, a count badge no longer makes a small menu row taller, or moves its label off the center of the
  checkbox, radio, toggle, and lead.
