import 'dart:math';

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/rendering.dart'
    show RenderBox, RenderObject, RenderParagraph, RenderProxyBox;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTarget, FieldTargetHost, RenderFieldTarget, fieldTargetExtent;
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../common/drawn_look.dart';

const _parentWidth = 360.0;

/// The field width at which 200% text leaves the value no room beside a prefix
/// and a suffix.
const _fieldWidth = 340.0;
const _label = 'API key';
const _searchIcon = IconData(0xe001);
const _copyIcon = IconData(0xe002);
const _prefix = 'https://';
const _suffix = 'kg';
const _buttonLabel = 'Copy';
const List<StratumDropdownOption<String>> _options = [
  StratumDropdownOption(value: 'a', label: 'Picked'),
];

const List<WidgetSize> _steps = [
  WidgetSize.large,
  WidgetSize.medium,
  WidgetSize.small,
];

/// [child] in a parent [_parentWidth] px wide, under a theme, the overlay an
/// editable text asks for, and the app's default Tab keys.
Widget _host(
  Widget child, {
  double scale = 1,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
}) => Shortcuts(
  shortcuts: WidgetsApp.defaultShortcuts,
  child: Actions(
    actions: WidgetsApp.defaultActions,
    child: FocusScope(
      autofocus: true,
      child: themedHost(
        textDirection: textDirection,
        theme: theme,
        Overlay.wrap(
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Center(
                child: SizedBox(width: _parentWidth, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Finder get _subject => find.byType(StratumTextInput).first;
Finder get _editable =>
    find.descendant(of: _subject, matching: find.byType(EditableText));
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;
Finder get _button => find.byType(StratumButton);

const _disabledOpacity = 0.31;

/// The default theme with a disabled opacity no other value equals, so a fade
/// applied twice cannot pass for one.
final StratumThemeData _fadeTheme = fakeTheme.copyWith(
  opacity: StratumOpacityTokens.fromMap({
    'disabled': _disabledOpacity,
    'scrim': 0.5,
    'media-plate': 0.6,
  }),
);

/// The opacity [target] draws at, every fade above it multiplied.
double _opacityOf(Finder target) {
  var product = 1.0;
  for (final element
      in find
          .ancestor(
            of: target,
            matching: find.byWidgetPredicate(
              (widget) => widget is Opacity || widget is AnimatedOpacity,
            ),
          )
          .evaluate()) {
    product *= switch (element.widget) {
      Opacity(:final opacity) => opacity,
      AnimatedOpacity(:final opacity) => opacity,
      _ => 1.0,
    };
  }
  return product;
}

/// A point 1 px inside [area] on a side that reaches past [drawn], or null.
Offset? _outerPoint(Rect area, Rect drawn) {
  for (final point in [
    area.centerLeft + const Offset(1, 0),
    area.centerRight - const Offset(1, 0),
    area.topCenter + const Offset(0, 1),
    area.bottomCenter - const Offset(0, 1),
  ]) {
    if (!drawn.contains(point)) return point;
  }
  return null;
}

/// Whether a pointer at [point] hits [control] or a part of it.
bool _reaches(WidgetTester tester, Finder control, Offset point) {
  final target = tester.renderObject(control);
  return tester.hitTestOnBinding(point).path.any((entry) {
    final hit = entry.target;
    return hit is RenderObject && _isWithin(hit, target);
  });
}

bool _isWithin(RenderObject object, RenderObject ancestor) {
  for (RenderObject? node = object; node != null; node = node.parent) {
    if (identical(node, ancestor)) return true;
  }
  return false;
}

/// The surface a prefix or suffix [text] draws on.
ContainerLayout _surface(WidgetTester tester, String text) => tester.widget(
  find
      .ancestor(of: find.text(text), matching: find.byType(ContainerLayout))
      .first,
);

Rect _surfaceRect(WidgetTester tester, String text) => tester.getRect(
  find
      .ancestor(of: find.text(text), matching: find.byType(ContainerLayout))
      .first,
);

/// The row that lays out the box parts, under the box's intrinsic height and
/// its minimum height.
RenderBox _row(WidgetTester tester) {
  final intrinsic = tester.renderObject<RenderProxyBox>(
    find.descendant(of: _subject, matching: find.byType(IntrinsicHeight)),
  );
  return (intrinsic.child! as RenderProxyBox).child!;
}

int _nodeCount(SemanticsNode node) {
  var count = 1;
  node.visitChildren((child) {
    count += _nodeCount(child);
    return true;
  });
  return count;
}

int _treeSize(WidgetTester tester) => _nodeCount(
  tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
);

/// Whether the focused node sits inside a widget of type [T].
bool _focusIsIn<T extends Widget>() =>
    FocusManager.instance.primaryFocus!.context!
        .findAncestorWidgetOfExactType<T>() !=
    null;

/// The first error [widget] reports while it pumps; a build that fails also
/// fails the layout under it, and those later errors are dropped.
Future<Object?> _firstError(WidgetTester tester, Widget widget) async {
  final errors = <Object>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) => errors.add(details.exception);
  try {
    await tester.pumpWidget(widget);
  } finally {
    FlutterError.onError = previous;
  }
  return errors.firstOrNull;
}

void main() {
  group('StratumTextInput items', () {
    for (final (step, left, icon, gap, height) in [
      (WidgetSize.large, 12.0, 24.0, 8.0, 48.0),
      (WidgetSize.medium, 10.0, 20.0, 6.0, 40.0),
      (WidgetSize.small, 8.0, 16.0, 8.0, 32.0),
    ]) {
      testWidgets('design: a ${step.name} left icon sits $left px from the '
          'box start, is $icon px, and leads the text by $gap px in a '
          '$height px box', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              leftItem: const StratumTextInputLeftItem.icon(icon: _searchIcon),
            ),
          ),
        );

        final box = tester.getRect(_box);
        final glyph = tester.getRect(find.byIcon(_searchIcon));
        expect(glyph.left - box.left, left);
        expect(glyph.size, Size.square(icon));
        expect(tester.getRect(_editable).left - glyph.right, gap);
        expect(box.height, height);
      });
    }

    for (final step in _steps) {
      final metrics = StratumTextInputMetrics.of(step);

      testWidgets('size: a ${step.name} left icon draws its glyph at the '
          'step and the value starts after its padding', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              leftItem: const StratumTextInputLeftItem.icon(icon: _searchIcon),
            ),
          ),
        );
        final box = tester.getRect(_box);
        final glyph = tester.getRect(find.byIcon(_searchIcon));
        expect(glyph.size, Size.square(metrics.iconSize));
        expect(glyph.left - box.left, metrics.leftIconPadding.start);
        expect(
          tester.getRect(_editable).left - glyph.right,
          metrics.leftIconPadding.end,
        );
        expect(box.height, metrics.height);
      });

      testWidgets('size: a ${step.name} right icon draws its glyph at the '
          'step with its padding to the box end', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              rightItem: const StratumTextInputRightItem.icon(icon: _copyIcon),
            ),
          ),
        );
        final box = tester.getRect(_box);
        final glyph = tester.getRect(find.byIcon(_copyIcon));
        expect(glyph.size, Size.square(metrics.iconSize));
        expect(box.right - glyph.right, metrics.rightIconPadding.end);
        expect(
          glyph.left - tester.getRect(_editable).right,
          metrics.itemGap + metrics.rightIconPadding.start,
        );
        expect(box.height, metrics.height);
      });

      testWidgets('size: a ${step.name} acting icon draws the same glyph '
          'rect as a decorative one', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              leftItem: const StratumTextInputLeftItem.icon(icon: _searchIcon),
            ),
          ),
        );
        final decorative = tester.getRect(find.byIcon(_searchIcon));
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              leftItem: StratumTextInputLeftItem.icon(
                icon: _searchIcon,
                semanticLabel: 'Search',
                onPressed: () {},
              ),
            ),
          ),
        );
        expect(find.byType(StratumIconButton), findsOneWidget);
        expect(tester.getRect(find.byIcon(_searchIcon)), decorative);
        expect(tester.getRect(_box).height, metrics.height);
      });

      testWidgets('size: a ${step.name} prefix fills the box start and the '
          'value starts its padding after it', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              leftItem: const StratumTextInputLeftItem.prefix(_prefix),
            ),
          ),
        );
        final box = tester.getRect(_box);
        final surface = _surfaceRect(tester, _prefix);
        expect(surface.left, box.left);
        expect(surface.height, box.height);
        expect(
          tester.getRect(_editable).left - surface.right,
          metrics.affixPadding,
        );
        final text = tester.getRect(find.text(_prefix));
        expect(text.left - surface.left, metrics.affixPadding);
        expect(
          tester.widget<Text>(find.text(_prefix)).style!.fontSize,
          metrics.prefixTextStyle.build(tester.element(_editable)).fontSize,
        );
        expect(box.height, metrics.height);
      });

      testWidgets('size: a ${step.name} suffix fills the box end with its '
          'text at the step', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              rightItem: const StratumTextInputRightItem.suffix(_suffix),
            ),
          ),
        );
        final box = tester.getRect(_box);
        final surface = _surfaceRect(tester, _suffix);
        expect(surface.right, box.right);
        expect(surface.height, box.height);
        final text = tester.getRect(find.text(_suffix));
        expect(surface.right - text.right, metrics.affixPadding);
        expect(
          tester.widget<Text>(find.text(_suffix)).style!.fontSize,
          metrics.suffixTextStyle.build(tester.element(_editable)).fontSize,
        );
        expect(box.height, metrics.height);
      });

      testWidgets('size: a ${step.name} button draws at its height with its '
          'padding to the box end, keeping the box height', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              rightItem: StratumTextInputRightItem.button(
                label: _buttonLabel,
                onPressed: () {},
              ),
            ),
          ),
        );
        final box = tester.getRect(_box);
        final button = tester.getRect(_button);
        expect(button.height, metrics.buttonHeight);
        expect(box.right - button.right, metrics.buttonPadding);
        expect(box.height, metrics.height);
        expect(find.text(_buttonLabel), findsOneWidget);
        final drawn = tester.widget<StratumButton>(_button);
        expect(drawn.style, StratumButtonStyle.shaded);
        expect(
          drawn.size,
          step == WidgetSize.large ? WidgetSize.medium : WidgetSize.small,
        );
      });
    }

    for (final (size, step) in [
      (WidgetSize.tiny, WidgetSize.small),
      (WidgetSize.extraHuge, WidgetSize.large),
    ]) {
      testWidgets('size: a ${size.name} field rounds its prefix and button as '
          'the ${step.name} step does', (tester) async {
        Future<List<BorderRadiusGeometry?>> corners(WidgetSize at) async {
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                size: at,
                leftItem: const StratumTextInputLeftItem.prefix(_prefix),
                rightItem: StratumTextInputRightItem.button(
                  label: _buttonLabel,
                  onPressed: () {},
                ),
              ),
            ),
          );
          // The second box above the prefix text clips the surface to the
          // box's corners.
          final clip = tester
              .widgetList<ContainerLayout>(
                find.ancestor(
                  of: find.text(_prefix),
                  matching: find.byType(ContainerLayout),
                ),
              )
              .elementAt(1);
          return [
            clip.style!.borderRadius,
            tester.widget<StratumButton>(_button).customStyle!.borderRadius,
          ];
        }

        expect(await corners(size), await corners(step));
      });
    }

    testWidgets('empty: a field with no items draws no item on either side', (
      tester,
    ) async {
      final metrics = StratumTextInputMetrics.of(WidgetSize.large);
      await tester.pumpWidget(
        _host(const StratumTextInput(size: WidgetSize.large)),
      );
      expect(find.byType(Icon), findsNothing);
      expect(_button, findsNothing);
      expect(
        tester.getRect(_editable).left - tester.getRect(_box).left,
        metrics.horizontalPadding,
      );
    });

    testWidgets('rtl: under right-to-left text the left item draws at the '
        'right and the right item at the left', (tester) async {
      await tester.pumpWidget(
        _host(
          textDirection: TextDirection.rtl,
          StratumTextInput(
            leftItem: const StratumTextInputLeftItem.icon(icon: _searchIcon),
            rightItem: StratumTextInputRightItem.button(
              label: _buttonLabel,
              onPressed: () {},
            ),
          ),
        ),
      );
      final editor = tester.getRect(_editable);
      expect(
        tester.getRect(find.byIcon(_searchIcon)).left,
        greaterThan(editor.right),
      );
      expect(tester.getRect(_button).right, lessThan(editor.left));
    });

    for (final (name, step, customHeight) in [
      for (final step in _steps) (step.name, step, null),
      ('a short custom height', WidgetSize.small, 24.0),
    ]) {
      testWidgets('target size: at $name every acting item target meets the '
          'minimum target size', (tester) async {
        final handle = tester.ensureSemantics();
        for (final rightItem in [
          StratumTextInputRightItem.button(
            label: _buttonLabel,
            onPressed: () {},
          ),
          StratumTextInputRightItem.icon(
            icon: _copyIcon,
            semanticLabel: 'Copy key',
            onPressed: () {},
          ),
        ]) {
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                size: step,
                customHeight: customHeight,
                rightItem: rightItem,
                leftItem: StratumTextInputLeftItem.icon(
                  icon: _searchIcon,
                  semanticLabel: 'Search',
                  onPressed: () {},
                ),
              ),
            ),
          );
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
        }
        handle.dispose();
      });
    }

    for (final platform in [
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    ]) {
      for (final step in _steps) {
        testWidgets('target size: at ${step.name} on ${platform.name} every '
            'acting item takes the field tap extent inside the box', (
          tester,
        ) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          const dropdown = StratumTextDropdown<int>(
            options: [StratumDropdownOption(value: 0, label: 'Newest')],
            value: 0,
            semanticLabel: 'Sort by',
          );
          final cases = <(String, StratumTextInput, Finder)>[
            (
              'left icon',
              StratumTextInput(
                size: step,
                leftItem: StratumTextInputLeftItem.icon(
                  icon: _searchIcon,
                  semanticLabel: 'Search',
                  onPressed: () {},
                ),
              ),
              find.byType(StratumIconButton),
            ),
            (
              'right icon',
              StratumTextInput(
                size: step,
                rightItem: StratumTextInputRightItem.icon(
                  icon: _copyIcon,
                  semanticLabel: 'Copy key',
                  onPressed: () {},
                ),
              ),
              find.byType(StratumIconButton),
            ),
            (
              'right button',
              StratumTextInput(
                size: step,
                rightItem: StratumTextInputRightItem.button(
                  label: _buttonLabel,
                  onPressed: () {},
                ),
              ),
              _button,
            ),
            (
              'left dropdown',
              StratumTextInput(
                size: step,
                leftItem: const StratumTextInputLeftItem.dropdown(dropdown),
              ),
              find.byType(StratumTextDropdown<int>),
            ),
            (
              'right dropdown',
              StratumTextInput(
                size: step,
                rightItem: const StratumTextInputRightItem.dropdown(dropdown),
              ),
              find.byType(StratumTextDropdown<int>),
            ),
          ];
          for (final (name, field, control) in cases) {
            await tester.pumpWidget(_host(field));
            final box = tester.getRect(_box);
            final drawn = tester.getRect(control);
            final extent = fieldTargetExtent(
              step: step,
              platform: platform,
              boxHeight: box.height,
            );
            var area = Rect.fromCenter(
              center: drawn.center,
              width: max(drawn.width, extent),
              height: max(drawn.height, extent),
            );
            area = area
                .shift(
                  Offset(
                    max(0, box.left - area.left) +
                        min(0, box.right - area.right),
                    max(0, box.top - area.top) +
                        min(0, box.bottom - area.bottom),
                  ),
                )
                .intersect(box);
            for (final point in [
              area.topLeft + const Offset(1, 1),
              area.topRight + const Offset(-1, 1),
              area.bottomLeft + const Offset(1, -1),
              area.bottomRight + const Offset(-1, -1),
            ]) {
              expect(
                _reaches(tester, control, point),
                isTrue,
                reason: '$name $point',
              );
            }
          }
        });
      }
    }

    for (final (platform, side) in [
      (TargetPlatform.iOS, 'right'),
      (TargetPlatform.android, 'left'),
      (TargetPlatform.android, 'right'),
    ]) {
      testWidgets('target size: on ${platform.name} a tap inside the extended '
          'area runs a large $side item and a tap 1 px above the box misses', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var presses = 0;
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: WidgetSize.large,
              leftItem: side == 'left'
                  ? StratumTextInputLeftItem.icon(
                      icon: _searchIcon,
                      semanticLabel: 'Search',
                      onPressed: () => presses++,
                    )
                  : null,
              rightItem: side == 'right'
                  ? StratumTextInputRightItem.button(
                      label: _buttonLabel,
                      onPressed: () => presses++,
                    )
                  : null,
            ),
          ),
        );
        final box = tester.getRect(_box);
        final target = find.byType(FieldTarget);
        final area = tester
            .renderObject<RenderFieldTarget>(target)
            .hitRectIn(
              tester.renderObject<RenderBox>(find.byType(FieldTargetHost)),
            )
            .shift(box.topLeft);
        await tester.tapAt(Offset(area.center.dx, box.top - 1));
        await tester.pump(const Duration(milliseconds: 500));
        expect(presses, 0);
        final point = _outerPoint(area, tester.getRect(target));
        expect(point, isNotNull);
        await tester.tapAt(point!);
        await tester.pump(const Duration(milliseconds: 500));
        expect(presses, 1);
      });
    }

    for (final step in _steps) {
      testWidgets('target size: at ${step.name} a tap anywhere in an acting '
          "icon's padded rect runs it", (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              size: step,
              rightItem: StratumTextInputRightItem.icon(
                icon: _copyIcon,
                semanticLabel: 'Copy key',
                onPressed: () => presses++,
              ),
            ),
          ),
        );
        final metrics = StratumTextInputMetrics.of(step);
        final box = tester.getRect(_box);
        // The padded rect's end top corner, inside by one px.
        await tester.tapAt(box.topRight + const Offset(-1, 1));
        await tester.pump(const Duration(milliseconds: 500));
        expect(presses, 1);
        final glyph = tester.getRect(find.byIcon(_copyIcon));
        expect(
          tester.getRect(find.byType(StratumIconButton)),
          Rect.fromLTRB(
            glyph.left - metrics.rightIconPadding.start,
            box.top,
            box.right,
            box.bottom,
          ),
        );
      });
    }

    for (final press in ['a long press', 'a right click']) {
      testWidgets('press: $press on a button item leaves the field unfocused '
          'with its caret and no menu, and a tap still runs it', (
        tester,
      ) async {
        var presses = 0;
        final controller = TextEditingController(text: 'hello world');
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              controller: controller,
              focusNode: focusNode,
              rightItem: StratumTextInputRightItem.button(
                label: _buttonLabel,
                onPressed: () => presses++,
              ),
            ),
          ),
        );
        final selection = controller.selection;
        if (press == 'a long press') {
          await tester.longPress(_button);
        } else {
          await tester.tap(_button, buttons: kSecondaryButton);
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(focusNode.hasFocus, isFalse);
        expect(controller.selection, selection);
        expect(
          tester.state<EditableTextState>(_editable).selectionOverlay,
          isNull,
        );
        presses = 0;
        await tester.tap(_button);
        await tester.pump(const Duration(milliseconds: 500));
        expect(presses, 1);
      });
    }

    for (final (name, field, part) in [
      (
        'prefix',
        const StratumTextInput(
          leftItem: StratumTextInputLeftItem.prefix(_prefix),
        ),
        find.text(_prefix),
      ),
      (
        'suffix',
        const StratumTextInput(
          rightItem: StratumTextInputRightItem.suffix(_suffix),
        ),
        find.text(_suffix),
      ),
      (
        'decorative left icon',
        const StratumTextInput(
          leftItem: StratumTextInputLeftItem.icon(icon: _searchIcon),
        ),
        find.byIcon(_searchIcon),
      ),
      (
        'decorative right icon',
        const StratumTextInput(
          rightItem: StratumTextInputRightItem.icon(icon: _copyIcon),
        ),
        find.byIcon(_copyIcon),
      ),
    ]) {
      testWidgets('press: a tap on a $name focuses the field', (tester) async {
        await tester.pumpWidget(_host(field));
        await tester.tap(part);
        await tester.pump();
        expect(
          tester.state<EditableTextState>(_editable).widget.focusNode.hasFocus,
          isTrue,
        );
      });
    }

    group('semantics', () {
      testWidgets('a decorative icon adds no node', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const StratumTextInput(label: _label)));
        final without = _treeSize(tester);
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              label: _label,
              leftItem: StratumTextInputLeftItem.icon(icon: _searchIcon),
            ),
          ),
        );
        expect(find.byIcon(_searchIcon), findsOneWidget);
        expect(_treeSize(tester), without);
        handle.dispose();
      });

      testWidgets('an icon that acts reads as a button with its name', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              label: _label,
              rightItem: StratumTextInputRightItem.icon(
                icon: _copyIcon,
                semanticLabel: 'Copy key',
                onPressed: () {},
              ),
            ),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Copy key')),
          isSemantics(label: 'Copy key', isButton: true),
        );
        handle.dispose();
      });

      testWidgets('a button item reads as a button with its label', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              label: _label,
              rightItem: StratumTextInputRightItem.button(
                label: _buttonLabel,
                onPressed: () {},
              ),
            ),
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(_buttonLabel)),
          isSemantics(label: _buttonLabel, isButton: true),
        );
        handle.dispose();
      });
    });

    group('tab', () {
      testWidgets('Tab reaches the acting left icon, then the field, then the '
          'right button, then leaves', (tester) async {
        final before = FocusNode();
        final field = FocusNode();
        final after = FocusNode();
        addTearDown(before.dispose);
        addTearDown(field.dispose);
        addTearDown(after.dispose);
        await tester.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StratumTextInput(focusNode: before),
                StratumTextInput(
                  focusNode: field,
                  leftItem: StratumTextInputLeftItem.icon(
                    icon: _searchIcon,
                    semanticLabel: 'Search',
                    onPressed: () {},
                  ),
                  rightItem: StratumTextInputRightItem.button(
                    label: _buttonLabel,
                    onPressed: () {},
                  ),
                ),
                StratumTextInput(focusNode: after),
              ],
            ),
          ),
        );
        before.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusIsIn<StratumIconButton>(), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(field.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusIsIn<StratumButton>(), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(after.hasFocus, isTrue);
      });

      testWidgets(
        'a decorative icon, a prefix, and a suffix take no Tab stop',
        (tester) async {
          final before = FocusNode();
          final first = FocusNode();
          final second = FocusNode();
          final after = FocusNode();
          for (final node in [before, first, second, after]) {
            addTearDown(node.dispose);
          }
          await tester.pumpWidget(
            _host(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StratumTextInput(focusNode: before),
                  StratumTextInput(
                    focusNode: first,
                    leftItem: const StratumTextInputLeftItem.icon(
                      icon: _searchIcon,
                    ),
                    rightItem: const StratumTextInputRightItem.suffix(_suffix),
                  ),
                  StratumTextInput(
                    focusNode: second,
                    leftItem: const StratumTextInputLeftItem.prefix(_prefix),
                    rightItem: const StratumTextInputRightItem.icon(
                      icon: _copyIcon,
                    ),
                  ),
                  StratumTextInput(focusNode: after),
                ],
              ),
            ),
          );
          before.requestFocus();
          await tester.pump();
          for (final next in [first, second, after]) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            expect(next.hasFocus, isTrue);
          }
        },
      );
    });

    group('disabled look', () {
      for (final (name, field, leaf) in [
        (
          'a decorative icon',
          const StratumTextInput(
            disabled: true,
            leftItem: StratumTextInputLeftItem.icon(icon: _searchIcon),
          ),
          find.byIcon(_searchIcon),
        ),
        (
          'an icon button',
          StratumTextInput(
            disabled: true,
            rightItem: StratumTextInputRightItem.icon(
              icon: _copyIcon,
              semanticLabel: 'Copy',
              onPressed: () {},
            ),
          ),
          find.byIcon(_copyIcon),
        ),
        (
          'a prefix',
          const StratumTextInput(
            disabled: true,
            leftItem: StratumTextInputLeftItem.prefix(_prefix),
          ),
          find.text(_prefix),
        ),
        (
          'a suffix',
          const StratumTextInput(
            disabled: true,
            rightItem: StratumTextInputRightItem.suffix(_suffix),
          ),
          find.text(_suffix),
        ),
        (
          'a button',
          StratumTextInput(
            disabled: true,
            rightItem: StratumTextInputRightItem.button(
              label: _buttonLabel,
              onPressed: () {},
            ),
          ),
          find.text(_buttonLabel),
        ),
      ]) {
        testWidgets("disabled: $name draws at the theme's disabled opacity "
            'once', (tester) async {
          await tester.pumpWidget(_host(theme: _fadeTheme, field));
          await tester.pump(const Duration(seconds: 1));

          expect(_opacityOf(leaf), _disabledOpacity);
        });
      }

      testWidgets('disabled field: each item, tag, tag remove button, and '
          'dropdown item draws at full opacity under the field fade', (
        tester,
      ) async {
        for (final field in [
          ({required bool disabled}) => StratumTextInput(
            disabled: disabled,
            leftItem: const StratumTextInputLeftItem.dropdown(
              StratumTextDropdown<String>(
                semanticLabel: 'Scheme',
                options: _options,
                value: 'a',
              ),
            ),
            rightItem: const StratumTextInputRightItem.dropdown(
              StratumTextDropdown<String>(
                semanticLabel: 'Unit',
                options: _options,
                value: 'a',
              ),
            ),
          ),
          ({required bool disabled}) => StratumTextInput(
            disabled: disabled,
            leftItem: const StratumTextInputLeftItem.prefix(_prefix),
            rightItem: StratumTextInputRightItem.icon(
              icon: _copyIcon,
              semanticLabel: 'Copy',
              onPressed: () {},
            ),
          ),
          ({required bool disabled}) => StratumTextInput(
            disabled: disabled,
            leftItem: const StratumTextInputLeftItem.icon(icon: _searchIcon),
            rightItem: StratumTextInputRightItem.button(
              label: _buttonLabel,
              onPressed: () {},
            ),
          ),
          ({required bool disabled}) => StratumTextInput(
            disabled: disabled,
            rightItem: const StratumTextInputRightItem.suffix(_suffix),
          ),
        ]) {
          Future<List<(String, Color?, double)>> draw(Widget child) async {
            await tester.pumpWidget(_host(theme: _fadeTheme, child));
            await tester.pumpAndSettle();
            return drawnLook(_subject);
          }

          await tester.pumpWidget(const SizedBox());
          final enabled = await draw(field(disabled: false));

          expect(
            await draw(field(disabled: true)),
            fadedLook(enabled, _disabledOpacity),
          );
          expect(
            await draw(
              StratumDisabled(
                disabled: true,
                dims: false,
                child: field(disabled: false),
              ),
            ),
            enabled,
          );
        }
      });

      testWidgets('a disabled field inside a disabled card fades once', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            theme: _fadeTheme,
            const StratumDisabled(
              disabled: true,
              child: StratumTextInput(
                disabled: true,
                leftItem: StratumTextInputLeftItem.prefix(_prefix),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_opacityOf(_editable), _disabledOpacity);
        expect(_opacityOf(find.text(_prefix)), _disabledOpacity);
      });

      testWidgets('disabled: a button item with no press action draws at the '
          "theme's disabled opacity, reads as disabled, and takes no Tab stop "
          'or press, under the forbidden c‍ursor', (tester) async {
        final handle = tester.ensureSemantics();
        final focusNode = FocusNode();
        final after = FocusNode();
        addTearDown(focusNode.dispose);
        addTearDown(after.dispose);
        await tester.pumpWidget(
          _host(
            theme: _fadeTheme,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StratumTextInput(
                  focusNode: focusNode,
                  rightItem: const StratumTextInputRightItem.button(
                    label: _buttonLabel,
                    onPressed: null,
                  ),
                ),
                StratumTextInput(focusNode: after),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_opacityOf(find.text(_buttonLabel)), _disabledOpacity);
        expect(
          tester.getSemantics(find.bySemanticsLabel(_buttonLabel)),
          isSemantics(
            label: _buttonLabel,
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        expect(
          await cursorAt(tester, tester.getCenter(find.text(_buttonLabel))),
          SystemMouseCursors.forbidden,
        );
        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(after.hasFocus, isTrue);
        handle.dispose();
      });

      testWidgets('a disabled field fades a button item with no press action '
          'once', (tester) async {
        await tester.pumpWidget(
          _host(
            theme: _fadeTheme,
            const StratumTextInput(
              disabled: true,
              rightItem: StratumTextInputRightItem.button(
                label: _buttonLabel,
                onPressed: null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_opacityOf(find.text(_buttonLabel)), _disabledOpacity);
      });

      testWidgets('enabled: an item draws at full opacity', (tester) async {
        await tester.pumpWidget(
          _host(
            theme: _fadeTheme,
            const StratumTextInput(
              leftItem: StratumTextInputLeftItem.prefix(_prefix),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        expect(_opacityOf(find.text(_prefix)), 1);
      });
    });

    group('prefix and suffix', () {
      for (final (name, scale, customHeight) in [
        ('a 60 px custom height', 1.0, 60.0),
        ('200% text', 2.0, null),
      ]) {
        testWidgets('at $name the prefix and suffix surfaces fill the box '
            'height', (tester) async {
          for (final (text, field) in [
            (
              _prefix,
              StratumTextInput(
                customHeight: customHeight,
                leftItem: const StratumTextInputLeftItem.prefix(_prefix),
              ),
            ),
            (
              _suffix,
              StratumTextInput(
                customHeight: customHeight,
                rightItem: const StratumTextInputRightItem.suffix(_suffix),
              ),
            ),
          ]) {
            await tester.pumpWidget(_host(scale: scale, field));
            expect(tester.takeException(), isNull);
            final box = tester.getRect(_box);
            if (customHeight != null) expect(box.height, customHeight);
            final surface = _surfaceRect(tester, text);
            expect(surface.top, box.top);
            expect(surface.bottom, box.bottom);
            final editor = tester.getRect(_editable);
            expect(editor.center.dy, moreOrLessEquals(box.center.dy));
          }
        });
      }

      testWidgets('in a narrow parent the prefix and suffix keep their width '
          'and the value narrows first', (tester) async {
        Widget field(double width) => _host(
          StratumTextInput(
            customWidth: width,
            leftItem: const StratumTextInputLeftItem.prefix(_prefix),
            rightItem: const StratumTextInputRightItem.suffix(_suffix),
          ),
        );
        await tester.pumpWidget(field(_parentWidth));
        final prefixWide = _surfaceRect(tester, _prefix).width;
        final suffixWide = _surfaceRect(tester, _suffix).width;
        final editorWide = tester.getRect(_editable).width;
        await tester.pumpWidget(field(240));
        expect(tester.takeException(), isNull);
        expect(_surfaceRect(tester, _prefix).width, prefixWide);
        expect(_surfaceRect(tester, _suffix).width, suffixWide);
        expect(tester.getRect(_editable).width, lessThan(editorWide));
      });

      for (final direction in TextDirection.values) {
        testWidgets('at 200% text in $_fieldWidth px under ${direction.name} '
            'the value runs out first, then the prefix shrinks with an '
            'ellipsis while the suffix keeps its width', (tester) async {
          Widget field({bool prefix = true, bool suffix = true}) => _host(
            scale: 2,
            textDirection: direction,
            StratumTextInput(
              customWidth: _fieldWidth,
              leftItem: prefix
                  ? const StratumTextInputLeftItem.prefix(_prefix)
                  : null,
              rightItem: suffix
                  ? const StratumTextInputRightItem.suffix(_suffix)
                  : null,
            ),
          );
          await tester.pumpWidget(field(prefix: false));
          final suffixAlone = _surfaceRect(tester, _suffix).width;
          await tester.pumpWidget(field(suffix: false));
          final prefixAlone = _surfaceRect(tester, _prefix).width;
          await tester.pumpWidget(field());
          expect(tester.takeException(), isNull);
          expect(tester.getRect(_editable).width, 0);
          expect(_surfaceRect(tester, _suffix).width, suffixAlone);
          expect(_surfaceRect(tester, _prefix).width, lessThan(prefixAlone));
          expect(
            tester
                .renderObject<RenderParagraph>(find.text(_prefix))
                .didExceedMaxLines,
            isTrue,
          );
          final box = tester.getRect(_box);
          final prefixRect = _surfaceRect(tester, _prefix);
          if (direction == TextDirection.ltr) {
            expect(prefixRect.left, box.left);
          } else {
            expect(prefixRect.right, box.right);
          }
        });
      }

      testWidgets('a long prefix in a narrow field ellipsizes once the value '
          'runs out of room and overflows nothing', (tester) async {
        const long = 'https://a-long-host-name.example.com/';
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              customWidth: 160,
              leftItem: StratumTextInputLeftItem.prefix(long),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getRect(_editable).width, 0);
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(long))
              .didExceedMaxLines,
          isTrue,
        );
        expect(
          _surfaceRect(tester, long).right,
          lessThanOrEqualTo(tester.getRect(_box).right),
        );
      });

      testWidgets('under right-to-left text a prefix draws its divider on its '
          'left, facing the value', (tester) async {
        await tester.pumpWidget(
          _host(
            textDirection: TextDirection.rtl,
            const StratumTextInput(
              leftItem: StratumTextInputLeftItem.prefix(_prefix),
            ),
          ),
        );
        expect(
          _surface(tester, _prefix).style!.border,
          Border(
            left: BorderSide(color: fakeTheme.color.border.defaults.normal),
          ),
        );
        expect(
          _surfaceRect(tester, _prefix).left,
          greaterThan(tester.getRect(_editable).right),
        );
      });

      testWidgets('a prefix draws on the surface fill with the divider at '
          'its end and the secondary text color', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              leftItem: StratumTextInputLeftItem.prefix(_prefix),
            ),
          ),
        );
        final style = _surface(tester, _prefix).style!;
        final colors = fakeTheme.color;
        expect(style.backgroundColor, colors.background.defaults.surfaceLight);
        expect(
          style.border,
          Border(right: BorderSide(color: colors.border.defaults.normal)),
        );
        expect(
          tester.widget<Text>(find.text(_prefix)).style!.color,
          colors.text.defaults.secondary,
        );
      });

      testWidgets('a suffix draws on the surface fill with the divider at '
          'its start and the secondary text color', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              rightItem: StratumTextInputRightItem.suffix(_suffix),
            ),
          ),
        );
        final style = _surface(tester, _suffix).style!;
        final colors = fakeTheme.color;
        expect(style.backgroundColor, colors.background.defaults.surfaceLight);
        expect(
          style.border,
          Border(left: BorderSide(color: colors.border.defaults.normal)),
        );
        expect(
          tester.widget<Text>(find.text(_suffix)).style!.color,
          colors.text.defaults.secondary,
        );
      });

      testWidgets('an icon draws in the secondary icon color', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              leftItem: StratumTextInputLeftItem.icon(icon: _searchIcon),
            ),
          ),
        );
        expect(
          tester.widget<Icon>(find.byIcon(_searchIcon)).color,
          fakeTheme.color.icon.defaults.secondary,
        );
      });
    });

    group('scale', () {
      testWidgets('at 200% text on the small size, a left icon and a right '
          'button overflow nothing and the value narrows first', (
        tester,
      ) async {
        Widget field({required double scale}) => _host(
          scale: scale,
          StratumTextInput(
            size: WidgetSize.small,
            leftItem: const StratumTextInputLeftItem.icon(icon: _searchIcon),
            rightItem: StratumTextInputRightItem.button(
              label: _buttonLabel,
              onPressed: () {},
            ),
          ),
        );
        await tester.pumpWidget(field(scale: 1));
        final iconAtOne = tester.getRect(find.byIcon(_searchIcon)).width;
        final buttonAtOne = tester.getRect(_button).width;
        final editorAtOne = tester.getRect(_editable).width;
        final labelAtOne = tester.getRect(find.text(_buttonLabel)).height;
        await tester.pumpWidget(field(scale: 2));
        expect(tester.takeException(), isNull);
        expect(tester.getRect(find.byIcon(_searchIcon)).width, iconAtOne);
        expect(
          tester.getRect(_button).width,
          greaterThanOrEqualTo(buttonAtOne),
        );
        expect(tester.getRect(_editable).width, lessThan(editorAtOne));
        final button = tester.getRect(_button);
        expect(button.bottom, lessThanOrEqualTo(tester.getRect(_box).bottom));
        final label = tester.getRect(find.text(_buttonLabel));
        expect(label.height, greaterThan(labelAtOne));
        expect(label.top, greaterThanOrEqualTo(button.top));
        expect(label.bottom, lessThanOrEqualTo(button.bottom));
      });
    });

    group('row', () {
      testWidgets('items that cannot shrink and are wider than the field '
          'clip to the box and report the overflow in debug', (tester) async {
        await tester.pumpWidget(
          _host(
            scale: 2,
            StratumTextInput(
              customWidth: 160,
              leftItem: const StratumTextInputLeftItem.icon(icon: _searchIcon),
              rightItem: StratumTextInputRightItem.button(
                label: _buttonLabel,
                onPressed: () {},
              ),
            ),
          ),
        );
        expect(
          tester.takeException(),
          isA<FlutterError>().having(
            (error) => error.toString(),
            'message',
            contains('overflowed by'),
          ),
        );
        final row = _row(tester);
        expect(row, paints..clipRect(rect: Offset.zero & row.size));
      });

      testWidgets('under a loose height the dry layout and the layout give '
          'the same size', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              rightItem: StratumTextInputRightItem.suffix(_suffix),
            ),
          ),
        );
        final row = _row(tester);
        final loose = BoxConstraints(maxWidth: row.size.width, maxHeight: 500);
        final dry = row.getDryLayout(loose);
        row.layout(loose, parentUsesSize: true);
        expect(row.size, dry);
      });
    });

    group('dropdown item', () {
      const options = [
        StratumDropdownOption(value: 0, label: 'Newest'),
        StratumDropdownOption(value: 1, label: 'Oldest'),
      ];
      StratumTextDropdown<int> dropdown({
        FocusNode? focusNode,
        WidgetSize? size,
      }) => StratumTextDropdown<int>(
        options: options,
        value: 0,
        semanticLabel: 'Sort by',
        focusNode: focusNode,
        size: size,
      );

      testWidgets('custom height: at 24 px a dropdown item fits the box and '
          'its tap area stays inside it', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              customHeight: 24,
              leftItem: StratumTextInputLeftItem.dropdown(dropdown()),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final box = tester.getRect(_box);
        expect(box.height, 24);
        final trigger = tester.getRect(find.byType(StratumTextDropdown<int>));
        expect(trigger.top, greaterThanOrEqualTo(box.top));
        expect(trigger.bottom, lessThanOrEqualTo(box.bottom));
        final host = tester.renderObject<RenderBox>(
          find.byType(FieldTargetHost),
        );
        final area = tester
            .renderObject<RenderFieldTarget>(find.byType(FieldTarget))
            .hitRectIn(host);
        expect(area.height, lessThanOrEqualTo(24));
      });

      for (final (platform, step) in [
        (TargetPlatform.android, WidgetSize.large),
        (TargetPlatform.android, WidgetSize.medium),
        (TargetPlatform.iOS, WidgetSize.medium),
      ]) {
        testWidgets('target size: a ${step.name} dropdown item on '
            '${platform.name} takes the field tap extent around its drawn '
            'trigger, not the platform minimum', (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                size: step,
                rightItem: const StratumTextInputRightItem.dropdown(
                  StratumTextDropdown<int>(
                    options: options,
                    semanticLabel: 'Sort by',
                  ),
                ),
              ),
            ),
          );
          final trigger = find.byType(StratumTextDropdown<int>);
          final surface = find
              .descendant(of: trigger, matching: find.byType(ContainerLayout))
              .first;
          final drawn = drawnRectOf(tester.renderObject<RenderBox>(surface))
              .shift(tester.getTopLeft(surface));
          final extent = step == WidgetSize.large
              ? (platform == TargetPlatform.android ? 48.0 : 44.0)
              : 24.0;
          final reach = max(0.0, (extent - drawn.width) / 2);
          final reachY = max(
            0.0,
            (min(extent, tester.getSize(_box).height) - drawn.height) / 2,
          );
          final probes = <(Offset, bool)>[
            (Offset(drawn.left - reach + 1, drawn.center.dy), true),
            (Offset(drawn.left - reach - 1, drawn.center.dy), false),
            (Offset(drawn.center.dx, drawn.top - reachY + 1), true),
            (Offset(drawn.center.dx, drawn.top - reachY - 1), false),
            (Offset(drawn.center.dx, drawn.bottom + reachY - 1), true),
            (Offset(drawn.center.dx, drawn.bottom + reachY + 1), false),
          ];
          for (final (point, isReached) in probes) {
            expect(
              _reaches(tester, trigger, point),
              isReached,
              reason: '$point',
            );
          }
        });
      }

      for (final step in _steps) {
        testWidgets('size: a ${step.name} field draws a dropdown item on each '
            'side at the field step', (tester) async {
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                size: step,
                leftItem: StratumTextInputLeftItem.dropdown(dropdown()),
                rightItem: StratumTextInputRightItem.dropdown(dropdown()),
              ),
            ),
          );
          final triggers = find.byType(StratumTextDropdown<int>);
          expect(triggers, findsNWidgets(2));
          final height = StratumDropdownMetrics.of(step).height;
          for (final trigger in [triggers.first, triggers.last]) {
            final drawn = find
                .descendant(of: trigger, matching: find.byType(ContainerLayout))
                .first;
            final box = tester.renderObject<RenderBox>(drawn);
            expect(drawnRectOf(box).height, height);
            expect(
              tester
                  .widget<StratumPopupMenu>(
                    find.descendant(
                      of: trigger,
                      matching: find.byType(StratumPopupMenu),
                    ),
                  )
                  .size,
              step,
            );
          }
          expect(tester.getSize(_box).height, height);
          expect(
            tester.getRect(triggers.first).right,
            lessThan(tester.getRect(_editable).left + 1),
          );
          expect(
            tester.getRect(triggers.last).left,
            greaterThan(tester.getRect(_editable).right - 1),
          );
        });
      }

      for (final step in _steps) {
        testWidgets('narrow field: a ${step.name} field 120 px wide cuts a '
            'dropdown item no further than its padding, caret, and ellipsis', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                size: step,
                customWidth: 120,
                rightItem: const StratumTextInputRightItem.dropdown(
                  StratumTextDropdown<int>(
                    semanticLabel: 'Code',
                    value: 1,
                    options: [StratumDropdownOption(value: 1, label: '+66')],
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final box = tester.getRect(_box);
          final caret = tester.getRect(find.byType(StratumCaret));
          expect(caret.width, greaterThan(0));
          expect(caret.right, lessThanOrEqualTo(box.right));
        });
      }

      testWidgets(
        'narrow field: a large field that leaves the value its reserve '
        'keeps a short code whole',
        (tester) async {
          await tester.pumpWidget(
            _host(
              const StratumTextInput(
                size: WidgetSize.large,
                customWidth: 180,
                rightItem: StratumTextInputRightItem.dropdown(
                  StratumTextDropdown<int>(
                    semanticLabel: 'Code',
                    value: 1,
                    options: [StratumDropdownOption(value: 1, label: '+66')],
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final text = find.descendant(
            of: find.byType(StratumTextDropdown<int>),
            matching: find.text('+66'),
          );
          expect(
            tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
            isFalse,
          );
        },
      );

      for (final side in ['left', 'right']) {
        testWidgets('long label: a $side dropdown item picked with a label '
            'wider than the field ellipsizes it and leaves the value room to '
            'type', (tester) async {
          const long =
              'United Kingdom of Great Britain and Northern Ireland (+44)';
          const item = StratumTextDropdown<int>(
            semanticLabel: 'Code',
            value: 1,
            options: [StratumDropdownOption(value: 1, label: long)],
          );
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                customWidth: 300,
                leftItem: side == 'left'
                    ? const StratumTextInputLeftItem.dropdown(item)
                    : null,
                rightItem: side == 'right'
                    ? const StratumTextInputRightItem.dropdown(item)
                    : null,
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final box = tester.getRect(_box);
          final editable = tester.getRect(_editable);
          expect(editable.width, greaterThanOrEqualTo(24));
          final trigger = tester.getRect(find.byType(StratumTextDropdown<int>));
          expect(trigger.left, greaterThanOrEqualTo(box.left));
          expect(trigger.right, lessThanOrEqualTo(box.right));
        });
      }

      testWidgets('press: a tap on a disabled dropdown item focuses the '
          'field', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              leftItem: StratumTextInputLeftItem.dropdown(
                StratumTextDropdown<int>(
                  options: [StratumDropdownOption(value: 0, label: 'Newest')],
                  value: 0,
                  semanticLabel: 'Sort by',
                  disabled: true,
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byType(StratumTextDropdown<int>));
        await tester.pump();
        expect(
          tester.state<EditableTextState>(_editable).widget.focusNode.hasFocus,
          isTrue,
        );
      });

      testWidgets('Tab reaches the left dropdown, then the field, then the '
          'right dropdown, then leaves', (tester) async {
        final before = FocusNode();
        final left = FocusNode();
        final field = FocusNode();
        final right = FocusNode();
        final after = FocusNode();
        addTearDown(before.dispose);
        addTearDown(left.dispose);
        addTearDown(field.dispose);
        addTearDown(right.dispose);
        addTearDown(after.dispose);
        await tester.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StratumTextInput(focusNode: before),
                StratumTextInput(
                  focusNode: field,
                  leftItem: StratumTextInputLeftItem.dropdown(
                    dropdown(focusNode: left),
                  ),
                  rightItem: StratumTextInputRightItem.dropdown(
                    dropdown(focusNode: right),
                  ),
                ),
                StratumTextInput(focusNode: after),
              ],
            ),
          ),
        );
        before.requestFocus();
        await tester.pump();
        for (final node in [left, field, right, after]) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(node.hasFocus, isTrue);
        }
      });

      testWidgets('at 200% text the small field grows with the dropdown line '
          'and nothing overflows', (tester) async {
        await tester.pumpWidget(
          _host(
            scale: 2,
            StratumTextInput(
              size: WidgetSize.small,
              leftItem: StratumTextInputLeftItem.dropdown(dropdown()),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final unscaled = StratumDropdownMetrics.of(WidgetSize.small).height;
        expect(tester.getSize(_box).height, greaterThan(unscaled));
      });

      testWidgets('a dropdown that sets its own size does not build', (
        tester,
      ) async {
        final error = await _firstError(
          tester,
          _host(
            StratumTextInput(
              leftItem: StratumTextInputLeftItem.dropdown(
                dropdown(size: WidgetSize.small),
              ),
            ),
          ),
        );
        expect(error, isA<AssertionError>());
      });

      testWidgets('a widget that is not a text dropdown does not build', (
        tester,
      ) async {
        final error = await _firstError(
          tester,
          _host(
            const StratumTextInput(
              rightItem: StratumTextInputRightItem.dropdown(SizedBox()),
            ),
          ),
        );
        expect(error, isA<AssertionError>());
      });
    });
  });
}
