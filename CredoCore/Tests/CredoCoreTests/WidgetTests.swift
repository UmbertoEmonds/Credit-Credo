import Testing
import Foundation
@testable import CredoCore

@Test func commenceMaintenantPuisMinuits() {
    let d = datesDuWidget(depuis: paris(2026, 12, 7, 14, 30))
    #expect(d.first == paris(2026, 12, 7, 14, 30))
    #expect(d[1] == paris(2026, 12, 8, 0, 0))
    #expect(d[2] == paris(2026, 12, 9, 0, 0))   // début de la période 2 (9 → 16 déc.)
}

@Test func couvreLaPeriodeSuivante() {
    let d = datesDuWidget(depuis: paris(2026, 12, 7, 14, 30))
    let suivante = Periode.contenant(paris(2026, 12, 7, 14, 30)).suivante
    #expect(d.contains(suivante.debut))
    #expect(d.contains(suivante.fin))
    #expect(d.last == suivante.fin)
}

@Test func finDeMois() {
    let d = datesDuWidget(depuis: paris(2026, 12, 30, 9, 0))
    #expect(d.contains(paris(2027, 1, 1, 0, 0)))
}

@Test func changementDHeure() {
    let printemps = datesDuWidget(depuis: paris(2026, 3, 28, 20, 0))
    #expect(printemps.contains(paris(2026, 3, 29, 0, 0)))
    #expect(printemps.contains(paris(2026, 3, 30, 0, 0)))
    let automne = datesDuWidget(depuis: paris(2026, 10, 24, 20, 0))
    #expect(automne.contains(paris(2026, 10, 25, 0, 0)))
    #expect(automne.contains(paris(2026, 10, 26, 0, 0)))
}

@Test func pileAMinuitPasDeDoublon() {
    let d = datesDuWidget(depuis: paris(2026, 12, 9, 0, 0))
    #expect(d.first == paris(2026, 12, 9, 0, 0))
    #expect(Set(d).count == d.count)
}

@Test func decisionDuStockage() {
    func d(_ m: Bool, _ g: Bool, _ a: Bool, _ c: Bool = false) -> DecisionStockage {
        decisionStockage(marqueurPose: m, groupeVide: g, ancienneVide: a, groupeContientAncienne: c)
    }
    #expect(d(true,  false, false) == .groupe)
    #expect(d(true,  true,  false) == .groupe)   // jamais de repli après succès
    #expect(d(false, true,  false) == .migrer)
    #expect(d(false, true,  true)  == .groupe)   // installation neuve
    #expect(d(false, false, false) == .ancienne) // état imprévu : ne rien écraser
    #expect(d(false, false, true)  == .groupe)
    #expect(d(false, false, false, true)  == .groupe)   // migration déjà faite, marqueur perdu : on adopte
    #expect(d(false, true,  false, true)  == .migrer)   // groupe vide : l'argument est ignoré
    #expect(d(true,  false, false, false) == .groupe)
}
