import SwiftUI
import SwiftData
import CredoCore

struct ReglagesVue: View {
    @Environment(\.modelContext) private var contexte
    @Query(sort: \BudgetModele.dateEffet, order: .reverse) private var budgets: [BudgetModele]
    @State private var saisie = ""
    @State private var date = Date.now
    @State private var erreur: String?
    @FocusState private var montantActif: Bool

    private var depot: Depot { Depot(contexte: contexte) }

    /// Début de la période choisie ; s'il est passé, début de la période suivante.
    private var debutEffectif: Date {
        let debut = Periode.contenant(date).debut
        return debut < .now ? Periode.contenant(.now).suivante.debut : debut
    }

    var body: some View {
        Form {
            Section("Budget mensuel") {
                let infos = budgets.map { BudgetDate(centimes: $0.centimes, dateEffet: $0.dateEffet) }
                let actuel = budgetMensuelEnVigueur(au: .now, budgets: infos)
                let part = budgetEnVigueur(pour: Periode.contenant(.now), budgets: infos)
                if let enVigueur = budgets.first(where: { $0.dateEffet <= .now }) {
                    NavigationLink { BudgetVue(budget: enVigueur) } label: {
                        LabeledContent("Ce mois-ci", value: Montant.format(actuel))
                    }
                } else {
                    LabeledContent("Ce mois-ci", value: Montant.format(actuel))
                }
                Text("soit \(Montant.format(part)) par période").foregroundStyle(.secondary)
                ForEach(budgets) { b in
                    NavigationLink { BudgetVue(budget: b) } label: {
                        LabeledContent("Depuis le \(jourLong(b.dateEffet))", value: "\(Montant.format(b.centimes)) / mois")
                    }
                }
            }
            Section("Nouveau budget mensuel à partir du \(jourLong(debutEffectif))") {
                TextField("Montant par mois", text: $saisie)
                    .keyboardType(.decimalPad)
                    .focused($montantActif)
                DatePicker("Période", selection: $date, displayedComponents: .date)
                    .environment(\.timeZone, Depot.calendrier.timeZone)
                Button("Enregistrer le budget") { ajouter() }
            }
            SauvegardeSection()
            // Tâches suivantes : aide Raccourcis (T8), expiration (T9), Face ID (T10).
        }
        .fondVerre()
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button { montantActif = false } label: { Image(systemName: "keyboard.chevron.compact.down") }
                    .accessibilityLabel("Masquer le clavier")
            }
        }
        .navigationTitle("Réglages")
        .alert("Erreur", isPresented: Binding(get: { erreur != nil }, set: { if !$0 { erreur = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(erreur ?? "") }
    }

    private func ajouter() {
        montantActif = false
        guard let c = Montant.analyser(saisie), c > 0, c <= Montant.plafond else {
            erreur = "Montant invalide."
            return
        }
        do {
            try depot.ajouterBudget(centimes: c, dateEffet: debutEffectif)
            saisie = ""
        } catch {
            erreur = "Impossible d'enregistrer le budget : \(error.localizedDescription)"
        }
    }
}

/// Date longue en français ; le premier du mois s'écrit « 1er ».
func jourLong(_ d: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.timeZone = Depot.calendrier.timeZone
    f.dateFormat = Depot.calendrier.component(.day, from: d) == 1 ? "'1er' MMMM yyyy" : "d MMMM yyyy"
    return f.string(from: d)
}

/// Page d'un budget mensuel : changer son montant ou le supprimer.
struct BudgetVue: View {
    let budget: BudgetModele
    @Environment(\.modelContext) private var contexte
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \BudgetModele.dateEffet) private var budgets: [BudgetModele]
    @State private var saisie: String
    @State private var confirmation = false
    @State private var erreur: String?
    @FocusState private var montantActif: Bool

    init(budget: BudgetModele) {
        self.budget = budget
        let c = budget.centimes
        _saisie = State(initialValue: Montant.saisie(c))
    }

    private var depot: Depot { Depot(contexte: contexte) }
    private var premier: Bool { budgets.first?.persistentModelID == budget.persistentModelID }

    var body: some View {
        // Après la suppression, la vue peut encore être rendue avec un modèle supprimé.
        if budget.isDeleted || budget.modelContext == nil {
            EmptyView()
        } else {
            formulaire
        }
    }

    private var formulaire: some View {
        Form {
            Section("Montant par mois") {
                HStack {
                    TextField("Montant", text: $saisie)
                        .keyboardType(.decimalPad)
                        .focused($montantActif)
                    Text("€").foregroundStyle(.secondary)
                }
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
            }
            Section {
                Button("Supprimer ce budget", role: .destructive) { confirmation = true }
                    .disabled(premier)
            } footer: {
                if premier { Text("Le premier budget ne peut pas être supprimé : modifie plutôt son montant.") }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) { Button("Enregistrer") { enregistrer() } }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button { montantActif = false } label: { Image(systemName: "keyboard.chevron.compact.down") }
                    .accessibilityLabel("Masquer le clavier")
            }
        }
        .navigationTitle("Budget du \(jourLong(budget.dateEffet))")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Supprimer ce budget ?", isPresented: $confirmation, titleVisibility: .visible) {
            Button("Supprimer", role: .destructive) { supprimer() }
            Button("Annuler", role: .cancel) {}
        }
        .alert("Erreur", isPresented: Binding(get: { erreur != nil }, set: { if !$0 { erreur = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(erreur ?? "") }
    }

    private func enregistrer() {
        montantActif = false
        guard let c = Montant.analyser(saisie), c > 0, c <= Montant.plafond else {
            erreur = "Montant invalide."
            return
        }
        do {
            try depot.modifierBudget(budget, centimes: c)
            dismiss()
        } catch {
            erreur = "Impossible d'enregistrer le budget : \(error.localizedDescription)"
        }
    }

    private func supprimer() {
        do {
            try depot.supprimerBudget(budget)
            dismiss()
        } catch {
            erreur = error.localizedDescription
        }
    }
}
