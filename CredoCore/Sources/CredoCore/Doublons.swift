import Foundation

/// Fenêtre de tolérance entre une saisie manuelle et une capture Apple Pay du même achat.
private let fenetreDoublon: TimeInterval = 10 * 60

/// Cherche une dépense existante qui est probablement le même achat saisi par l'autre canal
/// (applePay ↔ manuelle), même montant et même devise, à ±10 minutes. Renvoie la plus proche dans le temps.
/// Deux captures de même source ne sont jamais des doublons : deux cafés identiques peuvent être réels.
public func doublonPossible(_ nouvelle: DepenseInfo, parmi existantes: [DepenseInfo]) -> UUID? {
    let sources: Set<Source> = [.applePay, .manuelle]
    guard sources.contains(nouvelle.source) else { return nil }
    return existantes
        .filter {
            $0.source != nouvelle.source && sources.contains($0.source)
                && $0.centimes == nouvelle.centimes && $0.devise == nouvelle.devise
                && abs($0.date.timeIntervalSince(nouvelle.date)) <= fenetreDoublon
        }
        .min { abs($0.date.timeIntervalSince(nouvelle.date)) < abs($1.date.timeIntervalSince(nouvelle.date)) }?
        .id
}

public enum RaisonVerification: String, Codable, Sendable {
    case doublonPossible, deviseEtrangere
}

public enum ErreurCapture: Error, Equatable, Sendable {
    case montantNul
}

/// Valide une capture : un montant nul est refusé, un montant négatif (remboursement) est accepté,
/// une devise autre que EUR est marquée à vérifier.
public func validerCapture(centimes: Int, devise: String) -> Result<RaisonVerification?, ErreurCapture> {
    if centimes == 0 { return .failure(.montantNul) }
    return .success(devise == "EUR" ? nil : .deviseEtrangere)
}
