import Foundation

/// Budget mensuel (centimes) pris en compte à partir de `dateEffet`.
public struct BudgetDate: Codable, Equatable, Sendable {
    public let centimes: Int
    public let dateEffet: Date

    public init(centimes: Int, dateEffet: Date) {
        self.centimes = centimes
        self.dateEffet = dateEffet
    }
}

/// Budget mensuel : le plus récent dont `dateEffet <= date` ; 0 si aucun.
/// À `dateEffet` égale, le dernier du tableau l'emporte.
public func budgetMensuelEnVigueur(au date: Date, budgets: [BudgetDate]) -> Int {
    budgets
        .filter { $0.dateEffet <= date }
        .reduce(nil as BudgetDate?) { courant, b in
            guard let courant, courant.dateEffet > b.dateEffet else { return b }
            return courant
        }?.centimes ?? 0
}

/// Part de la période dans le budget mensuel en vigueur à son début (un budget qui change en cours
/// de période ne s'applique qu'à la suivante). Les centimes restants de la division par 4
/// vont aux premières périodes, pour que la somme des 4 parts égale le budget mensuel.
public func budgetEnVigueur(pour periode: Periode, budgets: [BudgetDate]) -> Int {
    let mensuel = budgetMensuelEnVigueur(au: periode.debut, budgets: budgets)
    return mensuel / 4 + (periode.index <= mensuel % 4 ? 1 : 0)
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

public struct EtatPeriode: Equatable, Sendable {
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

/// Calcule l'état d'une période : seules les dépenses de la période comptant pour la période ;
/// les devises autres que EUR sont exclues du total et signalées ; les EUR à vérifier comptent et sont sommées à part.
public func etatPeriode(_ periode: Periode, depenses: [DepenseInfo], budgets: [BudgetDate]) -> EtatPeriode {
    let budget = budgetEnVigueur(pour: periode, budgets: budgets)
    var depense = 0, aVerifier = 0, devises = 0
    for d in depenses where periode.contient(d.date) && d.comptePourSemaine {
        if d.devise != "EUR" {
            devises += 1
            continue
        }
        depense += d.centimes
        if d.aVerifier { aVerifier += d.centimes }
    }
    return EtatPeriode(budget: budget, depense: depense, reste: budget - depense,
                       aVerifier: aVerifier, devisesACorriger: devises)
}
