import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_content.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert_modal/stratum_alert_modal_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert_modal/stratum_alert_modal_align.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_content_spec.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_first_focus.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_icon.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_parts/state_wrap.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Asks the user to confirm one decision, or to acknowledge one outcome, on a
/// [ModalLayout].
///
/// Also called: Alert dialog, Confirm dialog. It draws a graphic, the [title],
/// and the [description], or [content] in their place, then its buttons, or
/// [actions] in theirs. [feedbackState] picks the kind of the graphic's mark,
/// `positive` when null. A press runs the button's own handler and leaves the
/// alert open. Inside another modal layout, such as a pushed page, it draws its
/// content alone, and that layout's close button and size apply.
///
/// A modal route opens with the focus on the first button that can take it,
/// by rank: primary, secondary, tertiary, each one whose style is destructive
/// only after all the others. With no such button, on the first control of the
/// content and actions, else on the alert itself. The focused one is scrolled
/// into view. In an alert so long that this would scroll the title, or the
/// start of the [content] in its place, away, the focus rests on the alert
/// itself, nothing scrolls, and Tab goes on in reading order.
///
/// In a modal route a screen reader reads it as an alert dialog named by the
/// [title] and then the [description], also when [content] shows in their
/// place; the show call's own label replaces the title. It skips the graphic.
///
/// While [loading] holds in a modal route, a loading layer covers the
/// navigator the route is on, the whole window for the root one: no tap, drag,
/// key, back, or screen reader reaches the alert, and only the app's own
/// `Navigator.pop` closes it. Focus returns afterwards to the control that held
/// it, else to where it would go if the alert opened then. An alert drawn in a
/// page, with no route, draws no loading layer.
///
/// When loading ends with a [title] or [description] other than the one it
/// started with, a screen reader speaks both once.
///
/// ## Use when
///
/// - A destructive or irreversible action needs a confirm before it runs
/// - The user must acknowledge an outcome that blocks the next step
///
/// ## Don't use when
///
/// - The dialog needs inputs, a list, or more than one decision; use
///   [ModalLayout] instead
/// - The status stays on the page until resolved; use an alert or a toast
class StratumAlertModal extends StratumStatefulWidget {
  const new({
    super.key,
    required this.title,
    required this.description,
    this.content,
    this.icon,
    this.illustration,
    this.showGraphic = true,
    this.align = StratumAlertModalAlign.center,
    this.primaryButton,
    this.secondaryButton,
    this.tertiaryButton,
    this.actions,
    this.loadingLabel,
    this.showLoadingLabel = true,
    this.actionsPosition = StratumAlertModalActionsPosition.fullWidth,
    this.showClose = true,
    this.dismissOnTapOutside = false,
    this.layoutSize = ModalLayoutSize.medium,
    super.feedbackState,
    super.loading,
    super.themeMode,
    this.customStyle,
  }) : assert(title != '', 'A StratumAlertModal needs a title.'),
       assert(description != '', 'A StratumAlertModal needs a description.'),
       assert(
         icon == null || illustration == null,
         'A StratumAlertModal takes an icon or an illustration, not both.',
       ),
       assert(
         loadingLabel == null || loadingLabel != '',
         'A loading label is text to read; pass null for the built-in one.',
       );

  /// The outcome or the question, one short sentence.
  final String title;

  /// What happens next, one or two sentences.
  final String description;

  /// Drawn in place of the graphic, the title, and the description; null draws
  /// those.
  final Widget? content;

  /// Drawn in the place of the kind's mark; a screen reader skips it.
  final Widget? icon;

  /// Drawn in a 256 x 194 box in the place of the kind's mark, beside the text
  /// where both fit; a screen reader skips it. Not together with [icon].
  final Widget? illustration;

  /// Whether the mark, the [icon], or the [illustration] is drawn.
  final bool showGraphic;

  /// Where the graphic and the text sit across the card.
  final StratumAlertModalAlign align;

  /// The main action; unset style and size are filled brand and large.
  final StratumButton? primaryButton;

  /// The dismiss or second action; unset style and size are outline and large.
  final StratumButton? secondaryButton;

  /// A third action; unset style and size are ghost and large.
  final StratumButton? tertiaryButton;

  /// Drawn in place of the buttons.
  final Widget? actions;

  /// Read while loading in place of the built-in loading label, and drawn
  /// while [showLoadingLabel] holds.
  final String? loadingLabel;

  /// Whether the loading layer draws its label; it is read either way.
  final bool showLoadingLabel;

  /// Where the buttons sit; a row too narrow for them stacks them.
  final StratumAlertModalActionsPosition actionsPosition;

  /// Whether the centered modal shows its close button.
  final bool showClose;

  /// Whether a tap outside closes the modal; the show call must allow it too.
  final bool dismissOnTapOutside;

  /// The width of the modal layout.
  final ModalLayoutSize layoutSize;

  /// The styles of the modal layout's parts, over the theme's; they draw
  /// nothing when the alert sits inside another modal layout.
  final ModalLayoutStyle? customStyle;

  @override
  State<StratumAlertModal> createState() => _StratumAlertModalState();
}

class _StratumAlertModalState extends State<StratumAlertModal> {
  /// Null outside a modal route, where nothing closes on the alert's behalf.
  ModalContentController? _content;

  final FocusNode _primaryFocus = FocusNode(debugLabel: 'AlertPrimary');
  final FocusNode _secondaryFocus = FocusNode(debugLabel: 'AlertSecondary');
  final FocusNode _tertiaryFocus = FocusNode(debugLabel: 'AlertTertiary');

  final GlobalKey _startKey = GlobalKey(debugLabel: 'AlertStart');

  /// The text as loading found it, which the text it leaves is compared with.
  late String _titleAtLoading;
  late String _descriptionAtLoading;

  /// The label of the live region Android speaks; null outside its one frame.
  String? _liveRegionLabel;

  @override
  void initState() {
    super.initState();
    if (widget.loading) _rememberText();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final content = ModalContentScope.maybeOf(context);
    if (content != _content) _content?.detach(this);
    _content = content;
    _attach();
  }

  @override
  void didUpdateWidget(StratumAlertModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.loading && widget.loading) _rememberText();
    if (oldWidget.loading &&
        !widget.loading &&
        (widget.title != _titleAtLoading ||
            widget.description != _descriptionAtLoading)) {
      _speakText();
    }
    _attach();
  }

  @override
  void dispose() {
    _content?.detach(this);
    _primaryFocus.dispose();
    _secondaryFocus.dispose();
    _tertiaryFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read from here: below its own layout, the layout's page stack shows.
    final nested = ModalPages.maybeOf(context) != null;
    Widget body = _AlertContent(
      alert: widget,
      nested: nested,
      primaryFocus: _primaryFocus,
      secondaryFocus: _secondaryFocus,
      tertiaryFocus: _tertiaryFocus,
      startKey: _startKey,
      liveRegionLabel: _liveRegionLabel,
    );
    // An alert drawn in a page, not opened over it, leaves the focus alone.
    if (_content != null) {
      body = ModalFirstFocus(
        preferred: _focusOrder,
        isReady: !widget.loading,
        keptInView: _startKey,
        child: body,
      );
    }
    if (nested) return body;
    return ModalLayout(
      size: widget.layoutSize,
      showClose: widget.showClose,
      customStyle: widget.customStyle,
      body: body,
    );
  }

  void _rememberText() {
    _titleAtLoading = widget.title;
    _descriptionAtLoading = widget.description;
  }

  /// Speaks the title and the description once.
  void _speakText() {
    final message = '${widget.title}, ${widget.description}';
    // Android speaks a new live region; its announce events are deprecated.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // A route still hides its content in this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _markLiveRegion(message));
      });
    } else if (MediaQuery.supportsAnnounceOf(context)) {
      _announceAfterFrame(message);
    }
  }

  void _markLiveRegion(String message) {
    _liveRegionLabel = message;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _liveRegionLabel = null);
    });
  }

  void _announceAfterFrame(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          message,
          Directionality.of(context),
          assertiveness: messageAssertiveness(
            isWeb: kIsWeb,
            kind: widget.feedbackState ?? FeedbackState.positive,
          ),
        ),
      );
    });
  }

  /// The buttons' nodes by rank, those of destructive buttons last.
  List<FocusNode> get _focusOrder {
    final ranked = [
      (widget.primaryButton, _primaryFocus),
      (widget.secondaryButton, _secondaryFocus),
      (widget.tertiaryButton, _tertiaryFocus),
    ];
    return [
      for (final destructive in [false, true])
        for (final (button, node) in ranked)
          if ((button?.style == StratumButtonStyle.destructive) == destructive)
            node,
    ];
  }

  void _attach() => _content?.attach(
    this,
    ModalContentSpec(
      isAlertDialog: true,
      name: widget.title,
      description: widget.description,
      dismissOnTapOutside: widget.dismissOnTapOutside,
      loading: widget.loading,
      loadingLabel: widget.loadingLabel,
      showLoadingLabel: widget.showLoadingLabel,
    ),
  );
}

/// The padded graphic and text of an alert modal, or its passed content.
///
/// Its context sits under the alert's given theme mode, which the alert's own
/// `State` context does not.
class _AlertContent extends StatelessWidget {
  const new({
    required this.alert,
    required this.nested,
    required this.primaryFocus,
    required this.secondaryFocus,
    required this.tertiaryFocus,
    required this.startKey,
    required this.liveRegionLabel,
  });

  /// The side lengths of the illustration's box.
  static const Size _illustrationSize = Size(256, 194);

  /// The least width the text keeps beside an illustration.
  static const double _textMinWidth = 200;

  /// The space between the title and the description.
  static const double _textGap = 8;

  static const List<Shadow> _raisedGlyphShadows = [
    Shadow(
      offset: Offset(0, 1.17),
      blurRadius: 1.17,
      color: Color.fromRGBO(0, 0, 0, 0.12),
    ),
    Shadow(blurRadius: 1.17, color: Color.fromRGBO(0, 0, 0, 0.15)),
  ];

  final StratumAlertModal alert;

  /// Whether the alert draws inside another modal layout.
  final bool nested;

  final FocusNode primaryFocus;
  final FocusNode secondaryFocus;
  final FocusNode tertiaryFocus;

  /// On the title, or on the passed content that takes its place.
  final GlobalKey startKey;

  /// Drawn as a 1 px live region over the body; null draws none.
  final String? liveRegionLabel;

  bool get _centered => alert.align == StratumAlertModalAlign.center;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final space = theme.space;
    final content = alert.content;
    final drawsIllustration =
        content == null && alert.showGraphic && alert.illustration != null;
    final body = ContainerLayout(
      key: const ValueKey('alertBody'),
      style: WidgetStyle(
        padding: SpaceDirectional.insetOnly(
          start: space.modalSpace,
          top: content != null || drawsIllustration ? space.xl3 : space.xl4,
          end: space.modalSpace,
          bottom: space.modalSpace,
        ),
      ),
      child: content == null
          ? _messageOf(context, theme)
          : KeyedSubtree(key: startKey, child: content),
    );
    final actions = alert.actions ?? _buttonRowOf(theme);
    final floating =
        ModalLayoutScope.maybeOf(context)?.type == ModalLayoutType.floating;
    // A column even with no actions, so the body keeps its state when they
    // come or go.
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A stack with or without the live region, so the body keeps its state.
        StackLayout(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            body,
            if (liveRegionLabel case final label?)
              PositionedDirectional(
                top: 0,
                start: 0,
                width: 1,
                height: 1,
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  label: label,
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
        if (actions != null)
          ContainerLayout(
            key: const ValueKey('actionsSlot'),
            style: WidgetStyle(
              padding: SpaceDirectional.insetOnly(
                start: space.modalSpace,
                end: space.modalSpace,
                bottom: floating ? space.xl3 : space.modalSpace,
              ),
            ),
            child: actions,
          ),
      ],
    );
  }

  Widget? _buttonRowOf(StratumTheme theme) {
    final position = alert.actionsPosition;
    return ModalActionRow.maybe(
      primary: alert.primaryButton,
      secondary: alert.secondaryButton,
      tertiary: alert.tertiaryButton,
      primaryFocus: primaryFocus,
      secondaryFocus: secondaryFocus,
      tertiaryFocus: tertiaryFocus,
      flow: switch (position) {
        StratumAlertModalActionsPosition.start => ModalActionsFlow.start,
        StratumAlertModalActionsPosition.end => ModalActionsFlow.end,
        StratumAlertModalActionsPosition.center => ModalActionsFlow.center,
        StratumAlertModalActionsPosition.fullWidth => ModalActionsFlow.fill,
        StratumAlertModalActionsPosition.fullWidthStacked =>
          ModalActionsFlow.stack,
      },
      primaryLast: position != StratumAlertModalActionsPosition.start,
      gap: theme.space.md,
      stackGap: theme.space.sm,
    );
  }

  Widget _messageOf(BuildContext context, StratumTheme theme) {
    final space = theme.space;
    if (!alert.showGraphic) {
      return _textOf(context, theme, reachesTop: true);
    }
    final illustration = alert.illustration;
    if (illustration != null) {
      // Outside the wrap, which asks its children for intrinsic sizes.
      return LayoutBuilder(
        builder: (_, constraints) => StateWrap(
          gap: space.lg,
          contentMinWidth: _textMinWidth,
          center: _centered,
          centerVertically: true,
          graphicMinWidth: _centered ? _illustrationSize.width : 0,
          graphic: ExcludeSemantics(
            child: SizedBox.fromSize(
              size: _illustrationSize,
              child: illustration,
            ),
          ),
          content: _textOf(
            context,
            theme,
            reachesTop:
                constraints.maxWidth >=
                _illustrationSize.width + space.lg + _textMinWidth,
          ),
        ),
      );
    }
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: space.xl,
      children: [
        ContainerLayout(
          style: WidgetStyle(
            alignment: _centered
                ? Alignment.center
                : AlignmentDirectional.centerStart,
          ),
          child: _markOf(theme),
        ),
        _textOf(context, theme, reachesTop: false),
      ],
    );
  }

  Widget _markOf(StratumTheme theme) {
    final icon = alert.icon;
    if (icon != null) return ExcludeSemantics(child: icon);
    final kind = alert.feedbackState ?? FeedbackState.positive;
    final raised =
        kind == FeedbackState.warning || kind == FeedbackState.negative;
    return StateIcon(
      kind: switch (kind) {
        FeedbackState.positive => StratumStateKind.positive,
        FeedbackState.negative => StratumStateKind.negative,
        FeedbackState.warning => StratumStateKind.warning,
        FeedbackState.info => StratumStateKind.info,
      },
      glyphColor: theme.color.icon.defaults.primaryOnColor,
      glyphShadows: raised ? _raisedGlyphShadows : null,
    );
  }

  /// The title and the description; [reachesTop] says the title can sit at
  /// the top of the card, level with the close button.
  Widget _textOf(
    BuildContext context,
    StratumTheme theme, {
    required bool reachesTop,
  }) {
    final textAlign = _centered ? TextAlign.center : TextAlign.start;
    // A sheet and an inline layout draw no close button.
    final underClose =
        reachesTop &&
        !nested &&
        alert.showClose &&
        ModalLayoutScope.maybeOf(context)?.type == ModalLayoutType.modal;
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: _textGap,
      children: [
        ContainerLayout(
          style: WidgetStyle(
            padding: underClose
                // Both sides keep a centered title over the description.
                ? SpaceDirectional.insetOnly(
                    start: _centered ? theme.space.xl : 0,
                    end: theme.space.xl,
                  )
                : null,
          ),
          child: Semantics(
            key: startKey,
            header: true,
            child: Text(
              alert.title,
              textAlign: textAlign,
              style: StratumTextStyle.header.s18.colorPrimary.build(context),
            ),
          ),
        ),
        Text(
          alert.description,
          textAlign: textAlign,
          style: StratumTextStyle.paragraph.s16.regular.colorPrimary.build(
            context,
          ),
        ),
      ],
    );
  }
}
