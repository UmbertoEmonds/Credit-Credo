import SwiftUI
import SwiftData
import BudgetCore

struct DetailDepenseVue: View {
    @Bindable var depense: DepenseModele
    @Environment(\.modelContext) private var contexte
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CategorieModele.ordre) private var categories: [CategorieModele]
    @State private var saisie = ""
    @State private var remboursement = false
    @State private var note = ""
    @State private var charge = false
    @State private var erreur: String?

    private var depot: Depot { Depot(contexte: contexte) }

    var body: some View {
        Form {
            Section("Montant (\(depense.devise))") {
                TextField("0,00", text: $saisie).keyboardType(.decimalPad)
                Toggle("Remboursement", isOn: $remboursement)
                if depense.raison == .deviseEtrangere {
                    Text("Devise étrangère : corrigez le montant en euros puis convertissez.")
                        .font(.footnote).foregroundStyle(.orange)
                }
            }
            Section {
                Picker("Catégorie", selection: $depense.categorie) {
                    ForEach(categories, id: \.nom) { Label($0.nom, systemImage: $0.symbole).tag($0.nom) }
                }
                TextField("Note", text: $note)
                DatePicker("Date", selection: $depense.date)
            }
            if let c = depense.commercant { Section("Commerçant") { Text(c) } }
            Section {
                Button("Enregistrer") { enregistrer() }
                if depense.raison == .deviseEtrangere {
                    Button("Convertir en euros") { enregistrer(convertir: true) }
                }
                if depense.raison == .doublonPossible {
                    Button("Supprimer le doublon", role: .destructive) { supprimer() }
                }
                Button("Supprimer", role: .destructive) { supprimer() }
            }
        }
        .navigationTitle("Dépense")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !charge else { return }
            charge = true
            remboursement = depense.centimes < 0
            let a = abs(depense.centimes)
            saisie = "\(a / 100),\(String(format: "%02d", a % 100))"
            note = depense.note ?? ""
        }
        .onDisappear { if contexte.hasChanges { contexte.rollback() } }
        .alert("Erreur", isPresented: Binding(get: { erreur != nil }, set: { if !$0 { erreur = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(erreur ?? "") }
    }

    private func enregistrer(convertir: Bool = false) {
        guard let c = Montant.analyser(saisie) else {
            erreur = "Montant invalide."
            return
        }
        depense.centimes = remboursement ? -abs(c) : abs(c)
        let texte = note.trimmingCharacters(in: .whitespacesAndNewlines)
        depense.note = texte.isEmpty ? nil : texte
        if convertir {
            depense.devise = "EUR"
            depense.raison = nil
        }
        do {
            try depot.enregistrerModifications()
            dismiss()
        } catch {
            erreur = "Impossible d'enregistrer : \(error.localizedDescription)"
        }
    }

    private func supprimer() {
        do {
            try depot.supprimer(depense)
            dismiss()
        } catch {
            erreur = "Suppression impossible : \(error.localizedDescription)"
        }
    }
}
