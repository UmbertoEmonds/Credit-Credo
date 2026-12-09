import SwiftUI
import SwiftData
import WidgetKit
import CredoCore

// Le widget ne fait que lire : jamais d'écriture, d'amorçage ni de migration (c'est le rôle de l'appli).

struct EntreeReste: TimelineEntry {
    enum Contenu {
        case etat(reste: Int, budget: Int, depense: Int, jours: Int)
        case indisponible
    }

    let date: Date
    let contenu: Contenu

    static let apercu = EntreeReste(date: .now, contenu: .etat(reste: 3750, budget: 5000, depense: 1250, jours: 4))
}

struct FournisseurReste: TimelineProvider {
    func placeholder(in context: Context) -> EntreeReste { .apercu }

    func getSnapshot(in context: Context, completion: @escaping (EntreeReste) -> Void) {
        if context.isPreview { completion(.apercu); return }
        Task { @MainActor in completion(Self.entrees(depuis: .now).first ?? .apercu) }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<EntreeReste>) -> Void) {
        Task { @MainActor in
            let maintenant = Date.now
            let entrees = Self.entrees(depuis: maintenant)
            if entrees.count == 1, case .indisponible = entrees[0].contenu {
                // On réessaie dans une heure : l'appli n'a peut-être pas encore créé ou migré la base.
                completion(Timeline(entries: entrees, policy: .after(maintenant.addingTimeInterval(3600))))
            } else {
                completion(Timeline(entries: entrees, policy: .atEnd))
            }
        }
    }

    /// Une entrée par date de `datesDuWidget` ; une seule entrée `.indisponible` si la base est inutilisable.
    @MainActor
    private static func entrees(depuis maintenant: Date) -> [EntreeReste] {
        let indisponible = [EntreeReste(date: maintenant, contenu: .indisponible)]
        guard let conteneur = try? ModelContainer.credoCredit() else { return indisponible }
        let depot = Depot(contexte: conteneur.mainContext)
        guard !depot.categories().isEmpty else { return indisponible }
        let entrees = datesDuWidget(depuis: maintenant).map { date -> EntreeReste in
            let etat = depot.etatPeriodeCourante(maintenant: date)
            let jours = Periode.contenant(date).joursRestants(depuis: date)
            return EntreeReste(date: date, contenu: .etat(reste: etat.reste, budget: etat.budget,
                                                         depense: etat.depense, jours: jours))
        }
        if case .etat(_, let budget, _, _)? = entrees.first?.contenu, budget > 0 { return entrees }
        return indisponible
    }
}

struct VueReste: View {
    @Environment(\.widgetFamily) private var famille
    let entree: EntreeReste

    var body: some View {
        Group {
            switch entree.contenu {
            case .indisponible: indisponible
            case .etat(let reste, let budget, let depense, let jours):
                switch famille {
                case .accessoryInline: enLigne(reste: reste, jours: jours)
                case .accessoryCircular: rond(reste: reste, budget: budget, depense: depense)
                case .accessoryRectangular: rectangulaire(reste: reste, budget: budget, depense: depense, jours: jours)
                case .systemMedium: moyen(reste: reste, budget: budget, depense: depense, jours: jours)
                default: petit(reste: reste, budget: budget, depense: depense, jours: jours)
                }
            }
        }
        .widgetURL(URL(string: "credocredit://ajouter"))
        .containerBackground(for: .widget) {
            if famille == .systemSmall || famille == .systemMedium { Rectangle().fill(.fill.tertiary) } else { Color.clear }
        }
    }

    private var indisponible: some View {
        Text("Ouvre Crédit & Credo").font(famille == .systemSmall || famille == .systemMedium ? .subheadline : .caption).multilineTextAlignment(.center)
    }

    private func petit(reste: Int, budget: Int, depense: Int, jours: Int) -> some View {
        let couleur = couleurReste(niveauReste(reste: reste, budget: budget))
        return VStack(alignment: .leading, spacing: 4) {
            Text("Reste").font(.subheadline).foregroundStyle(.secondary)
            Text(Montant.format(reste))
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(couleur)
                .minimumScaleFactor(0.6).lineLimit(1)
                .widgetAccentable()
                .privacySensitive()
            if reste < 0 { Text("dépassé").font(.caption.bold()).foregroundStyle(.red) }
            ProgressView(value: ratioDepense(depense: depense, budget: budget))
                .tint(couleur)
                .privacySensitive()
            Text("sur \(Montant.format(budget))").font(.caption).foregroundStyle(.secondary)
            Text(texteJours(jours)).font(.caption).foregroundStyle(.secondary)
        }
    }

    /// Format horizontal : le montant en grand à gauche, les jours à droite, la barre sur toute la largeur.
    private func moyen(reste: Int, budget: Int, depense: Int, jours: Int) -> some View {
        let couleur = couleurReste(niveauReste(reste: reste, budget: budget))
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text("Reste").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Text(texteJours(jours)).font(.subheadline).foregroundStyle(.secondary)
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(Montant.format(reste))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(couleur)
                    .minimumScaleFactor(0.6).lineLimit(1)
                    .widgetAccentable()
                    .privacySensitive()
                if reste < 0 { Text("dépassé").font(.subheadline.bold()).foregroundStyle(.red) }
            }
            Spacer(minLength: 0)
            ProgressView(value: ratioDepense(depense: depense, budget: budget))
                .tint(couleur)
                .privacySensitive()
            HStack {
                Text("\(Montant.format(depense)) dépensés").privacySensitive()
                Spacer()
                Text("sur \(Montant.format(budget))")
            }
            .font(.caption).foregroundStyle(.secondary)
        }
    }

    private func rectangulaire(reste: Int, budget: Int, depense: Int, jours: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 0) {
                Text("Reste · ")
                Text(Montant.format(reste)).privacySensitive()
            }
            .font(.headline).lineLimit(1).widgetAccentable()
            ProgressView(value: ratioDepense(depense: depense, budget: budget)).privacySensitive()
            Text(texteJours(jours)).font(.caption)
        }
    }

    /// Anneau qui se vide au fil des dépenses, euros entiers au centre (« 34,73 € » n'y tient pas).
    private func rond(reste: Int, budget: Int, depense: Int) -> some View {
        Gauge(value: 1 - ratioDepense(depense: depense, budget: budget)) {
            Text("Reste")
        } currentValueLabel: {
            Text(Montant.euros(reste)).minimumScaleFactor(0.5).privacySensitive()
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .widgetAccentable()
        .privacySensitive()
    }

    private func enLigne(reste: Int, jours: Int) -> some View {
        Text("\(Montant.format(reste)) · \(jours > 1 ? "\(jours) j" : "dernier jour")").privacySensitive()
    }
}

struct CredoCreditWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CredoCreditWidget", provider: FournisseurReste()) { entree in
            VueReste(entree: entree)
        }
        .configurationDisplayName("Reste")
        .description("Ce qu'il te reste jusqu'à la fin de la période.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular, .accessoryInline])
    }
}

@main
struct CredoCreditWidgetBundle: WidgetBundle {
    var body: some Widget {
        CredoCreditWidget()
    }
}
