import AVFoundation
import Flutter
import UIKit

/// Reads a QR code for `phone_code_scanner.dart`.
final class CodeScanner {
  private let calls: FlutterMethodChannel

  init(_ messenger: FlutterBinaryMessenger) {
    calls = FlutterMethodChannel(name: "game_night/code_scanner", binaryMessenger: messenger)
    calls.setMethodCallHandler { [weak self] call, result in
      guard call.method == "scan" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let words = call.arguments as? [String: String] ?? [:]
      self?.scan(cancel: words["cancel"] ?? "", result)
    }
  }

  private func scan(cancel: String, _ result: @escaping FlutterResult) {
    AVCaptureDevice.requestAccess(for: .video) { isAllowed in
      DispatchQueue.main.async {
        guard isAllowed else {
          result(FlutterError(code: "refused", message: nil, details: nil))
          return
        }
        guard let screen = CodeScannerScreen(cancel: cancel, onDone: { result($0) }),
          let top = CodeScanner.top
        else {
          result(FlutterError(code: "scan", message: "no camera", details: nil))
          return
        }
        top.present(screen, animated: true)
      }
    }
  }

  private static var top: UIViewController? {
    let windows = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    var top = windows.first(where: \.isKeyWindow)?.rootViewController
    while let next = top?.presentedViewController { top = next }
    return top
  }
}

/// The camera, until it sees a QR code or the player goes back.
private final class CodeScannerScreen: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
  private let session = AVCaptureSession()
  private let work = DispatchQueue(label: "game_night.code_scanner")
  private let picture: AVCaptureVideoPreviewLayer
  private let cancel: String
  private var onDone: ((String?) -> Void)?

  /// Nil without a camera, as in the simulator.
  init?(cancel: String, onDone: @escaping (String?) -> Void) {
    guard let camera = AVCaptureDevice.default(for: .video),
      let input = try? AVCaptureDeviceInput(device: camera), session.canAddInput(input)
    else { return nil }
    session.addInput(input)
    picture = AVCaptureVideoPreviewLayer(session: session)
    picture.videoGravity = .resizeAspectFill
    self.cancel = cancel
    self.onDone = onDone
    super.init(nibName: nil, bundle: nil)
    let output = AVCaptureMetadataOutput()
    guard session.canAddOutput(output) else { return nil }
    session.addOutput(output)
    output.setMetadataObjectsDelegate(self, queue: .main)
    output.metadataObjectTypes = [.qr]
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) { nil }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .black
    view.layer.addSublayer(picture)
    var look = UIButton.Configuration.filled()
    look.title = cancel
    look.cornerStyle = .capsule
    look.buttonSize = .large
    look.baseBackgroundColor = .white
    look.baseForegroundColor = .black
    let button = UIButton(
      configuration: look, primaryAction: UIAction { [weak self] _ in self?.finish(nil) })
    button.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(button)
    NSLayoutConstraint.activate([
      button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      button.bottomAnchor.constraint(
        equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
    ])
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    picture.frame = view.bounds
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    work.async { [session] in session.startRunning() }
  }

  /// Also when it was swiped away.
  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    work.async { [session] in session.stopRunning() }
    onDone?(nil)
    onDone = nil
  }

  func metadataOutput(
    _: AVCaptureMetadataOutput, didOutput found: [AVMetadataObject], from _: AVCaptureConnection
  ) {
    if let text = found.lazy.compactMap({ ($0 as? AVMetadataMachineReadableCodeObject)?.stringValue })
      .first
    {
      finish(text)
    }
  }

  private func finish(_ text: String?) {
    onDone?(text)
    onDone = nil
    dismiss(animated: true)
  }
}
