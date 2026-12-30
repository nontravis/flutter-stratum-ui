import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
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
import '../kit/docs/usage_stand_ins.dart' show isOpen;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'caret_knobs.dart';

part 'caret.stories.g.dart';
part 'caret.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCaret(
  direction: isOpen ? StratumCaretDirection.up : StratumCaretDirection.down,
  size: WidgetSize.small,
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=56236-100390',
  ),
  usage: _$usage,
  dos: [
    'Put it on a control that opens a dropdown, select menu, or disclosure.',
    'Turn it with direction when the control opens or closes.',
  ],
  donts: [
    'Use it to move between pages or steps; use an arrow or chevron icon.',
    'Use it as decoration on an element that does not expand.',
  ],
  accessibility: [
    'The caret stays out of the semantics tree; the owning control '
        'announces expanded or collapsed.',
    'Start and end point by the reading direction, so the caret mirrors '
        'under right to left.',
  ],
);

const meta = Meta(StratumCaret.new, argsType: CaretKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Caret',
  path: CatalogSection.utility.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
CaretKnobsArgs _knobs() => CaretKnobsArgs(
  customSize: presetKnob('customSize', caretCustomSizePresets),
  customStyle: presetKnob('customStyle', _customStyles),
  metrics: presetKnob('metrics', _metricsPresets),
);

final _metricsPresets = <Preset<StratumCaretMetrics>>[
  const Preset.none(),
  Preset(
    'Narrow side',
    (context) => StratumCaretMetrics.of(WidgetSize.large).copyWith(side: 12),
  ),
];

final _customStyles = <Preset<StratumCaretStyle>>[
  const Preset.none(),
  Preset(
    'Filled box',
    (context) => StratumCaretStyle(
      backgroundColor: context.theme.color.background.color.gray,
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
      margin: EdgeInsets.all(context.theme.space.sm),
    ),
  ),
  Preset(
    'Outlined box',
    (context) => StratumCaretStyle(
      border: Border.all(color: context.theme.color.border.color.gray),
      borderRadius: BorderRadius.circular(context.theme.radius.lg),
      margin: EdgeInsets.all(context.theme.space.sm),
    ),
  ),
];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CaretKnobsArgs _fixedKnobs() => CaretKnobsArgs.fixed(
  customSize: caretCustomSizePresets.first,
  customStyle: _customStyles.first,
  metrics: _metricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCaret _frameChild(BuildContext context, CaretKnobsArgs args) =>
    const StratumCaret();

/// The Variants grid in the order of the Figma page (node 56236:100390):
/// glyph columns Regular, Light, Fill; direction rows Down, Right, Up, Left.
const _glyphOrder = [
  StratumCaretGlyph.regular,
  StratumCaretGlyph.light,
  StratumCaretGlyph.fill,
];
const _directionOrder = [
  StratumCaretDirection.down,
  StratumCaretDirection.end,
  StratumCaretDirection.up,
  StratumCaretDirection.start,
];

/// Every glyph x direction x size, each enabled then disabled.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final glyph in _glyphOrder)
      for (final direction in _directionOrder)
        VariantSection(
          title: '${glyph.name} ${direction.name}',
          cells: [
            for (final size in WidgetSize.values) ...[
              VariantCell(
                caption: size.name,
                child: StratumCaret(
                  style: glyph,
                  direction: direction,
                  size: size,
                ),
              ),
              VariantCell(
                caption: '${size.name} disabled',
                child: StratumCaret(
                  style: glyph,
                  direction: direction,
                  size: size,
                  disabled: true,
                ),
              ),
            ],
          ],
        ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumCaret(
    style: args.style,
    direction: args.direction,
    size: args.size,
    customSize: args.customSize.build(context),
    color: args.color,
    customColor: args.customColor,
    themeMode: args.themeMode,
    disabled: args.disabled,
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _turnCaret = SampleText(th: 'หมุนลูกศร', en: 'Turn the caret');
const _enabledState = SampleText(th: 'ใช้งานได้', en: 'Enabled');
const _enabledCue = SampleText(
  th: 'ลูกศรเข้มเต็มที่',
  en: 'glyph at full strength',
);
const _disabledState = SampleText(th: 'ปิดใช้งาน', en: 'Disabled');
const _disabledCue = SampleText(th: 'ลูกศรจาง', en: 'faded glyph');

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => const StratumCaret(),
    motionTrigger: MotionTrigger(
      label: _turnCaret,
      build: (context, triggered) => StratumCaret(
        direction: triggered
            ? StratumCaretDirection.up
            : StratumCaretDirection.down,
      ),
    ),
    states: [
      AccessibilityState(
        name: _enabledState,
        cue: _enabledCue,
        build: (_) => const StratumCaret(),
      ),
      AccessibilityState(
        name: _disabledState,
        cue: _disabledCue,
        build: (_) => const StratumCaret(disabled: true),
      ),
    ],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _bankScenario = 'Banking: choose the account to pay from';
const _shopScenario = 'E-commerce: expand delivery details at checkout';
const _newsScenario = 'News: show more replies under a comment';

const _payTitle = SampleText(th: 'จ่ายบิลค่าไฟ', en: 'Pay electricity bill');
const _payAmount = SampleText(th: '฿1,250', en: '฿1,250');
const _payFrom = SampleText(th: 'จ่ายจาก', en: 'Pay from');
const _account = SampleText(
  th: 'บัญชีออมทรัพย์ •• 4821',
  en: 'Savings account •• 4821',
);
const _balance = SampleText(th: 'คงเหลือ ฿12,450', en: 'Balance ฿12,450');

const _checkoutTitle = SampleText(th: 'สรุปคำสั่งซื้อ', en: 'Order summary');
const _orderTotal = SampleText(th: 'รวม ฿1,890', en: 'Total ฿1,890');
const _deliveryHeader = SampleText(
  th: 'รายละเอียดการจัดส่ง',
  en: 'Delivery details',
);
const _deliveryLines = [
  SampleText(th: 'ส่งถึง คุณสมศรี ใจดี', en: 'Deliver to Somsri Jaidee'),
  SampleText(th: 'ภายใน 2 วันทำการ', en: 'Within 2 working days'),
];

const _commentAuthor = SampleText(th: 'คุณสมชาย', en: 'Somchai');
const _commentBody = SampleText(
  th: 'ข่าวนี้น่าสนใจมาก หวังว่าจะมีการแก้ไขเร็ว ๆ นี้',
  en: 'This story matters a lot. I hope it gets fixed soon.',
);
const _showReplies = SampleText(
  th: 'ดูการตอบกลับ 4 รายการ',
  en: 'Show 4 replies',
);
const _hideReplies = SampleText(th: 'ซ่อนการตอบกลับ', en: 'Hide replies');
const _replies = [
  SampleText(th: 'ขอบคุณที่แบ่งปันครับ', en: 'Thanks for sharing.'),
  SampleText(th: 'เห็นด้วยเลย', en: 'Agreed.'),
  SampleText(th: 'หวังว่าจะเร็ว ๆ นี้', en: 'Hope it is soon.'),
  SampleText(th: 'ติดตามอยู่เหมือนกัน', en: 'Following this too.'),
];

/// A header row that opens [body] below it and turns its caret.
class _Expandable extends StatefulWidget {
  const _Expandable({required this.header, required this.body});

  /// The header's label, given whether the section is open.
  final String Function(BuildContext context, bool isOpen) header;
  final List<Widget> Function(BuildContext context) body;

  @override
  State<_Expandable> createState() => _ExpandableState();
}

class _ExpandableState extends State<_Expandable> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final space = context.theme.space;
    return ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: space.sm,
      children: [
        StratumInkWell(
          onTap: () => setState(() => _isOpen = !_isOpen),
          semantics: SemanticsProperties(
            button: true,
            expanded: _isOpen,
            label: widget.header(context, _isOpen),
          ),
          child: ExcludeSemantics(
            child: RowLayout(
              gap: space.sm,
              children: [
                Flexible(child: Text(widget.header(context, _isOpen))),
                StratumCaret(
                  size: WidgetSize.small,
                  direction: _isOpen
                      ? StratumCaretDirection.up
                      : StratumCaretDirection.down,
                ),
              ],
            ),
          ),
        ),
        if (_isOpen) ...widget.body(context),
      ],
    );
  }
}

Widget _bankScene(BuildContext context) {
  final space = context.theme.space;
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(space.md)),
    children: [
      Text(_payTitle.of(context)),
      Text(_payAmount.of(context)),
      Text(_payFrom.of(context)),
      StratumInkWell(
        onTap: reportCallback(context, 'onTap'),
        semantics: SemanticsProperties(
          button: true,
          label: _account.of(context),
        ),
        child: ExcludeSemantics(
          child: RowLayout(
            gap: space.sm,
            children: [
              const Icon(PhosphorIconsRegular.bank),
              Flexible(
                child: ColumnLayout(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_account.of(context)),
                    Text(_balance.of(context)),
                  ],
                ),
              ),
              const StratumCaret(size: WidgetSize.small),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget _shopScene(BuildContext context) {
  final space = context.theme.space;
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: space.md,
    style: WidgetStyle(padding: EdgeInsets.all(space.md)),
    children: [
      Text(_checkoutTitle.of(context)),
      Text(_orderTotal.of(context)),
      _Expandable(
        header: (context, isOpen) => _deliveryHeader.of(context),
        body: (context) => [
          for (final line in _deliveryLines) Text(line.of(context)),
        ],
      ),
    ],
  );
}

Widget _newsScene(BuildContext context) {
  final space = context.theme.space;
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(space.md)),
    children: [
      Text(_commentAuthor.of(context)),
      Text(_commentBody.of(context)),
      _Expandable(
        header: (context, isOpen) =>
            (isOpen ? _hideReplies : _showReplies).of(context),
        body: (context) => [
          for (final reply in _replies) Text(reply.of(context)),
        ],
      ),
    ],
  );
}

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _shopScenario, scene: _shopScene),
    ExampleScenario(name: _newsScenario, scene: _newsScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
