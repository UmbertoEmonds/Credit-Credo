import Foundation
import Testing
@testable import BudgetCore

private func depense(id: UUID = UUID(), categorie: String = "Restos et bars") -> DepenseSauvegardee {
    DepenseSauvegardee(id: id, centimes: -1250, devise: "JPY", date: paris(2026, 12, 8, 12, 30),
                       commercant: "Crêperie", categorie: categorie, note: "déjeuner",
                       source: .applePay, raisonVerification: .deviseEtrangere)
}

private func sauvegarde(version: Int = Sauvegarde.versionActuelle, depenses: [DepenseSauvegardee]) -> Sauvegarde {
    Sauvegarde(version: version, creeLe: paris(2026, 12, 9, 8, 0), depenses: depenses,
               categories: Defauts.categories, regles: Defauts.regles, budgets: Defauts.budgets)
}

@Suite struct SauvegardeTests {
    @Test func allerRetourIdentique() throws {
        let s = sauvegarde(depenses: [depense()])
        let relue = try decoder(try encoder(s))
        #expect(relue == s)
    }

    @Test func jsonTronqueIllisible() {
        #expect(throws: ErreurSauvegarde.illisible) { try decoder(Data("{\"version\":1,".utf8)) }
    }

    @Test func versionFutureRefusee() {
        let data = Data("{\"version\":2,\"nouveauFormat\":true}".utf8)
        #expect(throws: ErreurSauvegarde.versionNonSupportee(2)) { try decoder(data) }
    }

    @Test func categorieInconnueRefusee() throws {
        let data = try encoder(sauvegarde(depenses: [depense(categorie: "Inexistante")]))
        #expect {
            try decoder(data)
        } throws: { erreur in
            if case .incoherente = (erreur as? ErreurSauvegarde) { return true } else { return false }
        }
    }

    @Test func idsDupliquesRefuses() throws {
        let id = UUID()
        let data = try encoder(sauvegarde(depenses: [depense(id: id), depense(id: id)]))
        #expect {
            try decoder(data)
        } throws: { erreur in
            if case .incoherente = (erreur as? ErreurSauvegarde) { return true } else { return false }
        }
    }
}
