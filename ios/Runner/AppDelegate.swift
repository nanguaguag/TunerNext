import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let platformChannel = FlutterMethodChannel(
      name: "de.moekadu.tuner/platform",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    platformChannel.setMethodCallHandler { call, result in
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
            let rootVC = UIApplication.shared.connectedScenes
              .compactMap { $0 as? UIWindowScene }
              .flatMap { $0.windows }
              .first { $0.isKeyWindow }?
              .rootViewController
            guard let presenter = rootVC else {
              result(false)
              return
            }
            let activityVC = UIActivityViewController(
              activityItems: [fileURL],
              applicationActivities: nil
            )
            if let popover = activityVC.popoverPresentationController {
              popover.sourceView = presenter.view
              popover.sourceRect = CGRect(
                x: presenter.view.bounds.midX,
                y: presenter.view.bounds.minY + 48,
                width: 1,
                height: 1
              )
            }
            presenter.present(activityVC, animated: true)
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
  }
}
