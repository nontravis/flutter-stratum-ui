---
name: flutter-stratum-ui-usage
description: Use when working on a Stratum UI app (screen, layout, taps, hover, keyboard, focus, theme, app start, deep links, any Stratum* widget). For layout, *Layout primitives (ColumnLayout, ContainerLayout), show{Auto,Sheet,Float,Center}Modal, reorderable lists. For interaction, Interaction, HoverBuilder, FocusBuilder, focus rings (StratumFocusBorder). For theme, StratumThemeController, StratumThemeApplication, remote and preloaded themes, StratumSplashScreen, theme.yaml tokens, context.* reads. For widgets, StratumText (cut-label tooltip), StratumWebView, StratumWebZoom, page and shared element transitions (StratumTransitionPage, SharedElement, ContainerTransformRoute, ContainerTransformPage for a card, row, FAB, or field opening a page, DragToClose), StratumCaret, StratumVideoPlayer, audio players, media viewer clips, Thai labels, Show, Swap, disabled dimming, StratumPlaceholderPage, updates (StratumUpdateGate, UpdateChecker), icons (PhosphorIconsRegular), flag and bank logos (byCode).
---

# Stratum Flutter UI

Every screen and component in an app that depends on `flutter_stratum_ui` builds on this layout family. Each primitive styles
its own box (`style: WidgetStyle`), takes one interaction (`interaction: Interaction`) for taps, hover, and
shortcuts, and scrolls through one `scroll: Scroll` model — never a raw `Container`, `Column`, `Row`, or
`ListView`. Import the barrel: `package:flutter_stratum_ui/src/src.dart`.

Names: screen-building blocks carry no `Stratum` prefix (`Interaction`, `Scroll`, `TapTargetSize`, `FocusGroup`,
`ReorderableItemsController`, `Show`, `ShowTransition`, `ShowSlideDirection`, `Swap`, `SwapTransition`,
`MediaGround`, `MediaPlate`, `MediaGroundEnd`, `MediaGroundLook`), as do the media players' controllers and
values (`MediaSource`, `MediaPlaybackController`, `VideoPlaybackController`, `MediaPlayerLabels`, `MediaCaptionTrack`), while
design-drawn components and theme or app-setup types keep it (`StratumSlot`, `StratumHighContrastMode`). The old names `StratumInteraction`,
`StratumScroll`, `StratumTapTargetSize`, `StratumFocusGroup`, `StratumReorderableItemsController`, `StratumShow`,
`StratumShowTransition`, `StratumShowSlideDirection`, `Slot`, and `HighContrastMode` are gone: write the new names.
`FocusSpread` (use `StratumFocusBorder`, its color as `customStyle: StratumFocusBorderStyle(color: ...)`) and
`resolveSize` (use `resolveDefaultSize`) are gone too.

Slot content owns its padding: a component draws only its own frame around a slot (such as a `StratumAccordion`
`body`) and adds no padding inside it. Pad the widget you pass, such as
`ContainerLayout(style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.sm)), child: ...)`, or leave it unpadded
so a list or an image runs edge to edge.

`theme.space` gives the space tokens of the current window size; `theme.spaceAt(WindowSize.mobile)` gives them at one
fixed window size, for a part that keeps a size's spacing at every window. Pad the content of a page by
`theme.space.pageSpace` (16 on a phone, 20 on a tablet, 32 on a desktop) and the content of a modal or a sheet by
`theme.space.modalSpace` (24 on every window); `pageSpaceHalf` and `modalSpaceHalf` are half of each.

## Need X, open reference Y

Open only the reference your task needs.

| Need | Open |
|------|------|
| Install, App assembly, Widget settings, System bars | [references/setup.md](references/setup.md) |
| Themes: fonts, Material text theme, Custom text size, theme models, controller and preload, splash screen, remote theme zips, disabled opacity, border, shadow, and blur tokens, System bar look, Focus ring look, Widget sizes, app-wide component defaults | [references/theme.md](references/theme.md) |
| Deep links: router outside `appBuilder`, sign-in redirect with `from`, Android, iOS, and web link settings, `app_links` | [references/deep_links.md](references/deep_links.md) |
| Values, Window-size style overrides, Page transitions, Shared element transitions (`SharedElement`, container transform, drag to close) | [references/style.md](references/style.md) |
| Screen corner radius, Keyboard visibility, Responsive values | [references/responsive.md](references/responsive.md) |
| Box layouts, Scroll views, Spacing, Focus ring, `StratumInkWell` tap surface with its ids and screen-reader actions, Show and hide, Swap, Modal layout, Card layout, Setting layout item, Split layout, Page layout, File drop (`FileDropScope`, `FileDropTarget`), Hover and focus observers | [references/layout.md](references/layout.md) |
| A button or text on a photo, cover, or video: `MediaGround`, `MediaPlate`, `MediaGroundEnd` | [references/layout.md](references/layout.md) |
| Utilities: Slot, Web view, Caret, Select background, Web zoom | [references/utility.md](references/utility.md) |
| Built-in labels: Thai labels and supportedLocales | [references/accessibility.md](references/accessibility.md) |
| Disabled components, Named colors | [references/customize.md](references/customize.md) |
| Control components | [references/control.md](references/control.md) |
| Playing audio or video: `StratumVideoPlayer`, `StratumInlineAudioPlayer`, `StratumFloatedAudioPlayer`, their controllers, captions, and live streams | [references/control.md](references/control.md), its Media player section |
| Disclosure components | [references/disclosure.md](references/disclosure.md) |
| Icons: `PhosphorIcons<Weight>`, the default icon look, `StratumArtworkImage` for flags and bank logos | [references/display.md](references/display.md) |
| Display components | [references/display.md](references/display.md) |
| A picture from a web address: `StratumNetworkImage(url, {cacheKey, headers})` | [references/display.md](references/display.md) |
| Feedback components: Toast (Notices), Placeholder page, Update gate, Alert, Inline alert, Callout, Inline callout, State section, Empty state section, Alert modal, Marketing modal, Unsaved changes guard | [references/feedback.md](references/feedback.md) |
| Form components | [references/form.md](references/form.md) |
| Navigation components | [references/navigation.md](references/navigation.md) |
| Overlay components; `StratumText` for a label cut short that shows its full text in a tooltip | [references/overlay.md](references/overlay.md) |

## Component index

### Utilities: [references/utility.md](references/utility.md)

| Class                     | Figma name        | Status |
|---------------------------|-------------------|--------|
| `StratumSlot`             | Slot              | built  |
| `StratumWebView`          | Web view          | built  |
| `StratumCaret`            | Caret             | built  |
| `StratumSelectBackground` | Select background | built  |
| `StratumWebZoom`          | Web zoom          | built  |

### Control: [references/control.md](references/control.md)

| Class                        | Figma name          | Status  |
|------------------------------|---------------------|---------|
| `StratumAppStoreButton`      | AppStoreButton      | built   |
| `StratumBackButton`          | BackButton          | built   |
| `StratumBackForwardButton`   | BackForwardButton   | built   |
| `StratumBottomActions`       | BottomActions       | built   |
| `StratumButton`              | Button              | built   |
| `StratumCloseButton`         | CloseButton         | built   |
| `StratumCloseDrawerButton`   | CloseDrawerButton   | built   |
| `StratumConnectWalletButton` | ConnectWalletButton | built   |
| `StratumDeleteButton`        | DeleteButton        | built   |
| `StratumEmojiButton`         | EmojiButton         | built   |
| `StratumFilterButton`        | FilterButton        | built   |
| `StratumIconButton`          | IconButton          | built   |
| `StratumInlineAudioPlayer`   | InlineAudioPlayer   | built   |
| `StratumFloatedAudioPlayer`  | FloatedAudioPlayer  | built   |
| `StratumModalCloseButton`    | ModalCloseButton    | built   |
| `StratumSocialButton`        | SocialButton        | built   |
| `StratumSortButton`          | SortButton          | built   |
| `StratumSplitButton`         | SplitButton         | built   |
| `StratumThemeToggleButton`   | ThemeToggleButton   | built   |
| `StratumVerticalButton`      | VerticalButton      | built   |
| `StratumReorderHandle`       | — (no Figma page)   | built   |
| `StratumSearchButton`        | SearchButton        | planned |
| `StratumInfoButton`          | InfoButton          | planned |
| `StratumMoreButton`          | MoreButton          | planned |
| `StratumChatDivider`         | ChatDivider         | built   |
| `StratumChatMessage`         | ChatMessage         | built   |
| `StratumChatMessageInput`    | ChatMessageInput    | built   |
| `StratumChatStatus`          | ChatStatus          | built   |
| `StratumChatTools`           | ChatTools           | built   |
| `StratumChatView`            | Chat view           | built   |
| `StratumFileAttachment`      | FileAttachment      | built   |
| `StratumMediaAttachment`     | MediaAttachment     | built   |
| `StratumCheckbox`            | Checkbox            | built   |
| `StratumLeftCheckbox`        | LeftCheckbox        | built   |
| `StratumRightCheckbox`       | RightCheckbox       | built   |
| `StratumCheckboxCard`        | CheckboxCard        | built   |
| `StratumCheckboxTile`        | CheckboxTile        | built   |
| `StratumCheckboxGroup`       | CheckboxGroup       | built   |
| `StratumColorPicker`         | Color picker        | planned |
| `StratumComment`             | Comment             | built   |
| `StratumCommentForm`         | CommentForm         | built   |
| `StratumCommentsBlock`       | CommentsBlock       | built   |
| `StratumEmojiRating`         | EmojiRating         | built   |
| `StratumLinkText`            | Link                | built   |
| `StratumMenu`                | Menu                | planned, its row values `StratumMenuItem` and `StratumMenuItemBadge` built                         |
| `StratumPopupMenu`           | Menu                | built, opens `StratumMenuItem` rows from a trigger or at a point with `StratumPointMenuController` |
| `StratumRadio`               | Radio               | built   |
| `StratumLeftRadio`           | LeftRadio           | built   |
| `StratumRightRadio`          | RightRadio          | built   |
| `StratumRadioCard`           | RadioCard           | built   |
| `StratumRadioTile`           | RadioTile           | built   |
| `StratumRadioGroup`          | RadioGroup          | built   |
| `StratumRating`              | Rating              | built   |
| `StratumScrollbar`           | Scrollbar           | built   |
| `StratumHorizontalSlider`    | HorizontalSlider    | built   |
| `StratumVerticalSlider`      | VerticalSlider      | built   |
| `StratumTrackHorizontal`     | TrackHorizontal     | built   |
| `StratumTrackVertical`       | TrackVertical       | built   |
| `StratumToggle`              | Toggle              | built   |
| `StratumLeftToggle`          | LeftToggle          | built   |
| `StratumRightToggle`         | RightToggle         | built   |
| `StratumCardToggle`          | CardToggle          | built   |
| `StratumTileToggle`          | TileToggle          | built   |
| `StratumToggleGroup`         | ToggleGroup         | built   |
| `StratumVideoPlayer`         | Video player        | built   |

### Disclosure: [references/disclosure.md](references/disclosure.md)

| Class              | Figma name | Status  |
|--------------------|------------|---------|
| `StratumAccordion` | Accordion  | built   |

### Display: [references/display.md](references/display.md)

| Class                                 | Figma name                  | Status                                    |
|---------------------------------------|-----------------------------|-------------------------------------------|
| `StratumAddressText`, `StratumAddressTextLayout` | AddressText                 | built                                     |
| `StratumCircleAvatar`                 | Avatar                      | built                                     |
| `StratumSquaredAvatar`                | Avatar                      | built                                     |
| `StratumAvatarGroup`                  | Avatar group                | built                                     |
| `StratumBadge`                        | Badge                       | built                                     |
| `StratumCounter`                      | Counter                     | built                                     |
| `StratumTag`                          | Tag                         | built                                     |
| `StratumStatusDot`                    | Status dot                  | built                                     |
| `StratumStatusIndicator`              | Status indicator            | built                                     |
| `StratumLineChart`                    | Chart and graph             | built                                     |
| `StratumBarChart`                     | Chart and graph             | built                                     |
| `StratumPieChart`                     | Chart and graph             | built                                     |
| `StratumChartLegend`                  | Chart and graph             | built                                     |
| `StratumChartArrowDiff`               | Chart and graph             | built                                     |
| `StratumChartBarItem`                 | Chart and graph             | built                                     |
| `StratumSparkline`                    | Chart and graph             | built                                     |
| `StratumTrendText`                    | Chart and graph             | built                                     |
| `StratumShareBar`                     | Chart and graph             | built                                     |
| `StratumCodeSnippet`                  | Code snippet                | planned                                   |
| `StratumQrCode`                       | QR code                     | built                                     |
| `StratumBarcode`, `StratumBarcodeType` | Barcode                     | built                                     |
| `StratumDivider`                      | Divider                     | built                                     |
| `StratumFile`, `StratumFileIcon`      | File                        | built                                     |
| `PhosphorIcons<Weight>`, `StratumArtworkImage` | Icon and logo               | built, mono glyphs, flags, and bank logos |
| `StratumIcon`                         | Icon                        | built                                     |
| `StratumIllustration`                 | Illustration                | built                                     |
| `StratumImage`                        | Image                       | built                                     |
| `StratumNetworkImage`                 | Image                       | built                                     |
| `showMediaViewer`, `MediaViewerItem`, `MediaViewerFile`, `MediaViewerPreviewKind`, `previewKindOf`, `MediaViewerPreviewer`, `MediaViewerPreviewRequest`, `MediaViewerPageScroll`, `MediaViewerThumbnailDraw`, `canDecodeMediaPicture`, `cleanFileName`, `MediaViewerAction`, `MediaViewerAppAction`, `MediaViewerReadyEntry`, `MediaViewerReadyAction`, `MediaViewerReadyRole`, `MediaViewerDeleteAction`, `MediaViewerActionRun`, `MediaViewerActionOutcome`, `StratumLabels`, `MediaViewerActions` and `MediaViewerPdfPreviewer` (package `flutter_stratum_ui_media_actions`) | Media viewer | built                  |
| `StratumMediaPreview`                 | Media preview               | built                                     |
| `StratumShortcut`, `StratumKey`       | Shortcut                    | built                                     |
| `StratumShortcutGroup`                | Shortcut group              | built                                     |
| `StratumLargeShortcut`                | Large shortcut              | built                                     |
| `StratumLargeShortcutGroup`           | Large shortcut group        | built                                     |
| `StratumSteps`, `StratumStep`         | Step                        | built                                     |
| `StratumTable`                        | Table                       | planned                                   |
| `StratumNumberText`                   | NumberText                  | built                                     |
| `StratumVideo`                        | Video                       | built                                     |

### Feedback: [references/feedback.md](references/feedback.md)

| Class                             | Figma name                 | Status              |
|-----------------------------------|----------------------------|---------------------|
| `StratumAlert`                    | Alert                      | built               |
| `StratumInlineAlert`              | Inline alert               | built               |
| `StratumCallout`                  | Callout                    | built               |
| `StratumInlineCallout`            | Inline callout             | built               |
| `StratumEmptyStateSection`        | Empty state section        | built               |
| `StratumSpinner`                  | Spinner                    | built               |
| `StratumSpinnerIndeterminate`     | Spinner indeterminate      | built               |
| `StratumProgressBar`              | Progress bar               | built               |
| `StratumIndeterminateProgressBar` | Indeterminate progress bar | built               |
| `StratumSegmentedBar`             | Segmented bar              | built               |
| `StratumBufferingBar`             | Buffering bar              | built               |
| `StratumTextSkeleton`             | Text skeleton              | built               |
| `StratumSquareSkeleton`           | Square skeleton            | built               |
| `StratumOvalSkeleton`             | Oval skeleton              | built               |
| `StratumListSkeleton`             | List skeleton              | built               |
| `StratumSkeleton`                 | Skeleton                   | built               |
| `StratumLoadingMore`              | Loading more               | built               |
| `StratumAlertModal`               | Alert modal                | built               |
| `StratumMarketingModal`           | Marketing modal            | built               |
| `StratumStateSection`             | State section              | built               |
| `StratumToastHost`                | Toast                      | built               |
| `StratumPlaceholderPage`          | Placeholder page           | built               |
| `StratumUpdateGate`               | Update gate                | built               |
| `UnsavedChangesGuard`             | Unsaved changes guard      | built               |

### Form: [references/form.md](references/form.md)

| Class                         | Figma name              | Status  |
|-------------------------------|-------------------------|---------|
| `StratumCombobox`             | Combobox                | built   |
| `StratumDateInputAndCalendar` | Date input and calendar | planned |
| `StratumDropdown`             | Dropdown                | built   |
| `StratumDropZone`             | Drop zone               | built   |
| `StratumInlineEditableText`   | Editable text           | built   |
| `StratumFileUploader`         | File uploader           | planned |
| `StratumNumberInput`          | Number input            | built   |
| `StratumPinInput`             | Text input              | built   |
| `StratumRichTextEditor`       | Rich text editor        | planned |
| `StratumStepper`              | Stepper                 | built   |
| `StratumTagInput`             | Text input              | built   |
| `StratumTextArea`             | Text area               | built   |
| `StratumTextInput`            | Text input              | built   |
| `StratumTimeInput`            | Time input              | planned |

### Navigation: [references/navigation.md](references/navigation.md)

| Class                           | Figma name                | Status  |
|---------------------------------|---------------------------|---------|
| `StratumBreadcrumb`             | Breadcrumb                | built   |
| `StratumSearchTopNavigation`    | SearchTopNavigation       | built   |
| `StratumSideNavigation`         | Side navigation           | planned |
| `StratumTopAndBottomNavigation` | Top and bottom navigation | planned |
| `StratumTopNavigation`          | TopNavigation             | built   |
| `StratumTitleTopNavigation`     | TitleTopNavigation        | built   |
| `StratumTopNavigationActions`   | TopNavigationActions      | built   |
| `StratumPagination`             | Pagination                | planned |
| `StratumTabs`                   | Tabs                      | built   |
| `StratumTreeView`               | Tree view                 | built   |

### Overlay: [references/overlay.md](references/overlay.md)

| Class                           | Figma name             | Status  |
|---------------------------------|------------------------|---------|
| `StratumSimpleTooltip`          | SimpleTooltip          | built   |
| `StratumSimpleTooltipContainer` | SimpleTooltipContainer | built   |
| `StratumRichTooltip`            | RichTooltip            | built   |
| `StratumRichTooltipContainer`   | RichTooltipContainer   | built   |
| `StratumText`                   | —                      | built   |
| `StratumBasePopover`            | BasePopover            | built   |
| `StratumPopover`                | Popover                | built   |
| `StratumPopoverContainer`       | PopoverContainer       | built   |
| `StratumSelectTooltip`          | SelectTooltip          | built |
| `StratumBaseTutorialPopOver`    | BaseTutorialPopOver    | planned |
| `StratumTutorial`               | Tutorial               | planned |
| `StratumTutorialContainer`      | TutorialContainer      | planned |

### Ruled out

Figma pages Stratum does not build.

| Class | Figma name        | Status    |
|-------|-------------------|-----------|
| —     | Platform native   | ruled out |
| —     | Handoff & Helpers | ruled out |
| —     | Embeds & Widgets  | ruled out |
| —     | Cursor            | ruled out |
| —     | Colors _Swatch    | ruled out |
| —     | .utilities        | ruled out |

## Planned or missing components

- **A `planned` component you need now**: build a temporary widget in the app from `*Layout` primitives,
  `WidgetStyle`, theme tokens, and `StratumInkWell`, with no `Stratum` prefix. A name Flutter already uses
  (`Checkbox`, `Divider`, `Slider`, `Tooltip`) takes your app's own prefix or suffix, for example AppCheckbox, so it never
  clashes with `package:material_ui/material_ui.dart`. Tag it with the comment `// STRATUM-PENDING: <class name>`, for
  example `// STRATUM-PENDING: StratumButton`. When the component ships, grep `STRATUM-PENDING` and the component name,
  which also finds an older tag, and swap in the Stratum widget.
- **A component Stratum lacks** (absent from the index, or `ruled out`): build it as a permanent component of the app,
  under the same build rules and with no `Stratum` prefix; a name Flutter already uses takes your app's own prefix or
  suffix, as above. It takes no tag, and Stratum gets no request for it.
