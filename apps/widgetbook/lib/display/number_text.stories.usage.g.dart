// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'number_text.stories.dart';

const _$usage = <CatalogUsage>[
  ShowUsage(
    code: 'const StratumNumberText(\n  12500,\n  fontSize: FontSize.s36,\n  prefix: \'฿\',\n  unitLabel: \'baht\',\n)',
    caption: 'A wallet balance, read with its unit.',
    build: _balance,
  ),
  ShowUsage(
    code: 'const StratumNumberText(\n  1.25,\n  signDisplay: StratumNumberSignDisplay.always,\n  textColor: StratumNumberTextColor.positive,\n  suffix: \'%\',\n  showTrend: true,\n)',
    caption: 'A daily change with its sign and arrow.',
    build: _change,
  ),
  ShowUsage(
    code: 'const StratumNumberText.range(10000, 20000, decimals: 0, prefix: \'฿\')',
    caption: 'A price range, read as one phrase.',
    build: _prices,
  ),
];
