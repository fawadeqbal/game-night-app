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

  private var sounds: Sounds?
  private var close: CloseRadio?
  private var scanner: CodeScanner?
  private var widgets: HomeWidgets?

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "Sounds") {
      sounds = Sounds(registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "CloseRadio") {
      close = CloseRadio(registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "CodeScanner") {
      scanner = CodeScanner(registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "HomeWidgets") {
      widgets = HomeWidgets(registrar.messenger())
    }
  }
}

/// Short sounds without a delay. They play over music from other apps, and are
/// quiet when the phone's silent switch is on.
final class Sounds: NSObject {
  /// As many as may overlap of one sound.
  private static let atOnce = 3

  private let registrar: FlutterPluginRegistrar
  private let channel: FlutterMethodChannel
  private var players: [String: [AVAudioPlayer]] = [:]
  private var next: [String: Int] = [:]

  init(_ registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
    channel = FlutterMethodChannel(
      name: "game_night/sounds", binaryMessenger: registrar.messenger())
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "load":
        (call.arguments as? [String])?.forEach { self?.load($0) }
        result(nil)
      case "play":
        if let arguments = call.arguments as? [String: Any],
          let file = arguments["file"] as? String
        {
          self?.play(file, volume: (arguments["volume"] as? Double) ?? 1)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func load(_ file: String) {
    guard players[file] == nil,
      let path = Bundle.main.path(forResource: registrar.lookupKey(forAsset: file), ofType: nil)
    else { return }
    let url = URL(fileURLWithPath: path)
    players[file] = (0..<Sounds.atOnce).compactMap { _ in
      let player = try? AVAudioPlayer(contentsOf: url)
      player?.prepareToPlay()
      return player
    }
  }

  private func play(_ file: String, volume: Double) {
    guard let all = players[file], !all.isEmpty else { return }
    let session = AVAudioSession.sharedInstance()
    // Voice has its own category, which must stay while it is on.
    if session.category != .ambient && session.category != .playAndRecord {
      try? session.setCategory(.ambient, options: [.mixWithOthers])
    }
    let at = (next[file] ?? 0) % all.count
    next[file] = at + 1
    let player = all[at]
    player.volume = Float(volume)
    player.currentTime = 0
    player.play()
  }
}
