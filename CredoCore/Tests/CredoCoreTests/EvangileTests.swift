import Testing
import Foundation
@testable import CredoCore

@Test func evangileDuDeuxiemeDimancheDeLAvent() throws {
    let e = try lireEvangile(fixture("messe-2026-12-06.json"))
    #expect(e.date == "2026-12-06" && e.reference == "Mc 1, 1-8")
    #expect(e.titre == "« Rendez droits les sentiers du Seigneur »")
    #expect(e.intro == "Évangile de Jésus Christ selon saint Marc")
    #expect(e.texte.hasPrefix("Commencement de l’Évangile de Jésus,  \nChrist, Fils de Dieu."))
    #expect(!e.texte.contains("<"))
    #expect(e.acclamationReference == "cf. Lc 3, 4.6")
    #expect(e.acclamation?.hasPrefix("**Alléluia. Alléluia.**") == true)
}
@Test func htmlEnMarkdown() {
    #expect(markdownDepuisHTML("<p><strong>Alléluia.</strong><br />\nPréparez</p>\n\n<p>– Fin&nbsp;!</p>")
            == "**Alléluia.**  \nPréparez\n\n– Fin !")
}
@Test func entitesNumeriques() {
    #expect(markdownDepuisHTML("<p>l&#39;a &#x27;b&#8217; &amp;lt; &lt;i&gt;</p>") == "l'a 'b’ &lt; <i>")
}
@Test func jsonTronque() { #expect(throws: ErreurEvangile.illisible) { try lireEvangile(Data("{\"messes\":[".utf8)) } }
@Test func structureInattendue() {
    #expect(throws: ErreurEvangile.illisible) { try lireEvangile(Data("[1,2]".utf8)) }
    #expect(throws: ErreurEvangile.absent) { try lireEvangile(Data(#"{"informations":{"date":"2026-12-06"},"messes":[]}"#.utf8)) }
}
@Test func sansEvangile() {
    let json = #"{"informations":{"date":"2026-12-06"},"messes":[{"lectures":[{"type":"lecture_1","ref":"Is 40","contenu":"<p>x</p>"}]}]}"#
    #expect(throws: ErreurEvangile.absent) { try lireEvangile(Data(json.utf8)) }
}
@Test func urlEnHeureDeParis() {
    #expect(urlMesse(paris(2026, 12, 7, 0, 30)).absoluteString == "https://api.aelf.org/v1/messes/2026-12-07/france")
}
