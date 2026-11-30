import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let platformChannel = FlutterMethodChannel(
      name: "de.moekadu.tuner/platform",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )
    platformChannel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "setDisplayOnLockScreen", "getSystemAccentColor":
        result(nil)
      case "shareFile":
        guard
          let args = call.arguments as? [String: Any],
          let typedData = args["bytes"] as? FlutterStandardTypedData,
          !typedData.data.isEmpty
        else {
          result(
            FlutterError(
              code: "EMPTY_BYTES",
              message: "No data provided to share",
              details: nil
            )
          )
          return
        }
        let rawName = (args["fileName"] as? String) ?? "tuner_export.dat"
        let safeName = (rawName as NSString).lastPathComponent
        let shareName = safeName.isEmpty ? "tuner_export.dat" : safeName
        let shareDir = FileManager.default.temporaryDirectory
          .appendingPathComponent("share", isDirectory: true)
        do {
          try FileManager.default.createDirectory(
            at: shareDir,
            withIntermediateDirectories: true
          )
          let fileURL = shareDir.appendingPathComponent(shareName)
          try typedData.data.write(to: fileURL, options: .atomic)
          DispatchQueue.main.async {
            guard let view = self?.contentView else {
              result(false)
              return
            }
            var items: [Any] = [fileURL]
            if let text = args["text"] as? String, !text.isEmpty {
              items.append(text)
            }
            let picker = NSSharingServicePicker(items: items)
            let anchor = NSRect(
              x: max(12, view.bounds.width - 48),
              y: max(12, view.bounds.height - 48),
              width: 1,
              height: 1
            )
            picker.show(relativeTo: anchor, of: view, preferredEdge: .minY)
            result(true)
          }
        } catch {
          result(
            FlutterError(
              code: "SHARE_ERROR",
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
  }
}
