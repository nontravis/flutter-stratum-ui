import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/combobox/stratum_combobox_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The least height the popup is given, where the field has little room.
const double _minPopupRoom = 48;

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
/// stays the Developer's job, through [errorText]. The list shows one text row
/// per option from [displayStringForOption], and one "no results" row when
/// nothing matches typed text. Picking a row fills the field with its text,
/// calls [onSelected] once, and closes the list; text the list lacks stays in
/// the field and picks nothing, so the Developer checks it and reports the
/// result
/// through [errorText].
///
/// The Developer holds the pick, as with a slider: the field shows [value]
/// whenever it changes and after each pick, and a change to any value, null
/// included, wins over the text the user typed; only a null the parent sets in
/// the same frame as the typing, in its [onChanged], leaves that text alone.
/// Text the user typed after a pick stays while the user edits it. A non-null
/// [onCleared] shows a clear button while the field holds text. The field sits
/// in a [StratumFieldFrame], which draws the [label], the focus ring, and one
/// status message or the [helperText].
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
/// - The highlighted row draws a ring beside its fill, and the picked row
///   shows a check mark and reads as selected
/// - The small clear button draws a 24 x 24 px frame, which is also its hit box
/// - A disabled field takes no focus and no pointer input
/// - Ring, fill, status color, and list fade changes jump when motion is
///   reduced
class StratumCombobox<T extends Object> extends StratumStatefulWidget {
  const new({
    super.key,
    required this.optionsBuilder,
    this.displayStringForOption = _defaultString,
    this.value,
    this.icon,
    this.placeholder,
    this.label,
    this.helperText,
    this.errorText,
    this.warningText,
    this.successText,
    this.style = StratumFieldStyle.outline,
    super.size,
    super.customWidth,
    super.customHeight,
    super.disabled,
    this.onSelected,
    this.onChanged,
    this.onCleared,
  });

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

  /// A decorative glyph at the start of the box; a screen reader skips it.
  final Widget? icon;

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

  /// How the box is filled and bordered.
  final StratumFieldStyle style;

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
  new({super.text});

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
    implements TextSelectionGestureDetectorBuilderDelegate {
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  @override
  final editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  late final TextSelectionGestureDetectorBuilder _gestures =
      TextSelectionGestureDetectorBuilder(delegate: this);
  late final _ComboboxController _controller = _ComboboxController(
    text: _textOf(widget.value),
  );
  final FocusNode _focusNode = FocusNode();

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
    _controller
      ..removeListener(_markPrimed)
      ..dispose();
    _focusNode
      ..removeListener(_closeOnBlur)
      ..dispose();
    _isOpen.dispose();
    _popupData.dispose();
    super.dispose();
  }

  void _markPrimed() => _isPrimed = true;

  void _closeOnBlur() {
    if (_focusNode.hasFocus) {
      _isOpenSuppressed = false;
    } else if (_isOpen.value) {
      _isOpen.value = false;
    }
  }

  /// Records whether the list shows, after the frame that built or removed
  /// it, since a listener of the notifier rebuilds and this runs while the
  /// tree builds or closes.
  void _reportOpen(bool isOpen) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!isOpen) _announced = null;
      if (_isOpen.value == isOpen) return;
      if (isOpen && _isOpenSuppressed) return _dismissOptions();
      _isOpen.value = isOpen;
      if (isOpen) {
        if (!_popup.isShowing) _popup.show();
        _announceResults();
      }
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
    final query = value.text;
    final answer = _answer;
    if (answer != null && query == _askedText) return answer;
    final call = ++_call;
    _askedText = query;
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
    if (!_focusNode.hasFocus) return false;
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
    setState(() {
      _isEditing = false;
      _picked = option;
    });
    widget.onSelected?.call(option);
    _syncAfterFrame();
  }

  void _handleTyped(String text) {
    _isEditing = true;
    _isOpenSuppressed = false;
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
    if (_picked != null) setState(() => _picked = null);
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

  void _closeList() {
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
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumComboboxMetrics.of(step).height,
      steps: _steps,
    );
    final metrics = StratumComboboxMetrics.of(fit.step);
    return SizedBox(
      width: fit.width ?? metrics.width,
      child: StratumFieldFrame(
        label: widget.label,
        helperText: widget.helperText,
        errorText: widget.errorText,
        warningText: widget.warningText,
        successText: widget.successText,
        style: widget.style,
        size: fit.step,
        builder: (context, state) => _buildAutocomplete(
          context,
          state,
          metrics,
          fit.height ?? metrics.height,
          fit.step,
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
      builder: (outer) => Shortcuts(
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
              onInvoke: () {
                _isOpen.value = false;
                Actions.maybeInvoke(outer, const DismissIntent());
              },
              isOpen: () => _isOpen.value,
              isComposing: () => _controller.value.composing.isValid,
            ),
          },
          child: OverlayPortal.overlayChildLayoutBuilder(
            controller: _popup,
            overlayChildBuilder: (context, info) => OverlayWindowSizeScope(
              child: _buildPopup(context, info, state, metrics, step),
            ),
            child: SizedBox(
              height: height,
              child: StackLayout(
                fit: StackFit.expand,
                children: [
                  ContainerLayout(style: state.boxStyle),
                  _buildContent(
                    context,
                    state,
                    metrics,
                    height,
                    step,
                    onSubmitted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setPopupData(_PopupData<T> data) {
    if (mounted) _popupData.value = data;
  }

  void _hidePopup() {
    if (!_isOpen.value && _popup.isShowing) _popup.hide();
  }

  /// The popup under the field, or above it where there is more room, laid
  /// out as the list's own overlay lays out its child.
  Widget _buildPopup(
    BuildContext context,
    OverlayChildLayoutInfo info,
    StratumFieldFrameState state,
    StratumComboboxMetrics metrics,
    WidgetSize step,
  ) {
    if (info.childPaintTransform.determinant() == 0.0) {
      return const SizedBox.shrink();
    }
    final fieldSize = info.childSize;
    final inverse = info.childPaintTransform.clone()..invert();
    final overlayRect = MediaQuery.paddingOf(context).deflateRect(
      MediaQuery.viewInsetsOf(context)
          .deflateRect(Offset.zero & info.overlaySize),
    );
    final inField = MatrixUtils.transformRect(inverse, overlayRect);
    final spaceAbove = -inField.top;
    final spaceBelow = inField.bottom - fieldSize.height;
    final opensUp = spaceAbove > spaceBelow;
    final room = opensUp ? spaceAbove : spaceBelow;
    final box = Size(fieldSize.width, math.max(room, _minPopupRoom));
    final originY = opensUp ? inField.top : inField.bottom - box.height;
    final transform = info.childPaintTransform.clone()
      ..translateByDouble(0.0, originY, 0, 1);
    return Transform(
      transform: transform,
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints.tight(box),
          child: Align(
            alignment: opensUp
                ? AlignmentDirectional.bottomStart
                : AlignmentDirectional.topStart,
            child: _PopupFade(
              isOpen: _isOpen,
              onGone: _hidePopup,
              child: ExcludeFocus(
                child: TextFieldTapRegion(
                  child: ValueListenableBuilder<_PopupData<T>?>(
                    valueListenable: _popupData,
                    builder: (context, data, _) => data == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: metrics.popupOffset,
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: _PopupBody<T>(
                                rows: data.rows,
                                highlighted: data.highlighted,
                                picked: widget.value ?? _picked,
                                displayOf: _displayOf,
                                onTap: data.onSelected,
                                metrics: metrics,
                                step: step,
                                borderRadius: state.borderRadius,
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
    return RowLayout(
      children: [
        Expanded(
          child: _gestures.buildGestureDetector(
            behavior: HitTestBehavior.translucent,
            child: MouseRegion(
              cursor: SystemMouseCursors.text,
              child: SizedBox(
                height: double.infinity,
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: metrics.horizontalPadding,
                  ),
                  child: RowLayout(
                    gap: metrics.gap,
                    children: [
                      if (widget.icon != null) _buildIcon(theme, metrics),
                      Expanded(
                        child: _buildEditor(context, theme, step, onSubmitted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_isLoading)
          Padding(
            padding: EdgeInsetsDirectional.only(end: metrics.gap),
            child: StratumSpinnerIndeterminate(customSize: metrics.spinnerSize),
          ),
        if (widget.onCleared != null)
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.text.isEmpty
                ? const SizedBox.shrink()
                : ClearButton(
                    label: labels.clearLabel,
                    onPressed: _clear,
                    size: step,
                    side: metrics.clearSide,
                    glyphSize: metrics.clearGlyphSize,
                  ),
          ),
        ContainerLayout(
          style: WidgetStyle(
            width: metrics.dividerThickness,
            height: height,
            backgroundColor: outline
                ? state.borderColor
                : theme.color.border.defaults.normal,
          ),
        ),
        _DropdownButton(
          label: label == null || label.isEmpty
              ? labels.showMenuLabel
              : labels.showOptionsLabel(label),
          isOpen: _isOpen,
          onPressed: _toggleList,
          metrics: metrics,
          height: height,
          looks: outline
              ? _ButtonLooks(
                  idle: null,
                  hovered: theme.color.button.secondary.hover,
                  pressed: theme.color.button.secondary.active,
                )
              : _ButtonLooks(
                  idle: null,
                  hovered: theme.color.button.shaded.hover,
                  pressed: theme.color.button.shaded.active,
                ),
          borderRadius: BorderRadiusDirectional.horizontal(
            end: state.borderRadius.topRight,
          ),
        ),
      ],
    );
  }

  Widget _buildIcon(StratumTheme theme, StratumComboboxMetrics metrics) {
    return ExcludeSemantics(
      child: IconTheme(
        data: IconThemeData(
          size: metrics.iconSize,
          color: theme.color.icon.defaults.secondary,
        ),
        child: SizedBox.square(
          dimension: metrics.iconSize,
          child: Center(child: widget.icon),
        ),
      ),
    );
  }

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
            style: style.build(context),
            cursorColor: colors.text.defaults.primary,
            backgroundCursorColor: colors.text.defaults.tertiary,
            selectionColor: colors.border.color.brand.withValues(alpha: 0.3),
            selectionControls: textSelectionHandlesOf(
              Theme.of(context).platform,
            ),
            contextMenuBuilder: (context, editableTextState) =>
                AdaptiveTextSelectionToolbar.editableText(
                  editableTextState: editableTextState,
                ),
            textInputAction: TextInputAction.done,
            rendererIgnoresPointer: true,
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
                    style: style.colorSecondary.build(context),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// The fills an arrow button takes: at rest, under the pointer, and pressed.
class _ButtonLooks {
  const new({required this.idle, required this.hovered, required this.pressed});

  final Color? idle;
  final Color hovered;
  final Color pressed;
}

/// The arrow at the end of the box: a pointer shortcut for the Down key that
/// takes no Tab stop, keeps its own screen-reader node, and says whether the
/// list is open.
class _DropdownButton extends StatefulWidget {
  const new({
    required this.label,
    required this.isOpen,
    required this.onPressed,
    required this.metrics,
    required this.height,
    required this.looks,
    required this.borderRadius,
  });

  /// The screen-reader name: what the list changes.
  final String label;
  final ValueListenable<bool> isOpen;
  final VoidCallback onPressed;
  final StratumComboboxMetrics metrics;
  final double height;
  final _ButtonLooks looks;
  final BorderRadiusGeometry borderRadius;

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
      builder: (context, isOpen, child) => StratumInkWell(
        onTap: widget.onPressed,
        onHover: (hovered) => setState(() => _isHovered = hovered),
        onHighlightChanged: (pressed) => setState(() => _isPressed = pressed),
        disabledPressAnimation: true,
        canRequestFocus: false,
        tapTargetSize: TapTargetSize.shrinkWrap,
        borderRadius: widget.borderRadius,
        semantics: SemanticsProperties(label: widget.label, expanded: isOpen),
        child: child!,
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
        ),
        child: StratumCaret(customSize: widget.metrics.iconSize),
      ),
    );
  }
}

/// What the list's own overlay asks the combobox's overlay to draw.
class _PopupData<T extends Object> {
  const new({
    required this.rows,
    required this.highlighted,
    required this.onSelected,
  });

  final List<_Row<T>> rows;

  /// The index of the row the keyboard highlights.
  final int highlighted;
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
    final data = _PopupData<T>(
      rows: widget.rows,
      highlighted: AutocompleteHighlightedOption.of(context),
      onSelected: widget.onSelected,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onData(data);
    });
    return const SizedBox.shrink();
  }
}

/// Fades its child in while [isOpen] holds and out when it stops, then tells
/// its owner it is gone; with motion reduced it jumps.
class _PopupFade extends StatefulWidget {
  const new({required this.isOpen, required this.onGone, required this.child});

  final ValueListenable<bool> isOpen;

  /// Called after a frame once the fade-out is over, or at once when motion
  /// is reduced, while [isOpen] is still false.
  final VoidCallback onGone;
  final Widget child;

  @override
  State<_PopupFade> createState() => _PopupFadeState();
}

class _PopupFadeState extends State<_PopupFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutSine,
  );
  Duration _duration = Duration.zero;
  bool _isFirstBuild = true;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
    widget.isOpen.addListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final fade = StratumTheme.of(context).animation.fast;
    _opacity.curve = curveOf(fade);
    _duration = context.reducesMotion ? Duration.zero : durationOf(fade);
    if (_isFirstBuild) {
      _isFirstBuild = false;
      _follow();
    }
  }

  @override
  void dispose() {
    widget.isOpen.removeListener(_follow);
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _follow() {
    final target = widget.isOpen.value ? 1.0 : 0.0;
    if (_duration == Duration.zero) {
      _controller.value = target;
      if (target == 0) _tellGone();
    } else {
      _controller.duration = _duration;
      if (target == 1) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) _tellGone();
  }

  void _tellGone() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.isOpen.value) widget.onGone();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.isOpen,
      builder: (context, isOpen, child) => !isOpen && _duration == Duration.zero
          ? const SizedBox.shrink()
          : IgnorePointer(
              ignoring: !isOpen,
              child: ExcludeSemantics(
                excluding: !isOpen,
                child: FadeTransition(
                  opacity: _opacity,
                  alwaysIncludeSemantics: true,
                  child: child,
                ),
              ),
            ),
      child: widget.child,
    );
  }
}

/// The popup: the rows in a surface, as tall as the rows need up to the
/// popup's tallest, with the rows built as they scroll into view.
class _PopupBody<T extends Object> extends StatelessWidget {
  const new({
    required this.rows,
    required this.highlighted,
    required this.picked,
    required this.displayOf,
    required this.onTap,
    required this.metrics,
    required this.step,
    required this.borderRadius,
  });

  final List<_Row<T>> rows;
  final int highlighted;

  /// The option the field holds, which its row marks with a check.
  final T? picked;
  final String Function(_Row<T> row) displayOf;
  final AutocompleteOnSelected<_Row<T>> onTap;
  final StratumComboboxMetrics metrics;
  final WidgetSize step;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: metrics.popupMaxHeight),
      child: ContainerLayout(
        style: WidgetStyle(
          backgroundColor: theme.color.background.control.popover,
          border: Border.all(
            color: theme.color.border.defaults.normal,
            width: theme.border.md,
          ),
          borderRadius: borderRadius,
          dropShadow: theme.shadow.level2,
          clipBehavior: Clip.antiAlias,
        ),
        child: ListViewLayout.builder(
          shrinkWrap: true,
          primary: false,
          focusable: false,
          itemCount: rows.length,
          itemBuilder: (context, index) => _buildRow(
            context,
            rows[index],
            isHighlighted: index == highlighted,
          ),
        ),
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    _Row<T> row, {
    required bool isHighlighted,
  }) {
    final option = row.option;
    if (option == null) {
      return _NoResultsRow(
        text: Text(
          builtInLabelsOf(context).noResultsLabel,
          style: _textStyle.colorSecondary.build(context),
        ),
        metrics: metrics,
      );
    }
    return _OptionRow(
      text: Text(displayOf(row), style: _textStyle.build(context)),
      isHighlighted: isHighlighted,
      isPicked: option == picked,
      onTap: () => onTap(row),
      metrics: metrics,
      borderRadius: borderRadius,
    );
  }

  StratumTextStyle get _textStyle => switch (step) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => StratumTextStyle.body.s12,
    WidgetSize.medium => StratumTextStyle.body.s14,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => StratumTextStyle.body.s16,
  };
}

/// One option: its text, a check mark when it is the picked one, and the
/// highlight the keyboard moves, drawn as a fill and a ring.
class _OptionRow extends StatelessWidget {
  const new({
    required this.text,
    required this.isHighlighted,
    required this.isPicked,
    required this.onTap,
    required this.metrics,
    required this.borderRadius,
  });

  static const _ringStyle = StratumFocusBorderStyle(
    placement: StratumFocusBorderPlacement.inside,
  );

  final Widget text;
  final bool isHighlighted;
  final bool isPicked;
  final VoidCallback onTap;
  final StratumComboboxMetrics metrics;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    if (isHighlighted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Scrollable.ensureVisible(context);
      });
    }
    return StratumFocusBorder(
      state: isHighlighted ? FullWidgetState.focused : FullWidgetState.normal,
      borderRadius: borderRadius,
      customStyle: _ringStyle,
      child: StratumInkWell(
        onTap: onTap,
        canRequestFocus: false,
        tapTargetSize: TapTargetSize.shrinkWrap,
        borderRadius: borderRadius,
        semantics: SemanticsProperties(selected: isPicked),
        child: ContainerLayout(
          style: WidgetStyle(
            minHeight: metrics.optionHeight,
            alignment: AlignmentDirectional.centerStart,
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: metrics.horizontalPadding,
            ),
            backgroundColor: isHighlighted ? theme.color.state.hover : null,
          ),
          child: RowLayout(
            gap: metrics.gap,
            children: [
              Expanded(child: text),
              if (isPicked)
                ExcludeSemantics(
                  child: Icon(
                    PhosphorIconsRegular.check,
                    size: metrics.checkSize,
                    color: theme.color.icon.defaults.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The one row shown when no option matches the typed text; it picks nothing.
class _NoResultsRow extends StatelessWidget {
  const new({required this.text, required this.metrics});

  final Widget text;
  final StratumComboboxMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return ContainerLayout(
      style: WidgetStyle(
        minHeight: metrics.optionHeight,
        alignment: AlignmentDirectional.centerStart,
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: metrics.horizontalPadding,
        ),
      ),
      child: text,
    );
  }
}
