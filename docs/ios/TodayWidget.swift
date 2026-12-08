// iPhone home screen widget ("අද") for LagnaChat.
//
// HOW TO ADD (on a Mac, in Xcode, once):
//   1. open ios/Runner.xcworkspace
//   2. File > New > Target... > Widget Extension. Product name: TodayWidget.
//      Untick "Include Live Activity" and "Include Configuration App Intent".
//      Bundle id becomes lk.hadahana.hadahana.TodayWidget. Click "Activate".
//   3. Runner target > Signing & Capabilities > + Capability > App Groups >
//      add  group.lk.hadahana.hadahana
//      Do the same for the TodayWidget target (same group).
//   4. TodayWidget target > General > Minimum Deployments: iOS 15.0
//      (same as Runner, or lower).
//   5. Replace the contents of ios/TodayWidget/TodayWidget.swift with this
//      file. Delete the extra TodayWidgetBundle.swift if Xcode made one,
//      or keep it and remove @main below.
//
// The Flutter side (lib/widget/home_widget_sync.dart) writes 7 days ahead,
// keyed by date: "2026-12-09_head", "_title", "_rahu", "_tip".

import SwiftUI
import WidgetKit

private let appGroup = "group.lk.hadahana.hadahana"

struct DayEntry: TimelineEntry {
  let date: Date
  let head: String
  let title: String
  let rahu: String
  let tip: String
}

private func key(for date: Date) -> String {
  let f = DateFormatter()
  f.calendar = Calendar(identifier: .gregorian)
  f.locale = Locale(identifier: "en_US_POSIX")
  f.dateFormat = "yyyy-MM-dd"
  return f.string(from: date)
}

private func entry(for date: Date) -> DayEntry {
  let d = UserDefaults(suiteName: appGroup)
  let k = key(for: date)
  let head = d?.string(forKey: "\(k)_head") ?? ""
  return DayEntry(
    date: date,
    head: head.isEmpty ? "LagnaChat" : head,
    title: d?.string(forKey: "\(k)_title") ?? "App එක විවෘත කරන්න",
    rahu: d?.string(forKey: "\(k)_rahu") ?? "",
    tip: d?.string(forKey: "\(k)_tip") ?? ""
  )
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> DayEntry {
    DayEntry(date: Date(), head: "අද", title: "★★★★☆", rahu: "රාහු කාලය", tip: "")
  }

  func getSnapshot(in context: Context, completion: @escaping (DayEntry) -> Void) {
    completion(entry(for: Date()))
  }

  // One entry now, then one at each of the next 6 midnights.
  func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>) -> Void) {
    let cal = Calendar.current
    var entries = [entry(for: Date())]
    let today = cal.startOfDay(for: Date())
    for i in 1..<7 {
      if let day = cal.date(byAdding: .day, value: i, to: today) {
        entries.append(entry(for: day))
      }
    }
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}

struct TodayWidgetView: View {
  var entry: DayEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(entry.head).font(.caption).foregroundColor(.secondary).lineLimit(1)
      Text(entry.title).font(.headline).lineLimit(2)
      if !entry.rahu.isEmpty { Text(entry.rahu).font(.caption).lineLimit(1) }
      if !entry.tip.isEmpty { Text(entry.tip).font(.caption).foregroundColor(.green).lineLimit(1) }
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .modifier(WidgetBackground())
  }
}

// iOS 17+ wants containerBackground; older iOS uses padding + background.
struct WidgetBackground: ViewModifier {
  func body(content: Content) -> some View {
    if #available(iOS 17.0, *) {
      content.containerBackground(Color(.systemBackground), for: .widget)
    } else {
      content.padding().background(Color(.systemBackground))
    }
  }
}

@main
struct TodayWidget: Widget {
  // Must match iosWidgetKind in lib/widget/home_widget_sync.dart.
  let kind = "TodayWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: Provider()) { entry in
      TodayWidgetView(entry: entry)
    }
    .configurationDisplayName("LagnaChat · අද")
    .description("අද දවසේ පලාපල, රාහු කාලය සහ සුබ වෙලාව.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
