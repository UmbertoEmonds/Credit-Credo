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
        Depot(contexte: conteneur.mainContext).amorcerSiVide()
    }

    var body: some Scene {
        WindowGroup {
            Text("Budget")
        }
        .modelContainer(conteneur)
    }
}
