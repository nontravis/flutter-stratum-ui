# flutter_stratum_ui_media_actions

Ready actions for the media viewer of `flutter_stratum_ui`. It is opt-in: an app that does not depend on it carries
none of its plugins.

## Install

The package lives in the same repository as `flutter_stratum_ui`, so add it as a git dependency with its own path:

```yaml
dependencies:
  flutter_stratum_ui_media_actions:
    git:
      url: <the repository you take flutter_stratum_ui from>
      path: flutter_stratum_ui_media_actions
```

List the actions you want on the viewer:

```dart
showMediaViewer(
  context,
  items: items,
  actions: [MediaViewerActions.download()],
);
```

An action shows only on an item that carries a file.

## Download

`MediaViewerActions.download()` saves the file by the platform's own route:

| Platform              | Picture or video     | Any other file       |
|-----------------------|----------------------|----------------------|
| Android               | Gallery              | Downloads            |
| iOS                   | Photos               | Document picker      |
| macOS, Windows, Linux | Save As dialog       | Save As dialog       |
| Web                   | Browser download     | Browser download     |

It ends in a "Saved" Toast, in nothing when the dialog is cancelled, or in an error Toast with Retry.

### iOS

Add to `ios/Runner/Info.plist`:

```xml
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Saves pictures and videos to your library.</string>
```

### Android

On Android 9 and below, saving needs the `WRITE_EXTERNAL_STORAGE` permission, granted at run time. Your app asks for
it; the action does not, and without it the save ends in the error Toast. Android 10 and later need no permission.

### macOS

A sandboxed app needs the `com.apple.security.files.user-selected.read-write` entitlement to write the file the Save
As dialog picks. Add it to `DebugProfile.entitlements` and `Release.entitlements`.
