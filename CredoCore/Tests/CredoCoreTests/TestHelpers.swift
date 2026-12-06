import Foundation
@testable import CredoCore

/// Construit une date en Europe/Paris.
func paris(_ a: Int, _ m: Int, _ j: Int, _ h: Int, _ min: Int) -> Date {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Paris")!
    return cal.date(from: DateComponents(year: a, month: m, day: j, hour: h, minute: min))!
}

/// Période du 1er au 8 décembre 2026.
let periodeTest = Periode.contenant(paris(2026, 12, 6, 12, 0))

/// 6 dépenses : courses, doublon possible, remboursement, JPY, loyer hors enveloppe, période précédente.
let depensesTest: [DepenseInfo] = [
    DepenseInfo(id: UUID(), centimes: 2310, devise: "EUR", date: paris(2026, 12, 8, 10, 0), commercant: "Courses", comptePourSemaine: true, aVerifier: false, source: .applePay),
    DepenseInfo(id: UUID(), centimes: 400, devise: "EUR", date: paris(2026, 12, 7, 10, 0), commercant: "Café", comptePourSemaine: true, aVerifier: true, source: .applePay),
    DepenseInfo(id: UUID(), centimes: -500, devise: "EUR", date: paris(2026, 12, 7, 12, 0), commercant: "Remboursement", comptePourSemaine: true, aVerifier: false, source: .manuelle),
    DepenseInfo(id: UUID(), centimes: 2000, devise: "JPY", date: paris(2026, 12, 6, 12, 0), commercant: "Tokyo", comptePourSemaine: true, aVerifier: false, source: .applePay),
    DepenseInfo(id: UUID(), centimes: 60000, devise: "EUR", date: paris(2026, 12, 8, 9, 0), commercant: "Loyer", comptePourSemaine: false, aVerifier: false, source: .releveBanque),
    DepenseInfo(id: UUID(), centimes: 1000, devise: "EUR", date: paris(2026, 11, 30, 9, 0), commercant: "Avant", comptePourSemaine: true, aVerifier: false, source: .manuelle),
]

/// Une dépense de sauvegarde valide (JPY, catégorie existante).
func depenseSauvegardeTest(id: UUID = UUID(), categorie: String = "Restos et bars") -> DepenseSauvegardee {
    DepenseSauvegardee(id: id, centimes: -1250, devise: "JPY", date: paris(2026, 12, 8, 12, 30),
                       commercant: "Crêperie", categorie: categorie, note: "déjeuner",
                       source: .applePay, raisonVerification: .deviseEtrangere)
}

/// Sauvegarde valide par ailleurs, dans la version demandée.
func sauvegardeTest(version: Int = Sauvegarde.versionActuelle,
                    depenses: [DepenseSauvegardee] = [depenseSauvegardeTest()]) -> Sauvegarde {
    Sauvegarde(version: version, creeLe: paris(2026, 12, 9, 8, 0), depenses: depenses,
               categories: Defauts.categories, regles: Defauts.regles, budgets: Defauts.budgets)
}

/// Charge un fichier du dossier Fixtures des ressources de test.
func fixture(_ nom: String) -> Data {
    let url = Bundle.module.resourceURL!.appendingPathComponent("Fixtures").appendingPathComponent(nom)
    return try! Data(contentsOf: url)
}
