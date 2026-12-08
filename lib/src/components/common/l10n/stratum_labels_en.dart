// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'stratum_labels.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StratumLabelsEn extends StratumLabels {
  StratumLabelsEn([String locale = 'en']) : super(locale);

  @override
  String get closeButtonLabel => 'Close';

  @override
  String get expanded => 'Expanded';

  @override
  String get collapsed => 'Collapsed';

  @override
  String removeItemLabel(String label) {
    return 'Remove $label';
  }

  @override
  String removedItemLabel(String label) {
    return 'Removed $label';
  }

  @override
  String get loadingLabel => 'Loading';

  @override
  String get doneLabel => 'Done';

  @override
  String get failedLabel => 'Failed';

  @override
  String get loadingMoreLabel => 'Loading more';

  @override
  String progressCountLabel(int completed, int total) {
    return '$completed of $total';
  }

  @override
  String get requiredMarker => 'Required';

  @override
  String get showMenuLabel => 'Show menu';

  @override
  String get retryLabel => 'Retry';

  @override
  String get placeholderPageTitle => 'Coming soon';

  @override
  String reorderMoveAnnouncement(int position, int count) {
    return 'Moved to position $position of $count';
  }

  @override
  String get reorderAtStartAnnouncement => 'Already at the start of the list';

  @override
  String get reorderAtEndAnnouncement => 'Already at the end of the list';

  @override
  String get drawerLabel => 'Navigation menu';

  @override
  String get dismissLabel => 'Dismiss';

  @override
  String get dialogLabel => 'Dialog';

  @override
  String get sheetLabel => 'Sheet';

  @override
  String get dividerLabel => 'Resize panes';

  @override
  String get noticePositiveLabel => 'Success';

  @override
  String get noticeInfoLabel => 'Information';

  @override
  String get noticeWarningLabel => 'Warning';

  @override
  String get noticeNegativeLabel => 'Error';

  @override
  String noticeShortcutHint(String key) {
    return 'Press $key to reach it';
  }

  @override
  String get removePhotoLabel => 'Remove photo';

  @override
  String get removeVideoLabel => 'Remove video';

  @override
  String get imageUnavailableLabel => 'Image unavailable';

  @override
  String get videoUnavailableLabel => 'Video unavailable';

  @override
  String get videoKindLabel => 'Video';

  @override
  String get shiftKeyName => 'Shift';

  @override
  String get controlKeyName => 'Control';

  @override
  String get optionKeyName => 'Option';

  @override
  String get commandKeyName => 'Command';

  @override
  String get escapeKeyName => 'Escape';

  @override
  String get spaceKeyName => 'Space';

  @override
  String get upArrowKeyName => 'Up arrow';

  @override
  String get downArrowKeyName => 'Down arrow';

  @override
  String get leftArrowKeyName => 'Left arrow';

  @override
  String get rightArrowKeyName => 'Right arrow';

  @override
  String get returnKeyName => 'Return';

  @override
  String get backspaceKeyName => 'Backspace';

  @override
  String avatarNewCountLabel(int count) {
    return '$count new';
  }

  @override
  String get avatarLabel => 'Avatar';

  @override
  String get escHintLabel => 'ESC';
}
