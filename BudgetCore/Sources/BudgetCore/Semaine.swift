import Foundation

/// Semaine du lundi 00:00 (inclus) au lundi suivant 00:00 (exclu), en Europe/Paris.
public struct Semaine: Equatable, Sendable {
    public let debut: Date
    public let fin: Date

    static var calendrier: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Paris")!
        c.firstWeekday = 2
        return c
    }

    public static func contenant(_ date: Date) -> Semaine {
        let c = calendrier
        let jour = c.startOfDay(for: date)
        let decalage = (c.component(.weekday, from: jour) + 5) % 7 // lundi = 0
        let debut = c.date(byAdding: .day, value: -decalage, to: jour)!
        let fin = c.date(byAdding: .day, value: 7, to: debut)!
        return Semaine(debut: debut, fin: fin)
    }

    /// Jours restants jusqu'au dimanche inclus, aujourd'hui compris.
    public func joursRestants(depuis date: Date) -> Int {
        let c = Self.calendrier
        return c.dateComponents([.day], from: c.startOfDay(for: date), to: fin).day ?? 0
    }

    public func contient(_ date: Date) -> Bool {
        date >= debut && date < fin
    }
}
