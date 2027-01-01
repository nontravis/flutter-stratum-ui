import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show ValueListenable, internal;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyEvent, LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_key_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_action_runner.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_announcement.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip_controls.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip_keys.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_counter.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_leaving_focus.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_menu_keys.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page_areas.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page_gap.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_side_buttons.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_geometry.dart'
    show stripPictureBox;
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_pictures.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_swipe.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_request.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's full-screen stage: a black ground, the item in view, and the
/// controls inside the notch and system-bar insets.
///
/// Outside the route `showMediaViewer` opens, it is part of the page around
/// it: it names no route and leaves Tab, the wheel, and a vertical drag to
/// that page.
///
/// Reads every dark-theme token from [ThemeMode.dark], whatever the app's
/// mode. Out of range, [initialIndex] falls to the nearest valid index.
class MediaViewer extends StratumStatefulWidget {
  const new({
    super.key,
    required this.items,
    this.initialIndex = 0,
    this.actions = const [],
    this.previewers = const [],
    this.playbackFactory,
    this.startFirstClip = false,
    this.playerLabels,
    this.semanticLabel,
    this.zoomInLabel,
    this.zoomOutLabel,
    this.nextLabel,
    this.previousLabel,
    this.moreLabel,
    this.videoBadgeLabel,
    this.positionLabelBuilder,
    this.savedLabel,
    this.copiedLabel,
    this.noAppLabel,
    this.actionFailedLabelBuilder,
    this.actionUnsupportedLabelBuilder,
    this.emptyFileLabel,
    this.tooLongLabel,
    this.cannotPreviewLabel,
    this.openWithLabel,
    this.retryLabel,
    this.fileFailedLabel,
    this.loadFailedLabel,
    this.pdfPageLabelBuilder,
    this.isChromeInitiallyShown = true,
  }) : assert(items.length > 0, 'A MediaViewer needs at least one item.'),
       super(themeMode: ThemeMode.dark);

  /// Whether the bars show as the viewer opens; a running screen reader shows
  /// them whatever this says.
  @internal
  final bool isChromeInitiallyShown;

  /// The items to show; at least one. The viewer copies the list once, so a
  /// later change to it shows nothing, and a delete removes from the copy.
  final List<MediaViewerItem> items;

  /// The zero-based place of the item shown first.
  final int initialIndex;

  /// The app's own actions and the ready ones: the first two the item in view
  /// can take draw on the bar, the rest sit in the More menu.
  final List<MediaViewerAction> actions;

  /// Show the file kinds the viewer cannot, such as a PDF; the first one that
  /// can preview a kind does.
  final List<MediaViewerPreviewer> previewers;

  /// Makes the controller of the clip in view, which plays it in place; null
  /// shows a video's poster, and an audio file's cover or file mark.
  final MediaPlaybackFactory? playbackFactory;

  /// Starts the clip the viewer opens on as it opens; false, the default,
  /// leaves every clip to a press of play.
  final bool startFirstClip;

  /// Replace words of the media players; null reads the built-in words.
  final MediaPlayerLabels? playerLabels;

  /// The route's screen-reader name; null reads the built-in label.
  final String? semanticLabel;

  /// The zoom in button's name; null reads the built-in label.
  final String? zoomInLabel;

  /// The zoom out button's name; null reads the built-in label.
  final String? zoomOutLabel;

  /// The next button's name; null reads the built-in label.
  final String? nextLabel;

  /// The previous button's name; null reads the built-in label.
  final String? previousLabel;

  /// The More button's name; null reads the built-in label.
  final String? moreLabel;

  /// The video badge's text; null reads the built-in label.
  final String? videoBadgeLabel;

  /// Words the position of an item, from its one-based place, the item
  /// count, and the item; null reads the built-in text.
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;

  /// The Toast text after a download whose action has no success text of its
  /// own; null reads the built-in label.
  final String? savedLabel;

  /// The Toast text after a copy whose action has no success text of its own;
  /// null reads the built-in label.
  final String? copiedLabel;

  /// The Toast text when no app opens the file; null reads the built-in
  /// label.
  final String? noAppLabel;

  /// Words the error Toast of a failed action from the action's name; null
  /// reads the built-in text.
  final String Function(String action)? actionFailedLabelBuilder;

  /// Words the error Toast of an action that does not fit the file from the
  /// action's name; null reads the built-in text.
  final String Function(String action)? actionUnsupportedLabelBuilder;

  /// The text page's line for an empty file; null reads the built-in label.
  final String? emptyFileLabel;

  /// The text page's line for a text cut short; null reads the built-in
  /// label.
  final String? tooLongLabel;

  /// The card's line for a file the viewer cannot show; null reads the
  /// built-in label.
  final String? cannotPreviewLabel;

  /// The Open with action's name and its card button's; null reads the
  /// built-in label. An action's own label wins.
  final String? openWithLabel;

  /// The card's Retry button's name; null reads the built-in label.
  final String? retryLabel;

  /// The card's second line for a file that arrived and could not be opened;
  /// null reads the built-in label.
  final String? fileFailedLabel;

  /// The card's one line, over Retry, for a file whose load failed; null reads
  /// the built-in label.
  final String? loadFailedLabel;

  /// Names a PDF page from its one-based number and the page count; null
  /// reads the built-in text.
  final String Function(int page, int count)? pdfPageLabelBuilder;

  @override
  State<MediaViewer> createState() => MediaViewerState();
}

/// The state of [MediaViewer]: the item in view, its zoom, and the pager.
///
/// Each part of the stage listens to the values it draws, so a page change
/// or a zoom frame rebuilds only the parts it changes.
class MediaViewerState extends State<MediaViewer>
    with SingleTickerProviderStateMixin {
  /// The item in view, on which the pager last rested: the one that loads,
  /// zooms, and is read aloud.
  late final _current = ValueNotifier<int>(
    widget.initialIndex.clamp(0, widget.items.length - 1),
  );

  /// The item the viewer rests on or heads to, which the controls show from
  /// the moment a swipe, a key, or a button asks for it.
  late final _aimed = ValueNotifier<int>(_current.value);
  late final _zoom = MediaViewerZoomController(vsync: this);
  late final _pager = MediaViewerPagerController(initialPage: _current.value);
  late final _swipe = MediaViewerSwipe(
    pager: _pager,
    canPage: () => _canSwipe,
    isLeavingItem: () => _isLeaving,
    landOnAim: () => _jumpTo(_aimed.value),
    pageBy: _onWheelStep,
  );
  late final _chrome = MediaViewerChromeVisibility(
    isShown: widget.isChromeInitiallyShown,
  );
  final _sideButtons = MediaViewerSideButtonsVisibility();
  final _extents = MediaViewerChromeExtents();

  /// The heights of the top bar and, at the bottom, of the control bar of the
  /// video in view; 0 with no bar.
  final _barExtents = MediaViewerChromeExtents();
  final _playerArea = MediaViewerPlayerArea();
  final _areasKey = GlobalKey<MediaViewerPageAreasState>();
  final _itemFocus = FocusNode(skipTraversal: true);

  /// Holds the focus of the whole viewer.
  final _scope = FocusScopeNode(debugLabel: 'MediaViewer');
  final _isZoomed = ValueNotifier<bool>(false);
  final _canZoomIn = ValueNotifier<bool>(true);
  final _canZoomOut = ValueNotifier<bool>(false);
  final _isDetailed = ValueNotifier<bool>(false);
  final _runner = MediaViewerActionRunner();
  final _files = MediaViewerFileCache();

  /// The playback of the clip in view, the only one alive; null while the item
  /// in view plays nothing.
  final _clip = ValueNotifier<MediaViewerClipSession?>(null);

  /// The clip the bar and the media keys are for: [_clip], but none while the
  /// viewer heads to another item, which the other controls name then.
  final _controlledClip = ValueNotifier<MediaViewerClipSession?>(null);

  /// The page [_clip] belongs to.
  Key? _clipKey;

  /// The route's progress, whose turn back tells that the viewer closes.
  late final Animation<double> _routeFade;
  late final _stripPictures = MediaViewerStripPictures(
    files: _files,
    shrink: (picture) => GuardedImage.around(
      mediaViewerGuardedImage(context, picture),
      resize: (inner) => MediaViewerStripImage(inner, box: _thumbnailBox),
    ),
    boxOf: () => _thumbnailBox,
  );
  final _moreMenu = StratumOverlayController();

  /// The viewer's own copy of the items, so a delete never changes the list
  /// the app passed; a removal replaces it with a shorter list.
  late List<MediaViewerItem> _items = List.of(widget.items);

  /// The key of each item's page, which moves with the item, so a page whose
  /// place a removal shifted keeps its state. A key per place, as the app may
  /// list one item twice.
  late final List<Key> _pageKeys = [
    for (var place = 0; place < widget.items.length; place++) ValueKey(place),
  ];

  /// Whether the strip is being scrubbed; a page built meanwhile draws from
  /// its thumbnail, and loads its full picture once the strip rests.
  final _isScrubbing = ValueNotifier<bool>(false);

  /// The zoom limits the screen-reader actions of the item in view follow.
  late final _zoomLimits = Listenable.merge([_canZoomIn, _canZoomOut]);

  /// The page widgets by index, made once, so a pager rebuild rebuilds no
  /// page.
  final _pages = <int, Widget>{};
  bool _wasHoldingPage = false;

  /// Whether the last item was removed, so nothing runs on it while the
  /// viewer closes.
  bool _isEnding = false;

  /// Whether the viewer, empty under another route, closes once its own route
  /// is the current one.
  bool _closesOnceCurrent = false;
  double? _topInset;

  /// The position words after the last removal, and how many there were, so
  /// each is told once.
  String? _placeAfterRemoval;
  int _removals = 0;

  /// The one zoom of the item in view; it returns to 1× on a page change.
  MediaViewerZoomController get zoom => _zoom;

  /// The zero-based place of the item in view.
  int get index => _current.value;

  /// The Toast text after a download.
  String get savedLabel =>
      widget.savedLabel ?? builtInLabelsOf(context).mediaViewerSaved;

  /// The Toast text after a copy.
  String get copiedLabel =>
      widget.copiedLabel ?? builtInLabelsOf(context).copiedLabel;

  /// The Toast text when no app opens the file.
  String get noAppLabel =>
      widget.noAppLabel ?? builtInLabelsOf(context).mediaViewerNoApp;

  /// The error Toast text of a failed action named [action].
  String actionFailedLabel(String action) =>
      widget.actionFailedLabelBuilder?.call(action) ??
      builtInLabelsOf(context).mediaViewerActionFailed(action);

  /// The error Toast text of an action named [action] that does not fit the
  /// file.
  String actionUnsupportedLabel(String action) =>
      widget.actionUnsupportedLabelBuilder?.call(action) ??
      builtInLabelsOf(context).mediaViewerActionUnsupported(action);

  /// How far the chrome reaches over the item in view, shown or hidden.
  MediaViewerChromeExtents get chromeExtents => _extents;

  /// Takes the box of the sound player on the page in view.
  MediaViewerPlayerArea get playerArea => _playerArea;

  /// Reads a tap on an item whose own gestures keep it from the page.
  void tapItem() => _chrome.tap();

  /// Shows the chrome, as a click on a clip does.
  void showChrome() => _chrome.show();

  /// Takes back the taps of a double or triple click the item used itself.
  void dropItemTap() => _chrome.doubleTapped();

  /// The text page's line for an empty file.
  String get emptyFileLabel =>
      widget.emptyFileLabel ?? builtInLabelsOf(context).mediaViewerEmptyFile;

  /// The text page's line for a text cut short.
  String get tooLongLabel =>
      widget.tooLongLabel ?? builtInLabelsOf(context).mediaViewerTooLong;

  /// The card's line for a file the viewer cannot show.
  String get cannotPreviewLabel =>
      widget.cannotPreviewLabel ??
      builtInLabelsOf(context).mediaViewerCannotPreview;

  /// The Open with name, before an action's own label.
  String get openWithLabel =>
      widget.openWithLabel ?? builtInLabelsOf(context).mediaViewerOpenWith;

  /// The Open with action the app listed first of those that take [item]; null
  /// when none does.
  MediaViewerReadyAction? openWithFor(MediaViewerItem item) {
    for (final entry in widget.actions) {
      if (entry case MediaViewerReadyEntry(:final action)
          when action.role == MediaViewerReadyRole.openWith &&
              entry.canTake(item)) {
        return action;
      }
    }
    return null;
  }

  /// Runs the viewer's ready actions and tells which are running.
  MediaViewerActionRunner get runner => _runner;

  /// The card's Retry button's name.
  String get retryLabel =>
      widget.retryLabel ?? builtInLabelsOf(context).retryLabel;

  /// The card's second line for a file that arrived and could not be opened.
  String get fileFailedLabel =>
      widget.fileFailedLabel ?? builtInLabelsOf(context).mediaViewerFileFailed;

  /// The card's line for a file whose load failed.
  String get loadFailedLabel =>
      widget.loadFailedLabel ?? builtInLabelsOf(context).mediaViewerLoadFailed;

  /// The name of the PDF page numbered [page] of [count].
  String pdfPageLabel(int page, int count) =>
      widget.pdfPageLabelBuilder?.call(page, count) ??
      builtInLabelsOf(context).mediaViewerPdfPage(page, count);

  /// Steps the pages of the item in view by 1 or -1, and what set it.
  ValueChanged<int>? _pageStepper;
  Object? _pageStepperHolder;

  /// Gives the PageUp and PageDown keys to [stepper] until [holder] drops it.
  void holdPageStepper(Object holder, ValueChanged<int> stepper) {
    _pageStepperHolder = holder;
    _pageStepper = stepper;
  }

  /// Takes the page keys back from [holder], unless another item has them.
  void dropPageStepper(Object holder) {
    if (!identical(_pageStepperHolder, holder)) return;
    _pageStepperHolder = null;
    _pageStepper = null;
  }

  /// The widest thumbnail, in device pixels.
  Size get _thumbnailBox =>
      stripPictureBox(StratumTheme.of(context).space.xl6) *
      MediaQuery.devicePixelRatioOf(context);

  /// Takes the small picture a previewer offers for [item]'s thumbnail, until
  /// the page [by] withdraws it.
  void offerThumbnail(
    MediaViewerItem item,
    MediaViewerThumbnailDraw draw, {
    required Object by,
  }) => _stripPictures.offer(item, draw, by: by);

  /// Drops the offer of [by], whose page goes; a picture made of it stays.
  void withdrawThumbnail(MediaViewerItem item, {required Object by}) =>
      _stripPictures.withdraw(item, by: by);

  void _followStrip() => _stripPictures.follow(
    isOpened: MediaViewerRoute.isOpenedOf(context),
    isStripShown: _items.length > 1,
  );

  /// Shows the item at [index] at once, with no page animation.
  @visibleForTesting
  void showItem(int index) {
    assert(
      index >= 0 && index < _items.length,
      'showItem index $index lies outside the ${_items.length} items.',
    );
    _jumpTo(index);
  }

  @override
  void initState() {
    super.initState();
    _zoom.handOff = _swipe;
    _zoom.addListener(_syncZoom);
    // A first item that does not zoom never tells the listener.
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncZoom());
    _pager.addListener(_onPagerChanged);
    _chrome.onHiddenWhileFocused = _itemFocus.requestFocus;
    _moreMenu.addListener(_holdForMenu);
    _sideButtons.onHoldChanged = _holdForSideButtons;
    HardwareKeyboard.instance.addHandler(_onKey);
    _keepAround(_current.value);
    _routeFade = MediaViewerRoute.fadeOf(context)
      ..addStatusListener(_onRouteStatus);
    _followClip();
    if (widget.startFirstClip) {
      // A start pauses the app's other players, which a build may not ask for.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_clip.value?.start());
      });
    }
  }

  @override
  void didUpdateWidget(MediaViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A clip asks the newest factory at its first play, and keeps the
    // controller it got, so an app that builds a factory each time stops none.
    final hadFactory = oldWidget.playbackFactory != null;
    if (hadFactory != (widget.playbackFactory != null)) {
      _clipKey = null;
      _followClip();
    }
    _pages.clear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pages.clear();
    _followStrip();
    _swipe.standsAlone = MediaViewerRoute.isAloneAt(context);
    _scope.traversalEdgeBehavior = _swipe.standsAlone
        ? TraversalEdgeBehavior.closedLoop
        : TraversalEdgeBehavior.parentScope;
    final isScreenReaderOn = MediaQuery.accessibleNavigationOf(context);
    _chrome.isScreenReaderOn = isScreenReaderOn;
    _sideButtons.isScreenReaderOn = isScreenReaderOn;
    final animation = StratumTheme.of(context).animation;
    final level = animation.normal;
    _pager.useMotion(
      duration: context.reducesMotion ? Duration.zero : durationOf(level),
      curve: curveOf(level),
      settleSpring: animation.pageSnap,
    );
  }

  /// Passes the platform's insets through while the chrome shows, and holds
  /// the top inset it last had while the chrome hides, since hiding the status
  /// bar drops that inset to 0 and the chrome must not move meanwhile.
  MediaQueryData _held(MediaQueryData data) {
    // A viewer that starts hidden holds the inset of its first build.
    if (_chrome.isShown || _topInset == null) {
      _topInset = data.viewPadding.top;
      return data;
    }
    return data.copyWith(
      viewPadding: data.viewPadding.copyWith(top: _topInset),
    );
  }

  @override
  void dispose() {
    _zoom
      ..removeListener(_syncZoom)
      ..dispose();
    _swipe.dispose();
    _pager
      ..removeListener(_onPagerChanged)
      ..dispose();
    _routeFade.removeStatusListener(_onRouteStatus);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _chrome.dispose();
    _sideButtons.dispose();
    _clip.value?.dispose();
    _clip.dispose();
    _controlledClip.dispose();
    _scope.dispose();
    _extents.dispose();
    _barExtents.dispose();
    _playerArea.dispose();
    _itemFocus.dispose();
    _current.dispose();
    _aimed.dispose();
    _isZoomed.dispose();
    _canZoomIn.dispose();
    _canZoomOut.dispose();
    _isDetailed.dispose();
    _isScrubbing.dispose();
    _runner.dispose();
    _stripPictures.dispose();
    _files.dispose();
    _moreMenu.dispose();
    super.dispose();
  }

  void _followClip() {
    _renewClip();
    _syncControlledClip();
  }

  void _syncControlledClip() =>
      _controlledClip.value = _isLeaving ? null : _clip.value;

  /// Gives the clip in view a playback of its own, and ends the one of the
  /// item that left; the same item at another place keeps its playback.
  void _renewClip() {
    final place = _current.value;
    final key = _items.isEmpty ? null : _pageKeys[place];
    if (key != null && key == _clipKey) return;
    _clipKey = key;
    final left = _clip.value?..playingBar.removeListener(_followBar);
    _chrome.follow(null);
    final isClip =
        key != null && _items[place].canPlayWith(widget.playbackFactory);
    _clip.value = isClip
        ? MediaViewerClipSession(
            item: _items[place],
            factoryOf: () => widget.playbackFactory,
            files: _files,
          )
        : null;
    _clip.value?.playingBar.addListener(_followBar);
    if (left == null) return;
    left.pause();
    // The page lets go of it in the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => left.dispose());
  }

  /// Ties the chrome to the bar of a video while it plays. One that stops
  /// brings the chrome back, as it does its bar, but not as the viewer closes.
  void _followBar() {
    final session = _clip.value!;
    final bar = session.playingBar.value;
    _chrome.follow(bar);
    if (bar != null) {
      _holdForMenu();
      _holdForSideButtons();
    } else if (!session.isLeaving) {
      _chrome.show();
    }
  }

  /// Keeps the bar of a clip, and so the chrome, while the More menu is open.
  void _holdForMenu() =>
      _clip.value?.barVisibility?.hold(_moreMenu, isOn: _moreMenu.isOpen);

  /// Keeps them while a mouse rests or presses on a side button.
  void _holdForSideButtons() =>
      _clip.value?.barVisibility?.hold(_sideButtons, isOn: _sideButtons.isHeld);

  /// Keeps them while [pointer] is down on the chrome.
  void _holdForPress(int pointer, {required bool isDown}) =>
      _clip.value?.barVisibility?.hold((_chrome, pointer), isOn: isDown);

  /// Brings them back at a key while the focus is in the viewer.
  bool _onKey(KeyEvent event) {
    if (_scope.hasFocus) _clip.value?.barVisibility?.noteUse();
    return false;
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status == AnimationStatus.reverse) _clip.value?.leave();
  }

  /// Removes [item] from the viewer's own list and keeps the item in view
  /// valid: the item that takes the removed one's place, else the previous
  /// one, else the viewer ends.
  ///
  /// The item the viewer heads to stays when another item goes, and a settle
  /// or scrub in flight ends on the page the removal leaves.
  void _removeItem(MediaViewerItem item) {
    final removed = _items.indexWhere((other) => identical(other, item));
    if (!mounted || removed < 0 || _isEnding) return;
    if (_items.length == 1) {
      unawaited(_end());
      return;
    }
    final shown = _aimed.value;
    final next = switch (removed.compareTo(shown)) {
      < 0 => shown - 1,
      > 0 => shown,
      _ => removed < _items.length - 1 ? removed : removed - 1,
    };
    if (removed == shown || _isLeaving) {
      _moreMenu.close();
      keepFocusFromPage();
      _zoom.reset(animate: false);
      _isDetailed.value = false;
    }
    _isScrubbing.value = false;
    setState(() {
      _pageKeys.removeAt(removed);
      _items = [..._items]..removeAt(removed);
      // The app may list one item twice.
      if (!_items.any((other) => identical(other, item))) {
        _files.release(item);
        _stripPictures.release(item);
      }
      _pages.clear();
    });
    _followStrip();
    // The place comes before the jump, whose settle would else commit a page
    // change and reset the zoom of an item that stays in view.
    _current.value = next;
    _aimed.value = next;
    _followClip();
    if (_pager.hasClients) _pager.jumpToPage(next);
    _keepAround(next);
    _announcePosition();
  }

  /// Ends the viewer after its last item was removed.
  ///
  /// On the current route it closes with the item still drawn, for the flight
  /// back to the opener. Under another route, or when a `PopScope` keeps it
  /// open, the item goes from the stage at once and only the back arrow stays;
  /// under another route the viewer then closes when that route leaves.
  Future<void> _end() async {
    _isEnding = true;
    _clip.value?.pause();
    // On a phone the open menu is a route of its own above the viewer.
    _moreMenu.close();
    final route = ModalRoute.of(context);
    final isCurrent = route?.isCurrent ?? false;
    if (isCurrent) {
      await Navigator.maybePop(context);
      if (!mounted || !route!.isActive) return;
    }
    keepFocusFromPage();
    // No item is left to tap the back arrow back.
    _chrome.show();
    _zoom.reset(animate: false);
    _isDetailed.value = false;
    _isScrubbing.value = false;
    setState(() {
      _items
        ..forEach(_files.release)
        ..forEach(_stripPictures.release);
      _items = const [];
      _pageKeys.clear();
      _pages.clear();
      _closesOnceCurrent = !isCurrent;
    });
    _followClip();
  }

  /// Whether the viewer removed [item], so no action may run on it any more; a
  /// viewer that closed keeps the items it had.
  bool _isGone(MediaViewerItem item) =>
      _isEnding || !_items.any((other) => identical(other, item));

  /// Tells a screen reader the counter's words for the item in view, the only
  /// cue it gets that a delete ended and another item took the place.
  void _announcePosition() {
    final position = _current.value + 1;
    final count = _items.length;
    setState(() {
      _removals++;
      _placeAfterRemoval =
          widget.positionLabelBuilder?.call(
            position,
            count,
            _items[_current.value],
          ) ??
          builtInLabelsOf(context).mediaPositionPhrase(position, count);
    });
  }

  /// Tells the file cache which files to keep: the item at [index] and one
  /// neighbor each side.
  void _keepAround(int index) => _files.keep([
    for (var place = index - 1; place <= index + 1; place++)
      if (place >= 0 && place < _items.length) _items[place],
  ]);

  /// Takes focus off a control of the page that is about to leave, so it
  /// stays on the item rather than dropping with the page.
  void keepFocusFromPage() {
    if (_itemFocus.hasFocus) _itemFocus.requestFocus();
  }

  /// Shows [page] on the controls, as the item the viewer heads to.
  void _aimAt(int page) {
    if (page == _aimed.value) return;
    // The menu's rows run on the item it opened for, so none outlasts it.
    _moreMenu.close();
    keepFocusFromPage();
    _aimed.value = page;
    _syncControlledClip();
  }

  /// Makes [page] the item in view, returns its zoom to 1×, and drops the
  /// full detail of the item that leaves.
  void _commit(int page) {
    if (page == _current.value || !mounted) return;
    keepFocusFromPage();
    _zoom.reset(animate: false);
    _isDetailed.value = false;
    _keepAround(page);
    _current.value = page;
    _followClip();
  }

  /// Shows the item at [index] at once, with no page animation.
  void _jumpTo(int index) {
    _pager.jumpToPage(index);
    _aimAt(index);
    _commit(index);
  }

  void _onSettled(int page) {
    _aimAt(page);
    _commit(page);
  }

  void _onPagerChanged() {
    if (!mounted) return;
    _aimAt(_pager.aimedPage);
    final isHoldingPage = _pager.isHoldingPage;
    if (_wasHoldingPage && !isHoldingPage) _commit(_pager.currentPage);
    _wasHoldingPage = isHoldingPage;
    // The clip stops as its page starts to leave, before the next one rests.
    if (_isLeaving) _clip.value?.pause();
  }

  /// Whether the viewer heads to another item than the one in view.
  bool get _isLeaving => _aimed.value != _current.value;

  /// Whether a swipe pages: a zoomed item keeps its drags until the viewer
  /// leaves it, and a mouse that selects text keeps its own.
  bool get _canSwipe => !_zoom.isSelecting && (!_zoom.isZoomed || _isLeaving);

  /// Redraws the item's actions when a zoom limit is reached or left, and
  /// shows the item's full detail once it zooms past 1×, until it leaves.
  void _syncZoom() {
    if (!mounted) return;
    if (_zoom.isZoomed) _isDetailed.value = true;
    _isZoomed.value = _zoom.isZoomed;
    _canZoomIn.value = _zoom.canZoomIn;
    _canZoomOut.value = _zoom.canZoomOut;
  }

  /// Pops the viewer through its navigator while its route is the current
  /// one, so a `PopScope` stays in charge.
  Future<void> _close() async {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      await Navigator.maybePop(context);
    }
  }

  /// Runs the ready [action] on [item], pressed at [anchor], and reports its
  /// outcome as a Toast when it ends; an item removed since runs nothing.
  ///
  /// The Toast shows through the host found now, so it still shows, and its
  /// Retry still runs, after the viewer closed. With no Toast host above the
  /// viewer the action runs and ends as ever, and only its Toast is left out; a
  /// debug build reports the missing host at the press.
  Future<void> runReady(
    MediaViewerReadyAction action,
    MediaViewerItem item,
    Rect anchor,
  ) {
    if (_isGone(item)) return Future.syncValue(null);
    final host = StratumToastHost.maybeOf(context);
    assert(host != null || _debugReportNoHost(), 'It reports, never fails.');
    Object? loadError;
    final run = MediaViewerActionRun(
      context: context,
      item: item,
      file: () async {
        try {
          return await _files.bytesOf(item);
        } on Object catch (error) {
          loadError = error;
          rethrow;
        }
      },
      anchor: anchor,
    );
    // The file cache reports a failed load, with no path in it.
    bool isReported(Object error) => identical(error, loadError);
    final labels = builtInLabelsOf(context);
    final name = readyActionName(
      action,
      labels,
      openWithLabel: widget.openWithLabel,
    );
    final successText =
        action.successText(labels) ??
        switch (action.role) {
          MediaViewerReadyRole.download => savedLabel,
          MediaViewerReadyRole.copy => copiedLabel,
          MediaViewerReadyRole.share ||
          MediaViewerReadyRole.openWith ||
          MediaViewerReadyRole.delete => null,
        };
    final failedText = actionFailedLabel(name);
    final unsupportedText = actionUnsupportedLabel(name);
    final noApp = noAppLabel;
    final retry = retryLabel;
    void report(MediaViewerActionOutcome outcome) {
      switch (outcome) {
        case MediaViewerActionCancelled():
          return;
        case MediaViewerActionDone():
          if (action.role == MediaViewerReadyRole.delete) _removeItem(item);
          if (successText != null) {
            _showToast(
              host,
              successText,
              FeedbackState.positive,
              layout: StratumToastLayout.compact,
            );
          }
        case MediaViewerActionUnsupported():
          _showToast(host, unsupportedText, FeedbackState.negative);
        case MediaViewerActionNoApp():
          _showToast(host, noApp, FeedbackState.negative);
        case MediaViewerActionFailed():
          _showToast(
            host,
            failedText,
            FeedbackState.negative,
            retryButton: StratumButton(
              label: retry,
              onPressed: () {
                if (_isGone(item)) return;
                unawaited(
                  _runner.press(
                    action,
                    run,
                    onOutcome: report,
                    isReported: isReported,
                  ),
                );
              },
            ),
          );
      }
    }

    return _runner.press(
      action,
      run,
      onOutcome: report,
      isReported: isReported,
    );
  }

  /// Reports the missing Toast host rather than throwing, so the action a
  /// debug build runs ends as it does in a release build.
  static bool _debugReportNoHost() {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: AssertionError(
          'The media viewer needs a StratumToastHost above it to show the '
          'outcome of an action. Wrap the app root in one, for example '
          'MaterialApp(builder: (context, child) => '
          'StratumToastHost(child: child!)).',
        ),
        library: 'flutter_stratum_ui',
        context: ErrorDescription('while running a media viewer action'),
      ),
    );
    return true;
  }

  /// Shows [message] through [host], with [retryButton] when set; an empty
  /// message, no host, or a host gone from the tree shows nothing.
  static void _showToast(
    StratumToastHostState? host,
    String message,
    FeedbackState kind, {
    StratumToastLayout layout = StratumToastLayout.inline,
    StratumButton? retryButton,
  }) {
    if (host == null || message.isEmpty || !host.mounted) return;
    host.show(
      StratumToastRequest(
        message: message,
        kind: kind,
        accent: StratumFeedbackAccent.light,
        layout: layout,
        // A phone shows the medium step whatever the theme's default is.
        size: switch (host.context.windowSize) {
          WindowSize.watch || WindowSize.mobile => WidgetSize.medium,
          _ => null,
        },
        primaryButton: retryButton,
      ),
    );
  }

  void _pageBy(int step) => _moveTo(_pager.aimedPage + step);

  /// Pages once for a turn of a mouse wheel, as a side button does; false when
  /// no item lies that way.
  bool _onWheelStep(int step) {
    if (!_canPageBy(step)) return false;
    _pageBy(step);
    return true;
  }

  bool _canPageBy(int step) {
    final target = _pager.aimedPage + step;
    final isKept = _zoom.isZoomed && !_isLeaving;
    return !isKept && target >= 0 && target < _items.length;
  }

  /// Moves to [page]; a move still in flight lands at once first, so the
  /// pages keep up with a held key or quick presses.
  void _moveTo(int page) {
    final landing = _pager.movingTo;
    if (landing != null) _pager.jumpToPage(landing);
    unawaited(_pager.moveTo(page));
  }

  @override
  Widget build(BuildContext context) {
    final label =
        widget.semanticLabel ?? builtInLabelsOf(context).mediaViewerLabel;
    // Esc sits above the focus scope so it also reaches a scope node that
    // holds focus itself, and it asks the route to pop through the
    // navigator, so a `PopScope` stays in charge. The arrow keys page here
    // too: a zoomed item's pan action sits below and takes them first.
    final stage = ScrollKeyLayer(
      child: Semantics(
        scopesRoute: _swipe.standsAlone,
        namesRoute: _swipe.standsAlone,
        explicitChildNodes: true,
        label: label,
        child: Shortcuts(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
            SingleActivator(LogicalKeyboardKey.arrowLeft): _PageIntent(
              isRight: false,
            ),
            SingleActivator(LogicalKeyboardKey.arrowRight): _PageIntent(
              isRight: true,
            ),
            SingleActivator(LogicalKeyboardKey.pageUp): _StepIntent(-1),
            SingleActivator(LogicalKeyboardKey.pageDown): _StepIntent(1),
          },
          child: Actions(
            actions: {
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) {
                  unawaited(_close());
                  return null;
                },
              ),
              _PageIntent: _PageAction(
                isRtl: Directionality.of(context) == TextDirection.rtl,
                canPageBy: _canPageBy,
                pageBy: _pageBy,
              ),
              _StepIntent: _StepAction(() => _pageStepper),
            },
            child: MediaViewerClipKeys(
              clip: _controlledClip,
              nameOf: _nameInView,
              labels: widget.playerLabels,
              child: MediaViewerZoomKeys(
                controller: _zoom,
                child: MediaViewerMenuKeys(
                  child: MediaViewerStatusBar(
                    visibility: _chrome,
                    child: FocusTraversalGroup(
                      policy: OrderedTraversalPolicy(),
                      child: FocusScope(
                        node: _scope,
                        autofocus: _swipe.standsAlone,
                        child: _pointerWatch(
                          child: MediaViewerDismiss(
                            // An item that scrolls closes only from its start.
                            isEnabled: () =>
                                _swipe.standsAlone &&
                                !_swipe.isHeld &&
                                !_zoom.isZoomed &&
                                !_zoom.isSelecting &&
                                !_zoom.canScrollBy(-1),
                            onMouseTaken: _swipe.takePress,
                            onClose: _close,
                            stageBuilder: (stage) => MediaViewerSwipeArea(
                              swipe: _swipe,
                              child: stage,
                            ),
                            overlay: StackLayout(
                              fit: StackFit.expand,
                              children: [
                                _clipControls(),
                                Listener(
                                  onPointerDown: (event) => _holdForPress(
                                    event.pointer,
                                    isDown: true,
                                  ),
                                  onPointerUp: (event) => _holdForPress(
                                    event.pointer,
                                    isDown: false,
                                  ),
                                  onPointerCancel: (event) => _holdForPress(
                                    event.pointer,
                                    isDown: false,
                                  ),
                                  child: MediaViewerChromeFade(
                                    visibility: _chrome,
                                    onEnd: () =>
                                        _areasKey.currentState?.onFadeEnd(),
                                    child: ListenableBuilder(
                                      listenable: _chrome,
                                      builder: (context, child) => MediaQuery(
                                        data: _held(MediaQuery.of(context)),
                                        child: child!,
                                      ),
                                      child: StackLayout(
                                        fit: StackFit.expand,
                                        children: _controls(
                                          MediaQuery.viewPaddingOf(context)
                                              .copyWith(top: 0),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            // The page's buttons take their Tab stops between
                            // the top bar and the side buttons.
                            child: FocusTraversalOrder(
                              order: const NumericFocusOrder(_pageOrder),
                              child: FocusTraversalGroup(
                                child: Focus(
                                  focusNode: _itemFocus,
                                  child: Listener(
                                    onPointerDown: (event) =>
                                        _chrome.pointerDown(
                                          event.pointer,
                                          event.position,
                                        ),
                                    onPointerMove: (event) =>
                                        _chrome.pointerMoved(
                                          event.pointer,
                                          event.position,
                                        ),
                                    onPointerUp: (event) =>
                                        _chrome.pointerReleased(event.pointer),
                                    onPointerCancel: (event) =>
                                        _chrome.pointerReleased(event.pointer),
                                    child: _pagerView(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return MediaViewerPageAreas(
      key: _areasKey,
      visibility: _chrome,
      extents: _extents,
      barExtents: _barExtents,
      playerArea: _playerArea,
      child: stage,
    );
  }

  /// What a screen reader reads the item in view as.
  String _nameInView() => mediaViewerItemName(
    builtInLabelsOf(context),
    _items[_current.value],
    position: _current.value + 1,
    count: _items.length,
    positionLabelBuilder: widget.positionLabelBuilder,
  );

  /// Hears the mouse that moves over the viewer or leaves it, which shows or
  /// hides the side buttons, and the bar of a clip with the chrome; a press of
  /// a finger or a stylus hides the side buttons.
  Widget _pointerWatch({required Widget child}) => MouseRegion(
    onHover: (event) {
      _sideButtons.pointerUsed(event.kind);
      if (event.kind == PointerDeviceKind.mouse) {
        _clip.value?.barVisibility?.noteUse();
      }
    },
    onExit: (event) {
      // One that leaves with a button down is in a drag.
      if (event.buttons != 0) return;
      _sideButtons.pointerLeft();
      if (event.kind == PointerDeviceKind.mouse) {
        _clip.value?.barVisibility?.leave();
      }
    },
    // The players' buttons take presses beside their boxes.
    child: Listener(
      onPointerDown: (event) => _sideButtons.pointerUsed(event.kind),
      child: HitOnlyRegion(child: child),
    ),
  );

  /// The pages, which a screen reader scrolls one at a time, as no scroll of
  /// the pager's own does.
  Widget _pagerView(BuildContext context) {
    final next = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    VoidCallback? scrollBy(int step) =>
        _canPageBy(step) ? () => _pageBy(step) : null;
    return ListenableBuilder(
      listenable: Listenable.merge([_aimed, _current, _isZoomed]),
      builder: (context, pager) => Semantics(
        onScrollLeft: scrollBy(next),
        onScrollRight: scrollBy(-next),
        // A key pressed now is for the item the controls name, so the page that
        // leaves gets none.
        child: ExcludeFocus(excluding: _isLeaving, child: pager!),
      ),
      child: MediaViewerPager(
        controller: _pager,
        itemCount: _items.length,
        onSettled: _onSettled,
        itemBuilder: _page,
        indexOfPageKey: _pageKeys.indexOf,
      ),
    );
  }

  Widget _page(BuildContext context, int index) => _pages[index] ??= _PageSlot(
    key: _pageKeys[index],
    index: index,
    current: _current,
    looks: _isDetailed,
    scrubbing: _isScrubbing,
    builder: (context, isCurrent, scrub) => MediaViewerPageGap(
      controller: _pager,
      index: index,
      child: MediaViewerPage(
        item: _items[index],
        position: index + 1,
        count: _items.length,
        zoom: isCurrent ? _zoom : null,
        handOff: _swipe,
        isDetailed: isCurrent && _isDetailed.value,
        isScrubbing: scrub == _Scrub.scrubbing,
        wasScrubbed: scrub != _Scrub.none,
        onTap: _chrome.tap,
        onDoubleTap: _chrome.doubleTapped,
        customActions: isCurrent ? () => _itemActions(context) : null,
        customActionsChanged: _zoomLimits,
        videoBadgeLabel: widget.videoBadgeLabel,
        positionLabelBuilder: widget.positionLabelBuilder,
        canPlay: _items[index].canPlayWith(widget.playbackFactory),
        session: isCurrent ? _clip.value : null,
        playerLabels: widget.playerLabels,
        files: _files,
        cannotPreviewLabel: cannotPreviewLabel,
        retryLabel: retryLabel,
        fileFailedLabel: fileFailedLabel,
        loadFailedLabel: loadFailedLabel,
      ),
    ),
  );

  /// The screen-reader actions of the item in view: each one the chrome's
  /// button of the same name, absent where that button is disabled or gone.
  Map<CustomSemanticsAction, VoidCallback> _itemActions(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final index = _current.value;
    return {
      if (index < _items.length - 1)
        CustomSemanticsAction(
          label: widget.nextLabel ?? labels.nextLabel,
        ): () =>
            _pageBy(1),
      if (index > 0)
        CustomSemanticsAction(
          label: widget.previousLabel ?? labels.previousLabel,
        ): () =>
            _pageBy(-1),
      if (_canZoomIn.value)
        CustomSemanticsAction(label: widget.zoomInLabel ?? labels.zoomInLabel):
            _zoom.zoomIn,
      if (_canZoomOut.value)
        CustomSemanticsAction(
          label: widget.zoomOutLabel ?? labels.zoomOutLabel,
        ): _zoom.zoomOut,
      CustomSemanticsAction(label: labels.closeButtonLabel): () =>
          unawaited(_close()),
    };
  }

  /// One chrome part, keyed by its Tab [order] so a part that comes or goes
  /// never hands its state to another.
  Widget _part(double order, Widget child) => MediaViewerChromePart(
    key: ValueKey(order),
    visibility: _chrome,
    order: order,
    child: MediaViewerLeavingFocus(
      onLeave: _itemFocus.requestFocus,
      child: child,
    ),
  );

  /// The bar of the video in view, in the page's place of the Tab order.
  Widget _clipControls() => ValueListenableBuilder<MediaViewerClipSession?>(
    valueListenable: _controlledClip,
    builder: (context, session, _) => session == null
        ? _noClipControls()
        : ListenableBuilder(
            key: ObjectKey(session),
            listenable: session,
            builder: (context, _) => session.showsBar && !session.isTooLarge
                ? MediaViewerClipControls(
                    session: session,
                    chrome: _chrome,
                    extents: _extents,
                    barExtents: _barExtents,
                    hasSideButtons: _items.length > 1,
                    labels: widget.playerLabels,
                    partBuilder: (bar) => MediaViewerChromePart(
                      visibility: _chrome,
                      order: _pageOrder,
                      child: MediaViewerLeavingFocus(
                        // Where the badge comes back it takes the focus itself.
                        onLeave: () {
                          if (session != _controlledClip.value) {
                            _itemFocus.requestFocus();
                          }
                        },
                        child: bar,
                      ),
                    ),
                  )
                : _noClipControls(),
          ),
  );

  /// Stands where no bar does, and reports that it takes no room.
  Widget _noClipControls() => Center(
    child: MediaViewerChromeExtent(
      extents: _barExtents,
      isTop: false,
      child: const SizedBox.shrink(),
    ),
  );

  /// The controls inside the notch and bar [insets], each band reaching its
  /// screen edge: the top bar, the caption above the strip, and, with 2 or
  /// more items, the strip, and over them the side buttons, which center on
  /// the whole height as the picture does.
  List<Widget> _controls(EdgeInsets insets) {
    final hasMany = _items.length > 1;
    final sides = EdgeInsets.only(left: insets.left, right: insets.right);
    return [
      Align(
        alignment: Alignment.topCenter,
        child: MediaViewerChromeExtent(
          extents: _extents,
          isTop: true,
          child: MediaViewerChromeSlide(
            visibility: _chrome,
            isTop: true,
            child: _part(
              _topOrder,
              ColumnLayout(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MediaViewerChromeExtent(
                    extents: _barExtents,
                    isTop: true,
                    child: MediaViewerBand(
                      child: Padding(
                        padding: sides,
                        child: MediaViewerTopBar(
                          items: _items,
                          index: _aimed,
                          actions: widget.actions,
                          zoom: _zoom,
                          canZoomIn: _canZoomIn,
                          canZoomOut: _canZoomOut,
                          onClose: _close,
                          runner: _runner,
                          onReadyPressed: (action, item, anchor) =>
                              unawaited(runReady(action, item, anchor)),
                          onFocusLeaving: _itemFocus.requestFocus,
                          moreMenu: _moreMenu,
                          openWithLabel: widget.openWithLabel,
                          zoomInLabel: widget.zoomInLabel,
                          zoomOutLabel: widget.zoomOutLabel,
                          moreLabel: widget.moreLabel,
                        ),
                      ),
                    ),
                  ),
                  if (hasMany)
                    Padding(
                      padding: sides,
                      child: MediaViewerCounter(
                        items: _items,
                        index: _aimed,
                        positionLabelBuilder: widget.positionLabelBuilder,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: MediaViewerChromeExtent(
          extents: _extents,
          isTop: false,
          child: ValueListenableBuilder<int>(
            valueListenable: _aimed,
            child: hasMany
                ? _part(
                    _stripOrder,
                    MediaViewerStrip(
                      items: _items,
                      index: _aimed,
                      pager: _pager,
                      pictures: _stripPictures,
                      positionLabelBuilder: widget.positionLabelBuilder,
                      onPicked: _moveTo,
                      onScrubbed: _jumpTo,
                      onScrubbingChanged: (value) => _isScrubbing.value = value,
                    ),
                  )
                : null,
            builder: (context, index, strip) {
              final caption = _items.isEmpty ? null : _items[index].caption;
              final hasCaption = caption != null && caption.isNotEmpty;
              if (!hasCaption && strip == null) return const SizedBox.shrink();
              return MediaViewerChromeSlide(
                visibility: _chrome,
                isTop: false,
                child: MediaViewerBand(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: strip == null ? 0 : insets.bottom,
                    ),
                    child: ColumnLayout(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (hasCaption)
                          _part(
                            _captionOrder,
                            Padding(
                              padding: sides,
                              child: MediaViewerCaption(
                                text: caption,
                                bottomInset: strip == null ? insets.bottom : 0,
                              ),
                            ),
                          ),
                        ?strip,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      // After both bands, so a button a short window puts over one stays whole.
      if (hasMany)
        Padding(
          padding: sides,
          child: _part(
            _sideOrder,
            MediaViewerSideButtons(
              visibility: _sideButtons,
              index: _aimed,
              count: _items.length,
              previousLabel: widget.previousLabel,
              nextLabel: widget.nextLabel,
              onPrevious: () => _pageBy(-1),
              onNext: () => _pageBy(1),
            ),
          ),
        ),
      if (_placeAfterRemoval case final words? when _items.isNotEmpty)
        MediaViewerAnnouncement(words, key: ValueKey('removal $_removals')),
      if (_closesOnceCurrent) _OnceCurrent(onCurrent: _close),
    ];
  }
}

/// Calls [onCurrent] once, after the frame in which the route around it is the
/// current one.
class _OnceCurrent extends StatefulWidget {
  const new({required this.onCurrent});

  final VoidCallback onCurrent;

  @override
  State<_OnceCurrent> createState() => _OnceCurrentState();
}

class _OnceCurrentState extends State<_OnceCurrent> {
  bool _isDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isDone || !(ModalRoute.isCurrentOf(context) ?? false)) return;
    _isDone = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onCurrent();
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// How the strip's scrub relates to a page.
enum _Scrub {
  /// The page was built before any scrub, or with the strip at rest.
  none,

  /// The strip scrubs and built the page, so it draws a thumbnail until that
  /// scrub rests.
  scrubbing,

  /// The strip scrubbed to the page and has rested since.
  scrubbed,
}

/// A page that rebuilds only when it becomes or stops being the item in
/// view, while current when [looks] notifies, and, when built while the strip
/// scrubs, when the scrub ends.
class _PageSlot extends StatefulWidget {
  const new({
    super.key,
    required this.index,
    required this.current,
    required this.looks,
    required this.scrubbing,
    required this.builder,
  });

  final int index;
  final ValueListenable<int> current;
  final Listenable looks;
  final ValueListenable<bool> scrubbing;

  /// Builds the page, told whether it is the current one and whether the
  /// strip scrubbed to it.
  final Widget Function(BuildContext context, bool isCurrent, _Scrub scrub)
  builder;

  @override
  State<_PageSlot> createState() => _PageSlotState();
}

class _PageSlotState extends State<_PageSlot> {
  late bool _isCurrent = _isCurrentNow;
  late final bool _wasBuiltScrubbing = widget.scrubbing.value;
  bool _hasRested = false;

  bool get _isCurrentNow => widget.current.value == widget.index;

  @override
  void initState() {
    super.initState();
    widget.current.addListener(_onCurrent);
    widget.looks.addListener(_onLooks);
    widget.scrubbing.addListener(_onScrubbing);
  }

  @override
  void didUpdateWidget(_PageSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.current.removeListener(_onCurrent);
    oldWidget.looks.removeListener(_onLooks);
    oldWidget.scrubbing.removeListener(_onScrubbing);
    widget.current.addListener(_onCurrent);
    widget.looks.addListener(_onLooks);
    widget.scrubbing.addListener(_onScrubbing);
    _isCurrent = _isCurrentNow;
  }

  @override
  void dispose() {
    widget.current.removeListener(_onCurrent);
    widget.looks.removeListener(_onLooks);
    widget.scrubbing.removeListener(_onScrubbing);
    super.dispose();
  }

  /// Ends the page's own scrub once; a later scrub leaves the page as it is.
  void _onScrubbing() {
    if (!_wasBuiltScrubbing || _hasRested || widget.scrubbing.value) return;
    setState(() => _hasRested = true);
  }

  void _onCurrent() {
    if (_isCurrentNow == _isCurrent) return;
    setState(() => _isCurrent = _isCurrentNow);
  }

  void _onLooks() {
    if (_isCurrent) setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _isCurrent,
    !_wasBuiltScrubbing
        ? _Scrub.none
        : _hasRested
        ? _Scrub.scrubbed
        : _Scrub.scrubbing,
  );
}

/// The viewer's Tab order: the top bar, the page's own controls, the side
/// buttons, the caption, then the strip.
const double _topOrder = 0;
const double _pageOrder = 1;
const double _sideOrder = 2;
const double _captionOrder = 3;
const double _stripOrder = 4;

/// A step to the item on the arrow key's side of the screen.
class _PageIntent extends Intent {
  const new({required this.isRight});

  final bool isRight;
}

/// A step to the next (1) or previous (-1) page of an item that has pages.
class _StepIntent extends Intent {
  const new(this.step);

  final int step;
}

/// Steps the pages of the item in view; with none, the key bubbles on.
class _StepAction extends Action<_StepIntent> {
  new(this.stepper);

  final ValueGetter<ValueChanged<int>?> stepper;

  @override
  bool isEnabled(_StepIntent intent) => stepper() != null;

  @override
  Object? invoke(_StepIntent intent) {
    stepper()?.call(intent.step);
    return null;
  }
}

/// Pages only an item at 1× with a neighbor that way, so any other press
/// bubbles on.
class _PageAction extends Action<_PageIntent> {
  new({required this.isRtl, required this.canPageBy, required this.pageBy});

  final bool isRtl;
  final bool Function(int step) canPageBy;
  final void Function(int step) pageBy;

  int _step(_PageIntent intent) => intent.isRight != isRtl ? 1 : -1;

  @override
  bool isEnabled(_PageIntent intent) => canPageBy(_step(intent));

  @override
  Object? invoke(_PageIntent intent) {
    pageBy(_step(intent));
    return null;
  }
}
