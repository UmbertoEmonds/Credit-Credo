import Foundation

/// Calendrier grégorien en Europe/Paris, partagé par tout CredoCore.
let calendrierParis: Calendar = {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "Europe/Paris")!
    return c
}()

/// Une des 4 périodes d'un mois, de `debut` 00:00 (inclus) à `fin` 00:00 (exclu), en Europe/Paris.
/// Pour un mois de *n* jours, les `n % 4` premières périodes ont un jour de plus que les autres
/// (31 j : 1, 9, 17, 25 ; 30 j : 1, 9, 17, 24 ; 29 j : 1, 9, 16, 23 ; 28 j : 1, 8, 15, 22).
public struct Periode: Equatable, Sendable {
    public let debut: Date
    public let fin: Date
    public let index: Int // 1…4

    public static func contenant(_ date: Date) -> Periode {
        let c = calendrierParis
        let mois = c.dateComponents([.year, .month], from: date)
        let debutMois = c.date(from: mois)!
        let n = c.range(of: .day, in: .month, for: debutMois)!.count
        let jour = c.component(.day, from: date)
        let base = n / 4, extra = n % 4
        var premier = 1
        for index in 1...4 {
            let longueur = base + (index <= extra ? 1 : 0)
            if index == 4 || jour < premier + longueur {
                let debut = c.date(from: DateComponents(year: mois.year, month: mois.month, day: premier))!
                let fin = index == 4
                    ? c.date(byAdding: .month, value: 1, to: debutMois)!
                    : c.date(from: DateComponents(year: mois.year, month: mois.month, day: premier + longueur))!
                return Periode(debut: debut, fin: fin, index: index)
            }
            premier += longueur
        }
        fatalError("inatteignable : la 4e période couvre la fin du mois")
    }

    /// Les 4 périodes du mois qui contient `date`, dans l'ordre.
    public static func duMois(contenant date: Date) -> [Periode] {
        var periodes = [Periode.contenant(calendrierParis.date(from: calendrierParis.dateComponents([.year, .month], from: date))!)]
        while periodes.count < 4 { periodes.append(periodes.last!.suivante) }
        return periodes
    }

    public func contient(_ date: Date) -> Bool {
        date >= debut && date < fin
    }

    /// Jours restants jusqu'au dernier jour inclus, aujourd'hui compris.
    public func joursRestants(depuis date: Date) -> Int {
        let c = calendrierParis
        return c.dateComponents([.day], from: c.startOfDay(for: date), to: fin).day ?? 0
    }

    public var suivante: Periode { Periode.contenant(fin) }

    /// 00:00 du dernier jour de la période.
    public var dernierJour: Date { calendrierParis.date(byAdding: .day, value: -1, to: fin)! }
}
