import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationDidFinishLaunching(_ notification: Notification) {
    let appIcon =
      NSImage(named: NSImage.Name("AppIcon"))
      ?? Bundle.main.url(forResource: "AppIcon", withExtension: "icns")
      .flatMap(NSImage.init(contentsOf:))
    if let appIcon {
      NSApplication.shared.applicationIconImage = appIcon
    }
    super.applicationDidFinishLaunching(notification)
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}
