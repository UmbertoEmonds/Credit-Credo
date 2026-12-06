import SwiftUI
import CredoCore

/// Carte de l'accueil : titre et référence de l'évangile du jour ; ouvre la page Bible.
struct CarteEvangile: View {
    let service: ServiceAELF
    let action: () -> Void

    private var titre: String {
        if case .pret(let e, _) = service.etat { return e.titre ?? "Évangile du jour" }
        return "Évangile du jour"
    }

    private var reference: String? {
        if case .pret(let e, _) = service.etat { return e.reference }
        return nil
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "book").font(.title2).foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(titre).font(.headline).foregroundStyle(.primary).multilineTextAlignment(.leading)
                    if let reference { Text(reference).font(.subheadline).foregroundStyle(.secondary) }
                }
                Spacer()
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Évangile du jour")
        .accessibilityValue([titre, reference].compactMap { $0 }.joined(separator: ", "))
    }
}
