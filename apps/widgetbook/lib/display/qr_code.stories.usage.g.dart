// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qr_code.stories.dart';

const _$usage = <CatalogUsage>[
  ShowUsage(
    code: 'StratumQrCode(data: \'https://example.com/tickets/TH-2026-0417\')',
    caption: 'A ticket link as a plain code.',
    build: _plain,
  ),
  ShowUsage(
    code: 'StratumQrCode(\n  data: \'https://example.com/tickets/TH-2026-0417\',\n  logo: AssetImage(\'assets/sample_image.png\'),\n)',
    caption: 'The same link with the app\'s logo at the center.',
    build: _withLogo,
  ),
  ShowUsage(
    code: 'StratumQrCode(\n  data: \'https://example.com/tickets/TH-2026-0417\',\n  expired: true,\n  onRefreshPressed: () {},\n)',
    caption:
        'An expired ticket, with a Refresh button that asks for a new one.',
    build: _expired,
  ),
];
