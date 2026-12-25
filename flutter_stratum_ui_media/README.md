# flutter_stratum_ui_media

This package holds the audio and video engines for the media players of `flutter_stratum_ui`. It is opt-in: an app that
does not depend on it carries none of these engines. An app that does gets all of them, even if it only plays audio.

| Engine              | Version | What the engine supports                  |
|---------------------|---------|-------------------------------------------|
| `audioplayers`      | 6.8.1   | Audio on all six platforms                |
| `video_player`      | 2.14.1  | Video on Android, iOS, macOS, and the web |
| `video_player_win`  | 3.3.2   | Video on Windows                          |
| `wakelock_plus`     | 1.8.2   | Keeping the screen on during a video      |

At these versions, the engines have been tried playing audio and video on macOS, in Chrome, and on an iOS simulator only.

The versions are exact. If your app asks for another version of an engine, its dependencies do not resolve.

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

An Android build works, but playback there has not been tried. Windows and Linux have not been tried at all, so their
steps below come from the engines' own notes.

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

For audio to play on while the app is behind another one, add the `audio` background mode to `ios/Runner/Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>
```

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
