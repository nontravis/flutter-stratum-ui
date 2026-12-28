import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow, NSWindowDelegate {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()

    self.delegate = self
    NotificationCenter.default.addObserver(
      forName: Notification.Name("StratumCloseQuestionAsked"), object: nil, queue: .main
    ) { [weak self] _ in self?.showForQuestion() }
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
}
