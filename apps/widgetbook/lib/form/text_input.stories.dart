import 'package:flutter/services.dart'
    show TextInputAction, TextInputFormatter, TextInputType;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'select_tooltip_editor_knobs.dart';
import 'text_input_knobs.dart';

part 'text_input.stories.g.dart';
part 'text_input.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumTextInput(
  label: 'Email address',
  placeholder: 'name@example.com',
  helperText: 'We send the receipt here',
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55517-28353',
  ),
  usage: _$usage,
  dos: [
    'Write the label as a sentence-case noun phrase and keep it visible; a '
        'placeholder disappears once the user types.',
    'Write the error text so it names the broken rule, not "Invalid input".',
    'Show a placeholder only when the format is unclear.',
  ],
  donts: [
    'Use it when the value holds line breaks; use a text area.',
    'Use it for a list of options or a number with a range; use a combobox or '
        'a number input.',
    'Pass a shortcut no scope above declares; the scope runs it, the field '
        'binds no key.',
  ],
  accessibility: [
    'A screen reader reads one text field with its label, value, and a hint: '
        'the status message, else the helper text. While its shortcut shows, '
        'the key names end the label after a comma.',
    'Tab reaches the field and shows the focus ring; an acting icon or a '
        'button item has its own Tab stop, while a decorative icon, a prefix, '
        'and a suffix take none. Enter submits.',
    'The clear button takes no Tab stop: a keyboard user empties the field by '
        'selecting its text and deleting it.',
    'While it loads, a screen reader reads the label, then "Loading", and '
        'never the spinner.',
    'A status message is announced when it appears and carries a glyph, so '
        'color is never the only cue.',
    'When the keys run its shortcut, the field shows its focused '
        'border for 100 ms and takes no focus by itself, with nothing '
        'announced; a disabled or loading field shows none.',
  ],
);

const meta = Meta(StratumTextInput.new, argsType: TextInputKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Text input',
  path: CatalogFolder.textInput,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _labelText = SampleText(th: 'อีเมล', en: 'Email address');
const _placeholderText = SampleText(
  th: 'name@example.com',
  en: 'name@example.com',
);
const _helperText = SampleText(
  th: 'เราส่งใบเสร็จไปที่นี่',
  en: 'We send the receipt here',
);
const _errorText = SampleText(
  th: 'กรอกอีเมลให้ครบ เช่น name@example.com',
  en: 'Enter a full address, such as name@example.com',
);
const _warningText = SampleText(
  th: 'อีเมลนี้ใช้กับบัญชีอื่นอยู่',
  en: 'Another account uses this address',
);
const _successText = SampleText(
  th: 'ใช้อีเมลนี้ได้',
  en: 'This address is free to use',
);
const _clearLabel = SampleText(th: 'ล้างอีเมล', en: 'Clear email address');
const _loadingLabel = SampleText(
  th: 'กำลังตรวจอีเมล',
  en: 'Checking the address',
);
const _valueText = SampleText(th: 'mali@example.com', en: 'mali@example.com');
const _longValueText = SampleText(
  th: 'ข้อความที่ยาวมากจนต้องเลื่อนอ่านในบรรทัดเดียวของช่องนี้เท่านั้น',
  en: 'A value long enough that it scrolls sideways on its one line here',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _placeholders = <Preset<String>>[
  _sample(_placeholderText),
  const Preset.none(),
];
final _labels = <Preset<String>>[_sample(_labelText), const Preset.none()];
final _helpers = <Preset<String>>[const Preset.none(), _sample(_helperText)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _warnings = <Preset<String>>[const Preset.none(), _sample(_warningText)];
final _successes = <Preset<String>>[const Preset.none(), _sample(_successText)];
final _clearLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_clearLabel),
];
final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_loadingLabel),
];

/// The kinds of item a scene draws on the start side.
enum _Left { none, icon, actingIcon, prefix }

/// The kinds of item a scene draws on the end side.
enum _Right { none, icon, actingIcon, suffix, button }

void _noop() {}

void _noopValue(String value) {}

/// A text input holding [text] from the start, its controller kept in its
/// state.
class _InputDemo extends StatefulWidget {
  const _InputDemo({
    this.text = '',
    this.label = _labelText,
    this.placeholder = _placeholderText,
    this.style = StratumFieldStyle.outline,
    this.size,
    this.helper,
    this.error,
    this.warning,
    this.success,
    this.isRequired = false,
    this.isClearable = false,
    this.icon = PhosphorIconsRegular.magnifyingGlass,
    this.left = _Left.none,
    this.right = _Right.none,
    this.hasShortcut = false,
    this.obscureText = false,
    this.readOnly = false,
    this.disabled = false,
    this.loading = false,
  });

  final String text;
  final SampleText label;
  final SampleText placeholder;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final SampleText? helper;
  final SampleText? error;
  final SampleText? warning;
  final SampleText? success;
  final bool isRequired;
  final bool isClearable;
  final IconData icon;
  final _Left left;
  final _Right right;
  final bool hasShortcut;
  final bool obscureText;
  final bool readOnly;
  final bool disabled;
  final bool loading;

  @override
  State<_InputDemo> createState() => _InputDemoState();
}

class _InputDemoState extends State<_InputDemo> {
  late final _controller = TextEditingController(text: widget.text);
  final _focusNode = FocusNode();

  /// The shortcut the demo shows; pressing its keys focuses the field.
  late final _findShortcut = StratumKeyboardShortcut(
    id: 'find',
    keys: const [StratumKey.primary(), StratumKey.character('K')],
    onInvoked: _focusNode.requestFocus,
  );

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  StratumTextInputLeftItem? _leftItem(BuildContext context) =>
      switch (widget.left) {
        _Left.none => null,
        _Left.icon => StratumTextInputLeftItem.icon(icon: widget.icon),
        _Left.actingIcon => StratumTextInputLeftItem.icon(
          icon: widget.icon,
          semanticLabel: textInputIconLabel.of(context),
          onPressed: _noop,
        ),
        _Left.prefix => StratumTextInputLeftItem.prefix(
          textInputPrefixText.of(context),
        ),
      };

  StratumTextInputRightItem? _rightItem(BuildContext context) =>
      switch (widget.right) {
        _Right.none => null,
        _Right.icon => StratumTextInputRightItem.icon(icon: widget.icon),
        _Right.actingIcon => StratumTextInputRightItem.icon(
          icon: widget.icon,
          semanticLabel: textInputIconLabel.of(context),
          onPressed: _noop,
        ),
        _Right.suffix => StratumTextInputRightItem.suffix(
          textInputSuffixText.of(context),
        ),
        _Right.button => StratumTextInputRightItem.button(
          label: textInputButtonText.of(context),
          onPressed: _noop,
        ),
      };

  @override
  Widget build(BuildContext context) => widget.hasShortcut
      ? StratumShortcutScope(shortcuts: [_findShortcut], child: _field(context))
      : _field(context);

  StratumTextInput _field(BuildContext context) => StratumTextInput(
    controller: _controller,
    focusNode: _focusNode,
    label: widget.label.of(context),
    placeholder: widget.placeholder.of(context),
    helperText: widget.helper?.of(context),
    errorText: widget.error?.of(context),
    warningText: widget.warning?.of(context),
    successText: widget.success?.of(context),
    isRequired: widget.isRequired,
    isClearable: widget.isClearable,
    leftItem: _leftItem(context),
    rightItem: _rightItem(context),
    shortcut: widget.hasShortcut ? _findShortcut : null,
    obscureText: widget.obscureText,
    readOnly: widget.readOnly,
    loadingLabel: widget.loading ? _loadingLabel.of(context) : null,
    style: widget.style,
    size: widget.size,
    disabled: widget.disabled,
    loading: widget.loading,
    onChanged: _noopValue,
  );
}

/// A fresh set of knobs: one per constructor param but the controller, the
/// focus node, and the callbacks.
TextInputKnobsArgs _knobs() => TextInputKnobsArgs(
  placeholder: presetKnob('placeholder', _placeholders),
  label: presetKnob('label', _labels),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  warningText: presetKnob('warningText', _warnings),
  successText: presetKnob('successText', _successes),
  selectionActionsBuilder: presetKnob(
    'selectionActionsBuilder',
    selectionActionsBuilderPresets,
  ),
  contextMenuBuilder: presetKnob(
    'contextMenuBuilder',
    contextMenuBuilderPresets,
  ),
  leftItem: presetKnob('leftItem', textInputLeftItemPresets),
  rightItem: presetKnob('rightItem', textInputRightItemPresets),
  shortcut: presetKnob('shortcut', textInputShortcutPresets),
  keyboardType: presetKnob('keyboardType', textInputKeyboardTypePresets),
  maxLines: requiredPresetKnob('maxLines', textInputMaxLinesPresets),
  textInputAction: presetKnob('textInputAction', textInputActionPresets),
  autofillHints: presetKnob('autofillHints', textInputAutofillHintsPresets),
  inputFormatters: presetKnob('inputFormatters', textInputFormattersPresets),
  clearButtonLabel: presetKnob('clearButtonLabel', _clearLabels),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  customWidth: presetKnob('customWidth', textInputCustomWidthPresets),
  customHeight: presetKnob('customHeight', textInputCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TextInputKnobsArgs _fixedKnobs() => TextInputKnobsArgs.fixed(
  placeholder: _placeholders.first,
  label: _labels.first,
  helperText: _helpers.first,
  errorText: _errors.first,
  warningText: _warnings.first,
  successText: _successes.first,
  selectionActionsBuilder: selectionActionsBuilderPresets.first,
  contextMenuBuilder: contextMenuBuilderPresets.first,
  leftItem: textInputLeftItemPresets.first,
  rightItem: textInputRightItemPresets.first,
  shortcut: textInputShortcutPresets.first,
  keyboardType: textInputKeyboardTypePresets.first,
  maxLines: textInputMaxLinesPresets.first,
  textInputAction: textInputActionPresets.first,
  autofillHints: textInputAutofillHintsPresets.first,
  inputFormatters: textInputFormattersPresets.first,
  clearButtonLabel: _clearLabels.first,
  loadingLabel: _loadingLabels.first,
  customWidth: textInputCustomWidthPresets.first,
  customHeight: textInputCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTextInput _frameChild(BuildContext context, TextInputKnobsArgs args) =>
    const StratumTextInput();

/// The text input at its defaults, the Accessibility scenarios' component.
Widget _input(BuildContext context) => const _InputDemo(helper: _helperText);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => const _InputDemo(error: _errorText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คำเตือน', en: 'Warning'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => const _InputDemo(warning: _warningText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'สำเร็จ', en: 'Success'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ✓ และข้อความใต้ช่อง',
      en: 'The ✓ glyph and a message under the box',
    ),
    build: (context) => const _InputDemo(success: _successText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ช่องจางลง และไม่รับตัวชี้หรือโฟกัส',
      en: 'The box dims and takes no pointer or focus',
    ),
    build: (context) => const _InputDemo(disabled: true),
  ),
];

/// Both styles in every state, then each size and each kind of item.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          VariantCell(
            caption: 'empty',
            child: _InputDemo(style: style, helper: _helperText),
          ),
          VariantCell(
            caption: 'hover and focus follow the pointer and Tab',
            child: _InputDemo(style: style, text: _valueText.en),
          ),
          VariantCell(
            caption: 'long value',
            child: _InputDemo(style: style, text: _longValueText.en),
          ),
          VariantCell(
            caption: 'error',
            child: _InputDemo(style: style, error: _errorText),
          ),
          VariantCell(
            caption: 'warning',
            child: _InputDemo(style: style, warning: _warningText),
          ),
          VariantCell(
            caption: 'success',
            child: _InputDemo(style: style, success: _successText),
          ),
          VariantCell(
            caption: 'disabled',
            child: _InputDemo(
              style: style,
              text: _valueText.en,
              isClearable: true,
              disabled: true,
            ),
          ),
          VariantCell(
            caption: 'read only',
            child: _InputDemo(
              style: style,
              text: _valueText.en,
              readOnly: true,
            ),
          ),
          VariantCell(
            caption: 'required',
            child: _InputDemo(style: style, isRequired: true),
          ),
          VariantCell(
            caption: 'clear button',
            child: _InputDemo(
              style: style,
              text: _valueText.en,
              isClearable: true,
            ),
          ),
          VariantCell(
            caption: 'loading',
            child: _InputDemo(
              style: style,
              text: _valueText.en,
              isClearable: true,
              loading: true,
            ),
          ),
          VariantCell(
            caption: 'obscured',
            child: _InputDemo(
              style: style,
              text: _valueText.en,
              obscureText: true,
            ),
          ),
          VariantCell(
            caption: 'shortcut hint',
            child: _InputDemo(style: style, hasShortcut: true),
          ),
        ],
      ),
    const VariantSection(
      title: 'size',
      cells: [
        VariantCell(
          caption: 'small',
          child: _InputDemo(size: WidgetSize.small, helper: _helperText),
        ),
        VariantCell(
          caption: 'medium',
          child: _InputDemo(size: WidgetSize.medium, helper: _helperText),
        ),
        VariantCell(
          caption: 'large',
          child: _InputDemo(size: WidgetSize.large, helper: _helperText),
        ),
      ],
    ),
    const VariantSection(
      title: 'start item',
      cells: [
        VariantCell(
          caption: 'icon',
          child: _InputDemo(left: _Left.icon),
        ),
        VariantCell(
          caption: 'acting icon',
          child: _InputDemo(left: _Left.actingIcon),
        ),
        VariantCell(
          caption: 'prefix',
          child: _InputDemo(left: _Left.prefix),
        ),
      ],
    ),
    const VariantSection(
      title: 'end item',
      cells: [
        VariantCell(
          caption: 'icon',
          child: _InputDemo(right: _Right.icon),
        ),
        VariantCell(
          caption: 'acting icon',
          child: _InputDemo(right: _Right.actingIcon),
        ),
        VariantCell(
          caption: 'suffix',
          child: _InputDemo(right: _Right.suffix),
        ),
        VariantCell(
          caption: 'button',
          child: _InputDemo(right: _Right.button),
        ),
        VariantCell(
          caption: 'items on both sides',
          child: _InputDemo(
            left: _Left.prefix,
            right: _Right.button,
            text: 'example.com',
          ),
        ),
      ],
    ),
  ],
);

const _signUpScenario = 'Sign-up: an email with a hint';
const _checkoutScenario = 'Checkout: a phone number with a clear button';
const _toolbarScenario = 'Toolbar: a search field with its shortcut';
const _shippingScenario = 'Shipping: a weight with its unit';
const _developerScenario = 'Developer: an API key with a copy button';
const _requiredScenario = 'Contact form: a required field left empty';
const _settingsScenario = 'Settings: a field the user may not edit';

const _signUpTitle = SampleText(th: 'สร้างบัญชี', en: 'Create your account');
const _signUpLine = SampleText(
  th: 'ใช้อีเมลเดียวกับที่รับใบเสร็จ',
  en: 'Use the address that gets your receipts',
);
const _checkoutTitle = SampleText(th: 'ชำระเงิน', en: 'Checkout');
const _checkoutLine = SampleText(
  th: 'ร้านจะโทรหาเมื่อของถึง',
  en: 'The courier calls when the parcel arrives',
);
const _phoneLabel = SampleText(th: 'เบอร์โทรศัพท์', en: 'Phone number');
const _phoneHint = SampleText(th: '081 234 5678', en: '081 234 5678');
const _phoneValue = '081 234 5678';
const _toolbarTitle = SampleText(th: 'โปรเจกต์ของฉัน', en: 'My projects');
const _toolbarLine = SampleText(
  th: 'กดปุ่มลัดเพื่อค้นหาจากที่ไหนก็ได้',
  en: 'Press the shortcut to search from anywhere',
);
const _searchLabel = SampleText(th: 'ค้นหา', en: 'Search');
const _searchHint = SampleText(th: 'ค้นหาโปรเจกต์', en: 'Search projects');
const _shippingTitle = SampleText(th: 'ส่งพัสดุ', en: 'Send a parcel');
const _shippingLine = SampleText(
  th: 'ราคาคิดตามน้ำหนักที่ชั่งได้',
  en: 'The price follows the weight on the scale',
);
const _weightLabel = SampleText(th: 'น้ำหนัก', en: 'Weight');
const _weightHint = SampleText(th: '0.0', en: '0.0');
const _developerTitle = SampleText(th: 'คีย์ API', en: 'API keys');
const _developerLine = SampleText(
  th: 'เก็บคีย์ไว้เป็นความลับ',
  en: 'Keep the key secret',
);
const _keyLabel = SampleText(th: 'คีย์ของฉัน', en: 'My key');
const _keyValue = 'sk_live_4f9a2c7e1b';
const _requiredTitle = SampleText(th: 'ข้อมูลผู้ติดต่อ', en: 'Contact details');
const _requiredLine = SampleText(
  th: 'ช่องที่มีดาวต้องกรอก',
  en: 'Fields with a star are required',
);
const _requiredError = SampleText(
  th: 'ต้องกรอกช่องนี้',
  en: 'This field is required',
);
const _settingsTitle = SampleText(th: 'ตั้งค่าบัญชี', en: 'Account settings');
const _settingsLine = SampleText(
  th: 'ผู้ดูแลระบบเป็นผู้เปลี่ยนชื่อบริษัท',
  en: 'Only an admin can change the company name',
);
const _companyLabel = SampleText(th: 'ชื่อบริษัท', en: 'Company name');
const _companyValue = 'Mali Chaiyo Co., Ltd.';

/// A scene: [title], a line of context, then [field] under it.
Widget _scene(
  BuildContext context, {
  required SampleText title,
  required SampleText line,
  required Widget field,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(title.of(context)), Text(line.of(context)), field],
);

/// The Playground's stage with the shortcut a knob picks declared in a scope
/// below the callback report, so it can run and draw its keys.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  TextInputKnobsArgs args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => StratumShortcutScope(
      shortcuts: [?args.shortcut.build(context)],
      child: child,
    ),
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => StratumTextInput(
    placeholder: args.placeholder.build(context),
    label: args.label.build(context),
    helperText: args.helperText.build(context),
    errorText: args.errorText.build(context),
    warningText: args.warningText.build(context),
    successText: args.successText.build(context),
    selectionActionsBuilder: args.selectionActionsBuilder.build(context),
    contextMenuBuilder: args.contextMenuBuilder.build(context),
    isRequired: args.isRequired,
    isClearable: args.isClearable,
    leftItem: args.leftItem.build(context),
    rightItem: args.rightItem.build(context),
    shortcut: args.shortcut.build(context),
    keyboardType: args.keyboardType.build(context),
    textInputAction: args.textInputAction.build(context),
    obscureText: args.obscureText,
    maxLines: args.maxLines.valueOf(context),
    autofillHints: args.autofillHints.build(context),
    inputFormatters: args.inputFormatters.build(context),
    autofocus: args.autofocus,
    readOnly: args.readOnly,
    clearButtonLabel: args.clearButtonLabel.build(context),
    loadingLabel: args.loadingLabel.build(context),
    style: args.style,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    disabled: args.disabled,
    loading: args.loading,
    onChanged: reportValue(context, 'onChanged'),
    onSubmitted: reportValue(context, 'onSubmitted'),
    onCleared: reportCallback(context, 'onCleared'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _input, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _signUpScenario,
      scene: (context) => _scene(
        context,
        title: _signUpTitle,
        line: _signUpLine,
        field: const _InputDemo(helper: _helperText),
      ),
    ),
    ExampleScenario(
      name: _checkoutScenario,
      scene: (context) => _scene(
        context,
        title: _checkoutTitle,
        line: _checkoutLine,
        field: const _InputDemo(
          label: _phoneLabel,
          placeholder: _phoneHint,
          text: _phoneValue,
          icon: PhosphorIconsRegular.phone,
          left: _Left.icon,
          isClearable: true,
        ),
      ),
    ),
    ExampleScenario(
      name: _toolbarScenario,
      scene: (context) => _scene(
        context,
        title: _toolbarTitle,
        line: _toolbarLine,
        field: const _InputDemo(
          label: _searchLabel,
          placeholder: _searchHint,
          style: StratumFieldStyle.shaded,
          left: _Left.icon,
          hasShortcut: true,
        ),
      ),
    ),
    ExampleScenario(
      name: _shippingScenario,
      scene: (context) => _scene(
        context,
        title: _shippingTitle,
        line: _shippingLine,
        field: const _InputDemo(
          label: _weightLabel,
          placeholder: _weightHint,
          text: '2.5',
          right: _Right.suffix,
        ),
      ),
    ),
    ExampleScenario(
      name: _developerScenario,
      scene: (context) => _scene(
        context,
        title: _developerTitle,
        line: _developerLine,
        field: const _InputDemo(
          label: _keyLabel,
          text: _keyValue,
          readOnly: true,
          right: _Right.button,
        ),
      ),
    ),
    ExampleScenario(
      name: _requiredScenario,
      scene: (context) => _scene(
        context,
        title: _requiredTitle,
        line: _requiredLine,
        field: const _InputDemo(isRequired: true, error: _requiredError),
      ),
    ),
    ExampleScenario(
      name: _settingsScenario,
      scene: (context) => _scene(
        context,
        title: _settingsTitle,
        line: _settingsLine,
        field: const _InputDemo(
          label: _companyLabel,
          text: _companyValue,
          disabled: true,
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
