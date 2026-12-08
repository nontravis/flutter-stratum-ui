import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
// The library's own resolution of a null type, and the scope that carries a
// route's dismissOnDrag; neither is public API, and a copy here could drift.
// ignore: implementation_imports
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart'
    show ModalLayoutScope, resolveModalLayoutType;
// The route's own scrim, drawn behind the Playground's modal as an app shows
// it; not public API either.
// ignore: implementation_imports
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart'
    show Scrim;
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
import '../kit/slot_preset.dart';
import '../kit/story_set.dart';
import '../kit/style_presets.dart';
import '../shell/catalog_section.dart';
import 'layout_page.dart';
import 'modal_layout_knobs.dart';
import 'recipes.dart';

part 'modal_layout.stories.g.dart';
part 'modal_layout.stories.usage.g.dart';

@UsageExample.run()
void _example(BuildContext context) => showModalLayout(
  context,
  builder: (context) => ModalLayout(top: Text('Title'), body: Text('Message')),
  useRootNavigator: false,
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Show it through showModalLayout in an app; the Playground draws it in '
        'place so the toolbar window size reaches it.',
    'Leave type null so the window picks: a bottom sheet below the tablet '
        'window size, a modal at tablet and above.',
    'Pass scrollBody false for a body that scrolls itself, such as a list.',
    'Give a sheet shown with both dismissOnDrag and dismissOnTapOutside '
        'false its own closing action in the body: an iPhone has no back '
        'button and a sheet has no close button.',
    recipeWindowDo,
  ],
  donts: [
    'Expect a close button on a bottom or floating sheet; only the centered '
        'modal shows one, and in place with onClose null it shows none, since '
        'with no route there is nothing to close.',
    'Expect size to change a bottom sheet; it takes the window width.',
  ],
  accessibility: [
    'Tab visits the top, tab, and body slots, then the handle on a sheet or '
        'the close button on the centered modal; with dismissOnDrag off the '
        'handle is skipped.',
    'The close button reads as a button labeled by the built-in close '
        'label; by default a sheet closes by its handle, which reads as a '
        'button labeled by the built-in dismiss label.',
    'Esc and the back button still close the sheet with either switch off.',
    'Large text scrolls the body inside the sheet rather than clipping it.',
  ],
);

const meta = Meta(ModalLayout.new, argsType: ModalLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'ModalLayout',
  path: CatalogSection.layout.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The height the modal stories give the layout, since an inline modal
/// takes the height its parent gives it.
const _height = 480.0;

/// A fresh set of knobs: one per constructor param, in constructor order.
ModalLayoutKnobsArgs _knobs() => ModalLayoutKnobsArgs(
  borderRadius: presetKnob('borderRadius', _borderRadii),
  customStyle: presetKnob('customStyle', _customStyles),
);

final _borderRadii = <Preset<BorderRadiusGeometry>>[
  const Preset.none(),
  Preset(
    'radius.lg',
    (context) => BorderRadius.circular(context.theme.radius.lg),
  ),
];

final _customStyles = <Preset<ModalLayoutStyle>>[
  const Preset.none(),
  Preset('Card', (context) {
    final card = stylePreset('Card').build(context);
    return ModalLayoutStyle(top: card, tab: card, body: card);
  }),
];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ModalLayoutKnobsArgs _fixedKnobs() => ModalLayoutKnobsArgs.fixed(
  borderRadius: _borderRadii.first,
  customStyle: _customStyles.first,
);

/// The modal layout every frame story shows: a top, a tab, and a body slot.
const _sampleModal = ModalLayout(
  top: StratumSlot(name: 'top'),
  tab: StratumSlot(name: 'tab'),
  body: StratumSlot(name: 'body'),
);

/// [modal] on a bounded height, left aligned so it takes its own width.
Widget _frame(Widget modal) => Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(height: _height, child: modal),
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
ModalLayout _frameChild(BuildContext context, ModalLayoutKnobsArgs args) =>
    _sampleModal;

/// The sample modal in its frame, the layout every frame story shows.
Widget _sample(BuildContext context) => _frame(_sampleModal);

/// Where an app draws a modal layout of [type]: a modal in the middle of the
/// screen, a bottom sheet or floating sheet against its bottom edge.
Alignment _alignmentOf(ModalLayoutType type) => switch (type) {
  ModalLayoutType.modal => Alignment.center,
  ModalLayoutType.bottomSheet ||
  ModalLayoutType.floating => Alignment.bottomCenter,
};

/// [child] under a scope that takes the sheet's handle tap away, when the
/// knob asks for it and [type] is a sheet. A modal keeps no scope: with one,
/// its close button would show with `closable` false.
Widget _withoutHandleTap(
  Widget child,
  ModalLayoutKnobsArgs args,
  ModalLayoutType type,
) => args.dismissOnDrag || type == ModalLayoutType.modal
    ? child
    : Builder(
        builder: (context) => ModalLayoutScope(
          type: type,
          onDismiss: reportCallback(context, 'onClose'),
          dismissOnDrag: false,
          child: child,
        ),
      );

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) {
    final type = resolveModalLayoutType(args.type, context.windowSize);
    return StackLayout(
      fit: StackFit.expand,
      children: [
        Scrim(
          animation: kAlwaysCompleteAnimation,
          inverse: args.inverseBackground,
          dismissible: args.dismissOnTapOutside,
          onDismiss: () {},
        ),
        alignedPlaygroundSetup(
          context,
          _withoutHandleTap(child, args, type),
          args,
          _alignmentOf(type),
        ),
      ],
    );
  },
  builder: (context, args) => ModalLayout(
    top: slotFor(context, args.top, name: 'top'),
    tab: slotFor(context, args.tab, name: 'tab'),
    body: slotFor(context, args.body, name: 'body') ?? const SizedBox.shrink(),
    type: args.type,
    size: args.size,
    showClose: args.showClose,
    onClose: args.closable ? reportCallback(context, 'onClose') : null,
    borderRadius: args.borderRadius.build(context),
    safeArea: args.safeArea,
    fullHeight: args.fullHeight,
    scrollBody: args.scrollBody,
    customStyle: args.customStyle.build(context),
  ),
);

final $RecipeFormRow = _Story(
  name: StoryNames.recipes[0],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const FormRowRecipe()),
);

final $RecipeCard = _Story(
  name: StoryNames.recipes[1],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const CardRecipe()),
);

final $RecipeListItem = _Story(
  name: StoryNames.recipes[2],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const ListItemRecipe()),
);

final $RecipeToolbar = _Story(
  name: StoryNames.recipes[3],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const ToolbarRecipe()),
);

final $RecipePageWithDrawer = _Story(
  name: StoryNames.recipes[4],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => recipeFrame(const PageWithDrawerRecipe()),
);

/// The drag handle and the drag of a bottom or floating sheet.
const _sheetDrag = GestureAlternative(
  gesture: SampleText(th: 'ลากแผ่นขึ้นหรือลง', en: 'Drag the sheet up or down'),
  alternative: SampleText(
    th: 'แตะที่จับของแผ่นหรือแตะนอกแผ่น (เมื่อเปิดไว้ตามค่าเริ่มต้น) หรือกด Esc',
    en: 'tap the sheet handle or outside it (on by default), or press Esc',
  ),
);

const _openSheet = SampleText(th: 'เปิดแผ่นล่าง', en: 'Open the sheet');

/// The sample modal on a navigator of its own, so the sheet it opens draws
/// inside the stage; opens one bottom sheet each time [triggered] flips, and
/// none while a sheet is open.
class _SheetStage extends StatefulWidget {
  const _SheetStage({required this.triggered});

  final bool triggered;

  @override
  State<_SheetStage> createState() => _SheetStageState();
}

class _SheetStageState extends State<_SheetStage> {
  final _navigator = GlobalKey<NavigatorState>();
  var _sheetOpen = false;

  @override
  void didUpdateWidget(_SheetStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.triggered == widget.triggered || _sheetOpen) return;
    _sheetOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = _navigator.currentContext;
      if (!mounted || navigator == null) {
        _sheetOpen = false;
        return;
      }
      showModalLayout<void>(
        navigator,
        type: ModalLayoutType.bottomSheet,
        useRootNavigator: false,
        builder: (_) => _sampleModal,
      ).whenComplete(() => _sheetOpen = false);
    });
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: _navigator,
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => _sample(context),
    ),
  );
}

/// The Reduced motion trigger: a bottom sheet opens on each press.
final _sheetTrigger = MotionTrigger(
  label: _openSheet,
  build: (context, triggered) => _SheetStage(triggered: triggered),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _sample,
    motionTrigger: _sheetTrigger,
    gestureAlternatives: const [_sheetDrag],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _cartScenario = 'E-commerce: confirm removing an item from the cart';
const _rideScenario = 'Ride hailing: choose a ride type';
const _otpScenario = 'Banking: enter the one-time code';

const _removeTitle = SampleText(
  th: 'เอาสินค้าออกจากตะกร้า',
  en: 'Remove from basket',
);
const _productName = SampleText(
  th: 'เสื้อยืดผ้าฝ้ายสีครีม',
  en: 'Cream cotton T-shirt',
);
const _productPrice = SampleText(th: '฿590', en: '฿590');
const _removePart = 'remove button';
const _keepPart = 'keep button';

const _rideTitle = SampleText(th: 'เลือกประเภทรถ', en: 'Choose a ride');

/// One ride type of the ride scene: its name, fare, and arrival time.
class _Ride {
  const _Ride(this.name, this.fare, this.eta);

  final SampleText name;
  final SampleText fare;
  final SampleText eta;
}

const _rides = [
  _Ride(
    SampleText(th: 'ประหยัด', en: 'Economy'),
    SampleText(th: '฿120', en: '฿120'),
    SampleText(th: 'ถึงใน 4 นาที', en: '4 min away'),
  ),
  _Ride(
    SampleText(th: 'พรีเมียม', en: 'Premium'),
    SampleText(th: '฿210', en: '฿210'),
    SampleText(th: 'ถึงใน 6 นาที', en: '6 min away'),
  ),
  _Ride(
    SampleText(th: 'รถตู้', en: 'Van'),
    SampleText(th: '฿340', en: '฿340'),
    SampleText(th: 'ถึงใน 9 นาที', en: '9 min away'),
  ),
];

const _otpTitle = SampleText(th: 'กรอกรหัสยืนยัน', en: 'Enter the code');
const _otpPhone = SampleText(
  th: 'ส่งรหัสไปที่ 08x-xxx-4521',
  en: 'Code sent to 08x-xxx-4521',
);
const _otpResend = SampleText(
  th: 'ส่งรหัสอีกครั้งใน 00:45',
  en: 'Resend the code in 00:45',
);
const _otpFieldPart = 'code field';

Widget _cartScene(BuildContext context) => _frame(
  ModalLayout(
    top: Builder(builder: (context) => Text(_removeTitle.of(context))),
    body: Builder(
      builder: (context) => ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: [
          RowLayout(
            gap: context.theme.space.sm,
            children: [
              const Icon(StratumIcons.shoppingCart),
              Flexible(child: Text(_productName.of(context))),
            ],
          ),
          Text(_productPrice.of(context)),
          const StratumSlot(name: _removePart),
          const StratumSlot(name: _keepPart),
        ],
      ),
    ),
    showClose: false,
  ),
);

Widget _rideScene(BuildContext context) => _frame(
  ModalLayout(
    top: Builder(builder: (context) => Text(_rideTitle.of(context))),
    body: Builder(
      builder: (context) => ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: [
          for (final ride in _rides)
            StratumInkWell(
              onTap: reportCallback(context, 'onTap'),
              child: RowLayout(
                gap: context.theme.space.sm,
                style: WidgetStyle(
                  padding: EdgeInsets.all(context.theme.space.sm),
                ),
                children: [
                  const Icon(StratumIcons.car),
                  Flexible(
                    flex: 2,
                    child: ColumnLayout(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(ride.name.of(context)),
                        Text(ride.eta.of(context)),
                      ],
                    ),
                  ),
                  Flexible(
                    child: Text(
                      ride.fare.of(context),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
    showClose: false,
  ),
);

Widget _otpScene(BuildContext context) => _frame(
  ModalLayout(
    top: Builder(builder: (context) => Text(_otpTitle.of(context))),
    body: Builder(
      builder: (context) => ColumnLayout(
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.sm,
        children: [
          Text(_otpPhone.of(context)),
          const StratumSlot(name: _otpFieldPart),
          Text(_otpResend.of(context)),
        ],
      ),
    ),
    showClose: false,
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _cartScenario, scene: _cartScene),
    ExampleScenario(name: _rideScenario, scene: _rideScene),
    ExampleScenario(name: _otpScenario, scene: _otpScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
