import Testing
@testable import BudgetCore

@Test(arguments: [
    (5000, NiveauReste.confortable), (2501, .confortable),
    (2500, .attention), (1000, .attention),
    (999, .critique), (0, .critique), (-100, .critique),
])
func niveauResteBudget5000(reste: Int, attendu: NiveauReste) {
    #expect(niveauReste(reste: reste, budget: 5000) == attendu)
}

@Test func niveauResteBudgetNulOuNegatifEstCritique() {
    #expect(niveauReste(reste: 0, budget: 0) == .critique)
    #expect(niveauReste(reste: 500, budget: 0) == .critique)
    #expect(niveauReste(reste: 500, budget: -100) == .critique)
}
