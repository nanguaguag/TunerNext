import AVFoundation
import Flutter
import UIKit

/// Low-latency streaming mono Float32 PCM sink backed by AVAudioEngine + AVAudioPlayerNode.
private final class IOSMetronomeAudioSession {
  private let engine = AVAudioEngine()
  private let player = AVAudioPlayerNode()
  private let format: AVAudioFormat
  private let sampleRate: Int
  private let maxInFlightBlocks = 3
  private let condition = NSCondition()
  private var inFlightBlocks = 0
  private var framesWritten: Int64 = 0
  private var framesPlayed: Int64 = 0
  private var lastHead: Int64 = 0
  private var startedPlayback = false
  private var lastMarkTime: CFAbsoluteTime = 0
  private var closed = false
  private var _queuedMs = 0
  private var configObserver: NSObjectProtocol?
  private var interruptionObserver: NSObjectProtocol?

  var queuedMs: Int {
    condition.lock()
    defer { condition.unlock() }
    return closed ? 0 : _queuedMs
  }

  init(sampleRate: Int) throws {
    guard
      sampleRate > 0,
      let format = AVAudioFormat(
        commonFormat: .pcmFormatFloat32,
        sampleRate: Double(sampleRate),
        channels: 1,
        interleaved: false
      )
    else {
      throw NSError(
        domain: "MetronomeAudio",
        code: -1,
        userInfo: [NSLocalizedDescriptionKey: "Unsupported PCM sample rate: \(sampleRate)"]
      )
    }
    self.sampleRate = sampleRate
    self.format = format

    let audioSession = AVAudioSession.sharedInstance()
    try audioSession.setCategory(.playback, mode: .default)
    try audioSession.setActive(true)

    engine.attach(player)
    engine.connect(player, to: engine.mainMixerNode, format: format)
    engine.prepare()
    try engine.start()

    configObserver = NotificationCenter.default.addObserver(
      forName: .AVAudioEngineConfigurationChange,
      object: engine,
      queue: nil
    ) { [weak self] _ in
      self?.handleConfigChange()
    }
    interruptionObserver = NotificationCenter.default.addObserver(
      forName: AVAudioSession.interruptionNotification,
      object: audioSession,
      queue: nil
    ) { [weak self] notification in
      guard
        let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
        let type = AVAudioSession.InterruptionType(rawValue: rawType)
      else { return }
      if type == .began {
        self?.close()
      }
    }
  }

  private func handleConfigChange() {
    condition.lock()
    let isClosed = closed
    let shouldPlay = startedPlayback
    condition.unlock()
    if isClosed { return }
    do {
      if !engine.isRunning {
        try engine.start()
      }
      if shouldPlay && !player.isPlaying {
        player.play()
      }
    } catch {
      close()
    }
  }

  func write(floatData: Data) -> Int64? {
    let frameCount = floatData.count / MemoryLayout<Float>.size
    if frameCount <= 0 {
      condition.lock()
      defer { condition.unlock() }
      return closed ? nil : lastHead
    }

    condition.lock()
    var stalledWaits = 0
    while !closed && inFlightBlocks >= maxInFlightBlocks {
      let signaled = condition.wait(until: Date(timeIntervalSinceNow: 0.25))
      if !signaled && !closed && inFlightBlocks >= maxInFlightBlocks {
        stalledWaits += 1
        condition.unlock()
        if !engine.isRunning {
          try? engine.start()
        }
        if startedPlayback && !player.isPlaying {
          player.play()
        }
        condition.lock()
        if stalledWaits >= 8 {
          condition.unlock()
          close()
          return nil
        }
      }
    }
    if closed {
      condition.unlock()
      return nil
    }

    guard let buffer = AVAudioPCMBuffer(
      pcmFormat: format,
      frameCapacity: AVAudioFrameCount(frameCount)
    ), let channelData = buffer.floatChannelData else {
      condition.unlock()
      return nil
    }
    buffer.frameLength = AVAudioFrameCount(frameCount)
    floatData.withUnsafeBytes { raw in
      if let base = raw.baseAddress {
        memcpy(channelData[0], base, frameCount * MemoryLayout<Float>.size)
      }
    }

    let isFirst = !startedPlayback
    if isFirst {
      startedPlayback = true
      lastMarkTime = CFAbsoluteTimeGetCurrent()
    }
    inFlightBlocks += 1
    framesWritten += Int64(frameCount)
    let writtenNow = framesWritten
    let playedNow = framesPlayed
    let prevHead = lastHead
    let markTime = lastMarkTime
    let inFlightNow = inFlightBlocks
    condition.unlock()

    player.scheduleBuffer(buffer, completionCallbackType: .dataPlayedBack) { [weak self] _ in
      self?.onBufferPlayed(frames: Int64(frameCount))
    }
    if isFirst && !player.isPlaying {
      player.play()
    }

    let elapsed = max(0.0, CFAbsoluteTimeGetCurrent() - markTime)
    let subBlock = min(Int64(frameCount), Int64(elapsed * Double(sampleRate)))
    let maxHeadForQueue = max(0, writtenNow - Int64(max(0, inFlightNow - 1)) * Int64(frameCount))
    let estimated = min(maxHeadForQueue, playedNow + subBlock)
    let head = min(writtenNow, max(prevHead, max(playedNow, estimated)))

    let queuedFrames = max(0, writtenNow - head)
    let queuedMsValue = Int((queuedFrames * 1000) / Int64(sampleRate))

    condition.lock()
    if closed {
      condition.unlock()
      return nil
    }
    lastHead = head
    _queuedMs = queuedMsValue
    condition.unlock()
    return head
  }

  private func onBufferPlayed(frames: Int64) {
    condition.lock()
    framesPlayed += frames
    lastMarkTime = CFAbsoluteTimeGetCurrent()
    if inFlightBlocks > 0 {
      inFlightBlocks -= 1
    }
    condition.signal()
    condition.unlock()
  }

  func close() {
    condition.lock()
    if closed {
      condition.unlock()
      return
    }
    closed = true
    inFlightBlocks = 0
    _queuedMs = 0
    condition.broadcast()
    condition.unlock()

    if let observer = configObserver {
      NotificationCenter.default.removeObserver(observer)
      configObserver = nil
    }
    if let observer = interruptionObserver {
      NotificationCenter.default.removeObserver(observer)
      interruptionObserver = nil
    }
    player.stop()
    engine.stop()
    engine.reset()
    try? AVAudioSession.sharedInstance().setActive(
      false,
      options: .notifyOthersOnDeactivation
    )
  }

  deinit {
    close()
  }
}

private final class IOSMetronomeOutput {
  private let writerQueue = DispatchQueue(
    label: "de.moekadu.tuner.metronome.writer",
    qos: .userInteractive
  )
  private let stateLock = NSLock()
  private var activeSession: IOSMetronomeAudioSession?

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "open":
      guard let rate = call.arguments as? Int, rate > 0 else {
        result(
          FlutterError(
            code: "metronome_audio",
            message: "Invalid sample rate",
            details: nil
          )
        )
        return
      }
      writerQueue.async {
        self.closeActive()
        do {
          let session = try IOSMetronomeAudioSession(sampleRate: rate)
          self.stateLock.lock()
          self.activeSession = session
          self.stateLock.unlock()
          DispatchQueue.main.async { result(nil) }
        } catch {
          DispatchQueue.main.async {
            result(
              FlutterError(
                code: "metronome_audio",
                message: error.localizedDescription,
                details: nil
              )
            )
          }
        }
      }

    case "write":
      let typedData: FlutterStandardTypedData?
      if let direct = call.arguments as? FlutterStandardTypedData {
        typedData = direct
      } else if let list = call.arguments as? [Any],
                let first = list.first as? FlutterStandardTypedData {
        typedData = first
      } else {
        typedData = nil
      }
      guard let payload = typedData else {
        result(
          FlutterError(
            code: "metronome_audio",
            message: "Expected Float32List PCM block",
            details: nil
          )
        )
        return
      }
      writerQueue.async {
        self.stateLock.lock()
        let session = self.activeSession
        self.stateLock.unlock()
        guard let session else {
          DispatchQueue.main.async { result(nil) }
          return
        }
        let head = session.write(floatData: payload.data)
        DispatchQueue.main.async {
          if let head {
            result(NSNumber(value: head))
          } else {
            result(nil)
          }
        }
      }

    case "close":
      closeActive()
      result(nil)

    case "info":
      stateLock.lock()
      let queued = activeSession?.queuedMs ?? 0
      stateLock.unlock()
      let version =
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        ?? "1.0.1"
      result([
        "vibrator": false,
        "queuedMs": queued,
        "audioApi": "AVAudioEngine",
        "version": version,
      ])

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func closeActive() {
    stateLock.lock()
    let session = activeSession
    activeSession = nil
    stateLock.unlock()
    session?.close()
  }
}

private final class IOSNoopStreamHandler: NSObject, FlutterStreamHandler {
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    return nil
  }
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let metronomeOutput = IOSMetronomeOutput()
  private let openedFileHandler = IOSNoopStreamHandler()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()

    let metronomeChannel = FlutterMethodChannel(
      name: "de.moekadu.tuner/metronome",
      binaryMessenger: messenger
    )
    metronomeChannel.setMethodCallHandler { [weak self] call, result in
      self?.metronomeOutput.handle(call, result: result)
    }

    let transportChannel = FlutterMethodChannel(
      name: "de.moekadu.tuner/transport",
      binaryMessenger: messenger
    )
    transportChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "source", "translations":
        let urlString =
          call.method == "source"
          ? "https://codeberg.org/thetwom/metronome"
          : "https://translate.codeberg.org/projects/metronome"
        guard let url = URL(string: urlString) else {
          result(false)
          return
        }
        DispatchQueue.main.async {
          UIApplication.shared.open(url, options: [:]) { success in
            result(success)
          }
        }
      case "begin":
        result(true)
      case "metadata", "end":
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let openedFileChannel = FlutterEventChannel(
      name: "de.moekadu.tuner/opened_file",
      binaryMessenger: messenger
    )
    openedFileChannel.setStreamHandler(openedFileHandler)

    let platformChannel = FlutterMethodChannel(
      name: "de.moekadu.tuner/platform",
      binaryMessenger: messenger
    )
    platformChannel.setMethodCallHandler { call, result in
      switch call.method {
      case "setDisplayOnLockScreen", "getSystemAccentColor", "getInitialOpenFile":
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
      case "decodeAudioFile", "decodeMetronomeSound":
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
        let soundClip = call.method == "decodeMetronomeSound"
        DispatchQueue.global(qos: .userInitiated).async {
          do {
            let (sampleRate, pcmData) = try Self.decodeAudioFileToMonoPcm16(
              path: path,
              soundClip: soundClip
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

  private static func decodeAudioFileToMonoPcm16(
    path: String,
    soundClip: Bool
  ) throws -> (Int, Data) {
    let url: URL
    if path.hasPrefix("file://"), let parsed = URL(string: path) {
      url = parsed
    } else {
      url = URL(fileURLWithPath: path)
    }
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
    let clipCutoffBytes = Int(sampleRate.rounded()) * 5 * 2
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
              CMSampleBufferInvalidate(sampleBuffer)
              reader.cancelReading()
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
      if soundClip && pcmData.count > clipCutoffBytes {
        reader.cancelReading()
        break
      }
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
