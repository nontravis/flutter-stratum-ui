import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart'
    show tooltipHoverDelay;
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _screenMargin = 8.0;

/// A tap surface with no name of its own, 48 px square.
Widget _glyph({Key key = _triggerKey, VoidCallback? onTap}) => StratumInkWell(
  key: key,
  onTap: onTap ?? () {},
  child: const SizedBox.square(dimension: 48),
);

/// [child] under the package default themes, in an app that owns the overlay
/// the bubble opens in.
Widget _app(
  Widget child, {
  Alignment alignment = Alignment.center,
  TextDirection textDirection = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: textDirection,
      child: Align(alignment: alignment, child: child),
    ),
  ),
);

/// Whether primary focus sits on or inside [target].
bool _hasFocusIn(Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final element = target.evaluate().single;
  var isInside = identical(focused, element);
  focused.visitAncestorElements((ancestor) {
    isInside = isInside || identical(ancestor, element);
    return !isInside;
  });
  return isInside;
}

void main() {
  late StratumOverlayController controller;

  setUp(() {
    controller = StratumOverlayController();
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      controller.dispose();
    });
  });

  group('an open overlay follows its host', () {
    testWidgets('a tooltip shows its new text when the text changes while it '
        'is open', (tester) async {
      final text = ValueNotifier<String>('First hint');
      addTearDown(text.dispose);
      await tester.pumpWidget(
        _app(
          ValueListenableBuilder<String>(
            valueListenable: text,
            builder: (context, value, _) => StratumSimpleTooltipContainer(
              triggerLabel: 'Save',
              text: value,
              controller: controller,
              child: _glyph(),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(find.text('First hint'), findsOneWidget);

      text.value = 'Second hint';
      await tester.pumpAndSettle();

      expect(find.text('Second hint'), findsOneWidget);
      expect(find.text('First hint'), findsNothing);
    });

    testWidgets('a popover shows its new body when the body changes while it '
        'is open', (tester) async {
      final text = ValueNotifier<String>('First body');
      addTearDown(text.dispose);
      await tester.pumpWidget(
        _app(
          ValueListenableBuilder<String>(
            valueListenable: text,
            builder: (context, value, _) => StratumPopoverContainer(
              triggerLabel: 'Filters',
              popover: StratumPopover(title: 'Title', description: value),
              controller: controller,
              child: _glyph(),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(find.text('First body'), findsOneWidget);

      text.value = 'Second body';
      await tester.pumpAndSettle();

      expect(find.text('Second body'), findsOneWidget);
      expect(find.text('First body'), findsNothing);
    });

    testWidgets('a tooltip takes the new theme mode of its container while it '
        'is open', (tester) async {
      final mode = ValueNotifier<ThemeMode>(ThemeMode.light);
      addTearDown(mode.dispose);
      await tester.pumpWidget(
        _app(
          ValueListenableBuilder<ThemeMode>(
            valueListenable: mode,
            builder: (context, value, _) => StratumSimpleTooltipContainer(
              triggerLabel: 'Save',
              text: 'Hint',
              themeMode: value,
              controller: controller,
              child: _glyph(),
            ),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      ThemeMode? bubbleMode() => tester
          .widget<StratumSimpleTooltip>(find.byType(StratumSimpleTooltip))
          .themeMode;
      expect(bubbleMode(), ThemeMode.light);

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      expect(bubbleMode(), ThemeMode.dark);
    });
  });

  group('popover keys', () {
    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('keyboard and focus: ${key.keyLabel} on the trigger runs '
          "the trigger's own press and opens the popover", (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _app(
            StratumPopoverContainer(
              triggerLabel: 'Filters',
              popover: StratumPopover(
                title: 'Title',
                primaryLabel: 'Apply',
                onPrimaryPressed: () {},
              ),
              controller: controller,
              child: _glyph(onTap: () => presses++),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_hasFocusIn(find.byKey(_triggerKey)), isTrue);

        await tester.sendKeyDownEvent(key);
        await tester.pump();
        await tester.pump();
        await tester.sendKeyUpEvent(key);
        await tester.pumpAndSettle();

        expect(presses, 1);
        expect(controller.isOpen, isTrue);
        expect(_hasFocusIn(find.byType(StratumPopover)), isTrue);
      });
    }

    for (final modifier in [
      LogicalKeyboardKey.shift,
      LogicalKeyboardKey.control,
      LogicalKeyboardKey.alt,
      LogicalKeyboardKey.meta,
    ]) {
      testWidgets('keyboard and focus: Enter with ${modifier.keyLabel} held '
          'on the trigger opens nothing and runs no press', (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _app(
            StratumPopoverContainer(
              triggerLabel: 'Filters',
              popover: StratumPopover(
                title: 'Title',
                primaryLabel: 'Apply',
                onPrimaryPressed: () {},
              ),
              controller: controller,
              child: _glyph(onTap: () => presses++),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_hasFocusIn(find.byKey(_triggerKey)), isTrue);

        await tester.sendKeyDownEvent(modifier);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyUpEvent(modifier);
        await tester.pumpAndSettle();

        expect(presses, 0);
        expect(controller.isOpen, isFalse);
        expect(_hasFocusIn(find.byKey(_triggerKey)), isTrue);
      });
    }

    testWidgets('keyboard and focus: Enter on a popover button that closes it '
        'leaves it closed once focus is back on the trigger', (tester) async {
      var applies = 0;
      await tester.pumpWidget(
        _app(
          StratumPopoverContainer(
            triggerLabel: 'Filters',
            popover: StratumPopover(
              title: 'Title',
              primaryLabel: 'Apply',
              onPrimaryPressed: () => applies++,
            ),
            controller: controller,
            child: _glyph(),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.byType(StratumPopover)), isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(applies, 1);
      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_triggerKey)), isTrue);
    });
  });

  group('rich tooltip back', () {
    testWidgets('keyboard and focus: back closes a tooltip whose action took '
        'focus straight away, keeps the route, and returns focus to the '
        'trigger', (tester) async {
      await tester.pumpWidget(_app(const SizedBox()));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator))
        ..push<void>(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Align(
                  child: StratumRichTooltipContainer(
                    triggerLabel: 'Save',
                    tooltip: StratumRichTooltip(
                      title: 'Saved',
                      description: 'Your draft is safe.',
                      primaryActionLabel: 'Undo',
                      onPrimaryPressed: () {},
                    ),
                    controller: controller,
                    child: _glyph(),
                  ),
                ),
              ),
            ),
          ),
        );
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      Focus.of(tester.element(find.text('Undo'))).requestFocus();
      await tester.pump();
      expect(_hasFocusIn(find.byType(StratumRichTooltip)), isTrue);

      navigator.maybePop();
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(find.byKey(_triggerKey), findsOneWidget);
      expect(_hasFocusIn(find.byKey(_triggerKey)), isTrue);
    });
  });

  group('a tooltip trigger inside another tooltip trigger', () {
    const name = 'Delete';
    const hint = 'Delete this file';
    const richHint = 'Removes the file for good.';
    const button = StratumIconButton(
      key: _triggerKey,
      icon: PhosphorIconsRegular.trash,
      semanticLabel: name,
    );
    final cases = <({String kind, Widget host, Type bubble, String reads})>[
      (
        kind: 'simple',
        host: const StratumSimpleTooltipContainer(
          triggerLabel: name,
          text: hint,
          child: button,
        ),
        bubble: StratumSimpleTooltip,
        reads: hint,
      ),
      (
        kind: 'rich',
        host: const StratumRichTooltipContainer(
          triggerLabel: name,
          tooltip: StratumRichTooltip(title: name, description: richHint),
          child: button,
        ),
        bubble: StratumRichTooltip,
        reads: richHint,
      ),
    ];

    final popoverBetween = StratumSimpleTooltipContainer(
      triggerLabel: name,
      text: hint,
      child: StratumPopoverContainer(
        triggerLabel: name,
        popover: StratumPopover(
          title: 'Title',
          primaryLabel: 'Apply',
          onPrimaryPressed: () {},
        ),
        child: button,
      ),
    );

    testWidgets('a pointer rest on an icon button in a popover container in a '
        "tooltip container opens only the container's bubble", (tester) async {
      await tester.pumpWidget(_app(popoverBetween));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(find.byKey(_triggerKey)));
      await tester.pump(tooltipHoverDelay);
      await tester.pumpAndSettle();

      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
      expect(find.text(hint), findsOneWidget);
    });

    testWidgets('screen reader: an icon button in a popover container in a '
        "tooltip container reads the tooltip's description", (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(_app(popoverBetween));

        final named = <SemanticsData>[];
        void visit(SemanticsNode node) {
          final data = node.getSemanticsData();
          if (data.label == name) named.add(data);
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
        visit(owner.rootSemanticsNode!);

        expect(named, hasLength(1));
        expect(named.single.tooltip, hint);
      } finally {
        handle.dispose();
      }
    });

    for (final c in cases) {
      testWidgets('a pointer rest on an icon button in a ${c.kind} container '
          "opens only the container's bubble", (tester) async {
        await tester.pumpWidget(_app(c.host));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        await mouse.moveTo(tester.getCenter(find.byKey(_triggerKey)));
        await tester.pump(tooltipHoverDelay);
        await tester.pumpAndSettle();

        expect(find.byType(c.bubble), findsOneWidget);
        final otherBubbles = c.bubble == StratumSimpleTooltip
            ? find.byType(StratumRichTooltip)
            : find.byType(StratumSimpleTooltip);
        expect(otherBubbles, findsNothing);
        if (c.bubble == StratumSimpleTooltip) {
          expect(find.text(hint), findsOneWidget);
        }
      });

      testWidgets('screen reader: an icon button in a ${c.kind} container '
          "reads the container's description", (tester) async {
        final handle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(_app(c.host));

          final named = <SemanticsData>[];
          void visit(SemanticsNode node) {
            final data = node.getSemanticsData();
            if (data.label == name) named.add(data);
            node.visitChildren((child) {
              visit(child);
              return true;
            });
          }

          final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
          visit(owner.rootSemanticsNode!);

          expect(named, hasLength(1));
          expect(named.single.tooltip, c.reads);
        } finally {
          handle.dispose();
        }
      });
    }
  });

  group('tooltip under the keyboard', () {
    testWidgets('an open tooltip moves above a keyboard that rises under it', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);
      const keyboard = 420.0;
      await tester.pumpWidget(
        _app(
          StratumSimpleTooltipContainer(
            triggerLabel: 'Save',
            text:
                'A hint that is long enough to wrap onto a couple of lines '
                'inside the bubble when the room is small',
            side: StratumOverlaySide.bottom,
            controller: controller,
            child: _glyph(),
          ),
          alignment: const Alignment(0, -0.1),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      final trigger = tester.getRect(find.byKey(_triggerKey));
      expect(
        tester.getRect(find.byType(StratumSimpleTooltip)).top,
        greaterThan(trigger.bottom),
      );

      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byType(StratumSimpleTooltip)).bottom,
        lessThanOrEqualTo(800 - keyboard),
      );
    });
  });

  group('text that is hard to wrap', () {
    const view = Size(300, 600);
    final texts = <String, String>{
      'one unbroken word': 'A' * 400,
      'a URL':
          'https://example.com/a/very/long/path/that/keeps/going/without/'
          'any/space/at/all?query=value&other=thing',
      'Thai': 'บันทึกการเปลี่ยนแปลงทั้งหมดแล้วปิดหน้าต่างนี้ทันที' * 3,
      'emoji': '🎉👍🏽👨‍👩‍👧‍👦' * 12,
      'mixed right-to-left and left-to-right':
          'Open الملف المحفوظ in the editor then حفظ التغييرات now',
    };

    for (final MapEntry(key: kind, value: text) in texts.entries) {
      testWidgets('text scale: a tooltip of $kind at twice the text size on '
          'a narrow view stays inside the screen margin', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = view;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: view,
              textScaler: TextScaler.linear(2),
            ),
            child: _app(
              StratumSimpleTooltipContainer(
                triggerLabel: 'Save',
                text: text,
                controller: controller,
                child: _glyph(),
              ),
            ),
          ),
        );

        controller.open();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final bubble = find.byType(StratumSimpleTooltip);
        expect(MediaQuery.textScalerOf(tester.element(bubble)).scale(10), 20);
        final rect = tester.getRect(bubble);
        expect(rect.left, greaterThanOrEqualTo(_screenMargin));
        expect(rect.right, lessThanOrEqualTo(view.width - _screenMargin));
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(rect.bottom, lessThanOrEqualTo(view.height));
      });
    }
  });

  group('right-to-left Tab order', () {
    testWidgets('keyboard and focus: Tab moves through a rich tooltip from '
        'its right edge in a right-to-left layout', (tester) async {
      await tester.pumpWidget(
        _app(
          textDirection: TextDirection.rtl,
          StratumRichTooltipContainer(
            triggerLabel: 'Save',
            tooltip: StratumRichTooltip(
              title: 'Saved',
              description: 'Your draft is safe.',
              primaryActionLabel: 'Undo',
              secondaryActionLabel: 'Keep',
              customWidth: 320,
              onPrimaryPressed: () {},
              onSecondaryPressed: () {},
            ),
            controller: controller,
            child: _glyph(),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final first = FocusManager.instance.primaryFocus!.rect;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final second = FocusManager.instance.primaryFocus!.rect;

      final undo = tester.getCenter(find.text('Undo')).dx;
      final keep = tester.getCenter(find.text('Keep')).dx;
      final right = undo > keep ? 'Undo' : 'Keep';
      expect(_hasFocusIn(find.byType(StratumRichTooltip)), isTrue);
      expect(first.contains(tester.getCenter(find.text(right))), isTrue);
      expect(second.center.dx, lessThan(first.center.dx));
    });

    testWidgets('keyboard and focus: a popover takes focus at its right edge '
        'and Tab moves left in a right-to-left layout', (tester) async {
      await tester.pumpWidget(
        _app(
          textDirection: TextDirection.rtl,
          StratumPopoverContainer(
            triggerLabel: 'Filters',
            popover: StratumPopover(
              title: 'Pick',
              description: 'Choose',
              primaryLabel: 'Apply',
              secondaryLabel: 'Reset',
              onPrimaryPressed: () {},
              onSecondaryPressed: () {},
            ),
            controller: controller,
            child: _glyph(),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      final first = FocusManager.instance.primaryFocus!.rect;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final second = FocusManager.instance.primaryFocus!.rect;

      final apply = tester.getCenter(find.text('Apply')).dx;
      final reset = tester.getCenter(find.text('Reset')).dx;
      final right = apply > reset ? 'Apply' : 'Reset';
      expect(first.contains(tester.getCenter(find.text(right))), isTrue);
      expect(second.center.dx, lessThan(first.center.dx));
    });
  });

  group('controller swap on an open trigger', () {
    testWidgets('a tooltip closes its old controller, follows the new one, '
        'and falls back to its own', (tester) async {
      final a = StratumOverlayController();
      final b = StratumOverlayController();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      Widget host(StratumOverlayController? given) => _app(
        StratumSimpleTooltipContainer(
          triggerLabel: 'Save',
          text: 'Hint',
          controller: given,
          child: _glyph(),
        ),
      );
      await tester.pumpWidget(host(a));
      a.open();
      await tester.pumpAndSettle();
      expect(find.byType(StratumSimpleTooltip), findsOneWidget);

      await tester.pumpWidget(host(b));
      await tester.pumpAndSettle();
      expect(a.isOpen, isFalse);
      expect(find.byType(StratumSimpleTooltip), findsNothing);
      b.open();
      await tester.pumpAndSettle();
      expect(find.byType(StratumSimpleTooltip), findsOneWidget);

      await tester.pumpWidget(host(null));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(b.isOpen, isFalse);
      expect(find.byType(StratumSimpleTooltip), findsNothing);
    });

    testWidgets('a popover closes its old controller, follows the new one, '
        'and falls back to its own', (tester) async {
      final a = StratumOverlayController();
      final b = StratumOverlayController();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      Widget host(StratumOverlayController? given) => _app(
        StratumPopoverContainer(
          triggerLabel: 'Filters',
          popover: const StratumPopover(title: 'Title', description: 'Body'),
          controller: given,
          child: _glyph(),
        ),
      );
      await tester.pumpWidget(host(a));
      a.open();
      await tester.pumpAndSettle();
      expect(find.byType(StratumPopover), findsOneWidget);

      await tester.pumpWidget(host(b));
      await tester.pumpAndSettle();
      expect(a.isOpen, isFalse);
      expect(find.byType(StratumPopover), findsNothing);
      b.open();
      await tester.pumpAndSettle();
      expect(find.byType(StratumPopover), findsOneWidget);

      await tester.pumpWidget(host(null));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(b.isOpen, isFalse);
      expect(find.byType(StratumPopover), findsNothing);
    });
  });

  group('popover removed while open', () {
    testWidgets('keyboard and focus: removing a popover that holds focus '
        'closes it and leaves no focus on a removed node', (tester) async {
      await tester.pumpWidget(
        _app(
          StratumPopoverContainer(
            triggerLabel: 'Filters',
            popover: StratumPopover(
              title: 'Title',
              primaryLabel: 'Apply',
              onPrimaryPressed: () {},
            ),
            controller: controller,
            child: _glyph(),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.byType(StratumPopover)), isTrue);

      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(controller.isOpen, isFalse);
      expect(find.byType(StratumPopover), findsNothing);
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused == null || focused.mounted, isTrue);
    });
  });
}
