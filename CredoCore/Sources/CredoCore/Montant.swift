import Foundation

/// Montants en centimes (Int ; négatif = remboursement). Jamais de Double pour l'argent.
public enum Montant {
    /// Euros entiers arrondis vers le bas (ex. 3473 → « 34 € », −50 → « −1 € ») : assez court
    /// pour le centre du widget rond, sans jamais annoncer plus qu'il ne reste.
    public static func euros(_ centimes: Int) -> String {
        let e = centimes >= 0 ? centimes / 100 : -((-centimes + 99) / 100)
        return e < 0 ? "−\(-e) €" : "\(e) €"
    }

    /// Formate des centimes en euros, locale fr_FR (ex. « 1 234,56 € »).
    public static func format(_ centimes: Int) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale(identifier: "fr_FR")
        f.currencyCode = "EUR"
        let valeur = Decimal(centimes) / 100
        return f.string(from: valeur as NSDecimalNumber) ?? "\(centimes) c"
    }

    /// Plafond d'un montant saisi : 9 999,99 €.
    public static let plafond = 999_999

    /// Centimes (valeur absolue) en texte modifiable, virgule et deux décimales (ex. « 1234,56 »).
    public static func saisie(_ centimes: Int) -> String {
        let a = abs(centimes)
        return "\(a / 100),\(String(format: "%02d", a % 100))"
    }

    /// Analyse une saisie (virgule ou point) en centimes. nil si non numérique ou égale à 0.
    public static func analyser(_ saisie: String) -> Int? {
        let texte = saisie.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard texte.wholeMatch(of: /-?([0-9]+(\.[0-9]*)?|\.[0-9]+)/) != nil else { return nil }
        guard let valeur = Decimal(string: texte, locale: Locale(identifier: "en_US_POSIX")) else { return nil }
        // Au-delà, `intValue` déborderait : une saisie démesurée est refusée plutôt que tronquée.
        guard valeur.magnitude < 1_000_000_000_000 else { return nil }
        var centimes = valeur * 100
        var arrondi = Decimal()
        NSDecimalRound(&arrondi, &centimes, 0, .plain)
        let entier = NSDecimalNumber(decimal: arrondi).intValue
        return entier == 0 ? nil : entier
    }
}
