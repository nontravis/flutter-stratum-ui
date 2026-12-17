import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable, clampDouble;
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The bottom row of thumbnails: a tap moves to its item, and the current
/// one shows a border and a larger size, not color alone.
class MediaViewerStrip extends StatefulWidget {
  const new({
    super.key,
    required this.items,
    required this.index,
    this.positionLabelBuilder,
    required this.onPicked,
  });

  /// The items to show; one thumbnail each.
  final List<MediaViewerItem> items;

  /// The zero-based place of the current item.
  final ValueListenable<int> index;

  /// Called with the place of the thumbnail the EndUser taps.
  final ValueChanged<int> onPicked;

  /// Words the position of an item; null reads the built-in phrase.
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;

  @override
  State<MediaViewerStrip> createState() => _MediaViewerStripState();
}

class _MediaViewerStripState extends State<MediaViewerStrip> {
  /// Made at the first layout, so the strip opens on the current thumbnail
  /// and builds no thumbnail of the head first.
  ScrollController? _scroll;
  double? _width;
  final Set<int> _failed = {};

  @override
  void initState() {
    super.initState();
    widget.index.addListener(_onIndex);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _follow(animate: false),
    );
  }

  @override
  void didUpdateWidget(MediaViewerStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) _failed.clear();
    if (oldWidget.index != widget.index) {
      oldWidget.index.removeListener(_onIndex);
      widget.index.addListener(_onIndex);
      _onIndex();
    }
  }

  @override
  void dispose() {
    widget.index.removeListener(_onIndex);
    _scroll?.dispose();
    super.dispose();
  }

  void _onIndex() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.bottomCenter,
      child: SizedBox(
        height: _slot,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            _scroll ??= ScrollController(
              initialScrollOffset: _centered(width, _slot * _count - width),
            );
            if (_width != null && _width != width) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _follow(animate: false),
              );
            }
            _width = width;
            return ListViewLayout.builder(
              scrollDirection: Axis.horizontal,
              controller: _scroll,
              focusable: false,
              itemExtent: _slot,
              itemCount: _count,
              itemBuilder: _thumbnail,
            );
          },
        ),
      ),
    );
  }

  int get _count => widget.items.length;

  /// The offset that puts the current thumbnail in the middle of a strip
  /// [width] wide, held between its ends.
  double _centered(double width, double maxOffset) => clampDouble(
    widget.index.value * _slot - (width - _slot) / 2,
    0,
    math.max(0, maxOffset),
  );

  /// Scrolls the current thumbnail to the strip's middle.
  void _follow({bool animate = true}) {
    final scroll = _scroll;
    if (!mounted || scroll == null || !scroll.hasClients) return;
    final position = scroll.position;
    final target = _centered(
      position.viewportDimension,
      position.maxScrollExtent,
    );
    final level = StratumTheme.of(context).animation.normal;
    if (!animate ||
        context.reducesMotion ||
        durationOf(level) == Duration.zero) {
      scroll.jumpTo(target);
      return;
    }
    scroll.animateTo(
      target,
      duration: durationOf(level),
      curve: curveOf(level),
    );
  }

  /// Notes a thumbnail whose picture failed and draws it again, outside any
  /// build or paint.
  void _markFailed(int index) {
    if (!_failed.add(index)) return;
    WidgetsBinding.instance.scheduleFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  Widget _thumbnail(BuildContext context, int index) => _StripThumbnail(
    item: widget.items[index],
    index: index,
    count: widget.items.length,
    current: widget.index,
    isFailed: _failed.contains(index),
    positionLabelBuilder: widget.positionLabelBuilder,
    onPicked: () => widget.onPicked(index),
    onFailed: () => _markFailed(index),
  );
}

/// One thumbnail of the strip; it rebuilds only when it becomes or stops
/// being the current one.
class _StripThumbnail extends StatefulWidget {
  const new({
    required this.item,
    required this.index,
    required this.count,
    required this.current,
    required this.isFailed,
    required this.positionLabelBuilder,
    required this.onPicked,
    required this.onFailed,
  });

  final MediaViewerItem item;
  final int index;
  final int count;
  final ValueListenable<int> current;
  final bool isFailed;
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;
  final VoidCallback onPicked;
  final VoidCallback onFailed;

  @override
  State<_StripThumbnail> createState() => _StripThumbnailState();
}

class _StripThumbnailState extends State<_StripThumbnail> {
  late bool _isCurrent = _isCurrentNow;

  bool get _isCurrentNow => widget.current.value == widget.index;

  @override
  void initState() {
    super.initState();
    widget.current.addListener(_onCurrent);
  }

  @override
  void didUpdateWidget(_StripThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.current.removeListener(_onCurrent);
    widget.current.addListener(_onCurrent);
    _isCurrent = _isCurrentNow;
  }

  @override
  void dispose() {
    widget.current.removeListener(_onCurrent);
    super.dispose();
  }

  void _onCurrent() {
    if (_isCurrentNow == _isCurrent) return;
    setState(() => _isCurrent = _isCurrentNow);
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final labels = builtInLabelsOf(context);
    final item = widget.item;
    final position = widget.index + 1;
    final isCurrent = _isCurrent;
    final side = isCurrent ? _currentSide : _side;
    final radius = BorderRadius.circular(theme.radius.sm);
    // One decode size for both looks, so a page change loads no thumbnail.
    final pixels = (_currentSide * MediaQuery.devicePixelRatioOf(context))
        .ceil();
    final name =
        item.semanticLabel ??
        widget.positionLabelBuilder?.call(position, widget.count, item) ??
        (item.isVideo
            ? labels.mediaVideoPhrase(position, widget.count)
            : labels.mediaImagePhrase(position, widget.count));
    return Center(
      child: StratumInkWell(
        borderRadius: radius,
        semantics: SemanticsProperties(label: name, selected: isCurrent),
        onTap: widget.onPicked,
        child: SizedBox(
          width: side,
          height: side,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: isCurrent
                  ? Border.all(
                      color: theme.color.border.color.white,
                      width: theme.border.lg,
                    )
                  : null,
              image: widget.isFailed
                  ? null
                  : DecorationImage(
                      image: ResizeImage.resizeIfNeeded(
                        pixels,
                        null,
                        item.preview ?? item.picture,
                      ),
                      fit: BoxFit.cover,
                      onError: (_, _) => widget.onFailed(),
                    ),
            ),
            child: widget.isFailed
                ? ClipRRect(
                    borderRadius: radius,
                    child: MediaPlaceholder(
                      icon: item.isVideo
                          ? PhosphorIconsFill.filmStrip
                          : PhosphorIconsFill.image,
                      showIcon: true,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// The side of a thumbnail, and of the larger current one.
const double _side = 48;
const double _currentSide = 56;

/// The room each thumbnail takes along the strip.
const double _slot = 60;
