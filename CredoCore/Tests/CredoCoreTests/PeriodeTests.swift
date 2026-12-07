import Testing
import Foundation
@testable import CredoCore

@Test func decembreEnQuatre() {
    let p = Periode.contenant(paris(2026, 12, 6, 15, 0))
    #expect(p.index == 1 && p.debut == paris(2026, 12, 1, 0, 0) && p.fin == paris(2026, 12, 9, 0, 0))
    #expect(p.joursRestants(depuis: paris(2026, 12, 6, 15, 0)) == 3)   // 6, 7, 8
    #expect(p.dernierJour == paris(2026, 12, 8, 0, 0))
    #expect(p.contient(paris(2026, 12, 8, 23, 59)))
    #expect(!p.contient(paris(2026, 12, 9, 0, 0)))
    #expect(Periode.contenant(paris(2026, 12, 28, 9, 0)).debut == paris(2026, 12, 25, 0, 0))
    #expect(Periode.contenant(paris(2026, 12, 31, 23, 59)).fin == paris(2027, 1, 1, 0, 0))
}

@Test(arguments: [
    (2026, 11, [1, 9, 17, 24]),   // 30 jours
    (2027, 2,  [1, 8, 15, 22]),   // 28 jours
    (2028, 2,  [1, 9, 16, 23]),   // 29 jours
    (2026, 12, [1, 9, 17, 25]),   // 31 jours
]) func decoupage(annee: Int, mois: Int, debuts: [Int]) {
    var p = Periode.contenant(paris(annee, mois, 1, 12, 0))
    for (i, jour) in debuts.enumerated() {
        #expect(p.index == i + 1 && p.debut == paris(annee, mois, jour, 0, 0))
        p = p.suivante
    }
    #expect(p.index == 1)        // la suivante de la 4e est la 1re du mois d'après
}

@Test func changementsDHeure() {
    // 29/03/2026 : heure d'été ; 25/10/2026 : retour à l'heure d'hiver.
    let mars = Periode.contenant(paris(2026, 3, 31, 23, 30))
    #expect(mars.debut == paris(2026, 3, 25, 0, 0))
    #expect(mars.fin == paris(2026, 4, 1, 0, 0))
    #expect(mars.joursRestants(depuis: paris(2026, 3, 28, 12, 0)) == 4)   // 28, 29, 30, 31

    let nov = Periode.contenant(paris(2026, 11, 1, 0, 30))
    #expect(nov.debut == paris(2026, 11, 1, 0, 0))
    #expect(nov.fin == paris(2026, 11, 9, 0, 0))

    let oct = Periode.contenant(paris(2026, 10, 25, 12, 0))
    #expect(oct.debut == paris(2026, 10, 25, 0, 0))                       // journée de 25 h
    #expect(oct.fin == paris(2026, 11, 1, 0, 0))
    #expect(oct.joursRestants(depuis: paris(2026, 10, 25, 8, 0)) == 7)   // 25 → 31
    #expect(oct.joursRestants(depuis: paris(2026, 10, 24, 23, 0)) == 8)  // la veille, à cheval sur la période
    #expect(oct.joursRestants(depuis: paris(2026, 10, 31, 23, 59)) == 1)
}

@Test func partsDuBudget() {
    let b = { (c: Int) in [BudgetDate(centimes: c, dateEffet: .distantPast)] }
    let parts = { (c: Int) in (0..<4).map { i in
        budgetEnVigueur(pour: (0..<i).reduce(Periode.contenant(paris(2026, 12, 1, 12, 0))) { p, _ in p.suivante }, budgets: b(c)) } }
    #expect(parts(40100) == [10025, 10025, 10025, 10025])
    #expect(parts(40001) == [10001, 10000, 10000, 10000])
    #expect(parts(40003) == [10001, 10001, 10001, 10000])
    #expect(parts(40003).reduce(0, +) == 40003)
}

@Test func budgetEnCoursDePeriodeSAppliqueALaSuivante() {
    let budgets = [BudgetDate(centimes: 20000, dateEffet: paris(2026, 12, 1, 0, 0)),
                   BudgetDate(centimes: 40000, dateEffet: paris(2026, 12, 20, 0, 0))]  // milieu de la 3e
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 22, 12, 0)), budgets: budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 26, 12, 0)), budgets: budgets) == 10000)
}

@Test func budgetsDeDepart() {
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 6, 12, 0)), budgets: Defauts.budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 24, 12, 0)), budgets: Defauts.budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 25, 9, 0)), budgets: Defauts.budgets) == 10000)
    #expect(budgetMensuelEnVigueur(au: paris(2026, 12, 6, 12, 0), budgets: Defauts.budgets) == 20000)
    #expect(budgetMensuelEnVigueur(au: paris(2026, 11, 30, 12, 0), budgets: Defauts.budgets) == 0)
}

@Test func memeDateEffetLeDernierDuTableauGagne() {
    let d = paris(2026, 12, 1, 0, 0)
    let budgets = [BudgetDate(centimes: 20000, dateEffet: d), BudgetDate(centimes: 32000, dateEffet: d)]
    #expect(budgetMensuelEnVigueur(au: paris(2026, 12, 5, 0, 0), budgets: budgets) == 32000)
    #expect(budgetMensuelEnVigueur(au: paris(2026, 12, 5, 0, 0), budgets: budgets.reversed()) == 20000)
}

@Test func periodesDuMois() {
    let longueurs = { (d: Date) in Periode.duMois(contenant: d).map { calendrierParis.dateComponents([.day], from: $0.debut, to: $0.fin).day! } }
    let dec = Periode.duMois(contenant: paris(2026, 12, 6, 12, 0))
    #expect(dec.map(\.index) == [1, 2, 3, 4])
    #expect(dec.first?.debut == paris(2026, 12, 1, 0, 0) && dec.last?.fin == paris(2027, 1, 1, 0, 0))
    #expect(longueurs(paris(2026, 12, 6, 12, 0)) == [8, 8, 8, 7])
    #expect(longueurs(paris(2027, 2, 10, 12, 0)) == [7, 7, 7, 7])
}

@Test func periodesDuMoisDepuisUneDateEnMilieuDePeriode() {
    let a = Periode.duMois(contenant: paris(2026, 12, 20, 15, 30))
    #expect(a == Periode.duMois(contenant: paris(2026, 12, 1, 0, 0)))
    #expect(a == Periode.duMois(contenant: paris(2026, 12, 31, 23, 59)))
    #expect(a[2].contient(paris(2026, 12, 20, 15, 30)))
}
