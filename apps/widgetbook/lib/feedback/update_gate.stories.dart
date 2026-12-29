import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/feedback/update_gate/update_checker.dart';
import 'package:flutter_stratum_ui/src/components/feedback/update_gate/update_gate.dart';
import 'package:flutter_stratum_ui/src/components/feedback/update_gate/update_gate_state.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart'
    show
        MyForceUpdateScreen,
        MyHomePage,
        MyMaintenanceScreen,
        MyUpdateChecker,
        MyUpdateDialog;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/scene_scale.dart';
import '../kit/slot_preset.dart';
import '../kit/story_set.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'update_gate_knobs.dart';

part 'update_gate.stories.g.dart';
part 'update_gate.stories.usage.g.dart';

/// The `builder` param's signature, which the package does not typedef; it
/// exists only here (RL from main: never in the package).
typedef UpdateGateBuilder = Widget Function(BuildContext, UpdateGateState);

/// The slot names the gate's stand-in screens carry.
const _forceUpdateScreen = 'force update screen';
const _maintenanceScreen = 'maintenance screen';
const _updateDialog = 'update dialog';
const _appSlot = 'app';

@UsageExample.setup()
Widget _example() => MaterialApp(
  builder: (context, child) => StratumUpdateGate(
    checker: MyUpdateChecker(),
    builder: (context, gate) => switch (gate) {
      UpdateGateRequired() => MyForceUpdateScreen(),
      UpdateGateMaintenance(:final retry) => MyMaintenanceScreen(
        onRetry: retry,
      ),
      UpdateGateAvailable(:final dismiss) => MyUpdateDialog(onLater: dismiss),
    },
    child: child!,
  ),
  home: MyHomePage(),
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Place it in `MaterialApp.builder`, around the navigator, so it covers '
        'every route.',
    'Give the checker its own time limit; the gate sets none.',
  ],
  donts: [
    'Build the screens inside the gate; the app owns them and passes them '
        'through builder.',
    'Lock the app on a failed check; the gate shows the child instead.',
  ],
  accessibility: [
    'The gate draws nothing; each app screen carries its own semantics.',
    'A screen change is announced and focus moves into the screen, staying '
        'inside on Tab.',
    'The dialog maps Esc and the Android back button to dismiss.',
  ],
);

/// An [UpdateChecker] whose every ask answers [status].
final class _StaticChecker implements UpdateChecker {
  const _StaticChecker(this.status);

  final UpdateStatus status;

  @override
  Future<UpdateStatus> check() async => status;
}

/// One checker preset per [UpdateStatus] value.
final _checkers = <RequiredPreset<UpdateChecker>>[
  for (final status in UpdateStatus.values)
    RequiredPreset(status.name, (context) => _StaticChecker(status)),
];

/// The app's own screens, stood in as slots: the content a caller passes in, so
/// a slot stands in.
Widget _slotScreens(BuildContext context, UpdateGateState gate) {
  final status = switch (gate) {
    UpdateGateRequired() => UpdateStatus.required,
    UpdateGateMaintenance() => UpdateStatus.maintenance,
    UpdateGateAvailable() => UpdateStatus.available,
  };
  return StratumSlot(name: updateGateStatusSlots[status]!);
}

final _builders = <RequiredPreset<UpdateGateBuilder>>[
  RequiredPreset('Slots', (context) => _slotScreens),
];

const meta = Meta(StratumUpdateGate.new, argsType: UpdateGateKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Update gate',
  path: CatalogSection.feedback.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The gate's child navigator: one page that shows the `child` knob's slot,
/// so the app the gate covers stands in too.
Navigator _app(SlotPreset child) => Navigator(
  onGenerateRoute: (settings) => PageRouteBuilder<void>(
    pageBuilder: (context, _, _) => Material(
      child: Center(
        child:
            slotFor(context, child, name: _appSlot, text: SampleTexts.label) ??
            const SizedBox.shrink(),
      ),
    ),
  ),
);

/// The whole gate, checker, builder, and child slot preset as passed.
StratumUpdateGate _gateOf(
  UpdateChecker checker,
  UpdateGateBuilder builder,
  SlotPreset child,
) => StratumUpdateGate(checker: checker, builder: builder, child: _app(child));

/// A fresh set of knobs: one per constructor param, in constructor order.
UpdateGateKnobsArgs _knobs() => UpdateGateKnobsArgs(
  checker: requiredPresetKnob('checker', _checkers),
  builder: requiredPresetKnob('builder', _builders),
  child: EnumArg<SlotPreset>(
    SlotPreset.slot,
    name: 'child',
    values: SlotPreset.values,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
UpdateGateKnobsArgs _fixedKnobs() => UpdateGateKnobsArgs.fixed(
  checker: _checkers.first,
  builder: _builders.first,
  child: SlotPreset.slot,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumUpdateGate _frameChild(BuildContext context, UpdateGateKnobsArgs args) =>
    _gateOf(
      _checkers.first.valueOf(context),
      _builders.first.valueOf(context),
      args.child,
    );

/// [gate] in a box of fixed height: the gate fills the space its parent
/// gives it.
Widget _boxed(Widget gate) => fixedBox(height: 240, child: gate);

/// The width of one gate of the Variants story, in px.
const _variantWidth = 280.0;

/// One frame per [UpdateStatus], each labelled by its status name.
Widget _variantsGrid() => Builder(
  builder: (context) => VariantsGrid(
    sections: [
      VariantSection(
        title: 'status',
        cells: [
          for (final preset in _checkers)
            VariantCell(
              caption: preset.name,
              child: fixedBox(
                width: _variantWidth,
                height: 240,
                child: _gateOf(
                  preset.valueOf(context),
                  _builders.first.valueOf(context),
                  SlotPreset.slot,
                ),
              ),
            ),
        ],
      ),
    ],
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: (context, args) => _gateOf(
    args.checker.valueOf(context),
    args.builder.valueOf(context),
    args.child,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

/// The gate in a box, answering with [status].
Widget _gateIn(BuildContext context, UpdateStatus status) => _boxed(
  _gateOf(
    _StaticChecker(status),
    _builders.first.valueOf(context),
    SlotPreset.slot,
  ),
);

/// The stand-in slot the gate shows for each status.
const updateGateStatusSlots = {
  UpdateStatus.upToDate: _appSlot,
  UpdateStatus.available: _updateDialog,
  UpdateStatus.required: _forceUpdateScreen,
  UpdateStatus.maintenance: _maintenanceScreen,
};

/// The text each status's screen carries in place of an icon or color: the
/// label of the stand-in slot the gate shows.
final updateGateStatusCues = {
  for (final MapEntry(:key, :value) in updateGateStatusSlots.entries)
    key: SampleText(th: 'ป้ายสล็อต $value', en: 'The label of the $value slot'),
};

/// The name the High contrast scenario prints over each status.
const updateGateStatusNames = {
  UpdateStatus.upToDate: SampleText(th: 'เป็นเวอร์ชันล่าสุด', en: 'Up to date'),
  UpdateStatus.available: SampleText(
    th: 'มีเวอร์ชันใหม่',
    en: 'Update available',
  ),
  UpdateStatus.required: SampleText(th: 'ต้องอัปเดต', en: 'Update required'),
  UpdateStatus.maintenance: SampleText(
    th: 'ปิดปรับปรุง',
    en: 'Under maintenance',
  ),
};

/// One state per [UpdateStatus], each the gate with its screen in a box.
final _statusStates = [
  for (final status in UpdateStatus.values)
    AccessibilityState(
      name: updateGateStatusNames[status]!,
      cue: updateGateStatusCues[status]!,
      build: (context) => _gateIn(context, status),
    ),
];

/// The gate the Accessibility scenarios measure: a blocking maintenance
/// screen, which the gate draws in its own focus scope and route semantics,
/// with a title and a retry action, so Tab and a screen reader reach a real
/// control inside the gate.
Widget _blockingGate(BuildContext context) => _boxed(
  _gateOf(
    const _StaticChecker(UpdateStatus.maintenance),
    _blockingScreen,
    SlotPreset.slot,
  ),
);

/// The blocking screen: a centered title and retry action that scroll when
/// large text outgrows the gate's frame.
Widget _blockingScreen(BuildContext context, UpdateGateState gate) {
  final UpdateGateMaintenance(:retry) = gate as UpdateGateMaintenance;
  return LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: Center(
          child: ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            gap: context.theme.space.md,
            children: [
              Text(_maintenanceTitle.of(context), textAlign: TextAlign.center),
              _action(context, _retryPart, _retry, retry),
            ],
          ),
        ),
      ),
    ),
  );
}

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _blockingGate,
    states: _statusStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _bankScenario = 'Banking: security update required before sign-in';
const _rideScenario = 'Ride hailing: service paused for maintenance';
const _foodScenario = 'Food delivery: new version offered on launch';

/// The height of the phone-sized box each Example scene draws at the default
/// text size; the gate fills the height its parent gives it.
const double _sceneHeight = 480;

const _bankName = SampleText(th: 'ธนาคารใจดี', en: 'Jaidee Bank');
const _signInHint = SampleText(
  th: 'เข้าสู่ระบบด้วย PIN 6 หลัก',
  en: 'Sign in with your 6-digit PIN',
);
const _requiredTitle = SampleText(
  th: 'ต้องอัปเดตความปลอดภัยก่อนเข้าสู่ระบบ',
  en: 'A security update is required before sign-in',
);
const _requiredMessage = SampleText(
  th: 'อัปเดตเป็นเวอร์ชัน 3.2 เพื่อใช้งานบัญชีของคุณต่อ',
  en: 'Update to version 3.2 to keep using your account',
);
const _updateNow = SampleText(th: 'อัปเดตตอนนี้', en: 'Update now');
const _updatePart = 'update button';

const _rideAppName = SampleText(th: 'เรียกรถด่วน', en: 'Quick Ride');
const _pickup = SampleText(
  th: 'รับที่ สยามสแควร์ ซอย 3',
  en: 'Pickup at Siam Square Soi 3',
);
const _maintenanceTitle = SampleText(
  th: 'ระบบเรียกรถพักปรับปรุง',
  en: 'Ride booking is paused for maintenance',
);
const _maintenanceMessage = SampleText(
  th: 'กลับมาให้บริการอีกครั้งประมาณ 16:00',
  en: 'Back in service around 16:00',
);
const _retry = SampleText(th: 'ลองอีกครั้ง', en: 'Retry');
const _retryPart = 'retry button';
const _mapPart = 'pickup map';

const _restaurantsTitle = SampleText(
  th: 'ร้านอาหารใกล้คุณ',
  en: 'Restaurants near you',
);
const _restaurants = [
  SampleText(th: 'ข้าวมันไก่ป้าแดง ฿60', en: 'Pa Daeng Chicken Rice ฿60'),
  SampleText(th: 'ก๋วยเตี๋ยวเรือลุงชัย ฿45', en: 'Uncle Chai Boat Noodles ฿45'),
  SampleText(th: 'ส้มตำครกใหญ่ ฿80', en: 'Big Mortar Papaya Salad ฿80'),
];
const _availableTitle = SampleText(
  th: 'มีเวอร์ชันใหม่ให้ใช้งาน',
  en: 'A new version is available',
);
const _availableMessage = SampleText(
  th: 'สั่งอาหารได้เร็วขึ้นและมีโปรโมชันใหม่',
  en: 'Order faster and see new promotions',
);
const _later = SampleText(th: 'ไว้ทีหลัง', en: 'Later');
const _laterPart = 'later button';

/// The gate of an Example scene: [checker] answers, [builder] draws the app's
/// own screens, and [app] is the app the gate covers.
StratumUpdateGate _sceneGate(
  UpdateChecker checker,
  UpdateGateBuilder builder,
  Widget app,
) => StratumUpdateGate(
  checker: checker,
  builder: builder,
  child: Navigator(
    onGenerateRoute: (settings) =>
        PageRouteBuilder<void>(pageBuilder: (context, _, _) => app),
  ),
);

/// A phone-sized box for a scene, taller as the text grows: the gate fills
/// the height its parent gives it.
Widget _sceneBox(BuildContext context, Widget gate) =>
    fixedBox(height: _sceneHeight * sceneTextScale(context), child: gate);

/// An app screen of padded [children], top to bottom.
Widget _appScreen(BuildContext context, List<Widget> children) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: children,
);

/// The button the gate screen needs, with no built component yet: a slot
/// named [part] that calls [onTap] and reads as a button labelled [label];
/// the ink well keeps the platform's minimum tap target.
Widget _action(
  BuildContext context,
  String part,
  SampleText label,
  VoidCallback onTap,
) => StratumInkWell(
  onTap: onTap,
  semantics: SemanticsProperties(button: true, label: label.of(context)),
  child: ExcludeSemantics(child: StratumSlot(name: part)),
);

/// A gate screen: the app's [header] on top, then a notice of [icon],
/// [title], and [message] with one [action], centered and scrolling when it
/// outgrows the room under the header.
Widget _noticeScreen(
  BuildContext context, {
  required List<Widget> header,
  required IconData icon,
  required SampleText title,
  required SampleText message,
  required Widget action,
}) => ColumnLayout(
  children: [
    _appScreen(context, header),
    Expanded(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Center(
              child: ColumnLayout(
                mainAxisSize: MainAxisSize.min,
                gap: context.theme.space.md,
                style: WidgetStyle(
                  padding: EdgeInsets.all(context.theme.space.lg),
                ),
                children: [
                  Icon(icon),
                  Text(title.of(context), textAlign: TextAlign.center),
                  Text(message.of(context), textAlign: TextAlign.center),
                  action,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ],
);

Widget _bankScene(BuildContext context) => _sceneBox(
  context,
  _sceneGate(
    _checkers[UpdateStatus.required.index].valueOf(context),
    (context, gate) => _noticeScreen(
      context,
      header: [Text(_bankName.of(context)), Text(_signInHint.of(context))],
      icon: PhosphorIconsRegular.shield,
      title: _requiredTitle,
      message: _requiredMessage,
      action: _action(
        context,
        _updatePart,
        _updateNow,
        reportCallback(context, 'onUpdate'),
      ),
    ),
    const SizedBox.shrink(),
  ),
);

Widget _rideScene(BuildContext context) => _sceneBox(
  context,
  _sceneGate(_checkers[UpdateStatus.maintenance.index].valueOf(context), (
    context,
    gate,
  ) {
    final UpdateGateMaintenance(:retry) = gate as UpdateGateMaintenance;
    return _noticeScreen(
      context,
      header: [
        Text(_rideAppName.of(context)),
        Text(_pickup.of(context)),
        const StratumSlot(name: _mapPart, height: 96),
      ],
      icon: PhosphorIconsRegular.wrench,
      title: _maintenanceTitle,
      message: _maintenanceMessage,
      action: _action(context, _retryPart, _retry, retry),
    );
  }, const SizedBox.shrink()),
);

Widget _foodScene(BuildContext context) => _sceneBox(
  context,
  _sceneGate(
    _checkers[UpdateStatus.available.index].valueOf(context),
    (context, gate) {
      final UpdateGateAvailable(:dismiss) = gate as UpdateGateAvailable;
      final theme = context.theme;
      final scrim = theme.color.background.defaults.normalInverse;
      return ContainerLayout(
        style: WidgetStyle(
          backgroundColor: scrim.withValues(
            alpha: scrim.a * theme.data.opacity.scrim,
          ),
        ),
        child: Center(
          child: ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsets.all(theme.space.md),
              backgroundColor: theme.color.background.defaults.surface,
              borderRadius: BorderRadius.circular(theme.radius.lg),
            ),
            child: ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              gap: theme.space.sm,
              children: [
                Text(_availableTitle.of(context)),
                Text(_availableMessage.of(context)),
                _action(context, _laterPart, _later, dismiss),
              ],
            ),
          ),
        ),
      );
    },
    Builder(
      builder: (context) => _appScreen(context, [
        Text(_restaurantsTitle.of(context)),
        for (final restaurant in _restaurants) Text(restaurant.of(context)),
      ]),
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
      name: _rideScenario,
      scene: _rideScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _foodScenario,
      scene: _foodScene,
      needsWholeStage: true,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
