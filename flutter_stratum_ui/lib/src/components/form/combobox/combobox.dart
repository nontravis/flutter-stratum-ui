import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/combobox/stratum_combobox_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart'
    show StratumFocusBorder, focusBorderOutsideReach;
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart'
    show menuMinWidth;
import 'package:flutter_stratum_ui/src/components/control/menu/menu_presentation.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_surface.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox_hug.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_caret.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_cursor_region.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_lead.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart';
import 'package:flutter_stratum_ui/src/components/form/common/lead_clip.dart';
import 'package:flutter_stratum_ui/src/components/form/common/select_tooltip_editor.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart'
    show StratumColorTokens;

part 'combobox_sheet.dart';

String _defaultString(Object option) => option.toString();

/// A field where the user types to filter a list of options and picks one, or
/// keeps a value the list lacks, such as a country or a city.
///
/// The Developer builds the list: [optionsBuilder] gets the typed text and
/// returns the matching options now or later, and the field shows its spinner
/// while a later answer is pending. It runs once per change of the text, and a
/// slower answer to an older text never replaces the answer to a newer one. A
/// builder that throws or returns a failing future is reported through
/// [FlutterError.reportError] and leaves the list closed; telling the user
/// stays the Developer's job, through [errorText]. The list shows one radio
/// Menu row per option from [displayStringForOption], and one "no results" row
/// when nothing matches typed text. Picking a row fills the field with its
/// text, calls [onSelected] once, and closes the list; text the list lacks
/// stays in the field and picks nothing, so the Developer checks it and reports
/// the result through [errorText].
///
/// The Developer holds the pick, as with a slider: the field shows [value]
/// whenever it changes and after each pick, and a change to any value, null
/// included, wins over the text the user typed; only a null the parent sets in
/// the same frame as the typing, in its [onChanged], leaves that text alone.
/// Text the user typed after a pick stays while the user edits it. A non-null
/// [onCleared] shows a clear button while the field holds text. The field sits
/// in a [StratumFieldFrame], which draws the [label] and one status message
/// or the [helperText]; the field draws its own focus ring on the input box,
/// squared at the arrow button.
///
/// The border paints 1 px outside the box, except a shaded box at rest or
/// disabled, so give a clipping parent, such as a list row or a table cell,
/// 1 px of room on each side.
///
/// ## Use when
///
/// - The list is long, such as countries or cities, and typing finds a value
///   faster than scrolling
///
/// ## Don't use when
///
/// - The list is short and the user only picks one value: use a dropdown
/// - The picked values must stay visible as removable tags
/// - No predefined options exist: use a text field
///
/// ## Accessibility
///
/// - A screen reader reads a text field with its [label], its text, and
///   whether the list is open; the helper text or status message is its hint
/// - A screen reader hears the number of matching options when the list
///   changes, "no results" when none match, and that options are loading
/// - Tab reaches the field and shows the focus ring; the arrow button takes no
///   Tab stop. Down Arrow or Alt+Down opens the list, Up Arrow opens it on
///   the last row, Up and Down Arrow move the highlighted row while focus
///   stays in the field, Enter picks it and keeps focus, and Esc or Alt+Up
///   closes the list and keeps the text
/// - The highlighted row draws a ring beside its tint, and the picked row
///   shows a radio dot and reads as selected
/// - The small clear button draws a 24 x 24 px frame, which is also its hit box
/// - A disabled field takes no focus and no pointer input
/// - Below the tablet window size the list opens in a sheet whose top holds a
///   text field that shares the field's text; the same keys work there, Esc or
///   Alt+Up closes the sheet and keeps the text, and focus returns to the
///   field
/// - There the field itself is read-only, so it never raises the soft
///   keyboard: a tap, Enter, Down Arrow, Backspace, or a typed character opens
///   the sheet, and the character or deletion lands in the sheet's text field
/// - Tab and Shift+Tab in the sheet move focus between its text field and its
///   drag handle and never close it or reach the page behind; the rows take
///   no Tab stop, so the arrow keys move the highlight while focus stays in
///   the field
/// - Ring, fill, status color, and list fade changes jump when motion is
///   reduced
class StratumCombobox<T extends Object> extends StratumStatefulWidget {
  const new({
    super.key,
    required this.optionsBuilder,
    this.displayStringForOption = _defaultString,
    this.value,
    this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    this.placeholder,
    this.label,
    this.helperText,
    this.errorText,
    this.warningText,
    this.successText,
    this.selectionActionsBuilder,
    this.contextMenuBuilder,
    this.menuStyle,
    this.useRootNavigator = true,
    this.style = StratumFieldStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onSelected,
    this.onChanged,
    this.onCleared,
  }) : assert(
         customHeight == null || customHeight >= minFieldHeight,
         'customHeight must be at least $minFieldHeight.',
       );

  /// The options that match the typed text, now or later; the empty text
  /// comes too, so return nothing for it to keep the list closed until the
  /// user types.
  final FutureOr<Iterable<T>> Function(String query) optionsBuilder;

  /// The text of [option] in the list and, once picked, in the field.
  final String Function(T option) displayStringForOption;

  /// The option the field holds; the field shows its text when this changes,
  /// and puts it back after a pick the parent did not take. A change to null
  /// empties the field; a null that stays null leaves the text alone.
  final T? value;

  /// Called with the option the user picks, once per pick.
  final ValueChanged<T>? onSelected;

  /// Called with the whole text each time the user types.
  final ValueChanged<String>? onChanged;

  /// Called after the clear button empties the field; non-null shows the
  /// button while the field holds text.
  final VoidCallback? onCleared;

  /// An icon content drawn at the start of the box as a decorative Icon; a
  /// screen reader skips it, and it takes no focus, hover, or tap.
  final StratumIconContent? lead;

  /// How the [lead] draws its box: no fill, a brand tint, or a solid fill.
  final StratumIconStyle leadStyle;

  /// A description of the expected input, shown while the text is empty;
  /// write it as a noun phrase such as "Search countries", never the label.
  final String? placeholder;

  /// The name shown above the box and read as the field's name; null shows
  /// none.
  final String? label;

  /// The hint shown below the box until a status message replaces it.
  final String? helperText;

  /// The error message; the most severe of the three messages is the one
  /// shown.
  final String? errorText;

  /// The warning message.
  final String? warningText;

  /// The success message.
  final String? successText;

  /// Rewrites the actions of the select tooltip after the app-wide callback;
  /// null opens them as they are.
  final SelectTooltipActionsBuilder? selectionActionsBuilder;

  /// Builds the whole toolbar over a selection; null opens the select
  /// tooltip.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// How the list sits in a sheet below the tablet window size; null takes the
  /// window's default, a bottom sheet. From tablet up the list stays beside
  /// the field and this has no effect.
  final StratumMenuStyle? menuStyle;

  /// Whether the sheet opens on the root navigator, the default, or on the
  /// nearest one when false.
  final bool useRootNavigator;

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

  @override
  bool get dimsWhenDisabled => false;

  @override
  State<StratumCombobox<T>> createState() => _StratumComboboxState<T>();
}

/// One row of the list: an option, or the single no-results row.
@immutable
class _Row<T extends Object> {
  const new option(T this.option);

  const new none() : option = null;

  final T? option;

  @override
  bool operator ==(Object other) => other is _Row<T> && other.option == option;

  @override
  int get hashCode => option.hashCode;
}

/// A text controller that can tell its listeners to read the text again.
class _ComboboxController extends TextEditingController {
  /// Starts with the caret at the end of [text], so a focus gain places no
  /// new selection.
  new({String text = ''})
    : super.fromValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );

  /// Tells every listener to read the text again, with no change to it.
  void nudge() => notifyListeners();
}

/// Opens the list, with the first row highlighted.
class _OpenListIntent extends Intent {
  const new();
}

/// Opens the list with the last row highlighted.
class _OpenListLastIntent extends Intent {
  const new();
}

/// Closes the list and keeps the text.
class _CloseListIntent extends Intent {
  const new();
}

/// Hands a dismiss to [onInvoke] always, so it reaches the scopes above the
/// list when the list is closed; the key counts as handled only while
/// [isOpen] holds, and is left to the input method while [isComposing] holds.
class _DismissAction extends Action<DismissIntent> {
  new({
    required this.onInvoke,
    required this.isOpen,
    required this.isComposing,
  });

  final VoidCallback onInvoke;
  final bool Function() isOpen;
  final bool Function() isComposing;

  @override
  bool isEnabled(DismissIntent intent) => !isComposing();

  @override
  bool consumesKey(DismissIntent intent) => isOpen();

  @override
  Object? invoke(DismissIntent intent) {
    onInvoke();
    return null;
  }
}

/// Runs [onInvoke] while [isEnabledCallback] holds, and lets the key pass on
/// while it does not, so the list's own keys take it.
class _GatedAction<I extends Intent> extends Action<I> {
  new({required this.onInvoke, required this.isEnabledCallback});

  final VoidCallback onInvoke;
  final bool Function() isEnabledCallback;

  @override
  bool isEnabled(I intent) => isEnabledCallback();

  @override
  bool consumesKey(I intent) => isEnabled(intent);

  @override
  Object? invoke(I intent) {
    onInvoke();
    return null;
  }
}

class _StratumComboboxState<T extends Object> extends State<StratumCombobox<T>>
    with TouchSelectionHandles<StratumCombobox<T>> {
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The box the field is as wide as when no width is forced on it.
  final ComboboxBoxRef _boxRef = ComboboxBoxRef();

  late final _ComboboxController _controller = _ComboboxController(
    text: _textOf(widget.value),
  );

  @override
  TextEditingController get selectionController => _controller;

  @override
  bool get isSelectionReadOnly => false;

  @override
  bool get isSelectionDisabled =>
      widget.disabled || StratumDisabledScope.of(context);

  final FocusNode _focusNode = FocusNode();

  /// Whether the field draws its own disabled look in [context]: it is
  /// disabled and no disabled component above already fades it.
  bool _isDimmed(BuildContext context) =>
      StratumDisabledScope.of(context) && !StratumDisabled.fadesOf(context);

  /// [child] at the theme's disabled opacity while [_isDimmed].
  Widget _fadeWhenDisabled(
    BuildContext context,
    StratumTheme theme,
    Widget child,
  ) => _isDimmed(context)
      ? Opacity(opacity: theme.data.opacity.disabled, child: child)
      : child;

  /// Whether the list shows now.
  final ValueNotifier<bool> _isOpen = ValueNotifier(false);

  /// Draws the list in an overlay of its own, so it can fade out after the
  /// list's own overlay removes it; used unless motion is reduced.
  final OverlayPortalController _popup = OverlayPortalController();

  /// What the list's own overlay last asked this one to draw.
  final ValueNotifier<_PopupData<T>?> _popupData = ValueNotifier(null);

  /// Whether an answer to [StratumCombobox.optionsBuilder] is pending.
  bool _isLoading = false;

  /// The number of the newest question put to the Developer; an answer to
  /// any other question is stale, even one to the same text.
  int _call = 0;

  /// The text of the newest question and its answer, so a notification that
  /// leaves the text alone, such as a caret move, asks nothing again.
  String? _askedText;
  FutureOr<Iterable<_Row<T>>>? _answer;

  /// The options of the newest answer that arrived, and the text they answer.
  List<T> _current = const [];
  String _currentQuery = '';

  /// Whether the user typed since the last frame, so a null value the
  /// parent sets in the reply to that typing keeps the text.
  bool _isTypedThisFrame = false;

  /// Whether the list has been asked for options yet, so an opening key
  /// must ask first.
  bool _isPrimed = false;

  /// Whether the text holds what the user typed since the last pick or change
  /// of the value; a rebuild leaves it alone.
  bool _isEditing = false;

  /// The option the user picked, while the parent passes no value.
  T? _picked;

  /// Whether the screen reader heard that options are loading, since the
  /// last answer; a run of questions before an answer announces it once.
  bool _isLoadingAnnounced = false;

  /// The options the screen reader last heard about, or null once the list
  /// closed or nothing was spoken.
  List<T>? _announced;

  bool _isSyncScheduled = false;

  /// Whether the text changed from outside since the user last typed, opened
  /// the list, or focused the field, so the options that answer that change
  /// stay closed.
  bool _isOpenSuppressed = false;

  /// Whether a sheet just closed and gave focus back to the field, so the list
  /// the focus brings up beside the field, in a window widened since the
  /// sheet opened, stays closed.
  bool _isSheetReturn = false;

  /// The open list's sheet, null while the list shows beside the field; it
  /// stays set from the push until the route completes.
  _ListSheet? _sheet;

  /// Whether the next opening highlights the last row, as the Up key asks.
  bool _isLastRowRequested = false;

  /// Whether the sheet's pick is writing the text, so the field's own list,
  /// which hears that write, asks the Developer for nothing and keeps the
  /// options it had, as a pick in its own list leaves them.
  bool _isPickingInSheet = false;

  /// Whether the answer held is the empty one a pick leaves, which keeps the
  /// field's list closed and is no answer to show in a sheet.
  bool _isPickCached = false;

  /// Whether a rebuild of the sheet waits for the end of this frame.
  bool _isSheetRebuildScheduled = false;

  String _textOf(T? option) =>
      option == null ? '' : widget.displayStringForOption(option);

  /// Whether two values read as one option; an option type with no value
  /// equality still matches itself by what the field shows for it.
  static bool _isSameOption<T extends Object>(
    T? a,
    String Function(T) displayOfA,
    T? b,
    String Function(T) displayOfB,
  ) {
    if (a == null || b == null) return a == b;
    return displayOfA(a) == displayOfB(b);
  }

  String _displayOf(_Row<T> row) {
    final option = row.option;
    return option == null
        ? _controller.text
        : widget.displayStringForOption(option);
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_markPrimed);
    _focusNode.addListener(_closeOnBlur);
  }

  @override
  void didUpdateWidget(StratumCombobox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isSameOption(
      widget.value,
      widget.displayStringForOption,
      oldWidget.value,
      oldWidget.displayStringForOption,
    )) {
      _picked = null;
      if (widget.value != null || !_isTypedThisFrame) _isEditing = false;
    }
    if (!_isEditing) _syncAfterFrame();
  }

  @override
  void dispose() {
    _controller.removeListener(_markPrimed);
    _focusNode
      ..removeListener(_closeOnBlur)
      ..dispose();
    final sheet = _sheet;
    if (sheet == null || sheet.isGone) {
      _disposeShared();
    } else {
      // The sheet's text field and rows still read what they share with the
      // field until the sheet's last frame, so they go with the sheet.
      sheet
        ..onGone = _disposeShared
        ..closeAfterFrame();
    }
    super.dispose();
  }

  /// Disposes what the field shares with its sheet.
  void _disposeShared() {
    _controller.dispose();
    _isOpen.dispose();
    _popupData.dispose();
  }

  void _markPrimed() => _isPrimed = true;

  void _closeOnBlur() {
    if (_focusNode.hasFocus) {
      _isOpenSuppressed = false;
      return;
    }
    _isSheetReturn = false;
    // The sheet takes focus, and the list stays open in it.
    if (_isOpen.value && _sheet == null) _isOpen.value = false;
  }

  /// Records whether the list shows, after the frame that built or removed
  /// it, since a listener of the notifier rebuilds and this runs while the
  /// tree builds or closes. A list that opens below the tablet window size
  /// opens in a sheet, which then owns whether the list shows.
  void _reportOpen(bool isOpen) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _sheet != null) return;
      if (!isOpen) _announced = null;
      if (_isOpen.value == isOpen) return;
      // Below the tablet window size the field's own list never opens: a tap
      // or a key pushes the sheet itself.
      if (isOpen && (_isOpenSuppressed || _showsInSheet || _isSheetReturn)) {
        _isSheetReturn = false;
        return _dismissOptions();
      }
      _isOpen.value = isOpen;
      if (!isOpen) return;
      if (!_popup.isShowing) _popup.show();
      _isLastRowRequested = false;
      _announceResults();
    });
  }

  /// Whether the list opens in a sheet: the window is narrower than a tablet.
  bool get _showsInSheet =>
      !showsMenuAnchored(context.windowSize, isAtPoint: false);

  /// Closes the field's own list at once, so a sheet that takes over is the
  /// only list showing.
  void _closeAnchoredList() {
    final wasOpen = _isOpen.value;
    _isOpen.value = false;
    if (_popup.isShowing) _popup.hide();
    if (wasOpen) _dismissOptions();
  }

  /// Shows the list in a sheet that holds a text field over the rows.
  void _openSheet() {
    if (_sheet != null) return;
    _closeAnchoredList();
    final sheet = _ListSheet(highlightsLast: _isLastRowRequested);
    // The first frame draws the rows the answer to the text holds; a pick
    // leaves no answer to show, so ask again for the picked text.
    if (_isPickCached) _askedText = null;
    unawaited(Future.value(_optionsOf(_controller.value)));
    final label = widget.label;
    final shown = showMenuSheet(
      context,
      type: modalTypeFor(widget.menuStyle),
      useRootNavigator: widget.useRootNavigator,
      title: label,
      semanticsLabel: label == null || label.isEmpty ? null : label,
      builder: (_, listPadding) => _ComboboxSheet<T>(
        owner: this,
        sheet: sheet,
        listPadding: listPadding,
      ),
    );
    _sheet = sheet;
    _isOpen.value = true;
    _isLastRowRequested = false;
    sheet.watchRoute(context, useRootNavigator: widget.useRootNavigator);
    unawaited(shown.whenComplete(() => _onSheetClosed(sheet)));
    if (_currentQuery == _controller.text) _announceResults();
  }

  /// The rows of the answer held for the text now, or null when the held
  /// answer is for other text, is the empty one a pick leaves, or is empty
  /// for empty text.
  List<_Row<T>>? _heldRows() {
    if (_isPickCached || _currentQuery != _controller.text) return null;
    if (_current.isNotEmpty) return [for (final o in _current) _Row.option(o)];
    return _currentQuery.isEmpty ? null : [const _Row.none()];
  }

  /// Closes the sheet's state at its pop, however it closed, and hands focus
  /// back to the field once the sheet has left the screen, so the text field
  /// keeps focus and the rows stay while it slides away.
  void _onSheetClosed(_ListSheet sheet) {
    if (!identical(_sheet, sheet) || !mounted) return;
    _sheet = null;
    _isSheetReturn = true;
    sheet.isClosing = true;
    _isOpen.value = false;
    _announced = null;
    // A field that kept focus still has its own list showing, which the
    // sheet's closing leaves open; one that regains focus shows its list
    // again, which no ask opens.
    if (_focusNode.hasFocus) _dismissOptions();
    unawaited(
      sheet.ended.whenComplete(() {
        if (!mounted) return;
        _focusNode.requestFocus();
      }),
    );
  }

  /// Rebuilds the sheet once this frame is over, as its route sits in another
  /// subtree that a build of the field does not mark dirty.
  void _rebuildSheetAfterFrame() {
    final sheet = _sheet;
    if (sheet == null || _isSheetRebuildScheduled) return;
    _isSheetRebuildScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isSheetRebuildScheduled = false;
      sheet.rebuild();
    });
  }

  /// Shows the option the parent holds once a frame has built its answer to
  /// a pick or a new value: one that took the pick changes nothing, one that
  /// refused it puts its own option back.
  void _syncAfterFrame() {
    if (_isSyncScheduled) return;
    _isSyncScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _isSyncScheduled = false;
        if (!mounted || _isEditing) return;
        _syncText();
      })
      ..ensureVisualUpdate();
  }

  void _syncText() {
    final value = widget.value;
    final text = _textOf(value);
    if (value == null) {
      if (_controller.text.isNotEmpty && _picked == null) _setText('');
      return;
    }
    if (_controller.text != text) _setText(text);
  }

  /// Closes the list's own overlay with no key, through the dismiss action.
  void _dismissOptions() {
    final inside = editableTextKey.currentContext;
    if (inside != null) Actions.maybeInvoke(inside, const DismissIntent());
  }

  void _setText(String text) {
    _isOpenSuppressed = true;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Asks the Developer for the options of [value]'s text, once per change of
  /// the text, and hands the list its rows; a notification that leaves the
  /// text alone gets the answer to the last question.
  FutureOr<Iterable<_Row<T>>> _optionsOf(TextEditingValue value) {
    if (!mounted) return const [];
    final query = value.text;
    final answer = _answer;
    if (_isPickingInSheet) return answer ?? const [];
    if (answer != null && query == _askedText) return answer;
    final call = ++_call;
    _askedText = query;
    _isPickCached = false;
    return _answer = _ask(call, query);
  }

  FutureOr<Iterable<_Row<T>>> _ask(int call, String query) {
    try {
      final result = widget.optionsBuilder(query);
      if (result is Future<Iterable<T>>) {
        _setLoading(true);
        return result.then(
          (items) => _arrive(call, query, items.toList()),
          onError: (Object error, StackTrace stack) =>
              _fail(call, error, stack),
        );
      }
      return _arrive(call, query, result.toList());
    } on Object catch (error, stack) {
      return _fail(call, error, stack);
    }
  }

  /// The rows of an answer; an answer to an older question gives none, as
  /// the list drops it anyway.
  Iterable<_Row<T>> _arrive(int call, String query, List<T> items) {
    if (call != _call || !mounted) return const [];
    _setLoading(false);
    _current = items;
    _currentQuery = query;
    _announceResults();
    if (items.isEmpty) return query.isEmpty ? const [] : [const _Row.none()];
    return [for (final item in items) _Row.option(item)];
  }

  /// Reports a failed answer through [FlutterError.reportError], stops the
  /// spinner, and gives no rows: the list stays closed, and telling the user
  /// stays the Developer's job, through the status message. The failure
  /// stands until the text changes, so a caret move reports it only once.
  Iterable<_Row<T>> _fail(int call, Object error, StackTrace stack) {
    if (call == _call) _setLoading(false);
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'stratum_ui',
        context: ErrorDescription('while getting the options of a combobox'),
      ),
    );
    return const [];
  }

  void _setLoading(bool isLoading) {
    if (!mounted) return;
    if (_isLoading != isLoading) setState(() => _isLoading = isLoading);
    if (!isLoading) {
      _isLoadingAnnounced = false;
    } else if (!_isLoadingAnnounced &&
        _announce(builtInLabelsOf(context).loadingLabel)) {
      _isLoadingAnnounced = true;
    }
  }

  /// Announces the count of the current options, or no results, unless the
  /// screen reader already heard that list.
  void _announceResults() {
    if (!mounted || _isOpenSuppressed || listEquals(_announced, _current)) {
      return;
    }
    final labels = builtInLabelsOf(context);
    final text = _current.isNotEmpty
        ? labels.resultCountLabel(_current.length)
        : _currentQuery.isNotEmpty
        ? labels.noResultsLabel
        : null;
    if (text != null && _announce(text)) _announced = _current;
  }

  /// Speaks [text] while the field has focus; false when it spoke nothing.
  bool _announce(String text) {
    if (!_focusNode.hasFocus && _sheet == null) return false;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      ),
    );
    return true;
  }

  /// Picks [row] through the list's [select]; the list leaves a row it
  /// already picked open, so this closes it.
  void _pick(AutocompleteOnSelected<_Row<T>> select, _Row<T> row) {
    final option = row.option;
    final isPicked = option != null && option == (widget.value ?? _picked);
    select(row);
    final inside = editableTextKey.currentContext;
    if (isPicked && _isOpen.value && inside != null) {
      Actions.maybeInvoke(inside, const DismissIntent());
    }
    _isOpen.value = false;
  }

  void _handleSelected(_Row<T> row) {
    final option = row.option;
    if (option == null) return;
    _askedText = widget.displayStringForOption(option);
    _answer = <_Row<T>>[];
    _isPickCached = true;
    setState(() {
      hideSelectionHandles();
      _isEditing = false;
      _picked = option;
    });
    widget.onSelected?.call(option);
    _syncAfterFrame();
  }

  void _handleTyped(String text) {
    _isEditing = true;
    _isOpenSuppressed = false;
    _isSheetReturn = false;
    _isTypedThisFrame = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _isTypedThisFrame = false)
      ..ensureVisualUpdate();
    if (_picked != null) setState(() => _picked = null);
    widget.onChanged?.call(text);
  }

  void _clear() {
    _isEditing = false;
    _askedText = null;
    setState(() {
      hideSelectionHandles();
      _picked = null;
    });
    _controller.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
    _focusNode.requestFocus();
    _syncAfterFrame();
  }

  /// Opens the list from the field or the arrow button; the list's own
  /// intents need options, so a field never asked for them asks first.
  void _openList({bool highlightLast = false}) {
    _isOpenSuppressed = false;
    _isSheetReturn = false;
    _isLastRowRequested = highlightLast;
    if (_showsInSheet) return _openSheet();
    if (!_isPrimed) {
      _controller.nudge();
      return;
    }
    final inside = editableTextKey.currentContext;
    if (inside == null) return;
    Actions.maybeInvoke(
      inside,
      highlightLast
          ? const AutocompleteLastOptionIntent()
          : const AutocompleteFirstOptionIntent(),
    );
  }

  /// Opens the sheet on a key the read-only field takes below the tablet
  /// window size: Enter, or a printable character, which the sheet's text
  /// field then holds. Down Arrow opens through the list's own keys.
  KeyEventResult _onPageKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _sheet != null || !_showsInSheet) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    // Alt with Control is AltGr on Windows, and Alt alone is Option on macOS:
    // both type characters, so only Control or Meta without Alt is a shortcut.
    final isShortcut =
        (keyboard.isControlPressed || keyboard.isMetaPressed) &&
        !keyboard.isAltPressed;
    if (isShortcut) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final character = event.character;
    final isPlain = !keyboard.isAltPressed && !keyboard.isControlPressed;
    if (isPlain &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      _openList();
      return KeyEventResult.handled;
    }
    if (isPlain &&
        (key == LogicalKeyboardKey.backspace ||
            key == LogicalKeyboardKey.delete)) {
      _deleteText(isBackward: key == LogicalKeyboardKey.backspace);
      _openList();
      return KeyEventResult.handled;
    }
    if (character == null || !_isPrintable(character)) {
      return KeyEventResult.ignored;
    }
    _insertCharacter(character);
    _openList();
    return KeyEventResult.handled;
  }

  static bool _isPrintable(String character) {
    final unit = character.codeUnitAt(0);
    return unit >= 0x20 && unit != 0x7f;
  }

  /// The selection of the text, with the caret at its end when it has none.
  TextSelection get _selectionOrEnd {
    final value = _controller.value;
    return value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
  }

  /// Deletes the selection, else the character before the caret, or after it
  /// when not [isBackward], as the user's key would.
  void _deleteText({required bool isBackward}) {
    final text = _controller.text;
    var selection = _selectionOrEnd;
    if (selection.isCollapsed) {
      final offset = selection.start;
      final start = isBackward ? math.max(0, offset - 1) : offset;
      final end = isBackward ? offset : math.min(text.length, offset + 1);
      selection = TextSelection(baseOffset: start, extentOffset: end);
    }
    final next = text.replaceRange(selection.start, selection.end, '');
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: selection.start),
    );
    _handleTyped(next);
  }

  /// Types [character] at the selection of the text, as the user's key would.
  void _insertCharacter(String character) {
    final value = _controller.value;
    final selection = _selectionOrEnd;
    final text = value.text.replaceRange(
      selection.start,
      selection.end,
      character,
    );
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: selection.start + character.length,
      ),
    );
    _handleTyped(text);
  }

  void _closeList() {
    final sheet = _sheet;
    if (sheet != null) return sheet.close();
    final inside = editableTextKey.currentContext;
    if (inside != null) Actions.maybeInvoke(inside, const DismissIntent());
  }

  void _toggleList() {
    _focusNode.requestFocus();
    final inside = editableTextKey.currentContext;
    if (_isOpen.value && inside != null) {
      Actions.maybeInvoke(inside, const DismissIntent());
    } else {
      _openList();
    }
  }

  @override
  Widget build(BuildContext context) {
    _rebuildSheetAfterFrame();
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumComboboxMetrics.of(step).height,
      steps: _steps,
    );
    final metrics = StratumComboboxMetrics.of(fit.step);
    // A parent that forces the width keeps the box as wide as the parent
    // gives; otherwise the box takes the width of its content.
    return SelectTooltipEditorScope(
      editableTextKey: editableTextKey,
      child: SizedBox(
        width: fit.width,
        child: ComboboxHug(
          ref: _boxRef,
          child: StratumFieldFrame(
            label: widget.label,
            helperText: widget.helperText,
            errorText: widget.errorText,
            warningText: widget.warningText,
            successText: widget.successText,
            style: widget.style,
            size: fit.step,
            drawsFocusRing: false,
            builder: (context, state) => _buildAutocomplete(
              context,
              state,
              metrics,
              fieldBoxHeight(fit.height, metrics.height),
              fit.step,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAutocomplete(
    BuildContext context,
    StratumFieldFrameState state,
    StratumComboboxMetrics metrics,
    double height,
    WidgetSize step,
  ) {
    final autocomplete = RawAutocomplete<_Row<T>>(
      optionsBuilder: _optionsOf,
      displayStringForOption: _displayOf,
      optionsViewOpenDirection: OptionsViewOpenDirection.mostSpace,
      textEditingController: _controller,
      focusNode: _focusNode,
      onSelected: _handleSelected,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          _buildField(context, state, metrics, height, step, onSubmitted),
      optionsViewBuilder: (context, onSelected, options) => _OptionsView<T>(
        rows: options.toList(),
        onSelected: (row) => _pick(onSelected, row),
        onOpenChanged: _reportOpen,
        onData: _setPopupData,
      ),
    );
    // The list announces "search results found" in English when its options
    // appear; the combobox announces the count in the app's language.
    final media = MediaQuery.maybeOf(context);
    return media == null
        ? autocomplete
        : MediaQuery(
            data: media.copyWith(supportsAnnounce: false),
            child: autocomplete,
          );
  }

  Widget _buildField(
    BuildContext context,
    StratumFieldFrameState state,
    StratumComboboxMetrics metrics,
    double height,
    WidgetSize step,
    VoidCallback onSubmitted,
  ) {
    // The builder gives a context under the list's own actions, which the
    // close action hands the key on to once the popup has gone.
    return Builder(
      builder: (outer) => _withListKeys(
        onDismiss: () {
          _isOpen.value = false;
          Actions.maybeInvoke(outer, const DismissIntent());
        },
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onPageKey,
          child: OverlayPortal.overlayChildLayoutBuilder(
            controller: _popup,
            overlayChildBuilder: (context, info) => OverlayWindowSizeScope(
              child: OverlaySafeArea(
                overlaySize: info.overlaySize,
                builder: (context, safeArea) =>
                    _buildPopup(context, info, safeArea, metrics, step),
              ),
            ),
            child: ComboboxBoxMark(
              ref: _boxRef,
              child: SizedBox(
                height: height,
                child: FieldCursorRegion(
                  child: FieldTargetHost(
                    child: _buildContent(
                      context,
                      state,
                      metrics,
                      height,
                      step,
                      onSubmitted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [child] under the keys that open and close the list, so the field and
  /// the sheet's text field answer them alike; [onDismiss] runs on Esc.
  Widget _withListKeys({
    required VoidCallback onDismiss,
    required Widget child,
  }) {
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): _OpenListIntent(),
        SingleActivator(LogicalKeyboardKey.arrowDown, alt: true):
            _OpenListIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): _OpenListLastIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp, alt: true):
            _CloseListIntent(),
      },
      child: Actions(
        actions: {
          _OpenListIntent: _GatedAction<_OpenListIntent>(
            onInvoke: _openList,
            isEnabledCallback: () => !_isOpen.value,
          ),
          _OpenListLastIntent: _GatedAction<_OpenListLastIntent>(
            onInvoke: () => _openList(highlightLast: true),
            isEnabledCallback: () => !_isOpen.value,
          ),
          _CloseListIntent: _GatedAction<_CloseListIntent>(
            onInvoke: _closeList,
            isEnabledCallback: () => _isOpen.value,
          ),
          DismissIntent: _DismissAction(
            onInvoke: onDismiss,
            isOpen: () => _isOpen.value,
            isComposing: () => _controller.value.composing.isValid,
          ),
        },
        child: child,
      ),
    );
  }

  void _setPopupData(_PopupData<T> data) {
    if (mounted) _popupData.value = data;
  }

  void _hidePopup() {
    if (!_isOpen.value && _popup.isShowing) _popup.hide();
  }

  /// The popup under the field, or above it where below lacks room, placed by
  /// the shared overlay placement.
  Widget _buildPopup(
    BuildContext context,
    OverlayChildLayoutInfo info,
    Rect safeArea,
    StratumComboboxMetrics metrics,
    WidgetSize step,
  ) {
    if (info.childPaintTransform.determinant() == 0.0) {
      return const SizedBox.shrink();
    }
    return CustomSingleChildLayout(
      delegate: _PopupLayout(
        trigger: MatrixUtils.transformRect(
          info.childPaintTransform,
          Offset.zero & info.childSize,
        ),
        safeArea: safeArea,
        direction: Directionality.of(context),
        gap: metrics.popupOffset,
      ),
      child: OverlayFade(
        isOpen: _isOpen,
        onGone: _hidePopup,
        child: ExcludeFocus(
          child: TextFieldTapRegion(
            child: ValueListenableBuilder<_PopupData<T>?>(
              valueListenable: _popupData,
              builder: (context, data, _) => data == null
                  ? const SizedBox.shrink()
                  : _PopupBody<T>(
                      rows: data.rows,
                      highlighted: data.highlighted,
                      onHighlight: data.onHighlight,
                      picked: widget.value ?? _picked,
                      displayOf: _displayOf,
                      onTap: data.onSelected,
                      metrics: metrics,
                      step: step,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// The space before the lead, which is the spacer of the design's icon
  /// slot, and with no lead the slot's whole width: the spacer and the space
  /// a lead leaves after it.
  double _leadingSpace(StratumComboboxMetrics metrics) {
    return widget.lead == null
        ? metrics.leadingSpacer + metrics.iconGap
        : metrics.leadingSpacer;
  }

  Widget _buildContent(
    BuildContext context,
    StratumFieldFrameState state,
    StratumComboboxMetrics metrics,
    double height,
    WidgetSize step,
    VoidCallback onSubmitted,
  ) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final outline = widget.style == StratumFieldStyle.outline;
    final label = widget.label;
    final colors = theme.color;
    final isDisabled = state.isDisabled;
    // The state, ring, and status belong to the input box, squared at the
    // arrow button; the arrow button keeps its own look at rest.
    final inputRadius = BorderRadiusDirectional.horizontal(
      start: state.borderRadius.topLeft,
    );
    final rest = isDisabled
        ? colors.background.control.inputDisabled
        : outline
        ? colors.background.control.inputOutlined
        : colors.background.control.inputShaded;
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: StratumFocusBorder(
            state: state.ringState,
            borderRadius: inputRadius,
            customStyle: state.ringStyle,
            child: StackLayout(
              fit: StackFit.expand,
              children: [
                ContainerLayout(
                  style: state.boxStyle.copyWith(borderRadius: inputRadius),
                ),
                _buildInput(context, theme, metrics, height, step, onSubmitted),
              ],
            ),
          ),
        ),
        if (outline) SizedBox(width: metrics.dividerThickness),
        _DropdownButton(
          label: label == null || label.isEmpty
              ? labels.showMenuLabel
              : labels.showOptionsLabel(label),
          isOpen: _isOpen,
          isLoading: _isLoading,
          onPressed: _toggleList,
          metrics: metrics,
          height: height,
          step: step,
          looks: outline
              ? _ButtonLooks(
                  idle: rest,
                  hovered: Color.alphaBlend(
                    colors.button.secondary.hover,
                    rest,
                  ),
                  pressed: Color.alphaBlend(
                    colors.button.secondary.active,
                    rest,
                  ),
                )
              : _ButtonLooks(
                  idle: rest,
                  hovered: isDisabled ? rest : colors.button.shaded.hover,
                  pressed: isDisabled ? rest : colors.button.shaded.active,
                ),
          borderRadius: BorderRadiusDirectional.horizontal(
            end: state.borderRadius.topRight,
          ),
          border: outline ? _buttonBorder(context, state, colors) : null,
          dividerColor:
              outline || state.borderAlign == BorderSide.strokeAlignOutside
              ? null
              : colors.border.defaults.normal,
          caretColor: _isDimmed(context)
              ? colors.icon.defaults.tertiary
              : colors.icon.defaults.secondary,
        ),
      ],
    );
  }

  /// The arrow button's own outline: its top, end, and bottom, never its
  /// start, so the input box's end stroke, in its state color, shows in the
  /// 1 px between the two.
  Border _buttonBorder(
    BuildContext context,
    StratumFieldFrameState state,
    StratumColorTokens colors,
  ) {
    final side = BorderSide(
      color: colors.border.defaults.normal,
      width: state.borderWidth,
      strokeAlign: BorderSide.strokeAlignOutside,
    );
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    return Border(
      top: side,
      bottom: side,
      right: isLtr ? side : BorderSide.none,
      left: isLtr ? BorderSide.none : side,
    );
  }

  /// The lead, the text, and the clear button, over the input box.
  Widget _buildInput(
    BuildContext context,
    StratumTheme theme,
    StratumComboboxMetrics metrics,
    double height,
    WidgetSize step,
    VoidCallback onSubmitted,
  ) {
    final labels = builtInLabelsOf(context);
    return RowLayout(
      children: [
        Expanded(
          child: _buildGestures(
            child: MouseRegion(
              cursor: _inputCursor,
              child: SizedBox(
                height: double.infinity,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: _leadingSpace(metrics),
                    end: metrics.gap,
                  ),
                  child: _buildLeadAndEditor(
                    context,
                    theme,
                    metrics,
                    step,
                    onSubmitted,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.onCleared != null)
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.text.isEmpty
                ? const SizedBox.shrink()
                : Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: metrics.clearInset,
                    ),
                    child: _fadeWhenDisabled(
                      context,
                      theme,
                      ClearButton(
                        label: labels.clearLabel,
                        onPressed: _clear,
                        size: step,
                        side: metrics.clearSide,
                        glyphSize: metrics.clearGlyphSize,
                        boxHeight: height,
                      ),
                    ),
                  ),
          ),
      ],
    );
  }

  /// The text area's cursor: the tap cursor where a tap opens the sheet (none
  /// of its own while disabled there), else the text cursor.
  MouseCursor get _inputCursor => _showsInSheet
      ? WidgetStateMouseCursor.adaptiveClickable
      : SystemMouseCursors.text;

  /// The text's gestures: a tap opens the sheet below the tablet window size,
  /// where the typing happens in the sheet, else they select text.
  Widget _buildGestures({required Widget child}) => _showsInSheet
      ? GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _openList,
          child: child,
        )
      : selectionGestures.buildGestureDetector(
          behavior: HitTestBehavior.translucent,
          child: child,
        );

  /// The lead and the editor beside it: the editor gives way first, and the
  /// lead clips only once the editor has nothing left.
  Widget _buildLeadAndEditor(
    BuildContext context,
    StratumTheme theme,
    StratumComboboxMetrics metrics,
    WidgetSize step,
    VoidCallback onSubmitted,
  ) {
    final lead = widget.lead;
    final editor = Expanded(
      child: _buildEditor(context, theme, step, onSubmitted),
    );
    if (lead == null) {
      return RowLayout(gap: metrics.iconGap, children: [editor]);
    }
    return LeadClip(
      least: fieldLeadSide(step) + metrics.iconGap,
      child: RowLayout(
        gap: metrics.iconGap,
        children: [_buildLead(context, theme, step, lead), editor],
      ),
    );
  }

  Widget _buildLead(
    BuildContext context,
    StratumTheme theme,
    WidgetSize step,
    StratumIconContent lead,
  ) => ExcludeSemantics(
    child: FieldLead(
      content: lead,
      style: widget.leadStyle,
      fieldStep: step,
      opacity: _isDimmed(context) ? theme.data.opacity.disabled : 1,
    ),
  );

  Widget _buildEditor(
    BuildContext context,
    StratumTheme theme,
    WidgetSize step,
    VoidCallback onSubmitted,
  ) {
    final colors = theme.color;
    final style = switch (step) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => StratumTextStyle.body.s12,
      WidgetSize.medium => StratumTextStyle.body.s14,
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => StratumTextStyle.body.s16,
    };
    final placeholder = widget.placeholder;
    final isDimmed = _isDimmed(context);
    return StackLayout(
      alignment: AlignmentDirectional.centerStart,
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: _isOpen,
          builder: (context, isOpen, child) =>
              Semantics(expanded: isOpen, child: child),
          child: EditableText(
            key: editableTextKey,
            controller: _controller,
            focusNode: _focusNode,
            readOnly: _showsInSheet,
            mouseCursor: _inputCursor,
            showCursor: _showsInSheet ? false : null,
            style: (isDimmed ? style.colorTertiary : style).build(context),
            cursorColor: colors.text.defaults.primary,
            cursorWidth: fieldCaretWidth,
            cursorHeight: fieldCaretHeight(
              context,
              style.build(context).fontSize!,
            ),
            backgroundCursorColor: colors.text.defaults.tertiary,
            selectionColor: selectionColorWhenFocused(
              _focusNode,
              colors.border.color.brand.withValues(alpha: 0.3),
            ),
            selectionControls: textSelectionHandlesOf(
              Theme.of(context).platform,
            ),
            contextMenuBuilder: selectTooltipMenuOf(
              custom: widget.contextMenuBuilder,
              actionsBuilder: widget.selectionActionsBuilder,
            ),
            textInputAction: TextInputAction.done,
            rendererIgnoresPointer: true,
            showSelectionHandles: showsSelectionHandles,
            onSelectionChanged: handleSelectionChanged,
            onChanged: _handleTyped,
            onEditingComplete: _controller.clearComposing,
            onSubmitted: (_) => onSubmitted(),
          ),
        ),
        if (placeholder != null)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              if (value.text.isNotEmpty) return const SizedBox.shrink();
              return IgnorePointer(
                child: Semantics(
                  hint: placeholder,
                  excludeSemantics: true,
                  child: Text(
                    placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (isDimmed ? style.colorTertiary : style.colorSecondary)
                            .build(context),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// How much shorter than the box the line before the arrow button is.
const double _dividerShortfall = 16;

/// The fills an arrow button takes: at rest, under the pointer, and pressed.
class _ButtonLooks {
  const new({required this.idle, required this.hovered, required this.pressed});

  final Color idle;
  final Color hovered;
  final Color pressed;
}

/// The arrow at the end of the box: a pointer shortcut for the Down key that
/// takes no Tab stop, keeps its own screen-reader node, and says whether the
/// list is open. While an answer loads, the spinner takes the arrow's place in
/// the same slot and a tap there opens nothing.
class _DropdownButton extends StatefulWidget {
  const new({
    required this.label,
    required this.isOpen,
    required this.isLoading,
    required this.onPressed,
    required this.metrics,
    required this.height,
    required this.step,
    required this.looks,
    required this.borderRadius,
    required this.caretColor,
    required this.border,
    required this.dividerColor,
  });

  /// The screen-reader name: what the list changes.
  final String label;
  final ValueListenable<bool> isOpen;
  final bool isLoading;
  final VoidCallback onPressed;
  final StratumComboboxMetrics metrics;
  final double height;
  final WidgetSize step;
  final _ButtonLooks looks;
  final BorderRadiusGeometry borderRadius;

  /// The ink of the arrow.
  final Color caretColor;

  /// The button's own outline, or null for none.
  final Border? border;

  /// The color of the line at the button's start, 16 px shorter than the
  /// button; null draws none, as when the input box's outside stroke already
  /// fills that column.
  final Color? dividerColor;

  @override
  State<_DropdownButton> createState() => _DropdownButtonState();
}

class _DropdownButtonState extends State<_DropdownButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final looks = widget.looks;
    return ValueListenableBuilder<bool>(
      valueListenable: widget.isOpen,
      builder: (context, isOpen, child) => FieldTarget(
        step: widget.step,
        boxHeight: widget.height,
        reaches: !widget.isLoading,
        child: StratumInkWell(
          onTap: widget.isLoading ? null : widget.onPressed,
          onHover: (hovered) => setState(() => _isHovered = hovered),
          onHighlightChanged: (pressed) => setState(() => _isPressed = pressed),
          disabledPressAnimation: true,
          canRequestFocus: false,
          tapTargetSize: TapTargetSize.shrinkWrap,
          borderRadius: widget.borderRadius,
          semantics: SemanticsProperties(label: widget.label, expanded: isOpen),
          child: child!,
        ),
      ),
      child: ContainerLayout(
        style: WidgetStyle(
          width: widget.metrics.buttonWidth,
          height: widget.height,
          alignment: Alignment.center,
          backgroundColor: _isPressed
              ? looks.pressed
              : _isHovered
              ? looks.hovered
              : looks.idle,
          borderRadius: widget.borderRadius,
          border: widget.border,
        ),
        child: StackLayout(
          alignment: Alignment.center,
          children: [
            if (widget.dividerColor case final color?)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ContainerLayout(
                  style: WidgetStyle(
                    width: widget.metrics.dividerThickness,
                    height: widget.height - _dividerShortfall,
                    backgroundColor: color,
                  ),
                ),
              ),
            if (widget.isLoading)
              StratumSpinnerIndeterminate(
                customSize: widget.metrics.spinnerSize,
              )
            else
              StratumCaret(
                customSize: widget.metrics.iconSize,
                customColor: widget.caretColor,
              ),
          ],
        ),
      ),
    );
  }
}

/// What the list's own overlay asks the combobox's overlay to draw.
class _PopupData<T extends Object> {
  const new({
    required this.rows,
    required this.highlighted,
    required this.onHighlight,
    required this.onSelected,
  });

  final List<_Row<T>> rows;

  /// The index of the row the keyboard or the pointer highlights.
  final int highlighted;

  /// Moves the highlight to the row at an index.
  final ValueChanged<int> onHighlight;
  final AutocompleteOnSelected<_Row<T>> onSelected;
}

/// The list's own overlay child: it draws nothing and tells the combobox
/// when the list shows and what it holds, since the list's overlay removes its
/// child at once and cannot fade it out; the combobox draws the rows itself.
class _OptionsView<T extends Object> extends StatefulWidget {
  const new({
    required this.rows,
    required this.onSelected,
    required this.onOpenChanged,
    required this.onData,
  });

  final List<_Row<T>> rows;
  final AutocompleteOnSelected<_Row<T>> onSelected;

  /// Called after a frame with whether the list shows.
  final ValueChanged<bool> onOpenChanged;

  /// Called after a frame with what the list holds.
  final ValueChanged<_PopupData<T>> onData;

  @override
  State<_OptionsView<T>> createState() => _OptionsViewState<T>();
}

class _OptionsViewState<T extends Object> extends State<_OptionsView<T>> {
  late final ValueChanged<bool> _report = widget.onOpenChanged;

  @override
  void initState() {
    super.initState();
    _report(true);
  }

  @override
  void dispose() {
    _report(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highlight = context
        .dependOnInheritedWidgetOfExactType<AutocompleteHighlightedOption>()
        ?.notifier;
    final data = _PopupData<T>(
      rows: widget.rows,
      highlighted: highlight?.value ?? 0,
      onHighlight: (index) => highlight?.value = index,
      onSelected: widget.onSelected,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onData(data);
    });
    return const SizedBox.shrink();
  }
}

/// Places the popup below the field, or above it where below lacks room,
/// inside the safe area, its start edge on the field's start edge. It hugs its
/// rows between the field's width, at least [menuMinWidth], and the window
/// edge.
class _PopupLayout extends SingleChildLayoutDelegate {
  const new({
    required this.trigger,
    required this.safeArea,
    required this.direction,
    required this.gap,
  });

  final Rect trigger;
  final Rect safeArea;
  final TextDirection direction;
  final double gap;

  OverlayPlacement _place(Size content, StratumOverlaySide preferred) =>
      placeOverlay(
        trigger: trigger,
        content: content,
        safeArea: safeArea,
        preferred: preferred,
        direction: direction,
        gap: gap,
        alignStart: true,
      );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = math.max(
      _place(Size.zero, StratumOverlaySide.bottom).constraints.maxHeight,
      _place(Size.zero, StratumOverlaySide.top).constraints.maxHeight,
    );
    final widest = math.max(0.0, safeArea.width - 2 * overlayScreenMargin);
    final narrowest = math.min(math.max(trigger.width, menuMinWidth), widest);
    return BoxConstraints(
      minWidth: narrowest,
      maxWidth: widest,
      maxHeight: room,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      _place(childSize, StratumOverlaySide.bottom).origin;

  @override
  bool shouldRelayout(_PopupLayout oldDelegate) =>
      oldDelegate.trigger != trigger ||
      oldDelegate.safeArea != safeArea ||
      oldDelegate.direction != direction ||
      oldDelegate.gap != gap;
}

/// The popup: the rows on the Menu surface, as tall as the rows need up to the
/// popup's tallest, with the rows built as they scroll into view.
///
/// Each row's height is measured, so the list knows where every row sits and
/// scrolls the highlighted one fully into view, built yet or not, in either
/// direction. The surface draws the scrollbar inside its padding, so the bar
/// never covers a row.
class _PopupBody<T extends Object> extends StatefulWidget {
  const new({
    required this.rows,
    required this.highlighted,
    required this.onHighlight,
    required this.picked,
    required this.displayOf,
    required this.onTap,
    required this.metrics,
    required this.step,
    this.isBare = false,
    this.listPadding = EdgeInsets.zero,
  });

  final List<_Row<T>> rows;
  final int highlighted;

  /// Moves the highlight to the row at an index.
  final ValueChanged<int> onHighlight;

  /// The option the field holds, which its row marks with a radio dot.
  final T? picked;
  final String Function(_Row<T> row) displayOf;
  final AutocompleteOnSelected<_Row<T>> onTap;
  final StratumComboboxMetrics metrics;
  final WidgetSize step;

  /// Whether the rows draw no Menu surface and take the width they are given,
  /// as in a sheet, which scrolls the list itself.
  final bool isBare;

  /// The padding a bare list holds inside its scroll view.
  final EdgeInsets listPadding;

  @override
  State<_PopupBody<T>> createState() => _PopupBodyState<T>();
}

class _PopupBodyState<T extends Object> extends State<_PopupBody<T>> {
  final ScrollController _scroll = ScrollController();

  /// The heights of an option row and of the no-results row, and the padding
  /// before the first row, as the last build measured them; null while a row
  /// is not measured.
  double? _optionExtent;
  double? _emptyExtent;
  double _padding = 0;
  double _bottomPadding = 0;

  /// The row the pointer last moved the highlight to, which is on screen
  /// already, so the list does not scroll to it and fight a scroll the pointer
  /// is making.
  int? _hovered;

  @override
  void initState() {
    super.initState();
    _revealAfterFrame();
  }

  @override
  void didUpdateWidget(_PopupBody<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final highlightMoved =
        oldWidget.highlighted != widget.highlighted &&
        widget.highlighted != _hovered;
    if (highlightMoved) _hovered = null;
    if (highlightMoved || oldWidget.rows.length != widget.rows.length) {
      _revealAfterFrame();
    }
  }

  /// Moves the highlight to the row the pointer moved over. Only a pointer
  /// that moves counts: a row that slides under a resting pointer as the keys
  /// scroll the list takes no highlight.
  void _highlightOnPointer(int index) {
    if (index == widget.highlighted) return;
    _hovered = index;
    widget.onHighlight(index);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _revealAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reveal();
    });
  }

  double? _extentOf(int index) =>
      widget.rows[index].option == null ? _emptyExtent : _optionExtent;

  /// Jumps to the least offset that shows the highlighted row whole with its
  /// outside focus ring: the padding before the first row and after the last
  /// shows with it.
  void _reveal() {
    final index = widget.highlighted;
    final extent = _optionExtent == null ? null : _extentOf(index);
    if (!_scroll.hasClients || extent == null) return;
    final position = _scroll.position;
    final top = _padding + index * _optionExtent!;
    final reach = focusBorderOutsideReach(context);
    final from = index == 0 ? 0.0 : top - reach;
    final to =
        top +
        extent +
        (index == widget.rows.length - 1 ? _bottomPadding : reach);
    var target = position.pixels;
    if (from < position.pixels) {
      target = from;
    } else if (to > position.pixels + position.viewportDimension) {
      target = to - position.viewportDimension;
    }
    if (target == position.pixels) return;
    _scroll.jumpTo(
      target.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  double? _measure(
    BuildContext context,
    StratumMenuItem item,
    WidgetSize step,
  ) {
    final probe = MenuItemRow(item: item, size: step);
    return probe.measureHeight(
      context,
      0,
      labelHeight: probe.labelLineHeight(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final rowStep = menuStepFor(widget.step);
    _padding = widget.isBare
        ? widget.listPadding.top
        : menuSurfacePadding(theme, rowStep);
    _bottomPadding = widget.isBare
        ? widget.listPadding.bottom
        : menuSurfacePadding(theme, rowStep);
    _optionExtent = _measure(
      context,
      StratumMenuItem.radio(label: '', value: false, onChanged: (_) {}),
      rowStep,
    );
    _emptyExtent = _measure(
      context,
      const StratumMenuItem.action(label: '', disabled: true),
      rowStep,
    );
    final optionExtent = _optionExtent;
    final list = ListViewLayout.builder(
      controller: _scroll,
      style: widget.isBare
          ? WidgetStyle(
              padding: menuSheetListInsets(context, widget.listPadding),
            )
          : menuSurfaceStyle(
              context,
              theme,
              rowStep,
              maxHeight: widget.metrics.popupMaxHeight,
            ),
      shrinkWrap: true,
      primary: false,
      focusable: false,
      itemCount: widget.rows.length,
      itemExtentBuilder: optionExtent == null
          ? null
          : (index, dimensions) => _extentOf(index),
      itemBuilder: (context, index) =>
          _buildRow(context, widget.rows[index], rowStep, index),
    );
    // The popup's constraints clamp this width between the field's width, at
    // least the Menu's minimum, and the window edge.
    return widget.isBare
        ? list
        : SizedBox(width: _fitWidthOf(context, theme, rowStep), child: list);
  }

  /// How many rows past the visible ones the width fit still measures.
  static const _fitRowsBeyondView = 1;
  static const _fitRowsWithoutExtent = 12;

  List<String>? _fitLabels;
  Object? _fitThemeKey;
  TextScaler? _fitScaler;
  WidgetSize? _fitStep;
  double? _fitInset;
  double _fitWidth = 0;

  /// The width of the surface that fits its widest row in view: that row's
  /// width and the surface's padding and border; 0 while a row is not
  /// measured. Only the rows the list can show at once are measured, so a long
  /// answer costs the same as a short one, and a row that scrolls in later
  /// ellipsizes inside the width. A row is measured by its text, and only when
  /// the labels, the step, the text scale, the padding, or what the theme gives
  /// the text differ from the last measure.
  double _fitWidthOf(
    BuildContext context,
    StratumTheme theme,
    WidgetSize rowStep,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final noResults = builtInLabelsOf(context).noResultsLabel;
    final extent = _optionExtent;
    final inView = extent == null || extent <= 0
        ? _fitRowsWithoutExtent
        : (widget.metrics.popupMaxHeight / extent).ceil() + _fitRowsBeyondView;
    final labels = <String>[];
    for (final row in widget.rows.take(inView)) {
      labels.add(row.option == null ? noResults : widget.displayOf(row));
    }
    final inset =
        menuSurfaceInsets(context, theme, rowStep).horizontal +
        2 * theme.border.sm;
    final themeKey = MenuItemRow(
      item: const StratumMenuItem.action(label: ''),
      size: rowStep,
    ).measureThemeKey(context);
    if (_fitStep == rowStep &&
        _fitInset == inset &&
        _fitScaler == scaler &&
        _fitThemeKey == themeKey &&
        listEquals(_fitLabels, labels)) {
      return _fitWidth;
    }
    _fitLabels = labels;
    _fitThemeKey = themeKey;
    _fitStep = rowStep;
    _fitInset = inset;
    _fitScaler = scaler;
    var widest = 0.0;
    for (final label in labels) {
      final width = MenuItemRow(
        item: StratumMenuItem.radio(
          label: label,
          value: false,
          onChanged: (_) {},
        ),
        size: rowStep,
      ).measureWidth(context);
      if (width == null) return _fitWidth = 0;
      widest = math.max(widest, width);
    }
    return _fitWidth = widest + inset;
  }

  Widget _buildRow(
    BuildContext context,
    _Row<T> row,
    WidgetSize rowStep,
    int index,
  ) {
    final option = row.option;
    if (option == null) {
      return MenuItemRow(
        item: StratumMenuItem.action(
          label: builtInLabelsOf(context).noResultsLabel,
          disabled: true,
        ),
        size: rowStep,
      );
    }
    final isPicked = option == widget.picked;
    return MouseRegion(
      onHover: (_) => _highlightOnPointer(index),
      child: MenuItemRow(
        item: StratumMenuItem.radio(
          label: widget.displayOf(row),
          value: isPicked,
          onChanged: (_) => widget.onTap(row),
        ),
        size: rowStep,
        isHighlighted: index == widget.highlighted,
        drawsFocusRing: index != _hovered,
        isSelected: isPicked,
      ),
    );
  }
}
