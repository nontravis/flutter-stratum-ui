# flutter_stratum_ui_media_actions

Ready actions and a PDF previewer for the media viewer of `flutter_stratum_ui`. It is opt-in: an app that does not
depend on it carries none of its plugins.

## Install

The package lives in the same repository as `flutter_stratum_ui`, so add it as a git dependency with its own path:

```yaml
dependencies:
  flutter_stratum_ui_media_actions:
    git:
      url: <the repository you take flutter_stratum_ui from>
      path: flutter_stratum_ui_media_actions
```

Each action reports how it ended in a Toast, so the app needs a `StratumToastHost` above the viewer.
`StratumApplication` places one by default. An app that sets up `StratumThemeApplication` itself wraps the child in
`MaterialApp.builder` in `StratumToastHost(child: child!)`. Without a host the action still runs and shows nothing,
and only a debug build reports the missing host.

List the actions you want on the viewer:

```dart
showMediaViewer(
  context,
  items: items,
  actions: [
    MediaViewerActions.download(),
    MediaViewerActions.share(),
    MediaViewerActions.copy(),
    MediaViewerActions.openWith(),
  ],
);
```

List them in this order, then your own actions, and Delete last. The bar draws the first two actions the item can take, so
Download and Share get those places, and the rest go into More.

To show PDF files inside the viewer, list the previewer too: `previewers: const [MediaViewerPdfPreviewer()]`.

An action shows only on an item that carries a file. A failure goes to `FlutterError.onError`, marked `silent` when the
file or the reader caused it (a refused file, a refused permission, your loader failing), so a crash reporter can leave
those out. A report can hold paths, file names, and addresses, so scrub it before it leaves the device; a refused launch
of another app, a share sheet that fails, and an error of the file system are reported by their error code alone.

## Download

`MediaViewerActions.download()` saves the file by the platform's own route:

| Platform              | Picture or video     | Any other file       |
|-----------------------|----------------------|----------------------|
| Android               | Gallery              | Downloads            |
| iOS                   | Photos               | Document picker      |
| macOS, Windows, Linux | Save As dialog       | Save As dialog       |
| Web                   | Browser download     | Browser download     |

The file is saved under the last part of the item's name, without control, invisible, or text-direction characters, and
with each line break or run of spaces cut to one space. Characters and
names that Windows refuses are replaced, and a long name is cut to 255 bytes. A name with no extension gets one from its
MIME type. A picture, video, audio, or PDF file whose extension belongs to another kind of file gets the right one added, so
`holiday.hta` sent as `image/gif` is saved as `holiday.hta.gif`; text files keep the name they came with.

On macOS, Windows, and Linux a file given by its path reaches the Save As dialog as a temporary copy, removed once the
dialog closes, so picking the file itself as the target cannot empty it. Saving such a file therefore needs room for it
twice, once in the temporary folder (held in memory on many Linux systems) and once where it is saved. A copy left
behind because the app closed while the dialog was open is removed by a later save, a day or more on.

The `mimeType` you declare names a missing extension and picks the route. It never reaches the system: the type handed on
comes from the final extension, else it is `application/octet-stream`, so a file named `holiday.jpg` is never saved as an
app. On the web only a picture, video, audio, or PDF type goes to the browser, and SVG goes as
`application/octet-stream`, so a web view that opens the file instead of saving it cannot run it.

A saved file may come from a stranger. On Windows the action marks it as downloaded from the internet, so the system
warns before it runs it; a drive that keeps no such mark still saves the file. A sandboxed macOS app gets the same from
the system.

It ends in a "Saved" Toast, in nothing when the dialog is cancelled, or in an error Toast with Retry.

### iOS

Add to `ios/Runner/Info.plist`:

```xml
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Saves pictures and videos to your library.</string>
```

### Android

The `file_saver` plugin adds `INTERNET`, and `WRITE_EXTERNAL_STORAGE` up to Android 9, to your app's merged manifest.

On Android 9 and below, saving needs the `WRITE_EXTERNAL_STORAGE` permission, granted at run time. Your app asks for
it; the action does not, and without it the save ends in the error Toast. Android 10 and later need no permission.

### macOS

A sandboxed app needs the `com.apple.security.files.user-selected.read-write` entitlement to write the file the Save
As dialog picks. Add it to `DebugProfile.entitlements` and `Release.entitlements`.

An app without the sandbox marks no saved file, so Gatekeeper does not check what a stranger sent. Set
`LSFileQuarantineEnabled` in `macos/Runner/Info.plist`:

```xml
<key>LSFileQuarantineEnabled</key>
<true/>
```

## Copy

`MediaViewerActions.copy()` puts the item's file on the clipboard. It ends in a "Copied" Toast, or in an error Toast
with Retry.

| Item                                    | In an app             | On the web                                   |
|-----------------------------------------|-----------------------|----------------------------------------------|
| Picture                                 | A picture; on Linux, the file | A picture                            |
| UTF-8 text within the limit             | Text                  | Text                                         |
| Text over the limit, or not UTF-8       | The file              | Hidden, or "doesn't work with this file"     |
| Empty text file                         | The file              | "Copy doesn't work with this file." Toast    |
| Picture that does not decode            | The file              | "Copy doesn't work with this file." Toast    |
| Anything else (PDF, clip, document, …)  | The file              | Hidden                                       |

A browser lets a page put only text, HTML, and PNG pictures on the clipboard for other apps, so Copy hides for every
other file there, and on a page the browser gives no clipboard, such as one served over plain `http` from another
machine.

The text limit is 256 KiB on Android, which drops a longer clipboard without saying so, and 8 MiB elsewhere. On the web
Copy hides for a longer text when the size is known, from the bytes or from your `byteSize`.

A picture is copied as PNG on every platform, and only after it has decoded. An animated picture copies its first frame.
On Android and iOS a picture over 16 megapixels is copied smaller, since a larger one can run the app out of memory. Off
the web, a side longer than 8192 pixels is cut to that, with the other in proportion. A picture that the viewer's decode
budget refuses (over 256 MiB decoded, or a format whose header it cannot read) does not decode. In an app the budget
holds for the size the system's decoder finds too, whatever the header names; a browser gives no such size. On the web
the action writes through the browser's own clipboard and waits for the answer, so a refusal, for example without permission, ends
in the error Toast.

### The file itself

The clipboard points at a private copy of the file under the cleaned name that Download uses, never at your own file, so
it pastes into a folder or an app that takes files. Which phone apps take a pasted file is up to them; many take pictures
only. Programs copy too, as Download saves them. On Windows the copy is marked as downloaded from the internet, and on
macOS it is quarantined, so the system warns before it runs one; a copy that takes no mark is still copied.

On Windows the action empties the clipboard first, since the plugin would leave what was copied before beside the file,
and an editor would paste that. On Windows and Linux it then reads the clipboard back, and
tries again for about half a second, since another app may hold the clipboard for a moment. It shows the error Toast when
the clipboard answers without the file; the clipboard may be empty by then on Windows. A clipboard that took the write
and can never be asked counts as copied, and is reported silently. On iOS the plugin fails for a
file it cannot open, but nothing checks that the pasteboard then took it. A copy that cannot be made, such as a path file that is gone,
leaves the clipboard as it was.

On Windows the copy's name is cut further, keeping its extension, so that its whole path stays one that other programs
open; Open with and Share cut theirs the same way.

The copy sits in a private temporary folder, on Android in your app's cache folder. The next Copy of a file removes it,
and so do `MediaViewerActions.removeOpenedCopies()` and, a day or more on, a later Share or save. A paste after that
finds no file. So call `removeOpenedCopies()` at app start, at sign-out, and after a delete, but not right after a Copy.

### Setup: the pasteboard plugin

Copying a file on Android and iOS needs a `pasteboard` change that no release holds yet, so this package takes the plugin
from its repository. An app that also lists `pasteboard` from pub.dev does not resolve; add this to the app's
`pubspec.yaml` until a release holds the change:

```yaml
dependency_overrides:
  pasteboard:
    git:
      url: https://github.com/MixinNetwork/flutter-plugins.git
      ref: 1b781a2b6ffb61f1d2541fc91c98a3870186f5a1
      path: packages/pasteboard
```

### Android

The plugin hands a copied picture or file over through a file provider. Add it inside `<application>` in
`android/app/src/main/AndroidManifest.xml`:

```xml
<provider
    android:name="androidx.core.content.FileProvider"
    android:authorities="${applicationId}.provider"
    android:exported="false"
    android:grantUriPermissions="true">
    <meta-data
        android:name="android.support.FILE_PROVIDER_PATHS"
        android:resource="@xml/provider_paths" />
</provider>
```

and create `android/app/src/main/res/xml/provider_paths.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<paths xmlns:android="http://schemas.android.com/apk/res/android">
    <cache-path name="copied_pictures" path="." />
</paths>
```

The plugin writes each copied picture to the root of your app's cache folder and deletes none of them, so they stay
until the system or your app clears the cache. A copied file sits in a folder of its own there. The provider above therefore has to map the whole cache folder. It is not
exported, but any code of yours that builds a URI for it from outside input could hand out any file in that folder.

### Windows

The plugin passes a copied picture through a file in the temporary folder, which stays there when the copy fails.

## Open with

`MediaViewerActions.openWith()` opens a copy of the file in another app, and on the web opens the file in a new browser
tab. It shows on the top bar, and as a button on
each page that cannot show the whole file: the cannot-preview card, a video or audio file with no cover, and a text cut
short.

| Platform              | How it opens                                                             |
|-----------------------|--------------------------------------------------------------------------|
| Android               | The default app for the type its extension names, or a choice of apps    |
| iOS                   | A preview with a share button, or the "Open in" menu for a type without  |
| macOS, Windows, Linux | The default app for the type                                             |
| Web                   | A new browser tab, under the name "Open in new tab"                      |

On Android an extension that neither the plugin nor this package knows is offered to every app that opens files.

The next sections are about apps; the web has [its own](#web).

It ends in nothing when the file opened, in a "No app opens this file" Toast, or in an error Toast with Retry. Linux
gives no reason when it opens nothing, so there every refusal reads as "No app opens this file".

It hides for a file that would run, install, or lead to a program on any platform, such as `.exe`, `.bat`, `.js`, `.py`,
`.sh`, `.lnk`, `.dmg`, or `.apk`, judged by the cleaned name the file would get. It also hides for a name that ends up
with no extension, since the system would judge that file by its content. Linux judges an extension it does not know the
same way, so there Open with shows only for known document, picture, video, and audio extensions, and a Windows program
under such a name ends in the "Open with doesn't work with this file." Toast. Download still saves all of these.

Some files that open can hold code. A web page (`.html`, `.htm`, `.mht`) and an SVG picture open in a browser, which
runs their script or can show a fake sign-in page. An Office document can hold macros: the types made for them (`.docm`,
`.xlsm`), the old formats (`.doc`, `.xls`, `.ppt`), and OpenDocument files (`.odt`, `.ods`, `.odp`). It opens in the
office app, which asks first only where the copy carries the internet mark. Linux has no such mark. There a web page, an
SVG picture, `.docm`, and `.xlsm` hide, while the old formats and OpenDocument files open. A page or an SVG picture
named `.png`, or another extension Linux knows two types for, can still open as what it is. If your app takes files from
people it does not trust, refuse them before you give the viewer the file.

The other app gets a copy under the cleaned name that Download uses, never your own file, so what the reader edits there
does not come back. The copy sits in a private temporary folder. It goes when nothing opened it, and at the next Open
with otherwise. Until then it outlives its item: deleting the item in the viewer, or signing out, leaves it. Remove it
yourself at app start, at sign-out, and after a delete:

```dart
await MediaViewerActions.removeOpenedCopies();
```

The call removes the copies Share and Copy made too. It leaves a copy that is opening at that moment, and does nothing
on the web. A Share, and on macOS, Windows, and Linux a Download of a file given by its path, also removes the copies older
than a day.

On Windows the copy is marked as downloaded from the internet, and a copy that takes no mark does not open. On macOS it
is quarantined; there the system marks what a sandboxed app writes, and a copy that takes no mark still opens. Android,
iOS, and Linux have no such mark.

### Android

The `open_filex` plugin adds `READ_EXTERNAL_STORAGE` (up to Android 12L), `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, and
`READ_MEDIA_AUDIO` to your app's merged manifest. Open with needs none of them, since its copy sits in the app's own
folder, and Google Play asks an app to justify the media ones. When nothing else in your app needs them, remove them in
`android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" tools:node="remove" />
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" tools:node="remove" />
    <uses-permission android:name="android.permission.READ_MEDIA_VIDEO" tools:node="remove" />
    <uses-permission android:name="android.permission.READ_MEDIA_AUDIO" tools:node="remove" />
</manifest>
```

The plugin also adds a file provider of its own, which is not exported but maps the whole file system. Build no URI for
it from outside input.

### iOS

The plugin needs iOS 13 or later. It answers only once the reader closes the preview or the menu, and never when iOS can
show neither. The action therefore waits 2 seconds and then ends with no Toast, so a file that no app takes can end with
nothing shown.

### Web

The action reads "Open in new tab" (Thai "เปิดในแท็บใหม่"); your `label`, or the viewer's `openWithLabel`, replaces it.
It shows for these files only:

| File        | The tab gets                                                                                      |
|-------------|---------------------------------------------------------------------------------------------------|
| Picture     | JPEG, PNG, GIF, or WebP, by the bytes the file starts with; HEIC and HEIF hide                    |
| PDF         | `application/pdf`, when the file starts as a PDF                                                  |
| Video, audio | The type its extension names, else `video/mp4` or `audio/mpeg`, when the browser may play it     |
| Text        | `text/plain; charset=utf-8`, whatever the text is: XML, JSON, or code                             |

A video or audio file of a type the browser says it cannot play hides the action, since the browser would download it
and leave the tab empty: in Chrome that is `.mov`, `.avi`, and `.opus`, among others. A file of a type the browser says
it may play, and then cannot, shows the browser's own message.

HTML and SVG never open, since their scripts would run in your app's own origin. The type never comes from your
`mimeType`. The programs that hide in an app, such as `.js` and `.py`, open here as plain text, which runs nothing.

The tab opens at the press, before the file is read, since a browser blocks a later one. It stays empty until the file
is ready, and has no way back to your app's page. It closes when the file does not load, and when a picture or a PDF does
not start as one, which ends in the "Open in new tab doesn't work with this file." Toast. A blocked tab ends in an error
Toast with Retry. A tab the reader closed while the file loaded ends with no Toast. The file's address is released at
the next open once its tab is closed, else with your app's page. A tab that goes on to a site sending
`Cross-Origin-Opener-Policy`, or to any other site when your app sends that header, counts as closed, so going Back in
it then shows the browser's error page.

## Share

`MediaViewerActions.share()` opens the platform's share sheet with the file.

| Platform | What opens                                                                              |
|----------|-----------------------------------------------------------------------------------------|
| Android  | The system's share sheet                                                                |
| iOS      | The share sheet; on an iPad it points at the Share button, or at More                   |
| macOS    | The share menu, at the Share button, or at More                                         |
| Windows  | The share window, on Windows 10 version 1809 or later; an older one shares no files      |
| Linux    | Hidden, since Linux has no share sheet for files                                        |
| Web      | The browser's share sheet; hidden for a file the browser says it cannot share           |

It ends in nothing when the file was shared or the sheet was closed, or in an error Toast with Retry. Windows does not
tell how its window closed. On a Windows older than 10 version 1809 every Share ends in the "Share doesn't work with this
file." Toast, with no Retry.

The file goes under the cleaned name that Download uses, with the type its final extension names, never the `mimeType`
you declare. Share also shows for the programs, scripts, and names with no extension that Open with hides: a share sheet
runs nothing, and the reader picks who gets the file, as with a Download. The copy carries the internet mark on Windows
and macOS where the drive keeps one, but whether the receiver's file keeps it is up to the receiving app. If your app
takes files from people it does not trust, refuse them before you give the viewer the file.

### The copy

The receiving app gets a copy in a private temporary folder, never your own file. On iOS, macOS, and Windows that app
may read it after the sheet closes, so the copy stays through later shares. It goes when the sheet fails, when the reader
closes the macOS menu without picking anything, at the first Share a day or more later, and when you call
`MediaViewerActions.removeOpenedCopies()`. Call that at app start, at sign-out, and after a delete, but not right after a
Share, since the receiving app may still be reading.

### Android

The `share_plus` plugin brings its own file provider, so there is nothing to add to your manifest. It needs Java 17,
Kotlin 2.2, Android Gradle Plugin 8.12.1, and Gradle 8.13, or later.

The plugin shares a second copy, in the `share_plus` folder of your app's cache folder, and removes it only at the next
share. `removeOpenedCopies()` removes that folder too, with whatever your app last shared through `share_plus` itself.

### iOS

The sheet offers "Save Image" for a picture, which needs the `NSPhotoLibraryAddUsageDescription` key that Download needs
too. The sheet draws a small preview only of a picture that is safe to decode.

### Web

Browsers share files only on a page served over `https` or from `localhost`. Each browser also keeps its own list of the
types it shares. Share hides when the browser says it cannot share a type. Chrome may say it can and then refuse, for
example a `.zip` or an Office file: there Share shows, and a press ends in the "Share doesn't work with this file." Toast.

A browser opens its sheet only for a few seconds after a press. A file that loads for longer ends in the error Toast,
and its Retry shares the file already loaded. Share never turns into a download.

## PDF preview

`MediaViewerPdfPreviewer()` shows a PDF file's pages in one vertical scroll, with the viewer's own zoom, keys, scrollbar,
and drag to close. The item's `preview`, or the spinner with no `preview`, stays until the first page has drawn. Without the previewer, a PDF
shows the cannot-preview card.

It draws with PDFium through `pdfrx`. A script, a form action, or a link in the file does nothing, and nothing in the
file reaches the network. Text in a font the file does not carry draws in one of PDFium's built-in Latin fonts, so such
Thai, Chinese, Japanese, or Korean text may be missing.

These files show the cannot-preview card instead: one that needs a password, is broken or cut short, has no page or more
than 200,000, or whose first page does not draw. So does one with a compressed part, other than a picture, that inflates
to over 32 MiB, or whose parts inflate to over 256 MiB together. That check catches the plain case only, and does not run
on the web.

The thumbnail strip shows the first page once the file has been opened in the viewer. Until then it shows the item's
`preview`, else a file mark: the strip opens no PDF on its own.

All PDF pages on screen share 16 megapixels (64 MB), so a very large page draws coarser. Zooming in draws the part in
view sharp again.

### Keep the engine current

PDFium is native code that reads the file inside your app, with no sandbox around it. A flaw in it gives a crafted PDF
your app's data and rights, and new flaws are published about every month. Your app resolves its own version of `pdfrx`,
so keep it current: run `flutter pub upgrade pdfrx pdfrx_engine pdfium_dart pdfium_flutter`, and release when it moves.

`pdfrx` 3.8.2 holds PDFium 158.0.8125.0 on Android, iOS, macOS, Windows, and Linux, and 149.0.7811.0 on the web, where
the browser's own sandbox is around it. Both are older than 159.0.8154.107, which fixes published flaws that a crafted
PDF can use. Until `pdfrx` ships a newer one, list the previewer only for files from people your app trusts, or check
the files on a server first.

### Files made to stall

PDFium reads one file at a time for the whole app, and nothing can stop it. A small file can be built to keep it busy for
hours. The previewer gives up on a file after 15 seconds and shows the card, but PDFium still holds one processor core, and
no other PDF opens until it finishes or the app restarts. Pages of a PDF already open that have not drawn yet stay blank
until then.

PDFium's memory can also grow the whole time, and nothing here limits it. On a phone the system may end your app when it
grows too far. If your app shows PDF files from people it does not trust, check them on a server first.

### Build

PDFium adds about 3 to 7 MB per platform. A build needs a C compiler (Developer Mode as well on Windows) and downloads
PDFium from GitHub once. iOS needs version 15 or later, and macOS version 12 or later.

### Web

The engine ships with your app: `flutter build web` puts `pdfium.wasm`, `pdfium_worker.js`, and `pdfium_client.js` in
`assets/packages/pdfrx/assets/`, and the browser loads them from there when the first PDF opens, about 5 MB. No other
address is used. To serve them from elsewhere, set `Pdfrx.pdfiumWasmModulesUrl` or a
`<meta name="pdfium-wasm-module-url">` tag. A content security policy has to allow `worker-src blob:` and
`script-src 'wasm-unsafe-eval'`.
