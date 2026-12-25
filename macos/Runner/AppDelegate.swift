import Cocoa
import FlutterMacOS

final class MacIncomingFileHub: NSObject, FlutterStreamHandler {
  static let shared = MacIncomingFileHub()

  private let lock = NSLock()
  private var initialEvent: [String: Any]?
  private var initialDelivered = false
  private var eventSink: FlutterEventSink?
  private var pendingEvents: [[String: Any]] = []

  func handleOpenURLs(_ urls: [URL]) {
    for url in urls {
      DispatchQueue.global(qos: .userInitiated).async {
        let event = Self.readFileEvent(url: url)
        DispatchQueue.main.async {
          self.deliver(event)
        }
      }
    }
  }

  func takeInitialOpenFile() -> [String: Any]? {
    lock.lock()
    defer { lock.unlock() }
    if initialDelivered {
      return nil
    }
    initialDelivered = true
    let event = initialEvent
    initialEvent = nil
    return event
  }

  private func deliver(_ event: [String: Any]) {
    lock.lock()
    if !initialDelivered && initialEvent == nil && eventSink == nil {
      initialEvent = event
      lock.unlock()
      return
    }
    if let sink = eventSink {
      lock.unlock()
      sink(event)
    } else {
      pendingEvents.append(event)
      lock.unlock()
    }
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    lock.lock()
    eventSink = events
    let queued = pendingEvents
    pendingEvents.removeAll()
    lock.unlock()
    for event in queued {
      events(event)
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    lock.lock()
    eventSink = nil
    lock.unlock()
    return nil
  }

  private static func readFileEvent(url: URL) -> [String: Any] {
    let accessed = url.startAccessingSecurityScopedResource()
    defer {
      if accessed {
        url.stopAccessingSecurityScopedResource()
      }
    }
    do {
      let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
      if let size = attrs[.size] as? NSNumber, size.intValue > 2 * 1024 * 1024 {
        return ["error": "Text import exceeds 2 MiB"]
      }
      let data = try Data(contentsOf: url)
      if data.count > 2 * 1024 * 1024 {
        return ["error": "Text import exceeds 2 MiB"]
      }
      let name = url.lastPathComponent.isEmpty ? "import.txt" : url.lastPathComponent
      return [
        "name": name,
        "bytes": FlutterStandardTypedData(bytes: data),
      ]
    } catch {
      return ["error": error.localizedDescription]
    }
  }
}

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

  override func application(_ application: NSApplication, open urls: [URL]) {
    MacIncomingFileHub.shared.handleOpenURLs(urls)
  }

  override func application(_ sender: NSApplication, openFiles filenames: [String]) {
    let urls = filenames.map { URL(fileURLWithPath: $0) }
    MacIncomingFileHub.shared.handleOpenURLs(urls)
    sender.reply(toOpenOrPrint: .success)
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}
