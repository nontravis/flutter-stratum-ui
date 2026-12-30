// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'marketing_modal.stories.dart';

const _$usage = <CatalogUsage>[
  RunUsage(
    code: 'showMarketingModal<bool>(\n  context,\n  useRootNavigator: false,\n  builder: (modalContext) => StratumMarketingModal(\n    title: \'Upgrade to Premium\',\n    description: \'Get unlimited projects and priority support.\',\n    position: StratumMarketingModalPosition.top,\n    actionsPosition: StratumBottomActionsPosition.vertical,\n    primaryButton: StratumButton(\n      label: \'Upgrade now\',\n      onPressed: () => Navigator.of(modalContext).pop(true),\n    ),\n    secondaryButton: StratumButton(\n      label: \'Maybe later\',\n      onPressed: () => Navigator.of(modalContext).pop(false),\n    ),\n  ),\n)',
    caption: null,
    run: _example,
  ),
  ShowUsage(
    code: 'StratumMarketingModal(\n  title: \'Try shared folders\',\n  description: \'Work on the same files with your whole team.\',\n  primaryButton: StratumButton(label: \'Create folder\', onPressed: () {}),\n  // The card never hides itself: remove it from the page here.\n  onClose: () {},\n)',
    caption: null,
    build: _card,
  ),
];
