import Foundation

/// Dépense telle qu'écrite dans le fichier de sauvegarde.
public struct DepenseSauvegardee: Codable, Equatable, Sendable {
    public let id: UUID
    public let centimes: Int
    public let devise: String
    public let date: Date
    public let commercant: String?
    public let categorie: String
    public let note: String?
    public let source: Source
    public let raisonVerification: RaisonVerification?

    public init(id: UUID, centimes: Int, devise: String, date: Date, commercant: String?,
                categorie: String, note: String?, source: Source, raisonVerification: RaisonVerification?) {
        self.id = id
        self.centimes = centimes
        self.devise = devise
        self.date = date
        self.commercant = commercant
        self.categorie = categorie
        self.note = note
        self.source = source
        self.raisonVerification = raisonVerification
    }
}

/// Sauvegarde complète des données, versionnée.
public struct Sauvegarde: Codable, Equatable, Sendable {
    public static let versionActuelle = 2

    public let version: Int
    public let creeLe: Date
    public let depenses: [DepenseSauvegardee]
    public let categories: [CategorieDefaut]
    public let regles: [RegleInfo]
    public let budgets: [BudgetDate]

    public init(version: Int, creeLe: Date, depenses: [DepenseSauvegardee], categories: [CategorieDefaut],
                regles: [RegleInfo], budgets: [BudgetDate]) {
        self.version = version
        self.creeLe = creeLe
        self.depenses = depenses
        self.categories = categories
        self.regles = regles
        self.budgets = budgets
    }
}

public enum ErreurSauvegarde: Error, Equatable, Sendable {
    case illisible
    case ancienneVersion(Int)
    case versionNonSupportee(Int)
    case incoherente(String)
}

/// Encode en JSON : dates ISO 8601 (précision à la seconde), clés triées, mise en forme lisible.
public func encoder(_ s: Sauvegarde) throws -> Data {
    let encodeur = JSONEncoder()
    encodeur.dateEncodingStrategy = .iso8601
    encodeur.outputFormatting = [.prettyPrinted, .sortedKeys]
    return try encodeur.encode(s)
}

/// Décode et valide une sauvegarde. Ne renvoie qu'une sauvegarde entièrement cohérente :
/// l'appelant peut donc compter sur cette fonction pour échouer AVANT de supprimer quoi que ce soit.
public func decoder(_ data: Data) throws(ErreurSauvegarde) -> Sauvegarde {
    struct EnTete: Decodable { let version: Int }
    let decodeur = JSONDecoder()
    decodeur.dateDecodingStrategy = .iso8601

    // La version est lue seule : un fichier d'une version future peut avoir une autre forme.
    let version: Int
    do { version = try decodeur.decode(EnTete.self, from: data).version } catch { throw .illisible }
    guard version >= 2 else { throw .ancienneVersion(version) }
    guard version <= Sauvegarde.versionActuelle else { throw .versionNonSupportee(version) }

    let s: Sauvegarde
    do { s = try decodeur.decode(Sauvegarde.self, from: data) } catch { throw .illisible }

    let noms = Set(s.categories.map(\.nom))
    if let inconnue = s.depenses.map(\.categorie).first(where: { !noms.contains($0) }) {
        throw .incoherente("Catégorie inconnue dans une dépense : « \(inconnue) ».")
    }
    var vus = Set<UUID>()
    for d in s.depenses where !vus.insert(d.id).inserted {
        throw .incoherente("Identifiant de dépense en double : \(d.id.uuidString).")
    }
    return s
}
