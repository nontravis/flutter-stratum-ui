// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compact_toast.stories.dart';

const _$usage = <CatalogUsage>[
  SetupUsage(
    code: 'MaterialApp(\n  builder: (context, child) => StratumToastHost(child: child!),\n  home: MyHomePage(),\n)',
    caption: null,
    source: _hostApp,
  ),
  RunUsage(
    code: 'context.showToast(\n  message: \'Link copied\',\n  kind: FeedbackState.positive,\n  layout: StratumToastLayout.compact,\n)',
    caption: 'Anywhere below the host:',
    run: _showCopied,
    host: _toastHost,
  ),
];
