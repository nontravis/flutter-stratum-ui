import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_touch_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/exclude_selection.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

/// A word the tooltip of a text shows for a while in place of the text.
@internal
class OverflowNotice {
  const new({required this.text, required this.serial});

  final String text;

  /// Tells one notice from the next: a new serial is a new notice, though its
  /// [text] is the same.
  final int serial;
}

/// Shows a simple tooltip holding [text] beside [child] on a pointer rest or a
/// touch long-press, only while [isCut] is true, and at once when the host
/// control above it holds keyboard focus and this is the host's first cut
/// label in reading order (see `TooltipHostFocus`).
///
/// [child] reads its own text to a screen reader, so the trigger names nothing.
///
/// [child] stays mounted whether or not it is cut, so its State and layout
/// never jump when the tooltip comes or goes. A tooltip open when [isCut]
/// turns false closes.
@internal
class OverflowTooltip extends StatefulWidget {
  const new({
    super.key,
    required this.text,
    required this.isCut,
    this.textDirection,
    this.isSelectable = true,
    this.notice,
    required this.child,
  });

  /// The whole text the tooltip shows.
  final String text;

  /// The reading direction of [text]; null takes the one around.
  final TextDirection? textDirection;

  /// Whether the text on screen is cut short.
  final bool isCut;

  /// Whether the tooltip's text joins the text selection around [child].
  final bool isSelectable;

  /// Shown in place of [text] while not null, whether or not the text is cut.
  ///
  /// It opens at once and outlasts the pointer, the focus, and the touch hold.
  /// One that Escape or another tooltip closed stays closed until the next.
  final OverflowNotice? notice;

  /// The cut text the tooltip points at.
  final Widget child;

  @override
  State<OverflowTooltip> createState() => _OverflowTooltipState();
}

class _OverflowTooltipState extends State<OverflowTooltip> {
  final StratumOverlayController _controller = StratumOverlayController();
  TooltipHostScope? _host;
  TooltipHostLabels? _hostLabels;

  /// Whether the last build opened on the host's keyboard focus.
  bool _opensOnHostFocus = false;

  /// Whether the notice shows; false once it ended or something closed it.
  bool _isNoticeShown = false;

  /// What the bubble shows in place of the text; it stays while the bubble
  /// fades out, so the whole text never flashes there.
  String? _noticeText;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onOpenChanged);
    if (widget.notice case final notice?) _showNotice(notice);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _host = TooltipHostFocus.maybeOf(context);
    final labels = _host?.labels;
    if (identical(labels, _hostLabels)) return;
    _leaveHost();
    _hostLabels = labels?..addListener(_onHostPick);
    labels?.report(context, isCut: widget.isCut);
  }

  @override
  void didUpdateWidget(OverflowTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCut != oldWidget.isCut) {
      _hostLabels?.report(context, isCut: widget.isCut);
    }
    final notice = widget.notice;
    if (notice == null) {
      _isNoticeShown = false;
    } else if (notice.serial != oldWidget.notice?.serial) {
      _showNotice(notice);
    }
  }

  @override
  void dispose() {
    _leaveHost();
    _controller.dispose();
    super.dispose();
  }

  void _showNotice(OverflowNotice notice) {
    _isNoticeShown = true;
    _noticeText = notice.text;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isNoticeShown) _controller.open();
    });
  }

  void _onOpenChanged() {
    if (_controller.isOpen) {
      if (!_isNoticeShown) _showWholeText();
    } else if (_isNoticeShown) {
      setState(() => _isNoticeShown = false);
    }
  }

  void _showWholeText() {
    if (_noticeText != null) setState(() => _noticeText = null);
  }

  void _leaveHost() {
    _hostLabels
      ?..removeListener(_onHostPick)
      ..remove(context);
    _hostLabels = null;
  }

  bool get _isOpenedByHostFocus => _host?.opensOnFocus(context) ?? false;

  /// Rebuilds only when the host's pick changes whether its keyboard focus
  /// opens this label, which never happens while the host has no focus.
  void _onHostPick() {
    if (!mounted || _isOpenedByHostFocus == _opensOnHostFocus) return;
    setState(() {});
  }

  Widget _buildBubble(
    BuildContext context,
    StratumOverlaySide side,
    double arrowOffset,
  ) {
    return ExcludeSelection(
      excluding: !widget.isSelectable,
      child: StratumSimpleTooltip(
        text: _noticeText ?? widget.text,
        // The notice is in the app's language, not the text's.
        textDirection: _noticeText == null ? widget.textDirection : null,
        tailSide: tailSideToward(side),
        tailOffset: arrowOffset,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _opensOnHostFocus = _isOpenedByHostFocus;
    return TooltipTrigger(
      controller: _controller,
      side: StratumOverlaySide.top,
      gap: context.theme.space.xs2 - simpleTooltipTailHeight,
      triggerLabel: widget.text,
      description: widget.text,
      isEnabled: widget.isCut || _isNoticeShown,
      namesTrigger: false,
      hostHasKeyboardFocus: widget.isCut ? _opensOnHostFocus : null,
      touchTrigger: StratumTouchTrigger.longPress,
      interactive: false,
      isHeldOpen: _isNoticeShown,
      onKeptOpen: _showWholeText,
      overlayBuilder: _buildBubble,
      child: widget.child,
    );
  }
}

/// Reports to [onChanged], after the frame, whether the paragraph below cut its
/// text short when it last painted.
@internal
class CutReporter extends SingleChildRenderObjectWidget {
  const new({super.key, super.child, required this.onChanged});

  /// Called with the new state each time the paragraph starts or stops being
  /// cut.
  final ValueChanged<bool> onChanged;

  @override
  RenderCutReporter createRenderObject(BuildContext context) =>
      RenderCutReporter(onChanged: onChanged);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCutReporter renderObject,
  ) {
    renderObject.onChanged = onChanged;
  }
}

/// The render object of [CutReporter]; it lays out, sizes, and answers
/// intrinsics as its child does.
@internal
class RenderCutReporter extends RenderProxyBox {
  new({required ValueChanged<bool> onChanged}) : _onChanged = onChanged;

  /// How many times a paint found the paragraph's cut state changed.
  @visibleForTesting
  static int debugCutChecks = 0;

  /// How many times a paint searched the child for its paragraph.
  @visibleForTesting
  static int debugParagraphSearches = 0;

  ValueChanged<bool> _onChanged;
  bool _isCut = false;

  /// The state last reported; null until the first paint since attach
  /// reports, so a reporter that replaces another corrects what it reported.
  bool? _reportedCut;
  RenderParagraph? _paragraph;

  set onChanged(ValueChanged<bool> value) => _onChanged = value;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _reportedCut = null;
  }

  /// The paragraph is laid out before this paints, whether this or only the
  /// paragraph relaid out, as a tight box makes it its own relayout boundary.
  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final isCut = _currentParagraph()?.didExceedMaxLines ?? false;
    final isReported = _reportedCut != null;
    if (isCut == _isCut && isReported) return;
    if (isCut != _isCut) debugCutChecks++;
    _isCut = isCut;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!attached || _reportedCut == _isCut) return;
      _reportedCut = _isCut;
      _onChanged(_isCut);
    });
  }

  /// The paragraph below, searched for again only once the one found left
  /// the tree, as a rebuilt child replaces it.
  RenderParagraph? _currentParagraph() {
    final found = _paragraph;
    if (found != null && found.attached) return found;
    debugParagraphSearches++;
    return _paragraph = _paragraphIn(child);
  }

  RenderParagraph? _paragraphIn(RenderObject? node) {
    if (node is RenderParagraph) return node;
    RenderParagraph? found;
    node?.visitChildren((child) => found ??= _paragraphIn(child));
    return found;
  }
}
