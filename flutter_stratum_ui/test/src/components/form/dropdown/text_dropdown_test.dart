import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart'
    show
        TargetPlatform,
        debugDefaultTargetPlatformOverride,
        defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderBox, RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_text_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/text_dropdown_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import '../../common/fakes/shortcut_keys.dart';

const _parentWidth = 300.0;
const _name = 'Sort by';

const List<StratumDropdownOption<int>> _options = [
  StratumDropdownOption(value: 0, label: 'Newest first'),
  StratumDropdownOption(value: 1, label: 'Oldest first'),
  StratumDropdownOption(value: 2, label: 'Name'),
];

List<StratumDropdownOption<int>> _numbered(int count) => [
  for (var i = 0; i < count; i++)
    StratumDropdownOption(value: i, label: 'Option $i'),
];

/// [child] in a parent [_parentWidth] px wide, at text scale [scale], over a
/// surface that every tap hits, as an app's page is.
Widget _host(Widget child, {double scale = 1, StratumThemeData? theme}) =>
    TapRegionSurface(
      child: ColoredBox(
        color: const Color(0x00000000),
        child: themedHost(
          theme: theme,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: SizedBox(width: _parentWidth, child: child),
            ),
          ),
        ),
      ),
    );

/// [child] under the app's default Tab keys, in a focused scope so the first
/// Tab press reaches them.
Widget _keyboardHost(Widget child) => Shortcuts(
  shortcuts: WidgetsApp.defaultShortcuts,
  child: Actions(
    actions: WidgetsApp.defaultActions,
    child: FocusScope(autofocus: true, child: _host(child)),
  ),
);

const _primaryK = [StratumKey.primary(), StratumKey.character('K')];

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);
final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

/// A "find" shortcut that counts its runs in [runs].
StratumKeyboardShortcut _findShortcut({
  List<int>? runs,
  bool disabled = false,
}) => StratumKeyboardShortcut(
  id: 'find',
  keys: _primaryK,
  disabled: disabled,
  onInvoked: () => runs?.add(1),
);

/// [child] under a scope declaring [declared], with the caps shown as
/// [visibility] says.
Widget _declared(
  Widget child, {
  List<StratumKeyboardShortcut>? declared,
  StratumShortcutHintVisibility visibility = .always,
}) => ShortcutSetup(
  overrides: const {},
  hintVisibility: visibility,
  child: StratumShortcutScope(
    shortcuts: declared ?? [_findShortcut()],
    child: child,
  ),
);

/// A text dropdown that holds its own value, as an app does, and logs each
/// value it hears.
class _Holder extends StatefulWidget {
  const new({
    required this.log,
    this.options = _options,
    this.value,
    this.focusNode,
    this.size,
    this.customWidth,
    this.customHeight,
    this.style = StratumTextDropdownStyle.ghost,
    this.placeholder,
    this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    this.badgeCount,
    this.shortcut,
    this.emptyLabel,
    this.disabled = false,
  });

  final List<int> log;
  final List<StratumDropdownOption<int>> options;
  final int? value;
  final FocusNode? focusNode;
  final WidgetSize? size;
  final double? customWidth;
  final double? customHeight;
  final StratumTextDropdownStyle style;
  final String? placeholder;
  final StratumIconContent? lead;
  final StratumIconStyle leadStyle;
  final int? badgeCount;
  final StratumKeyboardShortcut? shortcut;
  final String? emptyLabel;
  final bool disabled;

  @override
  State<_Holder> createState() => _HolderState();
}

class _HolderState extends State<_Holder> {
  int? _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  Widget build(BuildContext context) => StratumTextDropdown<int>(
    semanticLabel: _name,
    options: widget.options,
    value: _value,
    focusNode: widget.focusNode,
    size: widget.size,
    customWidth: widget.customWidth,
    customHeight: widget.customHeight,
    style: widget.style,
    placeholder: widget.placeholder,
    lead: widget.lead,
    leadStyle: widget.leadStyle,
    badgeCount: widget.badgeCount,
    shortcut: widget.shortcut,
    emptyLabel: widget.emptyLabel,
    disabled: widget.disabled,
    onChanged: (next) {
      widget.log.add(next);
      setState(() => _value = next);
    },
  );
}

Finder get _subject => find.byType(StratumTextDropdown<int>);

const _glyphLead = StratumIconContent.icon(PhosphorIconsRegular.gear);

StratumThemeData get _light => defaultThemeSet.light;

Finder get _lead =>
    find.descendant(of: _subject, matching: find.byType(StratumIcon));

/// The box the trigger draws: the first container under it.
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

/// The part of the trigger that paints, in global space, without the tap area
/// grown around it.
Rect _drawn(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(_box);
  return box.localToGlobal(Offset.zero) & drawnRectOf(box).size;
}

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

Color? _fill(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_box).style?.backgroundColor;

Color? _borderColor(WidgetTester tester) {
  final border = tester.widget<ContainerLayout>(_box).style?.border;
  return border?.top.color;
}

StratumCaretDirection _caretDirection(WidgetTester tester) => tester
    .widget<StratumCaret>(
      find.descendant(of: _subject, matching: find.byType(StratumCaret)),
    )
    .direction;

/// Every semantics node with [role].
List<SemanticsNode> _nodesWithRole(WidgetTester tester, SemanticsRole role) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().role == role) found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// Every semantics node that carries [label].
List<SemanticsNode> _nodesLabeled(WidgetTester tester, String label) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.label == label) found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// The product of every opacity above [target].
double _opacityAbove(WidgetTester tester, Finder target) {
  var product = 1.0;
  final layers = find.ancestor(
    of: target,
    matching: find.byWidgetPredicate(
      (widget) => widget is Opacity || widget is FadeTransition,
    ),
  );
  for (final element in layers.evaluate()) {
    final widget = element.widget;
    product *= widget is Opacity
        ? widget.opacity
        : (widget as FadeTransition).opacity.value;
  }
  return product;
}

/// Whether primary focus sits on or inside [target].
bool _hasFocusIn(Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final element = target.evaluate().single;
  var found = identical(focused, element);
  focused.visitAncestorElements((ancestor) {
    found = found || identical(ancestor, element);
    return !found;
  });
  return found;
}

Future<void> _tabToTrigger(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

Color _paintedTextColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

void main() {
  group('StratumTextDropdown', () {
    group('draw:', () {
      for (final (size, height) in [
        (WidgetSize.large, 48.0),
        (WidgetSize.medium, 40.0),
        (WidgetSize.small, 32.0),
      ]) {
        testWidgets('size: ${size.name} hugs its text and caret at $height px '
            'high', (tester) async {
          await tester.pumpWidget(
            _host(_Holder(log: const [], value: 0, size: size)),
          );

          final drawn = _drawn(tester);
          expect(drawn.height, height);
          expect(drawn.width, lessThan(_parentWidth));
          expect(find.text('Newest first'), findsOneWidget);
          expect(
            find.descendant(of: _subject, matching: find.byType(StratumCaret)),
            findsOneWidget,
          );
        });
      }

      testWidgets('a custom width and height set the trigger box', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              log: [],
              value: 0,
              customWidth: 200,
              customHeight: 60,
            ),
          ),
        );

        expect(_drawn(tester).size, const Size(200, 60));
      });

      testWidgets('style: ghost is the default and draws no fill and no '
          'border', (tester) async {
        await tester.pumpWidget(_host(const _Holder(log: [], value: 0)));

        expect(_fill(tester), isNull);
        expect(_borderColor(tester), isNull);
      });

      testWidgets('style: shaded draws the shaded fill and its faint '
          'border', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              log: [],
              value: 0,
              style: StratumTextDropdownStyle.shaded,
            ),
          ),
        );

        expect(_fill(tester), fakeTheme.color.button.shaded.normal);
        expect(_borderColor(tester), fakeTheme.color.border.control.shaded);
      });

      testWidgets('value: the placeholder shows until a pick, then the '
          'picked label', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_Holder(log: log, placeholder: 'Select')),
        );
        expect(find.text('Select'), findsOneWidget);

        await tester.tap(_box);
        await tester.pumpAndSettle();
        await tester.tap(_row('Oldest first'));
        await tester.pumpAndSettle();

        expect(find.text('Select'), findsNothing);
        expect(find.text('Oldest first'), findsOneWidget);
      });

      testWidgets(
        'a lead draws before the text at the Icon step of each size',
        (tester) async {
          const steps = <WidgetSize, (WidgetSize, double)>{
            WidgetSize.large: (WidgetSize.medium, 24),
            WidgetSize.medium: (WidgetSize.small, 20),
            WidgetSize.small: (WidgetSize.tiny, 16),
          };
          for (final MapEntry(key: size, value: (step, side))
              in steps.entries) {
            await tester.pumpWidget(
              _host(
                _Holder(log: const [], value: 0, size: size, lead: _glyphLead),
              ),
            );

            expect(_lead, findsOneWidget, reason: size.name);
            expect(
              tester.widget<StratumIcon>(_lead).size,
              step,
              reason: size.name,
            );
            expect(tester.getSize(_lead), Size.square(side), reason: size.name);
            expect(
              tester.getCenter(_lead).dx,
              lessThan(tester.getCenter(find.text('Newest first')).dx),
              reason: size.name,
            );
          }
        },
      );

      testWidgets('a lead draws in its lead style, defaulting to ghost', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(const _Holder(log: [], value: 0, lead: _glyphLead)),
        );
        expect(tester.widget<StratumIcon>(_lead).style, StratumIconStyle.ghost);

        for (final style in StratumIconStyle.values) {
          await tester.pumpWidget(
            _host(
              _Holder(
                log: const [],
                value: 0,
                lead: _glyphLead,
                leadStyle: style,
              ),
            ),
          );
          expect(tester.widget<StratumIcon>(_lead).style, style);
        }
      });

      testWidgets('a ghost glyph lead takes the secondary icon token', (
        tester,
      ) async {
        final icons = _light.color.icon.defaults;
        expect(icons.secondary, isNot(icons.primary));
        await tester.pumpWidget(
          _host(
            const _Holder(log: [], value: 0, lead: _glyphLead),
            theme: _light,
          ),
        );

        expect(
          tester.widget<StratumIcon>(_lead).customStyle?.foreground,
          icons.secondary,
        );
        expect(
          tester
              .widget<Icon>(
                find.descendant(of: _lead, matching: find.byType(Icon)),
              )
              .color,
          icons.secondary,
        );
      });

      testWidgets('a subtle or filled lead keeps its Icon colors', (
        tester,
      ) async {
        for (final style in [
          StratumIconStyle.subtle,
          StratumIconStyle.filled,
        ]) {
          await tester.pumpWidget(
            _host(
              _Holder(
                log: const [],
                value: 0,
                lead: _glyphLead,
                leadStyle: style,
              ),
              theme: _light,
            ),
          );
          expect(
            tester.widget<StratumIcon>(_lead).customStyle,
            isNull,
            reason: style.name,
          );
        }
        await tester.pumpWidget(
          _host(
            const _Holder(
              log: [],
              value: 0,
              lead: StratumIconContent.emoji('\u{1F600}'),
            ),
            theme: _light,
          ),
        );
        expect(tester.widget<StratumIcon>(_lead).customStyle, isNull);
      });

      testWidgets('a lead is silent and inert', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _keyboardHost(
            const _Holder(
              log: [],
              value: 0,
              lead: StratumIconContent.squareAvatar(initials: 'JC'),
            ),
          ),
        );

        expect(find.bySemanticsLabel('JC'), findsNothing);
        expect(tester.widget<StratumIcon>(_lead).label, isNull);

        await _tabToTrigger(tester);
        final focused = FocusManager.instance.primaryFocus!.context!;
        expect(_hasFocusIn(_subject), isTrue);
        expect(
          find.descendant(of: _lead, matching: find.byWidget(focused.widget)),
          findsNothing,
        );
        for (final region in tester.widgetList<MouseRegion>(
          find.descendant(of: _lead, matching: find.byType(MouseRegion)),
        )) {
          expect(region.onEnter ?? region.onHover ?? region.onExit, isNull);
        }
        expect(
          find.descendant(of: _lead, matching: find.byType(GestureDetector)),
          findsNothing,
        );
        for (final focus in tester.widgetList<Focus>(
          find.descendant(of: _lead, matching: find.byType(Focus)),
        )) {
          expect(focus.canRequestFocus, isFalse);
        }
        handle.dispose();
      });

      testWidgets('a disabled trigger fades its lead one time', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(log: [], value: 0, lead: _glyphLead, disabled: true),
            theme: _light,
          ),
        );
        await tester.pumpAndSettle();

        final trigger = _opacityAbove(tester, find.text('Newest first'));
        expect(trigger, _light.opacity.disabled);
        expect(_opacityAbove(tester, _lead), trigger);
      });

      testWidgets('a disabled trigger inside a fading disabled scope fades '
          'its lead one time', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumDisabled(
              disabled: true,
              child: _Holder(
                log: [],
                value: 0,
                lead: _glyphLead,
                disabled: true,
              ),
            ),
            theme: _light,
          ),
        );
        await tester.pumpAndSettle();

        expect(_opacityAbove(tester, _lead), _light.opacity.disabled);
      });
    });

    group('expanded:', () {
      for (final (style, active) in [
        (
          StratumTextDropdownStyle.ghost,
          fakeTheme.color.button.secondary.active,
        ),
        (StratumTextDropdownStyle.shaded, fakeTheme.color.button.shaded.active),
      ]) {
        testWidgets('fill: ${style.name} takes its expanded fill while the '
            'list is open with the caret still, and loses it on close', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(_Holder(log: const [], value: 0, style: style)),
          );
          final idle = _fill(tester);
          expect(_caretDirection(tester), StratumCaretDirection.down);

          await tester.tap(_box);
          await tester.pumpAndSettle();

          expect(_fill(tester), active);
          expect(_caretDirection(tester), StratumCaretDirection.down);

          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();

          expect(_fill(tester), idle);
        });
      }

      for (final (source, app, platform, reduced) in [
        ('the app setting', true, false, true),
        ('the platform setting', false, true, true),
        ('no setting', false, false, false),
      ]) {
        testWidgets('reduced motion: with $source the fill '
            '${reduced ? 'changes at once' : 'fades on the fast level'}', (
          tester,
        ) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData.fromView(tester.view)
                  .copyWith(disableAnimations: app),
              child: _host(const _Holder(log: [], value: 0)),
            ),
          );

          await tester.tap(_box);
          await tester.pump();

          final duration = tester
              .widget<ContainerLayout>(_box)
              .style!
              .animationStyle!
              .duration!;
          expect(
            duration,
            reduced ? Duration.zero : greaterThan(Duration.zero),
          );
          await tester.pumpAndSettle();
        });
      }
    });

    group('badge and keys:', () {
      Widget trigger({
        StratumShortcutHintVisibility visibility = .always,
        bool shortcutDisabled = false,
        List<int>? runs,
        bool disabled = false,
      }) => _host(
        _declared(
          _Holder(
            log: const [],
            value: 0,
            badgeCount: 3,
            shortcut: _findShortcut(),
            disabled: disabled,
          ),
          declared: [_findShortcut(runs: runs, disabled: shortcutDisabled)],
          visibility: visibility,
        ),
      );

      bool capsDim(WidgetTester tester) => StratumDisabled.fadesOf(
        tester.element(find.byType(StratumShortcutGroup)),
      );

      testWidgets('a badge count and a declared shortcut draw the count and '
          'the caps resolved for macOS', (tester) async {
        await tester.pumpWidget(trigger());

        expect(
          tester.widget<StratumBadge>(find.byType(StratumBadge)).label,
          '3',
        );
        expect(
          tester
              .widget<StratumShortcutGroup>(find.byType(StratumShortcutGroup))
              .keys,
          const [StratumKey.command(), StratumKey.character('K')],
        );
        expect(tester.takeException(), isNull);
      }, variant: _macOS);

      testWidgets('a badge count and a declared shortcut draw the count and '
          'the caps resolved for Windows', (tester) async {
        await tester.pumpWidget(trigger());

        expect(
          tester.widget<StratumBadge>(find.byType(StratumBadge)).label,
          '3',
        );
        expect(
          tester
              .widget<StratumShortcutGroup>(find.byType(StratumShortcutGroup))
              .keys,
          const [StratumKey.control(), StratumKey.character('K')],
        );
        expect(tester.takeException(), isNull);
      }, variant: _windows);

      testWidgets('no badge count and no shortcut draw neither', (
        tester,
      ) async {
        await tester.pumpWidget(_host(const _Holder(log: [], value: 0)));

        expect(find.byType(StratumBadge), findsNothing);
        expect(find.byType(StratumShortcutGroup), findsNothing);
      });

      testWidgets('caps hidden by the hint visibility draw nothing and the '
          'trigger hugs its text and badge alone', (tester) async {
        await tester.pumpWidget(
          _host(_declared(const _Holder(log: [], value: 0, badgeCount: 3))),
        );
        final bare = tester.getSize(_subject).width;

        await tester.pumpWidget(trigger(visibility: .never));

        expect(find.byType(StratumShortcutGroup), findsNothing);
        expect(tester.getSize(_subject).width, bare);
      }, variant: _macOS);

      testWidgets('a disabled shortcut draws the caps in the disabled look '
          'and an enabled one does not', (tester) async {
        await tester.pumpWidget(trigger());
        expect(capsDim(tester), isFalse);

        await tester.pumpWidget(trigger(shortcutDisabled: true));

        expect(capsDim(tester), isTrue);
      }, variant: _macOS);

      testWidgets('a disabled trigger draws the caps in the disabled look', (
        tester,
      ) async {
        await tester.pumpWidget(trigger(disabled: true));

        expect(capsDim(tester), isTrue);
      }, variant: _macOS);

      testWidgets('screen reader: the name ends with the key phrase while '
          'the caps show', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(trigger());

        final nodes = _nodesLabeled(tester, '$_name, Command K');
        expect(nodes, hasLength(1));
        final data = nodes.single.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.value, 'Newest first');
        expect(_nodesLabeled(tester, _name), isEmpty);
        handle.dispose();
      }, variant: _macOS);

      testWidgets('screen reader: the name holds no key phrase under the '
          'hint visibility never', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(trigger(visibility: .never));

        expect(_nodesLabeled(tester, _name), hasLength(1));
        handle.dispose();
      }, variant: _macOS);

      testWidgets('the keys run the shortcut from its scope while the '
          'trigger holds focus and binds none: the list stays closed', (
        tester,
      ) async {
        final runs = <int>[];
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(
            _declared(
              _Holder(log: log, value: 0, shortcut: _findShortcut()),
              declared: [_findShortcut(runs: runs)],
            ),
          ),
        );
        await _tabToTrigger(tester);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();

        expect(runs, hasLength(1));
        expect(find.byType(MenuItemRow), findsNothing);
        expect(log, isEmpty);
        expect(tester.takeException(), isNull);
      }, variant: _macOS);

      testWidgets('screen reader: the name ends with the control key phrase '
          'under Windows', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(trigger());

        expect(_nodesLabeled(tester, '$_name, Control K'), hasLength(1));
        handle.dispose();
      }, variant: _windows);

      testWidgets('a tap on dimmed caps opens the list and runs no shortcut', (
        tester,
      ) async {
        final runs = <int>[];
        await tester.pumpWidget(trigger(runs: runs, shortcutDisabled: true));
        expect(capsDim(tester), isTrue);

        await tester.tap(
          find.byType(StratumShortcutGroup),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsWidgets);
        expect(runs, isEmpty);
      }, variant: _macOS);

      testWidgets('a tap opens the list and runs no shortcut', (tester) async {
        final runs = <int>[];
        await tester.pumpWidget(trigger(runs: runs));

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsWidgets);
        expect(runs, isEmpty);
      }, variant: _macOS);
    });

    group('tap area:', () {
      testWidgets(
        'target size: a 32 px trigger takes the tap area of its platform '
        'around its drawn size',
        (tester) async {
          final platform = defaultTargetPlatform;
          await tester.pumpWidget(
            _host(const _Holder(log: [], value: 0, size: WidgetSize.small)),
          );

          final minimum = TapTargetSize.minimumFor(platform);
          final padded = tester.getSize(find.byType(TapTargetPadding));
          expect(_drawn(tester).height, 32);
          expect(padded.height, greaterThanOrEqualTo(minimum.height));
          expect(padded.width, greaterThanOrEqualTo(minimum.width));
          final reach = (padded.height - 32) / 2;
          if (reach > 0) {
            await tester.tapAt(
              _drawn(tester).center + Offset(0, 16 + reach - 1),
            );
            await tester.pumpAndSettle();
            expect(find.byType(MenuItemRow), findsWidgets);
          }
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.iOS,
          TargetPlatform.android,
          TargetPlatform.macOS,
          TargetPlatform.windows,
          TargetPlatform.linux,
        }),
      );
    });

    testWidgets(
      'target size: a trigger under a scope that supplies the tap area draws '
      'no platform padding of its own',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _host(
            const TextDropdownSizeScope(
              size: WidgetSize.small,
              tapTargetSize: TapTargetSize.shrinkWrap,
              child: _Holder(log: [], value: 0),
            ),
          ),
        );

        expect(find.byType(TapTargetPadding), findsNothing);
        expect(_drawn(tester).height, 32);
      },
    );

    group('list:', () {
      testWidgets('width: the list is at least 200 px wide and grows to its '
          'widest row', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              log: [],
              value: 0,
              options: [
                StratumDropdownOption(value: 0, label: 'A'),
                StratumDropdownOption(value: 1, label: 'B'),
              ],
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(MenuList)).width, 200);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          _host(
            const _Holder(
              log: [],
              value: 0,
              options: [
                StratumDropdownOption(value: 0, label: 'Short'),
                StratumDropdownOption(
                  value: 1,
                  label:
                      'A very long option label that keeps going to push the '
                      'list wider than its minimum width of two hundred '
                      'pixels',
                ),
              ],
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        final width = tester.getSize(find.byType(MenuList)).width;
        expect(width, greaterThan(200));
        expect(width, lessThanOrEqualTo(800));
      });

      testWidgets('lazy: 500 options build only the rows near the viewport, '
          'and the list is as wide as its widest label', (tester) async {
        const longest = 'A label at the far end of the list';
        await tester.pumpWidget(
          _host(
            _Holder(
              log: const [],
              value: 0,
              options: [
                ..._numbered(499),
                const StratumDropdownOption(value: 499, label: longest),
              ],
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow).evaluate().length, lessThan(40));
        expect(_row(longest), findsNothing);
        final style = tester
            .renderObject<RenderParagraph>(
              find.descendant(
                of: _row('Option 0'),
                matching: find.text('Option 0'),
              ),
            )
            .text
            .style;
        final painter = TextPainter(
          text: TextSpan(text: longest, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        final label = painter.width;
        painter.dispose();
        final width = tester.getSize(find.byType(MenuList)).width;
        expect(width, greaterThan(200));
        expect(width, greaterThan(label));
        expect(width, lessThan(label + 120));
      });

      testWidgets('a tap opens one radio row per option, scrolled to the '
          'picked row with focus on it', (tester) async {
        await tester.pumpWidget(
          _host(_Holder(log: const [], options: _numbered(60), value: 40)),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        final list = tester.getRect(find.byType(MenuList));
        final picked = tester.getRect(_row('Option 40'));
        expect(list.contains(picked.center), isTrue);
        expect(_hasFocusIn(_row('Option 40')), isTrue);
        final row = tester.widget<MenuItemRow>(_row('Option 40'));
        expect((row.item as StratumMenuItemRadio).value, isTrue);
      });

      for (final (name, key) in [
        ('Enter', LogicalKeyboardKey.enter),
        ('Space', LogicalKeyboardKey.space),
        ('Down Arrow', LogicalKeyboardKey.arrowDown),
      ]) {
        testWidgets('keys: $name opens the list with focus on the picked '
            'row', (tester) async {
          await tester.pumpWidget(
            _keyboardHost(
              _Holder(log: const [], options: _numbered(5), value: 3),
            ),
          );
          await _tabToTrigger(tester);

          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_row('Option 3')), isTrue);
        });
      }

      testWidgets('keys: with no pick Down Arrow opens on the first enabled '
          'row', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(
            const _Holder(
              log: [],
              options: [
                StratumDropdownOption(value: 0, label: 'A', disabled: true),
                StratumDropdownOption(value: 1, label: 'B'),
              ],
            ),
          ),
        );
        await _tabToTrigger(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_row('B')), isTrue);
      });
    });

    group('pick:', () {
      testWidgets('a tap on a row closes the list, returns focus, sends the '
          'value once, and shows the label', (tester) async {
        final log = <int>[];
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _host(_Holder(log: log, value: 0, focusNode: focusNode)),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Name'));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNothing);
        expect(focusNode.hasPrimaryFocus, isTrue);
        expect(log, [2]);
        expect(find.text('Name'), findsOneWidget);
      });

      testWidgets('Enter on the focused row picks it', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(_keyboardHost(_Holder(log: log, value: 0)));
        await _tabToTrigger(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(log, [1]);
        expect(find.byType(MenuItemRow), findsNothing);
      });

      testWidgets('the current value closes the list and sends nothing', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(_host(_Holder(log: log, value: 0)));
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Newest first'));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNothing);
        expect(log, isEmpty);
      });
    });

    group('disabled:', () {
      testWidgets('disabled: the whole field fades once at the theme disabled '
          'opacity', (tester) async {
        final ink = fakeTheme.color.text.defaults;
        final icons = fakeTheme.color.icon.defaults;
        for (final (style, fill) in [
          (StratumTextDropdownStyle.ghost, null),
          (
            StratumTextDropdownStyle.shaded,
            fakeTheme.color.button.shaded.normal,
          ),
        ]) {
          await tester.pumpWidget(
            _host(
              _Holder(
                log: const [],
                value: 0,
                lead: _glyphLead,
                style: style,
                disabled: true,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final disabledOpacity = StratumThemeApplication.of(
            tester.element(_subject),
          ).opacity.disabled;
          final fadedLayers = find.ancestor(
            of: _box,
            matching: find.byWidgetPredicate(
              (widget) =>
                  (widget is Opacity && widget.opacity < 1) ||
                  (widget is AnimatedOpacity && widget.opacity < 1),
            ),
          );
          expect(fadedLayers, findsOneWidget, reason: style.name);
          expect(
            find.descendant(
              of: find.descendant(
                of: _subject,
                matching: find.byType(StratumDisabled),
              ),
              matching: fadedLayers,
            ),
            findsOneWidget,
          );
          expect(
            tester.widget<AnimatedOpacity>(fadedLayers).opacity,
            disabledOpacity,
          );
          for (final part in [
            _box,
            _lead,
            find.text('Newest first'),
            find.byType(StratumCaret),
          ]) {
            expect(_opacityAbove(tester, part), disabledOpacity);
          }
          expect(_fill(tester), fill, reason: style.name);
          expect(
            tester.widget<Text>(find.text('Newest first')).style!.color,
            ink.primary,
          );
          expect(
            tester.widget<StratumCaret>(find.byType(StratumCaret)).customColor,
            icons.secondary,
          );
          expect(
            tester.widget<StratumIcon>(_lead).customStyle?.foreground,
            icons.secondary,
          );
        }
      });

      testWidgets('the trigger draws faded, takes no focus, and reads as '
          'disabled', (tester) async {
        final handle = tester.ensureSemantics();
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(
              log: const [],
              value: 0,
              focusNode: focusNode,
              disabled: true,
            ),
          ),
        );

        expect(_opacityAbove(tester, find.text('Newest first')), lessThan(1));
        focusNode.requestFocus();
        await tester.pump();
        expect(focusNode.hasFocus, isFalse);
        final nodes = _nodesLabeled(tester, _name);
        expect(nodes, isNotEmpty);
        for (final node in nodes) {
          expect(
            node.getSemanticsData().flagsCollection.isEnabled,
            Tristate.isFalse,
          );
        }
        handle.dispose();
      });

      testWidgets('a shaded trigger keeps its rest fill while disabled', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              log: [],
              value: 0,
              style: StratumTextDropdownStyle.shaded,
              disabled: true,
            ),
          ),
        );

        expect(_fill(tester), fakeTheme.color.button.shaded.normal);
      });

      testWidgets('a tap, a key, and a screen reader tap leave the list '
          'closed', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _keyboardHost(const _Holder(log: [], value: 0, disabled: true)),
        );

        await tester.tap(_box, warnIfMissed: false);
        await tester.pumpAndSettle();
        for (final key in [
          LogicalKeyboardKey.tab,
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.space,
          LogicalKeyboardKey.arrowDown,
        ]) {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
        }
        for (final node in _nodesLabeled(tester, _name)) {
          tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
            node.id,
            SemanticsAction.tap,
          );
        }
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNothing);
        handle.dispose();
      });

      testWidgets('a trigger that turns disabled while open closes its list', (
        tester,
      ) async {
        Widget field({required bool disabled}) => _host(
          StratumTextDropdown<int>(
            semanticLabel: _name,
            options: _options,
            disabled: disabled,
          ),
        );
        await tester.pumpWidget(field(disabled: false));
        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(find.byType(MenuItemRow), findsWidgets);

        await tester.pumpWidget(field(disabled: true));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNothing);
      });
    });

    group('empty:', () {
      testWidgets('an empty list shows one disabled row with the built-in '
          'text, read by a screen reader', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(log: [], options: [])));

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsOneWidget);
        expect(_row('No options'), findsOneWidget);
        final nodes = _nodesLabeled(tester, 'No options');
        expect(nodes, isNotEmpty);
        for (final node in nodes) {
          expect(
            node.getSemanticsData().flagsCollection.isEnabled,
            Tristate.isFalse,
          );
        }
        handle.dispose();
      });

      testWidgets('the row reads in the language of the app', (tester) async {
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('th'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: _host(const _Holder(log: [], options: [])),
          ),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(
          _row(lookupStratumLabels(const Locale('th')).noOptionsLabel),
          findsOneWidget,
        );
        expect(_row('No options'), findsNothing);
      });

      testWidgets("the Developer's label replaces the built-in text", (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const _Holder(log: [], options: [], emptyLabel: 'Nothing here'),
          ),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(_row('Nothing here'), findsOneWidget);
        expect(_row('No options'), findsNothing);
      });
    });

    group('screen reader:', () {
      testWidgets('the trigger reads one button node with its name, its '
          'picked value, and its collapsed state', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(log: [], value: 1)));

        final nodes = _nodesLabeled(tester, _name);
        expect(nodes, hasLength(1));
        final data = nodes.single.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isExpanded, Tristate.isFalse);
        expect(data.value, 'Oldest first');
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        expect(data.role, isNot(SemanticsRole.comboBox));
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('the same node reads expanded while the list is open', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(log: [], value: 1)));

        await tester.tap(_box);
        await tester.pumpAndSettle();

        final data = _nodesLabeled(tester, _name)
            .singleWhere(
              (node) => node.getSemanticsData().flagsCollection.isButton,
            )
            .getSemanticsData();
        expect(data.flagsCollection.isExpanded, Tristate.isTrue);
        expect(data.value, 'Oldest first');
        handle.dispose();
      });

      testWidgets('a trigger with no pick reads its name with no value', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(log: [])));

        final data = _nodesLabeled(tester, _name).single.getSemanticsData();
        expect(data.value, isEmpty);
        handle.dispose();
      });

      testWidgets('the open list reads as a menu whose rows are menu item '
          'radios, the picked row checked and the others not checked', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(log: [], value: 1)));

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(_nodesWithRole(tester, SemanticsRole.menu), hasLength(1));
        expect(_nodesWithRole(tester, SemanticsRole.comboBox), isEmpty);
        final rows = _nodesWithRole(tester, SemanticsRole.menuItemRadio);
        expect(
          {
            for (final row in rows)
              row.label: row.getSemanticsData().flagsCollection.isChecked,
          },
          {
            'Newest first': CheckedState.isFalse,
            'Oldest first': CheckedState.isTrue,
            'Name': CheckedState.isFalse,
          },
        );
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      test('a trigger with an empty screen-reader name does not build', () {
        expect(
          () => StratumTextDropdown<int>(semanticLabel: '', options: _options),
          throwsAssertionError,
        );
      });
    });

    group('accessibility gate:', () {
      /// [child] on the page background of [theme], else the fake theme's.
      Widget pageHost(Widget child, {StratumThemeData? theme}) {
        final data = theme ?? fakeTheme;
        return _host(
          ColoredBox(
            color: data.color.background.defaults.normal,
            child: child,
          ),
          theme: data,
        );
      }

      testWidgets('contrast and labels: the trigger and its open list pass', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(pageHost(const _Holder(log: [], value: 0)));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.tap(_box);
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('keyboard and focus: Tab reaches the trigger and its '
          'focus ring shows', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(const _Holder(log: [], value: 0)),
        );
        expect(focusRingAlpha(tester, _subject), 0);

        await _tabToTrigger(tester);

        expect(focusRingAlpha(tester, _subject), greaterThan(0));
      });

      testWidgets('focus ring: it draws inside the trigger box on focus, as '
          'the other form fields do', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(const _Holder(log: [], value: 0)),
        );
        await _tabToTrigger(tester);

        expect(focusRingIsInside(tester, _subject), isTrue);
      });

      for (final (axis, width, height) in [
        ('custom width', 200.0, null),
        ('custom height', null, 40.0),
      ]) {
        testWidgets('text scale: twice the text size with a $axis shows no '
            'overflow, closed or open', (tester) async {
          await tester.pumpWidget(
            _host(
              _Holder(
                log: const [],
                value: 0,
                customWidth: width,
                customHeight: height,
              ),
              scale: 2,
            ),
          );
          await tester.tap(_box);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('text scale: twice the text size with a lead and a custom '
          'width shows no overflow, closed or open', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              log: [],
              value: 0,
              lead: _glyphLead,
              customWidth: 200,
            ),
            scale: 2,
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(StratumIcon), findsOneWidget);
      });

      for (final size in const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        testWidgets('narrow width: a ${size.name} trigger with a lead shows no '
            'overflow at 60 px and down to what its lead and caret need', (
          tester,
        ) async {
          for (final width in const [60.0, 70.0, 84.0, 120.0]) {
            await tester.pumpWidget(
              _host(
                _Holder(
                  log: const [],
                  value: 0,
                  lead: _glyphLead,
                  size: size,
                  customWidth: width,
                ),
              ),
            );

            expect(tester.takeException(), isNull, reason: '$width px');
            expect(_lead, findsOneWidget, reason: '$width px');
          }
        });
      }

      testWidgets('narrow width: a long label gives way before the lead, which '
          'keeps its step, and ends in an ellipsis', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              log: [],
              value: 0,
              lead: _glyphLead,
              size: WidgetSize.large,
              customWidth: 120,
              options: [
                StratumDropdownOption(
                  value: 0,
                  label: 'Newest first of every list the app keeps',
                ),
              ],
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_lead), const Size.square(24));
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.text('Newest first of every list the app keeps'),
              )
              .didExceedMaxLines,
          isTrue,
        );
      });

      testWidgets('text scale: twice the text size shows no overflow, '
          'closed or open', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(log: [], value: 0, size: WidgetSize.small),
            scale: 2,
          ),
        );
        final height = _drawn(tester).height;
        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(height, greaterThan(32));
      });

      testWidgets(
        'target size: each platform takes its guideline around the trigger',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(const _Holder(log: [], value: 0, size: WidgetSize.small)),
          );

          await expectLater(
            tester,
            meetsGuideline(switch (defaultTargetPlatform) {
              TargetPlatform.iOS => iOSTapTargetGuideline,
              TargetPlatform.android => androidTapTargetGuideline,
              _ => const MinimumTapTargetGuideline(
                size: Size(24, 24),
                link: '',
              ),
            }),
          );
          handle.dispose();
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.iOS,
          TargetPlatform.android,
          TargetPlatform.macOS,
          TargetPlatform.windows,
          TargetPlatform.linux,
        }),
      );

      testWidgets('screen reader: the trigger reads its name, can focus and '
          'tap, and reports whether the list is open', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(log: [], value: 0)));
        SemanticsNode trigger() => _nodesLabeled(tester, _name).singleWhere(
          (node) =>
              node.getSemanticsData().flagsCollection.isExpanded !=
              Tristate.none,
        );
        var data = trigger().getSemanticsData();
        expect(data.flagsCollection.isExpanded, Tristate.isFalse);
        expect(data.flagsCollection.isFocused, isNot(Tristate.none));
        expect(data.hasAction(SemanticsAction.tap), isTrue);

        await tester.tap(_box);
        await tester.pumpAndSettle();

        data = trigger().getSemanticsData();
        expect(data.flagsCollection.isExpanded, Tristate.isTrue);
        handle.dispose();
      });

      testWidgets('contrast in every theme: the text reaches 4.5:1', (
        tester,
      ) async {
        double contrast(Color ink, Color page) {
          final shown = Color.alphaBlend(ink, page).computeLuminance();
          final back = page.computeLuminance();
          final lighter = shown > back ? shown : back;
          final darker = shown > back ? back : shown;
          return (lighter + 0.05) / (darker + 0.05);
        }

        final themes = [
          ('light', defaultThemeSet.light),
          ('dark', defaultThemeSet.dark!),
          ('highContrastLight', defaultThemeSet.highContrastLight!),
          ('highContrastDark', defaultThemeSet.highContrastDark!),
        ];
        final low = <String>[];
        for (final (name, theme) in themes) {
          await tester.pumpWidget(
            pageHost(const _Holder(log: [], value: 0), theme: theme),
          );
          await tester.pumpAndSettle();
          final page = theme.color.background.defaults.normal;
          final ratio = contrast(
            _paintedTextColor(tester, 'Newest first'),
            page,
          );
          if (ratio < 4.5) low.add('$name: ${ratio.toStringAsFixed(2)}:1');
          await tester.pumpWidget(const SizedBox());
        }

        expect(low, isEmpty);
      });

      testWidgets('color-only meaning: the open trigger pairs its fill with '
          'the list beside it, and the picked row shows a radio dot, under '
          'high contrast', (tester) async {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            highContrast: StratumHighContrastMode.on,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Overlay.wrap(
                child: const Center(
                  child: SizedBox(
                    width: _parentWidth,
                    child: _Holder(log: [], value: 1),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(find.byType(MenuList), findsOneWidget);
        final picked = tester.widget<MenuItemRow>(_row('Oldest first'));
        expect((picked.item as StratumMenuItemRadio).value, isTrue);
        expect(
          find.descendant(
            of: _row('Oldest first'),
            matching: find.byType(StratumRadio<bool>),
          ),
          findsOneWidget,
        );
      });

      testWidgets('pointer and drag: a tap on the trigger and on a row does '
          'each action, so no drag is needed', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(_host(_Holder(log: log, value: 0)));

        await tester.tap(_box);
        await tester.pumpAndSettle();
        await tester.tap(_row('Name'));
        await tester.pumpAndSettle();

        expect(log, [2]);
      });

      testWidgets('mouse cursor: the trigger shows the hand and a disabled '
          'trigger the forbidden cursor', (tester) async {
        final plain = await plainInkWellCursor(tester, _host);
        await tester.pumpWidget(
          _host(withCursorSentinel(const _Holder(log: [], value: 0))),
        );
        expect(await cursorAt(tester, tester.getCenter(_box)), plain);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              const _Holder(log: [], value: 0, disabled: true),
            ),
          ),
        );
        expect(
          await cursorAt(tester, tester.getCenter(_box)),
          SystemMouseCursors.forbidden,
        );
      });

      testWidgets('mouse cursor: the lead shows the trigger cursor, and a '
          'disabled trigger the forbidden cursor', (tester) async {
        final plain = await plainInkWellCursor(tester, _host);
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              const _Holder(log: [], value: 0, lead: _glyphLead),
            ),
          ),
        );
        expect(await cursorAt(tester, tester.getCenter(_lead)), plain);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              const _Holder(
                log: [],
                value: 0,
                lead: _glyphLead,
                disabled: true,
              ),
            ),
          ),
        );
        expect(
          await cursorAt(tester, tester.getCenter(_lead)),
          SystemMouseCursors.forbidden,
        );
      });

      testWidgets('theme look: the shaded fill follows the theme with no '
          'custom style', (tester) async {
        Widget shaded(StratumThemeData theme) => pageHost(
          const _Holder(
            log: [],
            value: 0,
            style: StratumTextDropdownStyle.shaded,
          ),
          theme: theme,
        );
        await tester.pumpWidget(shaded(defaultThemeSet.light));
        await tester.pumpAndSettle();
        final light = _fill(tester)!;

        await tester.pumpWidget(shaded(defaultThemeSet.dark!));
        await tester.pumpAndSettle();

        expect(_fill(tester), isNot(isSameColorAs(light)));
      });
    });

    group('caret and gap:', () {
      testWidgets('the caret glyph is drawn at 16 px inside a layout box 12 px '
          'wide', (tester) async {
        await tester.pumpWidget(_host(const _Holder(log: [], value: 0)));

        final caret = find.descendant(
          of: _subject,
          matching: find.byType(StratumCaret),
        );
        final layoutBox = find.ancestor(
          of: caret,
          matching: find.byType(SizedBox),
        );

        expect(tester.widget<StratumCaret>(caret).customSize, 16);
        expect(tester.getSize(caret), const Size(16, 16));
        expect(tester.getSize(layoutBox.first).width, 12);
      });

      for (final (size, gap) in [
        (WidgetSize.large, 8.0),
        (WidgetSize.medium, 6.0),
        (WidgetSize.small, 6.0),
      ]) {
        testWidgets('${size.name} gap: the label and the caret stand '
            '$gap px apart', (tester) async {
          await tester.pumpWidget(
            _host(_Holder(log: const [], value: 0, size: size)),
          );

          final label = tester.getTopRight(find.text('Newest first')).dx;
          final caret = tester.getTopLeft(
            find
                .ancestor(
                  of: find.byType(StratumCaret),
                  matching: find.byType(SizedBox),
                )
                .first,
          );

          expect(caret.dx - label, gap);
        });
      }
    });

    group('right to left:', () {
      testWidgets('the caret sits at the end, after the picked label', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            textDirection: TextDirection.rtl,
            const SizedBox(
              width: _parentWidth,
              child: _Holder(log: [], value: 0),
            ),
          ),
        );

        final label = tester.getCenter(
          find.descendant(of: _subject, matching: find.text('Newest first')),
        );
        final caret = tester.getCenter(
          find.descendant(of: _subject, matching: find.byType(StratumCaret)),
        );

        expect(caret.dx, lessThan(label.dx));
        expect(
          tester
              .widget<StratumCaret>(
                find.descendant(
                  of: _subject,
                  matching: find.byType(StratumCaret),
                ),
              )
              .direction,
          StratumCaretDirection.down,
          reason: 'the caret glyph does not flip',
        );
      });

      testWidgets('a lead sits on the right under right-to-left text', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            textDirection: TextDirection.rtl,
            const SizedBox(
              width: _parentWidth,
              child: _Holder(log: [], value: 0, lead: _glyphLead),
            ),
          ),
        );

        final label = tester.getCenter(find.text('Newest first'));
        expect(tester.getCenter(_lead).dx, greaterThan(label.dx));
      });
    });
  });

  group('StratumTextDropdown shortcut press', () {
    /// The field under a scope whose shortcut runs [onInvoked].
    Widget host({
      required FocusNode focusNode,
      VoidCallback? onInvoked,
      bool reducesMotion = true,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: reducesMotion),
      child: _host(
        _declared(
          FocusScope(
            autofocus: true,
            child: _Holder(
              log: const [],
              focusNode: focusNode,
              shortcut: _findShortcut(),
            ),
          ),
          declared: [
            StratumKeyboardShortcut(
              id: 'find',
              keys: _primaryK,
              onInvoked: onInvoked ?? () {},
            ),
          ],
        ),
      ),
    );

    /// The border the box draws, then the alpha of its focus ring.
    List<Object?> lookOf(WidgetTester tester) => [
      tester.widget<ContainerLayout>(_box).style!.border,
      focusRingAlpha(tester, _subject),
    ];

    testWidgets('shortcut press: the keys show the focused border and let it '
        'go', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(host(focusNode: focusNode));
      final rest = lookOf(tester);
      focusNode.requestFocus();
      await tester.pump();
      final focused = lookOf(tester);
      expect(focused, isNot(rest));
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(lookOf(tester), rest);

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isFalse);
      expect(lookOf(tester), focused);

      await tester.pump(const Duration(milliseconds: 100));
      expect(lookOf(tester), rest);
    }, variant: _macOS);

    testWidgets('shortcut press: an action that focuses the field leaves the '
        'border as it is', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        host(
          focusNode: focusNode,
          onInvoked: focusNode.requestFocus,
          reducesMotion: false,
        ),
      );

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isTrue);
      var [border, alpha as double] = lookOf(tester);
      for (var time = 10; time <= 250; time += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        final [nextBorder, nextAlpha as double] = lookOf(tester);
        expect(nextBorder, border, reason: 'the border at $time ms');
        expect(
          nextAlpha,
          greaterThanOrEqualTo(alpha),
          reason: 'the ring at $time ms',
        );
        alpha = nextAlpha;
      }
      expect(alpha, greaterThan(0));
    }, variant: _macOS);

    testWidgets('shortcut press: the ring stays where the action focuses the '
        'field after a mouse click elsewhere', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        host(
          focusNode: focusNode,
          onInvoked: focusNode.requestFocus,
          reducesMotion: false,
        ),
      );
      await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
      await tester.pump();

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isTrue);
      var alpha = focusRingAlpha(tester, _subject);
      for (var time = 10; time <= 250; time += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        final next = focusRingAlpha(tester, _subject);
        expect(next, greaterThanOrEqualTo(alpha), reason: 'at $time ms');
        alpha = next;
      }
      expect(alpha, greaterThan(0));
    }, variant: _macOS);
  });
}
