import SwiftUI
import WidgetKit

/// Opens the app at a place in it.
private func link(_ location: String) -> URL? { URL(string: "gamenight://\(location)") }

struct HomeWidgetView: View {
  let entry: PictureEntry

  @Environment(\.widgetFamily) private var family

  var body: some View {
    shown
      .widgetURL(link(entry.picture?.location ?? (entry.kind == "play" ? "/play" : "/")))
      .onWidgetGround()
  }

  @ViewBuilder private var shown: some View {
    switch family {
    case .accessoryCircular: CircularView(entry: entry)
    case .accessoryRectangular: RectangularView(entry: entry)
    default:
      if entry.isSample {
        SampleView(kind: entry.kind, family: family)
      } else if let picture = entry.picture {
        PictureView(key: entry.key, picture: picture)
      } else {
        StartView(isPlay: entry.kind == "play")
      }
    }
  }
}

extension View {
  /// Newer versions of iOS want to know what lies behind a widget.
  @ViewBuilder fileprivate func onWidgetGround() -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(for: .widget) { Color.clear }
    } else {
      self
    }
  }
}

extension Image {
  /// In its own colours, also on a tinted Home Screen.
  @ViewBuilder fileprivate func inFullColor() -> some View {
    if #available(iOS 18.0, *) {
      resizable().widgetAccentedRenderingMode(.fullColor)
    } else {
      resizable()
    }
  }
}

/// What the app drew, with the parts that lead somewhere and the clock.
private struct PictureView: View {
  let key: String
  let picture: WidgetPictures.Picture

  @Environment(\.colorScheme) private var colors

  private var image: UIImage? {
    let name = colors == .dark ? picture.dark ?? picture.light : picture.light
    return name.flatMap { WidgetPictures.file($0, of: key) }.flatMap { UIImage(contentsOfFile: $0.path) }
  }

  var body: some View {
    if let image {
      GeometryReader { room in
        ZStack(alignment: .topLeading) {
          Image(uiImage: image)
            .inFullColor()
            .frame(width: room.size.width, height: room.size.height)
            .accessibilityLabel(picture.says)
          ForEach(Array(picture.links.enumerated()), id: \.offset) { _, part in
            if let url = link(part.location) {
              Link(destination: url) { Color.white.opacity(0.001) }
                .put(part.place, in: room.size)
            }
          }
          if let clock = picture.clock {
            Text(Date(timeIntervalSince1970: clock.until / 1000), style: .timer)
              .font(.system(size: room.size.height * clock.height * 0.82, weight: .black, design: .rounded))
              .monospacedDigit()
              .foregroundColor(.white)
              .lineLimit(1)
              .minimumScaleFactor(0.5)
              .multilineTextAlignment(picture.rtl ? .trailing : .leading)
              .frame(maxWidth: .infinity, alignment: picture.rtl ? .trailing : .leading)
              .put(clock.place, in: room.size)
          }
        }
        // The places are counted from the left in every language.
        .environment(\.layoutDirection, .leftToRight)
      }
    } else {
      StartView(isPlay: false)
    }
  }
}

extension View {
  fileprivate func put(_ place: WidgetPictures.Place, in size: CGSize) -> some View {
    frame(width: place.width * size.width, height: place.height * size.height)
      .offset(x: place.left * size.width, y: place.top * size.height)
  }
}

/// Until the app has drawn it, and for good when the phone keeps the two apart.
private struct StartView: View {
  let isPlay: Bool

  var body: some View {
    ZStack {
      Color(red: 0.61, green: 0.11, blue: 0.18)
      VStack(spacing: 10) {
        Image(systemName: "dice.fill").font(.system(size: 40))
        Text(LocalizedStringKey(isPlay ? "play" : "open.once"))
          .font(.system(size: isPlay ? 22 : 14, weight: .bold, design: .rounded))
          .multilineTextAlignment(.center)
      }
      .foregroundColor(.white)
      .padding(14)
    }
  }
}

/// How it looks, in the phone's list of widgets.
private struct SampleView: View {
  let kind: String
  let family: WidgetFamily

  private var name: String {
    let hasSmall = ["play", "daily", "rank", "cup"].contains(kind)
    return "widget_\(kind)\(family == .systemMedium && hasSmall ? "_wide" : "")"
  }

  var body: some View {
    if let file = Bundle.main.path(forResource: name, ofType: "png"), let image = UIImage(contentsOfFile: file) {
      // Its own round corners go just past those of the phone.
      Image(uiImage: image).inFullColor().scaleEffect(1.05)
    } else {
      StartView(isPlay: kind == "play")
    }
  }
}

/// The streak, or the points of the season, in a ring.
private struct CircularView: View {
  let entry: PictureEntry

  private var icon: String { entry.kind == "daily" ? "flame.fill" : "shield.fill" }

  var body: some View {
    let facts = entry.picture?.facts
    Gauge(value: min(max(facts?.share ?? 0, 0), 1)) {
      EmptyView()
    } currentValueLabel: {
      VStack(spacing: 0) {
        Image(systemName: icon).font(.system(size: 13))
        if let title = facts?.title, !title.isEmpty {
          Text(title)
            .font(.system(size: 17, weight: .heavy, design: .rounded))
            .minimumScaleFactor(0.5)
            .lineLimit(1)
        }
      }
    }
    .gaugeStyle(.accessoryCircularCapacity)
    .accessibilityLabel(entry.picture?.says ?? "Game Night")
  }
}

/// The next cup and the time until it starts.
private struct RectangularView: View {
  let entry: PictureEntry

  var body: some View {
    let facts = entry.picture?.facts
    let title = facts?.title ?? ""
    VStack(alignment: .leading, spacing: 1) {
      Label(title.isEmpty ? "Game Night" : title, systemImage: "trophy.fill")
        .font(.headline)
        .lineLimit(1)
      if let until = facts?.until {
        Text(facts?.detail ?? "").font(.caption)
        Text(Date(timeIntervalSince1970: until / 1000), style: .timer)
          .font(.system(.title2, design: .rounded).weight(.heavy))
          .monospacedDigit()
      } else if let detail = facts?.detail, !detail.isEmpty {
        Text(detail).font(.body).lineLimit(2)
      } else {
        Text(LocalizedStringKey("cup")).font(.body)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
