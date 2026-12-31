import SwiftUI
import WidgetKit

/// What the app last wrote. See `widgetData()` in lib/data/widget_repository.dart.
struct Saved: Decodable {
  struct Event: Decodable {
    let at: Double
    let lead: String
    let name: String
    let hijri: String
    let light: Bool
  }
  struct Now: Decodable {
    let from: Double
    let line: String
    let extra: String
  }
  struct Amol: Decodable {
    let id: String
    let title: String
    let done: Bool
  }
  /// The widget's own words, in the language of the app.
  struct Words: Decodable {
    let done: String
    let notDone: String
  }

  let words: Words?

  let ends: Double
  let events: [Event]
  let now: [Now]
  let amols: [Amol]

  static func load() -> Saved? {
    let text = UserDefaults(suiteName: "group.com.habiburrahmanovie.sunnahamol")?.string(forKey: "data")
    guard let data = text?.data(using: .utf8) else { return nil }
    return try? JSONDecoder().decode(Saved.self, from: data)
  }
}

/// For what is shown before the app has written, or in the list of widgets:
/// these follow the language of the phone.
private func said(_ english: String, _ bangla: String) -> String {
  Locale.preferredLanguages.first?.hasPrefix("bn") == true ? bangla : english
}

private func moment(_ milliseconds: Double) -> Date {
  Date(timeIntervalSince1970: milliseconds / 1000)
}

struct Entry: TimelineEntry {
  let date: Date
  var event: Saved.Event?
  var now: Saved.Now?
  var words: Saved.Words?
  var amols: [Saved.Amol] = []
  /// After Fajr the stars belong to a day that is over.
  var over = false

  var light: Bool { event?.light ?? false }

  static func at(_ time: Date, _ saved: Saved?) -> Entry {
    guard let saved else { return Entry(date: time) }
    return Entry(
      date: time,
      event: saved.events.first { moment($0.at) > time },
      now: saved.now.last { moment($0.from) <= time },
      words: saved.words,
      amols: saved.amols,
      over: time >= moment(saved.ends))
  }
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> Entry { Entry(date: Date()) }

  func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
    completion(.at(Date(), Saved.load()))
  }

  /// One entry now, and one at each moment the words change.
  func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
    let saved = Saved.load()
    let start = Date()
    var times = [start]
    if let saved {
      let changes =
        saved.events.map { moment($0.at) } + saved.now.map { moment($0.from) } + [moment(saved.ends)]
      times += Set(changes).filter { $0 > start }.sorted().prefix(60)
    }
    completion(Timeline(entries: times.map { .at($0, saved) }, policy: .atEnd))
  }
}

private struct Palette {
  let back, ink, muted, gold: Color

  init(light: Bool) {
    back = light ? .white : Color(red: 0.078, green: 0.106, blue: 0.235)
    ink = light ? Color(red: 0.090, green: 0.125, blue: 0.290) : Color(red: 0.95, green: 0.93, blue: 0.89)
    muted = light ? Color(red: 0.275, green: 0.322, blue: 0.486) : Color(red: 0.71, green: 0.74, blue: 0.87)
    gold = light ? Color(red: 0.141, green: 0.314, blue: 0.620) : Color(red: 0.91, green: 0.78, blue: 0.47)
  }
}

struct WidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry

  private var colors: Palette { Palette(light: entry.light) }

  var body: some View {
    Group {
      if let event = entry.event {
        if family == .systemSmall { small(event) } else { medium(event) }
      } else {
        Text(said("Open the app to fill this in", "তথ্য আনতে অ্যাপটি খুলুন"))
          .font(.footnote)
          .foregroundColor(colors.ink)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .modifier(Backing(color: colors.back))
  }

  private func countdown(_ event: Saved.Event) -> Text {
    Text(moment(event.at), style: .timer)
  }

  private func small(_ event: Saved.Event) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      if let now = entry.now {
        Text(now.line)
          .font(.caption)
          .foregroundColor(colors.gold)
          .lineLimit(3)
      }
      Spacer(minLength: 0)
      Text(event.lead).font(.caption).foregroundColor(colors.muted)
      countdown(event)
        .font(.system(size: 27, design: .serif).monospacedDigit())
        .foregroundColor(colors.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      Text(event.name).font(.caption.bold()).foregroundColor(colors.gold).lineLimit(1)
    }
  }

  private func medium(_ event: Saved.Event) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack(spacing: 8) {
        Text(event.hijri).font(.footnote.bold()).foregroundColor(colors.ink)
        Spacer(minLength: 0)
        Text(event.name).font(.footnote.bold()).foregroundColor(colors.gold)
        countdown(event)
          .font(.footnote.monospacedDigit())
          .foregroundColor(colors.muted)
          .multilineTextAlignment(.trailing)
          .frame(width: 58, alignment: .trailing)
      }
      .lineLimit(1)
      if let now = entry.now {
        Text("\(now.line) · \(now.extra)")
          .font(.caption)
          .foregroundColor(colors.gold)
          .lineLimit(1)
      }
      ForEach(entry.amols, id: \.id) { amol in
        let done = amol.done && !entry.over
        HStack(spacing: 10) {
          Image(systemName: done ? "checkmark.seal.fill" : "seal")
            .foregroundColor(colors.gold)
          Text(amol.title).font(.subheadline).foregroundColor(colors.ink).lineLimit(1)
        }
        .frame(maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityValue(
          done
            ? entry.words?.done ?? said("Done", "হয়েছে")
            : entry.words?.notDone ?? said("Not done", "বাকি"))
      }
      Spacer(minLength: 0)
    }
  }
}

/// iOS 17 wants the background named; before that it is drawn by hand.
private struct Backing: ViewModifier {
  let color: Color

  func body(content: Content) -> some View {
    if #available(iOS 17.0, *) {
      content.containerBackground(color, for: .widget)
    } else {
      content.padding(16).background(color)
    }
  }
}

@main
struct SunnahWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "SunnahWidget", provider: Provider()) { entry in
      WidgetView(entry: entry)
    }
    .configurationDisplayName(said("Now and next prayer", "এখন ও পরের নামাজ"))
    .description(
      said(
        "What fits this moment, the next prayer and your amols.",
        "এই মুহূর্তের করণীয়, পরের নামাজ ও আপনার আমল।"))
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
