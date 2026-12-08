import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_test/flutter_test.dart';

/// The folder that holds the ARB files and the Dart generated from them.
const _dir = 'lib/src/components/common/l10n';

/// The value each ARB placeholder takes: a getter with arguments passes
/// it, and the ARB text is filled with it before the generated compare.
const _placeholders = <String, Object>{
  'position': 2,
  'count': 5,
  'key': 'F8',
  'completed': 3,
  'total': 7,
  'label': 'Design',
};

/// Each built-in string kind's ARB key and the generated getter that
/// reads it.
final _getters = <String, String Function(StratumLabels)>{
  'closeButtonLabel': (labels) => labels.closeButtonLabel,
  'expanded': (labels) => labels.expanded,
  'collapsed': (labels) => labels.collapsed,
  'removeItemLabel': (labels) =>
      labels.removeItemLabel(_placeholders['label']! as String),
  'removedItemLabel': (labels) =>
      labels.removedItemLabel(_placeholders['label']! as String),
  'loadingLabel': (labels) => labels.loadingLabel,
  'doneLabel': (labels) => labels.doneLabel,
  'failedLabel': (labels) => labels.failedLabel,
  'loadingMoreLabel': (labels) => labels.loadingMoreLabel,
  'progressCountLabel': (labels) => labels.progressCountLabel(
    _placeholders['completed']! as int,
    _placeholders['total']! as int,
  ),
  'requiredMarker': (labels) => labels.requiredMarker,
  'showMenuLabel': (labels) => labels.showMenuLabel,
  'retryLabel': (labels) => labels.retryLabel,
  'placeholderPageTitle': (labels) => labels.placeholderPageTitle,
  'reorderMoveAnnouncement': (labels) => labels.reorderMoveAnnouncement(
    _placeholders['position']! as int,
    _placeholders['count']! as int,
  ),
  'reorderAtStartAnnouncement': (labels) => labels.reorderAtStartAnnouncement,
  'reorderAtEndAnnouncement': (labels) => labels.reorderAtEndAnnouncement,
  'drawerLabel': (labels) => labels.drawerLabel,
  'dismissLabel': (labels) => labels.dismissLabel,
  'dialogLabel': (labels) => labels.dialogLabel,
  'sheetLabel': (labels) => labels.sheetLabel,
  'dividerLabel': (labels) => labels.dividerLabel,
  'noticePositiveLabel': (labels) => labels.noticePositiveLabel,
  'noticeInfoLabel': (labels) => labels.noticeInfoLabel,
  'noticeWarningLabel': (labels) => labels.noticeWarningLabel,
  'noticeNegativeLabel': (labels) => labels.noticeNegativeLabel,
  'noticeShortcutHint': (labels) => labels.noticeShortcutHint('F8'),
  'removePhotoLabel': (labels) => labels.removePhotoLabel,
  'removeVideoLabel': (labels) => labels.removeVideoLabel,
  'imageUnavailableLabel': (labels) => labels.imageUnavailableLabel,
  'videoUnavailableLabel': (labels) => labels.videoUnavailableLabel,
  'videoKindLabel': (labels) => labels.videoKindLabel,
  'shiftKeyName': (labels) => labels.shiftKeyName,
  'controlKeyName': (labels) => labels.controlKeyName,
  'optionKeyName': (labels) => labels.optionKeyName,
  'commandKeyName': (labels) => labels.commandKeyName,
  'escapeKeyName': (labels) => labels.escapeKeyName,
  'spaceKeyName': (labels) => labels.spaceKeyName,
  'upArrowKeyName': (labels) => labels.upArrowKeyName,
  'downArrowKeyName': (labels) => labels.downArrowKeyName,
  'leftArrowKeyName': (labels) => labels.leftArrowKeyName,
  'rightArrowKeyName': (labels) => labels.rightArrowKeyName,
  'returnKeyName': (labels) => labels.returnKeyName,
  'backspaceKeyName': (labels) => labels.backspaceKeyName,
  'avatarNewCountLabel': (labels) =>
      labels.avatarNewCountLabel(_placeholders['count']! as int),
  'avatarLabel': (labels) => labels.avatarLabel,
  'escHintLabel': (labels) => labels.escHintLabel,
};

/// The message entries of the ARB file [name]: every key not starting
/// with `@`.
Map<String, Object?> _messages(String name) {
  final arb = jsonDecode(
    File('$_dir/$name').readAsStringSync(),
  ) as Map<String, Object?>;
  return {
    for (final MapEntry(:key, :value) in arb.entries)
      if (!key.startsWith('@')) key: value,
  };
}

/// [arbText] with each `{name}` placeholder filled from [_placeholders];
/// any other value, such as a missing entry's null, passes unchanged.
Object? _filled(Object? arbText) => switch (arbText) {
  final String text => text.replaceAllMapped(
    RegExp(r'\{(\w+)\}'),
    (match) => '${_placeholders[match[1]] ?? match[0]}',
  ),
  _ => arbText,
};

void main() {
  final en = _messages('stratum_labels_en.arb');
  final th = _messages('stratum_labels_th.arb');

  test('the table holds exactly the 47 built-in string kinds', () {
    expect(en.keys.toSet(), _getters.keys.toSet());
    expect(_getters, hasLength(47));
  });

  test('the retry label stays in both tables', () {
    expect(en, contains('retryLabel'));
    expect(th, contains('retryLabel'));
  });

  test('the remove and removed labels read as a sentence in each language', () {
    final en = lookupStratumLabels(const Locale('en'));
    final th = lookupStratumLabels(const Locale('th'));
    expect(en.removeItemLabel('Design'), 'Remove Design');
    expect(en.removedItemLabel('Design'), 'Removed Design');
    expect(th.removeItemLabel('Design'), 'ลบ Design');
    expect(th.removedItemLabel('Design'), 'ลบ Design แล้ว');
  });

  test('every English entry is non-empty', () {
    for (final MapEntry(:key, :value) in en.entries) {
      expect(value, isA<String>().having((s) => s, key, isNotEmpty));
    }
  });

  test('every English key has a non-empty Thai entry', () {
    for (final key in en.keys) {
      expect(th[key], isA<String>().having((s) => s, key, isNotEmpty));
    }
  });

  test('the Thai file holds no key the English file lacks', () {
    expect(th.keys.toSet().difference(en.keys.toSet()), isEmpty);
  });

  test('the generated table supports exactly en and th', () {
    expect(
      StratumLabels.supportedLocales.map((locale) => locale.languageCode),
      unorderedEquals(['en', 'th']),
    );
  });

  for (final (language, entries) in [('en', en), ('th', th)]) {
    test('the generated $language table matches its ARB file', () {
      final labels = lookupStratumLabels(Locale(language));
      for (final MapEntry(:key, value: read) in _getters.entries) {
        expect(read(labels), _filled(entries[key]), reason: key);
      }
    });
  }
}
