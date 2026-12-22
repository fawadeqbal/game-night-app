import SwiftUI
import WidgetKit

@main
struct HomeWidgets: WidgetBundle {
  var body: some Widget {
    PlayWidget()
    DailyWidget()
    GoalsWidget()
    RankWidget()
    CupWidget()
    FriendsWidget()
    AllWidget()
  }
}

/// The kinds are called as `HomeWidgetKind` in the app calls them.
private func gameWidget(_ kind: String, _ families: [WidgetFamily]) -> some WidgetConfiguration {
  StaticConfiguration(kind: kind, provider: Pictures(kind: kind)) { entry in
    HomeWidgetView(entry: entry)
  }
  .configurationDisplayName(LocalizedStringKey(kind))
  .description(LocalizedStringKey("\(kind).note"))
  .supportedFamilies(families)
  .contentMarginsDisabled()
}

struct PlayWidget: Widget {
  var body: some WidgetConfiguration { gameWidget("play", [.systemSmall, .systemMedium]) }
}

struct DailyWidget: Widget {
  var body: some WidgetConfiguration {
    gameWidget("daily", [.systemSmall, .systemMedium, .accessoryCircular])
  }
}

struct GoalsWidget: Widget {
  var body: some WidgetConfiguration { gameWidget("goals", [.systemMedium]) }
}

struct RankWidget: Widget {
  var body: some WidgetConfiguration {
    gameWidget("rank", [.systemSmall, .systemMedium, .accessoryCircular])
  }
}

struct CupWidget: Widget {
  var body: some WidgetConfiguration {
    gameWidget("cup", [.systemSmall, .systemMedium, .accessoryRectangular])
  }
}

struct FriendsWidget: Widget {
  var body: some WidgetConfiguration { gameWidget("friends", [.systemMedium]) }
}

struct AllWidget: Widget {
  var body: some WidgetConfiguration { gameWidget("all", [.systemLarge]) }
}

/// One picture and when it comes on. Without a picture there is nothing from
/// the app yet.
struct PictureEntry: TimelineEntry {
  let date: Date
  let kind: String
  let key: String
  var picture: WidgetPictures.Picture?

  /// In the phone's list of widgets.
  var isSample = false
}

struct Pictures: TimelineProvider {
  let kind: String

  private func key(_ context: Context) -> String {
    switch context.family {
    case .systemSmall: return "\(kind)-small"
    case .systemMedium: return "\(kind)-medium"
    case .systemLarge: return "\(kind)-large"
    default: return "\(kind)-lock"
    }
  }

  func placeholder(in context: Context) -> PictureEntry {
    PictureEntry(date: Date(), kind: kind, key: key(context), isSample: true)
  }

  func getSnapshot(in context: Context, completion: @escaping (PictureEntry) -> Void) {
    completion(context.isPreview ? placeholder(in: context) : entries(context)[0])
  }

  /// The app asks for a new one when it has drawn something else.
  func getTimeline(in context: Context, completion: @escaping (Timeline<PictureEntry>) -> Void) {
    completion(Timeline(entries: entries(context), policy: .never))
  }

  /// The one that is on now, then those to come. Never empty.
  private func entries(_ context: Context) -> [PictureEntry] {
    let now = Date()
    let key = key(context)
    let all = WidgetPictures.of(key)
    let isOn = { (picture: WidgetPictures.Picture) in picture.from <= now.timeIntervalSince1970 * 1000 }
    let first = PictureEntry(date: now, kind: kind, key: key, picture: all.last(where: isOn))
    return [first]
      + all.filter { !isOn($0) }.map {
        PictureEntry(date: Date(timeIntervalSince1970: $0.from / 1000), kind: kind, key: key, picture: $0)
      }
  }
}
