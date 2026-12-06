# Crédit & Credo — périodes mensuelles, nouveau nom, Liquid Glass

Date : 2026-12-06
Statut : brouillon, à valider par l'auteur
S'appuie sur : `2026-12-06-budget-perso-v1-design.md` (la « spec v1 ») et son plan, tâches 1 à 7 faites et
installées sur l'iPhone de l'auteur. Ce document ne change que ce qu'il nomme ; tout le reste de la spec v1
reste valable.

## Intention

Après une première journée d'usage sur l'iPhone, l'auteur veut quatre changements :

1. **Le nom** : l'appli s'appelle désormais **« Crédit & Credo »** (orthographe exacte : `Credo`, sans
   accent ; `Crédit`, avec). Le nom « Budget » doit disparaître de l'appli et du code.
   Choix revu le 06/12 : « Crédit & Credo » partout (« Crédio », essayé, faisait trop « crédit ») ; les identifiants techniques restent `CredoCredit`, `CredoCore`, `app.credocredit.perso`.
2. **Le rythme du budget** : au lieu d'un budget par semaine du lundi au dimanche, l'auteur fixe **un budget
   par mois**, que l'appli divise en **4 périodes** selon le nombre de jours du mois.
3. **L'apparence** : une interface **Liquid Glass** soignée (principes Apple : réponse immédiate, ressorts,
   matières translucides, hiérarchie claire) **uniquement à partir d'iOS 27.2** ; en dessous, l'appli reste
   exactement telle qu'elle est aujourd'hui. Et un **nouveau logo** : un **€ fin** sur un **vert « verre »**,
   en accord avec le nouveau nom.

4. **La Bible** (*ajouté par l'auteur*) : un accès à **l'évangile du jour** pris sur l'AELF, et une rubrique
   **« La tempérance »** (terme choisi par l'auteur) qui regroupe des passages sur l'argent et les pièces, la
   dépense et l'avarice. Elle remplit aussi l'espace vide en bas de l'accueil.

## Objectifs

- Renommer l'appli, le projet, la cible, le paquet de logique, l'identifiant et les types qui portent le nom
  de l'appli.
- Remplacer la semaine par le quart de mois dans tout le calcul du reste, l'accueil, les réglages et la
  sauvegarde.
- Liquid Glass natif sur iOS ≥ 27.2.
- Nouvelle icône.
- Évangile du jour (AELF) et rubrique « La tempérance ».

## Non-objectifs

- **Détection automatique** de ce que l'auteur peut réellement dépenser (revenus, charges, salaire) : voulue
  « à l'avenir », pas maintenant. L'auteur saisit son budget mensuel lui-même. (Rejoint le « reste avant
  salaire » prévu en V2 dans le cahier.)
- **Préserver les données actuelles** : l'auteur l'a dit, « on en est qu'au début du dev ». Pas de migration,
  pas d'import des anciennes sauvegardes.
- Les tâches 8 à 11 du plan v1 (Apple Pay, expiration, Face ID, widget) : inchangées, reprises après ce
  chantier ; elles adopteront le nouveau nom et les périodes.

## Anti-objectifs

- Un iPhone sous iOS < 27.2 dont l'apparence change.
- Une ancienne sauvegarde (budgets hebdomadaires) importée et lue comme mensuelle : elle doit être refusée.
- Une page Bible vide ou qui plante sans connexion.

## Contraintes

- Toutes celles de la spec v1 (centimes `Int`, Europe/Paris, français, aucune dépendance, Apple ID gratuit),
  sauf « semaine du lundi au dimanche » remplacé ci-dessous, et sauf **« pas de réseau »** : l'appli lit
  désormais l'API de l'AELF, **en lecture seule** — elle n'envoie que la date demandée, jamais de donnée
  financière. Les dépenses restent uniquement sur le téléphone.
- **Nouvel identifiant d'appli** : `app.credocredit.perso`. L'iPhone l'installe comme une nouvelle appli,
  vide ; l'auteur supprime l'ancienne appli « Budget ». (Apple ID gratuit : consomme un des 10 identifiants
  par 7 jours, sans conséquence ici.)
- Liquid Glass : derrière `if #available(iOS 27.2, *)`. Cible minimale du projet inchangée (iOS 17).
- iPhone de l'auteur : iOS 27.2.1 (vérifié). Mac : Xcode 27.2 avec Icon Composer.
- Texte biblique : traduction liturgique de l'AELF. Usage personnel ; une diffusion publique (Potch)
  demandera l'autorisation de l'AELF.

## Approches

### Périodes

| Approche | Pour | Contre | Retenue |
|---|---|---|---|
| **A. Remplacer la semaine par le quart de mois partout** (logique, écrans, sauvegarde), budgets mensuels | Un seul modèle, simple, cohérent | Réécrit `Semaine` et ses tests ; migration des budgets existants | **Oui** (proposée, à confirmer) |
| B. Rendre la période configurable (semaine ou quart de mois) | Souplesse | Code et tests en double pour un besoin que l'auteur n'a pas | Non |
| C. Garder les semaines en interne, n'afficher que des quarts | Peu de code | Calcul et affichage se contredisent | Non |

### Icône

| Approche | Pour | Contre | Retenue |
|---|---|---|---|
| **A. Fichier Icon Composer (`.icon`)** : icône en couches, vrai verre qui réagit à la lumière et aux modes sombre / teinté / transparent | Le vrai rendu Liquid Glass d'iOS 26+ | XcodeGen 2.46 ne connaît pas ce type de fichier : à tester (déclaration manuelle dans `project.yml`) | **Oui, si le test passe** |
| B. Image PNG 1024 qui imite le verre (dégradés, reflets) | Sûr, marche partout | Statique, ne suit pas les modes de l'iPhone | Repli si A échoue |

### Passages de « La tempérance »

| Approche | Pour | Contre | Retenue |
|---|---|---|---|
| **A. Texte intégré à l'appli** : passages récupérés une fois sur aelf.org et rangés dans l'appli | Marche hors connexion, ne casse pas si le site change | Texte figé ; autorisation AELF à demander avant une diffusion publique | **Oui** — choisie par l'auteur |
| B. Chargé en direct : page du chapitre sur aelf.org, découpée aux versets voulus | Toujours la source vivante | Dépend de la mise en page du site, demande une connexion | Non |
| C. Ouvrir la page aelf.org dans Safari | Aucun code | Montre le chapitre entier, pas les versets choisis | Non |

L'évangile du jour, lui, vient toujours en direct de l'API AELF (aucune autre source ne donne la liturgie du
jour).

### Interface

Une seule approche raisonnable : les API Liquid Glass natives de SwiftUI (`glassEffect`, styles de bouton
« glass », `GlassEffectContainer`) sous `#available(iOS 27.2, *)`, la vue actuelle telle quelle sinon.
Imiter le verre à la main (flous + reflets) serait moins beau et contredirait « laisser tel quel » en dessous
de 27.2.

## Conception

### 1. Renommage (*décidé par l'auteur : « oublie totalement » le nom Budget*)

| Élément | Avant | Après |
|---|---|---|
| Nom affiché (sous l'icône) | Budget | **Crédit & Credo** |
| Projet / cible / schéma | `Budget.xcodeproj`, `Budget` | `CredoCredit.xcodeproj`, `CredoCredit` |
| `PRODUCT_NAME` / module | Budget | `CredoCredit` |
| Paquet de logique | `BudgetCore` | `CredoCore` (*mon choix : court ; « & » et accents impossibles dans un nom de module*) |
| Point d'entrée | `BudgetApp` | `CredoCreditApp` |
| `ModelContainer.budget()` | — | `ModelContainer.credoCredit()` |
| Titre de l'accueil | « Budget » | « Crédit & Credo » |
| Identifiant d'appli | `app.budgetor.perso` | `app.credocredit.perso` |
| Quick action | `app.budgetor.ajouter` | `app.credocredit.ajouter` |

Le mot **budget** reste quand il désigne le concept (budget mensuel, `BudgetModele`, `BudgetDate`) : c'est
le nom de l'appli qui disparaît, pas l'idée de budget. Le dépôt / dossier `Budgetor` et les documents de
conception passés ne sont pas renommés (historique). L'équipe de signature est à re-sélectionner une fois
dans Xcode (nouveau projet).

### 2. Périodes : le mois en 4

- Un mois de *n* jours est découpé en 4 périodes consécutives. Longueur de base `n / 4` (division entière),
  les `n % 4` jours en trop vont aux **premières** périodes :
  - 31 jours : 1–8, 9–16, 17–24, 25–31
  - 30 jours : 1–8, 9–16, 17–23, 24–30
  - 29 jours : 1–8, 9–15, 16–22, 23–29
  - 28 jours : 1–7, 8–14, 15–21, 22–28
- Une période commence à 00:00 (Europe/Paris) son premier jour et finit au début de la suivante (exclusif),
  comme `Semaine` aujourd'hui (changements d'heure gérés par le calendrier, pas par des secondes).
- `CredoCore` : `Periode` remplace `Semaine`, avec la même forme (`debut`, `fin`, `contenant(_:)`,
  `contient(_:)`, `joursRestants(depuis:)`), plus `index` (1 à 4) et `suivante`.
- **Budget** : l'auteur saisit un **budget mensuel daté** (`BudgetDate` garde sa forme ; `centimes` devient
  mensuel). La part d'une période = budget mensuel en vigueur **au début de la période**, divisé par 4 ; les
  centimes restants (`centimes % 4`) vont aux premières périodes (401,00 € → 100,25 € ×4 ; 400,01 € →
  100,01 € puis 100,00 € ×3). Un budget daté en cours de période s'applique à partir de la période suivante
  (même règle qu'aujourd'hui pour les semaines).
- Couleurs du reste : inchangées, en pourcentage de la part de la période (vert ≥ 70 %, orange 40–70 %,
  rouge < 40 % ou dépassé).
- Doublons, catégories, règles : inchangés.

### 3. Budgets de départ et sauvegarde (*mon choix, à confirmer*)

- Budgets de départ (`Defauts`) : **200 € par mois à partir du 01/12/2026** (= 4 × 50 €) et **400 € par mois
  à partir du 25/12/2026** (= 4 × 100 €, au début de la 4e période de décembre, la plus proche du
  28/12 sans le dépasser — l'ancien passage était au 28/12).
- Pas de migration : la nouvelle appli démarre vide avec ces budgets.
- **Sauvegarde** : format **version 2** (budgets mensuels). Une sauvegarde version 1 (budgets hebdomadaires)
  est **refusée** avec un message clair (« Sauvegarde d'une ancienne version de l'appli, budgets
  hebdomadaires : non importable »), plutôt que lue de travers. Une version > 2 est refusée comme
  aujourd'hui.

### 4. Écrans

- **Accueil** : « Reste jusqu'au 16 décembre » (dernier jour de la période, *mon choix* — plus parlant que
  « cette période »), montant, « sur 50,00 € · encore N jours », barre, liste de la période groupée par jour.
- **Réglages** : « Budget mensuel » (valeur en vigueur ce mois-ci, et « soit 50,00 € par période »), liste
  des budgets datés en €/mois, « Nouveau budget mensuel à partir du … » : la date choisie est ramenée au
  début de sa période (période suivante si elle est déjà commencée).
- **Réglages, budgets modifiables** (demande de l'auteur, 06/12) : toucher « Ce mois-ci » ou un budget daté
  ouvre une page pour **changer son montant** ou le **supprimer** (« Ce mois-ci » ouvre le budget en vigueur).
  Le nouveau montant vaut aussi pour les périodes déjà commencées qu'il couvre (c'est une correction, pas un
  nouveau budget). Le dernier budget restant ne peut pas être supprimé (sinon le reste serait toujours 0).
- Ajout rapide, détail : inchangés hors apparence.

### 5. Liquid Glass (iOS ≥ 27.2 seulement)

Appliquer les principes du skill apple-design :
- **Matière** : la carte du reste et la barre d'outils en verre (`glassEffect`), regroupées dans un
  `GlassEffectContainer` pour que les formes voisines se fondent ; un fond discret (dégradé vert très doux,
  sombre en mode sombre) sous le verre pour qu'il se lise. Ne jamais empiler un verre clair sur un autre.
- **Couleur** : verre teinté vert pour l'action principale (bouton +, tuiles de catégorie) ; le reste en
  verre neutre. La couleur du montant (vert / orange / rouge) reste sur le texte, lisible (vibrance).
- **Mouvement** : ressorts amortis (`.spring(response: 0.35, dampingFraction: 1)`) pour les changements de
  montant et de barre ; un léger rebond seulement sur un geste (glisser pour supprimer). Retour visuel au
  toucher (pression), jamais au relâchement seul.
- **Retours** : un retour haptique léger à l'enregistrement d'une dépense, un retour d'erreur si refusée.
- **Typographie** : montant en grand, chasse resserrée, chiffres à chasse fixe ; respect de la taille de
  texte choisie dans iOS.
- **Accessibilité** : « Réduire la transparence » → surfaces opaques ; « Réduire les animations » → fondus
  au lieu de ressorts ; « Augmenter le contraste » → bordures nettes.
- iOS < 27.2 : **aucun** changement visuel (code actuel conservé derrière la condition).

### 6. Icône

- Idée (revue le 06/12 par l'auteur) : **la gestion de l'argent grâce à Dieu** — l'argent reçu et géré
  sous le regard de Dieu, pas seulement un € avec une croix. Blanc sur **vert verre** (dégradé et reflet doux),
  formes simples lisibles en petit. Pistes à montrer (*mes propositions*) :
  - **La balance** : une balance dont le fléau et le pied forment une croix, une pièce dans un plateau
    (la tempérance, l'équilibre tenu par Dieu).
  - **Les mains ouvertes** : deux mains ouvertes qui reçoivent une pièce, un rayon ou une petite croix
    au-dessus (l'intendant qui reçoit et gère ce qui lui est confié, parabole des talents).
  - **La pièce marquée** : une pièce vue de face dont le relief est une croix, avec un reflet de lumière
    venant d'en haut.
- Avant de fabriquer l'icône finale, **2 ou 3 variantes** sont montrées à l'auteur, qui choisit.
- **Choix de l'auteur (06/12) : la balance-croix, sans socle, centrée sur son encre** ; le fléau et le pied forment
  la croix, une pile de pièces dans chaque plateau. Esquisse de référence : `docs/superpowers/specs/icone/balance-croix-esquisse.png`.
- Fabrication selon l'approche A (Icon Composer) si l'intégration passe, sinon B.

### 7. Bible : évangile du jour et « La tempérance »

- **Accès** (*mon choix*) : en bas de l'accueil, une carte « Évangile du jour » (titre et référence, ex.
  « Rendez droits les sentiers du Seigneur » · Mc 1, 1-8) qui remplit l'espace vide ; la toucher ouvre la
  page Bible. Un bouton livre (`book`) dans la barre de l'accueil ouvre aussi cette page.
- **Page Bible**, deux onglets :
  1. **Évangile du jour** : `GET https://api.aelf.org/v1/messes/{AAAA-MM-JJ}/france` (date du jour à
     Paris) ; dans `messes[0].lectures`, l'élément `type == "evangile"` : `intro_lue`, `titre`, `ref`,
     `verset_evangile` (Alléluia) et `contenu` (HTML à convertir en texte mis en forme : paragraphes, retours à
     la ligne, gras, italiques). Hors connexion : le dernier évangile reçu, gardé sur le téléphone, avec sa
     date (« Évangile du samedi 5 décembre — hors connexion ») ; s'il n'y en a aucun, un message clair et un
     bouton « Réessayer ». Aucun blocage de l'appli pendant le chargement.
  2. **La tempérance** : le **passage du jour** en grand, et un bouton « Tous les passages » qui ouvre la
     liste complète, groupée en trois sous-thèmes : **L'argent et les pièces**, **La dépense**,
     **L'avarice** (*sous-thèmes de l'auteur ; « tempérance » est devenu le titre qui les réunit*).
- **Corpus** : **environ 100 passages**, choisis dans l'Ancien et le Nouveau Testament (paraboles, Évangiles,
  épîtres, Proverbes, Siracide, Ecclésiaste…) — par exemple Mc 12, 41-44 (l'obole de la veuve), Lc 12, 13-21
  (le riche insensé), 1 Tm 6, 6-10, Mt 25, 14-30 (les talents), Lc 15, 8-10 (la drachme perdue), Mt 6, 19-24,
  Pr 30, 7-9, Si 31, 5-11. Pour chacun : référence, titre court, sous-thème, texte. Le texte est récupéré une
  fois sur `https://www.aelf.org/bible/{Livre}/{chapitre}` (traduction liturgique AELF) et rangé dans l'appli
  (fichier JSON de ressources), puis relu contre la page source.
- **Passage du jour** : un ordre mélangé fixe des ~100 passages, parcouru un par jour (Europe/Paris) depuis
  une date de départ ; aucun passage ne revient avant que tous aient été lus (~3 mois), puis le cycle
  recommence. Le même jour donne toujours le même passage. Logique dans `CredoCore`, testée.
- Liquid Glass sur iOS ≥ 27.2 comme le reste ; lecture confortable (taille de texte iOS respectée).

## Ordre de livraison (*mon choix*)

1. Renommage et nouvel identifiant (nouvelle appli vide sur l'iPhone, l'ancienne est supprimée).
2. Périodes mensuelles + sauvegarde v2 (logique testée dans `CredoCore`).
3. Bible : évangile du jour, puis corpus et page « La tempérance ».
4. Liquid Glass (iOS ≥ 27.2).
5. Icône : variantes → choix de l'auteur → fabrication.

Chaque étape s'installe sur l'iPhone et se vérifie seule.

## Laissé au builder

- Formes et rayons exacts du verre, nuance de vert, espacements ; rester sobre et lisible.
- Organisation interne de `Periode`, tant que les règles ci-dessus sont testées (découpage des mois de 28 à
  31 jours, changements d'heure, répartition des centimes, refus d'une sauvegarde v1).
- Choix exact des ~100 passages et de leurs titres courts, dans l'esprit des trois sous-thèmes.
