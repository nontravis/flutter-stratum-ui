// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_modal.stories.dart';

const _$usage = <CatalogUsage>[
  RunUsage(
    code: 'showAlertModal<bool>(\n  context,\n  useRootNavigator: false,\n  builder: (modalContext) => StratumAlertModal(\n    title: \'Delete this file?\',\n    description: \'You cannot undo this.\',\n    feedbackState: FeedbackState.negative,\n    primaryButton: StratumButton(\n      label: \'Delete\',\n      style: StratumButtonStyle.destructive,\n      onPressed: () => Navigator.of(modalContext).pop(true),\n    ),\n    secondaryButton: StratumButton(\n      label: \'Cancel\',\n      onPressed: () => Navigator.of(modalContext).pop(false),\n    ),\n  ),\n)',
    caption: null,
    run: _example,
  ),
  RunUsage(
    code: 'showAlertModal<void>(\n  context,\n  useRootNavigator: false,\n  builder: (modalContext) => StratumAlertModal(\n    title: \'Payment declined\',\n    description: \'Your bank refused the card. Try another card.\',\n    feedbackState: FeedbackState.warning,\n    primaryButton: StratumButton(\n      label: \'Change card\',\n      onPressed: () => Navigator.of(modalContext).pop(),\n    ),\n  ),\n)',
    caption: null,
    run: _acknowledge,
  ),
];
