import SwiftUI
import SwiftData
import BudgetCore

struct ReglagesVue: View {
    @Environment(\.modelContext) private var contexte
    @Query(sort: \BudgetModele.dateEffet, order: .reverse) private var budgets: [BudgetModele]
    @State private var saisie = ""
    @State private var date = Date.now
    @State private var erreur: String?
    @FocusState private var montantActif: Bool

    private var depot: Depot { Depot(contexte: contexte) }

    private static var calendrier: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Paris")!
        return c
    }

    /// Lundi 00:00 de la semaine choisie ; s'il est passé, le lundi suivant.
    private var lundiEffectif: Date {
        let debut = Semaine.contenant(date).debut
        return debut < .now ? Semaine.contenant(.now).fin : debut
    }

    private func jour(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.timeZone = Self.calendrier.timeZone
        f.dateStyle = .long
        return f.string(from: d)
    }

    var body: some View {
        Form {
            Section("Budget hebdomadaire") {
                let actuel = budgetEnVigueur(pour: Semaine.contenant(.now),
                                             budgets: budgets.map { BudgetDate(centimes: $0.centimes, dateEffet: $0.dateEffet) })
                LabeledContent("Cette semaine", value: Montant.format(actuel))
                ForEach(budgets) { b in
                    LabeledContent("Depuis le \(jour(b.dateEffet))", value: Montant.format(b.centimes))
                }
            }
            Section("Nouveau budget à partir du lundi \(jour(lundiEffectif))") {
                TextField("Montant par semaine", text: $saisie)
                    .keyboardType(.decimalPad)
                    .focused($montantActif)
                DatePicker("Semaine", selection: $date, displayedComponents: .date)
                    .environment(\.timeZone, Self.calendrier.timeZone)
                Button("Enregistrer le budget") { ajouter() }
            }
            SauvegardeSection()
            // Tâches suivantes : aide Raccourcis (T8), expiration (T9), Face ID (T10).
        }
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("OK") { montantActif = false }
            }
        }
        .navigationTitle("Réglages")
        .alert("Erreur", isPresented: Binding(get: { erreur != nil }, set: { if !$0 { erreur = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(erreur ?? "") }
    }

    private func ajouter() {
        montantActif = false
        guard let c = Montant.analyser(saisie), c > 0 else {
            erreur = "Montant invalide."
            return
        }
        do {
            try depot.ajouterBudget(centimes: c, dateEffet: lundiEffectif)
            saisie = ""
        } catch {
            erreur = "Impossible d'enregistrer le budget : \(error.localizedDescription)"
        }
    }
}
