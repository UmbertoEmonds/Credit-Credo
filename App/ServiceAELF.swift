import Foundation
import Observation
import CredoCore

/// Récupère l'évangile du jour sur api.aelf.org (seule la date est envoyée) et garde le dernier reçu sur le téléphone.
@MainActor @Observable
final class ServiceAELF {
    enum Etat {
        case chargement
        case pret(Evangile, horsConnexion: Bool)
        case erreur(String)
    }

    private(set) var etat: Etat = .chargement
    private var enCours = false
    private static let cle = "dernierEvangile"

    private var cache: Evangile? {
        get {
            guard let data = UserDefaults.standard.data(forKey: Self.cle) else { return nil }
            return try? JSONDecoder().decode(Evangile.self, from: data)
        }
        set {
            guard let newValue, let data = try? JSONEncoder().encode(newValue) else { return }
            UserDefaults.standard.set(data, forKey: Self.cle)
        }
    }

    static func jourISO(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = Depot.calendrier.timeZone
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    func charger(maintenant: Date = .now) async {
        guard !enCours else { return }
        enCours = true
        defer { enCours = false }
        let enCache = cache
        if let enCache, enCache.date == Self.jourISO(maintenant) {
            etat = .pret(enCache, horsConnexion: false)
            return
        }
        if enCache == nil { etat = .chargement }
        var requete = URLRequest(url: urlMesse(maintenant))
        requete.timeoutInterval = 15
        do {
            // Tâche détachée de l'appelant : quitter l'accueil annule son `.task`, et une requête annulée
            // passerait à tort pour une coupure réseau (« hors connexion »).
            let (data, reponse) = try await Task { try await URLSession.shared.data(for: requete) }.value
            guard (reponse as? HTTPURLResponse)?.statusCode == 200 else { throw ErreurEvangile.absent }
            let evangile = try lireEvangile(data)
            cache = evangile
            etat = .pret(evangile, horsConnexion: false)
        } catch {
            if let enCache {
                etat = .pret(enCache, horsConnexion: true)
            } else {
                etat = .erreur("Évangile indisponible : vérifie ta connexion.")
            }
        }
    }
}
