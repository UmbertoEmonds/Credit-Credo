import Testing
@testable import BudgetCore

@Test(arguments: [
    (5000, NiveauReste.confortable), (3500, .confortable),
    (3499, .attention), (2000, .attention),
    (1999, .critique), (0, .critique), (-100, .critique),
    (20495020, .confortable),
])
func niveauResteBudget5000(reste: Int, attendu: NiveauReste) {
    #expect(niveauReste(reste: reste, budget: 5000) == attendu)
}

@Test func niveauResteBudgetNulOuNegatifEstCritique() {
    #expect(niveauReste(reste: 0, budget: 0) == .critique)
    #expect(niveauReste(reste: 500, budget: 0) == .critique)
    #expect(niveauReste(reste: 500, budget: -100) == .critique)
}

@Test(arguments: [
    (7000, NiveauReste.confortable), (6999, .attention),
    (4000, .attention), (3999, .critique),
])
func niveauResteBudget10000(reste: Int, attendu: NiveauReste) {
    #expect(niveauReste(reste: reste, budget: 10000) == attendu)
}
