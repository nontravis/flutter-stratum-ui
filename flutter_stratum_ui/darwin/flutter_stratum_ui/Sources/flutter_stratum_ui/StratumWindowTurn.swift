#if os(iOS)
  import Flutter
  import UIKit

  /// Turns the window back on `stratum_ui/window_turn` once the app lifts a
  /// rotation lock.
  ///
  /// iOS then follows the way the device is held, but leaves the window as the
  /// lock had turned it while the device lies flat, so `turnBack` asks for the
  /// way it stood before: true for landscape, false for portrait. It locks
  /// nothing, and does nothing before iOS 16.
  final class StratumWindowTurn: NSObject {
    static let channelName = "stratum_ui/window_turn"

    private let registrar: FlutterPluginRegistrar

    private init(registrar: FlutterPluginRegistrar) {
      self.registrar = registrar
    }

    static func register(
      with messenger: FlutterBinaryMessenger, registrar: FlutterPluginRegistrar
    ) -> StratumWindowTurn {
      let turn = StratumWindowTurn(registrar: registrar)
      FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
        .setMethodCallHandler { [weak turn] call, result in
          guard call.method == "turnBack", let isLandscape = call.arguments as? Bool else {
            result(FlutterMethodNotImplemented)
            return
          }
          turn?.turnBack(isLandscape: isLandscape)
          result(nil)
        }
      return turn
    }

    /// Whether the device is held a way its window can stand; an iPhone's
    /// window never stands upside down.
    private static var followsDevice: Bool {
      let device = UIDevice.current
      if device.orientation == .portraitUpsideDown { return device.userInterfaceIdiom != .phone }
      return device.orientation.isValidInterfaceOrientation
    }

    private func turnBack(isLandscape: Bool) {
      guard #available(iOS 16.0, *),
        !Self.followsDevice,
        let scene = registrar.viewController?.view.window?.windowScene
      else { return }
      scene.requestGeometryUpdate(
        .iOS(interfaceOrientations: isLandscape ? .landscape : .portrait))
    }
  }
#endif
