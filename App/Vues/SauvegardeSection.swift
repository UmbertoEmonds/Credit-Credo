import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import CredoCore

/// Document JSON déjà encodé, présenté au sélecteur de fichiers système.
struct DocumentSauvegarde: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    let donnees: Data

    init(donnees: Data) { self.donnees = donnees }
    init(configuration: ReadConfiguration) throws {
        guard let d = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        donnees = d
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: donnees)
    }
}

struct SauvegardeSection: View {
    @Environment(\.modelContext) private var contexte
    @State private var dateDerniere = UserDefaults.standard.object(forKey: Depot.cleDerniereSauvegarde) as? Date

    @State private var document: DocumentSauvegarde?
    @State private var nomFichier = "budget.json"
    @State private var exportEnCours = false
    @State private var importEnCours = false
    @State private var aRestaurer: Sauvegarde?
    @State private var message: String?

    private var depot: Depot { Depot(contexte: contexte) }

    private static func nom(pour date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "Europe/Paris")
        f.dateFormat = "yyyy-MM-dd"
        return "budget-\(f.string(from: date)).json"
    }

    private var enRetard: Bool {
        guard let d = dateDerniere else { return true }
        return Date.now.timeIntervalSince(d) > 7 * 86_400
    }

    private var texteIndicateur: String {
        guard let d = dateDerniere else { return "Dernière sauvegarde : jamais" }
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.unitsStyle = .full
        return "Dernière sauvegarde : \(f.localizedString(for: d, relativeTo: .now))"
    }

    var body: some View {
        Section {
            Text(texteIndicateur).foregroundStyle(enRetard ? Color.orange : Color.secondary)
            Button("Exporter une sauvegarde") { preparerExport() }
            Button("Importer une sauvegarde") { importEnCours = true }
        } header: {
            Text("Sauvegarde")
        } footer: {
            Text("L'app expire tous les 7 jours : exporte régulièrement vers Fichiers ou iCloud Drive.")
        }
        .fileExporter(isPresented: $exportEnCours, document: document, contentType: .json,
                      defaultFilename: nomFichier) { resultat in
            switch resultat {
            case .success:
                let maintenant = Date.now
                UserDefaults.standard.set(maintenant, forKey: Depot.cleDerniereSauvegarde)
                dateDerniere = maintenant
            case .failure(let e):
                message = "Export impossible : \(e.localizedDescription)"
            }
        }
        .fileImporter(isPresented: $importEnCours, allowedContentTypes: [.json]) { resultat in
            lire(resultat)
        }
        .confirmationDialog(
            "Remplacer toutes les données (\(aRestaurer?.depenses.count ?? 0) dépenses) ?",
            isPresented: Binding(get: { aRestaurer != nil }, set: { if !$0 { aRestaurer = nil } }),
            titleVisibility: .visible
        ) {
            Button("Remplacer", role: .destructive) { restaurer() }
            Button("Annuler", role: .cancel) { aRestaurer = nil }
        }
        .alert("Sauvegarde", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(message ?? "") }
    }

    private func preparerExport() {
        do {
            let donnees = try encoder(try depot.exporter())
            document = DocumentSauvegarde(donnees: donnees)
            nomFichier = Self.nom(pour: .now)
            exportEnCours = true
        } catch {
            message = "Export impossible : \(error.localizedDescription)"
        }
    }

    private func lire(_ resultat: Result<URL, Error>) {
        switch resultat {
        case .failure(let e):
            if (e as? CocoaError)?.code == .userCancelled { return }
            message = "Fichier illisible ou incomplet (\(e.localizedDescription))"
        case .success(let url):
            let acces = url.startAccessingSecurityScopedResource()
            defer { if acces { url.stopAccessingSecurityScopedResource() } }
            let donnees: Data
            do { donnees = try Data(contentsOf: url) } catch {
                message = "Fichier illisible ou incomplet"
                return
            }
            do {
                aRestaurer = try decoder(donnees)
            } catch {
                switch error {
                case .illisible: message = "Fichier illisible ou incomplet"
                case .ancienneVersion: message = "Sauvegarde d'une ancienne version de l'appli (budgets hebdomadaires) : non importable"
                case .versionNonSupportee(let v): message = "Sauvegarde créée par une version plus récente (v\(v))"
                case .incoherente(let m): message = m
                }
            }
        }
    }

    private func restaurer() {
        guard let s = aRestaurer else { return }
        aRestaurer = nil
        do {
            try depot.remplacerTout(par: s)
        } catch {
            message = "Restauration impossible, tes données sont intactes : \(error.localizedDescription)"
        }
    }
}
