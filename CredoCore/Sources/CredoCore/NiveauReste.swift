/// Palier de couleur du « reste cette semaine » selon la part du budget encore disponible.
public enum NiveauReste: Sendable, Equatable {
    case confortable, attention, critique
}

/// Confortable dès 70 % du budget, attention de 40 % (inclus) à 70 % (exclu),
/// critique en dessous de 40 %, si le reste est négatif ou si le budget est nul ou négatif.
/// Calcul en entiers (centimes) : aucun `Double`.
public func niveauReste(reste: Int, budget: Int) -> NiveauReste {
    guard budget > 0, reste >= 0 else { return .critique }
    if reste * 100 >= budget * 70 { return .confortable }
    if reste * 100 >= budget * 40 { return .attention }
    return .critique
}
