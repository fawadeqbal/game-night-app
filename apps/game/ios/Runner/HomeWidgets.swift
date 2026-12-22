import Flutter
import UIKit
import WidgetKit

/// The widgets on the Home Screen and the Lock Screen, for
/// `phone_home_widgets.dart`. The app draws each as a few pictures, one for
/// each time it changes by itself.
final class HomeWidgets {
  private let channel: FlutterMethodChannel
  private let work = DispatchQueue(label: "home widgets", qos: .utility)

  init(_ messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "game_night/widgets", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "placed":
        self?.placed(result)
      case "show":
        self?.show(call.arguments as? [String: Any] ?? [:], result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func placed(_ result: @escaping FlutterResult) {
    guard WidgetPictures.isOpen else { return result([]) }
    let scale = Double(UIScreen.main.scale)
    let work = self.work
    WidgetCenter.shared.getCurrentConfigurations { found in
      let widgets = (try? found.get()) ?? []
      work.async {
        // Two of a kind and a size show the same.
        var all: [String: [String: Any]] = [:]
        for widget in widgets {
          guard let shape = HomeWidgets.shape(of: widget.family) else { continue }
          let key = "\(widget.kind)-\(shape.name)"
          all[key] = [
            "key": key,
            "kind": widget.kind,
            "width": shape.width,
            "height": shape.height,
            "scale": scale,
            "rounded": false,
            "plain": shape.width == 0,
            "sign": WidgetPictures.sign(of: key),
          ]
        }
        // An empty answer may be a failure, and pictures are cheap to keep.
        if !all.isEmpty { WidgetPictures.keepOnly(Set(all.keys)) }
        let answer = Array(all.values)
        DispatchQueue.main.async { result(answer) }
      }
    }
  }

  /// The largest of each, in points. Smaller phones have the same shapes.
  private static func shape(of family: WidgetFamily) -> (name: String, width: Double, height: Double)? {
    switch family {
    case .systemSmall: return ("small", 170, 170)
    case .systemMedium: return ("medium", 364, 170)
    case .systemLarge: return ("large", 364, 382)
    default: break
    }
    if #available(iOS 16.0, *), family == .accessoryCircular || family == .accessoryRectangular {
      return ("lock", 0, 0)
    }
    return nil
  }

  private func show(_ given: [String: Any], _ result: @escaping FlutterResult) {
    guard let key = given["key"] as? String, let sign = given["sign"] as? String,
      let pictures = given["pictures"] as? [[String: Any]]
    else { return result(nil) }
    work.async {
      var images: [String: Data] = [:]
      do {
        let all = try pictures.enumerated().map { at, picture -> WidgetPictures.Picture in
          // The pictures become files, and their names stay.
          var plain = picture.filter { !($0.value is NSNull) }
          for name in ["light", "dark"] {
            guard let image = plain[name] as? FlutterStandardTypedData else { continue }
            images["\(name)\(at).png"] = image.data
            plain[name] = "\(name)\(at).png"
          }
          let json = try JSONSerialization.data(withJSONObject: plain)
          return try JSONDecoder().decode(WidgetPictures.Picture.self, from: json)
        }
        try WidgetPictures.save(key, sign: sign, pictures: all, images: images)
        if let kind = key.split(separator: "-").first {
          WidgetCenter.shared.reloadTimelines(ofKind: String(kind))
        }
        DispatchQueue.main.async { result(nil) }
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: "pictures", message: error.localizedDescription, details: nil))
        }
      }
    }
  }
}
