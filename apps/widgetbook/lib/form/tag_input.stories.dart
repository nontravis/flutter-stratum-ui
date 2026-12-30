import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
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
import 'tag_input_knobs.dart';
import 'text_input_knobs.dart';

part 'tag_input.stories.g.dart';
part 'tag_input.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumTagInput(
  label: 'Invite by email',
  placeholder: 'Add emails',
  onChanged: (emails) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=3990-19815',
  ),
  usage: _$usage,
  dos: [
    'Write the placeholder as the action, such as "Add emails", not as the '
        'field name.',
    'Hold the list yourself and put the new list back in `value`; the field '
        'only shows it.',
    'Filter the values in `onChanged`; the field checks none and caps no '
        'count.',
    'Keep a visible label; a placeholder disappears once the user types.',
    'Make the tag text the exact value the user typed, and have the error '
        'text refer to the last entry only.',
  ],
  donts: [
    'Use it when only one value is needed; use a text input.',
    'Use it when the values come from a fixed list; use a tag dropdown.',
    'Use it for suggestions that appear while the user types; use a tag '
        'dropdown or a combobox.',
  ],
  accessibility: [
    'A screen reader reads the label, each tag with its remove button, then '
        'one text field with the typed text and a hint: the status message, '
        'else the helper text.',
    'Enter, a comma, or Tab turns the typed text into a tag and keeps the '
        'caret in the input; a second Tab with no typing between leaves, and '
        'so does Shift+Tab. Backspace in an empty input removes the last tag at '
        'once; the back arrow selects it first. The remove buttons take no '
        'Tab stop.',
    'Each added value, skipped duplicate, removal, and selected tag sends one '
        'announcement; a paste that settles several pieces sends one.',
    'While it loads, a screen reader reads the label, then "Loading", and '
        'never the spinner.',
    'A status message is announced when it appears and carries a glyph, so '
        'color is never the only cue.',
  ],
);

const meta = Meta(StratumTagInput.new, argsType: TagInputKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Tag input',
  path: CatalogFolder.textInput,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _labelText = SampleText(th: 'เชิญทางอีเมล', en: 'Invite by email');
const _placeholderText = SampleText(th: 'เพิ่มอีเมล', en: 'Add emails');
const _helperText = SampleText(
  th: 'กด Enter หรือจุลภาคหลังแต่ละอีเมล',
  en: 'Press Enter or a comma after each address',
);
const _errorText = SampleText(
  th: 'เพิ่มอีเมลอย่างน้อยหนึ่งรายการ',
  en: 'Add at least one email',
);
const _warningText = SampleText(
  th: 'บางอีเมลอยู่นอกองค์กร',
  en: 'Some addresses are outside your company',
);
const _successText = SampleText(th: 'ส่งคำเชิญแล้ว', en: 'Invitations sent');
const _semanticText = SampleText(th: 'อีเมลที่เชิญ', en: 'Invited emails');
const _loadingText = SampleText(
  th: 'กำลังตรวจอีเมล',
  en: 'Checking the addresses',
);
const _removeText = SampleText(th: 'ลบ', en: 'Delete');
const _addedText = SampleText(th: 'เพิ่ม {value} แล้ว', en: 'Added {value}');
const _duplicateText = SampleText(
  th: 'มี {value} อยู่แล้ว',
  en: '{value} is already on the list',
);
const _selectedText = SampleText(
  th: '{value} กด Backspace เพื่อลบ',
  en: '{value} is selected, press Backspace to remove it',
);
const _keywordsLabel = SampleText(th: 'คำสำคัญ', en: 'Keywords');
const _filterLabel = SampleText(th: 'ตัวกรองคำสำคัญ', en: 'Keyword filter');

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

/// A preset of a function that writes an announcement from [text], its
/// `{value}` replaced by the tag's value.
Preset<String Function(String value)> _announcement(
  String name,
  SampleText text,
) => Preset(name, (context) {
  final template = text.of(context);
  return (value) => template.replaceAll('{value}', value);
});

final _placeholders = <Preset<String>>[
  _sample(_placeholderText),
  const Preset.none(),
];
final _labels = <Preset<String>>[_sample(_labelText), const Preset.none()];
// No none preset: with the label knob off, the field still needs a name.
final _semanticLabels = <Preset<String>>[_sample(_semanticText)];
final _helpers = <Preset<String>>[const Preset.none(), _sample(_helperText)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _warnings = <Preset<String>>[const Preset.none(), _sample(_warningText)];
final _successes = <Preset<String>>[const Preset.none(), _sample(_successText)];
final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_loadingText),
];
final _removeLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_removeText),
];
final _addedLabels = <Preset<String Function(String value)>>[
  const Preset.none(),
  _announcement('Added', _addedText),
];
final _duplicateLabels = <Preset<String Function(String value)>>[
  const Preset.none(),
  _announcement('Duplicate', _duplicateText),
];
final _selectedLabels = <Preset<String Function(String value)>>[
  const Preset.none(),
  _announcement('Selected', _selectedText),
];

const List<String> _three = [
  'anna@example.com',
  'ben@example.com',
  'chai@example.com',
];
const List<String> _many = [
  'anna@example.com',
  'ben@example.com',
  'chai@example.com',
  'dara@example.com',
  'ek@example.com',
  'fon@example.com',
  'gun@example.com',
  'hana@example.com',
  'ida@example.com',
  'jin@example.com',
];
const List<String> _long = [
  'a-recipient-with-a-very-long-address-that-needs-an-ellipsis@example.com',
  'ben@example.com',
];

final _values = <Preset<List<String>>>[
  const Preset.none(),
  Preset('Three emails', (_) => _three),
  Preset('Many emails', (_) => _many),
  Preset('Long email', (_) => _long),
];

/// The shortcut the Variants and the toolbar scene show.
final _findShortcut = StratumKeyboardShortcut(
  id: 'find',
  keys: const [StratumKey.primary(), StratumKey.character('K')],
  onInvoked: () {},
);

/// Keeps the list a tag input shows, as an app does, and hands it to
/// [builder]; a changed [initial] replaces the list.
class _Tags extends StatefulWidget {
  const _Tags({required this.initial, required this.builder});

  final List<String> initial;
  final Widget Function(
    BuildContext context,
    List<String> value,
    ValueChanged<List<String>> onChanged,
  )
  builder;

  @override
  State<_Tags> createState() => _TagsState();
}

class _TagsState extends State<_Tags> {
  late List<String> _value = widget.initial;

  @override
  void didUpdateWidget(_Tags oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.initial, oldWidget.initial)) {
      _value = widget.initial;
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// A tag input that starts at [value], with its own label.
Widget _field({
  List<String> value = const [],
  bool loading = false,
  bool required = false,
  WidgetSize? size,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  bool readOnly = false,
  bool helper = false,
  bool shortcut = false,
  SampleText? error,
  SampleText? warning,
  SampleText? success,
  SampleText? label = _labelText,
  SampleText? semanticLabel,
  bool items = false,
  bool leftIcon = false,
  double? customWidth,
}) => _Tags(
  initial: value,
  builder: (context, current, onChanged) {
    final field = StratumTagInput(
      value: current,
      onChanged: onChanged,
      loading: loading,
      isRequired: required,
      size: size,
      placeholder: _placeholderText.of(context),
      label: label?.of(context),
      semanticLabel: semanticLabel?.of(context),
      helperText: helper ? _helperText.of(context) : null,
      errorText: error?.of(context),
      warningText: warning?.of(context),
      successText: success?.of(context),
      leftItem: items || leftIcon
          ? StratumTextInputLeftItem.icon(
              icon: PhosphorIconsRegular.magnifyingGlass,
              semanticLabel: textInputIconLabel.of(context),
              onPressed: () {},
            )
          : null,
      rightItem: items
          ? StratumTextInputRightItem.button(
              label: textInputButtonText.of(context),
              onPressed: () {},
            )
          : null,
      shortcut: shortcut ? _findShortcut : null,
      style: style,
      disabled: disabled,
      readOnly: readOnly,
      customWidth: customWidth,
    );
    return shortcut
        ? StratumShortcutScope(shortcuts: [_findShortcut], child: field)
        : field;
  },
);

/// A fresh set of knobs: one per constructor param but the focus node and the
/// callback.
TagInputKnobsArgs _knobs() => TagInputKnobsArgs(
  value: presetKnob('value', _values),
  placeholder: presetKnob('placeholder', _placeholders),
  label: presetKnob('label', _labels),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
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
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  removeLabel: presetKnob('removeLabel', _removeLabels),
  addedLabel: presetKnob('addedLabel', _addedLabels),
  duplicateLabel: presetKnob('duplicateLabel', _duplicateLabels),
  selectedTagLabel: presetKnob('selectedTagLabel', _selectedLabels),
  maxLines: requiredPresetKnob('maxLines', tagInputMaxLinesPresets),
  customWidth: presetKnob('customWidth', tagInputCustomWidthPresets),
  customHeight: presetKnob('customHeight', tagInputCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TagInputKnobsArgs _fixedKnobs() => TagInputKnobsArgs.fixed(
  value: _values.first,
  placeholder: _placeholders.first,
  label: _labels.first,
  semanticLabel: _semanticLabels.first,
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
  loadingLabel: _loadingLabels.first,
  removeLabel: _removeLabels.first,
  addedLabel: _addedLabels.first,
  duplicateLabel: _duplicateLabels.first,
  selectedTagLabel: _selectedLabels.first,
  maxLines: tagInputMaxLinesPresets.first,
  customWidth: tagInputCustomWidthPresets.first,
  customHeight: tagInputCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTagInput _frameChild(BuildContext context, TagInputKnobsArgs args) =>
    const StratumTagInput(semanticLabel: 'Emails');

/// The tag input at its defaults, the Accessibility scenarios' component.
Widget _area(BuildContext context) => _field(value: _three, helper: true);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => _field(error: _errorText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คำเตือน', en: 'Warning'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => _field(warning: _warningText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'สำเร็จ', en: 'Success'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ✓ และข้อความใต้ช่อง',
      en: 'The ✓ glyph and a message under the box',
    ),
    build: (context) => _field(success: _successText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'วงหมุนที่ท้ายช่อง',
      en: 'The spinner at the end of the box',
    ),
    build: (context) => _field(loading: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ช่องและแท็กจางลงและโฟกัสไม่เข้า',
      en: 'A dimmed box and tags that take no focus',
    ),
    build: (context) => _field(value: _three, disabled: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'อ่านอย่างเดียว', en: 'Read only'),
    cue: const SampleText(
      th: 'แท็กไม่มีปุ่มลบ',
      en: 'Tags drawn with no remove button',
    ),
    build: (context) => _field(value: _three, readOnly: true),
  ),
];

/// Both styles in every state, then each size and a custom width.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          VariantCell(
            caption: 'empty',
            child: _field(style: style, helper: true),
          ),
          VariantCell(
            caption: 'required',
            child: _field(style: style, required: true),
          ),
          VariantCell(
            caption: 'three tags',
            child: _field(style: style, value: _three),
          ),
          VariantCell(
            caption: 'many tags: the box grows to 3 rows, then scrolls',
            child: _field(style: style, value: _many),
          ),
          VariantCell(
            caption: 'hover and focus follow the pointer and Tab',
            child: _field(style: style, value: _three),
          ),
          VariantCell(
            caption: 'left item',
            child: _field(style: style, value: _three, leftIcon: true),
          ),
          VariantCell(
            caption: 'left and right items',
            child: _field(style: style, value: _three, items: true),
          ),
          VariantCell(
            caption: 'shortcut: shows while the field is empty and unfocused',
            child: _field(style: style, shortcut: true),
          ),
          VariantCell(
            caption: 'error',
            child: _field(style: style, error: _errorText),
          ),
          VariantCell(
            caption: 'warning',
            child: _field(style: style, warning: _warningText),
          ),
          VariantCell(
            caption: 'success',
            child: _field(style: style, success: _successText),
          ),
          VariantCell(
            caption: 'loading',
            child: _field(style: style, value: _three, loading: true),
          ),
          VariantCell(
            caption: 'read only',
            child: _field(style: style, value: _three, readOnly: true),
          ),
          VariantCell(
            caption: 'disabled',
            child: _field(style: style, value: _three, disabled: true),
          ),
        ],
      ),
    VariantSection(
      title: 'size',
      cells: [
        for (final size in [
          WidgetSize.large,
          WidgetSize.medium,
          WidgetSize.small,
        ])
          VariantCell(
            caption: size.name,
            child: _field(size: size, value: _three),
          ),
        VariantCell(
          caption: 'width 240',
          child: _field(customWidth: 240, value: _three),
        ),
      ],
    ),
  ],
);

const _inviteScenario = 'Team: invite several people by email';
const _keywordsScenario = 'Blog: keywords on a post, on a grey fill';
const _toolbarScenario = 'Toolbar: a keyword filter with its shortcut';
const _searchScenario = 'Contacts: emails with a search icon';
const _checkingScenario = 'Invites: addresses still being checked';
const _requiredScenario = 'Form: a required list left empty';
const _readOnlyScenario = 'Review: a list the user may read but not change';
const _disabledScenario = 'Settings: a field the user may not edit now';

const _inviteTitle = SampleText(
  th: 'เชิญเพื่อนร่วมทีม',
  en: 'Invite your team',
);
const _inviteLine = SampleText(
  th: 'ใส่อีเมลของแต่ละคน',
  en: 'Enter each person\'s address',
);
const _blogTitle = SampleText(th: 'โพสต์ใหม่', en: 'New post');
const _blogLine = SampleText(
  th: 'คำสำคัญช่วยให้ผู้อ่านหาโพสต์เจอ',
  en: 'Keywords help readers find the post',
);
const _toolbarTitle = SampleText(th: 'ผู้สมัคร', en: 'Candidates');
const _toolbarLine = SampleText(th: '42 คน', en: '42 people');
const _contactsTitle = SampleText(th: 'สมุดรายชื่อ', en: 'Address book');
const _contactsLine = SampleText(
  th: 'ค้นหาจากอีเมล',
  en: 'Look people up by email',
);
const _checkingTitle = SampleText(th: 'คำเชิญ', en: 'Invitations');
const _checkingLine = SampleText(
  th: 'ระบบกำลังตรวจแต่ละอีเมล',
  en: 'Each address is being checked',
);
const _requiredTitle = SampleText(th: 'ส่งคำเชิญ', en: 'Send invitations');
const _requiredLine = SampleText(
  th: 'ช่องที่มีดาวต้องกรอก',
  en: 'Fields with a star are required',
);
const _reviewTitle = SampleText(th: 'ตรวจคำเชิญ', en: 'Review invitations');
const _reviewLine = SampleText(
  th: 'เจ้าของโครงการเป็นผู้แก้รายการ',
  en: 'Only the project owner edits the list',
);
const _settingsTitle = SampleText(th: 'ตั้งค่าบัญชี', en: 'Account settings');
const _settingsLine = SampleText(
  th: 'ผู้ดูแลระบบเป็นผู้เปลี่ยนรายการ',
  en: 'Only an admin can change the list',
);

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

/// The Playground's field, drawn from [args] at [value].
StratumTagInput _playgroundField(
  BuildContext context,
  TagInputKnobsArgs args, {
  required List<String> value,
  required ValueChanged<List<String>> onChanged,
}) => StratumTagInput(
  value: value,
  placeholder: args.placeholder.build(context),
  label: args.label.build(context),
  semanticLabel: args.semanticLabel.build(context),
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  warningText: args.warningText.build(context),
  successText: args.successText.build(context),
  selectionActionsBuilder: args.selectionActionsBuilder.build(context),
  contextMenuBuilder: args.contextMenuBuilder.build(context),
  isRequired: args.isRequired,
  leftItem: args.leftItem.build(context),
  rightItem: args.rightItem.build(context),
  shortcut: args.shortcut.build(context),
  keyboardType: args.keyboardType.build(context),
  autofocus: args.autofocus,
  readOnly: args.readOnly,
  loadingLabel: args.loadingLabel.build(context),
  removeLabel: args.removeLabel.build(context),
  addedLabel: args.addedLabel.build(context),
  duplicateLabel: args.duplicateLabel.build(context),
  selectedTagLabel: args.selectedTagLabel.build(context),
  maxLines: args.maxLines.valueOf(context),
  style: args.style,
  size: args.size,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
  disabled: args.disabled,
  loading: args.loading,
  onChanged: onChanged,
);

/// The Playground's stage: a host that keeps the list the user commits until
/// a knob changes `value`, so the field works as an app's would, with the
/// callback report line under it; the shortcut a knob picks sits in a scope
/// below that report, so it can run and draw its keys.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  TagInputKnobsArgs args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => StratumShortcutScope(
      shortcuts: [?args.shortcut.build(context)],
      child: _Tags(
        initial: args.value.build(context) ?? const [],
        builder: (context, value, onChanged) {
          final reportChanged = reportValue<List<String>>(context, 'onChanged');
          return _playgroundField(
            context,
            args,
            value: value,
            onChanged: (next) {
              onChanged(next);
              reportChanged(next);
            },
          );
        },
      ),
    ),
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundField(
    context,
    args,
    value: args.value.build(context) ?? const [],
    onChanged: reportValue<List<String>>(context, 'onChanged'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _area, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _inviteScenario,
      scene: (context) => _scene(
        context,
        title: _inviteTitle,
        line: _inviteLine,
        field: _field(helper: true),
      ),
    ),
    ExampleScenario(
      name: _keywordsScenario,
      scene: (context) => _scene(
        context,
        title: _blogTitle,
        line: _blogLine,
        field: _field(
          label: _keywordsLabel,
          style: StratumFieldStyle.shaded,
          value: const ['design', 'flutter', 'accessibility'],
        ),
      ),
    ),
    ExampleScenario(
      name: _toolbarScenario,
      scene: (context) => _scene(
        context,
        title: _toolbarTitle,
        line: _toolbarLine,
        field: _field(
          label: null,
          semanticLabel: _filterLabel,
          size: WidgetSize.small,
          style: StratumFieldStyle.shaded,
          shortcut: true,
        ),
      ),
    ),
    ExampleScenario(
      name: _searchScenario,
      scene: (context) => _scene(
        context,
        title: _contactsTitle,
        line: _contactsLine,
        field: _field(leftIcon: true, value: _three),
      ),
    ),
    ExampleScenario(
      name: _checkingScenario,
      scene: (context) => _scene(
        context,
        title: _checkingTitle,
        line: _checkingLine,
        field: _field(loading: true, value: _three),
      ),
    ),
    ExampleScenario(
      name: _requiredScenario,
      scene: (context) => _scene(
        context,
        title: _requiredTitle,
        line: _requiredLine,
        field: _field(required: true, error: _errorText),
      ),
    ),
    ExampleScenario(
      name: _readOnlyScenario,
      scene: (context) => _scene(
        context,
        title: _reviewTitle,
        line: _reviewLine,
        field: _field(readOnly: true, value: _three),
      ),
    ),
    ExampleScenario(
      name: _disabledScenario,
      scene: (context) => _scene(
        context,
        title: _settingsTitle,
        line: _settingsLine,
        field: _field(disabled: true, value: _three),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
