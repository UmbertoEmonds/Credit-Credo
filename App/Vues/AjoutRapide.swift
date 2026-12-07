import SwiftUI
import SwiftData
import CredoCore

struct AjoutRapideVue: View {
    let onTermine: () -> Void
    let onAnnuler: () -> Void
    @Environment(\.modelContext) private var contexte
    @Query(filter: #Predicate<CategorieModele> { $0.dansGrille }, sort: \CategorieModele.ordre)
    private var grille: [CategorieModele]
    @State private var saisie = ""
    @State private var remboursement = false
    @State private var note = ""
    @State private var erreur: String?
    @State private var refus = 0

    private var centimes: Int? {
        guard let c = Montant.analyser(saisie) else { return nil }
        return remboursement ? -abs(c) : abs(c)
    }

    var body: some View {
        NavigationStack {
            contenu
                .navigationTitle("Nouvelle dépense")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(action: onAnnuler) { Image(systemName: "xmark") }
                            .accessibilityLabel("Annuler")
                    }
                }
        }
    }

    private var contenu: some View {
        VStack(spacing: 12) {
            Text("\(remboursement && (centimes ?? 0) != 0 ? "−" : "")\(saisie.isEmpty ? "0" : saisie) €")
                .font(.system(size: 48, weight: .bold, design: .rounded)).monospacedDigit()
                .foregroundStyle(remboursement ? .green : .primary)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .animationVerre(valeur: saisie)
            VStack(spacing: 0) {
                Toggle("Remboursement", isOn: $remboursement).padding(.vertical, 8)
                Divider()
                TextField("Note (facultatif)", text: $note).padding(.vertical, 12)
            }
            .padding(.horizontal)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                ForEach(grille, id: \.nom) { cat in
                    Button { valider(cat) } label: {
                        VStack(spacing: 4) {
                            Image(systemName: cat.symbole).font(.title3)
                            Text(cat.nom).font(.caption2).lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity, minHeight: 56)
                    }
                    .boutonVerre(teinte: .green)
                    .disabled(centimes == nil)
                }
            }
            .groupeVerre()
            Text("Uber, Uber Eats, Deliveroo, achats en ligne : à saisir à la main")
                .font(.caption).foregroundStyle(.secondary)
            Spacer(minLength: 0)
            clavier
        }
        .padding([.horizontal, .bottom])
        .frame(maxHeight: .infinity, alignment: .top)
        .retourHaptique(refus, succes: false)
        .alert("Erreur", isPresented: Binding(get: { erreur != nil }, set: { if !$0 { erreur = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(erreur ?? "") }
    }

    private var clavier: some View {
        let touches = ["1", "2", "3", "4", "5", "6", "7", "8", "9", ",", "0", "⌫"]
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(touches, id: \.self) { t in
                Button { toucher(t) } label: {
                    Group {
                        if t == "⌫" { Image(systemName: "delete.left") } else { Text(t) }
                    }
                    .font(.title2).frame(maxWidth: .infinity, minHeight: 44)
                }
                .boutonVerre()
                .accessibilityLabel(t == "⌫" ? "Effacer" : t)
            }
        }
        .groupeVerre()
    }

    private func toucher(_ t: String) {
        switch t {
        case "⌫": if !saisie.isEmpty { saisie.removeLast() }
        case ",":
            if !saisie.contains(",") { saisie += saisie.isEmpty ? "0," : "," }
        default:
            if let i = saisie.firstIndex(of: ","), saisie.distance(from: i, to: saisie.endIndex) > 2 { return }
            // Au plus autant de chiffres avant la virgule que le plafond (4 : max 9 999,99 €).
            if !saisie.contains(","), saisie.count >= String(Montant.plafond / 100).count { return }
            // Un zéro seul est remplacé : « 5 € » et non « 05 € ».
            if saisie == "0" { saisie = t } else { saisie += t }
        }
    }

    private func valider(_ cat: CategorieModele) {
        guard let c = centimes else { return }
        let texte = note.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            try Depot(contexte: contexte).ajouter(centimes: c, devise: "EUR", commercant: nil, categorie: cat.nom,
                                                  note: texte.isEmpty ? nil : texte, source: .manuelle)
            onTermine()
        } catch {
            refus += 1
            erreur = "Impossible d'enregistrer la dépense : \(error.localizedDescription)"
        }
    }
}
