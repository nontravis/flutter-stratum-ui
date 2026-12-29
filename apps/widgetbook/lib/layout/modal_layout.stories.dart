import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
// The route's own scrim, drawn behind the Playground's modal as an app shows
// it; not public API either.
import 'package:flutter_stratum_ui/src/components/common/layout/scrim.dart'
    show Scrim;
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../display/image_knobs.dart' show samplePicturePath;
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
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'modal_layout_knobs.dart';

part 'modal_layout.stories.g.dart';
part 'modal_layout.stories.usage.g.dart';

@UsageExample.run()
void _example(BuildContext context) => showAutoModal(
  context,
  builder: (context) => ModalLayout(top: Text('Title'), body: Text('Message')),
  useRootNavigator: false,
);

const _docs = CatalogDocs(
  figma: null,
  usage: _$usage,
  dos: [
    'Show it through showAutoModal in an app, or through showSheetModal, '
        'showFloatModal, or showCenterModal for one fixed look; the Playground '
        'also draws it in place so the toolbar window size reaches it, and its '
        'Show modal button opens the real route with the same knobs.',
    'Call showAutoModal so the window picks: a modal at the tablet window size '
        'and above, below it a floating sheet when the screen corners are 32 px '
        'round or more, else a bottom sheet; leave the Playground style null to '
        'try it.',
    'Pass scrollBody false for a body that scrolls itself, such as a list.',
    'Pass showIndicatorSpace false, with no top slot, for a photo that starts '
        'at the top edge of a sheet, under its handle.',
    'Give a sheet shown with both dismissOnDrag and dismissOnTapOutside '
        'false its own closing action in the body: an iPhone has no back '
        'button and a sheet has no close button.',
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

final _customStyles = <Preset<ModalLayoutCustomStyle>>[
  const Preset.none(),
  Preset('Card', (context) {
    final card = stylePreset('Card').build(context);
    return ModalLayoutCustomStyle(top: card, tab: card, body: card);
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

/// Where an app draws a modal layout of [style]: a modal in the middle of the
/// screen, a bottom sheet or floating sheet against its bottom edge.
Alignment _alignmentOf(ModalLayoutStyle style) => switch (style) {
  ModalLayoutStyle.modal => Alignment.center,
  ModalLayoutStyle.bottomSheet ||
  ModalLayoutStyle.float => Alignment.bottomCenter,
};

/// [child] under a scope that takes the sheet's handle tap away, when the
/// knob asks for it and [style] is a sheet. A modal keeps no scope: with one,
/// its close button would show with `closable` false.
Widget _withoutHandleTap(
  Widget child,
  ModalLayoutKnobsArgs args,
  ModalLayoutStyle style,
) => args.dismissOnDrag || style == ModalLayoutStyle.modal
    ? child
    : Builder(
        builder: (context) => ModalLayoutScope(
          style: style,
          onDismiss: reportCallback(context, 'onClose'),
          dismissOnDrag: false,
          child: child,
        ),
      );

/// The modal layout the Playground builds from [args]: drawn inline with
/// [onClose], or shown by the route, which closes itself when [onClose] is
/// null; [showClose] says whether the centered modal shows its close button.
ModalLayout _playgroundModal(
  BuildContext context,
  ModalLayoutKnobsArgs args, {
  required VoidCallback? onClose,
  required bool showClose,
}) => ModalLayout(
  top: slotFor(context, args.top, name: 'top'),
  tab: slotFor(context, args.tab, name: 'tab'),
  body: slotFor(context, args.body, name: 'body') ?? const SizedBox.shrink(),
  style: args.style,
  size: args.size,
  showClose: showClose,
  showIndicatorSpace: args.showIndicatorSpace,
  onClose: onClose,
  borderRadius: args.borderRadius.build(context),
  safeArea: args.safeArea,
  reachesTop: args.reachesTop,
  scrollBody: args.scrollBody,
  customStyle: args.customStyle.build(context),
);

const _showModal = SampleText(th: 'แสดงโมดัล', en: 'Show modal');

/// The inline preview over its scrim, placed where an app draws a layout of
/// the resolved style.
Widget _playgroundPreview(
  BuildContext context,
  Widget child,
  ModalLayoutKnobsArgs args,
) {
  final style = resolveModalLayoutStyle(
    args.style,
    context.windowSize,
    screen: context.deviceWindow.radius,
  );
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
        _withoutHandleTap(child, args, style),
        args,
        _alignmentOf(style),
        keepsOutsideRoom: false,
      ),
    ],
  );
}

/// Opens the real route through the show function of the look the style knob
/// picks; null lets the window size pick.
Future<void> _showPlayground(BuildContext stage, ModalLayoutKnobsArgs args) {
  Widget builder(BuildContext route) => _playgroundModal(
    route,
    args,
    onClose: null,
    // The route closes itself, so the closable knob decides whether its
    // close button shows.
    showClose: args.showClose && args.closable,
  );
  return switch (args.style) {
    null => showAutoModal<void>(
      stage,
      useRootNavigator: false,
      showBackground: true,
      inverseBackground: args.inverseBackground,
      dismissOnDrag: args.dismissOnDrag,
      dismissOnTapOutside: args.dismissOnTapOutside,
      builder: builder,
    ),
    ModalLayoutStyle.bottomSheet => showSheetModal<void>(
      stage,
      useRootNavigator: false,
      showBackground: true,
      inverseBackground: args.inverseBackground,
      dismissOnDrag: args.dismissOnDrag,
      dismissOnTapOutside: args.dismissOnTapOutside,
      builder: builder,
    ),
    ModalLayoutStyle.float => showFloatModal<void>(
      stage,
      useRootNavigator: false,
      showBackground: true,
      inverseBackground: args.inverseBackground,
      dismissOnDrag: args.dismissOnDrag,
      dismissOnTapOutside: args.dismissOnTapOutside,
      builder: builder,
    ),
    ModalLayoutStyle.modal => showCenterModal<void>(
      stage,
      useRootNavigator: false,
      showBackground: true,
      inverseBackground: args.inverseBackground,
      dismissOnTapOutside: args.dismissOnTapOutside,
      builder: builder,
    ),
  };
}

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => _RouteStage<void>(
    open: (stage) => _showPlayground(stage, args),
    // The preview's scrim blocks the semantics of every sibling painted
    // before it, so the column runs upward: the preview comes first in
    // paint order and the button, drawn at the top, stays readable.
    screen: (stageContext, open, _) => ColumnLayout(
      verticalDirection: VerticalDirection.up,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _playgroundPreview(context, child, args)),
        Padding(
          padding: EdgeInsets.all(context.theme.space.sm),
          child: _button(stageContext, _showModal, open),
        ),
      ],
    ),
  ),
  builder: (context, args) => _playgroundModal(
    context,
    args,
    onClose: args.closable ? reportCallback(context, 'onClose') : null,
    showClose: args.showClose,
  ),
);

/// One [_frame]d modal layout of [style] with the sample slots.
Widget _variantFrame(ModalLayoutStyle style) => _frame(
  ModalLayout(
    style: style,
    top: const StratumSlot(name: 'top'),
    tab: const StratumSlot(name: 'tab'),
    body: const StratumSlot(name: 'body'),
  ),
);

/// The three layout styles side by side, one cell each.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'style',
      cells: [
        for (final style in [
          ModalLayoutStyle.modal,
          ModalLayoutStyle.bottomSheet,
          ModalLayoutStyle.float,
        ])
          VariantCell(caption: style.name, child: _variantFrame(style)),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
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
      showSheetModal<void>(
        navigator,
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

/// What a route shown by a [_RouteStage] returned: [value] is null when the
/// route was dismissed.
class _StageResult<T> {
  const _StageResult(this.value);

  final T? value;
}

/// Builds the app screen of a [_RouteStage]: [open] shows the route, and
/// [result] is null until a route has closed.
typedef _StageScreenBuilder<T> = Widget Function(
  BuildContext context,
  VoidCallback open,
  _StageResult<T>? result,
);

/// An app screen on a navigator of its own, so the route [open] shows draws
/// inside the stage instead of over the catalog; shows one route at a time
/// and hands its result back to the screen.
class _RouteStage<T> extends StatefulWidget {
  const _RouteStage({required this.screen, required this.open});

  final _StageScreenBuilder<T> screen;

  /// Shows the route; its context sits inside the stage's navigator.
  final Future<T?> Function(BuildContext stageContext) open;

  @override
  State<_RouteStage<T>> createState() => _RouteStageState<T>();
}

class _RouteStageState<T> extends State<_RouteStage<T>>
    with WidgetsBindingObserver {
  final _result = ValueNotifier<_StageResult<T>?>(null);
  final _navigator = GlobalKey<NavigatorState>();
  var _routeOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _result.dispose();
    super.dispose();
  }

  void _open(BuildContext stageContext) {
    if (_routeOpen) return;
    _routeOpen = true;
    final Future<T?> route;
    try {
      route = widget.open(stageContext);
    } catch (_) {
      _routeOpen = false;
      rethrow;
    }
    route
        .then((value) {
          if (mounted) _result.value = _StageResult(value);
        })
        .whenComplete(() => _routeOpen = false);
  }

  /// Pops the stage's open route; false when none is open, so the back goes
  /// on to the catalog.
  ///
  /// The catalog's own navigators never see the stage's routes, so a system
  /// back reaches the stage through the binding, after the catalog's
  /// navigators decline it.
  @override
  Future<bool> didPopRoute() async {
    final navigator = _navigator.currentState;
    if (navigator == null || !navigator.canPop()) return false;
    return navigator.maybePop();
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: _navigator,
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => ListenableBuilder(
        listenable: _result,
        builder: (context, _) =>
            widget.screen(context, () => _open(context), _result.value),
      ),
    ),
  );
}

const _nothingChosen = SampleText(th: 'ยังไม่ได้เลือก', en: 'Nothing chosen');

/// The line under an app screen's button: nothing before a route has closed,
/// [_nothingChosen] after a dismissal, else what [describe] says of the value.
Widget _resultLine<T>(
  BuildContext context,
  _StageResult<T>? result,
  String Function(T value) describe,
) {
  final value = result?.value;
  return Semantics(
    liveRegion: true,
    child: result == null
        ? const SizedBox.shrink()
        : Text(value == null ? _nothingChosen.of(context) : describe(value)),
  );
}

/// A tap target labeled [label].
Widget _button(BuildContext context, SampleText label, VoidCallback onTap) =>
    StratumInkWell(
      semantics: const SemanticsProperties(button: true),
      onTap: onTap,
      child: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsets.all(context.theme.space.sm),
          backgroundColor: context.theme.color.background.color.gray,
          borderRadius: BorderRadius.circular(context.theme.radius.lg),
        ),
        child: Text(label.of(context)),
      ),
    );

/// The plain app screen every Example scene starts from: [children], then the
/// button that calls [open], then [result].
Widget _appScreen(
  BuildContext context, {
  required List<Widget> children,
  required SampleText openLabel,
  required VoidCallback open,
  required Widget result,
}) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(
    padding: EdgeInsets.all(context.theme.space.md),
    backgroundColor: context.theme.color.background.defaults.normal,
  ),
  children: [...children, _button(context, openLabel, open), result],
);

const _basketOpen = SampleText(th: 'เอาสินค้าออก', en: 'Remove the item');
const _basketRemoved = SampleText(th: 'เอาออกแล้ว', en: 'Removed');
const _basketKept = SampleText(th: 'เก็บไว้ในตะกร้า', en: 'Kept in the basket');
const _removeAction = SampleText(th: 'เอาออก', en: 'Remove');
const _keepAction = SampleText(th: 'เก็บไว้', en: 'Keep');

Widget _cartScene(BuildContext context) => _frame(
  _RouteStage<bool>(
    open: (stage) => showCenterModal<bool>(
      stage,
      useRootNavigator: false,
      builder: _cartLayout,
    ),
    screen: (context, open, result) => _appScreen(
      context,
      children: [_cartItem(context)],
      openLabel: _basketOpen,
      open: open,
      result: _resultLine<bool>(
        context,
        result,
        (removed) => (removed ? _basketRemoved : _basketKept).of(context),
      ),
    ),
  ),
);

Widget _cartItem(BuildContext context) => RowLayout(
  gap: context.theme.space.sm,
  children: [
    const Icon(PhosphorIconsRegular.shoppingCart),
    Flexible(child: Text(_productName.of(context))),
  ],
);

Widget _cartLayout(BuildContext context) => ModalLayout(
  top: Builder(builder: (context) => Text(_removeTitle.of(context))),
  body: Builder(
    builder: (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      children: [
        _cartItem(context),
        Text(_productPrice.of(context)),
        _button(context, _removeAction, () => Navigator.pop(context, true)),
        _button(context, _keepAction, () => Navigator.pop(context, false)),
      ],
    ),
  ),
  showClose: false,
);

const _rideDestination = SampleText(
  th: 'ไปศูนย์การค้ากลางเมือง',
  en: 'To the city mall',
);
const _rideOpen = SampleText(th: 'เรียกรถ', en: 'Book a ride');
const _rideChosen = SampleText(th: 'คุณเลือก', en: 'You chose');

Widget _rideScene(BuildContext context) => _frame(
  _RouteStage<_Ride>(
    open: (stage) => showSheetModal<_Ride>(
      stage,
      useRootNavigator: false,
      builder: _rideLayout,
    ),
    screen: (context, open, result) => _appScreen(
      context,
      children: [Text(_rideDestination.of(context))],
      openLabel: _rideOpen,
      open: open,
      result: _resultLine<_Ride>(
        context,
        result,
        (ride) => '${_rideChosen.of(context)} ${ride.name.of(context)}',
      ),
    ),
  ),
);

Widget _rideLayout(BuildContext context) => ModalLayout(
  top: Builder(builder: (context) => Text(_rideTitle.of(context))),
  body: Builder(
    builder: (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      children: [
        for (final ride in _rides)
          StratumInkWell(
            onTap: () => Navigator.pop(context, ride),
            child: RowLayout(
              gap: context.theme.space.sm,
              style: WidgetStyle(
                padding: EdgeInsets.all(context.theme.space.sm),
              ),
              children: [
                const Icon(PhosphorIconsRegular.car),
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
                  child: Text(ride.fare.of(context), textAlign: TextAlign.end),
                ),
              ],
            ),
          ),
      ],
    ),
  ),
  showClose: false,
);

const _otpScreenTitle = SampleText(
  th: 'ยืนยันตัวตนก่อนโอนเงิน',
  en: 'Verify it is you before the transfer',
);
const _otpOpen = SampleText(th: 'ขอรหัสยืนยัน', en: 'Get a code');
const _otpConfirm = SampleText(th: 'ยืนยันรหัส', en: 'Confirm the code');
const _otpConfirmed = SampleText(th: 'ยืนยันรหัสแล้ว', en: 'Code confirmed');
const _otpCode = '482913';

Widget _otpScene(BuildContext context) => _frame(
  _RouteStage<String>(
    open: (stage) => showFloatModal<String>(
      stage,
      useRootNavigator: false,
      builder: _otpLayout,
    ),
    screen: (context, open, result) => _appScreen(
      context,
      children: [Text(_otpScreenTitle.of(context))],
      openLabel: _otpOpen,
      open: open,
      result: _resultLine<String>(
        context,
        result,
        (code) => '${_otpConfirmed.of(context)} $code',
      ),
    ),
  ),
);

Widget _otpLayout(BuildContext context) => ModalLayout(
  top: Builder(builder: (context) => Text(_otpTitle.of(context))),
  body: Builder(
    builder: (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      children: [
        Text(_otpPhone.of(context)),
        const StratumSlot(name: _otpFieldPart),
        Text(_otpResend.of(context)),
        _button(context, _otpConfirm, () => Navigator.pop(context, _otpCode)),
      ],
    ),
  ),
  showClose: false,
);

const _photoScenario = 'Travel: a photo at the top of the sheet';

const _tripTitle = SampleText(
  th: 'ทริปสุดสัปดาห์ริมทะเล',
  en: 'A weekend by the sea',
);
const _tripBody = SampleText(
  th: 'สองคืนพร้อมอาหารเช้า เริ่มต้น ฿3,900',
  en: 'Two nights with breakfast, from ฿3,900.',
);
const _tripOpen = SampleText(th: 'ดูทริป', en: 'See the trip');
const _tripPhoto = SampleText(th: 'ชายหาดยามเย็น', en: 'Beach at dusk');

Widget _photoScene(BuildContext context) => _frame(
  _RouteStage<void>(
    open: (stage) => showSheetModal<void>(
      stage,
      useRootNavigator: false,
      builder: _photoLayout,
    ),
    screen: (context, open, _) => _appScreen(
      context,
      children: [Text(_tripTitle.of(context))],
      openLabel: _tripOpen,
      open: open,
      result: const SizedBox.shrink(),
    ),
  ),
);

/// With no top slot and no indicator space, the photo is the sheet's first
/// thing, and the handle lies over it.
Widget _photoLayout(BuildContext context) => ModalLayout(
  showIndicatorSpace: false,
  showClose: false,
  body: Builder(
    builder: (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StratumImage(
          image: const AssetImage(samplePicturePath),
          semanticLabel: _tripPhoto.of(context),
          ratio: StratumMediaRatio.r16x9,
          // The sheet rounds its own corners; the text side stays square.
          customStyle: const StratumMediaStyle(borderRadius: BorderRadius.zero),
        ),
        ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsets.all(context.theme.space.modalSpace),
          ),
          child: Text(_tripBody.of(context)),
        ),
      ],
    ),
  ),
);

const _cornersScenario = 'Wallet: statement rows reach every sheet corner';

/// The screen corner radii the device frames offer, in px.
const _screenRadii = [0.0, 32.0, 46.0, 55.0, 62.0];

/// The phone the corners scene draws its sheet in.
const _phoneSize = Size(360, 400);

const _styleLabel = SampleText(th: 'รูปแบบ', en: 'Style');
const _radiusLabel = SampleText(th: 'มุมหน้าจอ', en: 'Screen corner');
const _directionLabel = SampleText(th: 'ทิศทางข้อความ', en: 'Text direction');
const _autoType = SampleText(th: 'อัตโนมัติ', en: 'Auto');
const _bottomSheetStyle = SampleText(th: 'แผ่นล่าง', en: 'Bottom sheet');
const _floatStyle = SampleText(th: 'แผ่นลอย', en: 'Floating');
const _ltrDirection = SampleText(th: 'ซ้ายไปขวา', en: 'Left to right');
const _rtlDirection = SampleText(th: 'ขวาไปซ้าย', en: 'Right to left');
const _statementTitle = SampleText(th: 'รายการเดินบัญชี', en: 'Statement');

/// The styles the style control cycles through; null lets the window pick.
const _cornerStyles = <ModalLayoutStyle?>[
  null,
  ModalLayoutStyle.bottomSheet,
  ModalLayoutStyle.float,
];

SampleText _styleName(ModalLayoutStyle? style) => switch (style) {
  null => _autoType,
  ModalLayoutStyle.bottomSheet => _bottomSheetStyle,
  ModalLayoutStyle.float => _floatStyle,
  ModalLayoutStyle.modal => throw ArgumentError.value(style),
};

/// The next of [values] after [current], wrapping to the first.
T _next<T>(List<T> values, T current) =>
    values[(values.indexOf(current) + 1) % values.length];

Widget _cornersScene(BuildContext context) => _frame(const _CornersScene());

/// The sheet in a round-cornered phone with three controls that cycle its
/// style, the screen corner radius, and the text direction.
class _CornersScene extends StatefulWidget {
  const _CornersScene();

  @override
  State<_CornersScene> createState() => _CornersSceneState();
}

class _CornersSceneState extends State<_CornersScene> {
  ModalLayoutStyle? _style;
  var _radius = 46.0;
  var _direction = TextDirection.ltr;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.xs,
    children: [
      Wrap(
        spacing: context.theme.space.xs,
        runSpacing: context.theme.space.xs,
        children: [
          _control(
            context,
            '${_styleLabel.of(context)}: ${_styleName(_style).of(context)}',
            () => setState(() => _style = _next(_cornerStyles, _style)),
          ),
          _control(
            context,
            '${_radiusLabel.of(context)}: ${_radius.round()}',
            () => setState(() => _radius = _next(_screenRadii, _radius)),
          ),
          _control(
            context,
            '${_directionLabel.of(context)}: '
            '${(_direction == TextDirection.ltr ? _ltrDirection : _rtlDirection).of(context)}',
            () => setState(
              () => _direction = _direction == TextDirection.ltr
                  ? TextDirection.rtl
                  : TextDirection.ltr,
            ),
          ),
        ],
      ),
      Expanded(child: _phone(context)),
    ],
  );

  /// The phone, at most [_phoneSize], with its own window metrics
  /// so the style the window picks does not follow the toolbar.
  Widget _phone(BuildContext context) {
    final corners = BorderRadius.circular(_radius);
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _phoneSize.width,
          maxHeight: _phoneSize.height,
        ),
        // The phone takes the size the stage leaves it, so the window
        // metrics below match what is drawn.
        child: LayoutBuilder(
          builder: (context, constraints) => SizedBox.fromSize(
            size: constraints.biggest,
            child: Directionality(
              textDirection: _direction,
              child: ClipRRect(
                borderRadius: corners,
                child: MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(size: constraints.biggest)
                      .applyDisplayCornerRadii(corners),
                  child: WindowSizeScope(
                    child: ColoredBox(
                      color: context.theme.color.background.defaults.normal,
                      child: Builder(builder: _sheet),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheet(BuildContext context) {
    final style = resolveModalLayoutStyle(
      _style,
      context.windowSize,
      screen: context.deviceWindow.radius,
    );
    return Align(
      alignment: _alignmentOf(style),
      child: ModalLayout(
        style: _style,
        showClose: false,
        top: _row(context, _statementTitle.of(context), 0),
        body: ColumnLayout(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          gap: 2,
          children: [
            for (var i = 1; i <= 14; i++)
              _row(context, '${_statementTitle.of(context)} $i', i),
          ],
        ),
        customStyle: const ModalLayoutCustomStyle(
          surface: WidgetStyle(padding: EdgeInsets.zero),
          top: WidgetStyle(padding: EdgeInsets.zero),
          body: WidgetStyle(padding: EdgeInsets.zero),
        ),
      ),
    );
  }

  /// A filled row that takes taps, so its hover, press, and focus show the
  /// bend.
  Widget _row(BuildContext context, String text, int index) => StratumInkWell(
    semantics: const SemanticsProperties(button: true),
    onTap: () {},
    child: ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsets.all(context.theme.space.md),
        backgroundColor: context.theme.color.background.color.gray,
      ),
      child: Text(text),
    ),
  );
}

/// A control that cycles one choice, drawn as a button labeled [label].
Widget _control(BuildContext context, String label, VoidCallback onTap) =>
    StratumInkWell(
      semantics: const SemanticsProperties(button: true),
      onTap: onTap,
      child: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsets.all(context.theme.space.xs),
          backgroundColor: context.theme.color.background.color.gray,
          borderRadius: BorderRadius.circular(context.theme.radius.lg),
        ),
        child: Text(label),
      ),
    );

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _cartScenario,
      scene: _cartScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _rideScenario,
      scene: _rideScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _otpScenario,
      scene: _otpScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _photoScenario,
      scene: _photoScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _cornersScenario,
      scene: _cornersScene,
      needsWholeStage: true,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
