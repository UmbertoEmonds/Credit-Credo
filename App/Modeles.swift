import Foundation
import SwiftData
import CredoCore

@Model
final class DepenseModele {
    @Attribute(.unique) var id: UUID
    var centimes: Int
    var devise: String
    var date: Date
    var commercant: String?
    var categorie: String
    var note: String?
    /// Valeur brute de `Source` : SwiftData stocke une chaîne, ce qui laisse l'énumération évoluer.
    var sourceBrute: String
    var raisonBrute: String?

    init(id: UUID = UUID(), centimes: Int, devise: String, date: Date, commercant: String?,
         categorie: String, note: String?, source: Source, raison: RaisonVerification?) {
        self.id = id
        self.centimes = centimes
        self.devise = devise
        self.date = date
        self.commercant = commercant
        self.categorie = categorie
        self.note = note
        self.sourceBrute = source.rawValue
        self.raisonBrute = raison?.rawValue
    }

    var source: Source {
        get { Source(rawValue: sourceBrute) ?? .manuelle }
        set { sourceBrute = newValue.rawValue }
    }

    var raison: RaisonVerification? {
        get { raisonBrute.flatMap(RaisonVerification.init(rawValue:)) }
        set { raisonBrute = newValue?.rawValue }
    }
}

@Model
final class CategorieModele {
    @Attribute(.unique) var nom: String
    var symbole: String
    var ordre: Int
    var objectifMensuelCentimes: Int?
    var comptePourSemaine: Bool
    var dansGrille: Bool

    init(_ d: CategorieDefaut) {
        nom = d.nom
        symbole = d.symbole
        ordre = d.ordre
        objectifMensuelCentimes = d.objectifMensuelCentimes
        comptePourSemaine = d.comptePourSemaine
        dansGrille = d.dansGrille
    }
}

@Model
final class RegleModele {
    var motif: String
    var categorie: String
    var ordre: Int

    init(_ r: RegleInfo) {
        motif = r.motif
        categorie = r.categorie
        ordre = r.ordre
    }
}

@Model
final class BudgetModele {
    var centimes: Int
    var dateEffet: Date

    init(_ b: BudgetDate) {
        centimes = b.centimes
        dateEffet = b.dateEffet
    }
}

extension ModelContainer {
    /// Base figée dans le bac à sable de l'app. Sans `groupContainer: .none`, SwiftData (`.automatic`)
    /// ouvrirait une base neuve dans l'App Group dès que l'entitlement existe : les dépenses sembleraient perdues.
    static func credoCredit() throws -> ModelContainer {
        let schema = Schema([DepenseModele.self, CategorieModele.self, RegleModele.self, BudgetModele.self])
        let configuration = ModelConfiguration(schema: schema, groupContainer: .none)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
