import Foundation

/// The pictures the app drew for its widgets. The app writes them and the
/// widgets read them, from the one folder both can reach.
enum WidgetPictures {
  private static let group = "group.dev.fawadiqbal.gameNight"
  private static let about = "about.json"

  struct Place: Codable {
    let left, top, width, height: Double
  }

  struct Link: Codable {
    let left, top, width, height: Double
    let location: String

    var place: Place { Place(left: left, top: top, width: width, height: height) }
  }

  struct Clock: Codable {
    let left, top, width, height: Double
    let until: Double

    var place: Place { Place(left: left, top: top, width: width, height: height) }
  }

  /// For the Lock Screen, which has no pictures.
  struct Facts: Codable {
    let title: String
    let detail: String
    let share: Double
    let until: Double?
  }

  /// What a widget shows from a time on, until the next one.
  struct Picture: Codable {
    let from: Double
    let says: String
    let location: String
    let rtl: Bool
    let links: [Link]
    let clock: Clock?
    let facts: Facts?
    var light: String?
    var dark: String?
  }

  private struct About: Codable {
    let sign: String
    let pictures: [Picture]
  }

  /// Null when the phone doesn't let the app share a folder, such as after a
  /// tool signed it without. Some of them give the folder another name and say
  /// so in the app.
  private static let root: URL? = {
    let renamed = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] ?? []
    let files = FileManager.default
    return ([group] + renamed).lazy
      .compactMap { files.containerURL(forSecurityApplicationGroupIdentifier: $0) }
      .first?.appendingPathComponent("home_widgets", isDirectory: true)
  }()

  static var isOpen: Bool { root != nil }

  private static func read(_ key: String) -> About? {
    guard let file = root?.appendingPathComponent(key).appendingPathComponent(about),
      let data = try? Data(contentsOf: file)
    else { return nil }
    return try? JSONDecoder().decode(About.self, from: data)
  }

  /// What the app gave with them, to know whether they are still right.
  static func sign(of key: String) -> String { read(key)?.sign ?? "" }

  /// In the order they come.
  static func of(_ key: String) -> [Picture] { read(key)?.pictures ?? [] }

  static func file(_ name: String, of key: String) -> URL? {
    root?.appendingPathComponent(key).appendingPathComponent(name)
  }

  /// `images` are PNG files by their names.
  static func save(_ key: String, sign: String, pictures: [Picture], images: [String: Data]) throws {
    guard let root else { return }
    let files = FileManager.default
    let next = root.appendingPathComponent("\(key).new", isDirectory: true)
    try? files.removeItem(at: next)
    try files.createDirectory(at: next, withIntermediateDirectories: true)
    for (name, image) in images {
      try image.write(to: next.appendingPathComponent(name))
    }
    try JSONEncoder().encode(About(sign: sign, pictures: pictures))
      .write(to: next.appendingPathComponent(about))
    let place = root.appendingPathComponent(key, isDirectory: true)
    try? files.removeItem(at: place)
    try files.moveItem(at: next, to: place)
  }

  /// Those of widgets that were taken away go.
  static func keepOnly(_ keys: Set<String>) {
    guard let root else { return }
    let files = FileManager.default
    for old in (try? files.contentsOfDirectory(atPath: root.path)) ?? [] where !keys.contains(old) {
      try? files.removeItem(at: root.appendingPathComponent(old))
    }
  }
}
