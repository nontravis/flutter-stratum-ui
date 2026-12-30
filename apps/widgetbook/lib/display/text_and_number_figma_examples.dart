import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/address_text/stratum_address_text_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/address_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/figma_variant.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';

/// The width of the content column of the Figma Doc frame's examples.
const _docContentWidth = 376.0;

/// The Figma sample amount of every variant that shows digits.
const _variantValue = 10000;

/// What the Figma `state` property of a variant says.
enum _State {
  normal('NORMAL'),
  noData('NO_DATA'),
  loading('LOADING');

  const _State(this.figmaName);

  final String figmaName;
}

/// One variant of the Figma `NumberText` set.
class _Variant {
  const _Variant(
    this.size,
    this.color,
    this.nodeId,
    this.width, {
    this.state = _State.normal,
    this.isHidden = false,
    this.isMono = false,
  });

  final FontSize size;
  final StratumNumberTextColor color;
  final String nodeId;

  /// The variant's frame width.
  final double width;

  final _State state;
  final bool isHidden;
  final bool isMono;

  String get caption =>
      '📐 size=${size.value.toInt()}, '
      '🌈 color=${color.name.toUpperCase()}, '
      '🚦 state=${state.figmaName}, '
      '👁️ hidden=${isHidden ? 'True' : 'False'}, '
      '🔘 mono=${isMono ? 'True' : 'False'} · $nodeId';

  /// Whether the number needs a sign that the Figma frame does not draw, as a
  /// positive or negative color is never the only cue.
  bool get needsSign =>
      !isHidden &&
      (color == StratumNumberTextColor.positive ||
          color == StratumNumberTextColor.negative);

  /// The number of the variant.
  Widget number() {
    final value = switch (color) {
      _ when state == _State.noData => null,
      StratumNumberTextColor.negative => -_variantValue,
      _ => _variantValue,
    };
    return StratumNumberText(
      value,
      signDisplay: needsSign
          ? StratumNumberSignDisplay.always
          : StratumNumberSignDisplay.negativeOnly,
      fontSize: size,
      textColor: color,
      prefix: '฿',
      isHidden: isHidden,
      isMono: isMono,
      loading: state == _State.loading,
    );
  }

  /// The cell of the variant at its frame width; one that carries a sign hugs
  /// instead, since the sign would shrink the digits to fit that width.
  VariantCell cell() => VariantCell(
    caption: caption,
    child: needsSign
        ? RowLayout(scroll: const Scroll(), children: [number()])
        : FigmaFrame(width: width, child: number()),
  );
}

const _variants = <_Variant>[
  _Variant(FontSize.s56, StratumNumberTextColor.primary, '40002796:61251', 262),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.primary,
    '40002796:61258',
    95,
    isHidden: true,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.secondary,
    '40002796:61263',
    262,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.tertiary,
    '40002796:61270',
    262,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.positive,
    '40002796:61277',
    262,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.negative,
    '40002796:61287',
    262,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.primary,
    '40002796:61297',
    47,
    state: _State.noData,
  ),
  _Variant(FontSize.s48, StratumNumberTextColor.primary, '40002796:61299', 235),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.primary,
    '40002796:61306',
    84,
    isHidden: true,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.secondary,
    '40002796:61311',
    235,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.tertiary,
    '40002796:61318',
    235,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.positive,
    '40002796:61325',
    235,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.negative,
    '40002796:61335',
    235,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.primary,
    '40002796:61345',
    41,
    state: _State.noData,
  ),
  _Variant(FontSize.s36, StratumNumberTextColor.primary, '40002796:61347', 163),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.primary,
    '40002796:61354',
    63,
    isHidden: true,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.secondary,
    '40002796:61359',
    163,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.tertiary,
    '40002796:61366',
    163,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.positive,
    '40002796:61373',
    163,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.negative,
    '40002796:61383',
    163,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.primary,
    '40002796:61393',
    31,
    state: _State.noData,
  ),
  _Variant(FontSize.s24, StratumNumberTextColor.primary, '40002796:61395', 118),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.primary,
    '40002796:61402',
    45,
    isHidden: true,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.secondary,
    '40002796:61407',
    118,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.tertiary,
    '40002796:61414',
    118,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.positive,
    '40002796:61421',
    118,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.negative,
    '40002796:61431',
    118,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.primary,
    '40002796:61441',
    21,
    state: _State.noData,
  ),
  _Variant(FontSize.s18, StratumNumberTextColor.primary, '40002796:61443', 94),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.primary,
    '40002796:61450',
    35,
    isHidden: true,
  ),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.secondary,
    '40002796:61455',
    94,
  ),
  _Variant(FontSize.s18, StratumNumberTextColor.tertiary, '40002796:61462', 94),
  _Variant(FontSize.s18, StratumNumberTextColor.positive, '40002796:61469', 94),
  _Variant(FontSize.s18, StratumNumberTextColor.negative, '40002796:61479', 94),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.primary,
    '40002796:61489',
    16,
    state: _State.noData,
  ),
  _Variant(FontSize.s16, StratumNumberTextColor.primary, '40002796:61491', 82),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.primary,
    '40002796:61498',
    32,
    isHidden: true,
  ),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.secondary,
    '40002796:61503',
    82,
  ),
  _Variant(FontSize.s16, StratumNumberTextColor.tertiary, '40002796:61510', 82),
  _Variant(FontSize.s16, StratumNumberTextColor.positive, '40002796:61517', 82),
  _Variant(FontSize.s16, StratumNumberTextColor.negative, '40002796:61527', 82),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.primary,
    '40002796:61537',
    14,
    state: _State.noData,
  ),
  _Variant(FontSize.s14, StratumNumberTextColor.primary, '40002796:61539', 75),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.primary,
    '40002796:61546',
    29,
    isHidden: true,
  ),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.secondary,
    '40002796:61551',
    75,
  ),
  _Variant(FontSize.s14, StratumNumberTextColor.tertiary, '40002796:61558', 75),
  _Variant(FontSize.s14, StratumNumberTextColor.positive, '40002796:61565', 75),
  _Variant(FontSize.s14, StratumNumberTextColor.negative, '40002796:61575', 75),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.primary,
    '40002796:61585',
    12,
    state: _State.noData,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.primary,
    '40002796:61587',
    74,
    isMono: true,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.primary,
    '40002796:61594',
    37,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.secondary,
    '40002796:61599',
    74,
    isMono: true,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.tertiary,
    '40002796:61606',
    74,
    isMono: true,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.positive,
    '40002796:61613',
    74,
    isMono: true,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.negative,
    '40002796:61623',
    74,
    isMono: true,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.primary,
    '40002796:61633',
    11,
    state: _State.noData,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.primary,
    '40002796:61635',
    60,
    isMono: true,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.primary,
    '40002796:61642',
    30,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.secondary,
    '40002796:61647',
    60,
    isMono: true,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.tertiary,
    '40002796:61654',
    60,
    isMono: true,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.positive,
    '40002796:61661',
    60,
    isMono: true,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.negative,
    '40002796:61671',
    60,
    isMono: true,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.primary,
    '40002796:61681',
    9,
    state: _State.noData,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.primary,
    '40002796:62447',
    262,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.primary,
    '40002796:62450',
    235,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.primary,
    '40002796:62453',
    163,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.primary,
    '40002796:62456',
    118,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.primary,
    '40002796:62459',
    94,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.primary,
    '40002796:62462',
    82,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.primary,
    '40002796:62465',
    75,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.primary,
    '40002796:62468',
    74,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.primary,
    '40002796:62471',
    60,
    state: _State.loading,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.primary,
    '40002796:67904',
    282,
    isMono: true,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.primary,
    '40002796:67911',
    150,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.secondary,
    '40002796:67916',
    282,
    isMono: true,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.tertiary,
    '40002796:67923',
    282,
    isMono: true,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.positive,
    '40002796:67930',
    282,
    isMono: true,
  ),
  _Variant(
    FontSize.s56,
    StratumNumberTextColor.negative,
    '40002796:67940',
    282,
    isMono: true,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.primary,
    '40002796:67950',
    253,
    isMono: true,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.primary,
    '40002796:67957',
    131,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.secondary,
    '40002796:67962',
    253,
    isMono: true,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.tertiary,
    '40002796:67969',
    253,
    isMono: true,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.positive,
    '40002796:67976',
    253,
    isMono: true,
  ),
  _Variant(
    FontSize.s48,
    StratumNumberTextColor.negative,
    '40002796:67986',
    253,
    isMono: true,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.primary,
    '40002796:67996',
    174,
    isMono: true,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.primary,
    '40002796:68003',
    98,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.secondary,
    '40002796:68008',
    174,
    isMono: true,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.tertiary,
    '40002796:68015',
    174,
    isMono: true,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.positive,
    '40002796:68022',
    174,
    isMono: true,
  ),
  _Variant(
    FontSize.s36,
    StratumNumberTextColor.negative,
    '40002796:68032',
    174,
    isMono: true,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.primary,
    '40002796:68042',
    126,
    isMono: true,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.primary,
    '40002796:68049',
    68,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.secondary,
    '40002796:68054',
    126,
    isMono: true,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.tertiary,
    '40002796:68061',
    126,
    isMono: true,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.positive,
    '40002796:68068',
    126,
    isMono: true,
  ),
  _Variant(
    FontSize.s24,
    StratumNumberTextColor.negative,
    '40002796:68078',
    126,
    isMono: true,
  ),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.primary,
    '40002796:68088',
    100,
    isMono: true,
  ),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.primary,
    '40002796:68095',
    53,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.secondary,
    '40002796:68100',
    100,
    isMono: true,
  ),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.tertiary,
    '40002796:68107',
    100,
    isMono: true,
  ),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.positive,
    '40002796:68114',
    100,
    isMono: true,
  ),
  _Variant(
    FontSize.s18,
    StratumNumberTextColor.negative,
    '40002796:68124',
    100,
    isMono: true,
  ),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.primary,
    '40002796:68134',
    88,
    isMono: true,
  ),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.primary,
    '40002796:68141',
    47,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.secondary,
    '40002796:68146',
    88,
    isMono: true,
  ),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.tertiary,
    '40002796:68153',
    88,
    isMono: true,
  ),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.positive,
    '40002796:68160',
    88,
    isMono: true,
  ),
  _Variant(
    FontSize.s16,
    StratumNumberTextColor.negative,
    '40002796:68170',
    88,
    isMono: true,
  ),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.primary,
    '40002796:68180',
    81,
    isMono: true,
  ),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.primary,
    '40002796:68187',
    42,
    isHidden: true,
    isMono: true,
  ),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.secondary,
    '40002796:68192',
    81,
    isMono: true,
  ),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.tertiary,
    '40002796:68199',
    81,
    isMono: true,
  ),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.positive,
    '40002796:68206',
    81,
    isMono: true,
  ),
  _Variant(
    FontSize.s14,
    StratumNumberTextColor.negative,
    '40002796:68216',
    81,
    isMono: true,
  ),
  _Variant(FontSize.s12, StratumNumberTextColor.primary, '40002796:68226', 69),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.primary,
    '40002796:68233',
    26,
    isHidden: true,
  ),
  _Variant(
    FontSize.s12,
    StratumNumberTextColor.secondary,
    '40002796:68238',
    69,
  ),
  _Variant(FontSize.s12, StratumNumberTextColor.tertiary, '40002796:68245', 69),
  _Variant(FontSize.s12, StratumNumberTextColor.positive, '40002796:68252', 69),
  _Variant(FontSize.s12, StratumNumberTextColor.negative, '40002796:68262', 69),
  _Variant(FontSize.s10, StratumNumberTextColor.primary, '40002796:68272', 57),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.primary,
    '40002796:68279',
    21,
    isHidden: true,
  ),
  _Variant(
    FontSize.s10,
    StratumNumberTextColor.secondary,
    '40002796:68284',
    57,
  ),
  _Variant(FontSize.s10, StratumNumberTextColor.tertiary, '40002796:68291', 57),
  _Variant(FontSize.s10, StratumNumberTextColor.positive, '40002796:68298', 57),
  _Variant(FontSize.s10, StratumNumberTextColor.negative, '40002796:68308', 57),
];

/// One section per size, each with its variants in Figma order.
List<VariantSection> numberTextVariantSections() => [
  for (final size in {for (final variant in _variants) variant.size})
    VariantSection(
      title: 'size ${size.value.toInt()}',
      cells: [
        for (final variant in _variants)
          if (variant.size == size) variant.cell(),
      ],
    ),
];

const _portfolio = SampleText(th: 'มูลค่าพอร์ต', en: 'Portfolio value');
const _today = SampleText(th: 'วันนี้', en: 'Today');
const _balance = SampleText(th: 'ยอดเงินคงเหลือ', en: 'Balance');
const _bitcoin = SampleText(th: 'Bitcoin', en: 'Bitcoin');
const _sales = SampleText(th: 'ยอดขายเดือนนี้', en: 'Sales this month');
const _estimate = SampleText(th: 'ค่าซ่อมโดยประมาณ', en: 'Repair estimate');
const _priceRange = SampleText(th: 'ช่วงราคา', en: 'Price range');
const _dividend = SampleText(th: 'เงินปันผล', en: 'Dividend');
const _salary = SampleText(th: 'เงินเดือน', en: 'Salary');
const _rent = SampleText(th: 'ค่าเช่าบ้าน', en: 'Rent');
const _coffee = SampleText(th: 'ค่ากาแฟ', en: 'Coffee');
const _refund = SampleText(th: 'รับเงินคืน', en: 'Refund');
const _baht = SampleText(th: 'บาท', en: 'baht');

Widget _label(BuildContext context, SampleText text) => Text(
  text.of(context),
  style: StratumTextStyle.body.s14.colorSecondary.build(context),
);

/// [child] at the width of the Doc frame's content column.
Widget _inColumn(Widget child) => ContainerLayout(
  style: const WidgetStyle(width: _docContentWidth),
  child: child,
);

/// A label at the start and its value at the end, on the next line when both
/// do not fit one.
Widget _amountRow(BuildContext context, SampleText label, Widget number) =>
    WrapLayout(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      gap: context.theme.space.xs2,
      children: [_label(context, label), number],
    );

/// A label over its large number.
Widget _headline(BuildContext context, SampleText label, Widget number) =>
    ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.xs4,
      children: [_label(context, label), number],
    );

Widget _walletBalance(BuildContext context) => _inColumn(
  _headline(
    context,
    _portfolio,
    StratumNumberText(
      1284500.75,
      fontSize: FontSize.s48,
      prefix: '฿',
      unitLabel: _baht.of(context),
    ),
  ),
);

Widget _dailyGain(BuildContext context) => _inColumn(
  RowLayout(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    gap: context.theme.space.xs2,
    children: [
      const StratumNumberText(
        1.25,
        signDisplay: StratumNumberSignDisplay.always,
        textColor: StratumNumberTextColor.positive,
        suffix: '%',
        showTrend: true,
      ),
      _label(context, _today),
    ],
  ),
);

Widget _privateBalance(BuildContext context) => _inColumn(
  _headline(
    context,
    _balance,
    const StratumNumberText(
      10000,
      fontSize: FontSize.s36,
      prefix: '฿',
      isHidden: true,
    ),
  ),
);

Widget _coinHolding(BuildContext context) => _inColumn(
  _amountRow(
    context,
    _bitcoin,
    const StratumNumberText.formatted(
      number: '1.234',
      suffix: 'BTC',
      showSuffixSpace: true,
    ),
  ),
);

Widget _compactAmount(BuildContext context) => _inColumn(
  _amountRow(
    context,
    _sales,
    const StratumNumberText(1200, isCompact: true, prefix: '฿'),
  ),
);

Widget _repairEstimate(BuildContext context) => _inColumn(
  _amountRow(
    context,
    _estimate,
    const StratumNumberText(
      10000,
      decimals: 0,
      prefix: '฿',
      isApproximate: true,
    ),
  ),
);

Widget _range(BuildContext context) => _inColumn(
  _amountRow(
    context,
    _priceRange,
    const StratumNumberText.range(10000, 20000, decimals: 0, prefix: '฿'),
  ),
);

Widget _noData(BuildContext context) =>
    _inColumn(_amountRow(context, _dividend, const StratumNumberText(null)));

Widget _transactions(BuildContext context) => _inColumn(
  ColumnLayout(
    // Each row takes the column's width, so its two ends stand apart.
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: context.theme.space.xs2,
    children: [
      for (final (label, value) in const [
        (_salary, 45000),
        (_rent, -12500),
        (_coffee, -85.5),
        (_refund, 1240.25),
      ])
        _amountRow(
          context,
          label,
          StratumNumberText(
            value,
            signDisplay: StratumNumberSignDisplay.always,
            textColor: value < 0
                ? StratumNumberTextColor.negative
                : StratumNumberTextColor.positive,
            fontSize: FontSize.s12,
            prefix: '฿',
            isMono: true,
          ),
        ),
    ],
  ),
);

/// The number text examples of the Figma Doc frame, in Figma order.
const numberTextFigmaExamples = <GalleryExample>[
  (caption: 'A wallet balance', build: _walletBalance),
  (caption: 'A daily gain', build: _dailyGain),
  (caption: 'A private balance', build: _privateBalance),
  (caption: 'A coin holding', build: _coinHolding),
  (caption: 'A compact amount', build: _compactAmount),
  (caption: 'A repair estimate', build: _repairEstimate),
  (caption: 'A price range', build: _range),
  (caption: 'No data', build: _noData),
  (caption: 'Transactions', build: _transactions),
];

/// The code of every Figma variant and of the wallet examples.
const _walletCode = '0x6885f05b7DD75c45812Bb8828c0F3E5592a74123';

/// One variant of the Figma `AddressText` set.
class _AddressVariant {
  const _AddressVariant(
    this.size,
    this.layout,
    this.nodeId,
    this.width, {
    this.isHovered = false,
  });

  final FontSize size;
  final StratumAddressTextLayout layout;
  final String nodeId;

  /// The variant's frame width.
  final double width;

  final bool isHovered;

  String get caption =>
      '📐 size=${size.value.toInt()}, '
      '⬒ layout=${layout.name.toUpperCase()}, '
      '🚦 state=${isHovered ? 'HOVERED' : 'NORMAL'} · $nodeId';

  VariantCell cell() => VariantCell(
    caption: caption,
    child: FigmaFrame(
      width: width,
      // ignore: invalid_use_of_internal_member, no pointer rests on a cell.
      child: AddressTextBody(
        _walletCode,
        layout: layout,
        fontSize: size,
        prefix: '0x',
        showCopyButton: true,
        isForcedHovered: isHovered,
      ),
    ),
  );
}

const _addressVariants = <_AddressVariant>[
  _AddressVariant(
    FontSize.s16,
    StratumAddressTextLayout.short,
    '40002796:62475',
    134,
  ),
  _AddressVariant(
    FontSize.s16,
    StratumAddressTextLayout.full,
    '40002796:62487',
    427,
  ),
  _AddressVariant(
    FontSize.s16,
    StratumAddressTextLayout.short,
    '40002809:493692',
    134,
    isHovered: true,
  ),
  _AddressVariant(
    FontSize.s16,
    StratumAddressTextLayout.full,
    '40002809:493703',
    427,
    isHovered: true,
  ),
  _AddressVariant(
    FontSize.s14,
    StratumAddressTextLayout.short,
    '40002796:62499',
    122,
  ),
  _AddressVariant(
    FontSize.s14,
    StratumAddressTextLayout.full,
    '40002796:62511',
    380,
  ),
  _AddressVariant(
    FontSize.s14,
    StratumAddressTextLayout.short,
    '40002809:493714',
    122,
    isHovered: true,
  ),
  _AddressVariant(
    FontSize.s14,
    StratumAddressTextLayout.full,
    '40002809:493725',
    380,
    isHovered: true,
  ),
  _AddressVariant(
    FontSize.s12,
    StratumAddressTextLayout.short,
    '40002796:62523',
    111,
  ),
  _AddressVariant(
    FontSize.s12,
    StratumAddressTextLayout.full,
    '40002796:62535',
    336,
  ),
  _AddressVariant(
    FontSize.s12,
    StratumAddressTextLayout.short,
    '40002809:493736',
    111,
    isHovered: true,
  ),
  _AddressVariant(
    FontSize.s12,
    StratumAddressTextLayout.full,
    '40002809:493747',
    336,
    isHovered: true,
  ),
  _AddressVariant(
    FontSize.s10,
    StratumAddressTextLayout.short,
    '40002796:62547',
    98,
  ),
  _AddressVariant(
    FontSize.s10,
    StratumAddressTextLayout.full,
    '40002796:62559',
    286,
  ),
  _AddressVariant(
    FontSize.s10,
    StratumAddressTextLayout.short,
    '40002809:493758',
    98,
    isHovered: true,
  ),
  _AddressVariant(
    FontSize.s10,
    StratumAddressTextLayout.full,
    '40002809:493769',
    286,
    isHovered: true,
  ),
];

/// One section per size, each with its variants in Figma order.
List<VariantSection> addressTextVariantSections() => [
  for (final size in {for (final variant in _addressVariants) variant.size})
    VariantSection(
      title: 'size ${size.value.toInt()}',
      cells: [
        for (final variant in _addressVariants)
          if (variant.size == size) variant.cell(),
      ],
    ),
];

const _wallet = SampleText(th: 'กระเป๋าเงิน', en: 'Wallet');
const _bankAccount = SampleText(th: 'เลขที่บัญชี', en: 'Account number');

Widget _walletWithButton(BuildContext context) => _inColumn(
  _amountRow(
    context,
    _wallet,
    const StratumAddressText(
      _walletCode,
      fontSize: FontSize.s14,
      prefix: '0x',
      showCopyButton: true,
    ),
  ),
);

Widget _walletInFull(BuildContext context) => _inColumn(
  const StratumAddressText(
    _walletCode,
    layout: StratumAddressTextLayout.full,
    prefix: '0x',
  ),
);

Widget _accountToCheck(BuildContext context) => _inColumn(
  _amountRow(
    context,
    _bankAccount,
    const StratumAddressText(
      '123-4-56789-0',
      layout: StratumAddressTextLayout.full,
      fontSize: FontSize.s14,
      startLength: 0,
      endLength: 6,
    ),
  ),
);

/// The address text examples of the Figma Doc frame, in Figma order.
const addressTextFigmaExamples = <GalleryExample>[
  (caption: 'The same address with its button', build: _walletWithButton),
  (caption: 'A wallet address in full', build: _walletInFull),
  (caption: 'A bank account to check in full', build: _accountToCheck),
];
