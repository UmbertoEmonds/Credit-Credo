import SwiftUI

// Seul fichier à connaître Liquid Glass : tout est gardé par `#available(iOS 27.2, *)` et
// renvoie la vue inchangée en dessous, pour que l'apparence antérieure reste identique.

/// Surface de carte : verre neutre, ou surface opaque si « Réduire la transparence » ; bordure nette si contraste augmenté.
private struct CarteVerre: ViewModifier {
    let rayon: CGFloat
    @Environment(\.accessibilityReduceTransparency) private var opaque
    @Environment(\.colorSchemeContrast) private var contraste

    func body(content: Content) -> some View {
        if #available(iOS 27.2, *) {
            let forme = RoundedRectangle(cornerRadius: rayon, style: .continuous)
            Group {
                if opaque {
                    content.padding(16).background(Color(.secondarySystemGroupedBackground), in: forme)
                } else {
                    content.padding(16).glassEffect(.regular, in: forme)
                }
            }
            .overlay { if contraste == .increased { forme.strokeBorder(.primary.opacity(0.6), lineWidth: 1).allowsHitTesting(false) } }
            .listRowBackground(Color.clear) // la carte remplace le fond de la ligne
        } else {
            content
        }
    }
}

/// Ressort amorti sur un changement de valeur ; simple fondu si « Réduire les animations ».
private struct AnimationVerre<V: Equatable>: ViewModifier {
    let valeur: V
    @Environment(\.accessibilityReduceMotion) private var reduit

    func body(content: Content) -> some View {
        if #available(iOS 27.2, *) {
            content.animation(reduit ? .easeInOut(duration: 0.2) : .spring(response: 0.35, dampingFraction: 1), value: valeur)
        } else {
            content
        }
    }
}

/// Fond doux sous le verre : dégradé vert très léger, plus sombre en mode sombre.
private struct FondVerre: ViewModifier {
    @Environment(\.colorScheme) private var schema

    func body(content: Content) -> some View {
        if #available(iOS 27.2, *) {
            let haut = Color.green.opacity(schema == .dark ? 0.22 : 0.12)
            let bas = schema == .dark ? Color.black : Color(.systemGroupedBackground)
            content
                .scrollContentBackground(.hidden)
                .background(LinearGradient(colors: [haut, bas], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        } else {
            content
        }
    }
}

/// Bouton en verre (teinté et proéminent si `teinte`), opaque si « Réduire la transparence ».
/// Pose aussi le style d'origine sous 27.2 : un style intérieur l'emporterait sur celui-ci.
private struct BoutonVerre: ViewModifier {
    let teinte: Color?
    @Environment(\.accessibilityReduceTransparency) private var opaque
    @Environment(\.colorSchemeContrast) private var contraste

    func body(content: Content) -> some View {
        if #available(iOS 27.2, *) {
            if opaque {
                if teinte != nil { content.buttonStyle(.borderedProminent).tint(teinte) } else { content.buttonStyle(.bordered) }
            } else if let teinte {
                content.buttonStyle(.glassProminent).tint(teinte).overlay { bordure }
            } else {
                content.buttonStyle(.glass).overlay { bordure }
            }
        } else if teinte != nil {
            content.buttonStyle(.borderedProminent)
        } else {
            content.buttonStyle(.bordered)
        }
    }

    @ViewBuilder private var bordure: some View {
        if contraste == .increased { Capsule().strokeBorder(.primary.opacity(0.6), lineWidth: 1).allowsHitTesting(false) }
    }
}

/// Bouton de barre d'outils : glass proéminent teinté ; inchangé sous 27.2.
private struct BoutonBarreVerre: ViewModifier {
    let teinte: Color

    func body(content: Content) -> some View {
        if #available(iOS 27.2, *) {
            content.buttonStyle(.glassProminent).tint(teinte)
        } else {
            content
        }
    }
}

extension View {
    /// Bouton de barre d'outils pour l'action principale (teinté).
    func boutonBarreVerre(teinte: Color = .green) -> some View { modifier(BoutonBarreVerre(teinte: teinte)) }

    /// Carte de verre neutre (ne jamais l'empiler sur un autre verre).
    func carteVerre(rayon: CGFloat = 24) -> some View { modifier(CarteVerre(rayon: rayon)) }

    /// Bouton de verre ; `teinte` pour l'action principale. Remplace `.buttonStyle(...)`.
    func boutonVerre(teinte: Color? = nil) -> some View { modifier(BoutonVerre(teinte: teinte)) }

    /// Dégradé vert très doux derrière une liste ou un formulaire.
    func fondVerre() -> some View { modifier(FondVerre()) }

    /// Regroupe des formes de verre voisines pour qu'elles se fondent.
    @ViewBuilder func groupeVerre() -> some View {
        if #available(iOS 27.2, *) { GlassEffectContainer { self } } else { self }
    }

    /// Ressort amorti (fondu si animations réduites) quand `valeur` change.
    func animationVerre<V: Equatable>(valeur: V) -> some View { modifier(AnimationVerre(valeur: valeur)) }

    /// Retour haptique à chaque changement du déclencheur : léger à l'enregistrement, erreur sinon.
    @ViewBuilder func retourHaptique<T: Equatable>(_ declencheur: T, succes: Bool) -> some View {
        if #available(iOS 27.2, *) {
            sensoryFeedback(succes ? .impact(weight: .light) : .error, trigger: declencheur)
        } else {
            self
        }
    }
}
