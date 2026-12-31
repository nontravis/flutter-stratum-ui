#if os(iOS)
  import Flutter
  import UIKit
#elseif os(macOS)
  import AppKit
  import FlutterMacOS
#endif

// WORKAROUND: Flutter fills MediaQueryData.displayCornerRadii only on
// Android API 31+ (flutter/packages/flutter/lib/src/widgets/media_query.dart:816-817
// at 3.47.7). Flutter issue #189746 asks for iOS 26 and is open; its PR
// #189963 closed unmerged. Remove the iOS branch when Flutter fills it there;
// remove the scope and probe once macOS is covered too.
/// Reads the screen corner radii through public APIs only and streams them
/// on `stratum_ui/screen_radius`.
final class StratumRadiusProbe: NSObject, FlutterStreamHandler {
  static let channelName = "stratum_ui/screen_radius"

  private let registrar: FlutterPluginRegistrar
  private var sink: FlutterEventSink?
  private var observers: [NSObjectProtocol] = []
  private var hasSent = false
  private var lastSent: [String: Double]?
  #if os(iOS)
    private var cornerView: UIView?
  #endif

  private init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
  }

  deinit { stop() }

  static func register(
    with messenger: FlutterBinaryMessenger, registrar: FlutterPluginRegistrar
  ) -> StratumRadiusProbe {
    let probe = StratumRadiusProbe(registrar: registrar)
    FlutterEventChannel(name: channelName, binaryMessenger: messenger).setStreamHandler(probe)
    return probe
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    #if os(iOS)
      if #available(iOS 26.0, *) {
        attachCornerView()
        // The Flutter view may reach its window, or move to another one, later.
        observers = [UIWindow.didBecomeVisibleNotification, UIWindow.didBecomeKeyNotification].map {
          NotificationCenter.default.addObserver(forName: $0, object: nil, queue: .main) {
            [weak self] _ in self?.attachCornerView()
          }
        }
      } else {
        send(nil)
      }
    #elseif os(macOS)
      send(windowRadii())
      // The registrar's own view window, never every window (`object: nil`).
      observers = [
        NotificationCenter.default.addObserver(
          forName: NSWindow.didResizeNotification, object: registrar.view?.window, queue: .main
        ) { [weak self] _ in
          guard let self else { return }
          self.send(self.windowRadii())
        }
      ]
    #endif
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    stop()
    return nil
  }

  private func stop() {
    observers.forEach(NotificationCenter.default.removeObserver)
    observers = []
    #if os(iOS)
      cornerView?.removeFromSuperview()
      cornerView = nil
    #endif
    sink = nil
    hasSent = false
    lastSent = nil
  }

  /// Sends the four radii in points, or nil where no public API reports them.
  private func send(_ radii: [String: Double]?) {
    guard !hasSent || radii != lastSent else { return }
    hasSent = true
    lastSent = radii
    sink?(radii)
  }

  #if os(iOS)
    /// Puts the corner view in the Flutter view's window, or in the key window
    /// while the Flutter view has none.
    @available(iOS 26.0, *)
    private func attachCornerView() {
      guard
        let window = registrar.viewController?.viewIfLoaded?.window ?? Self.keyWindow,
        cornerView?.superview !== window
      else { return }
      cornerView?.removeFromSuperview()
      let view = StratumCornerView(frame: window.bounds) { [weak self] in self?.send($0) }
      window.insertSubview(view, at: 0)
      cornerView = view
    }

    private static var keyWindow: UIWindow? {
      UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap(\.windows).first(where: \.isKeyWindow)
    }
  #elseif os(macOS)
    private func windowRadii() -> [String: Double]? {
      guard #available(macOS 27.0, *) else { return nil }
      // The registrar's own view window, never `NSApplication.shared.keyWindow`,
      // which is nil while the app is inactive.
      // AppKit rounds a content view as its window without a corner
      // configuration, so this view needs none.
      guard
        let view = registrar.view?.window?.contentView,
        let r = view.effectiveCornerRadii
      else { return nil }
      return [
        "topLeft": Double(r.topLeft),
        "topRight": Double(r.topRight),
        "bottomLeft": Double(r.bottomLeft),
        "bottomRight": Double(r.bottomRight),
      ]
    }
  #endif
}

#if os(iOS)
  /// Reports the corner radii of the window it fills, and draws nothing.
  ///
  /// `effectiveRadius(corner:)` answers from the view's own corner
  /// configuration, which a window lacks, so it reads 0 on the window itself.
  @available(iOS 26.0, *)
  private final class StratumCornerView: UIView {
    private let onRadii: ([String: Double]) -> Void

    init(frame: CGRect, onRadii: @escaping ([String: Double]) -> Void) {
      self.onRadii = onRadii
      super.init(frame: frame)
      autoresizingMask = [.flexibleWidth, .flexibleHeight]
      isUserInteractionEnabled = false
      accessibilityElementsHidden = true
      cornerConfiguration = .corners(radius: .containerConcentric())
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    // UIKit runs this again when a radius read in it changes.
    override func layoutSubviews() {
      super.layoutSubviews()
      onRadii([
        "topLeft": Double(effectiveRadius(corner: .topLeft)),
        "topRight": Double(effectiveRadius(corner: .topRight)),
        "bottomLeft": Double(effectiveRadius(corner: .bottomLeft)),
        "bottomRight": Double(effectiveRadius(corner: .bottomRight)),
      ])
    }
  }
#endif
