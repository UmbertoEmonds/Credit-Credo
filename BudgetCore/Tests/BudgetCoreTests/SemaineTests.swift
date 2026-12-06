import Testing
@testable import BudgetCore

@Test func semaineDuLundiAuDimanche() {
    let jeudi = paris(2026, 12, 10, 15, 0)
    let s = Semaine.contenant(jeudi)
    #expect(s.debut == paris(2026, 12, 7, 0, 0))
    #expect(s.fin == paris(2026, 12, 14, 0, 0))
    #expect(s.joursRestants(depuis: jeudi) == 4)     // jeudi, vendredi, samedi, dimanche
    #expect(s.contient(paris(2026, 12, 13, 23, 59)))
    #expect(!s.contient(paris(2026, 12, 14, 0, 0)))
}

@Test func changementsDHeure() {
    #expect(Semaine.contenant(paris(2026, 3, 29, 23, 30)).debut == paris(2026, 3, 23, 0, 0))
    #expect(Semaine.contenant(paris(2026, 10, 26, 0, 30)).debut == paris(2026, 10, 26, 0, 0))
}
