import SwiftUI
import SwiftData
import CredoCore

struct AccueilVue: View {
    @Environment(\.modelContext) private var contexte
    @Query private var toutes: [DepenseModele]
    @Query private var budgets: [BudgetModele]
    @Query(sort: \CategorieModele.ordre) private var categories: [CategorieModele]
    @Binding var ajoutOuvert: Bool
    @State private var erreur: String?
    @State private var evangile = ServiceAELF()
    @State private var bibleOuverte = false
    @State private var enregistrements = 0
    @State private var jours = 0
    @Environment(\.scenePhase) private var phase

    private var depot: Depot { Depot(contexte: contexte) }

    var body: some View {
        // Les @Query ci-dessus relancent ce corps après tout enregistrement : on relit l'état via le dépôt.
        let _ = (toutes.count, budgets.count, jours)
        let etat = depot.etatPeriodeCourante()
        let periode = depot.depensesDeLaPeriode()
        NavigationStack {
            List {
                Section { titre }
                    .listRowBackground(Color.clear).listRowSeparator(.hidden).listRowInsets(EdgeInsets())
                    .listSectionSpacing(.compact)
                Section {
                    NavigationLink { MoisVue() } label: { entete(etat) }
                        .accessibilityHint("Détail du mois")
                }
                ForEach(groupes(periode), id: \.jour) { groupe in
                    Section(groupe.titre) {
                        ForEach(groupe.depenses) { d in
                            NavigationLink(value: d) { ligne(d) }
                        }
                        .onDelete { indices in supprimer(indices.map { groupe.depenses[$0] }) }
                    }
                }
                if periode.isEmpty {
                    Section { Text("Aucune dépense sur cette période").foregroundStyle(.secondary) }
                }
                Section { CarteEvangile(service: evangile) { bibleOuverte = true } }
            }
            .fondVerre()
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: DepenseModele.self) { DetailDepenseVue(depense: $0) }
            .navigationDestination(isPresented: $bibleOuverte) { BibleVue(service: evangile, onglet: .evangile) }
            .task { await evangile.charger() }
            .onReceive(Depot.changementDeJour) { _ in
                jours += 1
                Task { await evangile.charger() }
            }
            .onChange(of: phase) { _, nouvelle in
                if nouvelle == .active { Task { await evangile.charger() } }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink { ReglagesVue() } label: { Image(systemName: "gearshape") }
                        .accessibilityLabel("Réglages")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { bibleOuverte = true } label: { Image(systemName: "book") }
                        .accessibilityLabel("Bible")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { ajoutOuvert = true } label: { Image(systemName: "plus") }
                        .boutonBarreVerre()
                        .accessibilityLabel("Ajouter une dépense")
                }
            }
            .alert("Erreur", isPresented: Binding(get: { erreur != nil }, set: { if !$0 { erreur = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(erreur ?? "") }
        }
        .retourHaptique(enregistrements, succes: true)
        .sheet(isPresented: $ajoutOuvert) {
            AjoutRapideVue(onTermine: { enregistrements += 1; ajoutOuvert = false },
                           onAnnuler: { ajoutOuvert = false })
        }
    }

    /// Titre en grand, le « & » en graisse légère (un titre de navigation ne mélange pas les graisses).
    private var titre: some View {
        (Text("Crédit") + Text(" & ").fontWeight(.light) + Text("Credo"))
            .font(.largeTitle.bold())
            .foregroundStyle(.primary)
            .accessibilityAddTraits(.isHeader)
    }

    private func entete(_ etat: EtatPeriode) -> some View {
        let courante = Periode.contenant(.now)
        let jours = courante.joursRestants(depuis: .now)
        let couleur = couleurReste(niveauReste(reste: etat.reste, budget: etat.budget))
        return VStack(alignment: .leading, spacing: 6) {
            Text("Reste jusqu'au \(jourMois(courante.dernierJour))").font(.subheadline).foregroundStyle(.secondary)
            Text(Montant.format(etat.reste))
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(couleur)
                .minimumScaleFactor(0.6).lineLimit(1)
                .animationVerre(valeur: etat.reste)
            if etat.reste < 0 { Text("dépassé").font(.subheadline.bold()).foregroundStyle(.red) }
            Text("sur \(Montant.format(etat.budget)) · encore \(jours) \(jours > 1 ? "jours" : "jour")")
                .font(.subheadline).foregroundStyle(.secondary)
            ProgressView(value: etat.budget > 0 ? min(max(Double(etat.depense) / Double(etat.budget), 0), 1) : (etat.depense > 0 ? 1 : 0))
                .tint(couleur)
                .animationVerre(valeur: etat.depense)
            if etat.aVerifier > 0 {
                Text("dont \(Montant.format(etat.aVerifier)) à vérifier").font(.footnote).foregroundStyle(.orange)
            }
            if etat.devisesACorriger > 0 {
                Label("\(etat.devisesACorriger) dépense\(etat.devisesACorriger > 1 ? "s" : "") en devise étrangère à corriger",
                      systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote).foregroundStyle(.orange)
            }
        }
        .padding(.vertical, 4)
    }

    private func jourMois(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.timeZone = Depot.calendrier.timeZone
        f.dateFormat = "d MMMM"
        return f.string(from: d)
    }

    private func ligne(_ d: DepenseModele) -> some View {
        HStack {
            Image(systemName: categories.first { $0.nom == d.categorie }?.symbole ?? "questionmark.circle")
                .frame(width: 28).foregroundStyle(.secondary)
            VStack(alignment: .leading) {
                Text(d.commercant ?? d.categorie)
                if d.commercant != nil || d.note != nil {
                    Text([d.commercant != nil ? d.categorie : nil, d.note].compactMap { $0 }.joined(separator: " · "))
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            if d.raison != nil { Circle().fill(.orange).frame(width: 8, height: 8).accessibilityLabel("À vérifier") }
            Text(d.devise == "EUR" ? Montant.format(d.centimes) : "\(d.centimes < 0 ? "−" : "")\(abs(d.centimes) / 100),\(String(format: "%02d", abs(d.centimes) % 100)) \(d.devise)")
                .monospacedDigit()
        }
    }

    private struct Groupe { let jour: Date; let titre: String; let depenses: [DepenseModele] }

    private func groupes(_ depenses: [DepenseModele]) -> [Groupe] {
        let c = Depot.calendrier
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.timeZone = c.timeZone
        f.dateFormat = "EEEE"
        let parJour = Dictionary(grouping: depenses) { c.startOfDay(for: $0.date) }
        return parJour.keys.sorted(by: >).map { jour in
            let titre: String
            if c.isDateInToday(jour) { titre = "Aujourd'hui" }
            else if c.isDateInYesterday(jour) { titre = "Hier" }
            else { titre = f.string(from: jour).capitalized(with: f.locale) }
            return Groupe(jour: jour, titre: titre, depenses: parJour[jour]!.sorted { $0.date > $1.date })
        }
    }

    private func supprimer(_ lot: [DepenseModele]) {
        do { try depot.supprimer(lot) } catch { erreur = "Suppression impossible : \(error.localizedDescription)" }
    }
}

/// Couleur du reste selon son palier (accueil et détail du mois).
func couleurReste(_ niveau: NiveauReste) -> Color {
    switch niveau {
    case .confortable: .green
    case .attention: .orange
    case .critique: .red
    }
}
