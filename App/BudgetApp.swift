import SwiftUI
import SwiftData

@main
struct BudgetApp: App {
    private let conteneur: ModelContainer

    init() {
        do {
            conteneur = try ModelContainer.budget()
        } catch {
            fatalError("Impossible d'ouvrir la base de données : \(error)")
        }
        do {
            try Depot(contexte: conteneur.mainContext).amorcerSiVide()
        } catch {
            fatalError("Impossible d'initialiser les données par défaut : \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            Text("Budget")
        }
        .modelContainer(conteneur)
    }
}
