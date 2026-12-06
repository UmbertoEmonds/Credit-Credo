# Crédit & Credo — plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Renommer l'appli en « Crédit & Credo », passer du budget hebdomadaire au budget mensuel divisé en 4 périodes, ajouter la page Bible (évangile du jour AELF, « La tempérance ») et habiller l'appli en Liquid Glass sur iOS ≥ 27.2, avec une nouvelle icône.

**Architecture:** La logique pure reste dans le paquet Swift local (renommé `CredoCore`) et se teste avec `swift test` : périodes, parts de budget, lecture du JSON AELF, corpus et passage du jour. L'appli SwiftUI + SwiftData (projet XcodeGen renommé `CredoCredit`) affiche, stocke et appelle le réseau. Le Liquid Glass passe par quelques modificateurs centralisés qui ne changent rien sous iOS 27.2.

**Tech Stack:** Swift 6.4, SwiftUI (API Liquid Glass d'iOS 26+), SwiftData, URLSession, Swift Testing, XcodeGen 2.46, Xcode 27.2, Icon Composer.

**Spec:** `docs/superpowers/specs/2026-12-06-credo-credit-design.md` (s'appuie sur `docs/superpowers/specs/2026-12-06-budget-perso-v1-design.md`).

## Global Constraints

- Nom affiché exact (icône et accueil) : `Crédit & Credo`. Projet / cible / schéma / `PRODUCT_NAME` : `CredoCredit`. Paquet : `CredoCore`. Identifiant : `app.credocredit.perso`. Quick action : `app.credocredit.ajouter`.
- Le mot « budget » reste quand il désigne le concept (`BudgetModele`, `BudgetDate`, « budget mensuel ») ; « Budget » comme nom d'appli, `Budgetor`, `BudgetCore`, `BudgetApp` disparaissent du code et de `project.yml` (pas des anciens documents).
- iOS 17.0 minimum (inchangé) ; paquet `platforms: [.iOS(.v17), .macOS(.v14)]`.
- Liquid Glass, retours haptiques et nouveaux ressorts **uniquement** sous `if #available(iOS 27.2, *)` ; en dessous, rendu identique à aujourd'hui.
- Montants en centimes `Int`, jamais `Double` pour l'argent ; fuseau `Europe/Paris` ; français ; format `fr_FR`.
- Réseau : seulement `https://api.aelf.org` (lecture seule, l'appli n'envoie que la date). Aucune dépendance tierce. `CredoCore` n'importe ni SwiftUI, ni SwiftData, ni réseau.
- Périodes : mois de *n* jours → 4 périodes, base `n / 4`, les `n % 4` jours en trop aux premières (31 : 8,8,8,7 ; 30 : 8,8,7,7 ; 29 : 8,7,7,7 ; 28 : 7,7,7,7). Début à 00:00 Paris, fin exclusive.
- Part d'une période = budget mensuel en vigueur au début de la période ÷ 4, les `centimes % 4` restants aux premières périodes. Budgets de départ : 20000 centimes à partir du 01/12/2026, 40000 à partir du 25/12/2026.
- Couleurs du reste inchangées (`niveauReste`) : appliquées à la part de la période.
- Sauvegarde `versionActuelle = 2` ; version 1 refusée avec un message dédié.
- Commits en français, terminés par une ligne vide puis `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Ne jamais committer d'identifiant d'équipe de signature.

## Review Focus

1. **Bascule de mois et changement d'heure** : une dépense le 31/03/2026 23:30 ou le 01/11/2026 00:30 (Paris) tombe dans la bonne période → tests tâche 2.
2. **Budget changé en cours de période** : s'applique à la période suivante ; la somme des 4 parts égale exactement le budget mensuel → tests tâche 2.
3. **Ancienne sauvegarde** (version 1, budgets hebdomadaires) importée → refusée par `decoder` avec `.ancienneVersion(1)`, rien n'est modifié → test tâche 2, message tâche 3.
4. **AELF indisponible ou réponse inattendue** (hors connexion, HTTP 500, JSON tronqué, pas de lecture `evangile`) : erreur propre, dernier évangile gardé affiché, jamais de plantage → tests tâche 4, comportement tâche 6.
5. **Passage du jour à minuit et horloge avant la date de départ** : le même jour donne le même passage, le lendemain un autre ; une date antérieure au départ donne quand même un passage valide → tests tâche 5.

---

## Structure des fichiers

```
project.yml                       name CredoCredit, cible CredoCredit, configFiles → Config/Signature.xcconfig
Config/Signature.xcconfig         DEVELOPMENT_TEAM vide + #include? "Signature.local.xcconfig" (ignoré par git)
CredoCredit.xcodeproj             généré (remplace Budget.xcodeproj)
CredoCore/Package.swift           paquet renommé ; ressources de la cible (corpus)
CredoCore/Sources/CredoCore/
  Periode.swift                   remplace Semaine.swift
  Budget.swift                    budgetEnVigueur(pour: Periode), EtatPeriode, etatPeriode
  Sauvegarde.swift                version 2, .ancienneVersion
  Evangile.swift                  lecture du JSON AELF, HTML → Markdown
  Temperance.swift                PassageBiblique, SousTheme, corpus, passageDuJour
  Resources/temperance.json       ~100 passages (texte AELF)
App/CredoCreditApp.swift          remplace BudgetApp.swift
App/ServiceAELF.swift             téléchargement + cache de l'évangile
App/Vues/Verre.swift              modificateurs Liquid Glass (iOS ≥ 27.2)
App/Vues/Bible.swift, App/Vues/CarteEvangile.swift
App/Assets.xcassets/AppIcon…      ou App/AppIcon.icon (tâche 8)
```

---

### Task 1: Renommage en Crédit & Credo et signature locale

**Files:**
- Move: `BudgetCore/` → `CredoCore/` (`Sources/BudgetCore` → `Sources/CredoCore`, `Tests/BudgetCoreTests` → `Tests/CredoCoreTests`), `App/BudgetApp.swift` → `App/CredoCreditApp.swift`
- Delete: `Budget.xcodeproj` (après `git restore` de la modification locale de l'équipe) ; Create: `CredoCredit.xcodeproj` (généré)
- Create: `Config/Signature.xcconfig`, `Config/Signature.local.xcconfig` (non committé)
- Modify: `CredoCore/Package.swift`, `project.yml`, `.gitignore`, tous les `import BudgetCore` (App/, tests), `App/Modeles.swift` (`ModelContainer.budget()` → `credoCredit()`), `App/Vues/Accueil.swift` (titre), quick action (`project.yml` + code)

**Interfaces:**
- Produces: module `CredoCore` (même API publique qu'aujourd'hui), `struct CredoCreditApp: App`, `extension ModelContainer { static func credoCredit() throws -> ModelContainer }`, schéma Xcode `CredoCredit`.

- [ ] **Step 1: Renommer avec `git mv`** (dossiers, fichiers, cible de test) et remplacer `BudgetCore` → `CredoCore`, `BudgetCoreTests` → `CredoCoreTests` dans `Package.swift` et les `import`/`@testable import`.
- [ ] **Step 2: Run** `cd CredoCore && swift test` → 29 tests PASS.
- [ ] **Step 3: `project.yml`** : `name: CredoCredit`, `bundleIdPrefix: app.credocredit`, schéma et cible `CredoCredit`, paquet `CredoCore`, `PRODUCT_BUNDLE_IDENTIFIER: app.credocredit.perso`, `PRODUCT_NAME: CredoCredit`, `CFBundleDisplayName: "Crédit & Credo"`, type de quick action `app.credocredit.ajouter` (et la constante correspondante dans le code). Retirer `DEVELOPMENT_TEAM` des réglages de la cible et ajouter `configFiles: { Debug: Config/Signature.xcconfig, Release: Config/Signature.xcconfig }`.
- [ ] **Step 4: Signature locale** : `Config/Signature.xcconfig` contient un commentaire français, `DEVELOPMENT_TEAM =` et `#include? "Signature.local.xcconfig"` ; `.gitignore` ignore `Config/Signature.local.xcconfig` ; créer ce fichier local avec `DEVELOPMENT_TEAM = <ID>` où `<ID>` est l'équipe personnelle de l'auteur, lue dans la modification Xcode non committée de `Budget.xcodeproj` (`git diff Budget.xcodeproj | grep DEVELOPMENT_TEAM`) — **ne jamais l'indexer**.
- [ ] **Step 5: Code** : `BudgetApp` → `CredoCreditApp`, `ModelContainer.budget()` → `credoCredit()`, titre de navigation de l'accueil `"Crédit & Credo"`, messages qui nomment l'appli.
- [ ] **Step 6: Régénérer** : `git restore Budget.xcodeproj && git rm -r Budget.xcodeproj && xcodegen generate`.
- [ ] **Step 7: Build** : `xcodebuild -scheme CredoCredit -destination 'generic/platform=iOS Simulator' build` → `** BUILD SUCCEEDED **` ; puis `xcodebuild -scheme CredoCredit -showBuildSettings | grep DEVELOPMENT_TEAM` → l'identifiant d'équipe (non vide).
- [ ] **Step 8: Aucun reste** : `grep -rn -i "budgetor\|BudgetCore\|BudgetApp\|\.budget()" App CredoCore project.yml Config` → aucune ligne.
- [ ] **Step 9: Commit** — `git status` ne montre ni `Signature.local.xcconfig` ni `Budget.xcodeproj` ; message « Renommage : Crédit & Credo (CredoCredit, CredoCore, app.credocredit.perso) ».
- [ ] **Step 10 (par l'auteur)** : supprimer l'appli « Budget » de l'iPhone, ouvrir `CredoCredit.xcodeproj`, choisir l'iPhone, Run → « Crédit & Credo » s'installe, l'équipe est déjà sélectionnée.

### Task 2: Périodes mensuelles dans CredoCore

**Files:**
- Delete: `CredoCore/Sources/CredoCore/Semaine.swift`, `CredoCore/Tests/CredoCoreTests/SemaineTests.swift`
- Create: `CredoCore/Sources/CredoCore/Periode.swift`, `CredoCore/Tests/CredoCoreTests/PeriodeTests.swift`
- Modify: `Budget.swift`, `Categories.swift` (`Defauts.budgets`), `Sauvegarde.swift`, `BudgetTests.swift`, `SauvegardeTests.swift`, `CategorisationTests.swift` (test des budgets par défaut), `TestHelpers.swift`

**Interfaces:**
- Consumes: `BudgetDate`, `DepenseInfo`, `encoder`/`decoder` (existants).
- Produces:
  - `public struct Periode: Equatable, Sendable { public let debut: Date; public let fin: Date; public let index: Int /* 1…4 */; public static func contenant(_ date: Date) -> Periode; public func contient(_ date: Date) -> Bool; public func joursRestants(depuis date: Date) -> Int /* aujourd'hui compris */; public var suivante: Periode; public var dernierJour: Date /* 00:00 du dernier jour */ }`
  - `public func budgetEnVigueur(pour periode: Periode, budgets: [BudgetDate]) -> Int` — **part de la période** ; `public func budgetMensuelEnVigueur(au date: Date, budgets: [BudgetDate]) -> Int` — budget mensuel dont `dateEffet <= date` le plus récent, 0 sinon.
  - `public struct EtatPeriode` (ex-`EtatSemaine`, mêmes champs) ; `public func etatPeriode(_ periode: Periode, depenses: [DepenseInfo], budgets: [BudgetDate]) -> EtatPeriode` (mêmes règles que `etatSemaine`).
  - `Sauvegarde.versionActuelle = 2` ; `ErreurSauvegarde.ancienneVersion(Int)` pour toute version < 2.
  - `Defauts.budgets` = `[BudgetDate(centimes: 20000, dateEffet: 01/12/2026 00:00 Paris), BudgetDate(centimes: 40000, dateEffet: 25/12/2026 00:00 Paris)]`.

- [ ] **Step 1: Write the failing tests** (`PeriodeTests.swift`, `BudgetTests.swift`, `SauvegardeTests.swift`)

```swift
@Test func decembreEnQuatre() {
    let p = Periode.contenant(paris(2026, 12, 6, 15, 0))
    #expect(p.index == 1 && p.debut == paris(2026, 12, 1, 0, 0) && p.fin == paris(2026, 12, 9, 0, 0))
    #expect(p.joursRestants(depuis: paris(2026, 12, 6, 15, 0)) == 3)   // 6, 7, 8
    #expect(p.dernierJour == paris(2026, 12, 8, 0, 0))
    #expect(Periode.contenant(paris(2026, 12, 28, 9, 0)).debut == paris(2026, 12, 25, 0, 0))
    #expect(Periode.contenant(paris(2026, 12, 31, 23, 59)).fin == paris(2027, 1, 1, 0, 0))
}
@Test(arguments: [
    (2026, 11, [1, 9, 17, 24]),   // 30 jours
    (2027, 2,  [1, 8, 15, 22]),   // 28 jours
    (2028, 2,  [1, 9, 16, 23]),   // 29 jours
    (2026, 12, [1, 9, 17, 25]),   // 31 jours
]) func decoupage(annee: Int, mois: Int, debuts: [Int]) {
    var p = Periode.contenant(paris(annee, mois, 1, 12, 0))
    for (i, jour) in debuts.enumerated() {
        #expect(p.index == i + 1 && p.debut == paris(annee, mois, jour, 0, 0))
        p = p.suivante
    }
    #expect(p.index == 1)        // la suivante de la 4e est la 1re du mois d'après
}
@Test func changementsDHeure() {
    #expect(Periode.contenant(paris(2026, 3, 31, 23, 30)).debut == paris(2026, 3, 25, 0, 0))
    #expect(Periode.contenant(paris(2026, 3, 31, 23, 30)).fin == paris(2026, 4, 1, 0, 0))
    #expect(Periode.contenant(paris(2026, 11, 1, 0, 30)).debut == paris(2026, 11, 1, 0, 0))
}
@Test func partsDuBudget() {
    let b = { (c: Int) in [BudgetDate(centimes: c, dateEffet: .distantPast)] }
    let parts = { (c: Int) in (0..<4).map { i in
        budgetEnVigueur(pour: (0..<i).reduce(Periode.contenant(paris(2026, 12, 1, 12, 0))) { p, _ in p.suivante }, budgets: b(c)) } }
    #expect(parts(40100) == [10025, 10025, 10025, 10025])
    #expect(parts(40001) == [10001, 10000, 10000, 10000])
    #expect(parts(40003) == [10001, 10001, 10001, 10000])
    #expect(parts(40003).reduce(0, +) == 40003)
}
@Test func budgetEnCoursDePeriodeSAppliqueALaSuivante() {
    let budgets = [BudgetDate(centimes: 20000, dateEffet: paris(2026, 12, 1, 0, 0)),
                   BudgetDate(centimes: 40000, dateEffet: paris(2026, 12, 20, 0, 0))]  // milieu de la 3e
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 22, 12, 0)), budgets: budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 26, 12, 0)), budgets: budgets) == 10000)
}
@Test func budgetsDeDepart() {
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 6, 12, 0)), budgets: Defauts.budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 24, 12, 0)), budgets: Defauts.budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 25, 9, 0)), budgets: Defauts.budgets) == 10000)
    #expect(budgetMensuelEnVigueur(au: paris(2026, 12, 6, 12, 0), budgets: Defauts.budgets) == 20000)
}
@Test func sauvegardeVersion1Refusee() {
    // JSON v1 valide par ailleurs (réutiliser le constructeur de sauvegarde de test, version: 1)
    #expect(throws: ErreurSauvegarde.ancienneVersion(1)) { try decoder(try encoder(sauvegardeTest(version: 1))) }
}
```
Adapter `resteCompte…` (ex-test d'`etatSemaine`) à `etatPeriode` sur la période du 01–08/12/2026, budget mensuel 20000 → `EtatPeriode(budget: 5000, depense: 2210, reste: 2790, aVerifier: 400, devisesACorriger: 1)` ; `allerRetourIdentique` en version 2 ; `versionFutureRefusee` avec version 3.

- [ ] **Step 2: Run** `cd CredoCore && swift test` → échec de compilation (`Periode` absent).
- [ ] **Step 3: Implement** `Periode` (calendrier grégorien Europe/Paris, `range(of: .day, in: .month)` pour *n* ; bornes par `date(from:)` sur composants jour, jamais par secondes), les fonctions de `Budget.swift`, `Defauts.budgets`, la version 2 et `.ancienneVersion`. Supprimer `Semaine`.
- [ ] **Step 4: Run** `swift test` → tout PASS, sans avertissement.
- [ ] **Step 5: Commit** — « CredoCore : budget mensuel en 4 périodes, sauvegarde version 2 ».

### Task 3: L'appli passe aux périodes

**Files:**
- Modify: `App/Depot.swift`, `App/Vues/Accueil.swift`, `App/Vues/Reglages.swift`, `App/Vues/SauvegardeSection.swift`

**Interfaces:**
- Consumes: `Periode`, `budgetEnVigueur(pour:budgets:)`, `budgetMensuelEnVigueur(au:budgets:)`, `etatPeriode`, `ErreurSauvegarde.ancienneVersion` (tâche 2).
- Produces: `Depot.etatPeriodeCourante(maintenant:) -> EtatPeriode`, `Depot.depensesDeLaPeriode(maintenant:) -> [DepenseModele]` (remplacent les versions « Semaine ») ; `Depot.modifierBudget(_ b: BudgetModele, centimes: Int) throws`, `Depot.supprimerBudget(_ b: BudgetModele) throws` (refuse si c'est le dernier budget : `ErreurDepot.dernierBudget` ou équivalent, message « Il faut garder au moins un budget. »).

- [ ] **Step 1: Depot** : renommer et brancher sur `Periode` / `etatPeriode`.
- [ ] **Step 2: Accueil** : titre de la carte « Reste jusqu'au \(d MMMM) » à partir de `Periode.contenant(.now).dernierJour` (fr_FR, Paris ; ex. « Reste jusqu'au 8 décembre »), « sur 50,00 € · encore N jour(s) » avec la part et `joursRestants`, liste de la période.
- [ ] **Step 3: Réglages** : section « Budget mensuel » : « Ce mois-ci » = `budgetMensuelEnVigueur(au: .now)`, « soit X par période » = part de la période en cours ; liste des budgets datés en « X / mois » ; « Nouveau budget mensuel à partir du \(date) » : date choisie ramenée à `Periode.contenant(date).debut`, ou à `Periode.contenant(.now).suivante.debut` si ce début est passé.
- [ ] **Step 3 bis: Budgets modifiables** (spec §4, « Réglages, budgets modifiables ») : « Ce mois-ci » et chaque budget daté deviennent des `NavigationLink` vers une page « Budget du \(date) » : champ montant (pavé décimal, bouton OK, plafond 9 999,99 € comme l'ajout rapide), bouton « Enregistrer », bouton destructif « Supprimer ce budget » avec confirmation (désactivé, ou refus avec message, s'il ne reste qu'un budget). « Ce mois-ci » ouvre le budget en vigueur.
- [ ] **Step 4: Sauvegarde** : `.ancienneVersion` → « Sauvegarde d'une ancienne version de l'appli (budgets hebdomadaires) : non importable ».
- [ ] **Step 5: Build** (commande de la tâche 1) → `** BUILD SUCCEEDED **` ; `grep -rn "Semaine" App` → aucune ligne.
- [ ] **Step 6: Commit** — « Écrans : reste par période et budget mensuel ».
- [ ] **Step 7 (par l'auteur, iPhone)** : le 06/12, l'accueil affiche « Reste jusqu'au 8 décembre », « sur 50,00 € · encore 3 jours » ; Réglages : « 200,00 € / mois, soit 50,00 € par période » ; toucher un budget permet de le modifier ou de le supprimer.

### Task 4: Évangile du jour — lecture du JSON AELF

**Files:**
- Create: `CredoCore/Sources/CredoCore/Evangile.swift`, `CredoCore/Tests/CredoCoreTests/EvangileTests.swift`, `CredoCore/Tests/CredoCoreTests/Fixtures/messe-2026-12-06.json`
- Modify: `CredoCore/Package.swift` (ressources de test)

**Interfaces:**
- Produces:
  - `public struct Evangile: Codable, Equatable, Sendable { public let date: String /* AAAA-MM-JJ */; public let intro: String?; public let titre: String?; public let reference: String; public let acclamation: String? /* Markdown */; public let acclamationReference: String?; public let texte: String /* Markdown */ }`
  - `public enum ErreurEvangile: Error, Equatable, Sendable { case illisible, absent }`
  - `public func lireEvangile(_ data: Data) throws(ErreurEvangile) -> Evangile` — `informations.date`, `messes[0].lectures` où `type == "evangile"` : `intro_lue`, `titre`, `ref`, `verset_evangile`, `ref_verset`, `contenu`.
  - `public func markdownDepuisHTML(_ html: String) -> String` — `<p>` → paragraphe (ligne vide entre deux), `<br />` → saut de ligne Markdown (deux espaces + `\n`), `<strong>` → `**`, `<em>` → `*`, autres balises supprimées, entités `&nbsp; &amp; &lt; &gt; &quot; &#39;` décodées, espaces superflus retirés.
  - `public func urlMesse(_ date: Date) -> URL` — `https://api.aelf.org/v1/messes/{AAAA-MM-JJ en Europe/Paris}/france`.

- [ ] **Step 1: Fixture** : `curl -s https://api.aelf.org/v1/messes/2026-12-06/france -o CredoCore/Tests/CredoCoreTests/Fixtures/messe-2026-12-06.json`.
- [ ] **Step 2: Write the failing tests**

```swift
@Test func evangileDuDeuxiemeDimancheDeLAvent() throws {
    let e = try lireEvangile(fixture("messe-2026-12-06.json"))
    #expect(e.date == "2026-12-06" && e.reference == "Mc 1, 1-8")
    #expect(e.titre == "« Rendez droits les sentiers du Seigneur »")
    #expect(e.intro == "Évangile de Jésus Christ selon saint Marc")
    #expect(e.texte.hasPrefix("Commencement de l'Évangile de Jésus, Christ, Fils de Dieu."))
    #expect(!e.texte.contains("<"))
    #expect(e.acclamationReference == "cf. Lc 3, 4.6")
}
@Test func htmlEnMarkdown() {
    #expect(markdownDepuisHTML("<p><strong>Alléluia.</strong><br />\nPréparez</p>\n\n<p>– Fin&nbsp;!</p>")
            == "**Alléluia.**  \nPréparez\n\n– Fin !")
}
@Test func jsonTronque() { #expect(throws: ErreurEvangile.illisible) { try lireEvangile(Data("{\"messes\":[".utf8)) } }
@Test func sansEvangile() {
    let json = #"{"informations":{"date":"2026-12-06"},"messes":[{"lectures":[{"type":"lecture_1","ref":"Is 40","contenu":"<p>x</p>"}]}]}"#
    #expect(throws: ErreurEvangile.absent) { try lireEvangile(Data(json.utf8)) }
}
@Test func urlEnHeureDeParis() {
    #expect(urlMesse(paris(2026, 12, 7, 0, 30)).absoluteString == "https://api.aelf.org/v1/messes/2026-12-07/france")
}
```
- [ ] **Step 3: Run** `swift test` → FAIL (symboles absents). **Step 4: Implement.** **Step 5: Run** → PASS.
- [ ] **Step 6: Commit** — « CredoCore : lecture de l'évangile du jour (AELF) ».

### Task 5: « La tempérance » — corpus et passage du jour

**Files:**
- Create: `CredoCore/Sources/CredoCore/Temperance.swift`, `CredoCore/Sources/CredoCore/Resources/temperance.json`, `CredoCore/Tests/CredoCoreTests/TemperanceTests.swift`
- Modify: `CredoCore/Package.swift` (`resources: [.process("Resources")]` sur la cible `CredoCore`)

**Interfaces:**
- Produces:
  - `public enum SousTheme: String, Codable, CaseIterable, Sendable { case argent, depense, avarice; public var titre: String /* "L'argent et les pièces", "La dépense", "L'avarice" */ }`
  - `public struct PassageBiblique: Codable, Equatable, Identifiable, Sendable { public let id: String /* ex. "Mc-12-41-44" */; public let reference: String /* "Mc 12, 41-44" */; public let titre: String; public let sousTheme: SousTheme; public let texte: String }`
  - `public enum Temperance { public static let passages: [PassageBiblique] /* chargé depuis Bundle.module */; public static let depart: Date /* 07/12/2026 00:00 Paris */ }`
  - `public func passageDuJour(_ date: Date, parmi passages: [PassageBiblique], depart: Date) -> PassageBiblique` — permutation fixe des passages (mélange de Fisher-Yates avec un générateur SplitMix64 de graine constante `0x43524544` « CRED »), indice = jours (calendrier Paris) entre `depart` et `date`, **modulo positif** le nombre de passages.

- [ ] **Step 1: Write the failing tests**

```swift
@Test func corpus() {
    let p = Temperance.passages
    #expect(p.count >= 90 && p.count <= 120)
    #expect(Set(p.map(\.id)).count == p.count)
    #expect(SousTheme.allCases.allSatisfy { t in p.filter { $0.sousTheme == t }.count >= 20 })
    #expect(p.allSatisfy { !$0.texte.isEmpty && !$0.texte.contains("<") && !$0.titre.isEmpty })
}
@Test func passageDuJourStable() {
    let p = Temperance.passages, d = Temperance.depart
    #expect(passageDuJour(paris(2026, 12, 10, 8, 0), parmi: p, depart: d) == passageDuJour(paris(2026, 12, 10, 23, 59), parmi: p, depart: d))
}
@Test func pasDeRepetitionAvantLaFinDuCycle() {
    let p = Temperance.passages, d = Temperance.depart, cal = calendrierParis
    let ids = (0..<p.count).map { passageDuJour(cal.date(byAdding: .day, value: $0, to: d)!, parmi: p, depart: d).id }
    #expect(Set(ids).count == p.count)
    #expect(passageDuJour(cal.date(byAdding: .day, value: p.count, to: d)!, parmi: p, depart: d).id == ids[0])
}
@Test func dateAvantLeDepart() {
    let p = Temperance.passages
    #expect(p.contains(passageDuJour(paris(2026, 1, 1, 12, 0), parmi: p, depart: Temperance.depart)))
}
```
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement** `Temperance.swift`.
- [ ] **Step 4: Constituer le corpus** (script dans le scratchpad, hors dépôt) : choisir ~100 références (Ancien et Nouveau Testament, au moins 20 par sous-thème, par ex. Mc 12, 41-44 ; Lc 12, 13-21 ; 1 Tm 6, 6-10 ; Mt 25, 14-30 ; Lc 15, 8-10 ; Mt 6, 19-24 ; Pr 30, 7-9 ; Si 31, 5-11) ; pour chaque chapitre, `curl https://www.aelf.org/bible/{Livre}/{chapitre}` (codes AELF : Mt, Mc, Lc, Jn, Ac, Rm, 1Co, 2Co, Ga, Ep, Ph, Col, 1Th, 2Th, 1Tm, 2Tm, Tt, Phm, He, Jc, 1P, 2P, 1Jn, Ap ; pour l'Ancien Testament, relever le code dans la navigation du site), extraire les versets demandés en texte brut (numéros de versets retirés, un paragraphe par verset), écrire `temperance.json`. Une référence introuvable est remplacée, jamais inventée.
- [ ] **Step 5: Relire 10 passages** pris au hasard contre leur page aelf.org (texte identique, versets exacts) ; consigner la liste vérifiée dans le rapport.
- [ ] **Step 6: Run** `swift test` → PASS.
- [ ] **Step 7: Commit** — « CredoCore : La tempérance, ~100 passages et passage du jour ».

### Task 6: Page Bible et carte de l'évangile

**Files:**
- Create: `App/ServiceAELF.swift`, `App/Vues/Bible.swift`, `App/Vues/CarteEvangile.swift`
- Modify: `App/Vues/Accueil.swift` (carte en bas de la liste, bouton `book` dans la barre)

**Interfaces:**
- Consumes: `urlMesse`, `lireEvangile`, `Evangile`, `ErreurEvangile` (tâche 4) ; `Temperance.passages`, `Temperance.depart`, `passageDuJour`, `SousTheme` (tâche 5).
- Produces: `@MainActor @Observable final class ServiceAELF { enum Etat { case chargement, pret(Evangile, horsConnexion: Bool), erreur(String) }; var etat: Etat; func charger(maintenant: Date = .now) async }` — cache : dernier `Evangile` encodé dans `UserDefaults` clé `dernierEvangile` ; si la date du cache est celle du jour, pas de requête. `BibleVue(onglet: OngletBible)` avec `enum OngletBible { case evangile, temperance }`.

- [ ] **Step 1: ServiceAELF** : `URLSession.shared.data(from:)`, délai 15 s, HTTP ≠ 200 ou `ErreurEvangile` → si cache : `.pret(cache, horsConnexion: true)`, sinon `.erreur("Évangile indisponible : vérifie ta connexion.")`.
- [ ] **Step 2: BibleVue** : sélecteur en haut (« Évangile du jour » / « La tempérance »). Évangile : intro, titre, référence, acclamation, texte (`AttributedString(markdown:options: .inlineOnlyPreservingWhitespace)`), mention « Hors connexion — évangile du \(date) » le cas échéant, bouton « Réessayer » en cas d'erreur. Tempérance : passage du jour (titre, référence, texte) et bouton « Tous les passages » → liste groupée par `SousTheme.titre`, chaque ligne ouvre le passage.
- [ ] **Step 3: Accueil** : `CarteEvangile` sous la liste (titre + référence de l'évangile, ou « Évangile du jour » pendant le chargement), qui ouvre `BibleVue(onglet: .evangile)` ; bouton `book` dans la barre qui ouvre `BibleVue(onglet: .evangile)`. Le chargement ne bloque jamais l'accueil.
- [ ] **Step 4: Build** → `** BUILD SUCCEEDED **`.
- [ ] **Step 5: Commit** — « Bible : évangile du jour et La tempérance ».
- [ ] **Step 6 (par l'auteur, iPhone)** : la carte affiche « Rendez droits les sentiers du Seigneur · Mc 1, 1-8 » le 06/12 (ou l'évangile du jour) ; mode Avion puis réouverture → évangile gardé avec la mention hors connexion ; « La tempérance » montre un passage et la liste.

### Task 7: Liquid Glass (iOS ≥ 27.2)

**Files:**
- Create: `App/Vues/Verre.swift`
- Modify: `App/Vues/Accueil.swift`, `App/Vues/AjoutRapide.swift`, `App/Vues/Bible.swift`, `App/Vues/CarteEvangile.swift`, `App/Vues/DetailDepense.swift`, `App/Vues/Reglages.swift`

**Interfaces:**
- Produces (dans `Verre.swift`) : `extension View { func carteVerre(rayon: CGFloat = 24) -> some View; func boutonVerre(teinte: Color? = nil) -> some View; func fondVerre() -> some View; func retourHaptique<T: Equatable>(_ declencheur: T, succes: Bool) -> some View }`. Chacun applique l'effet sous `if #available(iOS 27.2, *)` (API natives : `glassEffect(.regular.tint(…).interactive(), in: …)`, `GlassEffectContainer`, styles de bouton glass — vérifier les noms exacts dans le SDK iOS 27.2) et renvoie la vue **inchangée** sinon. Ils respectent `accessibilityReduceTransparency` (surface opaque), `accessibilityReduceMotion` (fondu au lieu du ressort), contraste augmenté (bordure nette).

- [ ] **Step 1: Verre.swift** selon la spec §5 : carte du reste et carte de l'évangile en verre neutre ; bouton +, tuiles de catégorie, touches du pavé en verre ; vert pour l'action principale (+, tuiles) ; fond : dégradé vert très doux (sombre en mode sombre) ; animations `.spring(response: 0.35, dampingFraction: 1)` sur le montant et la barre ; `sensoryFeedback(.success)` à l'enregistrement d'une dépense, `.error` sur un refus.
- [ ] **Step 2: Appliquer** les modificateurs dans les vues ; aucune autre modification de structure ; aucun `#available` ailleurs que dans `Verre.swift`.
- [ ] **Step 3: Build** → `** BUILD SUCCEEDED **` ; `grep -rn "#available" App | grep -v Verre.swift` → aucune ligne.
- [ ] **Step 4: Commit** — « Liquid Glass sur iOS 27.2 et plus ».
- [ ] **Step 5 (par l'auteur, iPhone iOS 27.2.1)** : verre visible sur l'accueil, l'ajout rapide, la Bible ; Réglages → Accessibilité → Réduire la transparence → surfaces opaques.

### Task 8: Icône

**Files:**
- Create: `App/AppIcon.icon/` (Icon Composer) **ou** Modify: `App/Assets.xcassets/AppIcon.appiconset/icone.png` (repli)
- Modify: `project.yml` si `.icon`

- [ ] **Step 1: Variantes** : générer 3 PNG 1024 dans le scratchpad, blanc sur vert verre (dégradé et reflet doux), sur l'idée « la gestion de l'argent grâce à Dieu » : la balance dont le fléau forme une croix, les mains ouvertes qui reçoivent une pièce sous une petite croix, la pièce marquée d'une croix (spec §6). Formes simples, lisibles à 60 px. **Arrêt : les montrer à l'auteur, qui choisit.**
- [ ] **Step 2: Icon Composer** : construire `App/AppIcon.icon` (fond vert, calques de la variante choisie) et le déclarer dans `project.yml` comme ressource de la cible (`ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon`) ; retirer l'ancien `AppIcon.appiconset`. Build → succès et l'icône présente dans le `.app` produit (`find … -name "Assets.car"` puis `xcrun assetutil --info … | grep -i AppIcon`).
- [ ] **Step 3: Repli** si l'étape 2 échoue (XcodeGen ou build) : `git restore`, et écrire la variante choisie en `icone.png` (1024, sans alpha) dans `AppIcon.appiconset` ; build → succès. Noter dans le rapport la voie retenue et pourquoi.
- [ ] **Step 4: Commit** — « Icône Crédit & Credo ».
- [ ] **Step 5 (par l'auteur, iPhone)** : icône visible, nette, en modes clair / sombre / teinté.
