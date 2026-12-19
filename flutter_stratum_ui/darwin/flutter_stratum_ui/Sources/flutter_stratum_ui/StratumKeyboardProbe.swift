#if os(iOS)
  import Flutter
  import GameController

  /// Reports on `stratum_ui/hardware_keyboard` whether a hardware keyboard is
  /// connected: `isKeyboardConnected` answers it, and `keyboardConnected`
  /// sends each change.
  ///
  /// Starts from `GCKeyboard.coalesced`, which stands for every connected
  /// keyboard, then takes a connect as true and a disconnect as false: the OS
  /// posts the disconnect of the last keyboard while `coalesced` may still be
  /// set. Sends only a change. Before iOS 14 no keyboard is reported. A
  /// simulator can report a keyboard that is not there.
  final class StratumKeyboardProbe: NSObject {
    static let channelName = "stratum_ui/hardware_keyboard"

    private let channel: FlutterMethodChannel
    private var observers: [NSObjectProtocol] = []
    private var isConnected = false

    private init(channel: FlutterMethodChannel) {
      self.channel = channel
    }

    static func register(with messenger: FlutterBinaryMessenger) -> StratumKeyboardProbe {
      let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
      let probe = StratumKeyboardProbe(channel: channel)
      channel.setMethodCallHandler { [weak probe] call, result in
        guard call.method == "isKeyboardConnected" else {
          result(FlutterMethodNotImplemented)
          return
        }
        result(probe?.answerIsConnected() ?? false)
      }
      probe.observe()
      return probe
    }

    deinit {
      for observer in observers { NotificationCenter.default.removeObserver(observer) }
    }

    /// Reads whether a keyboard is connected now, and keeps it as the value
    /// later changes are sent against.
    private func answerIsConnected() -> Bool {
      isConnected = Self.coalescedIsConnected
      return isConnected
    }

    private static var coalescedIsConnected: Bool {
      if #available(iOS 14.0, *) { return GCKeyboard.coalesced != nil }
      return false
    }

    private func observe() {
      guard #available(iOS 14.0, *) else { return }
      isConnected = Self.coalescedIsConnected
      let center = NotificationCenter.default
      observers = [
        center.addObserver(forName: .GCKeyboardDidConnect, object: nil, queue: .main) {
          [weak self] _ in self?.send(true)
        },
        center.addObserver(forName: .GCKeyboardDidDisconnect, object: nil, queue: .main) {
          [weak self] _ in self?.send(false)
        },
      ]
    }

    private func send(_ isNowConnected: Bool) {
      guard isNowConnected != isConnected else { return }
      isConnected = isNowConnected
      channel.invokeMethod("keyboardConnected", arguments: isNowConnected)
    }
  }
#endif
