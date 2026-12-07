import Foundation
import SwiftData
import CredoCore

/// Choix de la base au lancement. La base du groupe est lue par le widget ; l'ancienne (bac à sable de l'app)
/// n'est jamais modifiée ni supprimée : en cas de doute, on reste dessus.
enum Stockage {
    static let cleMarqueur = "baseDansLeGroupe"

    @MainActor
    static func ouvrir() throws -> ModelContainer {
        let defauts = UserDefaults.standard
        let marqueur = defauts.bool(forKey: cleMarqueur)
        // Une fois le marqueur posé, l'ancienne base n'est plus jamais ouverte.
        if marqueur { return try ModelContainer.credoCredit() }

        // Sans marqueur, un groupe impossible à ouvrir ne doit pas empêcher l'app de démarrer.
        let ancienne = try ModelContainer.ancienneBase()
        guard let groupe = try? ModelContainer.credoCredit() else { return ancienne }
        let groupeVide = estVide(groupe)
        let ancienneVide = estVide(ancienne)
        // Calculé seulement si la décision en dépend (les deux bases contiennent des données).
        let contient = !groupeVide && !ancienneVide && idsDepenses(groupe).isSuperset(of: idsDepenses(ancienne))
        switch decisionStockage(marqueurPose: false, groupeVide: groupeVide, ancienneVide: ancienneVide,
                                groupeContientAncienne: contient) {
        case .ancienne:
            return ancienne
        case .groupe:
            poserMarqueur()
            return groupe
        case .migrer:
            if migrer(de: ancienne, vers: groupe) {
                poserMarqueur()
                return groupe
            }
            viderLeGroupe(groupe)
            return ancienne
        }
    }

    /// Le flush immédiat réduit le risque de perdre le marqueur si l'app est tuée juste après.
    private static func poserMarqueur() {
        UserDefaults.standard.set(true, forKey: cleMarqueur)
        UserDefaults.standard.synchronize()
    }

    @MainActor
    private static func idsDepenses(_ conteneur: ModelContainer) -> Set<UUID> {
        let depenses = (try? conteneur.mainContext.fetch(FetchDescriptor<DepenseModele>())) ?? []
        return Set(depenses.map(\.id))
    }

    /// Une base sans aucune catégorie n'a jamais été amorcée : on la considère vide.
    @MainActor
    private static func estVide(_ conteneur: ModelContainer) -> Bool {
        let n = try? conteneur.mainContext.fetchCount(FetchDescriptor<CategorieModele>())
        return n == 0
    }

    /// Copie l'ancienne base dans celle du groupe, puis vérifie les comptes. Ne lit l'ancienne qu'en lecture.
    @MainActor
    private static func migrer(de ancienne: ModelContainer, vers groupe: ModelContainer) -> Bool {
        do {
            let sauvegarde = try Depot(contexte: ancienne.mainContext).exporter()
            try Depot(contexte: groupe.mainContext).remplacerTout(par: sauvegarde)
            let copie = try Depot(contexte: groupe.mainContext).exporter()
            // `remplacerTout` termine par `amorcer()` : le groupe peut avoir plus de catégories (« Autre »),
            // jamais moins.
            let nomsCopies = Set(copie.categories.map(\.nom))
            return Set(copie.depenses.map(\.id)) == Set(sauvegarde.depenses.map(\.id))
                && copie.regles.count == sauvegarde.regles.count
                && copie.budgets.count == sauvegarde.budgets.count
                && Set(sauvegarde.categories.map(\.nom)).isSubset(of: nomsCopies)
        } catch {
            return false
        }
    }

    /// Supprime objet par objet (comme `Depot`) pour que le groupe soit vide au prochain essai.
    @MainActor
    private static func viderLeGroupe(_ groupe: ModelContainer) {
        let contexte = groupe.mainContext
        contexte.rollback()
        try? contexte.fetch(FetchDescriptor<DepenseModele>()).forEach { contexte.delete($0) }
        try? contexte.fetch(FetchDescriptor<CategorieModele>()).forEach { contexte.delete($0) }
        try? contexte.fetch(FetchDescriptor<RegleModele>()).forEach { contexte.delete($0) }
        try? contexte.fetch(FetchDescriptor<BudgetModele>()).forEach { contexte.delete($0) }
        try? contexte.save()
    }
}
