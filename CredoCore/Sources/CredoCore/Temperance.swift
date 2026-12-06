import Foundation

/// Les trois sous-thèmes de la page « La tempérance ».
public enum SousTheme: String, Codable, CaseIterable, Sendable {
    case argent, depense, avarice

    public var titre: String {
        switch self {
        case .argent: "L'argent et les pièces"
        case .depense: "La dépense"
        case .avarice: "L'avarice"
        }
    }
}

/// Un passage biblique (texte de la traduction liturgique AELF, versets séparés par un saut de ligne).
public struct PassageBiblique: Codable, Equatable, Identifiable, Sendable {
    public let id: String // ex. "Mc-12-41-44"
    public let reference: String // ex. "Mc 12, 41-44"
    public let titre: String
    public let sousTheme: SousTheme
    public let texte: String
}

public enum Temperance {
    /// Corpus embarqué (`Resources/temperance.json`).
    public static let passages: [PassageBiblique] = {
        guard let url = Bundle.module.url(forResource: "temperance", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let passages = try? JSONDecoder().decode([PassageBiblique].self, from: data)
        else { fatalError("temperance.json manquant ou illisible") }
        return passages
    }()

    /// Premier jour du cycle : 7 décembre 2026, 00:00 à Paris.
    public static let depart: Date =
        calendrierParis.date(from: DateComponents(year: 2026, month: 12, day: 7))!
}

/// Générateur déterministe SplitMix64.
private struct SplitMix64: RandomNumberGenerator {
    var etat: UInt64
    mutating func next() -> UInt64 {
        etat &+= 0x9E37_79B9_7F4A_7C15
        var z = etat
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

/// Passage du jour : permutation fixe des passages (Fisher-Yates, graine « CRED »),
/// indice = nombre de jours (calendrier Paris) depuis `depart`, modulo le nombre de passages.
public func passageDuJour(_ date: Date, parmi passages: [PassageBiblique], depart: Date) -> PassageBiblique {
    precondition(!passages.isEmpty, "aucun passage")
    var ordre = Array(passages.indices)
    var generateur = SplitMix64(etat: 0x4352_4544)
    for i in stride(from: ordre.count - 1, to: 0, by: -1) {
        let j = Int(generateur.next() % UInt64(i + 1))
        ordre.swapAt(i, j)
    }
    let c = calendrierParis
    let jours = c.dateComponents([.day], from: c.startOfDay(for: depart), to: c.startOfDay(for: date)).day!
    let n = passages.count
    return passages[ordre[((jours % n) + n) % n]]
}
