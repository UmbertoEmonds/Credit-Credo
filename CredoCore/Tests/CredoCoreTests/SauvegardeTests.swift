import Foundation
import Testing
@testable import CredoCore

@Suite struct SauvegardeTests {
    @Test func allerRetourIdentique() throws {
        let s = sauvegardeTest(depenses: [depenseSauvegardeTest()])
        let relue = try decoder(try encoder(s))
        #expect(relue == s)
    }

    @Test func jsonTronqueIllisible() {
        #expect(throws: ErreurSauvegarde.illisible) { try decoder(Data("{\"version\":2,".utf8)) }
    }

    @Test func versionFutureRefusee() {
        let data = Data("{\"version\":3,\"nouveauFormat\":true}".utf8)
        #expect(throws: ErreurSauvegarde.versionNonSupportee(3)) { try decoder(data) }
    }

    @Test func categorieInconnueRefusee() throws {
        let data = try encoder(sauvegardeTest(depenses: [depenseSauvegardeTest(categorie: "Inexistante")]))
        #expect {
            try decoder(data)
        } throws: { erreur in
            if case .incoherente = (erreur as? ErreurSauvegarde) { return true } else { return false }
        }
    }

    @Test func idsDupliquesRefuses() throws {
        let id = UUID()
        let data = try encoder(sauvegardeTest(depenses: [depenseSauvegardeTest(id: id), depenseSauvegardeTest(id: id)]))
        #expect {
            try decoder(data)
        } throws: { erreur in
            if case .incoherente = (erreur as? ErreurSauvegarde) { return true } else { return false }
        }
    }

    @Test(arguments: [1, 0, -1])
    func ancienneVersionRefusee(version: Int) {
        #expect(throws: ErreurSauvegarde.ancienneVersion(version)) { try decoder(try encoder(sauvegardeTest(version: version))) }
    }
}
