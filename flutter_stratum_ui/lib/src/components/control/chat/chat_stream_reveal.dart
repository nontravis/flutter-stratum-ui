import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The slowest the reveal runs, in dp per second.
const double _minSpeed = 40;

/// The time the reveal takes to show the width that is still hidden, in
/// seconds.
const double _catchUpSeconds = 1.05;

/// How fast streamed text shows, in dp per second, while [remainingWidth] dp
/// of it is still hidden.
///
/// The greater of 40 dp per second and the hidden width over 1.05 s, so a long
/// backlog is shown in about a second and a short one never crawls.
double revealSpeed(double remainingWidth) =>
    math.max(_minSpeed, remainingWidth / _catchUpSeconds);

/// Shows streamed [text] a little at a time, at the pace of [revealSpeed].
///
/// Internal to the chat. One [Ticker] advances the revealed width each frame,
/// so a chunk the app passes joins the same run and never restarts it. The
/// ticker runs only while text is hidden. Text that arrives whole, an edit of
/// it, and every change under reduced motion show at once.
///
/// The width is that of the whole [text] set on one line in [style], the
/// markdown source included, so the pace is a close measure rather than an
/// exact one. The text is measured and cut into characters once per change of
/// [text], so each frame costs a lookup, not a pass over the text.
class ChatStreamReveal extends StatefulWidget {
  const new({
    super.key,
    required this.text,
    required this.streaming,
    required this.builder,
    this.initialRevealed = 0,
    required this.style,
    this.onProgress,
    this.onWillGrow,
  });

  /// All the text that has arrived so far.
  final String text;

  /// Whether more text may still arrive; false lets a run that is under way
  /// finish.
  final bool streaming;

  /// Draws the part of [text] that is revealed.
  final Widget Function(BuildContext context, String revealed) builder;

  /// The revealed width the run starts from, so a row that was rebuilt
  /// carries on where it stood.
  final double initialRevealed;

  /// The style the width of the text is measured in.
  final TextStyle style;

  /// Called with the revealed width after each step.
  final ValueChanged<double>? onProgress;

  /// Called before each step that shows more text, so the owner can keep a
  /// scrolled-up reader in place through the growth.
  final VoidCallback? onWillGrow;

  @override
  State<ChatStreamReveal> createState() => _ChatStreamRevealState();
}

/// One laid-out run of the text: [painter] holds the text from [start] on,
/// and [x] is how far from the start edge of the line the run begins.
class _Run {
  const new({required this.painter, required this.start, required this.x});

  final TextPainter painter;
  final int start;
  final double x;
}

class _ChatStreamRevealState extends State<ChatStreamReveal>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_step);
  final List<_Run> _runs = [];
  String _measuredText = '';
  TextStyle? _measuredStyle;
  TextDirection? _measuredDirection;
  TextScaler? _measuredScaler;
  int? _measuredGeneration;
  double _total = 0;
  late double _revealed = widget.initialRevealed;
  List<int> _cuts = const [0];
  int _shownLength = -1;
  Widget? _child;
  Duration _last = Duration.zero;
  late bool _whole = !widget.streaming;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = context.reducesMotion;
    _child = null;
    _measure();
    _sync();
  }

  @override
  void didUpdateWidget(ChatStreamReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    final restarted = widget.streaming && !oldWidget.streaming;
    if (restarted) {
      _whole = false;
      _revealed = 0;
    }
    _child = null;
    if (restarted ||
        widget.text != oldWidget.text ||
        widget.style != oldWidget.style ||
        _measuredGeneration != PatchedFontMetrics.generation) {
      _measure();
    }
    _sync();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _disposeRuns(0);
    super.dispose();
  }

  void _disposeRuns(int from) {
    for (var i = from; i < _runs.length; i++) {
      _runs[i].painter.dispose();
    }
    _runs.length = math.min(from, _runs.length);
  }

  /// Lays the text out on one line, one run per chunk. A line break reads as
  /// a space, so each character keeps its place in the text.
  ///
  /// Text that only grows, in the same style, direction, and text scale, with
  /// no Google font face registered since, lays out and cuts only its new
  /// tail, from the start of the last character it had, so a character a chunk
  /// split is whole again. Any other change lays everything out again.
  void _measure() {
    // A whole text shows at once and reads no run, so it is laid out only when
    // a stream starts again.
    if (_whole) return;
    final text = widget.text;
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final grows =
        _runs.isNotEmpty &&
        text.startsWith(_measuredText) &&
        widget.style == _measuredStyle &&
        direction == _measuredDirection &&
        scaler == _measuredScaler &&
        _measuredGeneration == PatchedFontMetrics.generation;
    if (text == _measuredText && grows) return;
    var from = 0;
    if (grows) {
      from = _cuts.length > 1 ? _cuts[_cuts.length - 2] : 0;
    } else {
      _disposeRuns(0);
    }
    final x = _openRunAt(from);
    final tail = text.substring(from);
    final painter = TextPainter(
      text: TextSpan(
        text: tail.replaceAll(RegExp(r'[\r\n]'), ' '),
        style: widget.style,
      ),
      textDirection: direction,
      textScaler: scaler,
    )..layout();
    _runs.add(_Run(painter: painter, start: from, x: x));
    _total = x + painter.width;
    _revealed = math.min(_revealed, _total);
    _cuts = [
      ..._cuts.take(grows ? math.max(_cuts.length - 2, 0) : 0),
      ..._characterCuts(tail, from),
    ];
    _measuredText = text;
    _measuredStyle = widget.style;
    _measuredDirection = direction;
    _measuredScaler = scaler;
    _measuredGeneration = PatchedFontMetrics.generation;
  }

  /// Drops the runs from the one that holds [offset] on, and returns how far
  /// from the start edge the next run begins: where the dropped run's text
  /// reached [offset].
  double _openRunAt(int offset) {
    if (_runs.isEmpty) return 0;
    var index = _runs.length - 1;
    while (index > 0 && _runs[index].start > offset) {
      index--;
    }
    final run = _runs[index];
    final x = run.start >= offset
        ? run.x
        : run.x + _caretX(run.painter, offset - run.start);
    _disposeRuns(run.start >= offset ? index : index + 1);
    return x;
  }

  /// How far from the start edge of [painter]'s line the caret at [offset]
  /// sits.
  static double _caretX(TextPainter painter, int offset) {
    final caret = painter.getOffsetForCaret(
      TextPosition(offset: offset),
      Rect.zero,
    );
    return painter.textDirection == TextDirection.rtl
        ? painter.width - caret.dx
        : caret.dx;
  }

  /// The offsets in the text at which a user-perceived character of [tail]
  /// ends, from [from], which tail starts at.
  static List<int> _characterCuts(String tail, int from) {
    final cuts = [from];
    var offset = from;
    for (final character in tail.characters) {
      offset += character.length;
      cuts.add(offset);
    }
    return cuts;
  }

  /// Starts the ticker while text is hidden and stops it when none is.
  void _sync() {
    final hidden = !_reduced && !_whole && _revealed < _total;
    if (hidden && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!hidden && _ticker.isActive) {
      _ticker.stop();
    }
    if (!widget.streaming && _revealed >= _total) _whole = true;
  }

  void _step(Duration elapsed) {
    final seconds =
        (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = elapsed;
    widget.onWillGrow?.call();
    setState(() {
      _revealed = math.min(
        _total,
        _revealed + revealSpeed(_total - _revealed) * seconds,
      );
      _sync();
    });
    widget.onProgress?.call(_revealed);
  }

  /// How many UTF-16 units of the text the revealed width reaches, cut
  /// between two user-perceived characters so no emoji is split.
  ///
  /// One hit test on the laid-out line finds the offset, and a search over the
  /// cached cuts snaps it down to a character, so it costs O(log n).
  int get _reach {
    final length = widget.text.length;
    if (_reduced || _whole || _runs.isEmpty || _revealed >= _total) {
      return length;
    }
    var index = _runs.length - 1;
    var low = 0;
    var high = index;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (_runs[middle].x <= _revealed) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    index = low;
    final run = _runs[index];
    final local = _revealed - run.x;
    final rtl = run.painter.textDirection == TextDirection.rtl;
    final at = run.painter.getPositionForOffset(
      Offset(rtl ? run.painter.width - local : local, 0),
    );
    final offset = run.start + at.offset;
    low = 0;
    high = _cuts.length - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (_cuts[middle] <= offset) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return _cuts[low];
  }

  /// Builds the revealed text again only when the reach moved, so the
  /// markdown is parsed once per step that shows more, never twice.
  @override
  Widget build(BuildContext context) {
    final reach = _reach;
    if (_child == null || reach != _shownLength) {
      _shownLength = reach;
      _child = widget.builder(context, widget.text.substring(0, reach));
    }
    return _child!;
  }
}
