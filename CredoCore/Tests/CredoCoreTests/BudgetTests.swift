import Testing
import Foundation
@testable import CredoCore

@Test func resteCompteRemboursementsDoublonsEtIgnoreDevisesEtHorsEnveloppe() {
    // budget mensuel 200 € → 50 € la période ; 23,10 € courses ; 4 € doublon possible (compte) ; −5 € remboursement ;
    // 2000 JPY (ne compte pas) ; 600 € loyer hors enveloppe ; une dépense de la période précédente
    let e = etatPeriode(periodeTest, depenses: depensesTest, budgets: [BudgetDate(centimes: 20000, dateEffet: .distantPast)])
    #expect(e == EtatPeriode(budget: 5000, depense: 2210, reste: 2790, aVerifier: 400, devisesACorriger: 1))
}
