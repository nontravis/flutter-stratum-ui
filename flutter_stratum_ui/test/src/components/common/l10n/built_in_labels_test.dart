import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_test/flutter_test.dart';

/// [child] under a bare [Localizations] for [locale] that holds widgets
/// localizations only.
Widget _localeHost(Locale locale, Widget child) {
  return Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  );
}

/// A widget that records the show menu label [builtInLabelsOf] reads on
/// every build into [labels].
Widget _probe(List<String> labels) {
  return Builder(
    builder: (context) {
      labels.add(builtInLabelsOf(context).showMenuLabel);
      return const SizedBox();
    },
  );
}

void main() {
  group('builtInLabelsFor', () {
    test('th reads the Thai entry', () {
      expect(builtInLabelsFor(const Locale('th')).showMenuLabel, 'แสดงเมนู');
    });

    test('th_TH matches by language and reads the Thai entry', () {
      expect(
        builtInLabelsFor(const Locale('th', 'TH')).showMenuLabel,
        'แสดงเมนู',
      );
    });

    test('en reads the English entry', () {
      expect(builtInLabelsFor(const Locale('en')).showMenuLabel, 'Show menu');
    });

    test('ja, a language the table lacks, reads English', () {
      expect(builtInLabelsFor(const Locale('ja')).showMenuLabel, 'Show menu');
    });

    test('zh_Hant_TW reads English and never throws', () {
      expect(
        builtInLabelsFor(
          const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'TW',
          ),
        ).showMenuLabel,
        'Show menu',
      );
    });

    test('an uppercase language code reads the same table', () {
      expect(builtInLabelsFor(const Locale('TH')).showMenuLabel, 'แสดงเมนู');
      expect(
        builtInLabelsFor(const Locale('EN', 'US')).showMenuLabel,
        'Show menu',
      );
    });

    test('an undetermined language reads English', () {
      expect(
        builtInLabelsFor(const Locale.fromSubtags()).showMenuLabel,
        'Show menu',
      );
    });
  });

  group('media preview kind words', () {
    test('read in English and Thai', () {
      final en = builtInLabelsFor(const Locale('en'));
      final th = builtInLabelsFor(const Locale('th'));

      expect(
        [en.mediaPreviewPicture, en.mediaPreviewAudio, en.mediaPreviewFile],
        ['Picture', 'Audio', 'File'],
      );
      expect(
        [th.mediaPreviewPicture, th.mediaPreviewAudio, th.mediaPreviewFile],
        ['รูปภาพ', 'เสียง', 'ไฟล์'],
      );
    });

    test('the remove file name reads in English and Thai', () {
      expect(
        [
          builtInLabelsFor(const Locale('en')).mediaPreviewRemoveFile,
          builtInLabelsFor(const Locale('th')).mediaPreviewRemoveFile,
        ],
        ['Remove file', 'ลบไฟล์'],
      );
    });

    test('the play phrases read in English and Thai, with and without a '
        'name', () {
      List<String> phrasesOf(StratumLabels labels) => [
        labels.mediaPreviewPlayVideo,
        labels.mediaPreviewPlayVideoNamed('a'),
        labels.mediaPreviewPlayAudio,
        labels.mediaPreviewPlayAudioNamed('a'),
      ];

      expect(phrasesOf(builtInLabelsFor(const Locale('en'))), [
        'Play video',
        'Play video, a',
        'Play audio',
        'Play audio, a',
      ]);
      expect(phrasesOf(builtInLabelsFor(const Locale('th'))), [
        'เล่นวิดีโอ',
        'เล่นวิดีโอ a',
        'เล่นเสียง',
        'เล่นเสียง a',
      ]);
    });

    test('the open phrases read in English and Thai, with and without a '
        'name', () {
      List<String> phrasesOf(StratumLabels labels) => [
        labels.mediaPreviewOpenPicture,
        labels.mediaPreviewOpenPictureNamed('a'),
        labels.mediaPreviewOpenVideo,
        labels.mediaPreviewOpenVideoNamed('a'),
        labels.mediaPreviewOpenAudio,
        labels.mediaPreviewOpenAudioNamed('a'),
        labels.mediaPreviewOpenFile,
        labels.mediaPreviewOpenFileNamed('a'),
      ];

      expect(phrasesOf(builtInLabelsFor(const Locale('en'))), [
        'Open picture',
        'Open picture, a',
        'Open video',
        'Open video, a',
        'Open audio',
        'Open audio, a',
        'Open file',
        'Open file, a',
      ]);
      expect(phrasesOf(builtInLabelsFor(const Locale('th'))), [
        'เปิดรูปภาพ',
        'เปิดรูปภาพ a',
        'เปิดวิดีโอ',
        'เปิดวิดีโอ a',
        'เปิดเสียง',
        'เปิดเสียง a',
        'เปิดไฟล์',
        'เปิดไฟล์ a',
      ]);
    });
  });

  group('outcome and progress count labels', () {
    test('the loading more label reads in English and Thai', () {
      expect(
        builtInLabelsFor(const Locale('en')).loadingMoreLabel,
        'Loading more',
      );
      expect(
        builtInLabelsFor(const Locale('th')).loadingMoreLabel,
        'กำลังโหลดเพิ่ม',
      );
    });

    test('en reads Done, Failed, and the count with both numbers', () {
      final labels = builtInLabelsFor(const Locale('en'));

      expect(labels.doneLabel, 'Done');
      expect(labels.failedLabel, 'Failed');
      expect(labels.progressCountLabel(3, 7), '3 of 7');
    });

    test('th reads the Thai outcome labels and places both numbers', () {
      final labels = builtInLabelsFor(const Locale('th'));

      expect(labels.doneLabel, 'เสร็จแล้ว');
      expect(labels.failedLabel, 'ไม่สำเร็จ');
      expect(labels.progressCountLabel(3, 7), '3 จาก 7');
    });

    test('ja, a language the table lacks, reads English', () {
      final labels = builtInLabelsFor(const Locale('ja'));

      expect(labels.doneLabel, 'Done');
      expect(labels.failedLabel, 'Failed');
      expect(labels.progressCountLabel(0, 12), '0 of 12');
    });

    testWidgets(
      'builtInLabelsOf reads the three labels in the nearest locale',
      (tester) async {
        late String done;
        late String failed;
        late String count;
        await tester.pumpWidget(
          _localeHost(
            const Locale('th'),
            Builder(
              builder: (context) {
                final labels = builtInLabelsOf(context);
                done = labels.doneLabel;
                failed = labels.failedLabel;
                count = labels.progressCountLabel(1, 2);
                return const SizedBox();
              },
            ),
          ),
        );

        expect([done, failed, count], ['เสร็จแล้ว', 'ไม่สำเร็จ', '1 จาก 2']);
      },
    );
  });

  group('photo and video labels', () {
    test('en reads the English entries', () {
      final labels = builtInLabelsFor(const Locale('en'));

      expect(labels.removePhotoLabel, 'Remove photo');
      expect(labels.removeVideoLabel, 'Remove video');
      expect(labels.imageUnavailableLabel, 'Image unavailable');
      expect(labels.videoUnavailableLabel, 'Video unavailable');
      expect(labels.videoKindLabel, 'Video');
    });

    test('th reads the Thai entries', () {
      final labels = builtInLabelsFor(const Locale('th'));

      expect(labels.removePhotoLabel, 'ลบรูปภาพ');
      expect(labels.removeVideoLabel, 'ลบวิดีโอ');
      expect(labels.imageUnavailableLabel, 'แสดงรูปภาพไม่ได้');
      expect(labels.videoUnavailableLabel, 'แสดงวิดีโอไม่ได้');
      expect(labels.videoKindLabel, 'วิดีโอ');
    });

    test('ja, a language the table lacks, reads English', () {
      final labels = builtInLabelsFor(const Locale('ja'));

      expect(labels.removePhotoLabel, 'Remove photo');
      expect(labels.removeVideoLabel, 'Remove video');
      expect(labels.imageUnavailableLabel, 'Image unavailable');
      expect(labels.videoUnavailableLabel, 'Video unavailable');
      expect(labels.videoKindLabel, 'Video');
    });
  });

  group('avatar new count label', () {
    test('en reads the count then the word new', () {
      expect(
        builtInLabelsFor(const Locale('en')).avatarNewCountLabel(6),
        '6 new',
      );
    });

    test('th reads the count then the Thai phrase', () {
      expect(
        builtInLabelsFor(const Locale('th')).avatarNewCountLabel(6),
        '6 รายการใหม่',
      );
    });
  });

  group('avatar label', () {
    test('en reads the word Avatar', () {
      expect(builtInLabelsFor(const Locale('en')).avatarLabel, 'Avatar');
    });

    test('th reads the Thai phrase for a profile picture', () {
      expect(builtInLabelsFor(const Locale('th')).avatarLabel, 'รูปโปรไฟล์');
    });
  });

  group('esc hint label', () {
    test('en reads ESC', () {
      expect(builtInLabelsFor(const Locale('en')).escHintLabel, 'ESC');
    });

    test('th reads ESC', () {
      expect(builtInLabelsFor(const Locale('th')).escHintLabel, 'ESC');
    });

    test('ja, a language the table lacks, reads the English entry', () {
      expect(builtInLabelsFor(const Locale('ja')).escHintLabel, 'ESC');
    });
  });

  group('key name labels', () {
    final names = <String, String Function(StratumLabels)>{
      'Shift': (labels) => labels.shiftKeyName,
      'Control': (labels) => labels.controlKeyName,
      'Option': (labels) => labels.optionKeyName,
      'Command': (labels) => labels.commandKeyName,
      'Escape': (labels) => labels.escapeKeyName,
      'Space': (labels) => labels.spaceKeyName,
      'Up arrow': (labels) => labels.upArrowKeyName,
      'Down arrow': (labels) => labels.downArrowKeyName,
      'Left arrow': (labels) => labels.leftArrowKeyName,
      'Right arrow': (labels) => labels.rightArrowKeyName,
      'Return': (labels) => labels.returnKeyName,
      'Backspace': (labels) => labels.backspaceKeyName,
    };

    for (final MapEntry(key: word, value: read) in names.entries) {
      test('$word reads the same English word in English and Thai', () {
        expect(read(builtInLabelsFor(const Locale('en'))), word);
        expect(read(builtInLabelsFor(const Locale('th'))), word);
      });
    }

    testWidgets('builtInLabelsOf reads the words under a Thai locale', (
      tester,
    ) async {
      late List<String> read;
      await tester.pumpWidget(
        _localeHost(
          const Locale('th'),
          Builder(
            builder: (context) {
              final labels = builtInLabelsOf(context);
              read = [for (final value in names.values) value(labels)];
              return const SizedBox();
            },
          ),
        ),
      );

      expect(read, names.keys.toList());
    });
  });

  group('builtInLabelsOf', () {
    testWidgets('reads the nearest Localizations locale', (tester) async {
      final labels = <String>[];
      await tester.pumpWidget(_localeHost(const Locale('th'), _probe(labels)));

      expect(labels.last, 'แสดงเมนู');
    });

    testWidgets('with no Localizations reads the platform locale', (
      tester,
    ) async {
      tester.platformDispatcher.localeTestValue = const Locale('th', 'TH');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final labels = <String>[];
      await tester.pumpWidget(_probe(labels));

      expect(labels.last, 'แสดงเมนู');
    });

    testWidgets('a locale change rebuilds in the new language', (tester) async {
      final labels = <String>[];
      final probe = _probe(labels);
      await tester.pumpWidget(_localeHost(const Locale('en'), probe));
      await tester.pumpWidget(_localeHost(const Locale('th'), probe));

      expect(labels.first, 'Show menu');
      expect(labels.last, 'แสดงเมนู');
    });

    testWidgets('a locale change to an unsupported language '
        'rebuilds in English', (tester) async {
      final labels = <String>[];
      final probe = _probe(labels);
      await tester.pumpWidget(_localeHost(const Locale('th'), probe));
      await tester.pumpWidget(_localeHost(const Locale('ja'), probe));

      expect(labels.first, 'แสดงเมนู');
      expect(labels.last, 'Show menu');
    });
  });

  group('external link label', () {
    test('en reads the English external link label', () {
      expect(
        builtInLabelsFor(const Locale('en')).externalLinkLabel,
        'opens in a new tab',
      );
    });

    test('th reads the Thai external link label', () {
      expect(
        builtInLabelsFor(const Locale('th')).externalLinkLabel,
        'เปิดในแท็บใหม่',
      );
    });

    test('ja falls back to the English external link label', () {
      expect(
        builtInLabelsFor(const Locale('ja')).externalLinkLabel,
        'opens in a new tab',
      );
    });
  });

  group('theme toggle labels', () {
    const english = ['Theme', 'Light', 'Dark', 'System'];
    const thai = ['ธีม', 'สว่าง', 'มืด', 'ตามระบบ'];

    List<String> read(Locale locale) {
      final labels = builtInLabelsFor(locale);
      return [
        labels.themeToggleLabel,
        labels.lightModeName,
        labels.darkModeName,
        labels.systemModeName,
      ];
    }

    test('en reads the English label and mode names', () {
      expect(read(const Locale('en')), english);
    });

    test('th reads the Thai label and mode names', () {
      expect(read(const Locale('th')), thai);
    });

    test('ja, a language the table lacks, reads the English entries', () {
      expect(read(const Locale('ja')), english);
    });
  });

  group('chat and comment labels', () {
    test('th reads the Thai entry', () {
      final labels = builtInLabelsFor(const Locale('th'));

      expect(labels.sendLabel, 'ส่ง');
      expect(labels.commentCountLabel(5), '5 ความคิดเห็น');
    });

    test('ja, a language the table lacks, reads the English entry', () {
      final labels = builtInLabelsFor(const Locale('ja'));

      expect(labels.sendLabel, 'Send');
      expect(labels.commentCountLabel(1), '1 comment');
    });
  });

  group('option list labels', () {
    test('en reads the English no options label', () {
      final labels = builtInLabelsFor(const Locale('en'));

      expect(labels.noOptionsLabel, 'No options');
    });

    test('th reads the Thai no options label', () {
      final labels = builtInLabelsFor(const Locale('th'));

      expect(labels.noOptionsLabel, 'ไม่มีตัวเลือก');
    });

    test('en reads the picked count phrase in one and many', () {
      final labels = builtInLabelsFor(const Locale('en'));

      expect(labels.pickedCountPhrase(1), '1 selected');
      expect(labels.pickedCountPhrase(3), '3 selected');
    });

    test('th reads the picked count phrase', () {
      final labels = builtInLabelsFor(const Locale('th'));

      expect(labels.pickedCountPhrase(3), 'เลือกแล้ว 3 รายการ');
    });

    test('en reads the more items phrase', () {
      final labels = builtInLabelsFor(const Locale('en'));

      expect(labels.moreItemsPhrase(2), '2 more');
    });

    test('th reads the more items phrase', () {
      final labels = builtInLabelsFor(const Locale('th'));

      expect(labels.moreItemsPhrase(2), 'อีก 2 รายการ');
    });
  });

  group('code strings', () {
    test('code strings read Thai under a Thai locale '
        'and English otherwise', () {
      final th = builtInLabelsFor(const Locale('th'));
      final ja = builtInLabelsFor(const Locale('ja'));

      expect(th.qrCodeLabel, 'คิวอาร์โค้ด');
      expect(th.barcodeLabel, 'บาร์โค้ด');
      expect(th.codeExpiredText, 'โค้ดหมดอายุ');
      expect(th.codeRefreshLabel, 'รีเฟรช');
      expect(th.codeErrorText, 'แสดงโค้ดไม่ได้');
      expect(ja.qrCodeLabel, 'QR code');
      expect(ja.barcodeLabel, 'Barcode');
      expect(ja.codeExpiredText, 'Code expired');
      expect(ja.codeRefreshLabel, 'Refresh');
      expect(ja.codeErrorText, "Can't show code");
    });
  });

  group('brand button labels', () {
    const badgeEnglish = <String, String Function(StratumLabels)>{
      'Get it on Google Play': _googlePlay,
      'Download on the App Store': _appStore,
      'Download on the Mac App Store': _macAppStore,
      'Available on Galaxy Store': _galaxyStore,
      'Explore it on AppGallery': _appGallery,
    };

    test('en fills each template with the name as given', () {
      final labels = builtInLabelsFor(const Locale('en'));

      expect(labels.socialButtonLabel('X'), 'Continue with X');
      expect(labels.walletButtonLabel('MetaMask'), 'MetaMask');
      expect(labels.connectWalletLabel('Ledger'), 'Connect Ledger');
    });

    test('th fills each template and keeps a Latin name as given', () {
      final labels = builtInLabelsFor(const Locale('th'));

      expect(labels.socialButtonLabel('X'), 'ดำเนินการต่อด้วย X');
      expect(labels.walletButtonLabel('MetaMask'), 'MetaMask');
      expect(labels.connectWalletLabel('Ledger'), 'เชื่อมต่อ Ledger');
    });

    test('ja, a language the table lacks, reads the English entry', () {
      final labels = builtInLabelsFor(const Locale('ja'));

      expect(labels.socialButtonLabel('Apple'), 'Continue with Apple');
      expect(labels.walletButtonLabel('Ledger'), 'Ledger');
      expect(labels.connectWalletLabel('Ledger'), 'Connect Ledger');
      for (final MapEntry(key: words, value: read) in badgeEnglish.entries) {
        expect(read(labels), words);
      }
    });

    test('each badge label reads its visible words, equal in Thai', () {
      final en = builtInLabelsFor(const Locale('en'));
      final th = builtInLabelsFor(const Locale('th'));

      for (final MapEntry(key: words, value: read) in badgeEnglish.entries) {
        expect(read(en), words);
        expect(read(th), words);
      }
    });
  });

  group('media viewer labels', () {
    test('en reads the viewer names, steps, and position phrases', () {
      final labels = builtInLabelsFor(const Locale('en'));

      expect(labels.mediaViewerLabel, 'Media viewer');
      expect(labels.zoomInLabel, 'Zoom in');
      expect(labels.zoomOutLabel, 'Zoom out');
      expect(labels.nextLabel, 'Next');
      expect(labels.previousLabel, 'Previous');
      expect(labels.moreLabel, 'More');
      expect(labels.videoKindLabel, 'Video');
      expect(labels.mediaPositionPhrase(3, 10), '3 of 10');
      expect(labels.mediaImagePhrase(3, 10), 'Image 3 of 10');
      expect(labels.mediaVideoPhrase(3, 10), 'Video 3 of 10');
    });

    test('th reads the Thai names, steps, and position phrases', () {
      final labels = builtInLabelsFor(const Locale('th'));

      expect(labels.mediaViewerLabel, 'ตัวดูรูป วิดีโอ และไฟล์');
      expect(labels.zoomInLabel, 'ซูมเข้า');
      expect(labels.zoomOutLabel, 'ซูมออก');
      expect(labels.nextLabel, 'ถัดไป');
      expect(labels.previousLabel, 'ก่อนหน้า');
      expect(labels.moreLabel, 'เพิ่มเติม');
      expect(labels.videoKindLabel, 'วิดีโอ');
      expect(labels.mediaPositionPhrase(3, 10), '3 จาก 10');
      expect(labels.mediaImagePhrase(3, 10), 'รูปที่ 3 จาก 10');
      expect(labels.mediaVideoPhrase(3, 10), 'วิดีโอที่ 3 จาก 10');
    });

    test('the failed and unsupported texts read well with every built-in '
        'action name', () {
      final en = builtInLabelsFor(const Locale('en'));
      final th = builtInLabelsFor(const Locale('th'));
      List<String> namesOf(StratumLabels labels) => [
        labels.mediaViewerShare,
        labels.mediaViewerDownload,
        labels.mediaViewerCopy,
        labels.mediaViewerOpenWith,
        labels.mediaViewerOpenInNewTab,
        labels.deleteLabel,
      ];

      expect(namesOf(en).map(en.mediaViewerActionFailed), [
        'Share failed. Try again.',
        'Download failed. Try again.',
        'Copy failed. Try again.',
        'Open with failed. Try again.',
        'Open in new tab failed. Try again.',
        'Delete failed. Try again.',
      ]);
      expect(namesOf(th).map(th.mediaViewerActionFailed), [
        'แชร์ไม่สำเร็จ ลองอีกครั้ง',
        'ดาวน์โหลดไม่สำเร็จ ลองอีกครั้ง',
        'คัดลอกไม่สำเร็จ ลองอีกครั้ง',
        'เปิดด้วยไม่สำเร็จ ลองอีกครั้ง',
        'เปิดในแท็บใหม่ไม่สำเร็จ ลองอีกครั้ง',
        'ลบไม่สำเร็จ ลองอีกครั้ง',
      ]);
      expect(namesOf(en).map(en.mediaViewerActionUnsupported), [
        "Share doesn't work with this file.",
        "Download doesn't work with this file.",
        "Copy doesn't work with this file.",
        "Open with doesn't work with this file.",
        "Open in new tab doesn't work with this file.",
        "Delete doesn't work with this file.",
      ]);
      expect(namesOf(th).map(th.mediaViewerActionUnsupported), [
        'แชร์ใช้กับไฟล์นี้ไม่ได้',
        'ดาวน์โหลดใช้กับไฟล์นี้ไม่ได้',
        'คัดลอกใช้กับไฟล์นี้ไม่ได้',
        'เปิดด้วยใช้กับไฟล์นี้ไม่ได้',
        'เปิดในแท็บใหม่ใช้กับไฟล์นี้ไม่ได้',
        'ลบใช้กับไฟล์นี้ไม่ได้',
      ]);
    });

    test('every new viewer string has an English and a Thai entry', () {
      final en = builtInLabelsFor(const Locale('en'));
      final th = builtInLabelsFor(const Locale('th'));

      expect(en.mediaFilePhrase(3, 10), 'File 3 of 10');
      expect(th.mediaFilePhrase(3, 10), 'ไฟล์ที่ 3 จาก 10');
      expect(en.mediaViewerShare, 'Share');
      expect(th.mediaViewerShare, 'แชร์');
      expect(en.mediaViewerDownload, 'Download');
      expect(th.mediaViewerDownload, 'ดาวน์โหลด');
      expect(en.mediaViewerCopy, 'Copy');
      expect(th.mediaViewerCopy, 'คัดลอก');
      expect(en.mediaViewerOpenWith, 'Open with');
      expect(th.mediaViewerOpenWith, 'เปิดด้วย');
      expect(en.mediaViewerOpenInNewTab, 'Open in new tab');
      expect(th.mediaViewerOpenInNewTab, 'เปิดในแท็บใหม่');
      expect(en.mediaViewerSaved, 'Saved');
      expect(th.mediaViewerSaved, 'บันทึกแล้ว');
      expect(en.copiedLabel, 'Copied');
      expect(th.copiedLabel, 'คัดลอกแล้ว');
      expect(en.mediaViewerNoApp, 'No app opens this file');
      expect(th.mediaViewerNoApp, 'ไม่มีแอปที่เปิดไฟล์นี้ได้');
      expect(en.mediaViewerDeletePrompt, 'Delete this item?');
      expect(th.mediaViewerDeletePrompt, 'ลบรายการนี้ไหม');
      expect(en.mediaViewerEmptyFile, 'Empty file');
      expect(th.mediaViewerEmptyFile, 'ไฟล์ว่าง');
      expect(
        en.mediaViewerTooLong,
        'Showing the start only. This file is too long to show in full.',
      );
      expect(
        th.mediaViewerTooLong,
        'แสดงเฉพาะส่วนต้น ไฟล์ยาวเกินกว่าจะแสดงทั้งหมด',
      );
      expect(en.mediaViewerCannotPreview, 'Cannot preview');
      expect(th.mediaViewerCannotPreview, 'ไม่สามารถแสดงตัวอย่างได้');
      expect(en.mediaViewerPdfPage(2, 5), 'Page 2 of 5');
      expect(th.mediaViewerPdfPage(2, 5), 'หน้า 2 จาก 5');
    });

    test('ja, a language the table lacks, reads the English entries', () {
      final labels = builtInLabelsFor(const Locale('ja'));

      expect(labels.mediaViewerLabel, 'Media viewer');
      expect(labels.zoomInLabel, 'Zoom in');
      expect(labels.zoomOutLabel, 'Zoom out');
      expect(labels.nextLabel, 'Next');
      expect(labels.previousLabel, 'Previous');
      expect(labels.moreLabel, 'More');
      expect(labels.mediaPositionPhrase(3, 10), '3 of 10');
      expect(labels.mediaImagePhrase(3, 10), 'Image 3 of 10');
      expect(labels.mediaVideoPhrase(3, 10), 'Video 3 of 10');
    });
  });

  group('text toolbar strings', () {
    test('text toolbar labels read in English and Thai', () {
      final en = builtInLabelsFor(const Locale('en'));
      final th = builtInLabelsFor(const Locale('th'));
      final ja = builtInLabelsFor(const Locale('ja'));

      expect(en.cutLabel, 'Cut');
      expect(en.pasteLabel, 'Paste');
      expect(en.selectAllLabel, 'Select all');
      expect(en.textActionsLabel, 'Text actions');
      expect(th.cutLabel, 'ตัด');
      expect(th.pasteLabel, 'วาง');
      expect(th.selectAllLabel, 'เลือกทั้งหมด');
      expect(th.textActionsLabel, 'การทำงานกับข้อความที่เลือก');
      expect(ja.cutLabel, 'Cut');
      expect(ja.pasteLabel, 'Paste');
      expect(ja.selectAllLabel, 'Select all');
      expect(ja.textActionsLabel, 'Text actions');
    });
  });

  group('tag input strings', () {
    test('tag input strings read Thai under a Thai locale and English '
        'otherwise', () {
      final th = builtInLabelsFor(const Locale('th'));
      final ja = builtInLabelsFor(const Locale('ja'));

      expect(th.tagAddedLabel('a'), 'เพิ่ม a แล้ว');
      expect(th.tagDuplicateLabel('a'), 'มี a อยู่แล้ว');
      expect(th.selectedTagLabel('a'), 'a กด Backspace เพื่อลบ');
      expect(ja.tagAddedLabel('a'), 'Added a');
      expect(ja.tagDuplicateLabel('a'), 'a already added');
      expect(ja.selectedTagLabel('a'), 'a, press Backspace to remove');
    });
  });

  group('reorder handle strings', () {
    test('the reorder handle label reads Thai under a Thai locale and '
        'English otherwise', () {
      expect(
        builtInLabelsFor(const Locale('th')).reorderHandleLabel,
        'จัดลำดับ',
      );
      expect(
        builtInLabelsFor(const Locale('ja')).reorderHandleLabel,
        'Reorder',
      );
    });
  });

  group('pin input strings', () {
    test('pin input strings read Thai under a Thai locale and English '
        'otherwise', () {
      final th = builtInLabelsFor(const Locale('th'));
      final ja = builtInLabelsFor(const Locale('ja'));

      expect(th.pinCodeLengthLabel(6), 'รหัส 6 หลัก');
      expect(th.pinReferenceLabel('A1B2'), 'อ้างอิง: A1B2');
      expect(th.pinFilledCountLabel(3, 6), '3 จาก 6');
      expect(ja.pinCodeLengthLabel(6), '6-digit code');
      expect(ja.pinReferenceLabel('A1B2'), 'Reference: A1B2');
      expect(ja.pinFilledCountLabel(3, 6), '3 of 6');
    });
  });
}

String _googlePlay(StratumLabels labels) => labels.googlePlayBadgeLabel;
String _appStore(StratumLabels labels) => labels.appStoreBadgeLabel;
String _macAppStore(StratumLabels labels) => labels.macAppStoreBadgeLabel;
String _galaxyStore(StratumLabels labels) => labels.galaxyStoreBadgeLabel;
String _appGallery(StratumLabels labels) => labels.appGalleryBadgeLabel;
