import Foundation

/// Instants où le widget doit se rafraîchir : `maintenant`, puis chaque minuit (Europe/Paris)
/// jusqu'au début de la période qui suit la période suivante, inclus.
public func datesDuWidget(depuis maintenant: Date) -> [Date] {
    let c = calendrierParis
    let horizon = Periode.contenant(maintenant).suivante.fin
    var dates = [maintenant]
    var minuit = c.date(byAdding: .day, value: 1, to: c.startOfDay(for: maintenant))!
    while minuit <= horizon {
        if minuit > maintenant { dates.append(minuit) }
        minuit = c.date(byAdding: .day, value: 1, to: minuit)!
    }
    return dates
}

/// Base à ouvrir au lancement : celle du groupe (lue par le widget) ou l'ancienne (bac à sable de l'app).
public enum DecisionStockage: Equatable, Sendable { case groupe, migrer, ancienne }

/// Le marqueur n'est posé qu'après une migration vérifiée : une fois posé, on ne revient jamais à l'ancienne base.
/// Sans marqueur, on ne migre que depuis une base de groupe vide ; si les deux contiennent des données
/// (état imprévu), on garde l'ancienne sans rien écraser.
public func decisionStockage(marqueurPose: Bool, groupeVide: Bool, ancienneVide: Bool) -> DecisionStockage {
    if marqueurPose { return .groupe }
    if ancienneVide { return .groupe }
    return groupeVide ? .migrer : .ancienne
}
