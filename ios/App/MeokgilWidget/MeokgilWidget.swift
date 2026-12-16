import WidgetKit
import SwiftUI

// 먹길 풍경 위젯: a small ink-wash island with the scholar standing on it.
// The island changes every day; the light follows the time of day (dawn, day, dusk, night).
// Images live in this target's Assets.xcassets as "<scene>_<time>_<sq|wide>".

enum TimeOfDay: String {
    case dawn, day, dusk, night

    static func at(_ date: Date) -> TimeOfDay {
        switch Calendar.current.component(.hour, from: date) {
        case 5..<10: return .dawn
        case 10..<17: return .day
        case 17..<20: return .dusk
        default: return .night
        }
    }
}

struct SceneEntry: TimelineEntry {
    let date: Date
    let scene: String
    let time: TimeOfDay
}

private let scenes = ["spring2", "ink", "spring", "ink2"]

private func scene(for date: Date) -> String {
    let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
    return scenes[day % scenes.count]
}

private func entry(at date: Date) -> SceneEntry {
    SceneEntry(date: date, scene: scene(for: date), time: .at(date))
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SceneEntry {
        SceneEntry(date: .now, scene: "spring2", time: .day)
    }

    func getSnapshot(in context: Context, completion: @escaping (SceneEntry) -> Void) {
        completion(entry(at: .now))
    }

    /// One entry now, then one at each change of light (and at midnight, when the island changes) for the next day.
    func getTimeline(in context: Context, completion: @escaping (Timeline<SceneEntry>) -> Void) {
        let cal = Calendar.current
        var entries = [entry(at: .now)]
        var t = Date.now
        for _ in 0..<6 {
            let next = [0, 5, 10, 17, 20]
                .compactMap { cal.nextDate(after: t, matching: DateComponents(hour: $0, minute: 0), matchingPolicy: .nextTime) }
                .min()
            guard let n = next else { break }
            entries.append(entry(at: n))
            t = n
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct MeokgilWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SceneEntry

    private var ko: Bool { Locale.current.language.languageCode?.identifier == "ko" }
    private var spring: Bool { entry.scene.hasPrefix("spring") }
    private var night: Bool { entry.time == .night }

    private var caption: String {
        switch entry.time {
        case .dawn: return ko ? (spring ? "봄 새벽" : "먹빛 새벽") : (spring ? "Spring dawn" : "Ink-grey dawn")
        case .day: return ko ? (spring ? "봄바람 부는 길" : "먹의 길") : (spring ? "A spring breeze" : "The ink path")
        case .dusk: return ko ? "노을 지는 길" : "Path at dusk"
        case .night: return ko ? "초롱 밝힌 밤" : "Lanterns at night"
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 2) {
                Text(ko ? "먹길" : "Meokgil")
                    .font(.system(size: 15, weight: .bold, design: .serif))
                Text(caption)
                    .font(.system(size: 10, weight: .regular, design: .serif))
                    .opacity(0.75)
            }
            .foregroundStyle(night ? Color(white: 0.94) : Color(red: 0.14, green: 0.13, blue: 0.125))

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text(spring ? "春" : "墨")
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .foregroundStyle(Color(red: 0.965, green: 0.957, blue: 0.933))
                        .frame(width: 20, height: 20)
                        .background(RoundedRectangle(cornerRadius: 5).fill(Color(red: 0.76, green: 0.227, blue: 0.133)))
                        .rotationEffect(.degrees(-6))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) {
            Image("\(entry.scene)_\(entry.time.rawValue)_\(family == .systemSmall ? "sq" : "wide")")
                .resizable()
                .scaledToFill()
        }
    }
}

struct MeokgilWidget: Widget {
    let kind = "MeokgilWidget"
    private var ko: Bool { Locale.current.language.languageCode?.identifier == "ko" }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            MeokgilWidgetView(entry: entry)
        }
        .configurationDisplayName(ko ? "먹길 풍경" : "Meokgil Scenery")
        .description(ko ? "하루의 빛을 따라 바뀌는 먹길의 섬" : "A Meokgil island that follows the light of the day")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    MeokgilWidget()
} timeline: {
    SceneEntry(date: .now, scene: "spring2", time: .day)
    SceneEntry(date: .now, scene: "spring2", time: .night)
}
