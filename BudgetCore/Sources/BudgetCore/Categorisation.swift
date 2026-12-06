import Foundation

/// Nom de la catégorie de la première règle (par `ordre`) dont le motif correspond au libellé ;
/// `Defauts.aClasser` sinon. Les motifs invalides sont ignorés.
public func categoriser(_ libelle: String, regles: [RegleInfo]) -> String {
    let normalise = libelle.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    let plage = NSRange(normalise.startIndex..., in: normalise)
    for regle in regles.sorted(by: { $0.ordre < $1.ordre }) {
        guard let regex = try? NSRegularExpression(pattern: regle.motif, options: [.caseInsensitive]) else { continue }
        if regex.firstMatch(in: normalise, options: [], range: plage) != nil {
            return regle.categorie
        }
    }
    return Defauts.aClasser
}
