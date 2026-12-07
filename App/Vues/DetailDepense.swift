import SwiftUI
import SwiftData
import CredoCore

struct DetailDepenseVue: View {
    let depense: DepenseModele
    @Environment(\.modelContext) private var contexte
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CategorieModele.ordre) private var categories: [CategorieModele]
    @State private var saisie = ""
    @State private var remboursement = false
    @State private var note = ""
    @State private var categorie = ""
    @State private var date = Date.now
    @State private var devise = "EUR"
    @State private var raison: RaisonVerification?
    @State private var commercant: String?
    @State private var charge = false
    @State private var erreur: String?
    @FocusState private var montantActif: Bool

    private var depot: Depot { Depot(contexte: contexte) }

    var body: some View {
        if depense.isDeleted || depense.modelContext == nil {
            EmptyView()
        } else {
            formulaire
        }
    }

    private var formulaire: some View {
        Form {
            Section("Montant (\(devise))") {
                TextField("0,00", text: $saisie)
                    .keyboardType(.decimalPad)
                    .focused($montantActif)
                Toggle("Remboursement", isOn: $remboursement)
                if raison == .deviseEtrangere {
                    Text("Devise étrangère : corrige le montant en euros puis convertis-le.")
                        .font(.footnote).foregroundStyle(.orange)
                }
            }
            Section {
                Picker("Catégorie", selection: $categorie) {
                    ForEach(categories, id: \.nom) { Label($0.nom, systemImage: $0.symbole).tag($0.nom) }
                }
                TextField("Note", text: $note)
                DatePicker("Date", selection: $date)
            }
            if let c = commercant { Section("Commerçant") { Text(c) } }
            Section {
                if raison == .deviseEtrangere {
                    Button("Convertir en euros") { enregistrer(convertir: true) }
                }
                if raison == .doublonPossible {
                    Button("Supprimer le doublon", role: .destructive) { supprimer() }
                } else {
                    Button("Supprimer", role: .destructive) { supprimer() }
                }
            }
        }
        .fondVerre()
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) { Button("Enregistrer") { enregistrer() } }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button { montantActif = false } label: { Image(systemName: "keyboard.chevron.compact.down") }
                    .accessibilityLabel("Masquer le clavier")
            }
        }
        .navigationTitle("Dépense")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !charge else { return }
            charge = true
            remboursement = depense.centimes < 0
            saisie = Montant.saisie(depense.centimes)
            note = depense.note ?? ""
            categorie = depense.categorie
            date = depense.date
            devise = depense.devise
            raison = depense.raison
            commercant = depense.commercant
        }
        .alert("Erreur", isPresented: Binding(get: { erreur != nil }, set: { if !$0 { erreur = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(erreur ?? "") }
    }

    private func enregistrer(convertir: Bool = false) {
        // Le plafond est en euros : il ne s'applique pas à un montant qui reste en devise étrangère.
        guard let c = Montant.analyser(saisie), abs(c) <= Montant.plafond || (devise != "EUR" && !convertir) else {
            erreur = "Montant invalide."
            return
        }
        depense.centimes = remboursement ? -abs(c) : abs(c)
        let texte = note.trimmingCharacters(in: .whitespacesAndNewlines)
        depense.note = texte.isEmpty ? nil : texte
        depense.categorie = categorie
        depense.date = date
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
