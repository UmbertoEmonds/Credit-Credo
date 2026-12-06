import Foundation

/// Catégorie fournie par défaut ; `objectifMensuelCentimes` est l'objectif du mois (nil si aucun).
public struct CategorieDefaut: Codable, Equatable, Sendable {
    public let nom: String
    public let symbole: String
    public let ordre: Int
    public let objectifMensuelCentimes: Int?
    public let comptePourSemaine: Bool
    public let dansGrille: Bool

    public init(nom: String, symbole: String, ordre: Int, objectifMensuelCentimes: Int?,
                comptePourSemaine: Bool, dansGrille: Bool) {
        self.nom = nom
        self.symbole = symbole
        self.ordre = ordre
        self.objectifMensuelCentimes = objectifMensuelCentimes
        self.comptePourSemaine = comptePourSemaine
        self.dansGrille = dansGrille
    }
}

/// Règle de catégorisation : expression régulière (insensible à la casse) → nom de catégorie.
public struct RegleInfo: Codable, Equatable, Sendable {
    public let motif: String
    public let categorie: String
    public let ordre: Int

    public init(motif: String, categorie: String, ordre: Int) {
        self.motif = motif
        self.categorie = categorie
        self.ordre = ordre
    }
}

public enum Defauts {
    public static let aClasser = "À classer"

    public static let categories: [CategorieDefaut] = {
        // (nom, symbole, objectif en €, comptePourSemaine, dansGrille)
        let lignes: [(String, String, Int?, Bool, Bool)] = [
            ("Courses", "cart", 220, true, true),
            ("Snacks semaine", "takeoutbag.and.cup.and.straw", 80, true, true),
            ("Restos et bars", "fork.knife", 100, true, true),
            ("Livraison", "bag", 20, true, true),
            ("VTC et transports", "car", 20, true, true),
            ("Shopping et loisirs", "gamecontroller", 100, true, true),
            ("Retraits d'espèces", "banknote", nil, true, true),
            ("Santé", "cross.case", nil, true, true),
            (aClasser, "questionmark.circle", nil, true, false),
            ("Loyer", "house", nil, false, false),
            ("Virements internes", "arrow.left.arrow.right", nil, false, false),
            ("Crédits", "creditcard", nil, false, false),
            ("Abonnements et fixes", "repeat", nil, false, false),
            ("Frais bancaires", "building.columns", nil, false, false),
            ("Revenus", "eurosign.circle", nil, false, false),
        ]
        return lignes.enumerated().map { i, l in
            CategorieDefaut(nom: l.0, symbole: l.1, ordre: i,
                            objectifMensuelCentimes: l.2.map { $0 * 100 },
                            comptePourSemaine: l.3, dansGrille: l.4)
        }
    }()

    /// Règles du cahier des charges §9, dans l'ordre du tableau.
    public static let regles: [RegleInfo] = {
        let lignes: [(String, String)] = [
            ("Loyer", "PROPRIETAIRE"),
            ("Virements internes", "VIREMENT INTERNE|TITULAIRE DU COMPTE"),
            ("Crédits", "PRET PERSONNEL|ORGANISME DE CREDIT"),
            ("Abonnements et fixes", "ORANGE|SFR|FREE MOBILE|BOUYGUES|ASSURANCE|NETFLIX|SPOTIFY|CB APPLE|UBER \\*ONE"),
            ("Frais bancaires", "Incidents|INTERETS|TENUE|COTISATION ANNUELLE"),
            ("Courses", "AUCHAN|CARREFOUR|LIDL|LECLERC|INTERMARCHE|MONOPRIX|FRANPRIX|SUPERETTE"),
            ("Snacks semaine", "VIENNOISERIE|BOULANGERIE|PAUL|SUBWAY|SNACK|Kebab|DISTRIBUTEUR"),
            ("Livraison", "DELIVEROO|UBER \\* ?EATS"),
            ("Restos et bars", "RESTAURANT|BRASSERIE|PIZZERIA|BAR |CAFE |MC DONALD|KFC|BURGER KING"),
            ("VTC et transports", "UBER \\*TRIP|Uber Trip|UBR\\*|HEETCH|LIME|SNCF|NAVIGO"),
            ("Retraits d'espèces", "RETRAIT"),
            ("Shopping et loisirs", "AMAZON|FNAC|CULTURA|DECATHLON|INTERSPORT|STEAM|Google Play|CINEMA"),
            ("Santé", "PHARMA|DR |MUTUELLE"),
            ("Santé", "LABORATOIRE"),
            ("Revenus", "EMPLOYEUR|ALLOCATIONS"),
        ]
        return lignes.enumerated().map { i, l in RegleInfo(motif: l.1, categorie: l.0, ordre: i) }
    }()

    /// 50 € dès le lundi 30/11/2026 (début de la semaine du 01/12, pour que la semaine en cours ait 50 €), puis 100 € dès le 28/12/2026.
    public static let budgets: [BudgetDate] = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Paris")!
        func lundi(_ j: Int, _ m: Int) -> Date {
            cal.date(from: DateComponents(year: 2026, month: m, day: j))!
        }
        return [BudgetDate(centimes: 5000, dateEffet: lundi(30, 11)),
                BudgetDate(centimes: 10000, dateEffet: lundi(28, 12))]
    }()
}
