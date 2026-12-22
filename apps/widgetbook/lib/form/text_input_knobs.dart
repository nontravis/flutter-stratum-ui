import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show EditableTextContextMenuBuilder;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumTextInput` constructor param, the `argsType` of its
/// stories.
///
/// `controller` and `focusNode` have no field: the story's text input keeps
/// its own. The three callbacks have no field: the story passes callbacks
/// that report `onChanged called`, `onSubmitted called`, and `onCleared
/// called`. `leftItem` and `rightItem` each pick a kind of item; an acting
/// icon reports `onPressed called`, and the button item reports `onPressed
/// called` too.
class TextInputKnobs {
  const TextInputKnobs({
    required this.placeholder,
    required this.label,
    required this.helperText,
    required this.errorText,
    required this.warningText,
    required this.successText,
    this.isRequired = false,
    this.isClearable = false,
    required this.leftItem,
    required this.rightItem,
    required this.shortcut,
    required this.keyboardType,
    required this.textInputAction,
    this.obscureText = false,
    required this.maxLines,
    required this.autofillHints,
    required this.inputFormatters,
    this.autofocus = false,
    this.readOnly = false,
    required this.selectionActionsBuilder,
    required this.contextMenuBuilder,
    required this.clearButtonLabel,
    required this.loadingLabel,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.loading = false,
  });

  final Preset<String> placeholder;
  final Preset<String> label;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final Preset<String> warningText;
  final Preset<String> successText;
  final bool isRequired;
  final bool isClearable;
  final Preset<StratumTextInputLeftItem> leftItem;
  final Preset<StratumTextInputRightItem> rightItem;
  final Preset<StratumKeyboardShortcut> shortcut;
  final Preset<TextInputType> keyboardType;
  final Preset<TextInputAction> textInputAction;
  final bool obscureText;
  final RequiredPreset<int> maxLines;
  final Preset<Iterable<String>> autofillHints;
  final Preset<List<TextInputFormatter>> inputFormatters;
  final bool autofocus;
  final bool readOnly;
  final Preset<SelectTooltipActionsBuilder> selectionActionsBuilder;
  final Preset<EditableTextContextMenuBuilder> contextMenuBuilder;
  final Preset<String> clearButtonLabel;
  final Preset<String> loadingLabel;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final bool loading;
}

const textInputIconLabel = SampleText(th: 'ค้นหา', en: 'Search');
const textInputPrefixText = SampleText(th: 'https://', en: 'https://');
const textInputSuffixText = SampleText(th: 'กก.', en: 'kg');
const textInputButtonText = SampleText(th: 'คัดลอก', en: 'Copy');

/// The `leftItem` presets: `None`, then an icon, an icon that acts, and a
/// prefix. The acting icon reports `onPressed called`.
final textInputLeftItemPresets = <Preset<StratumTextInputLeftItem>>[
  const Preset.none(),
  Preset(
    'Icon',
    (context) => const StratumTextInputLeftItem.icon(
      icon: PhosphorIconsRegular.magnifyingGlass,
    ),
  ),
  Preset(
    'Acting icon',
    (context) => StratumTextInputLeftItem.icon(
      icon: PhosphorIconsRegular.magnifyingGlass,
      semanticLabel: textInputIconLabel.of(context),
      onPressed: CallbackReport.reporter(context, 'onPressed'),
    ),
  ),
  Preset(
    'Prefix',
    (context) =>
        StratumTextInputLeftItem.prefix(textInputPrefixText.of(context)),
  ),
];

/// The `rightItem` presets: `None`, then an icon, an icon that acts, a
/// suffix, and a button. The acting icon and the button report `onPressed
/// called`.
final textInputRightItemPresets = <Preset<StratumTextInputRightItem>>[
  const Preset.none(),
  Preset(
    'Icon',
    (context) => const StratumTextInputRightItem.icon(
      icon: PhosphorIconsRegular.magnifyingGlass,
    ),
  ),
  Preset(
    'Acting icon',
    (context) => StratumTextInputRightItem.icon(
      icon: PhosphorIconsRegular.magnifyingGlass,
      semanticLabel: textInputIconLabel.of(context),
      onPressed: CallbackReport.reporter(context, 'onPressed'),
    ),
  ),
  Preset(
    'Suffix',
    (context) =>
        StratumTextInputRightItem.suffix(textInputSuffixText.of(context)),
  ),
  Preset(
    'Button',
    (context) => StratumTextInputRightItem.button(
      label: textInputButtonText.of(context),
      onPressed: CallbackReport.reporter(context, 'onPressed'),
    ),
  ),
];

/// The `shortcut` presets: `None`, then Primary K and a slash; the Playground
/// declares the picked one in a scope above the field.
final textInputShortcutPresets = <Preset<StratumKeyboardShortcut>>[
  const Preset.none(),
  Preset(
    'Primary K',
    (context) => StratumKeyboardShortcut(
      id: 'find',
      keys: const [StratumKey.primary(), StratumKey.character('K')],
      onInvoked: reportCallback(context, 'shortcut'),
    ),
  ),
  Preset(
    'Slash',
    (context) => StratumKeyboardShortcut(
      id: 'find',
      keys: const [StratumKey.character('/')],
      onInvoked: reportCallback(context, 'shortcut'),
    ),
  ),
];

/// The `keyboardType` presets: `None`, which takes the text keyboard, then
/// email, number, phone, and URL.
final textInputKeyboardTypePresets = <Preset<TextInputType>>[
  const Preset.none(),
  Preset('Email', (context) => TextInputType.emailAddress),
  Preset('Number', (context) => TextInputType.number),
  Preset('Phone', (context) => TextInputType.phone),
  Preset('URL', (context) => TextInputType.url),
];

/// The `textInputAction` presets: `None`, which takes done, then search, send,
/// and next.
final textInputActionPresets = <Preset<TextInputAction>>[
  const Preset.none(),
  Preset('Search', (context) => TextInputAction.search),
  Preset('Send', (context) => TextInputAction.send),
  Preset('Next', (context) => TextInputAction.next),
];

/// The `autofillHints` presets: `None`, then the email and the username hint.
final textInputAutofillHintsPresets = <Preset<Iterable<String>>>[
  const Preset.none(),
  Preset('Email', (context) => const [AutofillHints.email]),
  Preset('Username', (context) => const [AutofillHints.username]),
];

/// The `inputFormatters` presets: `None`, then digits only and capital
/// letters.
final textInputFormattersPresets = <Preset<List<TextInputFormatter>>>[
  const Preset.none(),
  Preset('Digits only', (context) => [FilteringTextInputFormatter.digitsOnly]),
  Preset('Capital letters', (context) => [_UpperCaseFormatter()]),
];

/// Turns each edit into capital letters.
class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}

/// The `customWidth` presets of the text input: `None`, then 200 and 360 px of
/// field width.
final textInputCustomWidthPresets = customSizePresets(const [200.0, 360.0]);

/// The `customHeight` presets of the text input: `None`, then 24, 32, 40, and
/// 56 px of box height.
final textInputCustomHeightPresets = customSizePresets(const [
  24.0,
  32.0,
  40.0,
  56.0,
]);

/// The `maxLines` presets of the text input: 1, 2, 3, and 5 lines, so the knob
/// never offers a count below 1.
final textInputMaxLinesPresets = <RequiredPreset<int>>[
  RequiredPreset('1', (context) => 1),
  RequiredPreset('2', (context) => 2),
  RequiredPreset('3', (context) => 3),
  RequiredPreset('5', (context) => 5),
];
