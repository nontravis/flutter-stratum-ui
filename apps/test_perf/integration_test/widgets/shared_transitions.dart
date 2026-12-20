// ignore_for_file: implementation_imports
import 'package:flutter_stratum_ui/src/src.dart';

import '../perf/perf_kit.dart';

/// The flight a [SharedTransitions] scene opens its page with.
enum SharedTransitionKind {
  /// S11-crossfade: a text card flies to the top of a text-heavy page, both
  /// sides' children crossfading on the way.
  crossfade,

  /// S12-container: a text card grows into a text-heavy page and back.
  container,

  /// S13-container-drag: as [container], and a drag pulls the page closed.
  containerDrag,
}

/// A grid of tagged text cards; a tap opens a text-heavy page by [kind].
class SharedTransitions extends StatelessWidget {
  const new({super.key, required this.kit, required this.kind});

  /// The layouts the cards and the page draw with.
  final PerfKit kit;

  /// The flight the page opens with.
  final SharedTransitionKind kind;

  /// The key of the card the drive taps.
  static const firstCard = ValueKey('shared-transitions-card-0');

  /// The key of the navigator the pages push on: it sits inside the theme
  /// the host places, which a page pushed on the host's own navigator misses.
  static const navigatorKey = ValueKey('shared-transitions-navigator');

  /// The key of the opened page.
  static const detailPage = ValueKey('shared-transitions-detail');

  static const _count = 12;
  static const _paragraphs = 14;
  static const _headerHeight = 160.0;
  static const _radius = BorderRadius.all(Radius.circular(12));

  static const _card = WidgetStyle(
    padding: EdgeInsets.all(12),
    backgroundColor: Color(0xFFF5F5F5),
    borderRadius: _radius,
  );

  static const _paragraph =
      'Shared transitions keep the eye on one thing as the page changes. '
      'This paragraph stands in for the body text of an article, a product '
      'page, or a settings screen, so every frame of the flight has a page '
      'full of glyphs to draw.';

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (_) => MaterialPageRoute<void>(builder: _grid),
    );
  }

  Widget _grid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 1.4,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      padding: const EdgeInsets.all(8),
      children: [
        for (var index = 0; index < _count; index++)
          GestureDetector(
            key: index == 0 ? firstCard : null,
            onTap: () => _open(context, index),
            child: SharedElement(
              tag: index,
              borderRadius: _radius,
              fit: BoxFit.cover,
              child: _cardOf(index, lines: 3),
            ),
          ),
      ],
    );
  }

  void _open(BuildContext context, int index) {
    final route = switch (kind) {
      SharedTransitionKind.crossfade => MaterialPageRoute<void>(
        builder: (_) => _crossfadePage(index),
      ),
      SharedTransitionKind.container ||
      SharedTransitionKind.containerDrag => ContainerTransformRoute<void>(
        sourceTag: index,
        dragToClose: kind == SharedTransitionKind.containerDrag
            ? DragToCloseDirection.down
            : null,
        builder: (_) => Scaffold(key: detailPage, body: _article()),
      ),
    };
    Navigator.of(context).push(route);
  }

  /// The page a crossfade flies to: the card again, larger and longer, over
  /// the article.
  Widget _crossfadePage(int index) => Scaffold(
    key: detailPage,
    body: kit.column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _headerHeight,
          child: SharedElement(
            tag: index,
            borderRadius: _radius,
            fit: BoxFit.cover,
            child: _cardOf(index, lines: 5),
          ),
        ),
        Expanded(child: _article()),
      ],
    ),
  );

  Widget _cardOf(int index, {required int lines}) => kit.container(
    style: _card,
    child: Text(
      'Card $index. $_paragraph',
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
    ),
  );

  /// Paragraphs of body text that fill the page; it does not scroll, so a
  /// drag on it moves the page.
  Widget _article() => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(16),
    child: kit.column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < _paragraphs; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(_paragraph),
          ),
      ],
    ),
  );
}
