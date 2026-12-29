import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_controller.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/scene_scale.dart';
import '../kit/slot_preset.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'unsaved_changes_guard_knobs.dart';

part 'unsaved_changes_guard.stories.g.dart';
part 'unsaved_changes_guard.stories.usage.g.dart';

@UsageExample.setup()
Widget _example() {
  // Keep these in your page's State, and dispose of the controller there.
  final changes = UnsavedChangesController();
  var savedName = '';
  var name = savedName;
  return UnsavedChangesGuard(
    controller: changes,
    child: ColumnLayout(
      children: [
        StratumTextInput(
          label: 'Name',
          onChanged: (text) {
            name = text;
            changes.hasUnsavedChanges = name != savedName;
          },
        ),
        StratumButton(
          label: 'Save',
          onPressed: () {
            savedName = name;
            changes.hasUnsavedChanges = false;
          },
        ),
      ],
    ),
  );
}

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Wrap the form or editor page. On each edit and after each save, set '
        'hasUnsavedChanges to whether the values differ from the last saved '
        'ones, so a value typed back is no change.',
    'Keep the UnsavedChangesController in the page State, and dispose of it.',
  ],
  donts: [
    'Use it on a page that saves as the user types.',
    'Use it to confirm an action on the page; use an alert modal.',
  ],
  accessibility: [
    'The guard draws nothing, so the page reads as without it.',
    'The alert reads as an alert dialog; focus starts on Stay and returns to '
        'where it was after Stay.',
    'On the web, while a story on this page holds unsaved changes, the browser '
        'asks before the tab closes or reloads, as it does in your app.',
    'The alert opens on the root navigator, so in this catalog it covers the '
        'whole window, not the story alone. It takes the toolbar theme, not '
        'the toolbar text size.',
  ],
);

const meta = Meta(
  UnsavedChangesGuard.new,
  argsType: UnsavedChangesGuardKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Unsaved changes guard',
  path: CatalogSection.feedback.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _replacedTitle = SampleText(
  th: 'ทิ้งการแก้ไขโปรไฟล์ไหม',
  en: 'Discard your profile edits?',
);
const _replacedDescription = SampleText(
  th: 'สิ่งที่พิมพ์ไว้ยังไม่ถูกบันทึก',
  en: 'What you typed is not saved yet.',
);
const _replacedLeave = SampleText(th: 'ทิ้ง', en: 'Discard');
const _replacedStay = SampleText(th: 'แก้ต่อ', en: 'Keep editing');

const _formTitle = SampleText(th: 'แก้ไขโปรไฟล์', en: 'Edit profile');
const _nameLabel = SampleText(th: 'ชื่อที่แสดง', en: 'Display name');
const _back = SampleText(th: 'ย้อนกลับ', en: 'Back');
const _save = SampleText(th: 'บันทึก', en: 'Save');
const _unsaved = SampleText(
  th: 'มีการแก้ไขที่ยังไม่บันทึก',
  en: 'Unsaved changes',
);
const _saved = SampleText(th: 'ไม่มีอะไรค้างบันทึก', en: 'Nothing to save');
const _open = SampleText(th: 'เปิดแบบฟอร์ม', en: 'Open the form');
const _close = SampleText(th: 'ปิด', en: 'Close');
const _tryPage = SampleText(
  th: 'พิมพ์ในช่องใดก็ได้ แล้วกดย้อนกลับ',
  en: 'Type in a field, then press Back.',
);
const _tryModal = SampleText(
  th: 'พิมพ์ในช่องใดก็ได้ แล้วกดปิด',
  en: 'Type in a field, then press Close.',
);
const _tryOpen = SampleText(
  th: 'เปิดตัวแก้ไข พิมพ์ในช่องใดก็ได้ แล้วกดปิด',
  en: 'Open the editor, type in a field, then press Close.',
);

const _transferTitle = SampleText(th: 'โอนเงิน', en: 'Transfer money');
const _recipient = SampleText(th: 'เลขบัญชีผู้รับ', en: 'Recipient account');
const _amount = SampleText(th: 'จำนวนเงิน (บาท)', en: 'Amount (THB)');
const _transferLeaveTitle = SampleText(
  th: 'ยกเลิกการโอนนี้ไหม',
  en: 'Cancel this transfer?',
);
const _transferLeaveBody = SampleText(
  th: 'เลขบัญชีและจำนวนเงินที่กรอกจะหายไป',
  en: 'The account and amount you entered will be lost.',
);

const _bookingTitle = SampleText(
  th: 'ข้อมูลผู้โดยสาร',
  en: 'Passenger details',
);
const _passenger = SampleText(
  th: 'ชื่อตามหนังสือเดินทาง',
  en: 'Name as in passport',
);
const _passport = SampleText(th: 'เลขหนังสือเดินทาง', en: 'Passport number');

const _editorTitle = SampleText(th: 'โปรไฟล์พนักงาน', en: 'Employee profile');
const _jobTitle = SampleText(th: 'ตำแหน่งงาน', en: 'Job title');
const _editProfile = SampleText(th: 'แก้ไขโปรไฟล์', en: 'Edit profile');

/// The sample texts of one form page.
final class _FormTexts {
  const _FormTexts(this.title, this.fields);

  final SampleText title;
  final List<SampleText> fields;
}

const _profileTexts = _FormTexts(_formTitle, [_nameLabel]);
const _transferTexts = _FormTexts(_transferTitle, [_recipient, _amount]);
const _bookingTexts = _FormTexts(_bookingTitle, [_passenger, _passport]);
const _editorTexts = _FormTexts(_editorTitle, [_nameLabel, _jobTitle]);

/// The texts of the alert; null reads the built-in one.
final class _AlertTexts {
  const _AlertTexts({
    this.title,
    this.description,
    this.leaveLabel,
    this.stayLabel,
  });

  final String? title;
  final String? description;
  final String? leaveLabel;
  final String? stayLabel;
}

/// The controller of the page widget the stories build and then draw inside
/// their own form page, which owns the controller it uses.
final _idleChanges = UnsavedChangesController();

/// A guarded form: fields that are unsaved while one differs from its saved
/// text, a way out, and Save.
class _GuardedForm extends StatefulWidget {
  const _GuardedForm({
    required this.texts,
    this.alert = const _AlertTexts(),
    this.extra,
    this.modal = false,
  });

  final _FormTexts texts;
  final _AlertTexts alert;

  /// The `child` knob's slot, drawn under the fields.
  final Widget? extra;

  /// Whether the form is the body of a modal, which draws a Close button;
  /// else the form draws a Back button.
  final bool modal;

  @override
  State<_GuardedForm> createState() => _GuardedFormState();
}

class _GuardedFormState extends State<_GuardedForm> {
  final _changes = UnsavedChangesController();

  /// The text of each field typed in so far; a field not in it is empty.
  final Map<SampleText, String> _texts = {};
  Map<SampleText, String> _savedTexts = const {};

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  void _type(SampleText field, String text) {
    _texts[field] = text;
    _changes.hasUnsavedChanges = _texts.entries.any(
      (typed) => typed.value != (_savedTexts[typed.key] ?? ''),
    );
  }

  void _saveTexts() {
    _savedTexts = {..._texts};
    _changes.hasUnsavedChanges = false;
  }

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
    controller: _changes,
    title: widget.alert.title,
    description: widget.alert.description,
    leaveLabel: widget.alert.leaveLabel,
    stayLabel: widget.alert.stayLabel,
    child: widget.modal
        ? ModalLayout(
            top: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.theme.space.md),
              child: Text(widget.texts.title.of(context)),
            ),
            body: Padding(
              padding: EdgeInsets.all(context.theme.space.md),
              child: _fields(context),
            ),
          )
        : Material(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.theme.space.md),
              child: _fields(context),
            ),
          ),
  );

  Widget _fields(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    children: [
      Text((widget.modal ? _tryModal : _tryPage).of(context)),
      if (!widget.modal) ...[
        StratumButton(
          label: _back.of(context),
          style: StratumButtonStyle.outline,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        Text(widget.texts.title.of(context)),
      ],
      for (final field in widget.texts.fields)
        StratumTextInput(
          label: field.of(context),
          onChanged: (text) => _type(field, text),
        ),
      ?widget.extra,
      ListenableBuilder(
        listenable: _changes,
        builder: (context, _) =>
            Text((_changes.hasUnsavedChanges ? _unsaved : _saved).of(context)),
      ),
      StratumButton(label: _save.of(context), onPressed: _saveTexts),
      if (widget.modal)
        StratumButton(
          label: _close.of(context),
          style: StratumButtonStyle.outline,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
    ],
  );
}

/// The page a [_Demo] shows, read by its routes so a new knob value reaches
/// the page already open.
class _DemoPage extends InheritedWidget {
  const _DemoPage({required this.page, required super.child});

  final WidgetBuilder page;

  static WidgetBuilder of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DemoPage>()!.page;

  @override
  bool updateShouldNotify(_DemoPage oldWidget) => page != oldWidget.page;
}

/// A navigator of its own, so a way out leaves the form and stays in the
/// story: a home page with one button, and [page] open over it at the start.
class _Demo extends StatelessWidget {
  const _Demo({required this.page, this.height = 420});

  final WidgetBuilder page;
  final double height;

  @override
  Widget build(BuildContext context) => fixedBox(
    height: height * sceneTextScale(context),
    child: _DemoPage(
      page: page,
      child: HeroControllerScope.none(
        child: Navigator(
          onGenerateInitialRoutes: (_, _) => [_home(), _form()],
          onGenerateRoute: (_) => _home(),
        ),
      ),
    ),
  );

  static MaterialPageRoute<void> _form() => MaterialPageRoute<void>(
    builder: (context) => Builder(builder: _DemoPage.of(context)),
  );

  static MaterialPageRoute<void> _home() => MaterialPageRoute<void>(
    builder: (context) => Material(
      child: Center(
        child: StratumButton(
          label: _open.of(context),
          onPressed: () => Navigator.of(context).push(_form()),
        ),
      ),
    ),
  );
}

_Demo _demo({_AlertTexts alert = const _AlertTexts(), Widget? extra}) => _Demo(
  page: (context) =>
      _GuardedForm(texts: _profileTexts, alert: alert, extra: extra),
);

const _textPresets = <(String, SampleText)>[
  ('title', _replacedTitle),
  ('description', _replacedDescription),
  ('leaveLabel', _replacedLeave),
  ('stayLabel', _replacedStay),
];

/// The built-in text, or the replaced one, for each alert param.
final Map<String, List<Preset<String>>> _presets = {
  for (final (name, text) in _textPresets)
    name: [
      const Preset.none(),
      Preset('Replaced', (context) => text.of(context)),
    ],
};

/// A fresh set of knobs: one per constructor param, in constructor order.
UnsavedChangesGuardKnobsArgs _knobs() => UnsavedChangesGuardKnobsArgs(
  title: presetKnob('title', _presets['title']!),
  description: presetKnob('description', _presets['description']!),
  leaveLabel: presetKnob('leaveLabel', _presets['leaveLabel']!),
  stayLabel: presetKnob('stayLabel', _presets['stayLabel']!),
  child: EnumArg<SlotPreset>(
    SlotPreset.none,
    name: 'child',
    values: SlotPreset.values,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
UnsavedChangesGuardKnobsArgs _fixedKnobs() =>
    UnsavedChangesGuardKnobsArgs.fixed(
      title: const Preset.none(),
      description: const Preset.none(),
      leaveLabel: const Preset.none(),
      stayLabel: const Preset.none(),
    );

/// The page widget Widgetbook's builder must return; each story draws its own
/// layout through `setup`, which drops this child.
UnsavedChangesGuard _frameChild(
  BuildContext context,
  UnsavedChangesGuardKnobsArgs args,
) => UnsavedChangesGuard(
  controller: _idleChanges,
  child: const SizedBox.shrink(),
);

final $Playground = _Story(
  args: _knobs(),
  builder: _frameChild,
  setup: (context, child, args) => playgroundSetup(
    context,
    _demo(
      alert: _AlertTexts(
        title: args.title.build(context),
        description: args.description.build(context),
        leaveLabel: args.leaveLabel.build(context),
        stayLabel: args.stayLabel.build(context),
      ),
      extra: slotFor(context, args.child, name: 'child'),
    ),
    args,
  ),
);

/// The width of one form of the Variants story, in px.
const _variantWidth = 320.0;

/// The height of one form of the Variants story at the default text size.
const _variantHeight = 360.0;

Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'alert texts',
        cells: [
          VariantCell(
            caption: 'built-in texts',
            child: fixedBox(
              width: _variantWidth,
              height: _variantHeight * sceneTextScale(context),
              child: _demo(),
            ),
          ),
          VariantCell(
            caption: 'replaced texts',
            child: fixedBox(
              width: _variantWidth,
              height: _variantHeight * sceneTextScale(context),
              child: _demo(
                alert: _AlertTexts(
                  title: _replacedTitle.of(context),
                  description: _replacedDescription.of(context),
                  leaveLabel: _replacedLeave.of(context),
                  stayLabel: _replacedStay.of(context),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: (_) => _demo()),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _bankScenario = 'Banking: leave a transfer half filled';
const _travelScenario = 'Travel: leave a booking from a phone page';
const _hrScenario = 'HR: close a profile editor in a modal';

/// The width of the phone page of the Travel scene, in px.
const _phoneWidth = 320.0;

Widget _bankScene(BuildContext context) => _Demo(
  page: (context) => _GuardedForm(
    texts: _transferTexts,
    alert: _AlertTexts(
      title: _transferLeaveTitle.of(context),
      description: _transferLeaveBody.of(context),
    ),
  ),
);

Widget _travelScene(BuildContext context) => Center(
  child: fixedBox(
    width: _phoneWidth,
    height: 480 * sceneTextScale(context),
    child: _Demo(
      height: 480,
      page: (context) => const _GuardedForm(texts: _bookingTexts),
    ),
  ),
);

Widget _hrScene(BuildContext context) => fixedBox(
  height: 480 * sceneTextScale(context),
  child: HeroControllerScope.none(
    child: Navigator(
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (context) => Material(
          child: Center(
            child: ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              gap: context.theme.space.sm,
              style: WidgetStyle(
                padding: EdgeInsets.all(context.theme.space.md),
              ),
              children: [
                Text(_tryOpen.of(context), textAlign: TextAlign.center),
                StratumButton(
                  label: _editProfile.of(context),
                  onPressed: () => showAutoModal<void>(
                    context,
                    useRootNavigator: false,
                    builder: (_) =>
                        const _GuardedForm(texts: _editorTexts, modal: true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _bankScenario,
      scene: _bankScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _travelScenario,
      scene: _travelScene,
      needsWholeStage: true,
    ),
    ExampleScenario(name: _hrScenario, scene: _hrScene, needsWholeStage: true),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
