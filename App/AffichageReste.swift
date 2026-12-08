import SwiftUI
import CredoCore

// Partagé par l'appli et le widget : un seul endroit pour la couleur, le texte des jours et la barre.

/// Couleur du reste selon son palier (accueil, détail du mois et widget).
func couleurReste(_ niveau: NiveauReste) -> Color {
    switch niveau {
    case .confortable: .green
    case .attention: .orange
    case .critique: .red
    }
}

/// « encore 4 jours », « encore 2 jours », puis « dernier jour » : le compte inclut aujourd'hui,
/// donc « encore 1 jour » se lirait à tort comme « il reste demain ».
func texteJours(_ n: Int) -> String {
    n > 1 ? "encore \(n) jours" : "dernier jour"
}

/// Part du budget dépensée, bornée à 0...1 ; sans budget, la barre est pleine dès la première dépense.
func ratioDepense(depense: Int, budget: Int) -> Double {
    budget > 0 ? min(max(Double(depense) / Double(budget), 0), 1) : (depense > 0 ? 1 : 0)
}
