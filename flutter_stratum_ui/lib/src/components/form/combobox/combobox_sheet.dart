part of 'combobox.dart';

/// One opening's sheet: the route that shows it and the signal its rows
/// rebuild by.
///
/// It outlives the field's state when the field leaves the tree with the sheet
/// up: [onGone] then disposes what the two share, once the sheet's last frame
/// is over.
class _ListSheet {
  new({required this.highlightsLast});

  /// The step of the sheet's text field and rows, whatever the page field's.
  final WidgetSize step = WidgetSize.large;
  late final StratumComboboxMetrics metrics = StratumComboboxMetrics.of(step);

  /// Whether the list opens with its last row highlighted.
  final bool highlightsLast;

  final ValueNotifier<int> _revision = ValueNotifier<int>(0);

  /// The route showing the sheet, known from the push.
  ModalRoute<Object?>? route;

  /// The sheet's text field focus, while its body is up.
  FocusNode? focusNode;

  /// Whether the sheet's body built, and so retires the sheet when it goes.
  bool hasBody = false;

  /// Called once the sheet is gone, if the field left the tree before.
  VoidCallback? onGone;

  bool _isGone = false;

  /// Whether the route is popped and sliding out: the body keeps its rows,
  /// though the focus it held is gone.
  bool isClosing = false;

  /// Whether the body has gone and nothing builds from the sheet again.
  bool get isGone => _isGone;

  /// Builds the sheet's body again from the field's current state.
  void rebuild() {
    if (!_isGone) _revision.value++;
  }

  /// Learns the route just pushed, and retires the sheet at the route's end
  /// when its body never built to do it.
  void watchRoute(BuildContext context, {required bool useRootNavigator}) {
    // The route the push made is the top one; popUntil stops there at once.
    ModalRoute<Object?>? pushed;
    Navigator.of(context, rootNavigator: useRootNavigator).popUntil((route) {
      if (route is ModalRoute<Object?>) pushed = route;
      return true;
    });
    final shown = pushed;
    route = shown;
    if (shown == null) return;
    unawaited(
      shown.completed.whenComplete(() {
        if (!hasBody) retire();
      }),
    );
  }

  /// Completes once the route has left the screen, at once with no route.
  Future<void> get ended => route?.completed ?? Future<void>.value();

  /// Pops the route.
  void close() {
    final shown = route;
    final navigator = shown?.navigator;
    if (shown == null || navigator == null || !shown.isActive) return;
    shown.isCurrent ? navigator.pop() : navigator.removeRoute(shown);
  }

  /// Pops the route once this frame is over, for a field leaving the tree.
  void closeAfterFrame() {
    if (route == null) return retire();
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => close())
      ..ensureVisualUpdate();
  }

  void retire() {
    if (_isGone) return;
    _isGone = true;
    _revision.dispose();
    onGone?.call();
  }
}

/// The body of a combobox's sheet: a text field that shares the field's text,
/// and the rows that match it. It retires the sheet when it unmounts, so what
/// the sheet shares with the field outlives every frame the route can build.
class _ComboboxSheet<T extends Object> extends StatefulWidget {
  const new({
    required this.owner,
    required this.sheet,
    required this.listPadding,
  });

  final _StratumComboboxState<T> owner;
  final _ListSheet sheet;

  /// The sheet's body padding, which the rows hold inside their scroll view.
  final EdgeInsets listPadding;

  @override
  State<_ComboboxSheet<T>> createState() => _ComboboxSheetState<T>();
}

class _ComboboxSheetState<T extends Object> extends State<_ComboboxSheet<T>>
    with TouchSelectionHandles<_ComboboxSheet<T>> {
  final FocusNode _focusNode = FocusNode();

  /// What the sheet's own list last asked this body to draw; the field's list
  /// writes the field's data, which holds the field's pick, not the sheet's.
  final ValueNotifier<_PopupData<T>?> _data = ValueNotifier(null);

  /// The rows the field already holds for the text, drawn on the sheet's
  /// first frame until its own list reports; null when none are held.
  late List<_Row<T>>? _seed = widget.owner._heldRows();

  /// Whether this sheet has rows to show.
  late bool _isListShown = _seed != null;

  /// Whether the last row's highlight, which the Up key asks for, is applied.
  bool _isLastRowApplied = false;

  @override
  TextEditingController get selectionController => widget.owner._controller;

  @override
  bool get isSelectionReadOnly => false;

  @override
  bool get isSelectionDisabled => false;

  @override
  void initState() {
    super.initState();
    widget.sheet
      ..hasBody = true
      ..focusNode = _focusNode;
    // The sheet's own list asks for options only when the text changes, so
    // the first ask comes from a nudge once the text field has focus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.owner.mounted) widget.owner._controller.nudge();
    });
  }

  @override
  void dispose() {
    widget.sheet.focusNode = null;
    _focusNode.dispose();
    _data.dispose();
    widget.sheet.retire();
    super.dispose();
  }

  /// Shows the rows as the sheet's own list opens, and hides them when it
  /// closes with no options held for the text, after the frame that built or
  /// removed it. The list also closes when the field loses focus, as on a press
  /// of the handle, which leaves the rows up.
  void _reportListShown(bool isShown) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.sheet.isClosing) return;
      if (isShown) _highlightLastWhenAsked();
      if (!isShown && widget.owner._heldRows() != null) return;
      if (_isListShown == isShown) return;
      setState(() {
        _isListShown = isShown;
        if (!isShown) _seed = null;
      });
    });
  }

  void _highlightLastWhenAsked() {
    if (!widget.sheet.highlightsLast || _isLastRowApplied) return;
    _isLastRowApplied = true;
    final inside = editableTextKey.currentContext;
    if (inside != null) {
      Actions.maybeInvoke(inside, const AutocompleteLastOptionIntent());
    }
  }

  /// Whether the sheet's own list has reached the last row the Up key asked
  /// for, so the data it wrote before that, which holds the first row, is
  /// not drawn.
  bool _hasReachedLast = false;

  /// The row to highlight: the sheet's own list's, once it agrees with the
  /// seeded one when the Up key asked for the last row.
  int _highlightOf(_PopupData<T>? data) {
    if (data == null) return _seededHighlight;
    final isWaiting =
        widget.sheet.highlightsLast &&
        !_hasReachedLast &&
        data.highlighted != data.rows.length - 1;
    if (isWaiting) return _seededHighlight;
    _hasReachedLast = true;
    return data.highlighted;
  }

  /// The row highlighted before the sheet's own list reports.
  int get _seededHighlight =>
      widget.sheet.highlightsLast ? (_seed?.length ?? 1) - 1 : 0;

  /// Picks [row] before the sheet's own list reports, as that list would.
  void _pickSeed(_Row<T> row) {
    if (row.option == null) return;
    final owner = widget.owner;
    final text = owner._displayOf(row);
    _picking(
      () => owner._controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    owner._handleSelected(row);
    widget.sheet.close();
  }

  /// Runs [pick], a pick the sheet's list makes, so the field's own list,
  /// which hears the text it writes, asks the Developer for nothing.
  void _picking(VoidCallback pick) {
    final owner = widget.owner.._isPickingInSheet = true;
    try {
      pick();
    } finally {
      owner._isPickingInSheet = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final owner = widget.owner;
    final theme = StratumTheme.of(context);
    final gap = theme.space.md;
    final padding = widget.listPadding;
    return ListenableBuilder(
      listenable: widget.sheet._revision,
      builder: (context, _) => ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              padding.left + theme.space.sm,
              padding.top,
              padding.right + theme.space.sm,
              math.max(0, gap - padding.top),
            ),
            child: _buildAutocomplete(context),
          ),
          Flexible(
            child: ValueListenableBuilder<_PopupData<T>?>(
              valueListenable: _data,
              builder: (context, data, _) => !_isListShown
                  ? SizedBox(height: padding.vertical)
                  : ExcludeFocus(
                      child: TextFieldTapRegion(
                        child: _PopupBody<T>(
                          rows: data?.rows ?? _seed ?? const [],
                          highlighted: _highlightOf(data),
                          onHighlight: data?.onHighlight ?? (_) {},
                          picked: owner.widget.value ?? owner._picked,
                          displayOf: owner._displayOf,
                          onTap: data?.onSelected ?? _pickSeed,
                          metrics: widget.sheet.metrics,
                          step: widget.sheet.step,
                          isBare: true,
                          listPadding: padding,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutocomplete(BuildContext context) {
    final owner = widget.owner;
    final autocomplete = RawAutocomplete<_Row<T>>(
      optionsBuilder: owner._optionsOf,
      displayStringForOption: owner._displayOf,
      textEditingController: owner._controller,
      focusNode: _focusNode,
      onSelected: (row) {
        owner._handleSelected(row);
        widget.sheet.close();
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          owner._withListKeys(
            onDismiss: widget.sheet.close,
            child: _buildField(context, () => _picking(onSubmitted)),
          ),
      optionsViewBuilder: (context, onSelected, options) => _OptionsView<T>(
        rows: options.toList(),
        onSelected: (row) {
          _picking(() => onSelected(row));
          widget.sheet.close();
        },
        onOpenChanged: _reportListShown,
        onData: (data) {
          if (mounted) _data.value = data;
        },
      ),
    );
    // As in the field, the combobox announces the count in the app's
    // language, not the list in English.
    final media = MediaQuery.maybeOf(context);
    return media == null
        ? autocomplete
        : MediaQuery(
            data: media.copyWith(supportsAnnounce: false),
            child: autocomplete,
          );
  }

  Widget _buildField(BuildContext context, VoidCallback onSubmitted) {
    final owner = widget.owner;
    final metrics = widget.sheet.metrics;
    final theme = StratumTheme.of(context);
    return StratumFieldFrame(
      style: StratumFieldStyle.shaded,
      size: widget.sheet.step,
      builder: (context, state) => SizedBox(
        height: metrics.height,
        child: FieldCursorRegion(
          child: StackLayout(
            fit: StackFit.expand,
            children: [
              ContainerLayout(style: state.boxStyle),
              SelectTooltipEditorScope(
                editableTextKey: editableTextKey,
                child: selectionGestures.buildGestureDetector(
                  behavior: HitTestBehavior.translucent,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.text,
                    child: Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: metrics.horizontalPadding,
                      ),
                      child: RowLayout(
                        gap: metrics.iconGap,
                        children: [
                          ExcludeSemantics(
                            child: Icon(
                              PhosphorIconsRegular.magnifyingGlass,
                              size: metrics.iconSize,
                              color: theme.color.icon.defaults.secondary,
                            ),
                          ),
                          Expanded(child: _buildEditor(context, onSubmitted)),
                          if (owner._isLoading)
                            StratumSpinnerIndeterminate(
                              customSize: metrics.spinnerSize,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditor(BuildContext context, VoidCallback onSubmitted) {
    final owner = widget.owner;
    final colors = StratumTheme.of(context).color;
    final style = StratumTextStyle.body.s16.colorPrimary;
    final placeholder = owner.widget.placeholder;
    return StackLayout(
      alignment: AlignmentDirectional.centerStart,
      children: [
        Semantics(
          expanded: true,
          label: owner.widget.label,
          child: EditableText(
            key: editableTextKey,
            controller: owner._controller,
            focusNode: _focusNode,
            autofocus: true,
            style: style.build(context),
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
              custom: owner.widget.contextMenuBuilder,
              actionsBuilder: owner.widget.selectionActionsBuilder,
            ),
            textInputAction: TextInputAction.done,
            rendererIgnoresPointer: true,
            showSelectionHandles: showsSelectionHandles,
            onSelectionChanged: handleSelectionChanged,
            onChanged: owner._handleTyped,
            onEditingComplete: owner._controller.clearComposing,
            onSubmitted: (_) => onSubmitted(),
          ),
        ),
        if (placeholder != null)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: owner._controller,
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
