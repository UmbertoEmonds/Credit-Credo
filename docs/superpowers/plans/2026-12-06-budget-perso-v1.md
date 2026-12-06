# Budget perso iPhone v1 — plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Une appli iPhone perso qui affiche « Reste cette semaine », capte les paiements Apple Pay via Raccourcis, permet l'ajout manuel en trois touches et se sauvegarde en JSON.

**Architecture:** Un paquet Swift local `BudgetCore` (types valeur et fonctions pures, testé par `swift test` sur le Mac) porte toute la logique ; la cible appli SwiftUI + SwiftData (projet généré par XcodeGen) ne fait qu'afficher, stocker et convertir ses modèles en types `BudgetCore`. Livraison en étapes installables : la tâche 7 produit la première version utile sur l'iPhone.

**Tech Stack:** Swift 6.4, SwiftUI, SwiftData, App Intents, UserNotifications, LocalAuthentication, WidgetKit (tâche 11, conditionnelle), Swift Testing, XcodeGen 2.46, Xcode 27.2. Aucune dépendance tierce.

**Spec:** `docs/superpowers/specs/2026-12-06-budget-perso-v1-design.md` (lire aussi `docs/cahier-des-charges.md` §6, §8, §9).

## Global Constraints

- iOS 17.0 minimum (`deploymentTarget iOS: "17.0"`) ; paquet : `platforms: [.iOS(.v17), .macOS(.v14)]`.
- Interface en français ; montants en euros, format `fr_FR` (« 1 234,56 € ») ; fuseau `Europe/Paris` ; semaine du lundi 00:00 au dimanche 23:59:59.
- Montants stockés en **centimes `Int`** ; négatif = remboursement. Jamais de `Double` pour l'argent.
- Données uniquement sur le téléphone ; aucun réseau, aucune dépendance tierce.
- Apple ID gratuit : `DEVELOPMENT_TEAM` laissé vide dans `project.yml` (choisi dans Xcode), bundle ID `app.budgetor.perso`, nom affiché « Budget ».
- `BudgetCore` n'importe ni SwiftUI ni SwiftData.
- Budgets de départ : 50 € à partir du 01/12/2026, 100 € à partir du 28/12/2026.
- Commits en français, se terminant par `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Changement d'heure** : une dépense le dimanche 29/03/2026 23:30 ou le lundi 26/10/2026 00:30 (heure de Paris) tombe dans la bonne semaine → test dans la tâche 1.
2. **Import d'une sauvegarde invalide** (JSON tronqué, version future) : ne doit **rien effacer** des données existantes → tests tâche 4, garde-fou dans la tâche 7.
3. **Montant reçu de Raccourcis nul, négatif ou en devise étrangère** : 0 € refusé, négatif accepté comme remboursement, devise ≠ EUR enregistrée mais hors calcul → tests tâches 3 et 8.
4. **Budget daté qui ne tombe pas un lundi** (ex. saisi un mercredi) : s'applique à partir de la semaine suivante, la semaine en cours garde sa valeur → test tâche 1.
5. **Libellé Apple Pay en minuscules, accentué ou avec espaces multiples** (« Boulangerie  Marie », « boulangerie Paul ») : la règle doit quand même correspondre → test tâche 2.

---

## Structure des fichiers

```
project.yml                                   XcodeGen : cible Budget (+ BudgetWidget en tâche 11)
BudgetCore/Package.swift
BudgetCore/Sources/BudgetCore/
  Montant.swift          centimes, formatage fr_FR, saisie « 12,5 » → 1250
  Semaine.swift          bornes de semaine Europe/Paris, jours restants
  Budget.swift           BudgetDate, budget en vigueur, calcul du reste (EtatSemaine)
  Categories.swift       catégories et règles par défaut (cahier §9)
  Categorisation.swift   première règle qui correspond → nom de catégorie
  Doublons.swift         détection des doublons possibles
  Sauvegarde.swift       format JSON versionné, encodage / décodage / validation
  Expiration.swift       lecture de ExpirationDate dans embedded.mobileprovision
BudgetCore/Tests/BudgetCoreTests/            un fichier de tests par fichier source
App/
  BudgetApp.swift        point d'entrée, ModelContainer, amorçage, quick action
  Modeles.swift          @Model DepenseModele, CategorieModele, RegleModele, BudgetModele
  Depot.swift            amorçage, conversions modèles ↔ BudgetCore, ajout centralisé d'une dépense
  Vues/Accueil.swift, Vues/AjoutRapide.swift, Vues/DetailDepense.swift, Vues/Reglages.swift,
  Vues/AideRaccourcis.swift
  AjouterDepenseIntent.swift
  Expiration+App.swift   lecture du profil embarqué, notification de la veille
  Verrou.swift           Face ID
  Info.plist, Assets.xcassets
```

---

### Task 1: Paquet BudgetCore — montants, semaine, budgets datés, reste

**Files:**
- Create: `BudgetCore/Package.swift`, `BudgetCore/Sources/BudgetCore/{Montant,Semaine,Budget}.swift`
- Test: `BudgetCore/Tests/BudgetCoreTests/{MontantTests,SemaineTests,BudgetTests}.swift`
- Create: `.gitignore` déjà présent (vérifier `.build/`)

**Interfaces:**
- Produces:
  - `public enum Montant { static func format(_ centimes: Int) -> String; static func analyser(_ saisie: String) -> Int? }`
  - `public struct Semaine: Equatable { let debut: Date; let fin: Date; static func contenant(_ date: Date) -> Semaine; func joursRestants(depuis: Date) -> Int; func contient(_ date: Date) -> Bool }` (calendrier grégorien, `firstWeekday = 2`, `TimeZone(identifier: "Europe/Paris")`; `fin` exclusive = lundi suivant 00:00)
  - `public struct BudgetDate: Codable, Equatable { let centimes: Int; let dateEffet: Date }`
  - `public func budgetEnVigueur(pour semaine: Semaine, budgets: [BudgetDate]) -> Int` (valeur dont `dateEffet <= semaine.debut` la plus récente ; 0 si aucune)
  - `public struct DepenseInfo: Equatable { let id: UUID; let centimes: Int; let devise: String; let date: Date; let commercant: String?; let comptePourSemaine: Bool; let aVerifier: Bool; let source: Source }` et `public enum Source: String, Codable { case applePay, manuelle, releveBanque }`
  - `public struct EtatSemaine: Equatable { let budget: Int; let depense: Int; let reste: Int; let aVerifier: Int; let devisesACorriger: Int }`
  - `public func etatSemaine(_ semaine: Semaine, depenses: [DepenseInfo], budgets: [BudgetDate]) -> EtatSemaine`

- [ ] **Step 1: Write the failing tests**

```swift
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
}
@Test func semaineDuLundiAuDimanche() {
    let jeudi = paris(2026, 12, 10, 15, 0)
    let s = Semaine.contenant(jeudi)
    #expect(s.debut == paris(2026, 12, 7, 0, 0))
    #expect(s.fin == paris(2026, 12, 14, 0, 0))
    #expect(s.joursRestants(depuis: jeudi) == 4)     // jeudi, vendredi, samedi, dimanche
    #expect(s.contient(paris(2026, 12, 13, 23, 59)))
    #expect(!s.contient(paris(2026, 12, 14, 0, 0)))
}
@Test func changementsDHeure() {
    #expect(Semaine.contenant(paris(2026, 3, 29, 23, 30)).debut == paris(2026, 3, 23, 0, 0))
    #expect(Semaine.contenant(paris(2026, 10, 26, 0, 30)).debut == paris(2026, 10, 26, 0, 0))
}
@Test func budgetDateNonLundiSAppliqueLaSemaineSuivante() {
    let budgets = [BudgetDate(centimes: 5000, dateEffet: paris(2026, 12, 1, 0, 0)),
                   BudgetDate(centimes: 10000, dateEffet: paris(2026, 12, 30, 0, 0))] // mercredi
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 31, 12, 0)), budgets: budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2027, 1, 5, 12, 0)), budgets: budgets) == 10000)
}
@Test func budgetsDeDepart() {
    let budgets = [BudgetDate(centimes: 5000, dateEffet: paris(2026, 12, 1, 0, 0)),
                   BudgetDate(centimes: 10000, dateEffet: paris(2026, 12, 28, 0, 0))]
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 27, 12, 0)), budgets: budgets) == 5000)
    #expect(budgetEnVigueur(pour: .contenant(paris(2026, 12, 28, 9, 0)), budgets: budgets) == 10000)
}
@Test func resteCompteRemboursementsDoublonsEtIgnoreDevisesEtHorsEnveloppe() {
    // budget 50 € ; 23,10 € courses ; 4 € doublon possible (compte) ; −5 € remboursement ;
    // 2000 JPY (ne compte pas) ; 600 € loyer hors enveloppe ; une dépense de la semaine précédente
    let e = etatSemaine(semaineTest, depenses: depensesTest, budgets: [BudgetDate(centimes: 5000, dateEffet: .distantPast)])
    #expect(e == EtatSemaine(budget: 5000, depense: 2210, reste: 2790, aVerifier: 400, devisesACorriger: 1))
}
```
(`paris(...)` : helper de test qui construit une `Date` en Europe/Paris ; `depensesTest` construit les 6 dépenses décrites en commentaire.)

- [ ] **Step 2: Run tests to verify they fail** — `cd BudgetCore && swift test` → échec de compilation (symboles absents).
- [ ] **Step 3: Implement** `Montant`, `Semaine`, `BudgetDate`, `budgetEnVigueur`, `DepenseInfo`, `Source`, `EtatSemaine`, `etatSemaine` selon les signatures ci-dessus. Règles de `etatSemaine` : seules les dépenses `semaine.contient(date)` et `comptePourSemaine` ; `devise != "EUR"` → exclue de `depense`, comptée dans `devisesACorriger` ; `aVerifier` (EUR) → comptée dans `depense` **et** sommée dans `aVerifier`. `Montant.format` via `NumberFormatter` `.currency`, `locale fr_FR`, `currencyCode "EUR"`.
- [ ] **Step 4: Run tests** — `swift test` → tous PASS.
- [ ] **Step 5: Commit** — `git add BudgetCore && git commit -m "BudgetCore : montants, semaines Europe/Paris, budgets datés, calcul du reste"`

### Task 2: Catégories, règles par défaut et catégorisation

**Files:**
- Create: `BudgetCore/Sources/BudgetCore/{Categories,Categorisation}.swift`
- Test: `BudgetCore/Tests/BudgetCoreTests/CategorisationTests.swift`

**Interfaces:**
- Produces:
  - `public struct CategorieDefaut: Codable, Equatable { let nom: String; let symbole: String; let ordre: Int; let objectifMensuelCentimes: Int?; let comptePourSemaine: Bool; let dansGrille: Bool }`
  - `public enum Defauts { static let categories: [CategorieDefaut]; static let regles: [RegleInfo]; static let aClasser = "À classer"; static let budgets: [BudgetDate] }`
  - `public struct RegleInfo: Codable, Equatable { let motif: String; let categorie: String; let ordre: Int }`
  - `public func categoriser(_ libelle: String, regles: [RegleInfo]) -> String` (renvoie `Defauts.aClasser` si rien)

Catégories (nom, `comptePourSemaine`, `dansGrille`, objectif €) — grille dans cet ordre :
Courses (oui, oui, 220) · Snacks semaine (oui, oui, 80) · Restos et bars (oui, oui, 100) · Livraison (oui, oui, 20) · VTC et transports (oui, oui, 20) · Shopping et loisirs (oui, oui, 100) · Retraits d'espèces (oui, oui, nil) · Santé (oui, oui, nil) · À classer (oui, non, nil) · Loyer, Virements internes, Crédits, Abonnements et fixes, Frais bancaires, Revenus (non, non, nil). Symboles SF au choix de l'implémenteur.
Règles : celles du cahier §9, **dans l'ordre du tableau**, une `RegleInfo` par ligne (motif copié tel quel, `\|` du markdown → `|`), plus `STE DE GESTION ADMINISTR` → Santé et `EMPLOYEUR|ALLOCATIONS|LBC France` → Revenus. Le `…` des listes n'existe pas dans le cahier final : copier exactement.

- [ ] **Step 1: Write the failing tests**

```swift
@Test(arguments: [
    ("CB BOULANGERIE MARIE 03/11/26", "Snacks semaine"),
    ("Boulangerie  Marie", "Snacks semaine"),
    ("boulangerie paul", "Snacks semaine"),
    ("UBER * EATS PENDING", "Livraison"),
    ("UBER *TRIP HELP.UBER.COM", "VTC et transports"),
    ("CB LIDL 2154", "Courses"),
    ("PRLV SEPA ORANGE SA", "Abonnements et fixes"),
    ("RETRAIT DAB 12/11", "Retraits d'espèces"),
    ("VIR INST TITULAIRE DU COMPTE", "Virements internes"),
    ("PHARMACIE DU CENTRE", "Santé"),
    ("CB INCONNU SARL", "À classer"),
])
func categorisationDesLibelles(libelle: String, attendu: String) {
    #expect(categoriser(libelle, regles: Defauts.regles) == attendu)
}
@Test func premiereRegleGagne() {
    // « UBER *ONE » est dans Abonnements (avant VTC) : ne doit pas tomber en VTC
    #expect(categoriser("UBER *ONE", regles: Defauts.regles) == "Abonnements et fixes")
}
@Test func grilleRapide() {
    #expect(Defauts.categories.filter(\.dansGrille).map(\.nom) ==
        ["Courses", "Snacks semaine", "Restos et bars", "Livraison", "VTC et transports",
         "Shopping et loisirs", "Retraits d'espèces", "Santé"])
}
@Test func toutesLesReglesPointentVersUneCategorieExistante() {
    let noms = Set(Defauts.categories.map(\.nom))
    #expect(Defauts.regles.allSatisfy { noms.contains($0.categorie) })
}
```

- [ ] **Step 2: Run** `swift test` → FAIL.
- [ ] **Step 3: Implement.** `categoriser` : normaliser le libellé (espaces multiples → un seul), trier les règles par `ordre`, `NSRegularExpression(pattern:options: [.caseInsensitive])` ; une règle au motif invalide est ignorée (pas de crash). `Defauts.budgets` = les deux budgets des Global Constraints.
- [ ] **Step 4: Run** `swift test` → PASS. Si un libellé échoue à cause d'un motif du cahier, corriger le **test** seulement si le cahier dit autre chose ; sinon corriger la normalisation.
- [ ] **Step 5: Commit** — `"BudgetCore : catégories et règles du cahier §9"`

### Task 3: Doublons et validation d'une capture

**Files:**
- Create: `BudgetCore/Sources/BudgetCore/Doublons.swift`
- Test: `BudgetCore/Tests/BudgetCoreTests/DoublonsTests.swift`

**Interfaces:**
- Consumes: `DepenseInfo`, `Source` (tâche 1).
- Produces:
  - `public func doublonPossible(_ nouvelle: DepenseInfo, parmi existantes: [DepenseInfo]) -> UUID?` — renvoie l'id d'une dépense existante de **source différente** (applePay ↔ manuelle), même `centimes` et même devise, à ±10 minutes.
  - `public enum RaisonVerification: String, Codable { case doublonPossible, deviseEtrangere }`
  - `public func validerCapture(centimes: Int, devise: String) -> Result<RaisonVerification?, ErreurCapture>` avec `public enum ErreurCapture: Error, Equatable { case montantNul }` — 0 → `.failure(.montantNul)` ; devise ≠ "EUR" → `.success(.deviseEtrangere)` ; sinon `.success(nil)`. Négatif accepté (remboursement).

- [ ] **Step 1: Write the failing tests** — `doublonManuelEtApplePayA9Minutes` (→ id), `pasDeDoublonA11Minutes` (→ nil), `pasDeDoublonEntreDeuxApplePay` (→ nil : deux cafés identiques payés deux fois sont réels), `pasDeDoublonMontantsDifferents`, `montantNulRefuse`, `remboursementAccepte` (`-500` → `.success(nil)`), `deviseEtrangereMarquee` (`"JPY"` → `.success(.deviseEtrangere)`).
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** — `"BudgetCore : doublons et validation des captures"`

### Task 4: Format de sauvegarde JSON

**Files:**
- Create: `BudgetCore/Sources/BudgetCore/Sauvegarde.swift`
- Test: `BudgetCore/Tests/BudgetCoreTests/SauvegardeTests.swift`

**Interfaces:**
- Consumes: `CategorieDefaut`, `RegleInfo`, `BudgetDate`, `Source`, `RaisonVerification`.
- Produces:
  - `public struct DepenseSauvegardee: Codable, Equatable { id: UUID; centimes: Int; devise: String; date: Date; commercant: String?; categorie: String; note: String?; source: Source; raisonVerification: RaisonVerification? }`
  - `public struct Sauvegarde: Codable, Equatable { static let versionActuelle = 1; var version: Int; var creeLe: Date; var depenses: [DepenseSauvegardee]; var categories: [CategorieDefaut]; var regles: [RegleInfo]; var budgets: [BudgetDate] }`
  - `public enum ErreurSauvegarde: Error, Equatable { case illisible, versionNonSupportee(Int), incoherente(String) }`
  - `public func encoder(_ s: Sauvegarde) throws -> Data` (ISO 8601, clés triées, joli)
  - `public func decoder(_ data: Data) throws(ErreurSauvegarde) -> Sauvegarde` — vérifie `version <= versionActuelle`, que chaque `depense.categorie` existe dans `categories`, et que les ids sont uniques.

- [ ] **Step 1: Write the failing tests** — `allerRetourIdentique` (encoder puis decoder → égal, avec dépense accentuée « Crêperie », montant négatif, devise JPY), `jsonTronqueIllisible` (`Data("{\"version\":1,".utf8)` → `.illisible`), `versionFutureRefusee` (version 2 → `.versionNonSupportee(2)`), `categorieInconnueRefusee` (→ `.incoherente`), `idsDupliquesRefuses` (→ `.incoherente`).
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** — `"BudgetCore : format de sauvegarde JSON versionné"`

### Task 5: Projet Xcode, modèles SwiftData et dépôt

**Files:**
- Create: `project.yml`, `App/BudgetApp.swift`, `App/Modeles.swift`, `App/Depot.swift`, `App/Info.plist`, `App/Assets.xcassets` (icône simple)
- Modify: `.gitignore` (ajouter `*.xcodeproj/xcuserdata`)

**Interfaces:**
- Consumes: tout `BudgetCore`.
- Produces:
  - `@Model final class DepenseModele { @Attribute(.unique) var id: UUID; var centimes: Int; var devise: String; var date: Date; var commercant: String?; var categorie: String; var note: String?; var sourceBrute: String; var raisonBrute: String? }` (+ propriétés calculées `source: Source`, `raison: RaisonVerification?`)
  - `@Model final class CategorieModele` (champs de `CategorieDefaut`, `nom` unique), `@Model final class RegleModele` (champs de `RegleInfo`), `@Model final class BudgetModele` (`centimes`, `dateEffet`)
  - `@MainActor struct Depot { let contexte: ModelContext`
    - `func amorcerSiVide()` — insère `Defauts.categories`, `Defauts.regles`, `Defauts.budgets` si aucune catégorie n'existe
    - `func ajouter(centimes: Int, devise: String, commercant: String?, categorie: String?, note: String?, source: Source, date: Date = .now) throws -> DepenseModele` — `validerCapture`, catégorie = paramètre ou `categoriser(commercant ?? "", regles:)`, `doublonPossible` contre les dépenses de ±1 jour (marque **la nouvelle** à vérifier), sauvegarde le contexte, enregistre `UserDefaults` `derniereCaptureApplePay` si `source == .applePay`
    - `func etatSemaineCourante(maintenant: Date = .now) -> EtatSemaine`
    - `func depensesDeLaSemaine(maintenant: Date = .now) -> [DepenseModele]` (triées par date décroissante)
    - `func exporter() throws -> Sauvegarde` / `func remplacerTout(par s: Sauvegarde) throws` }
  - `extension ModelContainer { static func budget() throws -> ModelContainer }` — conteneur par défaut (pas d'App Group, voir tâche 11).

`project.yml` : calqué sur `~/AndroidStudioProjects/pack/iosApp/project.yml` (schéma déclaré, `createIntermediateGroups`), cible `Budget` application iOS 17.0, `PRODUCT_BUNDLE_IDENTIFIER: app.budgetor.perso`, `DEVELOPMENT_TEAM: ""`, `INFOPLIST_KEY_CFBundleDisplayName: Budget`, dépendance au paquet local `BudgetCore` (`packages: BudgetCore: path: BudgetCore`). Le `.xcodeproj` généré est committé (comme Pack).

- [ ] **Step 1: Generate and build an empty app** — `xcodegen generate && xcodebuild -scheme Budget -destination 'generic/platform=iOS Simulator' build` → `** BUILD SUCCEEDED **`.
- [ ] **Step 2: Implement models, `Depot`, container**; `BudgetApp` appelle `amorcerSiVide()` au lancement.
- [ ] **Step 3: Build** (même commande) → `** BUILD SUCCEEDED **`.
- [ ] **Step 4: Smoke-test in simulator** — lancer sur un simulateur iPhone, vérifier dans la console qu'au second lancement les catégories ne sont pas dupliquées (log temporaire du nombre de catégories : 15), puis retirer le log.
- [ ] **Step 5: Commit** — `"Projet Xcode, modèles SwiftData et dépôt"`

### Task 6: Écrans — accueil, ajout rapide, détail, réglage du budget

**Files:**
- Create: `App/Vues/Accueil.swift`, `App/Vues/AjoutRapide.swift`, `App/Vues/DetailDepense.swift`, `App/Vues/Reglages.swift`
- Modify: `App/BudgetApp.swift` (quick action), `App/Info.plist` (`UIApplicationShortcutItems` : type `app.budgetor.ajouter`, titre « Ajouter une dépense », icône `plus`)

**Interfaces:**
- Consumes: `Depot` (tâche 5), `Montant`, `EtatSemaine`, `Defauts`.
- Produces: `AccueilVue`, `AjoutRapideVue(onTermine: () -> Void)`, `DetailDepenseVue(depense: DepenseModele)`, `ReglagesVue` (la section sauvegarde est ajoutée en tâche 7, Face ID en tâche 10, expiration en tâche 9, aide Raccourcis en tâche 8).

Exigences (spec, « Écrans ») :
- Accueil : « Reste cette semaine », montant en grand (rouge si négatif, texte « dépassé »), « sur 50 € · encore N jours », barre de progression, « dont X € à vérifier » si `aVerifier > 0`, alerte « N dépense(s) en devise étrangère à corriger » si `devisesACorriger > 0`, liste de la semaine groupée par jour (« Aujourd'hui », « Hier », puis nom du jour), point orange sur les dépenses à vérifier, bouton « + ».
- Ajout rapide : pavé numérique (virgule), grille des 8 catégories `dansGrille` ; toucher une catégorie **valide** (montant + catégorie = 2 touches après les chiffres) ; champ note facultatif au-dessus de la grille ; rappel « Uber, Uber Eats, Deliveroo, achats en ligne : à saisir à la main » ; interrupteur « Remboursement ».
- Détail : modifier montant, catégorie (toutes sauf hors grille ? non : **toutes** les catégories), note, date ; supprimer ; si doublon possible, bouton « Supprimer le doublon » qui supprime cette dépense.
- Réglages : budget hebdomadaire actuel + « Nouveau budget à partir du lundi … » (crée un `BudgetModele` daté du lundi choisi), liste des budgets datés.
- Quick action de l'icône : ouvre directement l'ajout rapide.

- [ ] **Step 1: Implement the four views and the quick action.**
- [ ] **Step 2: Build** → `** BUILD SUCCEEDED **`.
- [ ] **Step 3: Manual check on simulator** (horloge du Mac au 6/12/2026 ou plus) : accueil affiche « 50,00 € » « encore 1 jour » un dimanche ; ajouter 4 € Snacks → reste 46,00 € ; ajouter un remboursement de 2 € → 48,00 € ; modifier puis supprimer ; appui long sur l'icône → « Ajouter une dépense » ouvre l'écran d'ajout.
- [ ] **Step 4: Commit** — `"Écrans : accueil, ajout rapide, détail, budget"`

### Task 7: Sauvegarde / restauration — première installation sur l'iPhone

**Files:**
- Create: `App/Vues/SauvegardeSection.swift`
- Modify: `App/Vues/Reglages.swift`, `App/Depot.swift` (date de dernière sauvegarde dans `UserDefaults` `derniereSauvegarde`)

**Interfaces:**
- Consumes: `Depot.exporter()`, `Depot.remplacerTout(par:)`, `encoder`, `decoder` (tâche 4).
- Produces: `UserDefaults` clé `derniereSauvegarde: Date` (lue par la tâche 9).

- Export : `fileExporter` d'un document JSON nommé `budget-AAAA-MM-JJ.json`.
- Import : `fileImporter` ; `decoder` **avant** toute suppression ; en cas d'erreur, alerte avec le message et **aucune** modification ; sinon confirmation « Remplacer toutes les données (N dépenses) ? » puis `remplacerTout`.
- Indicateur « Dernière sauvegarde : il y a 3 jours » (ou « jamais », en orange).

- [ ] **Step 1: Implement.** **Step 2: Build** → succès.
- [ ] **Step 3: Manual check** — exporter, ajouter une dépense, importer le fichier exporté → la dépense ajoutée disparaît, les autres sont là ; importer un fichier texte quelconque → alerte d'erreur, rien n'a changé.
- [ ] **Step 4: Commit** — `"Sauvegarde et restauration JSON"`
- [ ] **Step 5: Installation sur l'iPhone (par l'auteur)** — Xcode → cible Budget → Signing : équipe personnelle → iPhone branché → Run ; sur l'iPhone : Réglages → Général → VPN et gestion de l'appareil → faire confiance au développeur. **Jalon : la V1 utile est sur le téléphone.**

### Task 8: Capture Apple Pay (App Intent) et aide Raccourcis

**Files:**
- Create: `App/AjouterDepenseIntent.swift`, `App/Vues/AideRaccourcis.swift`
- Modify: `App/Vues/Accueil.swift` (ligne « Apple Pay : capté il y a … »), `App/Vues/Reglages.swift` (lien vers l'aide)

**Interfaces:**
- Consumes: `Depot.ajouter(... source: .applePay)`, `ModelContainer.budget()`.
- Produces: `struct AjouterDepenseIntent: AppIntent` — `title: "Ajouter une dépense"`, `openAppWhenRun = false`, `@Parameter(title: "Montant") var montant: IntentCurrencyAmount`, `@Parameter(title: "Commerçant") var commercant: String?` ; `perform()` convertit `montant.amount` (Decimal) en centimes (arrondi bancaire), `montant.currencyCode` en devise, appelle `Depot.ajouter`, renvoie `.result(dialog: "4,00 € · Snacks semaine")`. `montantNul` → erreur lisible renvoyée à Raccourcis. `struct BudgetRaccourcis: AppShortcutsProvider` exposant l'intent.

- Aide : étapes exactes de la spec (Raccourcis → Automatisation → Transaction → carte bancaire → « Ajouter une dépense » avec Montant et Commerçant → Exécuter immédiatement) ; bouton « Tester » qui ajoute une dépense de 0,01 € « Test » via le même chemin que l'intent, à supprimer ensuite.
- Accueil : « Apple Pay : capté il y a 2 h » depuis `derniereCaptureApplePay` ; « jamais » si absent.

- [ ] **Step 1: Implement.** **Step 2: Build** → succès.
- [ ] **Step 3: Simulator check** — dans l'app Raccourcis du simulateur, lancer « Ajouter une dépense » avec 4 € et « BOULANGERIE MARIE » → dépense « Snacks semaine » visible à l'accueil ; avec 0 € → message d'erreur.
- [ ] **Step 4: iPhone check (par l'auteur)** — créer l'automatisation Transaction, payer un petit achat Apple Pay → dépense captée, catégorie devinée. Si Raccourcis ne propose pas de brancher « Montant » sur un paramètre `IntentCurrencyAmount`, remplacer par `@Parameter var montant: Double` + `@Parameter var devise: String = "EUR"` et noter l'écart dans le commit.
- [ ] **Step 5: Commit** — `"Capture Apple Pay via Raccourcis"`

### Task 9: Expiration de l'appli

**Files:**
- Create: `BudgetCore/Sources/BudgetCore/Expiration.swift`, `BudgetCore/Tests/BudgetCoreTests/ExpirationTests.swift`, `BudgetCore/Tests/BudgetCoreTests/Fixtures/profil.mobileprovision` (fichier synthétique : octets parasites + plist XML avec `ExpirationDate` 2026-12-13T10:00:00Z + octets parasites), `App/Expiration+App.swift`
- Modify: `BudgetCore/Package.swift` (ressources de test), `App/Vues/Accueil.swift`, `App/Vues/Reglages.swift`, `App/BudgetApp.swift`

**Interfaces:**
- Produces:
  - `public func dateExpiration(profil: Data) -> Date?` — extrait le bloc entre `<?xml` et `</plist>`, `PropertyListSerialization`, clé `ExpirationDate` ; `nil` si absent ou illisible.
  - App : `enum ExpirationApp { static func date() -> Date? }` (lit `Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision")`) ; `static func planifierRappel()` — notification locale la veille à 19:00 : « L'appli expire demain : réinstalle-la depuis Xcode (sans la supprimer) et exporte une sauvegarde » ; remplace la précédente (identifiant fixe `expiration`). Appelée à chaque lancement après demande d'autorisation.

- [ ] **Step 1: Write failing tests** — `litLaDateDuProfil` (fixture → 2026-12-13T10:00:00Z), `profilSansDate` → nil, `donneesAleatoires` → nil.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement core + app.** **Step 4: Run** `swift test` → PASS ; build appli → succès.
- [ ] **Step 5: Display** — Réglages : « Expire le 13/12 à 11:00 » ; accueil : bandeau orange si moins de 2 jours ; rien si `date()` est nil (simulateur).
- [ ] **Step 6: iPhone check (par l'auteur)** — la date affichée = date d'installation + 7 jours.
- [ ] **Step 7: Commit** — `"Expiration : affichage et rappel la veille"`

### Task 10: Verrouillage Face ID

**Files:**
- Create: `App/Verrou.swift`
- Modify: `App/BudgetApp.swift`, `App/Vues/Reglages.swift`, `App/Info.plist` (`NSFaceIDUsageDescription` : « Protéger l'accès à ton budget »)

**Interfaces:**
- Produces: `@Observable final class Verrou { var deverrouille: Bool; func demander() async }` — `LAContext.evaluatePolicy(.deviceOwnerAuthentication, ...)` (repli code) ; option `UserDefaults` `faceIDActif` (défaut `false`).

- Si actif : écran de verrou à l'ouverture et à chaque retour au premier plan (`scenePhase == .active` après `.background`). L'App Intent n'est jamais bloquée.
- [ ] **Step 1: Implement.** **Step 2: Build** → succès.
- [ ] **Step 3: Simulator check** — Features → Face ID → Enrolled ; activer l'option ; passer en arrière-plan puis revenir → verrou ; « Matching Face » → déverrouillé ; « Non-matching » → reste verrouillé.
- [ ] **Step 4: Commit** — `"Verrouillage Face ID optionnel"`

### Task 11: Test App Group, puis widget (conditionnel)

**Files:**
- Modify: `project.yml` (cible `BudgetWidget` type `app-extension`, bundle `app.budgetor.perso.widget` ; entitlements `com.apple.security.application-groups: [group.app.budgetor.perso]` sur les deux cibles)
- Create: `Widget/BudgetWidget.swift`, `Widget/Info.plist`, `App/Budget.entitlements`, `Widget/BudgetWidget.entitlements`
- Modify: `App/Depot.swift` → `ModelContainer.budget()` utilise `ModelConfiguration(groupContainer: .identifier("group.app.budgetor.perso"))`

**Interfaces:**
- Consumes: `ModelContainer.budget()`, `etatSemaine`, `Montant.format`.
- Produces: widget `systemSmall` + `accessoryRectangular` + `accessoryInline` : « Reste : 37 € » et « encore 4 j » ; `WidgetCenter.shared.reloadAllTimelines()` appelé par `Depot.ajouter` et après chaque modification.

- [ ] **Step 1: Test de signature (par l'auteur)** — **exporter une sauvegarde d'abord.** Ajouter uniquement les entitlements App Group + la cible widget vide, Run sur l'iPhone.
  - Si Xcode refuse (« Personal development teams … do not support the App Groups capability ») : **arrêter la tâche**, `git restore` les fichiers, consigner le résultat dans la spec (section widget : « reporté au compte payant ») et committer cette note. Fin du plan.
  - Si l'installation passe : continuer.
- [ ] **Step 2: Migrer le stockage** vers le conteneur du groupe ; au premier lancement, si l'ancien magasin par défaut contient des données et le nouveau est vide, exporter → importer via `Sauvegarde` (réutilise tâche 4) ; vérifier sur l'iPhone que les dépenses sont toujours là.
- [ ] **Step 3: Implement the widget.** **Step 4: Build** → succès.
- [ ] **Step 5: iPhone check** — ajouter le widget sur l'écran d'accueil et l'écran verrouillé ; ajouter une dépense → le widget se met à jour.
- [ ] **Step 6: Commit** — `"Widget du reste de la semaine (App Group)"`
