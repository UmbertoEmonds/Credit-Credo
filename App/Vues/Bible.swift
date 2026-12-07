import SwiftUI
import CredoCore

enum OngletBible { case evangile, temperance }

struct BibleVue: View {
    let service: ServiceAELF
    @State var onglet: OngletBible

    init(service: ServiceAELF, onglet: OngletBible) {
        self.service = service
        _onglet = State(initialValue: onglet)
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Section", selection: $onglet) {
                Text("Évangile du jour").tag(OngletBible.evangile)
                Text("La tempérance").tag(OngletBible.temperance)
            }
            .pickerStyle(.segmented)
            .padding([.horizontal, .bottom])
            // Pages glissées au doigt ; le fond reste transparent pour laisser voir le verre.
            TabView(selection: $onglet) {
                EvangileVue(service: service).tag(OngletBible.evangile)
                TemperanceVue().tag(OngletBible.temperance)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.default, value: onglet) // le segment fait défiler la page
        }
        .fondVerre()
        .navigationTitle("Bible")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Markdown en ligne ; en cas d'échec, le texte brut (jamais de crash ni de page vide).
private func texteMarkdown(_ s: String) -> AttributedString {
    (try? AttributedString(markdown: s, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
        ?? AttributedString(s)
}

private struct EvangileVue: View {
    let service: ServiceAELF

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                switch service.etat {
                case .chargement:
                    ProgressView("Chargement…").frame(maxWidth: .infinity).padding(.top, 40)
                case .erreur(let message):
                    Text(message).foregroundStyle(.secondary)
                    Button("Réessayer") { Task { await service.charger() } }
                        .buttonStyle(.borderedProminent)
                case .pret(let e, let horsConnexion):
                    if horsConnexion {
                        Label("Évangile du \(jour(e.date)) — hors connexion", systemImage: "wifi.slash")
                            .font(.footnote).foregroundStyle(.orange)
                    }
                    if let intro = e.intro { Text(intro).font(.subheadline).foregroundStyle(.secondary) }
                    if let titre = e.titre { Text(titre).font(.title2.bold()) }
                    Text(e.reference).font(.headline).foregroundStyle(.secondary)
                    if let acclamation = e.acclamation {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(texteMarkdown(acclamation)).italic()
                            if let r = e.acclamationReference { Text(r).font(.footnote).foregroundStyle(.secondary) }
                        }
                        .padding(.vertical, 4)
                    }
                    Text(texteMarkdown(e.texte)).font(.body).lineSpacing(4)
                }
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func jour(_ iso: String) -> String {
        let entree = DateFormatter()
        entree.locale = Locale(identifier: "en_US_POSIX")
        entree.timeZone = Depot.calendrier.timeZone
        entree.dateFormat = "yyyy-MM-dd"
        guard let d = entree.date(from: iso) else { return iso }
        let sortie = DateFormatter()
        sortie.locale = Locale(identifier: "fr_FR")
        sortie.timeZone = Depot.calendrier.timeZone
        sortie.dateFormat = "EEEE d MMMM"
        return sortie.string(from: d)
    }
}

private struct TemperanceVue: View {
    @State private var jours = 0

    private var passage: PassageBiblique {
        passageDuJour(.now, parmi: Temperance.passages, depart: Temperance.depart)
    }

    var body: some View {
        let _ = jours
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                PassageContenu(passage: passage)
                NavigationLink { ListePassagesVue() } label: {
                    Text("Tous les passages").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onReceive(Depot.changementDeJour) { _ in jours += 1 }
    }
}

private struct PassageContenu: View {
    let passage: PassageBiblique

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(passage.titre).font(.title2.bold())
            Text(passage.reference).font(.headline).foregroundStyle(.secondary)
            Text(passage.texte).font(.body).lineSpacing(4)
        }
    }
}

private struct ListePassagesVue: View {
    var body: some View {
        List {
            ForEach(SousTheme.allCases, id: \.self) { theme in
                Section(theme.titre) {
                    ForEach(Temperance.passages.filter { $0.sousTheme == theme }) { p in
                        NavigationLink {
                            ScrollView {
                                PassageContenu(passage: p).padding().frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .navigationBarTitleDisplayMode(.inline)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(p.titre)
                                Text(p.reference).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Tous les passages")
        .navigationBarTitleDisplayMode(.inline)
    }
}
