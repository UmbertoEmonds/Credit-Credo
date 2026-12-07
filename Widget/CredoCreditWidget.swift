import SwiftUI
import WidgetKit

// Widget minimal : sert d'abord à vérifier que l'App Group est accepté à la signature.
struct EntreeEssai: TimelineEntry {
    let date: Date
}

struct FournisseurEssai: TimelineProvider {
    func placeholder(in context: Context) -> EntreeEssai { EntreeEssai(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (EntreeEssai) -> Void) {
        completion(EntreeEssai(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<EntreeEssai>) -> Void) {
        completion(Timeline(entries: [EntreeEssai(date: .now)], policy: .never))
    }
}

struct CredoCreditWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CredoCreditWidget", provider: FournisseurEssai()) { _ in
            Text("Crédit & Credo")
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Crédit & Credo")
        .description("Essai du widget.")
        .supportedFamilies([.systemSmall])
    }
}

@main
struct CredoCreditWidgetBundle: WidgetBundle {
    var body: some Widget {
        CredoCreditWidget()
    }
}
