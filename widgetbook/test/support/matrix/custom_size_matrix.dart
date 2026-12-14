import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart'
    show Component, EnumArg, NullableEnumArg, Story;

import '../catalog_pages.dart';
import '../open_story.dart';

/// The two pages that take no `size` knob but size their cap by a custom size.
final _largeShortcutPagePaths = {
  '${CatalogSection.display.label}/Large shortcut',
  '${CatalogSection.display.label}/Large shortcut group',
};

/// The pages whose component is square or round, a tile included: one
/// `customSize` knob sizes both axes. Every other sized page is free-size, with
/// a `customWidth` and a `customHeight` knob.
final _squarePagePaths = {
  '${CatalogFolder.avatar}/Circle avatar',
  '${CatalogFolder.avatar}/Squared avatar',
  '${CatalogSection.display.label}/Status dot',
  '${CatalogFolder.loading}/Spinner',
  '${CatalogFolder.loading}/Spinner indeterminate',
  '${CatalogSection.utility.label}/Caret',
  '${CatalogFolder.checkbox}/Checkbox',
  '${CatalogFolder.radio}/Radio',
  '${CatalogFolder.checkbox}/Checkbox tile',
  '${CatalogFolder.radio}/Radio tile',
  '${CatalogFolder.toggle}/Tile toggle',
  '${CatalogFolder.buttons}/Icon button',
  '${CatalogFolder.buttons}/Modal close button',
  '${CatalogFolder.buttons}/Emoji button',
  '${CatalogFolder.buttons}/Filter button',
  '${CatalogFolder.buttons}/Sort button',
  '${CatalogFolder.buttons}/Theme toggle button',
  '${CatalogSection.control.label}/Rating',
  '${CatalogSection.control.label}/Emoji rating',
};

/// The pages whose one `customSize` knob sets the side of an inner mark, so it
/// reaches the component's height alone and the row keeps the parent's width.
final _markSidePagePaths = {
  '${CatalogFolder.file}/File',
  '${CatalogSection.display.label}/Steps',
};

/// The labeled selection rows, cards, and groups: the `size` knob alone sizes
/// the row and its control, since each fills its parent's width and takes no
/// custom size. The two toast pages join them: the host sets a notice's width,
/// and `showToast` takes a size step alone.
final _fixedSizePagePaths = {
  '${CatalogFolder.toast}/Toast',
  '${CatalogFolder.toast}/Inline toast',
  for (final page in const [
    'Left checkbox',
    'Right checkbox',
    'Checkbox card',
    'Checkbox group',
  ])
    '${CatalogFolder.checkbox}/$page',
  for (final page in const [
    'Left radio',
    'Right radio',
    'Radio card',
    'Radio group',
  ])
    '${CatalogFolder.radio}/$page',
  for (final page in const [
    'Left toggle',
    'Right toggle',
    'Card toggle',
    'Toggle group',
  ])
    '${CatalogFolder.toggle}/$page',
};

/// The pages whose component fills a bounded width, so they take a
/// `customHeight` knob and no `customWidth` knob.
final _heightOnlyPagePaths = {
  '${CatalogFolder.buttons}/Social button',
  '${CatalogFolder.buttons}/Connect wallet button',
  '${CatalogFolder.buttons}/App store button',
};

/// Whether [playground] is the Playground of a sized page: one with a `size`
/// knob, or a large shortcut page.
bool _isSized(Story playground) =>
    playground.args.safeList.any(
      (arg) =>
          arg.name == 'size' &&
          (arg is NullableEnumArg<WidgetSize> || arg is EnumArg<WidgetSize>),
    ) ||
    _largeShortcutPagePaths.contains(
      playground.path.replaceFirst('/${StoryNames.playground}', ''),
    );

/// The Playground of one sized page whose custom size knobs are preset knobs.
class CustomSizeCase {
  CustomSizeCase(this.page, this.story);

  final Component page;
  final Story story;

  /// Whether the page is square or round, so one knob sizes both axes.
  bool get isSquare => _squarePagePaths.contains(page.fullPath) || isMarkSide;

  /// Whether the one `customSize` knob sets an inner mark's side only.
  bool get isMarkSide => _markSidePagePaths.contains(page.fullPath);

  /// Whether the page takes a `customHeight` knob alone.
  bool get isHeightOnly => _heightOnlyPagePaths.contains(page.fullPath);

  /// The custom size knobs of the page.
  List<String> get knobNames => isSquare
      ? const ['customSize']
      : isHeightOnly
      ? const ['customHeight']
      : const ['customWidth', 'customHeight'];

  String get description =>
      '${story.path} hands each ${knobNames.join(' and ')} preset to its '
      'component';
}

/// The Playground of each sized page of [pages] that takes custom sizes.
List<CustomSizeCase> customSizeCases(List<Component> pages) => [
  for (final page in pages)
    if (!isFoundation(page))
      for (final story in page.stories)
        if (story.name == StoryNames.playground &&
            _isSized(story) &&
            !_fixedSizePagePaths.contains(page.fullPath))
          CustomSizeCase(page, story),
];

/// The preset knob [name] of [story], or null when there is none or it is
/// another kind of knob.
PresetArgBase? _presetKnob(Story story, String name) {
  final knob = story.args.safeList.where((arg) => arg.name == name);
  return knob.length == 1 && knob.single is PresetArgBase
      ? knob.single as PresetArgBase
      : null;
}

/// Registers, per sized Playground of [pages], a check of its custom size
/// knobs and a test that opens the story at each preset of each knob and finds
/// the values on the component.
void customSizeMatrix(List<Component> pages) {
  for (final sized in customSizeCases(pages)) {
    final story = sized.story;
    test('${story.path} holds ${sized.knobNames.join(' and ')} preset knobs '
        'opening on None and no knob of the other shape', () {
      for (final name in sized.knobNames) {
        final knob = _presetKnob(story, name);
        expect(knob, isNotNull, reason: '${story.path}: no $name preset knob');
        expect(knob!.values.first.name, Preset.noneName, reason: name);
      }
      final others = ['customSize', 'customWidth', 'customHeight']
          .where((name) => !sized.knobNames.contains(name))
          .where((name) => story.args.safeList.any((a) => a.name == name));
      expect(others, isEmpty, reason: story.path);
    });

    testWidgets(sized.description, (tester) async {
      for (final name in sized.knobNames) {
        final knob = _presetKnob(story, name)!;
        for (final preset in knob.values) {
          await openStory<PlaygroundFrame>(
            tester,
            story.path,
            knobs: {name: preset.name},
            toolbar: {
              'viewport': {'name': WindowSize.desktop.name},
            },
            catalog: [sized.page],
          );
          final frame = find.byType(PlaygroundFrame);
          final component =
              tester
                      .widgetList(
                        find.descendant(
                          of: frame,
                          matching: find.byWidgetPredicate(
                            (widget) => widget is StratumWidgetProps,
                          ),
                        ),
                      )
                      .first
                  as StratumWidgetProps;
          final value = preset.build(tester.element(frame));
          final reason = '${story.path}: $name = ${preset.name}';
          switch (name) {
            case 'customSize':
              expect(
                component.customWidth,
                sized.isMarkSide ? isNull : value,
                reason: reason,
              );
              expect(component.customHeight, value, reason: reason);
            case 'customWidth':
              expect(component.customWidth, value, reason: reason);
              expect(component.customHeight, isNull, reason: reason);
            default:
              expect(component.customHeight, value, reason: reason);
              expect(component.customWidth, isNull, reason: reason);
          }
          expect(tester.takeException(), isNull, reason: reason);
        }
      }
    });
  }
}
