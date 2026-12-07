import SwiftUI
import SwiftData
import CredoCore

/// « Ce mois-ci » : les 4 périodes, les dépenses de la période en cours par catégorie, le budget mensuel.
struct MoisVue: View {
    @Environment(\.modelContext) private var contexte
    @Query private var toutes: [DepenseModele]
    @Query private var budgetsModeles: [BudgetModele]
    @Query(sort: \CategorieModele.ordre) private var categories: [CategorieModele]
    @State private var jours = 0

    private var depot: Depot { Depot(contexte: contexte) }

    var body: some View {
        // Les @Query relancent ce corps après tout enregistrement : on relit l'état via le dépôt.
        let _ = (toutes.count, budgetsModeles.count, jours)
        let maintenant = Date.now
        let courante = Periode.contenant(maintenant)
        let totaux = depot.totauxParCategorie(courante)
        let budget = depot.budgets().first { $0.dateEffet <= maintenant }
        List {
            Section("Périodes") {
                ForEach(Periode.duMois(contenant: maintenant), id: \.index) { p in
                    ligne(p, courante: courante, maintenant: maintenant)
                }
            }
            Section {
                if totaux.isEmpty {
                    Text("Aucune dépense sur cette période").foregroundStyle(.secondary)
                } else {
                    ForEach(totaux, id: \.categorie) { t in
                        HStack {
                            Image(systemName: categories.first { $0.nom == t.categorie }?.symbole ?? "questionmark.circle")
                                .frame(width: 28).foregroundStyle(.secondary)
                            Text(t.categorie)
                            Spacer()
                            Text(Montant.format(t.centimes)).monospacedDigit()
                        }
                    }
                }
            } header: {
                Text("Par catégorie") + Text(" · \(intervalle(courante))")
            }
            if let budget {
                Section {
                    NavigationLink { BudgetVue(budget: budget) } label: { Text("Modifier le budget mensuel") }
                }
            }
        }
        .fondVerre()
        .navigationTitle(titreMois(maintenant))
        .onReceive(Depot.changementDeJour) { _ in jours += 1 }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func ligne(_ p: Periode, courante: Periode, maintenant: Date) -> some View {
        let etat = depot.etatPeriode(p)
        let enCours = p == courante
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(intervalle(p))
                if enCours { Text("En cours").font(.caption.bold()).foregroundStyle(.tint) }
            }
            Spacer()
            if p.debut > maintenant {
                Text("\(Montant.format(etat.budget)) prévus").foregroundStyle(.secondary).monospacedDigit()
            } else {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(Montant.format(etat.reste))
                        .bold().monospacedDigit()
                        .foregroundStyle(couleurReste(niveauReste(reste: etat.reste, budget: etat.budget)))
                    Text("\(Montant.format(etat.depense)) dépensés sur \(Montant.format(etat.budget))")
                        .font(.caption).foregroundStyle(.secondary).monospacedDigit()
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// « 1er – 8 déc. », « 9 – 16 déc. ».
    private func intervalle(_ p: Periode) -> String {
        let c = Depot.calendrier
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.timeZone = c.timeZone
        f.dateFormat = "d MMM"
        let debut = c.component(.day, from: p.debut) == 1 ? "1er" : String(c.component(.day, from: p.debut))
        return "\(debut) – \(f.string(from: p.dernierJour))"
    }

    private func titreMois(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.timeZone = Depot.calendrier.timeZone
        f.dateFormat = "LLLL yyyy"
        return f.string(from: d).capitalized(with: f.locale)
    }
}
