import Testing
import Foundation
@testable import CredoCore

@Test func corpus() {
    let p = Temperance.passages
    #expect(p.count >= 90 && p.count <= 120)
    #expect(Set(p.map(\.id)).count == p.count)
    #expect(SousTheme.allCases.allSatisfy { t in p.filter { $0.sousTheme == t }.count >= 20 })
    #expect(p.allSatisfy { !$0.texte.isEmpty && !$0.texte.contains("<") && !$0.titre.isEmpty })
}
@Test func passageDuJourStable() {
    let p = Temperance.passages, d = Temperance.depart
    #expect(passageDuJour(paris(2026, 12, 10, 8, 0), parmi: p, depart: d) == passageDuJour(paris(2026, 12, 10, 23, 59), parmi: p, depart: d))
}
@Test func pasDeRepetitionAvantLaFinDuCycle() {
    let p = Temperance.passages, d = Temperance.depart, cal = calendrierParis
    let ids = (0..<p.count).map { passageDuJour(cal.date(byAdding: .day, value: $0, to: d)!, parmi: p, depart: d).id }
    #expect(Set(ids).count == p.count)
    #expect(passageDuJour(cal.date(byAdding: .day, value: p.count, to: d)!, parmi: p, depart: d).id == ids[0])
}
@Test func dateAvantLeDepart() {
    let p = Temperance.passages
    #expect(p.contains(passageDuJour(paris(2026, 1, 1, 12, 0), parmi: p, depart: Temperance.depart)))
}
