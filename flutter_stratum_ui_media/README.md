# flutter_stratum_ui_media

This package holds the audio and video engines for the media players of `flutter_stratum_ui`. It is opt-in: an app that
does not depend on it carries none of these engines. An app that does gets all of them, even if it only plays audio.

| Engine              | Version | What the engine supports                  |
|---------------------|---------|-------------------------------------------|
| `audioplayers`      | 6.8.1   | Audio on all six platforms                |
| `audio_session`     | ^0.2.4  | Telling of calls and headphones on phones |
| `video_player`      | 2.14.1  | Video on Android, iOS, macOS, and the web |
| `video_player_win`  | 3.3.2   | Video on Windows                          |
| `wakelock_plus`     | 1.8.2   | Keeping the screen on during a video      |

At these versions, the engines have been tried playing audio and video on macOS, in Chrome, on an iOS simulator, and on an
Android 16 phone.

The engine versions are exact. If your app asks for another version of an engine, its dependencies do not resolve.
`audio_session` takes any `0.2.x` from `0.2.4` on.

## Play audio

`AudioFileController` is a playback controller of `flutter_stratum_ui` for audio. Make one with its source, give it to a
player or call `play()`, and dispose of it:

```dart
final controller = AudioFileController(MediaSource.network(Uri.parse('https://example.com/episode.mp3')));
await controller.play();
```

It opens no engine and fetches nothing until the first `load()` or `play()`.

- It takes no request headers, and on the web no file path. It then fails with no retry, and a debug build reports why.
  Load the file in your app and pass `MediaSource.bytes`.
- Once none of this package's players plays, at an end, a failure, or `dispose`, the audio goes back to the app that had
  it. A paused player keeps it.
- For a web address, the engine's own log lines are dropped, since they print the whole address with any signature in it.
  There is no switch to turn them back on. A debug build reports why such an address failed, with the address cut to its
  origin.
- On iOS, macOS, and Linux each audio controller writes its `MediaSource.bytes` to a temporary file of its own, and deletes it
  at `dispose`; an app that ends without disposing leaves it to the system.
- On the web, a play on a page nobody pressed counts as refused after 3 seconds. On a pressed page it waits as long as
  the clip takes, and `pause()` ends the wait.
- A browser that refuses a play leaves the controller ready and paused. Call `play()` from a press.
- On Android and iOS it pauses when the app goes to the background, for a call or another app's sound, and when
  headphones disconnect. Nothing resumes by itself. On an Android phone, these engines set up this way paused when
  another app took the audio. A call, a short sound that only asks others to lower theirs, disconnected headphones, and
  all of iOS have not been tried.
- On macOS and iOS a broken file can load and then end at once, with no error. On Android it fails to load.
- A live stream, marked so with `MediaSource.network(uri, isLive: true)`, takes no seek. On Android a clip with no known
  length takes none either: the engine would never answer it.

## Play video

`VideoFileController` is a playback controller of `flutter_stratum_ui` for video, with a picture. Make one with its
source, give it to `StratumVideoPlayer`, and dispose of it:

```dart
final controller = VideoFileController(MediaSource.asset('assets/lesson.mp4'));
```

It opens no engine and fetches nothing until the first `load()` or `play()`. It takes `pausesOthers`, `captionTrack`,
and `onCaptionChanged`.

- On the web it takes no request headers and no file path. It then fails with no retry, and a debug build reports why.
  Load the file in your app and pass `MediaSource.bytes`.
- On Windows it takes request headers only for an `https` address on port 443, since the engine sends them there
  whatever the address says. Any other one fails with no retry: load the file in your app and pass `MediaSource.bytes`.
- An Android phone sends request headers with every request for the clip, also to another host that a playlist names.
  Send a token only with a playlist you trust.
- `MediaSource.bytes` becomes a temporary file of the controller's own, or in a browser a blob address. Both go at
  `dispose`, and after a failed load.
- A browser that refuses a play leaves the controller ready and paused. Call `play()` from a press. The engine loses
  the clip on any error, so an error before the clip first moves loads it again, paused; a broken clip then fails in
  that load.
- A browser that pauses a video by itself, as a media key does, leaves the controller paused.
- On Android and iOS it pauses when the app goes to the background, for a call or another app's sound, and when
  headphones disconnect. Nothing resumes by itself.
- A muted video leaves the audio to whatever plays it: another app's music goes on, and neither that nor a call pauses
  the clip. Unmuting one that plays takes the audio, and pauses it where the system refuses. A volume of 0 is not muted.
- While a video plays the screen stays on. On Android and the web the package holds it with `wakelock_plus`, and lets go
  at a pause, an end, a failure, and `dispose`; an app that holds the screen on itself with `wakelock_plus` is let go
  with it. On iOS, macOS, and Windows the engine does it.
- On Windows a file that loads with no length counts as failed, but not one marked live: a broken address marked live
  reads ready and never fails.
- A live stream, marked so with `MediaSource.network(uri, isLive: true)`, has no duration and takes no seek. Set it for
  each stream: on Android an unmarked one states the length of its first window as its duration.
- Elsewhere a clip with no known length has no duration and takes no seek. After its end, a play loads it again.
- Linux has no video engine. A controller is failed with no retry from the start, unless your app registers an engine of
  `video_player` before it makes the controller.
- A debug build reports why a load or a playback failed, with a web address cut to its origin.

Both controllers play a `MediaSource.network` address over `http`, `https`, `data`, or `blob`, and in a browser one
with no scheme, beside the page. A video on Android also takes `content` and `rtsp`. Any other scheme, such as
`file`, fails with no retry: pass a file as `MediaSource.file`, or load it in your app and pass `MediaSource.bytes`.

## Play clips in the media viewer

`MediaFilePlaybackFactory` makes the two controllers above for a widget that asks for them, such as the media viewer of
`flutter_stratum_ui`. Pass it and the viewer's video and audio items play in place:

```dart
await showMediaViewer(context, items: items, playbackFactory: const MediaFilePlaybackFactory());
```

The viewer makes a controller at the first play of a clip and disposes of it.

## Read caption files

`readCaptionTrack` turns the text of an SRT or a WebVTT file into the `MediaCaptionTrack` that a video controller takes.
Read the file in your app, as UTF-8 or whatever it is written in, and pass its text:

```dart
final captions = readCaptionTrack(text, label: 'English', language: const Locale('en'));
```

- A text whose first line says `WEBVTT` is read as WebVTT, any other as SRT.
- A cue that cannot be read, has no text, or does not end after its start is left out, and the rest is kept.
- In WebVTT a line holding `-->` ends a cue, as the standard says. In SRT only a `time --> time` line does.
- The text is read at once, on the thread that calls it. A real film's captions are quick to read; for a file you do
  not trust, cap its size or read it in another isolate, since megabytes of hostile text can hold the app for seconds.
- Text tags, styles, regions, comments, and cue positions are dropped: the player sets the look.
- A number reference such as `&#39;` becomes its character, and so do the names caption files use, such as `&amp;`
  and `&hellip;`. Any other name stays as written.

## Install

The package lives in the same repository as `flutter_stratum_ui`, so add it as a git dependency with its own path:

```yaml
dependencies:
  flutter_stratum_ui_media:
    git:
      url: <the repository you take flutter_stratum_ui from>
      path: flutter_stratum_ui_media
```

## Set up each platform

Windows and Linux have not been tried at all, so their steps below come from the engines' own notes.

### Android

The engines need Android SDK 24 or later, and `wakelock_plus` needs Java 17, Kotlin 2.2.0, Android Gradle Plugin 8.12.1,
and Gradle 8.13, or later.

To play from a web address, add this to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Android blocks plain `http`. To play from an `http` address, also set `android:usesCleartextTraffic="true"` on
`<application>`. Prefer `https`.

### iOS

The app needs iOS 15 or later.

iOS blocks plain `http`. Prefer `https`; for an `http` address, add the `NSAppTransportSecurity` entry that fits it to
`ios/Runner/Info.plist` (see
[Apple's documentation](https://developer.apple.com/documentation/bundleresources/information_property_list/nsapptransportsecurity)).
For a server on your own machine or local network, that is `NSAllowsLocalNetworking`.

Audio needs no background mode: it pauses when the app goes to the background.

`audio_session` needs no setting and no microphone key here: its microphone code is left out of a build unless you turn
it on (see [its iOS setup](https://pub.dev/packages/audio_session#ios-setup)). This package asks for no microphone.

On Android and iOS, the first load of a controller sets the app's shared `audio_session` up for music, in place of any
setup your app gave it, such as one for recording, and on iOS a muted video changes whether it mixes. Set yours up again
once the players are done.

### macOS

The app needs macOS 12 or later. A sandboxed app that plays from a web address needs the
`com.apple.security.network.client` entitlement, in both `macos/Runner/DebugProfile.entitlements` and
`macos/Runner/Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

Plain `http` needs the same `NSAppTransportSecurity` entry as on iOS, in `macos/Runner/Info.plist`.

### Web

Audio from another origin needs that server to send `Access-Control-Allow-Origin`, or it fails to load. Video does not.

### Windows

Video plays through Windows' own Media Foundation, so it plays the formats the installed codecs cover. HLS (`.m3u8`)
is not one of them.

With Visual Studio 2026, `audioplayers` needs the CMake policy `CMP0091`. In `windows/CMakeLists.txt`, add this line
between `cmake_minimum_required` and `project()`:

```cmake
cmake_policy(SET CMP0091 NEW)
```

The build downloads NuGet when Visual Studio does not have its NuGet package manager component.

If the build fails with an `MSB3073` error, run `flutter build windows` from a command line opened as Administrator.

### Linux

`audioplayers` builds against GStreamer. On Debian and Ubuntu:

```bash
sudo apt-get install libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev
```

On Fedora and RHEL:

```bash
sudo dnf install gstreamer1-devel gstreamer1-plugins-base-devel
```

On Arch:

```bash
sudo pacman -S gstreamer gst-libav gst-plugins-base gst-plugins-good
```

Some formats, such as `.m3u8`, also need the `good` and `bad` GStreamer plugins (`gstreamer1.0-plugins-good` and
`gstreamer1.0-plugins-bad` on Debian).

Linux gets no video engine from this package.
