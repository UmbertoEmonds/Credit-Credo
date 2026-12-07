import Combine
import Foundation
import SwiftData
import WidgetKit
import CredoCore

enum ErreurDepot: LocalizedError {
    case budgetLePlusAncien

    var errorDescription: String? {
        switch self {
        case .budgetLePlusAncien: "Le premier budget ne peut pas être supprimé : modifie plutôt son montant."
        }
    }
}

/// Accès aux données : toute lecture/écriture SwiftData de l'app passe par ici.
@MainActor
struct Depot {
    let contexte: ModelContext

    /// Calendrier grégorien en Europe/Paris, partagé par les écrans.
    nonisolated static let calendrier: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Paris")!
        return c
    }()

    /// Minuit passé pendant que l'app reste ouverte : les écrans datés se redessinent.
    nonisolated static var changementDeJour: Publishers.ReceiveOn<NotificationCenter.Publisher, RunLoop> {
        NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)
    }

    /// Clé `UserDefaults` de la dernière capture Apple Pay (relue par les tâches suivantes).
    static let cleDerniereCaptureApplePay = "derniereCaptureApplePay"

    /// Clé `UserDefaults` de la dernière sauvegarde JSON réellement exportée (relue par la tâche 9).
    static let cleDerniereSauvegarde = "derniereSauvegarde"

    /// Base vide : insère toutes les valeurs par défaut. Sinon, ajoute seulement les catégories par défaut
    /// absentes (« Autre », arrivée après la v1.0) : un second lancement ne duplique rien.
    /// Un échec de lecture ou d'écriture est remonté : on ne sème jamais sur la foi d'une lecture ratée.
    func amorcer() throws {
        let existantes = Set(try contexte.fetch(FetchDescriptor<CategorieModele>()).map(\.nom))
        if existantes.isEmpty {
            Defauts.regles.forEach { contexte.insert(RegleModele($0)) }
            Defauts.budgets.forEach { contexte.insert(BudgetModele($0)) }
        }
        let manquantes = Defauts.categories.filter { !existantes.contains($0.nom) }
        guard !manquantes.isEmpty else { return }
        manquantes.forEach { contexte.insert(CategorieModele($0)) }
        try enregistrerEtActualiser()
    }

    @discardableResult
    func ajouter(centimes: Int, devise: String, commercant: String?, categorie: String?, note: String?,
                 source: Source, date: Date = .now) throws -> DepenseModele {
        var raison: RaisonVerification?
        switch validerCapture(centimes: centimes, devise: devise) {
        case .failure(let erreur): throw erreur
        case .success(let r): raison = r
        }

        let nomCategorie = categorie ?? categoriser(commercant ?? "", regles: reglesInfo())
        let nouvelle = DepenseModele(centimes: centimes, devise: devise, date: date, commercant: commercant,
                                     categorie: nomCategorie, note: note, source: source, raison: raison)

        if raison == nil {
            let jour: TimeInterval = 24 * 3600
            let voisines = depenses(entre: date.addingTimeInterval(-jour), et: date.addingTimeInterval(jour))
            let comptes = comptesParCategorie()
            if doublonPossible(info(nouvelle, comptes: comptes), parmi: voisines.map { info($0, comptes: comptes) }) != nil {
                nouvelle.raison = .doublonPossible
            }
        }

        contexte.insert(nouvelle)
        try enregistrerEtActualiser()
        if source == .applePay {
            UserDefaults.standard.set(Date.now, forKey: Self.cleDerniereCaptureApplePay)
        }
        return nouvelle
    }

    func etatPeriodeCourante(maintenant: Date = .now) -> EtatPeriode {
        etatPeriode(Periode.contenant(maintenant))
    }

    func etatPeriode(_ periode: Periode) -> EtatPeriode {
        let comptes = comptesParCategorie()
        return CredoCore.etatPeriode(periode,
                                     depenses: toutesLesDepenses().map { info($0, comptes: comptes) },
                                     budgets: budgetsDates())
    }

    /// Total par catégorie (EUR, catégories qui comptent pour le budget), du plus gros au plus petit.
    /// Les remboursements (négatifs) sont déduits de leur catégorie.
    func totauxParCategorie(_ periode: Periode) -> [(categorie: String, centimes: Int)] {
        let comptes = comptesParCategorie()
        var totaux: [String: Int] = [:]
        for d in toutesLesDepenses() where periode.contient(d.date) && d.devise == "EUR" && (comptes[d.categorie] ?? true) {
            totaux[d.categorie, default: 0] += d.centimes
        }
        return totaux.map { (categorie: $0.key, centimes: $0.value) }
            .sorted { $0.centimes != $1.centimes ? $0.centimes > $1.centimes : $0.categorie < $1.categorie }
    }

    func depensesDeLaPeriode(maintenant: Date = .now) -> [DepenseModele] {
        let periode = Periode.contenant(maintenant)
        return depenses(entre: periode.debut, et: periode.fin).filter { periode.contient($0.date) }
    }

    func exporter() throws -> Sauvegarde {
        Sauvegarde(
            version: Sauvegarde.versionActuelle,
            creeLe: .now,
            depenses: try contexte.fetch(FetchDescriptor<DepenseModele>(sortBy: [SortDescriptor(\.date)])).map {
                DepenseSauvegardee(id: $0.id, centimes: $0.centimes, devise: $0.devise, date: $0.date,
                                   commercant: $0.commercant, categorie: $0.categorie, note: $0.note,
                                   source: $0.source, raisonVerification: $0.raison)
            },
            categories: try contexte.fetch(FetchDescriptor<CategorieModele>(sortBy: [SortDescriptor(\.ordre)])).map {
                CategorieDefaut(nom: $0.nom, symbole: $0.symbole, ordre: $0.ordre,
                                objectifMensuelCentimes: $0.objectifMensuelCentimes,
                                comptePourSemaine: $0.comptePourSemaine, dansGrille: $0.dansGrille)
            },
            regles: try contexte.fetch(FetchDescriptor<RegleModele>(sortBy: [SortDescriptor(\.ordre)])).map {
                RegleInfo(motif: $0.motif, categorie: $0.categorie, ordre: $0.ordre)
            },
            budgets: try contexte.fetch(FetchDescriptor<BudgetModele>(sortBy: [SortDescriptor(\.dateEffet)])).map {
                BudgetDate(centimes: $0.centimes, dateEffet: $0.dateEffet)
            })
    }

    /// Remplace toutes les données. À n'appeler qu'avec une sauvegarde déjà validée par `decoder`.
    func remplacerTout(par s: Sauvegarde) throws {
        // Deux enregistrements distincts : tout vider, puis tout insérer. Supprimer et réinsérer les mêmes
        // clés `.unique` (id, nom) dans un seul `save` a un comportement SwiftData incertain.
        // Si l'insertion échoue, l'état d'avant (relu ici) est remis en place.
        let avant = try exporter()
        do {
            try vider()
            try inserer(s)
            try amorcer()
        } catch {
            contexte.rollback()
            try? vider()
            try? inserer(avant)
            throw error
        }
    }

    /// Supprime objet par objet (pas de suppression en masse) puis enregistre.
    private func vider() throws {
        try contexte.fetch(FetchDescriptor<DepenseModele>()).forEach { contexte.delete($0) }
        try contexte.fetch(FetchDescriptor<CategorieModele>()).forEach { contexte.delete($0) }
        try contexte.fetch(FetchDescriptor<RegleModele>()).forEach { contexte.delete($0) }
        try contexte.fetch(FetchDescriptor<BudgetModele>()).forEach { contexte.delete($0) }
        try contexte.save()
    }

    private func inserer(_ s: Sauvegarde) throws {
        s.categories.forEach { contexte.insert(CategorieModele($0)) }
        s.regles.forEach { contexte.insert(RegleModele($0)) }
        s.budgets.forEach { contexte.insert(BudgetModele($0)) }
        for d in s.depenses {
            contexte.insert(DepenseModele(id: d.id, centimes: d.centimes, devise: d.devise, date: d.date,
                                          commercant: d.commercant, categorie: d.categorie, note: d.note,
                                          source: d.source, raison: d.raisonVerification))
        }
        try enregistrerEtActualiser()
    }

    // MARK: - Écritures et lectures pour les écrans

    /// Enregistre les modifications en attente ; annule tout en cas d'échec.
    func enregistrerModifications() throws {
        try enregistrerEtActualiser()
    }

    /// Seul point d'enregistrement : sans le rollback, une insertion en attente serait persistée plus tard
    /// par l'enregistrement automatique ; après un succès, le widget relit tout de suite la base.
    private func enregistrerEtActualiser() throws {
        do { try contexte.save() } catch {
            contexte.rollback()
            throw error
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    func supprimer(_ depense: DepenseModele) throws {
        try supprimer([depense])
    }

    /// Suppression atomique : un seul enregistrement, annulé en bloc en cas d'échec.
    func supprimer(_ depenses: [DepenseModele]) throws {
        depenses.forEach { contexte.delete($0) }
        try enregistrerModifications()
    }

    /// Un budget déjà daté du même jour est remplacé plutôt que dupliqué.
    func ajouterBudget(centimes: Int, dateEffet: Date) throws {
        budgets().filter { $0.dateEffet == dateEffet }.forEach { contexte.delete($0) }
        contexte.insert(BudgetModele(BudgetDate(centimes: centimes, dateEffet: dateEffet)))
        try enregistrerModifications()
    }

    /// Correction du montant : vaut aussi pour les périodes déjà commencées que ce budget couvre.
    func modifierBudget(_ b: BudgetModele, centimes: Int) throws {
        b.centimes = centimes
        try enregistrerModifications()
    }

    /// Refuse de supprimer le budget le plus ancien : sans lui, les périodes situées avant
    /// le budget suivant n'auraient plus de budget (reste à 0 €). Garde aussi au moins un budget.
    func supprimerBudget(_ b: BudgetModele) throws {
        guard let plusAncien = budgets().last, plusAncien.persistentModelID != b.persistentModelID else {
            throw ErreurDepot.budgetLePlusAncien
        }
        contexte.delete(b)
        try enregistrerModifications()
    }

    func budgets() -> [BudgetModele] {
        (try? contexte.fetch(FetchDescriptor<BudgetModele>(sortBy: [SortDescriptor(\.dateEffet, order: .reverse)]))) ?? []
    }

    func categories() -> [CategorieModele] {
        (try? contexte.fetch(FetchDescriptor<CategorieModele>(sortBy: [SortDescriptor(\.ordre)]))) ?? []
    }

    // MARK: - Lectures internes

    private func toutesLesDepenses() -> [DepenseModele] {
        (try? contexte.fetch(FetchDescriptor<DepenseModele>())) ?? []
    }

    /// Dépenses dont la date est dans [debut, fin], de la plus récente à la plus ancienne.
    private func depenses(entre debut: Date, et fin: Date) -> [DepenseModele] {
        let descripteur = FetchDescriptor<DepenseModele>(
            predicate: #Predicate { $0.date >= debut && $0.date <= fin },
            sortBy: [SortDescriptor(\.date, order: .reverse)])
        return (try? contexte.fetch(descripteur)) ?? []
    }

    private func reglesInfo() -> [RegleInfo] {
        let modeles = (try? contexte.fetch(FetchDescriptor<RegleModele>())) ?? []
        return modeles.map { RegleInfo(motif: $0.motif, categorie: $0.categorie, ordre: $0.ordre) }
    }

    private func budgetsDates() -> [BudgetDate] {
        let modeles = (try? contexte.fetch(FetchDescriptor<BudgetModele>())) ?? []
        return modeles.map { BudgetDate(centimes: $0.centimes, dateEffet: $0.dateEffet) }
    }

    private func comptesParCategorie() -> [String: Bool] {
        let modeles = (try? contexte.fetch(FetchDescriptor<CategorieModele>())) ?? []
        return Dictionary(modeles.map { ($0.nom, $0.comptePourSemaine) }, uniquingKeysWith: { premier, _ in premier })
    }

    /// Catégorie inconnue : la dépense compte.
    private func info(_ d: DepenseModele, comptes: [String: Bool]) -> DepenseInfo {
        DepenseInfo(id: d.id, centimes: d.centimes, devise: d.devise, date: d.date, commercant: d.commercant,
                    comptePourSemaine: comptes[d.categorie] ?? true, aVerifier: d.raison != nil, source: d.source)
    }
}
