import Foundation

/// Évangile du jour, tel que lu dans la réponse AELF.
public struct Evangile: Codable, Equatable, Sendable {
    public let date: String // AAAA-MM-JJ
    public let intro: String?
    public let titre: String?
    public let reference: String
    public let acclamation: String? // Markdown
    public let acclamationReference: String?
    public let texte: String // Markdown

    public init(date: String, intro: String?, titre: String?, reference: String,
                acclamation: String?, acclamationReference: String?, texte: String) {
        self.date = date
        self.intro = intro
        self.titre = titre
        self.reference = reference
        self.acclamation = acclamation
        self.acclamationReference = acclamationReference
        self.texte = texte
    }
}

public enum ErreurEvangile: Error, Equatable, Sendable {
    case illisible
    case absent
}

private struct ReponseAELF: Decodable {
    struct Informations: Decodable { let date: String }
    struct Messe: Decodable { let lectures: [Lecture]? }
    struct Lecture: Decodable {
        let type: String?
        let intro_lue: String?
        let titre: String?
        let ref: String?
        let verset_evangile: String?
        let ref_verset: String?
        let contenu: String?
    }
    let informations: Informations
    let messes: [Messe]
}

/// Lit l'évangile dans la réponse JSON d'AELF. Ne plante jamais sur une entrée mal formée.
public func lireEvangile(_ data: Data) throws(ErreurEvangile) -> Evangile {
    guard let reponse = try? JSONDecoder().decode(ReponseAELF.self, from: data) else {
        throw .illisible
    }
    guard let lecture = reponse.messes.first?.lectures?.first(where: { $0.type == "evangile" }),
          let ref = lecture.ref, let contenu = lecture.contenu else {
        throw .absent
    }
    return Evangile(
        date: reponse.informations.date,
        intro: lecture.intro_lue,
        titre: lecture.titre,
        reference: ref,
        acclamation: lecture.verset_evangile.map(markdownDepuisHTML),
        acclamationReference: lecture.ref_verset,
        texte: markdownDepuisHTML(contenu))
}

/// Convertit le HTML simple d'AELF en Markdown.
public func markdownDepuisHTML(_ html: String) -> String {
    let saut = "\u{E000}" // marqueur interne de saut de ligne forcé
    var s = html
    func remplacer(_ motif: String, _ modele: String) {
        s = s.replacingOccurrences(of: motif, with: modele, options: [.regularExpression, .caseInsensitive])
    }
    remplacer(#"<br\s*/?>\s*"#, saut + "\n")
    remplacer(#"</p\s*>"#, "\n\n")
    remplacer(#"</?(strong|b)(\s[^>]*)?>"#, "**")
    remplacer(#"</?(em|i)(\s[^>]*)?>"#, "*")
    remplacer(#"<[^>]*>"#, "")
    s = decoderEntites(s)

    var lignes: [String] = []
    for brute in s.components(separatedBy: "\n") {
        let force = brute.hasSuffix(saut)
        let texte = brute.replacingOccurrences(of: saut, with: "")
            .split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\r" })
            .joined(separator: " ")
        if texte.isEmpty, lignes.last?.isEmpty ?? true { continue } // ni vide en double ni en tête
        lignes.append(force && !texte.isEmpty ? texte + "  " : texte)
    }
    return lignes.joined(separator: "\n")
        .replacingOccurrences(of: "  \n\n", with: "\n\n")
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

private func decoderEntites(_ s: String) -> String {
    let nommees = ["nbsp": " ", "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'"]
    guard let regex = try? NSRegularExpression(pattern: #"&(#[xX][0-9A-Fa-f]+|#[0-9]+|[A-Za-z]+);"#) else { return s }
    let ns = s as NSString
    var resultat = ""
    var curseur = 0
    for m in regex.matches(in: s, range: NSRange(location: 0, length: ns.length)) {
        resultat += ns.substring(with: NSRange(location: curseur, length: m.range.location - curseur))
        let corps = ns.substring(with: m.range(at: 1))
        var remplacement: String?
        if corps.hasPrefix("#") {
            let chiffres = corps.dropFirst()
            let valeur = chiffres.first == "x" || chiffres.first == "X"
                ? UInt32(chiffres.dropFirst(), radix: 16) : UInt32(chiffres)
            if let v = valeur, let u = Unicode.Scalar(v) { remplacement = v == 0xA0 ? " " : String(Character(u)) }
        } else {
            remplacement = nommees[corps]
        }
        resultat += remplacement ?? ns.substring(with: m.range)
        curseur = m.range.location + m.range.length
    }
    return resultat + ns.substring(from: curseur)
}

/// URL de la messe du jour (date en Europe/Paris).
public func urlMesse(_ date: Date) -> URL {
    let c = calendrierParis.dateComponents([.year, .month, .day], from: date)
    let jour = String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    return URL(string: "https://api.aelf.org/v1/messes/\(jour)/france")!
}
