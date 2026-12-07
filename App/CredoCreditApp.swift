import SwiftUI
import SwiftData
import UIKit

/// Relaie l'action rapide de l'icône (démarrage à froid ou à chaud) vers l'interface SwiftUI.
@MainActor
final class ActionRapide: ObservableObject {
    static let partage = ActionRapide()
    static let typeAjouter = "app.credocredit.ajouter"
    @Published var ajoutDemande = false
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}

final class SceneDelegate: NSObject, UIWindowSceneDelegate {
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        if let item = connectionOptions.shortcutItem { traiter(item) }
    }

    func windowScene(_ windowScene: UIWindowScene, performActionFor shortcutItem: UIApplicationShortcutItem,
                     completionHandler: @escaping (Bool) -> Void) {
        completionHandler(traiter(shortcutItem))
    }

    @discardableResult
    private func traiter(_ item: UIApplicationShortcutItem) -> Bool {
        guard item.type == ActionRapide.typeAjouter else { return false }
        Task { @MainActor in ActionRapide.partage.ajoutDemande = true }
        return true
    }
}

@main
struct CredoCreditApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegue
    @StateObject private var action = ActionRapide.partage
    private let conteneur: ModelContainer

    init() {
        do {
            conteneur = try Stockage.ouvrir()
        } catch {
            fatalError("Impossible d'ouvrir la base de données : \(error)")
        }
        do {
            try Depot(contexte: conteneur.mainContext).amorcer()
        } catch {
            fatalError("Impossible d'initialiser les données par défaut : \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            AccueilVue(ajoutOuvert: $action.ajoutDemande)
                .tint(.green)
                .onOpenURL { url in
                    // Toucher le widget : credocredit://ajouter ouvre la feuille d'ajout.
                    if url.scheme == "credocredit", url.host == "ajouter" { action.ajoutDemande = true }
                }
        }
        .modelContainer(conteneur)
    }
}
