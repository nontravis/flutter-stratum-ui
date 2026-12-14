// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inline_toast.stories.dart';

const _$usage = <CatalogUsage>[
  SetupUsage(
    code: 'MaterialApp(\n  builder: (context, child) => StratumToastHost(child: child!),\n  home: MyHomePage(),\n)',
    caption: null,
    source: _hostApp,
  ),
  RunUsage(
    code: 'context.showToast(\n  message: \'Saved\',\n  kind: FeedbackState.positive,\n  layout: StratumToastLayout.inline,\n  primaryAction: StratumFeedbackAction(label: \'Undo\', onPressed: undoSave),\n)',
    caption: 'Anywhere below the host:',
    run: _showSaved, host: _toastHost,
  ),
];
