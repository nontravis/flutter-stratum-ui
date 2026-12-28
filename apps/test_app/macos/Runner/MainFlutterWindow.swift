import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow, NSWindowDelegate {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    enableFlutterSemantics()

    self.delegate = self
    NotificationCenter.default.addObserver(
      forName: Notification.Name("StratumCloseQuestionAsked"), object: nil, queue: .main
    ) { [weak self] _ in self?.showForQuestion() }

    super.awakeFromNib()
  }

  // Shows a minimized or hidden window, so the question is seen.
  private func showForQuestion() {
    NSApp.unhide(nil)
    if isMiniaturized { deminiaturize(nil) }
    makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  // Asks Flutter before the window closes: a refused quit keeps the window.
  func windowShouldClose(_ sender: NSWindow) -> Bool {
    NSApp.terminate(nil)
    return false
  }

  // Puts the engine in the state a screen-reader user's app is in, so XCTest
  // and raw AX clients can read the semantics tree with VoiceOver off.
  //
  // WORKAROUND: Flutter's macOS engine enables semantics only on this private AppKit notification; remove when the
  // macOS embedder exposes a public semantics switch.
  private func enableFlutterSemantics() {
    NotificationCenter.default.post(
      name: Notification.Name(
        "NSApplicationDidChangeAccessibilityEnhancedUserInterfaceNotification"),
      object: NSApp,
      userInfo: ["AXEnhancedUserInterface": true])
  }
}
