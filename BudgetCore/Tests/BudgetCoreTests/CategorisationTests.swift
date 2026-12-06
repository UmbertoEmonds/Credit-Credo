import Testing
import Foundation
@testable import BudgetCore

@Test(arguments: [
    ("CB BOULANGERIE MARIE 03/11/26", "Snacks semaine"),
    ("Boulangerie  Marie", "Snacks semaine"),
    ("boulangerie paul", "Snacks semaine"),
    ("UBER * EATS PENDING", "Livraison"),
    ("UBER *TRIP HELP.UBER.COM", "VTC et transports"),
    ("CB LIDL 2154", "Courses"),
    ("PRLV SEPA ORANGE SA", "Abonnements et fixes"),
    ("RETRAIT DAB 12/11", "Retraits d'espèces"),
    ("VIR INST TITULAIRE DU COMPTE", "Virements internes"),
    ("PHARMACIE DU CENTRE", "Santé"),
    ("CB INCONNU SARL", "À classer"),
])
func categorisationDesLibelles(libelle: String, attendu: String) {
    #expect(categoriser(libelle, regles: Defauts.regles) == attendu)
}

@Test func premiereRegleGagne() {
    // « UBER *ONE » est dans Abonnements (avant VTC) : ne doit pas tomber en VTC
    #expect(categoriser("UBER *ONE", regles: Defauts.regles) == "Abonnements et fixes")
}

@Test func grilleRapide() {
    #expect(Defauts.categories.filter(\.dansGrille).map(\.nom) ==
        ["Courses", "Snacks semaine", "Restos et bars", "Livraison", "VTC et transports",
         "Shopping et loisirs", "Retraits d'espèces", "Santé"])
}

@Test func toutesLesReglesPointentVersUneCategorieExistante() {
    let noms = Set(Defauts.categories.map(\.nom))
    #expect(Defauts.regles.allSatisfy { noms.contains($0.categorie) })
}

@Test func budgetsParDefaut() {
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 6, 12, 0)), budgets: Defauts.budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 28, 12, 0)), budgets: Defauts.budgets) == 10000)
}

@Test func motifInvalideIgnore() {
    let regles = [RegleInfo(motif: "(", categorie: "Loyer", ordre: 0),
                  RegleInfo(motif: "LIDL", categorie: "Courses", ordre: 1)]
    #expect(categoriser("CB LIDL", regles: regles) == "Courses")
    #expect(categoriser("INCONNU", regles: regles) == Defauts.aClasser)
}

@Test func ordreDesReglesRespecte() {
    let regles = [RegleInfo(motif: "LIDL", categorie: "Courses", ordre: 2),
                  RegleInfo(motif: "LIDL", categorie: "Loyer", ordre: 1)]
    #expect(categoriser("LIDL", regles: regles) == "Loyer")
}
