import AVFoundation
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
      case "decodeAudioFile":
        guard
          let args = call.arguments as? [String: Any],
          let path = args["path"] as? String,
          !path.isEmpty
        else {
          result(
            FlutterError(
              code: "INVALID_ARGS",
              message: "Audio file path is required",
              details: nil
            )
          )
          return
        }
        DispatchQueue.global(qos: .userInitiated).async {
          do {
            let (sampleRate, pcmData) = try Self.decodeAudioFileToMonoPcm16(
              path: path
            )
            DispatchQueue.main.async {
              result([
                "sampleRate": sampleRate,
                "pcm16Bytes": FlutterStandardTypedData(bytes: pcmData),
              ])
            }
          } catch {
            DispatchQueue.main.async {
              result(
                FlutterError(
                  code: "DECODE_ERROR",
                  message: error.localizedDescription,
                  details: nil
                )
              )
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func decodeAudioFileToMonoPcm16(path: String) throws -> (Int, Data) {
    let url = URL(fileURLWithPath: path)
    let asset = AVURLAsset(url: url)
    guard let track = asset.tracks(withMediaType: .audio).first else {
      throw NSError(
        domain: "TunerAudioDecoder",
        code: -1,
        userInfo: [NSLocalizedDescriptionKey: "No audio track found in file"]
      )
    }

    var sampleRate = 44100.0
    if let desc = track.formatDescriptions.first {
      let audioDesc = desc as! CMAudioFormatDescription
      if let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(audioDesc) {
        if asbd.pointee.mSampleRate > 0 {
          sampleRate = asbd.pointee.mSampleRate
        }
      }
    }

    let reader = try AVAssetReader(asset: asset)
    let outputSettings: [String: Any] = [
      AVFormatIDKey: kAudioFormatLinearPCM,
      AVSampleRateKey: sampleRate,
      AVNumberOfChannelsKey: 1,
      AVLinearPCMBitDepthKey: 16,
      AVLinearPCMIsFloatKey: false,
      AVLinearPCMIsBigEndianKey: false,
      AVLinearPCMIsNonInterleaved: false,
    ]
    let output = AVAssetReaderAudioMixOutput(
      audioTracks: [track],
      audioSettings: outputSettings
    )
    output.alwaysCopiesSampleData = false
    guard reader.canAdd(output) else {
      throw NSError(
        domain: "TunerAudioDecoder",
        code: -2,
        userInfo: [NSLocalizedDescriptionKey: "Cannot attach AVAssetReader audio mix output"]
      )
    }
    reader.add(output)
    guard reader.startReading() else {
      throw reader.error ?? NSError(
        domain: "TunerAudioDecoder",
        code: -3,
        userInfo: [NSLocalizedDescriptionKey: "Failed to start AVAssetReader"]
      )
    }

    var pcmData = Data()
    let maxPcmBytes = 128 * 1024 * 1024
    while reader.status == .reading {
      guard let sampleBuffer = output.copyNextSampleBuffer() else { break }
      if let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) {
        let len = CMBlockBufferGetDataLength(blockBuffer)
        if len > 0 {
          var chunk = Data(count: len)
          let copyStatus = chunk.withUnsafeMutableBytes { ptr in
            CMBlockBufferCopyDataBytes(
              blockBuffer,
              atOffset: 0,
              dataLength: len,
              destination: ptr.baseAddress!
            )
          }
          if copyStatus == noErr {
            if pcmData.count + len > maxPcmBytes {
              throw NSError(
                domain: "TunerAudioDecoder",
                code: -5,
                userInfo: [NSLocalizedDescriptionKey: "Decoded PCM exceeds 128 MiB"]
              )
            }
            pcmData.append(chunk)
          }
        }
      }
      CMSampleBufferInvalidate(sampleBuffer)
    }

    if reader.status == .failed {
      throw reader.error ?? NSError(
        domain: "TunerAudioDecoder",
        code: -4,
        userInfo: [NSLocalizedDescriptionKey: "AVAssetReader failed during decoding"]
      )
    }
    return (Int(sampleRate.rounded()), pcmData)
  }
}
