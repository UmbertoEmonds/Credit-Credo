import Foundation

/// Budget hebdomadaire (centimes) pris en compte à partir de `dateEffet`.
public struct BudgetDate: Codable, Equatable, Sendable {
    public let centimes: Int
    public let dateEffet: Date

    public init(centimes: Int, dateEffet: Date) {
        self.centimes = centimes
        self.dateEffet = dateEffet
    }
}

/// Budget de la semaine : le plus récent dont `dateEffet <= semaine.debut` ; 0 si aucun.
public func budgetEnVigueur(pour semaine: Semaine, budgets: [BudgetDate]) -> Int {
    budgets
        .filter { $0.dateEffet <= semaine.debut }
        .max { $0.dateEffet < $1.dateEffet }?
        .centimes ?? 0
}

public enum Source: String, Codable, Sendable {
    case applePay, manuelle, releveBanque
}

public struct DepenseInfo: Equatable, Sendable {
    public let id: UUID
    public let centimes: Int
    public let devise: String
    public let date: Date
    public let commercant: String?
    public let comptePourSemaine: Bool
    public let aVerifier: Bool
    public let source: Source

    public init(id: UUID, centimes: Int, devise: String, date: Date, commercant: String?,
                comptePourSemaine: Bool, aVerifier: Bool, source: Source) {
        self.id = id
        self.centimes = centimes
        self.devise = devise
        self.date = date
        self.commercant = commercant
        self.comptePourSemaine = comptePourSemaine
        self.aVerifier = aVerifier
        self.source = source
    }
}

public struct EtatSemaine: Equatable, Sendable {
    public let budget: Int
    public let depense: Int
    public let reste: Int
    public let aVerifier: Int
    public let devisesACorriger: Int

    public init(budget: Int, depense: Int, reste: Int, aVerifier: Int, devisesACorriger: Int) {
        self.budget = budget
        self.depense = depense
        self.reste = reste
        self.aVerifier = aVerifier
        self.devisesACorriger = devisesACorriger
    }
}

/// Calcule l'état d'une semaine : seules les dépenses de la semaine comptant pour la semaine ;
/// les devises autres que EUR sont exclues du total et signalées ; les EUR à vérifier comptent et sont sommées à part.
public func etatSemaine(_ semaine: Semaine, depenses: [DepenseInfo], budgets: [BudgetDate]) -> EtatSemaine {
    let budget = budgetEnVigueur(pour: semaine, budgets: budgets)
    var depense = 0, aVerifier = 0, devises = 0
    for d in depenses where semaine.contient(d.date) && d.comptePourSemaine {
        if d.devise != "EUR" {
            devises += 1
            continue
        }
        depense += d.centimes
        if d.aVerifier { aVerifier += d.centimes }
    }
    return EtatSemaine(budget: budget, depense: depense, reste: budget - depense,
                       aVerifier: aVerifier, devisesACorriger: devises)
}
