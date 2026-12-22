import CoreBluetooth
import CoreMotion
import Flutter

/// Bluetooth for `phone_close_radio.dart`: this phone shows a code, sees the
/// codes of others and how strong they are, and hands them a few bytes. It also
/// feels when the phone is knocked.
///
/// It decides nothing. `CloseRadio.kt` does the same on Android, and the two
/// understand each other: an iPhone can only show its code as a name.
final class CloseRadio: NSObject {
  static let service = CBUUID(string: "ab748fc1-f215-4a3f-afc2-d79e97ad246b")
  static let door = CBUUID(string: "dbb2e996-8b32-4124-847a-d2e24b70ab33")
  private static let patience: TimeInterval = 6

  private let calls: FlutterMethodChannel
  private var sink: FlutterEventSink?

  /// Made on the first question that needs them, because making them is what
  /// asks the player.
  private var looker: CBCentralManager?
  private var shower: CBPeripheralManager?
  private var asking: FlutterResult?

  private var code: String?
  private var starting: FlutterResult?
  private var hasDoor = false
  private var phones: [String: CBPeripheral] = [:]
  private var links: [UUID: Link] = [:]
  private let knocks = Knocks()

  /// The way to another phone. Opens with the first bytes and stays.
  private final class Link {
    var door: CBCharacteristic?
    var bytes = Data()
    var waiting: FlutterResult?
    var tooLate: Timer?
  }

  init(_ messenger: FlutterBinaryMessenger) {
    calls = FlutterMethodChannel(name: "game_night/close_radio", binaryMessenger: messenger)
    super.init()
    FlutterEventChannel(name: "game_night/close_radio/events", binaryMessenger: messenger)
      .setStreamHandler(self)
    calls.setMethodCallHandler { [weak self] call, result in self?.answer(call, result) }
  }

  private func answer(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any] ?? [:]
    let code = arguments["code"] as? String ?? ""
    switch call.method {
    case "access":
      result(access)
    case "askAccess":
      askAccess(result)
    case "start":
      start(code, result)
    case "stop":
      rest()
      result(nil)
    case "say":
      let bytes = (arguments["bytes"] as? FlutterStandardTypedData)?.data ?? Data()
      say(bytes, to: code, result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func failure(_ why: String) -> FlutterError {
    FlutterError(code: "close", message: why, details: nil)
  }

  // MARK: What the player allows

  private var access: String {
    switch CBManager.authorization {
    case .notDetermined: return "mustAsk"
    case .denied, .restricted: return "refused"
    default: break
    }
    switch looker?.state {
    case .poweredOff: return "off"
    case .unsupported: return "missing"
    default: return "ready"
    }
  }

  /// Also waits for Bluetooth to say whether it is on, which it does only
  /// after it is asked for.
  private func askAccess(_ result: @escaping FlutterResult) {
    if let looker, looker.state != .unknown, looker.state != .resetting {
      result(access)
      return
    }
    asking?(access)
    asking = result
    wake()
  }

  private func wake() {
    if looker == nil {
      looker = CBCentralManager(
        delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
    }
    if shower == nil {
      shower = CBPeripheralManager(
        delegate: self, queue: .main, options: [CBPeripheralManagerOptionShowPowerAlertKey: false])
    }
  }

  // MARK: Showing and looking

  private func start(_ code: String, _ result: @escaping FlutterResult) {
    starting?(CloseRadio.failure("started again"))
    self.code = code
    starting = result
    wake()
    show()
    look()
    knocks.start { [weak self] in self?.sink?(["what": "knocked"]) }
  }

  private func look() {
    guard code != nil, let looker, looker.state == .poweredOn, !looker.isScanning else { return }
    looker.scanForPeripherals(
      withServices: [CloseRadio.service],
      options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
  }

  private func show() {
    guard let code, let shower else { return }
    switch shower.state {
    case .poweredOn: break
    case .unknown, .resetting: return
    default:
      starting?(CloseRadio.failure("not on"))
      starting = nil
      return
    }
    if !hasDoor {
      let service = CBMutableService(type: CloseRadio.service, primary: true)
      service.characteristics = [
        CBMutableCharacteristic(
          type: CloseRadio.door, properties: .write, value: nil, permissions: .writeable)
      ]
      shower.add(service)
      hasDoor = true
    }
    shower.stopAdvertising()
    shower.startAdvertising([
      CBAdvertisementDataServiceUUIDsKey: [CloseRadio.service],
      CBAdvertisementDataLocalNameKey: code,
    ])
  }

  private func rest() {
    code = nil
    knocks.stop()
    starting?(CloseRadio.failure("stopped"))
    starting = nil
    for phone in phones.values {
      close(phone, "stopped")
    }
    phones = [:]
    if looker?.state == .poweredOn { looker?.stopScan() }
    if shower?.state == .poweredOn {
      shower?.stopAdvertising()
      shower?.removeAllServices()
    }
    hasDoor = false
  }

  // MARK: Handing over bytes

  /// One at a time to each phone. Dart waits for the answer.
  private func say(_ bytes: Data, to code: String, _ result: @escaping FlutterResult) {
    guard let phone = phones[code], let looker, looker.state == .poweredOn else {
      result(CloseRadio.failure("not seen"))
      return
    }
    let link = links[phone.identifier] ?? Link()
    guard link.waiting == nil else {
      result(CloseRadio.failure("busy"))
      return
    }
    links[phone.identifier] = link
    link.bytes = bytes
    link.waiting = result
    link.tooLate = Timer.scheduledTimer(withTimeInterval: CloseRadio.patience, repeats: false) {
      [weak self] _ in self?.close(phone, "no answer")
    }
    if let door = link.door {
      phone.writeValue(bytes, for: door, type: .withResponse)
    } else {
      phone.delegate = self
      looker.connect(phone)
    }
  }

  private func close(_ phone: CBPeripheral, _ why: String) {
    guard let link = links.removeValue(forKey: phone.identifier) else { return }
    link.tooLate?.invalidate()
    link.waiting?(CloseRadio.failure(why))
    link.waiting = nil
    if looker?.state == .poweredOn { looker?.cancelPeripheralConnection(phone) }
  }
}

extension CloseRadio: FlutterStreamHandler {
  func onListen(withArguments _: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
    sink = eventSink
    return nil
  }

  func onCancel(withArguments _: Any?) -> FlutterError? {
    sink = nil
    return nil
  }
}

extension CloseRadio: CBCentralManagerDelegate, CBPeripheralDelegate {
  func centralManagerDidUpdateState(_ central: CBCentralManager) {
    guard central.state != .unknown, central.state != .resetting else { return }
    asking?(access)
    asking = nil
    look()
  }

  func centralManager(
    _: CBCentralManager, didDiscover phone: CBPeripheral, advertisementData: [String: Any],
    rssi: NSNumber
  ) {
    let shown = advertisementData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data]
    let code =
      shown?[CloseRadio.service].flatMap { String(data: $0, encoding: .utf8) }
      ?? advertisementData[CBAdvertisementDataLocalNameKey] as? String
    // 127 stands for "could not tell".
    guard let code, rssi.intValue < 0 else { return }
    phones[code] = phone
    sink?(["what": "seen", "code": code, "strength": rssi.intValue])
  }

  func centralManager(_: CBCentralManager, didConnect phone: CBPeripheral) {
    phone.discoverServices([CloseRadio.service])
  }

  func centralManager(_: CBCentralManager, didFailToConnect phone: CBPeripheral, error: Error?) {
    close(phone, error?.localizedDescription ?? "not connected")
  }

  func centralManager(
    _: CBCentralManager, didDisconnectPeripheral phone: CBPeripheral, error: Error?
  ) {
    close(phone, error?.localizedDescription ?? "closed")
  }

  func peripheral(_ phone: CBPeripheral, didDiscoverServices _: Error?) {
    guard let service = phone.services?.first(where: { $0.uuid == CloseRadio.service }) else {
      close(phone, "no services")
      return
    }
    phone.discoverCharacteristics([CloseRadio.door], for: service)
  }

  func peripheral(
    _ phone: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error _: Error?
  ) {
    guard let link = links[phone.identifier],
      let door = service.characteristics?.first(where: { $0.uuid == CloseRadio.door })
    else {
      close(phone, "no door")
      return
    }
    link.door = door
    if link.waiting != nil { phone.writeValue(link.bytes, for: door, type: .withResponse) }
  }

  func peripheral(
    _ phone: CBPeripheral, didWriteValueFor _: CBCharacteristic, error: Error?
  ) {
    if let error {
      close(phone, error.localizedDescription)
      return
    }
    guard let link = links[phone.identifier] else { return }
    link.tooLate?.invalidate()
    link.waiting?(nil)
    link.waiting = nil
  }

  func peripheral(_ phone: CBPeripheral, didModifyServices _: [CBService]) {
    close(phone, "changed")
  }
}

extension CloseRadio: CBPeripheralManagerDelegate {
  func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
    if peripheral.state != .poweredOn { hasDoor = false }
    show()
  }

  func peripheralManagerDidStartAdvertising(_: CBPeripheralManager, error: Error?) {
    starting?(error.map { CloseRadio.failure($0.localizedDescription) })
    starting = nil
  }

  func peripheralManager(
    _ peripheral: CBPeripheralManager, didReceiveWrite requests: [CBATTRequest]
  ) {
    guard let first = requests.first else { return }
    for request in requests {
      if let bytes = request.value, request.offset == 0 {
        sink?(["what": "heard", "bytes": FlutterStandardTypedData(bytes: bytes)])
      }
    }
    peripheral.respond(to: first, withResult: .success)
  }
}

/// A knock is over in a moment: the push on the phone changes a lot from one
/// look to the next. Walking and turning a phone change it slowly.
private final class Knocks {
  /// In g, as on Android.
  private static let hard = 0.7
  /// The same knock shakes the phone for a while.
  private static let rest: TimeInterval = 0.7

  private let motion = CMMotionManager()
  private var last: CMAcceleration?
  private var restUntil: TimeInterval = 0

  func start(_ onKnock: @escaping () -> Void) {
    guard motion.isAccelerometerAvailable, !motion.isAccelerometerActive else { return }
    motion.accelerometerUpdateInterval = 0.01
    motion.startAccelerometerUpdates(to: .main) { [weak self] look, _ in
      guard let self, let look else { return }
      let now = look.acceleration
      defer { self.last = now }
      guard let last = self.last, look.timestamp >= self.restUntil else { return }
      let jump = max(abs(now.x - last.x), abs(now.y - last.y), abs(now.z - last.z))
      guard jump >= Knocks.hard else { return }
      self.restUntil = look.timestamp + Knocks.rest
      onKnock()
    }
  }

  func stop() {
    motion.stopAccelerometerUpdates()
    last = nil
    restUntil = 0
  }
}
