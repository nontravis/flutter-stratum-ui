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
  String increaseLabel(String target) {
    return 'Increase $target';
  }

  @override
  String decreaseLabel(String target) {
    return 'Decrease $target';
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
  String get backLabel => 'Back';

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
  String get mediaPreviewPicture => 'Picture';

  @override
  String get mediaPreviewAudio => 'Audio';

  @override
  String get mediaPreviewFile => 'File';

  @override
  String get mediaPreviewOpenPicture => 'Open picture';

  @override
  String mediaPreviewOpenPictureNamed(String name) {
    return 'Open picture, $name';
  }

  @override
  String get mediaPreviewOpenVideo => 'Open video';

  @override
  String mediaPreviewOpenVideoNamed(String name) {
    return 'Open video, $name';
  }

  @override
  String get mediaPreviewOpenAudio => 'Open audio';

  @override
  String mediaPreviewOpenAudioNamed(String name) {
    return 'Open audio, $name';
  }

  @override
  String get mediaPreviewOpenFile => 'Open file';

  @override
  String mediaPreviewOpenFileNamed(String name) {
    return 'Open file, $name';
  }

  @override
  String get mediaPreviewPlayVideo => 'Play video';

  @override
  String mediaPreviewPlayVideoNamed(String name) {
    return 'Play video, $name';
  }

  @override
  String get mediaPreviewPlayAudio => 'Play audio';

  @override
  String mediaPreviewPlayAudioNamed(String name) {
    return 'Play audio, $name';
  }

  @override
  String get mediaPreviewRemoveFile => 'Remove file';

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

  @override
  String get breadcrumbLabel => 'Breadcrumb';

  @override
  String get currentPageMarker => 'current page';

  @override
  String tabPositionLabel(int n, int count) {
    return 'tab $n of $count';
  }

  @override
  String treeLevelLabel(int n) {
    return 'level $n';
  }

  @override
  String treePositionLabel(int n, int count) {
    return '$n of $count';
  }

  @override
  String get externalLinkLabel => 'opens in a new tab';

  @override
  String get fileKindImage => 'image';

  @override
  String get fileKindVectorImage => 'vector image';

  @override
  String get fileKindVideo => 'video';

  @override
  String get fileKindAudio => 'audio';

  @override
  String get fileKindDocument => 'document';

  @override
  String get fileKindSpreadsheet => 'spreadsheet';

  @override
  String get fileKindPresentation => 'presentation';

  @override
  String get fileKindText => 'text';

  @override
  String get fileKindCode => 'code';

  @override
  String get fileKindArchive => 'archive';

  @override
  String get fileKindFile => 'file';

  @override
  String get stepStatusNotStarted => 'not started';

  @override
  String get stepStatusCurrent => 'current';

  @override
  String get stepStatusCompleted => 'completed';

  @override
  String get stepStatusUnavailable => 'unavailable';

  @override
  String get stepStatusWarning => 'warning';

  @override
  String get stepStatusError => 'error';

  @override
  String stepPosition(int position, int total) {
    return 'Step $position of $total';
  }

  @override
  String chartUpPercent(String percent) {
    return 'Up $percent percent';
  }

  @override
  String chartDownPercent(String percent) {
    return 'Down $percent percent';
  }

  @override
  String get chartNoChange => 'No change';

  @override
  String get chartToday => 'Today';

  @override
  String get noDataLabel => 'No data';

  @override
  String get chartTypeLine => 'Line chart';

  @override
  String get chartTypeBar => 'Bar chart';

  @override
  String get chartTypePie => 'Pie chart';

  @override
  String get chartTypeShareBar => 'Share bar';

  @override
  String chartSummaryPeriod(String from, String to) {
    return '$from to $to';
  }

  @override
  String chartLatest(String value) {
    return 'Latest $value';
  }

  @override
  String chartThreshold(String value) {
    return 'Threshold $value';
  }

  @override
  String chartPoint(String label, String value) {
    return '$label, $value';
  }

  @override
  String chartSeriesPoint(String series, String label, String value) {
    return '$series, $label, $value';
  }

  @override
  String chartBucket(
    String from,
    String to,
    String low,
    String high,
    String last,
  ) {
    return '$from to $to, low $low, high $high, last $last';
  }

  @override
  String chartSeriesBucket(
    String series,
    String from,
    String to,
    String low,
    String high,
    String last,
  ) {
    return '$series, $from to $to, low $low, high $high, last $last';
  }

  @override
  String chartSeriesSummary(
    String series,
    int count,
    String low,
    String high,
    String latest,
  ) {
    return '$series, points: $count, low $low, high $high, latest $latest';
  }

  @override
  String chartSeriesNumbered(int index) {
    return 'Series $index';
  }

  @override
  String get chartReaderLabel => 'Read values';

  @override
  String avatarGroupLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String avatarGroupOverflowLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more people',
      one: '1 more person',
    );
    return 'Show $_temp0';
  }

  @override
  String get noResultsLabel => 'No results';

  @override
  String resultCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get clearLabel => 'Clear';

  @override
  String showOptionsLabel(String target) {
    return 'Show $target options';
  }

  @override
  String get editHint => 'Press to edit';

  @override
  String get numberValueLabel => 'Number';

  @override
  String get numberMinusLabel => 'Minus';

  @override
  String get numberPlusLabel => 'Plus';

  @override
  String get numberUpLabel => 'Up';

  @override
  String get numberDownLabel => 'Down';

  @override
  String get numberAboutLabel => 'About';

  @override
  String get numberRangeLabel => 'to';

  @override
  String get numberPercentLabel => 'percent';

  @override
  String get amountHiddenLabel => 'Amount hidden';

  @override
  String get partlyOnLabel => 'Partly on';

  @override
  String get savingLabel => 'Saving';

  @override
  String get themeToggleLabel => 'Theme';

  @override
  String get lightModeName => 'Light';

  @override
  String get darkModeName => 'Dark';

  @override
  String get systemModeName => 'System';

  @override
  String socialButtonLabel(String name) {
    return 'Continue with $name';
  }

  @override
  String walletButtonLabel(String name) {
    return '$name';
  }

  @override
  String connectWalletLabel(String name) {
    return 'Connect $name';
  }

  @override
  String get googlePlayBadgeLabel => 'Get it on Google Play';

  @override
  String get appStoreBadgeLabel => 'Download on the App Store';

  @override
  String get macAppStoreBadgeLabel => 'Download on the Mac App Store';

  @override
  String get galaxyStoreBadgeLabel => 'Available on Galaxy Store';

  @override
  String get appGalleryBadgeLabel => 'Explore it on AppGallery';

  @override
  String ratingShownLabel(String label) {
    return 'Rated $label out of 5';
  }

  @override
  String ratingStarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String ratingHeartLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hearts',
      one: '1 heart',
    );
    return '$_temp0';
  }

  @override
  String ratingDotLabel(int position) {
    return '$position of 5';
  }

  @override
  String get ratingFaceAngryLabel => 'Very dissatisfied';

  @override
  String get ratingFaceFrowningLabel => 'Dissatisfied';

  @override
  String get ratingFaceNeutralLabel => 'Neutral';

  @override
  String get ratingFaceSmilingLabel => 'Satisfied';

  @override
  String get ratingFaceGrinningLabel => 'Very satisfied';

  @override
  String get ratingNotRatedLabel => 'Not rated';

  @override
  String get yesterdayLabel => 'Yesterday';

  @override
  String relativeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count hr ago';
  }

  @override
  String get editedLabel => 'Edited';

  @override
  String get messageDeletedLabel => 'Message deleted';

  @override
  String get sendFailedAnnouncement => 'Message not sent. Retry';

  @override
  String newMessagesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String incomingMessageLabel(String sender, String text) {
    return '$sender: $text';
  }

  @override
  String commentCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get noCommentsLabel => 'No comments yet';

  @override
  String get commentPostedAnnouncement => 'Comment posted';

  @override
  String showMoreRepliesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more replies',
      one: '1 more reply',
    );
    return 'Show $_temp0';
  }

  @override
  String get loadMoreCommentsLabel => 'Load more comments';

  @override
  String replyToLabel(String author) {
    return 'Reply to $author';
  }

  @override
  String likeCommentLabel(String author, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
    );
    return 'Like $author\'s comment, $_temp0';
  }

  @override
  String dislikeCommentLabel(String author, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dislikes',
      one: '1 dislike',
    );
    return 'Dislike $author\'s comment, $_temp0';
  }

  @override
  String get highlightedLabel => 'Highlighted';

  @override
  String get emptyChatLabel => 'No messages yet';

  @override
  String get postErrorText => 'Couldn\'t post your comment.';

  @override
  String get jumpToLatestLabel => 'Jump to latest';

  @override
  String typingLabel(String name) {
    return '$name is typing';
  }

  @override
  String typingManyLabel(String names) {
    return '$names are typing';
  }

  @override
  String get messageOptionsLabel => 'Message options';

  @override
  String get originalMessageLabel => 'Original message';

  @override
  String get sendingStatus => 'Sending';

  @override
  String get sentStatus => 'Sent';

  @override
  String get readStatus => 'Read';

  @override
  String get discardLabel => 'Discard';

  @override
  String get replyLabel => 'Reply';

  @override
  String get stopLabel => 'Stop';

  @override
  String get copyLabel => 'Copy';

  @override
  String copyItemLabel(String name) {
    return 'Copy $name';
  }

  @override
  String get copiedLabel => 'Copied';

  @override
  String get copyFailedLabel => 'Copy failed';

  @override
  String get cutLabel => 'Cut';

  @override
  String get pasteLabel => 'Paste';

  @override
  String get selectAllLabel => 'Select all';

  @override
  String get textActionsLabel => 'Text actions';

  @override
  String get regenerateLabel => 'Regenerate';

  @override
  String get alertNoteLabel => 'Note';

  @override
  String get alertTipLabel => 'Tip';

  @override
  String get alertImportantLabel => 'Important';

  @override
  String get alertWarningLabel => 'Warning';

  @override
  String get alertCautionLabel => 'Caution';

  @override
  String get editLabel => 'Edit';

  @override
  String get deleteLabel => 'Delete';

  @override
  String get saveLabel => 'Save';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get chatLoadErrorText => 'Couldn\'t load the messages.';

  @override
  String get sendLabel => 'Send';

  @override
  String get attachFileLabel => 'Attach file';

  @override
  String get takePhotoLabel => 'Take photo';

  @override
  String get addMediaLabel => 'Add media';

  @override
  String get addEmojiLabel => 'Add emoji';

  @override
  String messageFieldLabel(String thread) {
    return 'Message $thread';
  }

  @override
  String get messagePlaceholder => 'Send a message…';

  @override
  String get commentPlaceholder => 'Write a comment…';

  @override
  String get replyPlaceholder => 'Write a reply…';

  @override
  String get commentLabel => 'Comment';

  @override
  String moreImagesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more images',
      one: '1 more image',
    );
    return '$_temp0';
  }

  @override
  String moreFilesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more files',
      one: '1 more file',
    );
    return '$_temp0';
  }

  @override
  String get noOptionsLabel => 'No options';

  @override
  String pickedCountPhrase(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String moreItemsPhrase(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more',
    );
    return '$_temp0';
  }

  @override
  String get mediaViewerLabel => 'Media viewer';

  @override
  String get zoomInLabel => 'Zoom in';

  @override
  String get zoomOutLabel => 'Zoom out';

  @override
  String get nextLabel => 'Next';

  @override
  String get previousLabel => 'Previous';

  @override
  String get moreLabel => 'More';

  @override
  String mediaPositionPhrase(int position, int count) {
    return '$position of $count';
  }

  @override
  String mediaImagePhrase(int position, int count) {
    return 'Image $position of $count';
  }

  @override
  String mediaVideoPhrase(int position, int count) {
    return 'Video $position of $count';
  }

  @override
  String mediaFilePhrase(int position, int count) {
    return 'File $position of $count';
  }

  @override
  String get mediaViewerShare => 'Share';

  @override
  String get mediaViewerDownload => 'Download';

  @override
  String get mediaViewerCopy => 'Copy';

  @override
  String get mediaViewerOpenWith => 'Open with';

  @override
  String get mediaViewerOpenInNewTab => 'Open in new tab';

  @override
  String get mediaViewerSaved => 'Saved';

  @override
  String get mediaViewerNoApp => 'No app opens this file';

  @override
  String mediaViewerActionFailed(String action) {
    return '$action failed. Try again.';
  }

  @override
  String mediaViewerActionUnsupported(String action) {
    return '$action doesn\'t work with this file.';
  }

  @override
  String get mediaViewerDeletePrompt => 'Delete this item?';

  @override
  String get mediaViewerEmptyFile => 'Empty file';

  @override
  String get mediaViewerTooLong =>
      'Showing the start only. This file is too long to show in full.';

  @override
  String get mediaViewerCannotPreview => 'Cannot preview';

  @override
  String get mediaViewerFileFailed => 'The file couldn\'t be opened.';

  @override
  String get mediaViewerLoadFailed => 'Couldn\'t load the file. Try again.';

  @override
  String mediaViewerPdfPage(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get qrCodeLabel => 'QR code';

  @override
  String get barcodeLabel => 'Barcode';

  @override
  String get codeExpiredText => 'Code expired';

  @override
  String get codeRefreshLabel => 'Refresh';

  @override
  String get codeErrorText => 'Can\'t show code';

  @override
  String tagAddedLabel(String label) {
    return 'Added $label';
  }

  @override
  String tagDuplicateLabel(String label) {
    return '$label already added';
  }

  @override
  String selectedTagLabel(String label) {
    return '$label, press Backspace to remove';
  }

  @override
  String get dropZoneLabel => 'Drop files here or click to upload';

  @override
  String get dropZoneDragLabel => 'Drop to start uploading';

  @override
  String dropZoneFilesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files added',
      one: '1 file added',
    );
    return '$_temp0';
  }

  @override
  String get reorderHandleLabel => 'Reorder';

  @override
  String get sliderMinimumLabel => 'Minimum';

  @override
  String get sliderMaximumLabel => 'Maximum';

  @override
  String pinCodeLengthLabel(int length) {
    return '$length-digit code';
  }

  @override
  String pinReferenceLabel(String reference) {
    return 'Reference: $reference';
  }

  @override
  String pinFilledCountLabel(int filled, int length) {
    return '$filled of $length';
  }

  @override
  String get playLabel => 'Play';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get replayLabel => 'Replay';

  @override
  String get muteLabel => 'Mute';

  @override
  String get unmuteLabel => 'Unmute';

  @override
  String get volumeLabel => 'Volume';

  @override
  String get playbackPositionLabel => 'Playback position';

  @override
  String mediaSeekReading(String past, String total) {
    return '$past of $total';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get settingsLabel => 'Settings';

  @override
  String get speedLabel => 'Speed';

  @override
  String get normalSpeedLabel => 'Normal';

  @override
  String get captionsLabel => 'Captions';

  @override
  String get captionsOffLabel => 'Off';

  @override
  String get fullScreenLabel => 'Full screen';

  @override
  String get exitFullScreenLabel => 'Exit full screen';

  @override
  String get audioUnavailableLabel => 'Audio unavailable';

  @override
  String get unsavedChangesTitle => 'Leave without saving?';

  @override
  String get unsavedChangesDescription => 'Your changes will be lost.';

  @override
  String get unsavedChangesLeaveLabel => 'Leave';

  @override
  String get unsavedChangesStayLabel => 'Stay';
}
