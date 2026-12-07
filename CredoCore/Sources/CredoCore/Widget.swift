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
