import Testing
import Foundation
@testable import BudgetCore

private func depense(_ centimes: Int, date: Date, _ source: Source, devise: String = "EUR", id: UUID = UUID()) -> DepenseInfo {
    DepenseInfo(id: id, centimes: centimes, devise: devise, date: date, commercant: nil,
                comptePourSemaine: true, aVerifier: false, source: source)
}

@Test func doublonManuelEtApplePayA9Minutes() {
    let id = UUID()
    let existante = depense(450, date: paris(2026, 12, 8, 12, 0), .manuelle, id: id)
    let nouvelle = depense(450, date: paris(2026, 12, 8, 12, 9), .applePay)
    #expect(doublonPossible(nouvelle, parmi: [existante]) == id)
}

@Test func pasDeDoublonA11Minutes() {
    let existante = depense(450, date: paris(2026, 12, 8, 12, 0), .manuelle)
    let nouvelle = depense(450, date: paris(2026, 12, 8, 12, 11), .applePay)
    #expect(doublonPossible(nouvelle, parmi: [existante]) == nil)
}

@Test func pasDeDoublonEntreDeuxApplePay() {
    let existante = depense(450, date: paris(2026, 12, 8, 12, 0), .applePay)
    let nouvelle = depense(450, date: paris(2026, 12, 8, 12, 2), .applePay)
    #expect(doublonPossible(nouvelle, parmi: [existante]) == nil)
}

@Test func pasDeDoublonMontantsDifferents() {
    let existante = depense(450, date: paris(2026, 12, 8, 12, 0), .manuelle)
    let nouvelle = depense(460, date: paris(2026, 12, 8, 12, 2), .applePay)
    #expect(doublonPossible(nouvelle, parmi: [existante]) == nil)
}

@Test func montantNulRefuse() {
    #expect(validerCapture(centimes: 0, devise: "EUR") == .failure(.montantNul))
}

@Test func remboursementAccepte() {
    #expect(validerCapture(centimes: -500, devise: "EUR") == .success(nil))
}

@Test func deviseEtrangereMarquee() {
    #expect(validerCapture(centimes: 2000, devise: "JPY") == .success(.deviseEtrangere))
}
