import 'package:flutter/foundation.dart'
    show TargetPlatform, ValueListenable, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/scroll_keys.dart';

const _platforms = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.android,
});
const _offset = 300.0;
const _frame = Duration(milliseconds: 16);
const _short = Size(640, 320);
const _tall = Size(640, 900);

/// The inset above the button row and under the popover's last part.
const _inset = 16.0;

const _title = 'Title';

/// The buttons' labels in the drawn order.
const _firstButton = 'Four';
const _lastButton = 'One';

const _popoverItself = 'PopoverTrigger popover';
const _scrollLabel = 'ScrollFocus';

/// How a popover lays out its button row.
enum _Buttons { none, pinned, joined }

/// A numbered row whose State a test can compare before and after a change.
class _Row extends StatefulWidget {
  const new(this.index);

  final int index;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 20,
    child: Text('Row ${widget.index}', style: const TextStyle(fontSize: 8)),
  );
}

/// What a reader sees at the start of the popover's scroll.
class _Place {
  const new({
    required this.pixels,
    required this.row,
    required this.shift,
    required this.state,
  });

  final double pixels;

  /// The first row that shows, and its px from the viewport's start.
  final int? row;
  final double shift;
  final State? state;
}

Finder get _popover => find.byType(StratumPopover);

Finder get _scroll =>
    find.descendant(of: _popover, matching: find.byType(Scrollable));

Finder _button(String label) => find.ancestor(
  of: find.descendant(of: _popover, matching: find.text(label)),
  matching: find.byType(StratumButton),
);

FocusNode? get _focused => FocusManager.instance.primaryFocus;

ScrollPosition _position(WidgetTester tester) =>
    tester.state<ScrollableState>(_scroll).position;

/// The position of the list in the popover's content.
ScrollPosition _listPosition(WidgetTester tester) =>
    tester.state<ScrollableState>(_scroll.last).position;

_Place _read(WidgetTester tester) {
  final view = tester.getRect(_scroll);
  _RowState? top;
  var shift = 0.0;
  for (final element in find.byType(_Row).evaluate()) {
    final box = element.renderObject! as RenderBox;
    final start = box.localToGlobal(Offset.zero).dy - view.top;
    if (start + box.size.height <= 0.5) continue;
    if (top != null && start >= shift) continue;
    top = (element as StatefulElement).state as _RowState;
    shift = start;
  }
  return _Place(
    pixels: _position(tester).pixels,
    row: top?.widget.index,
    shift: shift,
    state: top,
  );
}

/// Expects every frame of [painted] to show the place [before].
void _expectPlace(List<_Place> painted, _Place before) {
  expect(painted, isNotEmpty);
  for (final after in painted) {
    expect(after.pixels, before.pixels);
    expect(after.row, before.row, reason: 'the first row in view');
    expect(after.shift, moreOrLessEquals(before.shift, epsilon: 1));
    expect(after.state, same(before.state), reason: "the row's State");
  }
}

/// Expects every frame of [painted] to stand at [offset].
void _expectOffset(List<_Place> painted, double offset) =>
    expect({for (final place in painted) place.pixels}, {offset});

/// Runs once a frame is painted, before its post-frame callbacks.
VoidCallback? _onPainted;

/// What [read] sees in each painted frame that shows the popover, while [act]
/// runs. A read after `pump` would miss a wrong frame that a post-frame
/// callback puts right.
Future<List<T>> _painted<T>(
  T Function() read,
  Future<void> Function() act,
) async {
  final frames = <T>[];
  _onPainted = () {
    if (_scroll.evaluate().isNotEmpty) frames.add(read());
  };
  await act();
  _onPainted = null;
  return frames;
}

/// Expects the one scroll of the popover, with the row where [layout] says.
void _expectLayout(WidgetTester tester, _Buttons layout) {
  expect(_scroll, findsOneWidget);
  expect(
    find.descendant(of: _scroll, matching: _button(_lastButton)),
    layout == _Buttons.joined ? findsOneWidget : findsNothing,
  );
  expect(
    _button(_lastButton),
    layout == _Buttons.none ? findsNothing : findsOneWidget,
  );
}

/// Whether [target] shows whole in the popover's scroll.
bool _showsInScroll(WidgetTester tester, Finder target) {
  final view = tester.getRect(_scroll);
  final rect = tester.getRect(target);
  return rect.top >= view.top - 0.5 && rect.bottom <= view.bottom + 0.5;
}

/// Whether [node] is built below [element].
bool _isUnder(FocusNode? node, Element element) {
  var found = false;
  node?.context?.visitAncestorElements((ancestor) {
    found = identical(ancestor, element);
    return !found;
  });
  return found;
}

/// Whether primary focus sits inside [target].
bool _hasFocusIn(Finder target) => _isUnder(_focused, target.evaluate().single);

Widget get _rows => Column(children: [for (var i = 0; i < 100; i++) _Row(i)]);

/// [child] 1000 px down a content that goes on below it.
Widget _farDown(Widget child) => Column(
  children: [const SizedBox(height: 1000), child, const SizedBox(height: 1000)],
);

Widget _list({Key? key}) => SizedBox(
  height: 60,
  child: SingleChildScrollView(key: key, child: _rows),
);

Widget _withRows(Widget child) => Column(children: [child, _rows]);

/// The key of the page's own list in [_besidePageList].
const Key _pageList = ValueKey('page list');

/// [child] above a list that takes the page's primary controller.
Widget _besidePageList(Widget child) => Column(
  children: [
    child,
    Expanded(
      child: SingleChildScrollView(key: _pageList, primary: true, child: _rows),
    ),
  ],
);

ScrollController _primaryOf(WidgetTester tester) =>
    PrimaryScrollController.of(tester.element(find.byKey(_pageList)));

StratumLinkText get _link => StratumLinkText(text: 'More', onPressed: () {});

StratumPopover _popoverWith({
  int buttons = 0,
  bool hasNegative = true,
  String? title = _title,
  String? description = 'Description',
  Widget? link,
  Widget? content,
}) => StratumPopover(
  title: title,
  description: description,
  link: link,
  content: content,
  primaryLabel: buttons > 0 ? _lastButton : null,
  secondaryLabel: buttons > 1 ? 'Two' : null,
  tertiaryLabel: buttons > 2 ? 'Three' : null,
  negativeLabel: buttons > 3 && hasNegative ? _firstButton : null,
  onPrimaryPressed: () {},
  onSecondaryPressed: () {},
  onTertiaryPressed: () {},
  onNegativePressed: () {},
);

Widget _app(
  Widget child, {
  Alignment alignment = Alignment.topCenter,
  double textScale = 2,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: Align(alignment: alignment, child: child),
      ),
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized().addPersistentFrameCallback(
    (_) => _onPainted?.call(),
  );
  late StratumOverlayController controller;

  setUp(() => controller = StratumOverlayController());
  tearDown(() {
    _onPainted = null;
    controller.dispose();
  });

  Widget container(StratumPopover popover) => StratumPopoverContainer(
    triggerLabel: 'Open',
    controller: controller,
    popover: popover,
    child: const Focus(child: SizedBox.square(dimension: 48)),
  );

  void view(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Future<void> openAt(
    WidgetTester tester,
    Size size,
    StratumPopover popover,
  ) async {
    view(tester, size);
    await tester.pumpWidget(_app(container(popover)));
    controller.open();
    await tester.pumpAndSettle();
  }

  /// Runs [check] after this frame and each one that follows until none is
  /// scheduled.
  Future<void> eachFrame(WidgetTester tester, VoidCallback check) async {
    check();
    while (tester.binding.hasScheduledFrame) {
      await tester.pump(_frame);
      check();
    }
  }

  /// Shows [popover] in a view of [size], runs [check] after each frame, and
  /// returns the place each frame painted.
  Future<List<_Place>> change(
    WidgetTester tester,
    StratumPopover popover, {
    Size? size,
    VoidCallback? check,
  }) => _painted(() => _read(tester), () async {
    if (size != null) view(tester, size);
    await tester.pumpWidget(_app(container(popover)));
    await eachFrame(tester, () => check?.call());
  });

  Future<void> scrollTo(WidgetTester tester, double offset) async {
    _position(tester).jumpTo(offset);
    await tester.pumpAndSettle();
    expect(_position(tester).pixels, offset);
  }

  /// Moves focus by Tab, so it shows, to the button [label]; from the start of
  /// the popover when focus sits on a button that may lie past it.
  Future<FocusNode> focusButton(WidgetTester tester, String label) async {
    final isOnButton =
        _focused?.context?.findAncestorWidgetOfExactType<StratumButton>() !=
        null;
    if (isOnButton) {
      FocusManager.instance.rootScope.descendants
          .firstWhere((node) => node.debugLabel == _popoverItself)
          .requestFocus();
      await tester.pumpAndSettle();
    }
    for (var i = 0; i < 8 && !_hasFocusIn(_button(label)); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(_hasFocusIn(_button(label)), isTrue);
    return _focused!;
  }

  Iterable<FocusNode> scrollNodes() =>
      FocusManager.instance.rootScope.descendants.where(
        (node) =>
            node.debugLabel == _scrollLabel &&
            node.ancestors.any((above) => above.debugLabel == _popoverItself),
      );

  Future<FocusNode> focusScroll(WidgetTester tester) async {
    final node = scrollNodes().single..requestFocus();
    await tester.pumpAndSettle();
    expect(node.hasPrimaryFocus, isTrue);
    return node;
  }

  /// Sends [key], an arrow with the modifier Flutter scrolls by, which is none
  /// on web.
  Future<void> sendScrollKey(
    WidgetTester tester,
    LogicalKeyboardKey key,
  ) async {
    final needsModifier =
        !kIsWeb &&
        (key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp);
    final modifier = defaultTargetPlatform == TargetPlatform.macOS
        ? LogicalKeyboardKey.metaLeft
        : LogicalKeyboardKey.controlLeft;
    if (needsModifier) await tester.sendKeyDownEvent(modifier);
    await tester.sendKeyEvent(key);
    if (needsModifier) await tester.sendKeyUpEvent(modifier);
  }

  /// Sends [key] and lets what it moves come to rest.
  Future<void> pressScrollKey(
    WidgetTester tester,
    LogicalKeyboardKey key,
  ) async {
    await sendScrollKey(tester, key);
    await tester.pumpAndSettle();
  }

  /// [down], then [up], moves [popover] and leaves each of [still].
  Future<void> expectKeysMove(
    WidgetTester tester,
    ScrollPosition popover, {
    required List<ScrollPosition> still,
    LogicalKeyboardKey down = LogicalKeyboardKey.pageDown,
    LogicalKeyboardKey up = LogicalKeyboardKey.pageUp,
  }) async {
    // Off both ends, so either key could move any of them.
    for (final position in [popover, ...still]) {
      position.jumpTo(10);
    }
    await tester.pumpAndSettle();

    await pressScrollKey(tester, down);
    final moved = popover.pixels;
    expect(moved, greaterThan(10));
    expect([for (final position in still) position.pixels], everyElement(10));

    await pressScrollKey(tester, up);
    expect(popover.pixels, lessThan(moved));
    expect([for (final position in still) position.pixels], everyElement(10));
  }

  group('StratumPopover place', () {
    for (final (name, from, to) in [
      (
        'buttons that stay in place are added',
        (layout: _Buttons.none, buttons: 0, size: _short),
        (layout: _Buttons.pinned, buttons: 1, size: _short),
      ),
      (
        'buttons that scroll with the content are added',
        (layout: _Buttons.none, buttons: 0, size: _short),
        (layout: _Buttons.joined, buttons: 4, size: _short),
      ),
      (
        'a longer button row joins the scroll',
        (layout: _Buttons.pinned, buttons: 1, size: _short),
        (layout: _Buttons.joined, buttons: 4, size: _short),
      ),
      (
        'the buttons are removed',
        (layout: _Buttons.joined, buttons: 4, size: _short),
        (layout: _Buttons.none, buttons: 0, size: _short),
      ),
      (
        'a shorter window joins the row to the scroll',
        (layout: _Buttons.pinned, buttons: 4, size: _tall),
        (layout: _Buttons.joined, buttons: 4, size: _short),
      ),
      (
        'a taller window pins the row again',
        (layout: _Buttons.joined, buttons: 4, size: _short),
        (layout: _Buttons.pinned, buttons: 4, size: _tall),
      ),
    ]) {
      testWidgets('the line at the top stays there when $name', (tester) async {
        await openAt(
          tester,
          from.size,
          _popoverWith(buttons: from.buttons, content: _rows),
        );
        _expectLayout(tester, from.layout);
        await scrollTo(tester, _offset);
        final before = _read(tester);
        expect(before.row, isNot(0));

        final painted = await change(
          tester,
          _popoverWith(buttons: to.buttons, content: _rows),
          size: to.size,
        );

        _expectPlace(painted, before);
        _expectLayout(tester, to.layout);
        expect(tester.takeException(), isNull);
      }, variant: _platforms);
    }

    testWidgets('a place past the new end shows the end of the content', (
      tester,
    ) async {
      await openAt(tester, _short, _popoverWith(buttons: 4, content: _rows));
      _expectLayout(tester, _Buttons.joined);
      await scrollTo(tester, _position(tester).maxScrollExtent);

      final painted = await change(tester, _popoverWith(content: _rows));

      final end = _position(tester).maxScrollExtent;
      expect(end, greaterThan(0));
      _expectOffset(painted, end);
    }, variant: _platforms);

    testWidgets('tall buttons just added paint nothing past their room', (
      tester,
    ) async {
      await openAt(tester, _short, _popoverWith(content: _rows));

      await tester.pumpWidget(
        _app(container(_popoverWith(buttons: 4, content: _rows))),
      );

      final popover = tester.getRect(_popover);
      final scroll = tester.getRect(_scroll);
      expect(
        tester.getRect(_button(_lastButton)).bottom,
        greaterThan(popover.bottom),
      );
      expect(
        _popover,
        paints
          // The scroll's own clip.
          ..clipRect()
          ..clipRect(
            rect: Rect.fromLTRB(
              scroll.left,
              scroll.bottom,
              scroll.right,
              popover.bottom - _inset,
            ).shift(-popover.topLeft),
          ),
      );
    }, variant: _platforms);

    testWidgets(
      'a fling under way when the buttons are added keeps the place and '
      'throws nothing',
      (tester) async {
        await openAt(tester, _short, _popoverWith(content: _rows));
        await scrollTo(tester, _offset);
        await tester.fling(_scroll, const Offset(0, -100), 1000);
        await tester.pump(_frame);
        final start = _position(tester).pixels;
        await tester.pump(_frame);
        final before = _position(tester).pixels;
        expect(before, greaterThan(start));

        await tester.pumpWidget(
          _app(container(_popoverWith(buttons: 4, content: _rows))),
          duration: _frame,
        );

        expect(
          (_position(tester).pixels - before).abs(),
          lessThanOrEqualTo(before - start),
        );
        await tester.pumpAndSettle();
        _expectLayout(tester, _Buttons.joined);
        expect(_position(tester).pixels, greaterThanOrEqualTo(before));
        expect(tester.takeException(), isNull);
      },
      variant: _platforms,
    );
  });

  group('StratumPopover button focus', () {
    testWidgets(
      'keyboard and focus: a focused button that a shorter window puts out of '
      'view scrolls in, and no further',
      (tester) async {
        final popover = _popoverWith(buttons: 4, content: _rows);
        await openAt(tester, _tall, popover);
        _expectLayout(tester, _Buttons.pinned);
        await scrollTo(tester, _offset);
        final button = await focusButton(tester, _lastButton);

        await change(
          tester,
          popover,
          size: _short,
          check: () => expect(_focused, same(button)),
        );

        _expectLayout(tester, _Buttons.joined);
        expect(_showsInScroll(tester, _button(_lastButton)), isTrue);
        expect(
          tester.getRect(_button(_lastButton)).bottom,
          moreOrLessEquals(tester.getRect(_scroll).bottom, epsilon: 1),
        );
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a focused button that stays in view moves nothing',
      (tester) async {
        final popover = _popoverWith(buttons: 4, content: _rows);
        await openAt(tester, _tall, popover);
        final rowBottom = tester.getRect(_button(_lastButton)).bottom;
        final row = rowBottom - tester.getRect(_button(_firstButton)).top;
        final limit = rowBottom + _inset - tester.getRect(_scroll).top;
        // The window whose popover is twice as tall as its button row.
        final flip = _tall.height - limit + 2 * (row + _inset);
        view(tester, Size(_tall.width, flip + 1));
        await tester.pumpAndSettle();
        _expectLayout(tester, _Buttons.pinned);
        final offset = _position(tester).maxScrollExtent - 10;
        await scrollTo(tester, offset);
        final button = await focusButton(tester, _firstButton);

        final painted = await change(
          tester,
          popover,
          size: Size(_tall.width, flip - 1),
          check: () => expect(_focused, same(button)),
        );

        _expectOffset(painted, offset);
        _expectLayout(tester, _Buttons.joined);
        expect(_showsInScroll(tester, _button(_firstButton)), isTrue);
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a focused button that a taller window brought into '
      'view scrolls in when a shorter one hides it again',
      (tester) async {
        final popover = _popoverWith(buttons: 4, content: _rows);
        await openAt(tester, _short, popover);
        final button = await focusButton(tester, _lastButton);
        await scrollTo(tester, _offset);
        await change(tester, popover, size: _tall);
        _expectLayout(tester, _Buttons.pinned);

        await change(tester, popover, size: _short);

        _expectLayout(tester, _Buttons.joined);
        expect(_focused, same(button));
        expect(_showsInScroll(tester, _button(_lastButton)), isTrue);
      },
      variant: _platforms,
    );

    testWidgets(
      'text scale: a focused button that a larger text size puts out of view '
      'scrolls in',
      (tester) async {
        final scale = ValueNotifier<double>(1);
        addTearDown(scale.dispose);
        // With no title and no description, only the buttons rebuild. Half of
        // this window's popover lies between the heights of the row at the two
        // text sizes.
        final popover = container(
          _popoverWith(
            buttons: 4,
            title: null,
            description: null,
            content: _rows,
          ),
        );
        view(tester, const Size(640, 540));
        await tester.pumpWidget(
          ValueListenableBuilder(
            valueListenable: scale,
            builder: (_, scale, _) => _app(popover, textScale: scale),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        _expectLayout(tester, _Buttons.pinned);
        final button = await focusButton(tester, _lastButton);

        scale.value = 2;
        await tester.pump();
        await eachFrame(tester, () => expect(_focused, same(button)));

        _expectLayout(tester, _Buttons.joined);
        expect(_showsInScroll(tester, _button(_lastButton)), isTrue);
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a focused button that content growing by itself '
      'puts out of view scrolls in',
      (tester) async {
        final height = ValueNotifier<double>(1000);
        addTearDown(height.dispose);
        final content = ValueListenableBuilder(
          valueListenable: height,
          builder: (_, height, _) => SizedBox(height: height),
        );
        await openAt(
          tester,
          _short,
          _popoverWith(buttons: 4, content: content),
        );
        _expectLayout(tester, _Buttons.joined);
        final button = await focusButton(tester, _lastButton);

        height.value = 1200;
        await tester.pumpAndSettle();

        expect(_focused, same(button));
        expect(_showsInScroll(tester, _button(_lastButton)), isTrue);
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a button brought into view leaves the page behind '
      'still',
      (tester) async {
        const pageOffset = 100.0;
        final page = ScrollController();
        addTearDown(page.dispose);
        // The page ends above the popover's lower part, so a reveal that
        // reached it would scroll it.
        Widget build() => _app(
          SizedBox(
            height: 150,
            child: SingleChildScrollView(
              controller: page,
              child: Column(
                children: [
                  const SizedBox(height: pageOffset),
                  container(_popoverWith(buttons: 4, content: _rows)),
                  const SizedBox(height: 3000),
                ],
              ),
            ),
          ),
        );
        view(tester, _tall);
        await tester.pumpWidget(build());
        page.jumpTo(pageOffset);
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();
        await scrollTo(tester, _offset);
        await focusButton(tester, _lastButton);
        page.jumpTo(pageOffset);
        await tester.pumpAndSettle();

        view(tester, _short);
        await tester.pump();
        await eachFrame(tester, () => expect(page.offset, pageOffset));

        _expectLayout(tester, _Buttons.joined);
        expect(_showsInScroll(tester, _button(_lastButton)), isTrue);
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a popover flipped above its trigger keeps its place '
      'and the focused button through a resize',
      (tester) async {
        final popover = _popoverWith(buttons: 4, content: _rows);
        Widget build() =>
            _app(container(popover), alignment: Alignment.bottomCenter);
        view(tester, _tall);
        await tester.pumpWidget(build());
        controller.open();
        await tester.pumpAndSettle();
        _expectLayout(tester, _Buttons.pinned);
        await scrollTo(tester, _offset);
        final button = await focusButton(tester, _lastButton);
        final before = _read(tester);

        final painted = await _painted(() => _read(tester), () async {
          view(tester, Size(_tall.width, _tall.height - 40));
          await tester.pumpWidget(build());
          await eachFrame(tester, () => expect(_focused, same(button)));
        });

        _expectPlace(painted, before);
        _expectLayout(tester, _Buttons.pinned);
        expect(tester.takeException(), isNull);
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a focused button already scrolled out of view does '
      'not pull the popover to it',
      (tester) async {
        await openAt(tester, _short, _popoverWith(buttons: 4, content: _rows));
        _expectLayout(tester, _Buttons.joined);
        final button = await focusButton(tester, _lastButton);
        await scrollTo(tester, _offset);

        final painted = await change(
          tester,
          _popoverWith(buttons: 4, hasNegative: false, content: _rows),
          check: () => expect(_focused, same(button)),
        );

        _expectOffset(painted, _offset);
        _expectLayout(tester, _Buttons.joined);
      },
      variant: _platforms,
    );
  });

  group('StratumPopover content focus', () {
    final link = find.byType(StratumLinkText);

    /// Moves focus by Tab, so it shows, to the link, which then stands at the
    /// end of the scroll.
    Future<void> tabToLink(WidgetTester tester) async {
      for (var i = 0; i < 4 && !_hasFocusIn(link); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(_hasFocusIn(link), isTrue);
      expect(_showsInScroll(tester, link), isTrue);
    }

    for (final (name, before, after) in [
      (
        'a shorter window',
        (buttons: 1, size: _tall),
        (buttons: 1, size: _short),
      ),
      ('new buttons', (buttons: 0, size: _tall), (buttons: 2, size: _tall)),
    ]) {
      testWidgets(
        'keyboard and focus: a focused link that $name puts out of view '
        'scrolls in, and no further',
        (tester) async {
          StratumPopover popover(int buttons) =>
              _popoverWith(buttons: buttons, content: _farDown(_link));
          await openAt(tester, before.size, popover(before.buttons));
          await tabToLink(tester);
          final focused = _focused;

          await change(
            tester,
            popover(after.buttons),
            size: after.size,
            check: () => expect(_focused, same(focused)),
          );

          expect(
            tester.getRect(link).bottom,
            moreOrLessEquals(tester.getRect(_scroll).bottom, epsilon: 1),
          );
        },
        variant: _platforms,
      );
    }

    testWidgets(
      'keyboard and focus: a focused link the reader scrolled out of view does '
      'not pull the popover to it',
      (tester) async {
        final popover = _popoverWith(buttons: 1, content: _farDown(_link));
        await openAt(tester, _tall, popover);
        await tabToLink(tester);
        await scrollTo(tester, 0);

        final painted = await change(tester, popover, size: _short);

        _expectOffset(painted, 0);
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a focused link the reader scrolled out of a list in '
      'the content does not pull the popover to it',
      (tester) async {
        final list = ScrollController();
        addTearDown(list.dispose);
        final popover = _popoverWith(
          buttons: 1,
          content: Column(
            children: [
              const SizedBox(height: 400),
              SizedBox(
                height: 60,
                child: SingleChildScrollView(
                  controller: list,
                  child: Column(children: [_link, _rows]),
                ),
              ),
              _rows,
            ],
          ),
        );
        await openAt(tester, _tall, popover);
        // By a key on both platforms, so the ring shows.
        await focusButton(tester, _lastButton);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(link), isTrue);
        list.jumpTo(100);
        await tester.pumpAndSettle();

        view(tester, _short);
        await tester.pumpWidget(_app(container(popover)));
        await tester.pumpAndSettle();

        // Read here, since a resize gives the scroll a new position.
        final popoverScroll = tester.state<ScrollableState>(_scroll.first);
        expect(popoverScroll.position.pixels, 0);
      },
      variant: _platforms,
    );

    for (final (name, above, fills) in [
      ('that still fills the view keeps the place', 0.0, true),
      ('put below the view scrolls to its start', 300.0, false),
    ]) {
      testWidgets(
        'keyboard and focus: a focused control taller than a shorter window '
        '$name',
        (tester) async {
          const tall = Key('tall');
          final popover = _popoverWith(
            buttons: 1,
            content: Column(
              children: [
                SizedBox(height: above),
                const Focus(child: SizedBox(key: tall, height: 300)),
                _rows,
              ],
            ),
          );
          await openAt(tester, _tall, popover);
          // By a key, so the ring shows.
          await focusButton(tester, _lastButton);
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.pumpAndSettle();
          final control = find.byKey(tall);
          expect(_focused, same(Focus.of(tester.element(control))));
          expect(_position(tester).pixels, 0);

          await change(tester, popover, size: _short);

          final view = tester.getRect(_scroll);
          expect(view.height, lessThan(300));
          fills
              ? expect(_position(tester).pixels, 0)
              : expect(
                  tester.getRect(control).top,
                  moreOrLessEquals(view.top, epsilon: 1),
                );
        },
        variant: _platforms,
      );
    }

    testWidgets(
      'keyboard and focus: a link with focus and no ring holds no place',
      (tester) async {
        final popover = _popoverWith(
          buttons: 1,
          content: Column(
            children: [const SizedBox(height: 400), _link, _rows],
          ),
        );
        await openAt(tester, _tall, popover);
        // A press hides the ring; before any input a desktop shows it.
        await tester.tap(find.text(_title));
        final element = link.evaluate().single;
        FocusManager.instance.rootScope.traversalDescendants
            .firstWhere((node) => _isUnder(node, element))
            .requestFocus();
        await tester.pumpAndSettle();
        expect(_hasFocusIn(link), isTrue);
        expect(_showsInScroll(tester, link), isTrue);

        final painted = await change(tester, popover, size: _short);

        _expectOffset(painted, 0);
        expect(_showsInScroll(tester, link), isFalse);
      },
      variant: _platforms,
    );
  });

  group('StratumPopover opening', () {
    /// Opens [popover] in a view of [size], and expects the top of its content
    /// from the first painted frame on.
    Future<void> openAtTop(
      WidgetTester tester,
      Size size,
      StratumPopover popover,
    ) async {
      view(tester, size);
      await tester.pumpWidget(_app(container(popover)));
      final moves = <FocusNode?>[];
      void track() => moves.add(_focused);
      FocusManager.instance.addListener(track);
      addTearDown(() => FocusManager.instance.removeListener(track));

      final painted = await _painted(
        () => (
          _position(tester).pixels,
          _showsInScroll(tester, find.text(_title)),
        ),
        () async {
          controller.open();
          await tester.pumpAndSettle();
        },
      );

      expect(painted.toSet(), {(0.0, true)});
      expect(moves, hasLength(1), reason: 'focus moves once');
    }

    /// Expects focus on the scroll where the platform gives it one, else on
    /// the popover itself.
    void expectFocusAtTheTop() => expect(
      _focused?.debugLabel,
      defaultTargetPlatform == TargetPlatform.android
          ? _popoverItself
          : _scrollLabel,
    );

    Future<void> tabTo(WidgetTester tester, Finder target) async {
      if (defaultTargetPlatform != TargetPlatform.android) return;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(target), isTrue);
      expect(_showsInScroll(tester, target), isTrue);
    }

    testWidgets(
      'keyboard and focus: a tall popover opens at its top, with focus where '
      'reading starts',
      (tester) async {
        await openAtTop(
          tester,
          _short,
          _popoverWith(buttons: 4, content: _rows),
        );

        _expectLayout(tester, _Buttons.joined);
        expectFocusAtTheTop();
        await tabTo(tester, _button(_firstButton));
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a tall popover whose first control lies far down '
      'its content opens at its top',
      (tester) async {
        const box = Key('box');
        await openAtTop(
          tester,
          _short,
          _popoverWith(
            buttons: 4,
            content: _farDown(
              const SizedBox(
                key: box,
                child: Focus(child: SizedBox.square(dimension: 40)),
              ),
            ),
          ),
        );

        _expectLayout(tester, _Buttons.joined);
        expectFocusAtTheTop();
        await tabTo(tester, find.byKey(box));
      },
      variant: _platforms,
    );

    for (final (platform, name) in [
      (TargetPlatform.android, 'keeps focus on it on a touch platform'),
      (TargetPlatform.macOS, 'starts focus on its scroll on desktop'),
    ]) {
      testWidgets(
        'keyboard and focus: a tall popover whose first control shows $name',
        (tester) async {
          await openAtTop(
            tester,
            _short,
            _popoverWith(
              buttons: 4,
              description: null,
              link: _link,
              content: _rows,
            ),
          );

          _expectLayout(tester, _Buttons.joined);
          final link = find.byType(StratumLinkText);
          expect(_showsInScroll(tester, link), isTrue);
          final isTouch = platform == TargetPlatform.android;
          expect(_hasFocusIn(link), isTouch);
          if (!isTouch) expect(_focused?.debugLabel, _scrollLabel);
        },
        variant: TargetPlatformVariant.only(platform),
      );
    }

    for (final (name, content, startsOnLink) in [
      ('at the top', Column(children: [_link, _rows]), true),
      ('far down', _farDown(_link), false),
    ]) {
      testWidgets(
        'keyboard and focus: a popover with a link $name opened again while it '
        'fades out opens at its top, with focus where reading starts',
        (tester) async {
          await openAt(tester, _short, _popoverWith(content: content));
          await scrollTo(tester, _offset);

          for (var frames = 0; frames <= 3; frames++) {
            _position(tester).jumpTo(_offset);
            await tester.pumpAndSettle();
            controller.close();
            for (var i = 0; i < frames; i++) {
              await tester.pump(_frame);
            }
            expect(_popover, findsOneWidget);

            final painted = await _painted(() => _read(tester), () async {
              controller.open();
              await tester.pumpAndSettle();
            });

            _expectOffset(painted, 0);
            startsOnLink
                ? expect(_hasFocusIn(find.byType(StratumLinkText)), isTrue)
                : expectFocusAtTheTop();
          }
        },
        variant: _platforms,
      );
    }

    testWidgets(
      'keyboard and focus: a tall popover open from the start leaves focus '
      'outside',
      (tester) async {
        controller.open();
        view(tester, _short);
        await tester.pumpWidget(
          _app(container(_popoverWith(buttons: 4, content: _farDown(_link)))),
        );
        await tester.pumpAndSettle();

        _expectLayout(tester, _Buttons.joined);
        expect(_hasFocusIn(_popover), isFalse);
        expect(_focused?.debugLabel, isNot(_popoverItself));
      },
      variant: _platforms,
    );

    testWidgets(
      'a tall popover opens at its top again in a page that stores its scrolls',
      (tester) async {
        view(tester, _short);
        await tester.pumpWidget(
          _app(
            KeyedSubtree(
              key: const PageStorageKey('page'),
              child: container(_popoverWith(content: _rows)),
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        await scrollTo(tester, _offset);
        controller.close();
        await tester.pumpAndSettle();

        final painted = await _painted(() => _read(tester), () async {
          controller.open();
          await tester.pumpAndSettle();
        });

        _expectOffset(painted, 0);
      },
      variant: _platforms,
    );

    testWidgets(
      'a list of the content that stores its scroll keeps it from one opening '
      'to the next',
      (tester) async {
        await openAt(
          tester,
          _short,
          StratumPopover(content: _list(key: const PageStorageKey('list'))),
        );
        _listPosition(tester).jumpTo(_offset);
        await tester.pumpAndSettle();

        controller.close();
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();

        expect(_listPosition(tester).pixels, _offset);
      },
      variant: _platforms,
    );

    testWidgets(
      'a list with no key of its own keeps its scroll from one opening to the '
      'next in a page that stores its scrolls',
      (tester) async {
        view(tester, _short);
        await tester.pumpWidget(
          _app(
            KeyedSubtree(
              key: const PageStorageKey('page'),
              child: container(StratumPopover(content: _list())),
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        _listPosition(tester).jumpTo(_offset);
        await tester.pumpAndSettle();

        controller.close();
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();

        expect(_listPosition(tester).pixels, _offset);
      },
      variant: _platforms,
    );

    testWidgets(
      'a list opens at its top after the list of another popover with the same '
      'key was scrolled',
      (tester) async {
        final other = StratumOverlayController();
        addTearDown(other.dispose);
        view(tester, _short);
        await tester.pumpWidget(
          _app(
            Row(
              children: [
                for (final (name, opener) in [
                  ('first', controller),
                  ('second', other),
                ])
                  KeyedSubtree(
                    key: PageStorageKey(name),
                    child: StratumPopoverContainer(
                      triggerLabel: 'Open',
                      controller: opener,
                      popover: StratumPopover(
                        content: _list(key: const PageStorageKey('list')),
                      ),
                      child: const SizedBox.square(dimension: 48),
                    ),
                  ),
              ],
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        _listPosition(tester).jumpTo(_offset);
        await tester.pumpAndSettle();
        controller.close();
        await tester.pumpAndSettle();

        other.open();
        await tester.pumpAndSettle();

        expect(_listPosition(tester).pixels, 0);
      },
      variant: _platforms,
    );

    testWidgets(
      'a list of the page starts at its top after the list of a popover with '
      'the same key was scrolled',
      (tester) async {
        const list = PageStorageKey('list');
        Widget page({required bool showsList}) => _app(
          Column(
            children: [
              KeyedSubtree(
                key: const PageStorageKey('bar'),
                child: container(StratumPopover(content: _list(key: list))),
              ),
              if (showsList) _list(key: list),
            ],
          ),
        );
        view(tester, _short);
        await tester.pumpWidget(page(showsList: false));
        controller.open();
        await tester.pumpAndSettle();
        _listPosition(tester).jumpTo(_offset);
        await tester.pumpAndSettle();
        controller.close();
        await tester.pumpAndSettle();

        await tester.pumpWidget(page(showsList: true));

        expect(
          tester
              .state<ScrollableState>(find.byType(Scrollable))
              .position
              .pixels,
          0,
        );
      },
      variant: _platforms,
    );

    testWidgets(
      'a page reads its own offset and keeps its place while a popover beside '
      'its list is open and scrolls',
      (tester) async {
        view(tester, _short);
        await tester.pumpWidget(
          _app(
            _besidePageList(
              container(StratumPopover(content: _withRows(_list()))),
            ),
          ),
        );
        final primary = _primaryOf(tester)..jumpTo(10);
        controller.open();
        await tester.pumpAndSettle();

        final popover = tester.state<ScrollableState>(_scroll.first).position
          ..jumpTo(_offset);
        _listPosition(tester).jumpTo(_offset);
        await tester.pumpAndSettle();

        expect(popover.pixels, _offset);
        expect(_listPosition(tester).pixels, _offset);
        expect(primary.offset, 10);
      },
      variant: _platforms,
    );

    testWidgets(
      'a tall popover with no container stands at its top again and leaves the '
      "page's offset alone",
      (tester) async {
        Widget page({required bool showsPopover}) => _app(
          KeyedSubtree(
            key: const PageStorageKey('page'),
            child: _besidePageList(
              SizedBox(
                height: 150,
                child: showsPopover ? _popoverWith(content: _rows) : null,
              ),
            ),
          ),
        );
        view(tester, _short);
        await tester.pumpWidget(page(showsPopover: true));
        final primary = _primaryOf(tester)..jumpTo(10);
        await scrollTo(tester, _offset);
        expect(primary.offset, 10);

        await tester.pumpWidget(page(showsPopover: false));
        await tester.pumpWidget(page(showsPopover: true));

        expect(_position(tester).pixels, 0);
      },
      variant: _platforms,
    );

    for (final name in ['a pinned button', 'the popover itself']) {
      testWidgets(
        'keyboard and focus: Page Down on $name scrolls the popover and not '
        'the page',
        (tester) async {
          view(tester, _short);
          await tester.pumpWidget(
            _app(
              _besidePageList(
                container(_popoverWith(buttons: 1, content: _rows)),
              ),
            ),
          );
          controller.open();
          await tester.pumpAndSettle();
          if (name == 'the popover itself') {
            FocusManager.instance.rootScope.descendants
                .firstWhere((node) => node.debugLabel == _popoverItself)
                .requestFocus();
            await tester.pumpAndSettle();
          } else {
            await focusButton(tester, _lastButton);
          }

          await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
          await tester.pumpAndSettle();

          expect(_position(tester).pixels, greaterThan(0));
          expect(_primaryOf(tester).offset, 0);
        },
        variant: _platforms,
      );
    }

    for (final name in ['a pinned button', 'the popover itself']) {
      /// Opens a popover of [content] from inside the list on [page], with
      /// focus on [name].
      Future<void> openInList(
        WidgetTester tester,
        ScrollController page, {
        Widget? content,
      }) async {
        view(tester, _short);
        await tester.pumpWidget(
          _app(
            scrollingPage(
              page,
              Align(
                alignment: Alignment.topCenter,
                child: container(
                  _popoverWith(buttons: 1, description: null, content: content),
                ),
              ),
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        if (name == 'the popover itself') {
          FocusManager.instance.rootScope.descendants
              .firstWhere((node) => node.debugLabel == _popoverItself)
              .requestFocus();
          await tester.pumpAndSettle();
        } else {
          await focusButton(tester, _lastButton);
        }
      }

      for (final (keys, down, up) in [
        (
          'Page Down and Page Up',
          LogicalKeyboardKey.pageDown,
          LogicalKeyboardKey.pageUp,
        ),
        (
          'the arrows that scroll',
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowUp,
        ),
      ]) {
        testWidgets(
          'keyboard and focus: $keys on $name scroll the popover and not the '
          'list its trigger sits in',
          (tester) async {
            final page = pageController();
            await openInList(tester, page, content: _rows);

            await expectKeysMove(
              tester,
              _position(tester),
              still: [page.position],
              down: down,
              up: up,
            );
          },
          variant: _platforms,
        );
      }

      testWidgets(
        'reduced motion: scroll keys on $name jump the popover, and only then',
        (tester) async {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          await openInList(tester, pageController(), content: _rows);
          for (final key in [
            LogicalKeyboardKey.pageDown,
            LogicalKeyboardKey.arrowDown,
          ]) {
            _position(tester).jumpTo(0);
            await tester.pumpAndSettle();
            await sendScrollKey(tester, key);
            await tester.pump();
            final jumped = _position(tester).pixels;
            expect(jumped, greaterThan(0), reason: key.keyLabel);
            await tester.pumpAndSettle();
            expect(_position(tester).pixels, jumped, reason: key.keyLabel);
          }

          tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
          _position(tester).jumpTo(0);
          await tester.pumpAndSettle();
          await sendScrollKey(tester, LogicalKeyboardKey.pageDown);
          await tester.pump();
          expect(_position(tester).pixels, 0);
          await tester.pumpAndSettle();
          expect(_position(tester).pixels, greaterThan(0));
        },
        variant: _platforms,
      );

      testWidgets(
        'keyboard and focus: scroll keys on $name of a popover that fits leave '
        'the list its trigger sits in still',
        (tester) async {
          final page = pageController();
          await openInList(tester, page);
          expect(_position(tester).maxScrollExtent, 0);
          page.jumpTo(10);
          await tester.pumpAndSettle();

          for (final key in [
            LogicalKeyboardKey.pageDown,
            LogicalKeyboardKey.pageUp,
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.arrowUp,
          ]) {
            await pressScrollKey(tester, key);
            expect(page.offset, 10, reason: key.keyLabel);
          }
        },
        variant: _platforms,
      );
    }

    for (final (name, depth, below, desktopLabel) in [
      ('far down', 1000.0, 0.0, _popoverItself),
      ('just under the fold of', 100.0, 1000.0, _scrollLabel),
    ]) {
      testWidgets(
        'keyboard and focus: a popover whose first control lies $name a list '
        'in its content opens with that list at its top',
        (tester) async {
          final list = ScrollController();
          addTearDown(list.dispose);
          view(tester, _tall);
          await tester.pumpWidget(
            _app(
              container(
                StratumPopover(
                  content: Column(
                    children: [
                      SizedBox(
                        height: 60,
                        child: SingleChildScrollView(
                          controller: list,
                          child: Column(
                            children: [
                              SizedBox(height: depth),
                              _link,
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: below),
                    ],
                  ),
                ),
              ),
            ),
          );

          controller.open();
          await tester.pump();
          await eachFrame(tester, () => expect(list.offset, 0));

          expect(
            _focused?.debugLabel,
            defaultTargetPlatform == TargetPlatform.android
                ? _popoverItself
                : desktopLabel,
          );
        },
        variant: _platforms,
      );
    }

    for (final (name, layout, buttons) in [
      ('buttons that stay in place', _Buttons.pinned, 4),
      ('no buttons', _Buttons.none, 0),
    ]) {
      testWidgets(
        'keyboard and focus: a tall popover with $name and a link far down '
        'its content opens at its top',
        (tester) async {
          await openAtTop(
            tester,
            _tall,
            _popoverWith(buttons: buttons, content: _farDown(_link)),
          );

          _expectLayout(tester, layout);
          expectFocusAtTheTop();
          if (layout == _Buttons.none) {
            await tabTo(tester, find.byType(StratumLinkText));
          }
        },
        variant: _platforms,
      );
    }
  });

  group('StratumPopover Tab order', () {
    const after = Key('after');

    /// Opens a popover with two pinned buttons and a link far down its content,
    /// before a control of the page.
    Future<void> openLongPopover(WidgetTester tester) async {
      view(tester, _tall);
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              container(_popoverWith(buttons: 2, content: _farDown(_link))),
              const Focus(child: SizedBox.square(key: after, dimension: 10)),
            ],
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      _expectLayout(tester, _Buttons.pinned);
    }

    Future<void> tab(WidgetTester tester, {bool isBackward = false}) async {
      if (isBackward) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (isBackward) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
    }

    /// The control of the popover that has focus; null for any other node.
    String? focusedControl() {
      if (_hasFocusIn(find.byType(StratumLinkText))) return 'More';
      for (final label in ['Two', _lastButton]) {
        if (_hasFocusIn(_button(label))) return label;
      }
      return null;
    }

    testWidgets(
      'keyboard and focus: Tab visits a link far down, then the pinned '
      'buttons, each once, and moves on to the page',
      (tester) async {
        await openLongPopover(tester);

        final visited = <String?>[];
        for (var i = 0; i < 3; i++) {
          await tab(tester);
          visited.add(focusedControl());
        }
        expect(visited, ['More', 'Two', _lastButton]);

        await tab(tester);
        expect(_focused, same(Focus.of(tester.element(find.byKey(after)))));
        expect(controller.isOpen, isFalse);
      },
      variant: _platforms,
    );

    /// Opens a popover with two pinned buttons under [content], 160 px high.
    Future<void> openWith(WidgetTester tester, Widget content) => openAt(
      tester,
      _tall,
      _popoverWith(buttons: 2, content: SizedBox(height: 160, child: content)),
    );

    Widget control(String name) =>
        Focus(debugLabel: name, child: const SizedBox(width: 60, height: 60));

    testWidgets(
      'keyboard and focus: Shift+Tab visits a control in a pinned header once, '
      'after the rows below it',
      (tester) async {
        await openWith(
          tester,
          CustomScrollView(
            slivers: [
              PinnedHeaderSliver(child: control('header')),
              SliverToBoxAdapter(
                child: Column(
                  children: [for (var i = 0; i < 6; i++) control('row $i')],
                ),
              ),
            ],
          ),
        );
        await focusButton(tester, 'Two');

        final visited = <String?>[];
        for (var i = 0; i < 7; i++) {
          await tab(tester, isBackward: true);
          visited.add(_focused?.debugLabel);
        }

        expect(visited, [for (var i = 5; i >= 0; i--) 'row $i', 'header']);
      },
      variant: _platforms,
    );

    for (final (name, build) in [
      ('a list', ListView.builder),
      ('a layout list', ListViewLayout.builder),
    ]) {
      testWidgets(
        'keyboard and focus: Tab from a field $name keeps alive off screen '
        'brings the field back and goes to the row after it',
        (tester) async {
          final list = ScrollController();
          final field = FocusNode();
          final text = TextEditingController();
          addTearDown(list.dispose);
          addTearDown(field.dispose);
          addTearDown(text.dispose);
          await openWith(
            tester,
            build(
              controller: list,
              itemCount: 60,
              itemBuilder: (_, index) => index == 3
                  ? EditableText(
                      controller: text,
                      focusNode: field,
                      style: const TextStyle(fontSize: 8),
                      cursorColor: const Color(0xFF000000),
                      backgroundCursorColor: const Color(0xFF000000),
                    )
                  : control('row $index'),
            ),
          );
          field.requestFocus();
          await tester.pumpAndSettle();
          list.jumpTo(1200);
          await tester.pumpAndSettle();
          expect(field.rect.isFinite, isFalse);

          await tab(tester);

          expect(_focused?.debugLabel, 'row 4');
          expect(controller.isOpen, isTrue);
        },
        variant: _platforms,
      );
    }

    testWidgets(
      'keyboard and focus: Shift+Tab visits the pinned buttons, then a link '
      'far up, each once, and goes back to the trigger',
      (tester) async {
        await openLongPopover(tester);
        await focusButton(tester, _lastButton);

        final visited = <String?>[];
        for (var i = 0; i < 2; i++) {
          await tab(tester, isBackward: true);
          visited.add(focusedControl());
        }
        expect(visited, ['Two', 'More']);

        await tab(tester, isBackward: true);
        expect(focusedControl(), isNull);
        expect(_hasFocusIn(find.byType(StratumPopoverContainer)), isTrue);
        expect(controller.isOpen, isTrue);
      },
      variant: _platforms,
    );
  });

  group('StratumPopover with no control left', () {
    final words = List.filled(300, 'Words').join(' ');

    Future<void> removeButtons(WidgetTester tester) async {
      await change(
        tester,
        _popoverWith(description: words),
        check: () => expect(tester.takeException(), isNull),
      );
      expect(_position(tester).maxScrollExtent, greaterThan(0));
      expect(_focused?.debugLabel, _popoverItself);
    }

    testWidgets(
      'keyboard and focus: removing every button moves focus from a button to '
      'the popover itself',
      (tester) async {
        await openAt(
          tester,
          _short,
          _popoverWith(buttons: 4, description: words),
        );
        await focusButton(tester, _lastButton);

        await removeButtons(tester);
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: removing every button moves focus from the scroll '
      'to the popover itself',
      (tester) async {
        await openAt(
          tester,
          _short,
          _popoverWith(buttons: 4, description: words),
        );
        await focusScroll(tester);

        await removeButtons(tester);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('StratumPopover with its focused button gone', () {
    /// Opens a pinned popover with [content] at [_offset], with focus on the
    /// button that goes, and leaves it one other button.
    Future<void> removeFocusedButton(
      WidgetTester tester,
      Widget content,
    ) async {
      await openAt(tester, _tall, _popoverWith(buttons: 4, content: content));
      _expectLayout(tester, _Buttons.pinned);
      await focusButton(tester, _firstButton);
      await scrollTo(tester, _offset);

      final painted = await change(
        tester,
        _popoverWith(buttons: 1, content: content),
      );

      _expectLayout(tester, _Buttons.pinned);
      _expectOffset(painted, _offset);
    }

    testWidgets(
      'keyboard and focus: focus goes to no other control, and nothing scrolls',
      (tester) async {
        await removeFocusedButton(tester, _rows);

        expect(
          _focused?.debugLabel,
          defaultTargetPlatform == TargetPlatform.android
              ? _popoverItself
              : _scrollLabel,
        );
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a second Enter on a button that disables itself '
      'presses nothing',
      (tester) async {
        final pressed = <String>[];
        final isBusy = ValueNotifier(false);
        addTearDown(isBusy.dispose);
        view(tester, _tall);
        await tester.pumpWidget(
          _app(
            ValueListenableBuilder(
              valueListenable: isBusy,
              builder: (_, busy, _) => container(
                StratumPopover(
                  title: _title,
                  link: StratumLinkText(
                    text: 'More',
                    onPressed: () => pressed.add('More'),
                  ),
                  primaryLabel: _lastButton,
                  primaryClosesPopover: false,
                  onPrimaryPressed: busy
                      ? null
                      : () {
                          pressed.add(_lastButton);
                          isBusy.value = true;
                        },
                  secondaryLabel: 'Two',
                  secondaryClosesPopover: false,
                  onSecondaryPressed: () => pressed.add('Two'),
                ),
              ),
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        await focusButton(tester, _lastButton);

        for (var i = 0; i < 2; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
        }

        expect(pressed, [_lastButton]);
        expect(controller.isOpen, isTrue);
        // The popover fits, so its scroll takes no focus.
        expect(_focused?.debugLabel, _popoverItself);
      },
      variant: _platforms,
    );
  });

  group('StratumPopover inside the content of another', () {
    late StratumOverlayController inner;

    setUp(() => inner = StratumOverlayController());
    tearDown(() => inner.dispose());

    StratumPopover innerPopover() => StratumPopover(
      title: 'Inner',
      primaryLabel: 'Inner one',
      onPrimaryPressed: () {},
      secondaryLabel: 'Inner two',
      onSecondaryPressed: () {},
    );

    Widget opened() => StratumPopoverContainer(
      triggerLabel: 'Open inner',
      controller: inner,
      popover: innerPopover(),
      child: const Focus(child: SizedBox.square(dimension: 48)),
    );

    for (final (change, size) in [
      ('rebuild', _tall),
      ('resize', const Size(640, 860)),
    ]) {
      testWidgets(
        'keyboard and focus: a button of an open popover inside it keeps focus '
        'through a $change',
        (tester) async {
          Widget build() =>
              _app(container(_popoverWith(buttons: 1, content: opened())));
          view(tester, _tall);
          await tester.pumpWidget(build());
          controller.open();
          await tester.pumpAndSettle();
          inner.open();
          await tester.pumpAndSettle();
          final button = _focused;
          expect(
            button?.context
                ?.findAncestorWidgetOfExactType<StratumButton>()
                ?.label,
            'Inner two',
          );

          view(tester, size);
          if (size == _tall) await tester.pumpWidget(build());
          await tester.pump();
          await eachFrame(tester, () => expect(_focused, same(button)));

          expect(inner.isOpen, isTrue);
        },
        variant: _platforms,
      );
    }

    testWidgets(
      'keyboard and focus: Page Down and Page Up on a pinned button of a '
      'popover inside it scroll that popover alone',
      (tester) async {
        final page = pageController();
        view(tester, _tall);
        await tester.pumpWidget(
          _app(
            scrollingPage(
              page,
              Align(
                alignment: Alignment.topCenter,
                child: container(
                  _popoverWith(
                    content: _withRows(
                      StratumPopoverContainer(
                        triggerLabel: 'Open inner',
                        controller: inner,
                        popover: StratumPopover(
                          title: 'Inner',
                          content: _rows,
                          primaryLabel: 'Inner one',
                          onPrimaryPressed: () {},
                        ),
                        child: const Focus(
                          child: SizedBox.square(dimension: 48),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        inner.open();
        await tester.pumpAndSettle();
        final button = tester.element(
          find.widgetWithText(StratumButton, 'Inner one'),
        );
        FocusManager.instance.rootScope.traversalDescendants
            .firstWhere((node) => _isUnder(node, button))
            .requestFocus();
        await tester.pumpAndSettle();
        expect(_isUnder(_focused, button), isTrue);

        await expectKeysMove(
          tester,
          Scrollable.of(tester.element(find.text('Inner'))).position,
          still: [
            Scrollable.of(tester.element(find.text(_title))).position,
            page.position,
          ],
        );
      },
      variant: _platforms,
    );

    testWidgets(
      'keyboard and focus: a button of a popover drawn in its content keeps '
      'focus through a rebuild',
      (tester) async {
        Widget build() =>
            _app(container(StratumPopover(content: innerPopover())));
        view(tester, _tall);
        await tester.pumpWidget(build());
        controller.open();
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final button = _focused;
        expect(
          button?.context
              ?.findAncestorWidgetOfExactType<StratumButton>()
              ?.label,
          'Inner one',
        );

        await tester.pumpWidget(build());
        await eachFrame(tester, () => expect(_focused, same(button)));
      },
      variant: _platforms,
    );
  });

  testWidgets(
    'keyboard and focus: a popover drawn in a focus scope of the content '
    'leaves focus on no hidden node when its buttons go',
    (tester) async {
      Widget build(int buttons) => _app(
        container(
          StratumPopover(
            // Bounded, since only a popover with a room of its own scrolls.
            content: SizedBox(
              height: 400,
              child: FocusScope(child: _popoverWith(buttons: buttons)),
            ),
          ),
        ),
      );
      view(tester, _tall);
      await tester.pumpWidget(build(4));
      controller.open();
      await tester.pumpAndSettle();
      final button = tester.element(
        find.widgetWithText(StratumButton, _lastButton),
      );
      FocusManager.instance.rootScope.descendants
          .firstWhere(
            (node) =>
                node.canRequestFocus &&
                !node.skipTraversal &&
                _isUnder(node, button),
          )
          .requestFocus();
      await tester.pumpAndSettle();
      expect(_isUnder(_focused, button), isTrue);

      await tester.pumpWidget(build(0));
      await tester.pumpAndSettle();

      expect(_focused?.debugLabel, isNot('Popover stand-in'));
    },
    variant: _platforms,
  );

  group('StratumPopover with no container', () {
    const before = Key('before');
    const after = Key('after');
    final content = Column(children: [_link, _rows]);
    final words = List.filled(300, 'Words').join(' ');

    Widget page(StratumPopover popover) => _app(
      Column(
        children: [
          const Focus(child: SizedBox.square(key: before, dimension: 10)),
          Expanded(child: popover),
          const Focus(child: SizedBox.square(key: after, dimension: 10)),
        ],
      ),
    );

    FocusNode box(WidgetTester tester, Key key) =>
        Focus.of(tester.element(find.byKey(key)));

    for (final (name, from, to, button) in [
      (
        'every button goes',
        _popoverWith(buttons: 4, description: words),
        _popoverWith(description: words),
        _lastButton,
      ),
      (
        'its focused button goes',
        _popoverWith(buttons: 4, content: content),
        _popoverWith(buttons: 1, content: content),
        _firstButton,
      ),
    ]) {
      testWidgets('keyboard and focus: Tab goes on to the page when $name', (
        tester,
      ) async {
        view(tester, _tall);
        await tester.pumpWidget(page(from));
        await tester.pumpAndSettle();
        box(tester, before).requestFocus();
        await tester.pumpAndSettle();
        for (var i = 0; i < 9 && !_hasFocusIn(_button(button)); i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }
        expect(_hasFocusIn(_button(button)), isTrue);

        await tester.pumpWidget(page(to));
        await tester.pumpAndSettle();
        for (var i = 0; i < 3 && _focused != box(tester, after); i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }

        expect(_focused, same(box(tester, after)));
      }, variant: _platforms);
    }

    testWidgets(
      'keyboard and focus: Tab goes on to the page when every button goes from '
      'a popover whose scroll has focus',
      (tester) async {
        view(tester, _tall);
        await tester.pumpWidget(
          page(_popoverWith(buttons: 4, description: words)),
        );
        await tester.pumpAndSettle();
        final scroll = FocusManager.instance.rootScope.descendants.firstWhere(
          (node) => node.debugLabel == _scrollLabel,
        )..requestFocus();
        await tester.pumpAndSettle();
        expect(_focused, same(scroll));

        await tester.pumpWidget(page(_popoverWith(description: words)));
        await tester.pumpAndSettle();
        for (var i = 0; i < 3 && _focused != box(tester, after); i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }

        expect(_focused, same(box(tester, after)));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'keyboard and focus: a button that goes gives no focus to the scroll of '
      'the page',
      (tester) async {
        Widget build(int buttons) => _app(
          ContainerLayout(
            scroll: const Scroll(),
            child: Column(
              children: [
                SizedBox(height: 400, child: _popoverWith(buttons: buttons)),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        );
        view(tester, _tall);
        await tester.pumpWidget(build(4));
        await tester.pumpAndSettle();
        final button = tester.element(_button(_firstButton));
        final node =
            FocusManager.instance.rootScope.traversalDescendants.firstWhere(
              (node) => _isUnder(node, button),
            )..requestFocus();
        await tester.pumpAndSettle();
        expect(_focused, same(node));

        await tester.pumpWidget(build(1));
        await tester.pumpAndSettle();

        expect(_focused?.debugLabel, isNot(_scrollLabel));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  group('StratumPopover while focus is away', () {
    final words = List.filled(300, 'Words').join(' ');
    const outside = Key('outside');

    Widget page(StratumPopover popover) => _app(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          container(popover),
          const Focus(child: SizedBox.square(key: outside, dimension: 10)),
        ],
      ),
    );

    Future<void> openPage(WidgetTester tester) async {
      view(tester, _short);
      await tester.pumpWidget(
        page(_popoverWith(buttons: 4, description: words)),
      );
      controller.open();
      await tester.pumpAndSettle();
    }

    void pushDialog(WidgetTester tester, {ValueListenable<bool>? isLoading}) =>
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .push(
              PageRouteBuilder<void>(
                opaque: false,
                pageBuilder: (_, _, _) => ValueListenableBuilder(
                  valueListenable: isLoading ?? ValueNotifier(false),
                  builder: (_, isLoading, _) => isLoading
                      ? const SizedBox.expand()
                      : const Focus(
                          autofocus: true,
                          debugLabel: 'dialog',
                          child: SizedBox.expand(),
                        ),
                ),
              ),
            );

    /// Takes focus off the page, by a dialog or by an inactive window.
    Future<void> leave(WidgetTester tester, {required bool byDialog}) async {
      byDialog
          ? pushDialog(tester)
          : tester.binding.handleAppLifecycleStateChanged(
              AppLifecycleState.inactive,
            );
      await tester.pumpAndSettle();
    }

    Future<void> comeBack(WidgetTester tester, {required bool byDialog}) async {
      byDialog
          ? tester.state<NavigatorState>(find.byType(Navigator)).pop()
          : tester.binding.handleAppLifecycleStateChanged(
              AppLifecycleState.resumed,
            );
      await tester.pumpAndSettle();
    }

    /// Expects no frame of the change to move focus.
    Future<void> removeButtons(WidgetTester tester) async {
      final away = _focused;
      await tester.pumpWidget(page(_popoverWith(description: words)));
      await eachFrame(tester, () => expect(_focused, same(away)));
    }

    // A window that turns inactive takes focus on desktop only.
    for (final (name, byDialog, platforms) in [
      ('a dialog', true, _platforms),
      (
        'an inactive window',
        false,
        TargetPlatformVariant.only(TargetPlatform.macOS),
      ),
    ]) {
      testWidgets(
        'keyboard and focus: focus that comes back from $name goes to the '
        'popover itself when no control is left, and Escape gives it to the '
        'trigger',
        (tester) async {
          for (final start in [
            () => focusButton(tester, _lastButton),
            if (defaultTargetPlatform == TargetPlatform.macOS)
              () => focusScroll(tester),
          ]) {
            await openPage(tester);
            await start();
            await leave(tester, byDialog: byDialog);
            await removeButtons(tester);

            await comeBack(tester, byDialog: byDialog);

            expect(_focused?.debugLabel, _popoverItself);
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();
            expect(controller.isOpen, isFalse);
            expect(_hasFocusIn(find.byType(StratumPopoverContainer)), isTrue);
          }
        },
        variant: platforms,
      );

      testWidgets(
        'keyboard and focus: a node the app asks for while $name has focus '
        'keeps it when the buttons went meanwhile',
        (tester) async {
          await openPage(tester);
          await focusButton(tester, _lastButton);
          await leave(tester, byDialog: byDialog);
          await removeButtons(tester);
          final asked = Focus.of(tester.element(find.byKey(outside)))
            ..requestFocus();
          await tester.pumpAndSettle();
          await comeBack(tester, byDialog: byDialog);

          expect(_focused, same(asked));
        },
        variant: platforms,
      );
    }

    testWidgets(
      'keyboard and focus: a button that a shorter window hides behind a '
      'dialog shows once focus comes back',
      (tester) async {
        final popover = _popoverWith(buttons: 4, content: _rows);
        await openAt(tester, _tall, popover);
        final button = await focusButton(tester, _lastButton);
        await leave(tester, byDialog: true);

        await change(tester, popover, size: _short);
        await comeBack(tester, byDialog: true);

        _expectLayout(tester, _Buttons.joined);
        expect(_focused, same(button));
        expect(_showsInScroll(tester, _button(_lastButton)), isTrue);
      },
      variant: _platforms,
    );

    for (final (name, byDialog) in [
      ('a dialog', true),
      ('an inactive window', false),
    ]) {
      testWidgets(
        'keyboard and focus: a scroll that a taller window fits while $name '
        'has focus hands it to the first control once it comes back',
        (tester) async {
          final popover = _popoverWith(buttons: 4);
          await openAt(tester, _short, popover);
          await focusScroll(tester);
          await leave(tester, byDialog: byDialog);
          final away = _focused;

          await change(tester, popover, size: _tall);
          expect(_focused, same(away));
          await comeBack(tester, byDialog: byDialog);

          expect(_hasFocusIn(_button('Three')), isTrue);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }

    testWidgets(
      'keyboard and focus: a window that comes back under a dialog whose '
      'control went gives the popover behind it no focus',
      (tester) async {
        final isLoading = ValueNotifier(false);
        addTearDown(isLoading.dispose);
        await openPage(tester);
        await focusButton(tester, _lastButton);
        pushDialog(tester, isLoading: isLoading);
        await tester.pumpAndSettle();
        await leave(tester, byDialog: false);
        await removeButtons(tester);
        isLoading.value = true;
        await tester.pumpAndSettle();

        await comeBack(tester, byDialog: false);

        expect(_focused?.debugLabel, isNot(_popoverItself));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'keyboard and focus: a dialog that opens as the buttons go keeps focus',
      (tester) async {
        await openPage(tester);
        await focusButton(tester, _lastButton);
        pushDialog(tester);

        await tester.pumpWidget(page(_popoverWith(description: words)));
        await tester.pumpAndSettle();

        expect(_focused?.debugLabel, 'dialog');
        await comeBack(tester, byDialog: true);
        expect(_focused?.debugLabel, _popoverItself);
      },
      variant: _platforms,
    );
  });

  for (final (name, from, to) in [
    ('opening', null, 4),
    ('getting buttons', 0, 4),
    ('losing its buttons', 4, 0),
  ]) {
    testWidgets(
      'keyboard and focus: a popover closed in any frame after $name never '
      'takes focus back from its trigger',
      (tester) async {
        final content = _farDown(_link);
        StratumPopover popover(int buttons) =>
            _popoverWith(buttons: buttons, content: content);
        view(tester, _short);
        for (var frames = 0; frames <= 3; frames++) {
          await tester.pumpWidget(_app(container(popover(from ?? to))));
          final trigger = tester.element(find.byType(StratumPopoverContainer));
          final node =
              FocusManager.instance.rootScope.traversalDescendants.firstWhere(
                (node) => _isUnder(node, trigger),
              )..requestFocus();
          await tester.pumpAndSettle();
          controller.open();
          if (from != null) {
            await tester.pumpAndSettle();
            await tester.pumpWidget(_app(container(popover(to))));
          }
          for (var i = 0; i < frames; i++) {
            await tester.pump(_frame);
          }

          controller.close();
          await tester.pump(_frame);
          await eachFrame(
            tester,
            () => expect(_focused, same(node), reason: '$frames frames'),
          );

          expect(tester.takeException(), isNull);
          expect(_popover, findsNothing);
        }
      },
      variant: _platforms,
    );
  }

  testWidgets('a short popover above its trigger asks for no more frames once '
      'it is open', (tester) async {
    const top = 192.0;
    view(tester, _short);
    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.only(top: top),
          child: container(_popoverWith(buttons: 1, description: null)),
        ),
      ),
    );
    controller.open();
    for (var second = 0; second < 5; second++) {
      await tester.pump(const Duration(seconds: 1));
    }

    expect(tester.getRect(_popover).bottom, lessThanOrEqualTo(top));
    expect(tester.binding.hasScheduledFrame, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a page that goes a frame after the buttons change throws '
      'nothing', (tester) async {
    await openAt(tester, _short, _popoverWith(content: _rows));
    await tester.pumpWidget(
      _app(container(_popoverWith(buttons: 4, content: _rows))),
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  }, variant: _platforms);

  testWidgets(
    'keyboard and focus: focus on the scroll stays on it through each button '
    'change and resize',
    (tester) async {
      await openAt(tester, _short, _popoverWith(content: _rows));
      await scrollTo(tester, _offset);
      final isTouch = defaultTargetPlatform == TargetPlatform.android;
      final scroll = isTouch ? null : await focusScroll(tester);

      for (final (layout, buttons, size) in [
        (_Buttons.none, 0, _short),
        (_Buttons.pinned, 1, _short),
        (_Buttons.joined, 4, _short),
        (_Buttons.pinned, 4, _tall),
        (_Buttons.none, 0, _tall),
      ]) {
        final painted = await change(
          tester,
          _popoverWith(buttons: buttons, content: _rows),
          size: size,
          check: () {
            if (isTouch) {
              expect(scrollNodes().every((node) => node.skipTraversal), isTrue);
            } else {
              expect(_focused, same(scroll));
            }
          },
        );
        _expectOffset(painted, _offset);
        _expectLayout(tester, layout);
      }
    },
    variant: _platforms,
  );
}
