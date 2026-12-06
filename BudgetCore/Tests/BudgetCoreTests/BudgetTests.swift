import Testing
import Foundation
@testable import BudgetCore

@Test func budgetDateNonLundiSAppliqueLaSemaineSuivante() {
    let budgets = [BudgetDate(centimes: 5000, dateEffet: paris(2026, 12, 1, 0, 0)),
                   BudgetDate(centimes: 10000, dateEffet: paris(2026, 12, 30, 0, 0))] // mercredi
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 31, 12, 0)), budgets: budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2027, 1, 5, 12, 0)), budgets: budgets) == 10000)
}

@Test func budgetsDeDepart() {
    let budgets = [BudgetDate(centimes: 5000, dateEffet: paris(2026, 12, 1, 0, 0)),
                   BudgetDate(centimes: 10000, dateEffet: paris(2026, 12, 28, 0, 0))]
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 27, 12, 0)), budgets: budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 28, 9, 0)), budgets: budgets) == 10000)
}

@Test func resteCompteRemboursementsDoublonsEtIgnoreDevisesEtHorsEnveloppe() {
    // budget 50 € ; 23,10 € courses ; 4 € doublon possible (compte) ; −5 € remboursement ;
    // 2000 JPY (ne compte pas) ; 600 € loyer hors enveloppe ; une dépense de la semaine précédente
    let e = etatSemaine(semaineTest, depenses: depensesTest, budgets: [BudgetDate(centimes: 5000, dateEffet: .distantPast)])
    #expect(e == EtatSemaine(budget: 5000, depense: 2210, reste: 2790, aVerifier: 400, devisesACorriger: 1))
}
