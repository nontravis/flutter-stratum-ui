import 'package:flutter_stratum_ui/src/components/common/base/widget_props.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart'
    show
        Arg,
        BooleanField,
        ColorField,
        DateTimeField,
        DoubleInputField,
        DurationField,
        EnumArg,
        Field,
        IntInputField,
        NullableEnumArg,
        NumSliderField,
        ObjectDropdownField,
        ObjectSegmentedField,
        Story,
        StringField;

import '../support/open_catalog_path.dart';

/// A long text in both scripts, to push a text knob past one line.
const _longSample =
    'A long sample text that wraps over several lines in English, '
    'และข้อความตัวอย่างยาวที่ขึ้นบรรทัดใหม่หลายบรรทัดในภาษาไทย';

/// Field types whose values no list can enumerate; the driver leaves their
/// knobs at the default. A free number has no known valid range, so a number
/// input is one of them.
const _notEnumerable = {
  ColorField,
  DurationField,
  DateTimeField,
  IntInputField,
  DoubleInputField,
};

/// The values the driver tries for [arg], one at a time.
///
/// Throws a [StateError] for a field type this does not know, so a new knob
/// kind never goes untried without a failure.
List<Object?> knobValues(Arg<Object?> arg) {
  final values = _fieldValues(arg);
  return [...values, if (arg.isNullable) null];
}

List<Object?> _fieldValues(Arg<Object?> arg) {
  if (arg is PresetArgBase) return List<Object?>.of(arg.values);
  final Field<Object?> field = switch (arg.fields) {
    [final only] => only,
    _ => throw StateError(
      'Knob "${arg.name}" has ${arg.fields.length} fields; the driver '
      'reads one.',
    ),
  };
  return switch (field) {
    ObjectDropdownField(:final values) => List<Object?>.of(values),
    ObjectSegmentedField(:final values) => List<Object?>.of(values),
    BooleanField() => [true, false],
    NumSliderField(:final min, :final max) => [min, max],
    StringField() => [_longSample],
    _ when _notEnumerable.contains(field.runtimeType) => const [],
    _ => throw StateError(
      'Knob "${arg.name}" has a ${field.runtimeType} field the driver '
      'cannot enumerate.',
    ),
  };
}

/// Picks each value of each knob of [story] on the open page, with the other
/// knobs at their defaults, and fails when a pick throws or leaves a route on
/// the root navigator.
///
/// On a Playground it also fails when the page's custom size knobs are not the
/// ones its component calls for, or a custom size pick does not reach the
/// component.
///
/// [label] names the page in a failure.
Future<void> driveKnobs(WidgetTester tester, Story story, String label) async {
  final checksSize = _isPlayground(story);
  if (checksSize) _expectCustomSizeKnobs(story);
  for (final arg in story.args.safeList) {
    for (final value in knobValues(arg)) {
      await pickArg(tester, arg, value);
      expect(
        tester.takeException(),
        isNull,
        reason: '$label ${arg.name}=$value',
      );
      if (checksSize && _customSizeKnobs.contains(arg.name)) {
        expectCustomSize(tester, story, arg.name, value, label);
      }
    }
    await pickArg(tester, arg, arg.initialValue);
  }
}

const _customSizeKnobs = ['customSize', 'customWidth', 'customHeight'];

/// The pages that take no `size` knob but size their free-size component by a
/// custom width and height: the two large shortcut pages, whose cap it sizes,
/// the scrollbar, the text area, the inline editable text, and the media
/// preview.
final _stepLessPagePaths = {
  '${CatalogFolder.shortcut}/Large shortcut',
  '${CatalogFolder.shortcut}/Large shortcut group',
  '${CatalogSection.control.label}/Scrollbar',
  '${CatalogSection.form.label}/Text area',
  '${CatalogSection.form.label}/Inline editable text',
  '${CatalogFolder.qrCodeAndBarcode}/Barcode',
  '${CatalogFolder.mediaViewer}/Media preview',
};

/// The pages whose one `customSize` knob is the component's own param, which
/// sizes both sides of its square card and leaves the base custom width and
/// height unset.
final _ownSizePagePaths = {'${CatalogFolder.qrCodeAndBarcode}/QR code'};

/// The pages whose component is square or round, a tile included: one
/// `customSize` knob sizes both axes. Every other sized page is free-size, with
/// a `customWidth` and a `customHeight` knob.
final _squarePagePaths = {
  '${CatalogFolder.avatar}/Circle avatar',
  '${CatalogFolder.avatar}/Squared avatar',
  '${CatalogFolder.badgesAndTags}/Status dot',
  '${CatalogFolder.iconsAndLogos}/Icon',
  '${CatalogFolder.loading}/Spinner',
  '${CatalogFolder.loading}/Spinner indeterminate',
  '${CatalogSection.utility.label}/Caret',
  '${CatalogFolder.checkbox}/Checkbox',
  '${CatalogFolder.radio}/Radio',
  '${CatalogFolder.checkbox}/Checkbox tile',
  '${CatalogFolder.radio}/Radio tile',
  '${CatalogFolder.toggle}/Tile toggle',
  '${CatalogFolder.buttons}/Icon button',
  '${CatalogFolder.buttons}/Reorder handle',
  '${CatalogFolder.buttons}/Modal close button',
  '${CatalogFolder.buttons}/Emoji button',
  '${CatalogFolder.buttons}/Filter button',
  '${CatalogFolder.buttons}/Sort button',
  '${CatalogFolder.buttons}/Theme toggle button',
  '${CatalogFolder.buttons}/Back forward button',
  '${CatalogFolder.buttons}/Close drawer button',
  '${CatalogFolder.buttons}/Back button',
  '${CatalogFolder.buttons}/Close button',
  '${CatalogFolder.buttons}/Delete button',
  '${CatalogFolder.chartAndGraphs}/Pie chart',
  '${CatalogFolder.rating}/Rating',
  '${CatalogFolder.rating}/Emoji rating',
};

/// The pages whose one `customSize` knob sets the side of an inner mark, so it
/// reaches the component's height alone and the row keeps the parent's width.
final _markSidePagePaths = {'${CatalogSection.display.label}/Steps'};

/// The labeled selection rows, cards, and groups: the `size` knob alone sizes
/// the row and its control, since each fills its parent's width and takes no
/// custom size. The three toast pages join them: the host sets a notice's width,
/// and `showToast` takes a size step alone. So does the menu item, a row that
/// fills the width of the menu around it.
final _fixedSizePagePaths = {
  '${CatalogFolder.menu}/Menu item',
  '${CatalogFolder.toast}/Toast',
  '${CatalogFolder.toast}/Inline toast',
  '${CatalogFolder.toast}/Compact toast',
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
  '${CatalogFolder.file}/File',
  '${CatalogFolder.buttons}/Social button',
  '${CatalogFolder.buttons}/Connect wallet button',
  '${CatalogFolder.buttons}/App store button',
  '${CatalogFolder.chartAndGraphs}/Bar chart',
  '${CatalogFolder.chartAndGraphs}/Line chart',
};

/// The pages whose component takes a `customWidth` knob and no height: a
/// field, a floating panel, or a player bar that grows to its content, a bar
/// whose height follows its parent, or a line whose height follows its step.
final _widthOnlyPagePaths = {
  '${CatalogFolder.chartAndGraphs}/Chart bar item',
  '${CatalogFolder.chartAndGraphs}/Sparkline',
  '${CatalogFolder.popover}/Popover',
  '${CatalogFolder.popover}/Base popover',
  '${CatalogFolder.tooltip}/Rich tooltip',
  '${CatalogFolder.mediaPlayer}/Floated audio player',
};

/// Every page path the custom size tables name.
Set<String> get customSizeTablePaths => {
  ..._stepLessPagePaths,
  ..._ownSizePagePaths,
  ..._squarePagePaths,
  ..._markSidePagePaths,
  ..._fixedSizePagePaths,
  ..._heightOnlyPagePaths,
  ..._widthOnlyPagePaths,
};

/// Whether [story] is a Playground of a page that has a story set: any page
/// but the ones directly under the Foundation section.
bool _isPlayground(Story story) =>
    story.name == StoryNames.playground &&
    p.dirname(_pagePath(story)) != CatalogSection.foundation.label;

String _pagePath(Story story) =>
    story.path.replaceFirst('/${StoryNames.playground}', '');

/// Whether [story] has a `size` knob.
bool _hasSizeKnob(Story story) => story.args.safeList.any(
  (arg) =>
      arg.name == 'size' &&
      (arg is NullableEnumArg<WidgetSize> || arg is EnumArg<WidgetSize>),
);

/// The custom size knobs the Playground [story] must hold, and no others.
///
/// A page in no table and with no `size` knob holds none.
List<String> _expectedCustomKnobs(Story story) {
  final page = _pagePath(story);
  if (_fixedSizePagePaths.contains(page)) return const [];
  if (_squarePagePaths.contains(page) ||
      _markSidePagePaths.contains(page) ||
      _ownSizePagePaths.contains(page)) {
    return const ['customSize'];
  }
  if (_heightOnlyPagePaths.contains(page)) return const ['customHeight'];
  if (_widthOnlyPagePaths.contains(page)) return const ['customWidth'];
  return _hasSizeKnob(story) || _stepLessPagePaths.contains(page)
      ? const ['customWidth', 'customHeight']
      : const [];
}

/// Fails unless the Playground [story] holds exactly the custom size preset
/// knobs its page calls for, each opening on `None`.
void _expectCustomSizeKnobs(Story story) {
  final wanted = _expectedCustomKnobs(story);
  final held = [
    for (final arg in story.args.safeList)
      if (_customSizeKnobs.contains(arg.name)) arg,
  ];
  expect(
    [for (final arg in held) arg.name],
    unorderedEquals(wanted),
    reason:
        '${story.path}: custom size knobs held, against the ones its page '
        'calls for',
  );
  for (final arg in held) {
    expect(arg, isA<PresetArgBase<Preset<Object?>>>(), reason: story.path);
    expect(
      (arg as PresetArgBase<Preset<Object?>>).values.first.name,
      Preset.noneName,
      reason: '${story.path}: ${arg.name} opens on None',
    );
  }
}

/// Fails unless the component the Playground [story] frames holds the width
/// and height that picking [value] for [knob] must give it.
///
/// [label] names the page in a failure.
void expectCustomSize(
  WidgetTester tester,
  Story story,
  String knob,
  Object? value,
  String label,
) {
  final frame = find.byType(PlaygroundFrame);
  final components = tester.widgetList(
    find.descendant(
      of: frame,
      matching: find.byWidgetPredicate((w) => w is StratumWidgetProps),
    ),
  );
  expect(components, isNotEmpty, reason: '$label: no component in the frame');
  final component = components.first as StratumWidgetProps;
  final built = value is Preset<Object?>
      ? value.build(tester.element(frame))
      : value;
  final reason = '$label: $knob = $value';
  switch (knob) {
    case 'customSize' when _ownSizePagePaths.contains(_pagePath(story)):
      expect((component as StratumQrCode).customSize, built, reason: reason);
      expect(component.customWidth, isNull, reason: reason);
      expect(component.customHeight, isNull, reason: reason);
    case 'customSize':
      expect(
        component.customWidth,
        _markSidePagePaths.contains(_pagePath(story)) ? isNull : built,
        reason: reason,
      );
      expect(component.customHeight, built, reason: reason);
    case 'customWidth':
      expect(component.customWidth, built, reason: reason);
      expect(component.customHeight, isNull, reason: reason);
    default:
      expect(component.customHeight, built, reason: reason);
      expect(component.customWidth, isNull, reason: reason);
  }
}
