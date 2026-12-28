#if os(macOS)
  import AppKit
  import FlutterMacOS

  /// Answers on `stratum_ui/app_window` whether the app has an open window, and
  /// passes on that a question about closing the app waits in it.
  ///
  /// `hasOpenWindow` counts a minimized window, and one hidden with the app.
  /// `closeQuestionAsked` posts `StratumCloseQuestionAsked`, which only the
  /// lines an app adds to its own runner listen to.
  final class StratumWindowProbe: NSObject {
    static let channelName = "stratum_ui/app_window"
    static let closeQuestionAsked = Notification.Name("StratumCloseQuestionAsked")

    private weak var registrar: FlutterPluginRegistrar?

    private init(registrar: FlutterPluginRegistrar) {
      self.registrar = registrar
    }

    static func register(
      with messenger: FlutterBinaryMessenger, registrar: FlutterPluginRegistrar
    ) -> StratumWindowProbe {
      let probe = StratumWindowProbe(registrar: registrar)
      FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
        .setMethodCallHandler { [weak probe] call, result in
          switch call.method {
          case "hasOpenWindow":
            result(probe?.hasOpenWindow ?? false)
          case "closeQuestionAsked":
            NotificationCenter.default.post(name: closeQuestionAsked, object: nil)
            result(nil)
          default:
            result(FlutterMethodNotImplemented)
          }
        }
      return probe
    }

    private var hasOpenWindow: Bool {
      guard let window = registrar?.view?.window else { return false }
      return window.isVisible || window.isMiniaturized || NSApp.isHidden
    }
  }
#endif
