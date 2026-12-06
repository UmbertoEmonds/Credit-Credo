import Foundation
@testable import BudgetCore

/// Construit une date en Europe/Paris.
func paris(_ a: Int, _ m: Int, _ j: Int, _ h: Int, _ min: Int) -> Date {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    return cal.date(from: DateComponents(year: a, month: m, day: j, hour: h, minute: min))!
}

/// Semaine du lundi 7 au dimanche 13 décembre 2026.
let semaineTest = Semaine.contenant(paris(2026, 12, 10, 12, 0))

/// 6 dépenses : courses, doublon possible, remboursement, JPY, loyer hors enveloppe, semaine précédente.
let depensesTest: [DepenseInfo] = [
    DepenseInfo(id: UUID(), centimes: 2310, devise: "EUR", date: paris(2026, 12, 8, 10, 0), commercant: "Courses", comptePourSemaine: true, aVerifier: false, source: .applePay),
    DepenseInfo(id: UUID(), centimes: 400, devise: "EUR", date: paris(2026, 12, 9, 10, 0), commercant: "Café", comptePourSemaine: true, aVerifier: true, source: .applePay),
    DepenseInfo(id: UUID(), centimes: -500, devise: "EUR", date: paris(2026, 12, 9, 12, 0), commercant: "Remboursement", comptePourSemaine: true, aVerifier: false, source: .manuelle),
    DepenseInfo(id: UUID(), centimes: 2000, devise: "JPY", date: paris(2026, 12, 10, 12, 0), commercant: "Tokyo", comptePourSemaine: true, aVerifier: false, source: .applePay),
    DepenseInfo(id: UUID(), centimes: 60000, devise: "EUR", date: paris(2026, 12, 8, 9, 0), commercant: "Loyer", comptePourSemaine: false, aVerifier: false, source: .releveBanque),
    DepenseInfo(id: UUID(), centimes: 1000, devise: "EUR", date: paris(2026, 12, 3, 9, 0), commercant: "Avant", comptePourSemaine: true, aVerifier: false, source: .manuelle),
]
