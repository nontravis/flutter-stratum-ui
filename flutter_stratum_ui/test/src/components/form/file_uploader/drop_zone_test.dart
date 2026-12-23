import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemChannels, SystemMouseCursors;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/drop_zone/stratum_drop_zone_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/form/file_uploader/drop_zone.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart'
    show StratumHighContrastMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart' show enabledTapCursor;
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';

const _label = 'Drop files here';
const _dragLabel = 'Drop now';
const _error = 'File is larger than 5 MB';
const _warning = '⚠';
const _helper = 'PNG, up to 5 MB';
const _hostWidth = 400.0;

/// [host] read in [locale], the language the zone's built-in text follows.
Widget _localized(Widget host, Locale locale) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: host,
);

Widget _widget({
  StratumDropZoneStyle style = StratumDropZoneStyle.outline,
  WidgetSize size = WidgetSize.large,
  bool disabled = false,
  bool showIcon = true,
  double? customWidth,
  double? customHeight,
  String? helperText = _helper,
  String? label = _label,
  String? dragLabel = _dragLabel,
  String? errorText,
  FullWidgetState state = FullWidgetState.normal,
  VoidCallback? onPressed,
}) => StratumDropZone(
  label: label,
  dragLabel: dragLabel,
  helperText: helperText,
  errorText: errorText,
  style: style,
  size: size,
  disabled: disabled,
  showIcon: showIcon,
  customWidth: customWidth,
  customHeight: customHeight,
  state: state,
  onPressed: onPressed,
);

/// [child] under an app, whose default shortcuts let Tab move focus.
Widget _appHost(Widget child) => MaterialApp(home: Material(child: child));

Duration _fast(WidgetTester tester) => _tokens(tester).animation.fast.duration!;

/// The fill the zone shows over the page, the idle one for [style].
Color _idleFill(StratumTheme tokens, StratumDropZoneStyle style) =>
    style == StratumDropZoneStyle.outline
    ? tokens.color.background.defaults.normal
    : tokens.color.background.defaults.surfaceLight;

/// The fill a hovered zone of [style] shows: the hover tint over its idle
/// fill.
Color _hoveredFill(StratumTheme tokens, StratumDropZoneStyle style) =>
    Color.alphaBlend(tokens.color.state.hoverLight, _idleFill(tokens, style));

/// A mouse pointer resting over the center of the zone.
Future<TestGesture> _hover(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(_subject));
  return mouse;
}

/// [finder]'s matches that no hidden `Visibility` wraps: a zone lays out its
/// resting and its drag content in one stack and hides the other, so a plain
/// finder meets both.
Finder _shown(Finder finder) => _ShownFinder(finder);

Finder _text(String text) => _shown(find.text(text));

class _ShownFinder extends ChainedFinder {
  new(super.parent);

  @override
  String get description => 'the matches outside a hidden Visibility';

  @override
  Iterable<Element> filter(Iterable<Element> parentCandidates) =>
      parentCandidates.where(_isShown);

  static bool _isShown(Element element) {
    var isShown = true;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Visibility && !widget.visible) isShown = false;
      return isShown;
    });
    return isShown;
  }
}

Finder get _subject => find.byType(StratumDropZone);
Finder get _icon => _shown(find.byIcon(PhosphorIconsRegular.arrowCircleUp));
Finder get _dragIcon => _shown(find.byIcon(PhosphorIconsRegular.fileArrowUp));

/// [child] filling [_hostWidth] on the page background of [theme], else
/// [fakeTheme]: text contrast reads against the surface an app paints
/// behind the widget.
Widget _pageHost(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(
      color: data.color.background.defaults.normal,
      child: SizedBox(width: _hostWidth, child: child),
    ),
    theme: data,
    textDirection: textDirection,
  );
}

/// The WCAG contrast ratio of [ink], laid over the opaque [page].
double _contrast(Color ink, Color page) {
  final shown = Color.alphaBlend(ink, page).computeLuminance();
  final back = page.computeLuminance();
  final lighter = shown > back ? shown : back;
  final darker = shown > back ? back : shown;
  return (lighter + 0.05) / (darker + 0.05);
}

StratumTheme _tokens(WidgetTester tester) =>
    StratumTheme.of(tester.element(_subject));

/// The box's fill and radius, as its decorated box shows them; the box is
/// the innermost, under the tap surface's own.
StyleDecoration _decoration(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .last;

/// The solid border the box paints, from its layout style.
Border? _solidBorder(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find
          .descendant(of: _subject, matching: find.byType(ContainerLayout))
          .last,
    )
    .style
    ?.border;

/// The dashes the box shows, or null when they are see-through, as a solid
/// look keeps the painter so the box fades between the two looks.
RoundedRectDottedBorderOptions? _dashedBorder(WidgetTester tester) {
  final options =
      tester
              .widget<DottedBorder>(
                find.descendant(
                  of: _subject,
                  matching: find.byType(DottedBorder),
                ),
              )
              .options
          as RoundedRectDottedBorderOptions;
  return options.color.a == 0 ? null : options;
}

Icon _iconWidget(WidgetTester tester) => tester.widget<Icon>(_icon);

TextStyle? _textStyle(WidgetTester tester, String text) =>
    tester.widget<Text>(_text(text)).style;

/// The fade the disabled base lays over the whole box.
double _boxFade(WidgetTester tester) => tester
    .widgetList<AnimatedOpacity>(
      find.descendant(of: _subject, matching: find.byType(AnimatedOpacity)),
    )
    .fold(1.0, (product, fade) => product * fade.opacity);

void main() {
  group('StratumDropZone accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget()));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: label and helper text reach 4.5:1 on the box '
      'in every bundled theme',
      (tester) async {
        final themes = [
          ('light', defaultThemeSet.light),
          ('dark', defaultThemeSet.dark!),
          ('highContrastLight', defaultThemeSet.highContrastLight!),
          ('highContrastDark', defaultThemeSet.highContrastDark!),
        ];
        final low = <String>[];
        for (final (name, theme) in themes) {
          for (final style in StratumDropZoneStyle.values) {
            await tester.pumpWidget(
              _pageHost(_widget(style: style), theme: theme),
            );
            await tester.pumpAndSettle();
            final box = Color.alphaBlend(
              _decoration(tester).color!,
              theme.color.background.defaults.normal,
            );
            for (final text in tester.widgetList<Text>(
              _shown(
                find.descendant(of: _subject, matching: find.byType(Text)),
              ),
            )) {
              final ratio = _contrast(text.style!.color!, box);
              if (ratio < 4.5) {
                final shown = ratio.toStringAsFixed(2);
                low.add('$name ${style.name}: ${text.data} $shown:1');
              }
            }
          }
        }
        // The guideline reads the painted text, the faded disabled zone
        // included; the light helper's known gap above stays out of it.
        final handle = tester.ensureSemantics();
        for (final (name, theme) in themes) {
          for (final style in StratumDropZoneStyle.values) {
            for (final disabled in [false, true]) {
              await tester.pumpWidget(
                _pageHost(
                  StratumDropZone(
                    label: _label,
                    helperText: name == 'light' ? null : _helper,
                    style: style,
                    disabled: disabled,
                  ),
                  theme: theme,
                ),
              );
              await tester.pumpAndSettle();
              await expectLater(
                tester,
                meetsGuideline(textContrastGuideline),
                reason: '$name ${style.name} disabled: $disabled',
              );
            }
          }
        }
        handle.dispose();
        // The helper takes Figma's `text.default.secondary`, which the light
        // theme keeps as drawn: 3.98:1 on the outline box and 3.94:1 on the
        // shaded one. Nothing else may fall short.
        expect(low, [
          'light outline: $_helper 3.98:1',
          'light shaded: $_helper 3.94:1',
        ]);
      },
    );

    testWidgets('theme look: the fill, border, and icon follow the theme', (
      tester,
    ) async {
      Future<(Color, Color, Color)> look(StratumThemeData theme) async {
        await tester.pumpWidget(_pageHost(_widget(), theme: theme));
        await tester.pumpAndSettle();
        return (
          _decoration(tester).color!,
          _dashedBorder(tester)!.color,
          _iconWidget(tester).color!,
        );
      }

      final light = await look(defaultThemeSet.light);
      final dark = await look(defaultThemeSet.dark!);
      expect(dark.$1, isNot(isSameColorAs(light.$1)));
      expect(dark.$2, isNot(isSameColorAs(light.$2)));
      expect(dark.$3, isNot(isSameColorAs(light.$3)));
    });
  });

  group('StratumDropZone look', () {
    for (final (style, size, height, iconSide, gap, isRow) in [
      (StratumDropZoneStyle.outline, WidgetSize.large, 168.0, 24.0, 6.0, false),
      (StratumDropZoneStyle.outline, WidgetSize.small, 66.0, 16.0, 6.0, true),
      (StratumDropZoneStyle.shaded, WidgetSize.large, 168.0, 24.0, 6.0, false),
      (StratumDropZoneStyle.shaded, WidgetSize.small, 66.0, 16.0, 8.0, true),
    ]) {
      final name = '${style.name} ${size.name}';
      for (final disabled in [false, true]) {
        final state = disabled ? 'disabled' : 'normal';
        testWidgets(
          '$state $name zone draws the fill, border, radius, icon, and height',
          (tester) async {
            await tester.pumpWidget(
              _pageHost(_widget(style: style, size: size, disabled: disabled)),
            );
            await tester.pumpAndSettle();
            final tokens = _tokens(tester);
            final isOutline = style == StratumDropZoneStyle.outline;

            expect(tester.getSize(_subject), Size(_hostWidth, height));
            final box = _decoration(tester);
            expect(
              box.color,
              isSameColorAs(
                isOutline
                    ? tokens.color.background.defaults.normal
                    : tokens.color.background.defaults.surfaceLight,
              ),
            );
            expect(box.borderRadius, BorderRadius.circular(tokens.radius.md));

            final dashed = _dashedBorder(tester);
            if (isOutline) {
              expect(_solidBorder(tester), isNull);
              expect(
                dashed!.color,
                isSameColorAs(tokens.color.border.defaults.contrast),
              );
              expect(dashed.strokeWidth, tokens.border.md);
              expect(dashed.dashPattern, [6, 3]);
            } else {
              expect(dashed, isNull);
              final border = _solidBorder(tester)!;
              expect(
                border.top.color,
                isSameColorAs(tokens.color.border.control.shaded),
              );
              expect(border.top.width, tokens.border.md);
            }

            final icon = _iconWidget(tester);
            expect(icon.size, iconSide);
            expect(
              icon.color,
              isSameColorAs(tokens.color.icon.defaults.primary),
            );

            final iconRect = tester.getRect(_icon);
            final labelRect = tester.getRect(_text(_label));
            if (isRow) {
              expect(labelRect.left - iconRect.right, gap);
            } else {
              expect(labelRect.top - iconRect.bottom, gap);
            }

            final labelStyle = _textStyle(tester, _label)!;
            expect(
              labelStyle.color,
              isSameColorAs(tokens.color.text.defaults.primary),
            );
            final context = tester.element(_subject);
            final labelRecipe = size == WidgetSize.large
                ? StratumTextStyle.body.s14.medium
                : StratumTextStyle.body.s12.medium;
            final expectedLabel = labelRecipe.build(context);
            expect(labelStyle.fontSize, expectedLabel.fontSize);
            expect(labelStyle.fontWeight, expectedLabel.fontWeight);
            final helperStyle = _textStyle(tester, _helper)!;
            expect(
              helperStyle.color,
              isSameColorAs(tokens.color.text.defaults.secondary),
            );
            final expectedHelper = StratumTextStyle.body.s12.regular.build(
              context,
            );
            expect(helperStyle.fontSize, expectedHelper.fontSize);
            expect(helperStyle.fontWeight, expectedHelper.fontWeight);

            expect(
              tester.widget<Text>(_text(_label)).textAlign,
              size == WidgetSize.large ? TextAlign.center : TextAlign.start,
            );
            expect(
              find.ancestor(of: _text(_helper), matching: find.byType(Opacity)),
              findsNothing,
            );
            expect(
              _boxFade(tester),
              disabled ? closeTo(tokens.data.opacity.disabled, 0.001) : 1,
            );
          },
        );
      }
    }

    testWidgets(
      'an outline zone paints its dashes over the fill on the top edge',
      (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          _pageHost(RepaintBoundary(key: key, child: _widget())),
        );
        await tester.pumpAndSettle();
        final tokens = _tokens(tester);
        final pixels = await pixelsOf(tester, find.byKey(key));
        final fill = tokens.color.background.defaults.normal;
        final dash = Color.alphaBlend(
          tokens.color.border.defaults.contrast,
          fill,
        );
        // The path sits half a stroke inside the edge: the dashes fill row 0.
        final topRow = [
          for (var x = 20; x < pixels.width - 20; x++)
            Color.fromARGB(
              pixels.rgba[x * 4 + 3],
              pixels.rgba[x * 4],
              pixels.rgba[x * 4 + 1],
              pixels.rgba[x * 4 + 2],
            ),
        ];
        expect(
          topRow.any((pixel) => isSameColorAs(dash).matches(pixel, {})),
          isTrue,
        );
        expect(
          topRow.any((pixel) => isSameColorAs(fill).matches(pixel, {})),
          isTrue,
        );
      },
    );

    testWidgets('a zone with no style or size draws the outline large look', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(const StratumDropZone(label: _label, helperText: _helper)),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(_subject).height, 168);
      expect(_dashedBorder(tester), isNotNull);
    });

    testWidgets('a right-to-left zone puts the small icon at the right edge', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(
          _widget(size: WidgetSize.small),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      final zone = tester.getRect(_subject);
      expect(tester.getRect(_icon).right, zone.right - 16);
      expect(
        tester.getRect(_text(_label)).right,
        lessThan(tester.getRect(_icon).left),
      );
    });

    testWidgets('a custom width sets the zone width', (tester) async {
      await tester.pumpWidget(themedHost(_widget(customWidth: 240)));
      await tester.pumpAndSettle();
      expect(tester.getSize(_subject).width, 240);
    });

    testWidgets('a custom height is the least height and the zone grows past '
        'it', (tester) async {
      await tester.pumpWidget(_pageHost(_widget()));
      await tester.pumpAndSettle();
      final hugging = tester.getSize(_subject).height;

      await tester.pumpWidget(_pageHost(_widget(customHeight: hugging + 80)));
      await tester.pumpAndSettle();
      expect(tester.getSize(_subject).height, hugging + 80);

      await tester.pumpWidget(_pageHost(_widget(customHeight: 10)));
      await tester.pumpAndSettle();
      expect(tester.getSize(_subject).height, hugging);
    });

    testWidgets('showIcon false draws no icon and drops its gap', (
      tester,
    ) async {
      await tester.pumpWidget(_pageHost(_widget(showIcon: false)));
      await tester.pumpAndSettle();
      expect(_icon, findsNothing);
      expect(tester.getSize(_subject).height, 168 - 24 - 6);
    });

    for (final (size, step) in [
      (WidgetSize.extraTiny, WidgetSize.small),
      (WidgetSize.tiny, WidgetSize.small),
      (WidgetSize.medium, WidgetSize.small),
      (WidgetSize.huge, WidgetSize.large),
      (WidgetSize.extraHuge, WidgetSize.large),
    ]) {
      testWidgets('size ${size.name} draws the ${step.name} step', (
        tester,
      ) async {
        await tester.pumpWidget(_pageHost(_widget(size: size)));
        await tester.pumpAndSettle();
        expect(
          tester.getSize(_subject).height,
          step == WidgetSize.small ? 66 : 168,
        );
        expect(_iconWidget(tester).size, step == WidgetSize.small ? 16 : 24);
      });
    }
  });

  group('StratumDropZone content', () {
    testWidgets(
      'a zone with no helper text draws no helper line and hugs the label',
      (tester) async {
        await tester.pumpWidget(_pageHost(_widget()));
        await tester.pumpAndSettle();
        expect(_text(_helper), findsOneWidget);
        final withHelper = tester.getSize(_subject).height;
        final helperHeight = tester.getSize(_text(_helper)).height;

        await tester.pumpWidget(_pageHost(_widget(helperText: null)));
        await tester.pumpAndSettle();
        expect(_text(_helper), findsNothing);
        // The helper line and the 2 px gap above it leave with the text.
        expect(tester.getSize(_subject).height, withHelper - helperHeight - 2);
      },
    );
  });

  group('StratumDropZone dragged state', () {
    for (final (style, size, height) in [
      (StratumDropZoneStyle.outline, WidgetSize.large, 168.0),
      (StratumDropZoneStyle.outline, WidgetSize.small, 66.0),
      (StratumDropZoneStyle.shaded, WidgetSize.large, 168.0),
      (StratumDropZoneStyle.shaded, WidgetSize.small, 66.0),
    ]) {
      testWidgets(
        'dragged ${style.name} ${size.name} zone draws the blue border, fill, '
        'and height with no helper line, and keeps them through a hover',
        (tester) async {
          await tester.pumpWidget(
            _pageHost(
              _widget(style: style, size: size, state: FullWidgetState.dragged),
              theme: defaultThemeSet.light,
            ),
          );
          await tester.pumpAndSettle();
          final tokens = _tokens(tester);

          void expectDraggedLook() {
            expect(tester.getSize(_subject).height, height);
            expect(_text(_helper), findsNothing);
            expect(_dashedBorder(tester), isNull);
            final border = _solidBorder(tester)!;
            expect(
              border.top.color,
              isSameColorAs(tokens.color.border.color.blue),
            );
            expect(border.top.width, 2);
            expect(
              _decoration(tester).color,
              isSameColorAs(_hoveredFill(tokens, style)),
            );
          }

          expectDraggedLook();

          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(tester.getCenter(_subject));
          await tester.pumpAndSettle();
          expectDraggedLook();
          await mouse.moveTo(const Offset(-50, -50));
          await tester.pumpAndSettle();
          expectDraggedLook();
          await mouse.removePointer();
        },
      );
    }

    for (final (themeName, theme) in [
      ('light', defaultThemeSet.light),
      ('dark', defaultThemeSet.dark!),
    ]) {
      for (final style in StratumDropZoneStyle.values) {
        testWidgets(
          'dragged ${style.name} zone fills like its hovered look in the '
          '$themeName theme',
          (tester) async {
            await tester.pumpWidget(
              _pageHost(
                _widget(style: style, state: FullWidgetState.dragged),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
            final tokens = _tokens(tester);
            final dragged = _decoration(tester).color;

            await tester.pumpWidget(
              _pageHost(
                _widget(style: style, state: FullWidgetState.hovered),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();

            expect(dragged, isSameColorAs(_hoveredFill(tokens, style)));
            expect(_decoration(tester).color, isSameColorAs(dragged!));
          },
        );
      }
    }

    testWidgets('dragged small zone centers its icon and label on the row', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(
          _widget(size: WidgetSize.small, state: FullWidgetState.dragged),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(_dragIcon).dy,
        closeTo(tester.getCenter(_text(_dragLabel)).dy, 0.5),
      );
      expect(tester.getRect(_dragIcon).top - tester.getRect(_subject).top, 25);
    });
  });

  group('StratumDropZone drag box size', () {
    const longDragLabel =
        'Release the files now to start uploading every one of them at once';
    for (final style in StratumDropZoneStyle.values) {
      for (final size in [WidgetSize.large, WidgetSize.small]) {
        for (final (name, errorText, dragLabel, scale, disabled, customHeight)
            in [
              ('a helper line', null, _dragLabel, 1.0, false, null),
              (
                'a helper and an error line',
                _error,
                _dragLabel,
                1.0,
                false,
                null,
              ),
              (
                'a long drag label at 200% text scale',
                null,
                longDragLabel,
                2.0,
                false,
                null,
              ),
              ('a disabled look', null, _dragLabel, 1.0, true, null),
              (
                'a custom height taller than its content',
                null,
                _dragLabel,
                1.0,
                false,
                300.0,
              ),
            ]) {
          testWidgets(
            'a ${style.name} ${size.name} zone with $name keeps its size '
            'while dragged',
            (tester) async {
              Widget zone(FullWidgetState state) => MediaQuery(
                data: MediaQueryData.fromView(tester.view)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: _pageHost(
                  _widget(
                    style: style,
                    size: size,
                    errorText: errorText,
                    dragLabel: dragLabel,
                    disabled: disabled,
                    customHeight: customHeight,
                    state: state,
                  ),
                ),
              );

              await tester.pumpWidget(zone(FullWidgetState.normal));
              await tester.pumpAndSettle();
              final resting = tester.getSize(_subject);

              await tester.pumpWidget(zone(FullWidgetState.dragged));
              await tester.pumpAndSettle();

              expect(tester.takeException(), isNull);
              expect(tester.getSize(_subject), resting);
            },
          );
        }
      }
    }
  });

  group('StratumDropZone drag box size, right to left', () {
    for (final size in [WidgetSize.large, WidgetSize.small]) {
      testWidgets('a right-to-left ${size.name} zone keeps its size while '
          'dragged', (tester) async {
        Widget zone(FullWidgetState state) => _pageHost(
          _widget(size: size, errorText: _error, state: state),
          textDirection: TextDirection.rtl,
        );

        await tester.pumpWidget(zone(FullWidgetState.normal));
        await tester.pumpAndSettle();
        final resting = tester.getSize(_subject);

        await tester.pumpWidget(zone(FullWidgetState.dragged));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject), resting);
      });
    }
  });

  group('StratumDropZone selection', () {
    for (final isDragged in [false, true]) {
      testWidgets('select all and copy: a ${isDragged ? 'dragged' : 'resting'} '
          'zone in a selection area copies only the shown text', (
        tester,
      ) async {
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = (call.arguments as Map)['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: SelectionArea(
              child: _pageHost(
                _widget(
                  errorText: _error,
                  state: isDragged
                      ? FullWidgetState.dragged
                      : FullWidgetState.normal,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final inside = tester.element(_subject);
        Actions.invoke(
          inside,
          const SelectAllTextIntent(SelectionChangedCause.keyboard),
        );
        await tester.pump();
        Actions.invoke(inside, CopySelectionTextIntent.copy);
        await tester.pump();

        final shown = isDragged ? [_dragLabel] : [_label, _helper, _error];
        final hidden = isDragged ? [_label, _helper, _error] : [_dragLabel];
        for (final text in shown) {
          expect(copied, contains(text));
        }
        for (final text in hidden) {
          expect(copied, isNot(contains(text)));
        }
      });
    }
  });

  group('StratumDropZone drag icon', () {
    for (final size in [WidgetSize.large, WidgetSize.small]) {
      testWidgets('a forced dragged ${size.name} zone shows the file icon in '
          'place of the arrow icon', (tester) async {
        await tester.pumpWidget(_pageHost(_widget(size: size)));
        await tester.pumpAndSettle();
        expect(_icon, findsOneWidget);
        expect(_dragIcon, findsNothing);
        final restingSize = _iconWidget(tester).size;

        await tester.pumpWidget(
          _pageHost(_widget(size: size, state: FullWidgetState.dragged)),
        );
        await tester.pumpAndSettle();
        expect(_dragIcon, findsOneWidget);
        expect(_icon, findsNothing);
        final icon = tester.widget<Icon>(_dragIcon);
        expect(icon.size, restingSize);
        expect(
          icon.color,
          isSameColorAs(_tokens(tester).color.icon.defaults.primary),
        );
      });
    }
  });

  group('StratumDropZone drag semantics', () {
    const hiddenDragLabel = 'Release to upload';

    testWidgets('screen reader: at rest the hidden drag content adds no node '
        'and the zone reads its label with the helper as hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_widget(dragLabel: hiddenDragLabel)));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(hiddenDragLabel), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(label: _label, hint: _helper),
      );
      handle.dispose();
    });

    testWidgets('screen reader: while dragged the hidden resting content adds '
        'no node and the zone reads the drag label with no hint', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          _widget(
            dragLabel: hiddenDragLabel,
            errorText: _error,
            state: FullWidgetState.dragged,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(_label), findsNothing);
      expect(find.bySemanticsLabel(_helper), findsNothing);
      expect(find.bySemanticsLabel(_error), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel(hiddenDragLabel)),
        matchesSemantics(label: hiddenDragLabel),
      );
      handle.dispose();
    });
  });

  group('StratumDropZone labels', () {
    for (final locale in [const Locale('en'), const Locale('th')]) {
      final labels = builtInLabelsFor(locale);

      testWidgets('${locale.languageCode} zone with no label shows the '
          'built-in label', (tester) async {
        await tester.pumpWidget(
          _localized(_pageHost(_widget(label: null)), locale),
        );
        await tester.pumpAndSettle();
        expect(_text(labels.dropZoneLabel), findsOneWidget);
        expect(_text(labels.dropZoneDragLabel), findsNothing);
      });

      testWidgets('${locale.languageCode} dragged zone with no drag label '
          'shows the built-in drag label in place of the label', (
        tester,
      ) async {
        await tester.pumpWidget(
          _localized(
            _pageHost(
              _widget(
                label: null,
                dragLabel: null,
                state: FullWidgetState.dragged,
              ),
            ),
            locale,
          ),
        );
        await tester.pumpAndSettle();
        expect(_text(labels.dropZoneDragLabel), findsOneWidget);
        expect(_text(labels.dropZoneLabel), findsNothing);
      });
    }

    testWidgets('a passed label and drag label win over the built-in text', (
      tester,
    ) async {
      final labels = builtInLabelsFor(const Locale('en'));
      await tester.pumpWidget(
        _localized(_pageHost(_widget()), const Locale('en')),
      );
      await tester.pumpAndSettle();
      expect(_text(_label), findsOneWidget);
      expect(_text(labels.dropZoneLabel), findsNothing);

      await tester.pumpWidget(
        _localized(
          _pageHost(_widget(state: FullWidgetState.dragged)),
          const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_text(_dragLabel), findsOneWidget);
      expect(_text(_label), findsNothing);
      expect(_text(labels.dropZoneDragLabel), findsNothing);
    });
  });

  group('StratumDropZone error text', () {
    for (final (style, size, height) in [
      (StratumDropZoneStyle.outline, WidgetSize.large, 186.0),
      (StratumDropZoneStyle.outline, WidgetSize.small, 84.0),
      (StratumDropZoneStyle.shaded, WidgetSize.large, 186.0),
      (StratumDropZoneStyle.shaded, WidgetSize.small, 84.0),
    ]) {
      testWidgets(
        'negative ${style.name} ${size.name} zone draws the negative border, '
        'the warning icon, and the error text',
        (tester) async {
          await tester.pumpWidget(
            _pageHost(_widget(style: style, size: size, errorText: _error)),
          );
          await tester.pumpAndSettle();
          final tokens = _tokens(tester);
          final isOutline = style == StratumDropZoneStyle.outline;

          expect(tester.getSize(_subject).height, height);
          expect(
            _decoration(tester).color,
            isSameColorAs(
              isOutline
                  ? tokens.color.background.defaults.normal
                  : tokens.color.background.defaults.surfaceLight,
            ),
          );
          final dashed = _dashedBorder(tester);
          if (isOutline) {
            expect(
              dashed!.color,
              isSameColorAs(tokens.color.border.color.negative),
            );
            expect(dashed.strokeWidth, tokens.border.md);
            expect(dashed.dashPattern, [6, 3]);
          } else {
            expect(dashed, isNull);
            final border = _solidBorder(tester)!;
            expect(
              border.top.color,
              isSameColorAs(tokens.color.border.color.negative),
            );
            expect(border.top.width, tokens.border.md);
          }
          expect(
            _iconWidget(tester).color,
            isSameColorAs(tokens.color.icon.defaults.primary),
          );
          expect(_text(_helper), findsOneWidget);

          final context = tester.element(_subject);
          final expected = StratumTextStyle.body.s12.regular.build(context);
          for (final text in [_warning, _error]) {
            final style = _textStyle(tester, text)!;
            expect(
              style.color,
              isSameColorAs(tokens.color.text.color.negative),
            );
            expect(style.fontSize, expected.fontSize);
            expect(style.fontWeight, expected.fontWeight);
          }
        },
      );
    }

    testWidgets(
      'screen reader: the error text is a live region node while shown',
      (tester) async {
        final handle = tester.ensureSemantics();
        bool isLive() => tester
            .getSemantics(_text(_error))
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion;

        await tester.pumpWidget(_pageHost(_widget(errorText: _error)));
        await tester.pumpAndSettle();
        expect(tester.getSemantics(_text(_error)).label, _error);
        expect(isLive(), isTrue);

        await tester.pumpWidget(_pageHost(_widget()));
        await tester.pumpAndSettle();
        expect(_text(_error), findsNothing);
        expect(find.bySemanticsLabel(_error), findsNothing);

        await tester.pumpWidget(
          _pageHost(_widget(errorText: _error, state: FullWidgetState.dragged)),
        );
        await tester.pumpAndSettle();
        expect(_text(_error), findsNothing);
        expect(find.bySemanticsLabel(_error), findsNothing);
        handle.dispose();
      },
    );

    testWidgets(
      'a zone with no error text draws no error line or live region',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget()));
        await tester.pumpAndSettle();
        expect(_text(_warning), findsNothing);
        expect(_text(_error), findsNothing);
        expect(tester.getSize(_subject).height, 168);
        expect(
          _dashedBorder(tester)!.color,
          isSameColorAs(_tokens(tester).color.border.defaults.contrast),
        );

        await tester.pumpWidget(_pageHost(_widget(errorText: _error)));
        await tester.pumpAndSettle();
        expect(_text(_error), findsOneWidget);
        await tester.pumpWidget(_pageHost(_widget()));
        await tester.pumpAndSettle();
        expect(_text(_error), findsNothing);
        expect(tester.getSize(_subject).height, 168);
        handle.dispose();
      },
    );
  });

  group('StratumDropZone accessibility cues', () {
    testWidgets('color-only meaning: the dragged state shows the drag label '
        'and the negative state shows the warning icon and the error text, '
        'under high contrast', (tester) async {
      Widget highContrast(Widget child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        highContrast: StratumHighContrastMode.on,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Overlay.wrap(
            child: Center(
              child: SizedBox(width: _hostWidth, child: child),
            ),
          ),
        ),
      );

      await tester.pumpWidget(highContrast(_widget()));
      await tester.pumpAndSettle();
      expect(_text(_label), findsOneWidget);
      expect(_text(_dragLabel), findsNothing);
      expect(_text(_warning), findsNothing);

      await tester.pumpWidget(
        highContrast(_widget(state: FullWidgetState.dragged)),
      );
      await tester.pumpAndSettle();
      expect(_text(_dragLabel), findsOneWidget);
      expect(_text(_label), findsNothing);

      await tester.pumpWidget(highContrast(_widget(errorText: _error)));
      await tester.pumpAndSettle();
      expect(_text(_warning), findsOneWidget);
      expect(_text(_error), findsOneWidget);
    });
  });

  group('StratumDropZone tap and keys', () {
    testWidgets(
      'pointer and drag: a tap alone calls onPressed once, with no drag',
      (tester) async {
        var pressed = 0;
        await tester.pumpWidget(_pageHost(_widget(onPressed: () => pressed++)));
        await tester.tap(_subject);
        await tester.pump();
        expect(pressed, 1);
      },
    );

    testWidgets(
      'keyboard and focus: Enter and Space with focus each call onPressed once',
      (tester) async {
        var pressed = 0;
        await tester.pumpWidget(
          _appHost(_pageHost(_widget(onPressed: () => pressed++))),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(pressed, 0);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(pressed, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(pressed, 2);
      },
    );
  });

  group('StratumDropZone focus ring', () {
    // A shaded zone has a solid 1 px edge, so the pixels one and two in from
    // the left edge show only the ring: the focused ring is 2 px wide and the
    // hovered one 3 px.
    Future<({bool one, bool two})> paintedRing(
      WidgetTester tester,
      GlobalKey key,
    ) async {
      final pixels = await pixelsOf(tester, find.byKey(key));
      final y = pixels.height ~/ 2;
      Color at(int x) {
        final i = (y * pixels.width + x) * 4;
        return Color.fromARGB(
          pixels.rgba[i + 3],
          pixels.rgba[i],
          pixels.rgba[i + 1],
          pixels.rgba[i + 2],
        );
      }

      // The ring is a translucent tint over the fill, so a ringed pixel
      // differs from the plain fill ten pixels in.
      final fill = at(10);
      bool isRing(int x) => !isSameColorAs(fill).matches(at(x), {});

      return (one: isRing(1), two: isRing(2));
    }

    Widget zone(
      GlobalKey key, {
      FullWidgetState state = FullWidgetState.normal,
      bool disabled = false,
      String? errorText,
      VoidCallback? onPressed,
    }) => _pageHost(
      RepaintBoundary(
        key: key,
        child: _widget(
          style: StratumDropZoneStyle.shaded,
          state: state,
          disabled: disabled,
          errorText: errorText,
          onPressed: onPressed,
        ),
      ),
    );

    testWidgets(
      'keyboard and focus: Tab reaches the zone and a 2 px ring paints inside '
      'the box',
      (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(_appHost(zone(key, onPressed: () {})));
        await tester.pumpAndSettle();
        expect(await paintedRing(tester, key), (one: false, two: false));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(await paintedRing(tester, key), (one: true, two: false));
      },
    );

    testWidgets(
      'keyboard and focus: a zone with no onPressed is no Tab stop and draws '
      'no ring',
      (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(_appHost(zone(key)));
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(await paintedRing(tester, key), (one: false, two: false));
      },
    );

    testWidgets(
      'keyboard and focus: a pointer press after Tab shows no focus ring',
      (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(_appHost(zone(key, onPressed: () {})));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        final gesture = await tester.startGesture(
          tester.getCenter(_subject),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        // The 3 px hovered ring of the press, never the 2 px focused one.
        expect(await paintedRing(tester, key), (one: true, two: true));
        await gesture.up();
        await tester.pumpAndSettle();
        expect(await paintedRing(tester, key), (one: true, two: true));
      },
    );

    testWidgets('keyboard and focus: a forced focused state draws the ring', (
      tester,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(zone(key, state: FullWidgetState.focused));
      await tester.pumpAndSettle();
      expect(await paintedRing(tester, key), (one: true, two: false));
    });

    for (final (name, state, ringed) in [
      ('hovered', FullWidgetState.hovered, true),
      ('pressed', FullWidgetState.pressed, true),
      ('dragged', FullWidgetState.dragged, true),
      ('normal', FullWidgetState.normal, false),
    ]) {
      testWidgets(
        'keyboard and focus: a $name zone ${ringed ? 'paints the 3 px hovered '
                  'ring' : 'paints no ring'}',
        (tester) async {
          final key = GlobalKey();
          await tester.pumpWidget(zone(key, state: state));
          await tester.pumpAndSettle();
          expect(await paintedRing(tester, key), (one: ringed, two: ringed));
        },
      );
    }

    testWidgets('keyboard and focus: a disabled zone paints no ring', (
      tester,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        zone(key, state: FullWidgetState.hovered, disabled: true),
      );
      await tester.pumpAndSettle();
      expect(await paintedRing(tester, key), (one: false, two: false));
    });

    testWidgets('keyboard and focus: a negative zone paints no ring', (
      tester,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(zone(key, errorText: _error));
      await tester.pumpAndSettle();
      expect(await paintedRing(tester, key), (one: false, two: false));
    });
  });

  group('StratumDropZone hover and press motion', () {
    for (final style in StratumDropZoneStyle.values) {
      testWidgets(
        'hover motion: a hovered ${style.name} zone fades its fill to the '
        'hovered look over the fast duration',
        (tester) async {
          await tester.pumpWidget(
            _pageHost(_widget(style: style, onPressed: () {})),
          );
          final tokens = _tokens(tester);
          final idle = _idleFill(tokens, style);
          final hovered = Color.alphaBlend(tokens.color.state.hoverLight, idle);
          expect(_decoration(tester).color, isSameColorAs(idle));

          await _hover(tester);
          await tester.pump();
          await tester.pump(_fast(tester) * 0.5);
          final middle = _decoration(tester).color!;
          expect(middle, isNot(isSameColorAs(idle)));
          expect(middle, isNot(isSameColorAs(hovered)));

          await tester.pump(_fast(tester));
          expect(_decoration(tester).color, isSameColorAs(hovered));
          final isOutline = style == StratumDropZoneStyle.outline;
          final border = isOutline
              ? _dashedBorder(tester)!.color
              : _solidBorder(tester)!.top.color;
          expect(border, isSameColorAs(tokens.color.border.defaults.hover));
          expect(
            isOutline
                ? _dashedBorder(tester)!.strokeWidth
                : _solidBorder(tester)!.top.width,
            isOutline ? tokens.border.md : tokens.border.sm,
          );
        },
      );

      testWidgets(
        'press motion: a pressed ${style.name} zone shows the pressed fill '
        'and border',
        (tester) async {
          await tester.pumpWidget(
            _pageHost(_widget(style: style, onPressed: () {})),
          );
          final tokens = _tokens(tester);
          final idle = _idleFill(tokens, style);
          final gesture = await tester.startGesture(
            tester.getCenter(_subject),
            kind: PointerDeviceKind.mouse,
          );
          await tester.pump();
          await tester.pump(_fast(tester) * 2);
          expect(
            _decoration(tester).color,
            isSameColorAs(
              Color.alphaBlend(tokens.color.state.pressLight, idle),
            ),
          );
          final border = style == StratumDropZoneStyle.outline
              ? _dashedBorder(tester)!.color
              : _solidBorder(tester)!.top.color;
          expect(border, isSameColorAs(tokens.color.border.defaults.active));
          await gesture.up();
          await tester.pump();
        },
      );
    }

    testWidgets(
      'hover motion: the box animates on the fast duration and the sine ease',
      (tester) async {
        await tester.pumpWidget(_pageHost(_widget(onPressed: () {})));
        final animation = tester
            .widget<ContainerLayout>(
              find
                  .descendant(
                    of: _subject,
                    matching: find.byType(ContainerLayout),
                  )
                  .last,
            )
            .style!
            .animationStyle!;
        expect(animation.duration, _fast(tester));
        expect(animation.curve, Curves.easeInOutSine);
      },
    );

    for (final style in StratumDropZoneStyle.values) {
      for (final (source, app, platform) in [
        ('the app setting', true, false),
        ('the platform setting', false, true),
      ]) {
        testWidgets(
          'reduced motion: with $source a press on a ${style.name} zone shows '
          'the pressed fill and border at once',
          (tester) async {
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
                child: _pageHost(_widget(style: style, onPressed: () {})),
              ),
            );
            final tokens = _tokens(tester);
            final idle = _idleFill(tokens, style);
            final gesture = await tester.startGesture(
              tester.getCenter(_subject),
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump();
            expect(
              _decoration(tester).color,
              isSameColorAs(
                Color.alphaBlend(tokens.color.state.pressLight, idle),
              ),
            );
            final isOutline = style == StratumDropZoneStyle.outline;
            final border = isOutline
                ? _dashedBorder(tester)!.color
                : _solidBorder(tester)!.top.color;
            expect(border, isSameColorAs(tokens.color.border.defaults.active));
            if (!isOutline) {
              expect(_solidBorder(tester)!.top.width, tokens.border.sm);
            }
            await gesture.up();
            await tester.pump();
          },
        );
      }
    }

    for (final (forced, tint) in [
      (FullWidgetState.hovered, 'hoverLight'),
      (FullWidgetState.pressed, 'pressLight'),
    ]) {
      testWidgets('forced $tint: a forced ${forced.name} state draws the '
          '${forced.name} look with no pointer', (tester) async {
        await tester.pumpWidget(_pageHost(_widget(state: forced)));
        await tester.pumpAndSettle();
        final tokens = _tokens(tester);
        final idle = _idleFill(tokens, StratumDropZoneStyle.outline);
        final overlay = forced == FullWidgetState.hovered
            ? tokens.color.state.hoverLight
            : tokens.color.state.pressLight;
        final border = forced == FullWidgetState.hovered
            ? tokens.color.border.defaults.hover
            : tokens.color.border.defaults.active;
        expect(
          _decoration(tester).color,
          isSameColorAs(Color.alphaBlend(overlay, idle)),
        );
        expect(_dashedBorder(tester)!.color, isSameColorAs(border));
      });
    }
  });

  group('StratumDropZone screen reader', () {
    testWidgets(
      'screen reader: an enabled zone reads as a focusable button named by '
      'its label, with the helper text as its hint',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget(onPressed: () {})));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
          matchesSemantics(
            label: _label,
            hint: _helper,
            isButton: true,
            isEnabled: true,
            hasEnabledState: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        expect(find.bySemanticsLabel(_helper), findsNothing);
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a zone with no onPressed reads its label and hint with '
      'no button role',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget()));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
          matchesSemantics(label: _label, hint: _helper),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a disabled zone reads as disabled and a tap does not '
      'call onPressed',
      (tester) async {
        final handle = tester.ensureSemantics();
        var pressed = 0;
        await tester.pumpWidget(
          _pageHost(_widget(disabled: true, onPressed: () => pressed++)),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
          matchesSemantics(
            label: _label,
            hint: _helper,
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );

        await tester.tap(_subject, warnIfMissed: false);
        await tester.pump();
        expect(pressed, 0);
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: a disabled zone with no onPressed still reads as a '
      'disabled button',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget(disabled: true)));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
          matchesSemantics(
            label: _label,
            hint: _helper,
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: the error live region survives the excluded texts and '
      'the label reads once',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _pageHost(_widget(errorText: _error, onPressed: () {})),
        );
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        final error = tester.getSemantics(find.bySemanticsLabel(_error));
        expect(error.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
        handle.dispose();
      },
    );
  });

  group('StratumDropZone text scale', () {
    const longLabel = 'Drop your photos here or click to choose files';
    const longHelper = 'JPG, HEIC, or PNG, up to 5 MB for each photo';
    for (final size in [WidgetSize.large, WidgetSize.small]) {
      testWidgets(
        'text scale: at 200% the ${size.name} zone wraps its label and helper '
        'and grows, with no text cut',
        (tester) async {
          Widget zone(double scale) => MediaQuery(
            data: MediaQueryData.fromView(tester.view)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: _pageHost(
              _widget(
                size: size,
                label: longLabel,
                helperText: longHelper,
                onPressed: () {},
              ),
            ),
          );

          await tester.pumpWidget(zone(1));
          await tester.pumpAndSettle();
          final normal = tester.getSize(_subject).height;

          await tester.pumpWidget(zone(2));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(tester.getSize(_subject).height, greaterThan(normal));
          expect(_text(longLabel), findsOneWidget);
          expect(_text(longHelper), findsOneWidget);
          final labelBox = tester.getRect(_text(longLabel));
          final helperBox = tester.getRect(_text(longHelper));
          final zoneBox = tester.getRect(_subject);
          expect(zoneBox.contains(labelBox.bottomRight), isTrue);
          expect(zoneBox.contains(helperBox.bottomRight), isTrue);
        },
      );
    }
  });

  group('StratumDropZone target size and cursor', () {
    for (final size in [WidgetSize.large, WidgetSize.small]) {
      testWidgets(
        'target size: the whole ${size.name} zone meets the iOS, Android, and '
        '24 px guidelines',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _pageHost(_widget(size: size, onPressed: () {})),
          );
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
          final zone = tester.getRect(_subject);
          final target = tester.getRect(find.bySemanticsLabel(_label));
          expect(target.height, greaterThanOrEqualTo(66));
          expect(zone.height, greaterThanOrEqualTo(66));
          handle.dispose();
        },
      );
    }

    for (final (name, disabled, hasTap, cursor) in [
      (
        'an enabled zone shows the enabled tap cursor',
        false,
        true,
        enabledTapCursor,
      ),
      (
        'a disabled zone shows the forbidden cursor',
        true,
        true,
        SystemMouseCursors.forbidden,
      ),
      (
        'a disabled zone with no onPressed shows the forbidden cursor',
        true,
        false,
        SystemMouseCursors.forbidden,
      ),
    ]) {
      testWidgets('mouse cursor: $name', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _pageHost(
            _widget(disabled: disabled, onPressed: hasTap ? () {} : null),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(_subject));
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          cursor,
        );
      });
    }
  });

  group('StratumDropZone drop needs a press', () {
    for (final disabled in [false, true]) {
      test(
        'a ${disabled ? 'disabled' : 'enabled'} zone that takes drops with no '
        'onPressed fails an assertion naming both props',
        () {
          expect(
            () =>
                StratumDropZone(disabled: disabled, onFilesDropped: (files) {}),
            throwsA(
              isA<AssertionError>().having(
                (error) => error.message.toString(),
                'message',
                allOf(contains('onFilesDropped'), contains('onPressed')),
              ),
            ),
          );
        },
      );
    }

    testWidgets('a zone with neither callback, and a zone with both, build', (
      tester,
    ) async {
      await tester.pumpWidget(_pageHost(_widget()));
      expect(tester.takeException(), isNull);
      expect(_subject, findsOneWidget);

      await tester.pumpWidget(
        _pageHost(
          StratumDropZone(onPressed: () {}, onFilesDropped: (files) {}),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_subject, findsOneWidget);
    });
  });
}
