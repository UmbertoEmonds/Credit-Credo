import Testing
@testable import CredoCore

@Test func formatFrancais() {
    // fr_FR utilise des espaces insécables (U+202F, U+00A0) : on les normalise pour comparer
    let n = { (s: String) in s.replacingOccurrences(of: "\u{202F}", with: " ").replacingOccurrences(of: "\u{00A0}", with: " ") }
    #expect(n(Montant.format(123456)) == "1 234,56 €")
    #expect(n(Montant.format(-1200)) == "-12,00 €")
}

@Test func analyseSaisie() {
    #expect(Montant.analyser("12,5") == 1250)
    #expect(Montant.analyser("4") == 400)
    #expect(Montant.analyser("3.20") == 320)
    #expect(Montant.analyser("abc") == nil)
    #expect(Montant.analyser("0") == nil)
    #expect(Montant.analyser("12abc") == nil)
    #expect(Montant.analyser("12,5,3") == nil)
    #expect(Montant.analyser("-5") == -500)
    #expect(Montant.analyser(",5") == 50)
    #expect(Montant.analyser("99999999999999999999999") == nil)
}

@Test func saisieModifiable() {
    #expect(Montant.saisie(5) == "0,05")
    #expect(Montant.saisie(999_999) == "9999,99")
    #expect(Montant.saisie(-1250) == "12,50")
    #expect(Montant.plafond == 999_999)
}

@Test func eurosEntiers() {
    // Arrondi vers le bas : le widget rond n'annonce jamais plus qu'il ne reste.
    #expect(Montant.euros(3473) == "34 €")
    #expect(Montant.euros(5000) == "50 €")
    #expect(Montant.euros(99) == "0 €")
    #expect(Montant.euros(-50) == "−1 €")
    #expect(Montant.euros(-1200) == "−12 €")
}
