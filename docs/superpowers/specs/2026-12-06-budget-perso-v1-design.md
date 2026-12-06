# Budget perso (iPhone) v1 — conception

Date : 2026-12-06
Statut : validé par l'auteur le 2026-12-06
Source des exigences : `docs/cahier-des-charges.md` (le « cahier »). Ce document ne le répète pas :
il fixe comment construire la **V1** du cahier (§8, points 1 à 6) et les décisions prises en route.

## Intention

Un outil **personnel**, sur l'iPhone de l'auteur, pour suivre ses dépenses au jour le jour. Il répond
d'abord à une question : **combien il me reste à dépenser cette semaine** (100 €, 50 € en début de
mois). Les dépenses arrivent toutes seules quand c'est possible (Apple Pay), sinon en
trois touches.

C'est la première étape d'un projet plus large : une fois le compte Apple Developer payé, l'appli
deviendra **Potch**, publiée sur les stores (voir `2026-11-26-budgetor-v1-design.md`, mis en
réserve). Cette version perso n'en a ni les contraintes (Android, achats, multi-utilisateur) ni le
nom, mais sa logique doit pouvoir être reprise.

## Objectifs (V1)

Ceux du cahier, §8 V1 :
1. Accueil : « Reste cette semaine : XX € », barre de progression, jours restants.
2. Ajout rapide : montant, catégorie, note facultative ; trois touches au maximum.
3. App Intent « Ajouter une dépense » (montant, commerçant) pour l'automatisation « Transaction »
   de Raccourcis ; catégorie devinée par les règles du cahier §9, modifiable.
4. Widget écran d'accueil / écran verrouillé (sous réserve, voir « Risque : widget »).
5. Liste des dépenses de la semaine, modification et suppression.
6. Sauvegarde et restauration JSON.

## Non-objectifs (V1)

Tout ce que le cahier classe en V2 et V3 : échéancier, reste avant salaire, vue mensuelle, crédits,
coussin, bilan du dimanche et reports, import du relevé bancaire, compteur de petites dépenses, projection.
Pas d'Android, pas de stores, pas d'achats intégrés, pas de réseau.

Le modèle de données anticipe toutefois V2/V3 (source d'une dépense, catégories hors enveloppe,
historique des budgets) pour ne pas devoir le casser.

## Anti-objectifs

- **Un compteur faux** : doublons, paiements manqués sans le savoir. Toute incertitude est visible.
- **Perdre des données** à cause de l'expiration tous les 7 jours.
- **Une capture qui s'arrête en silence** (appli expirée, automatisation cassée).
- Une usine à gaz : la V1 reste petite et utile dès la première semaine.

## Contraintes

- iPhone uniquement, SwiftUI, SwiftData, iOS 17+, Xcode sur le Mac de l'auteur.
- **Apple ID gratuit** : l'appli expire au bout de 7 jours et se réinstalle depuis Xcode.
  Réinstaller **par-dessus** (sans supprimer l'appli) conserve les données ; les supprimer efface
  tout. Capacités limitées (voir widget).
- Français, euros, semaines du lundi au dimanche, fuseau Europe/Paris.
- Données uniquement sur le téléphone. Verrouillage Face ID en option.
- L'automatisation « Transaction » ne se déclenche que pour les paiements Apple Pay **en magasin**
  (pas dans les applis ni en ligne : Uber, Uber Eats, Deliveroo ne sont pas captés), peut arriver en
  retard et échoue en silence si l'appli a expiré (étude de marché,
  `reports/Étude marché applis budget.md`).

## Approches

| Approche | Avantages | Inconvénients | Retenue ? |
|---|---|---|---|
| **A. SwiftUI + SwiftData**, logique dans un module Swift séparé et testé | Le plus rapide pour aider dès décembre ; un seul outil ; conforme au cahier | Pour Potch Android, la logique sera traduite en Kotlin (tests comme référence) | **Oui** — choisie par l'auteur |
| B. Logique en Kotlin Multiplatform, écrans SwiftUI, SQLDelight | Logique réutilisable telle quelle pour Android | Mise en place plus lourde, s'écarte du cahier, ralentit la V1 | Non |
| C. Reprendre le document Potch (tout en Compose Multiplatform) | Réutilisation maximale | Construit un produit grand public au lieu de l'outil urgent | Écartée |

## Conception

### Structure du projet (*mon choix*)

- Un projet Xcode généré par **XcodeGen** (`project.yml`), comme Pack.
- Un **paquet Swift local `BudgetCore`** : uniquement des types valeur et des fonctions pures
  (aucun import de SwiftUI ni SwiftData). Contient : calcul de la semaine, montants, règles de
  catégorisation, détection des doublons, format de sauvegarde JSON, lecture de la date
  d'expiration. Testé avec Swift Testing via `swift test` sur le Mac. C'est la partie à traduire
  plus tard pour Potch.
- La cible appli : écrans SwiftUI, modèles SwiftData, App Intent, notifications. Les modèles
  SwiftData se convertissent en types de `BudgetCore` pour tout calcul.

### Modèle

- **Dépense** : id, montant (centimes, entier ; négatif = remboursement), commerçant (libellé brut,
  facultatif), catégorie, date, note, **source** (`applePay`, `manuelle`, plus tard `releveBanque`),
  **à vérifier** (booléen + raison).
- **Catégories de départ** (*mon choix*) : celles du cahier §9, avec « Shopping et loisirs » et
  « Retraits d'espèces » **séparées** (le §6 les regroupe dans une enveloppe : la vue mensuelle V2
  les additionnera ; objectif 100 € porté par Shopping et loisirs). Grille d'ajout rapide :
  Courses, Snacks semaine, Restos et bars, Livraison, VTC et transports, Shopping et loisirs,
  Retraits d'espèces, Santé (8 tuiles). « À classer » n'est pas une tuile : c'est la catégorie des
  captures que les règles ne reconnaissent pas.
- **Catégorie** : nom, icône, ordre, objectif mensuel (cahier §6), **compte dans la semaine**
  (oui pour les enveloppes du §6, Santé et « À classer » ; non pour Loyer, Crédits, Abonnements,
  Frais bancaires, Revenus, Virements internes).
- **Règle** : motif (expression régulière, insensible à la casse), catégorie, ordre. Pré-remplies
  avec le cahier §9, dans l'ordre ; la première qui correspond gagne ; sinon « À classer ».
  Modifiables plus tard (V1 : pas d'écran d'édition des règles, seulement la recatégorisation d'une
  dépense).
- **Budget hebdomadaire** : historique de valeurs avec date d'effet (« 50 € à partir du
  01/12/2026 », « 100 € à partir du 28/12/2026 »), pour que changer le budget ne réécrive pas les
  semaines passées et pour gérer un budget réduit en début de mois. Une semaine prend la valeur en vigueur
  à son lundi.

### Calcul de la semaine

Reste = budget de la semaine − somme des dépenses de la semaine dont la catégorie « compte dans la
semaine » (remboursements déduits).

Dépenses à vérifier (*mon choix*, pour ne jamais surestimer le reste) :
- **Doublon possible** : les deux dépenses comptent jusqu'à ce que l'une soit supprimée.
- **Montant hors euro** : ne compte pas (un montant en yens compté en euros fausserait tout), mais
  l'accueil affiche une alerte « 1 dépense en devise étrangère à corriger » tant qu'elle n'est pas
  convertie à la main.
- L'accueil affiche sous le reste « dont 12 € à vérifier » quand il y en a. Semaine = lundi 00:00 → dimanche 23:59, Europe/Paris. Jours
restants = jours jusqu'à dimanche, aujourd'hui compris. Le reste peut être négatif et s'affiche
alors en rouge (« −12 € : dépassé »). Pas de report d'une semaine sur l'autre en V1 (bilan et
reports = V2).

### Capture Apple Pay

- App Intent `AjouterDepenseIntent` (paramètres : montant en devise, commerçant), exécutée sans
  ouvrir l'appli, qui écrit dans SwiftData et catégorise avec les règles.
- Montant reçu dans une autre devise que l'euro : enregistré tel quel, marqué à vérifier.
- L'onboarding (un écran d'aide) explique la création de l'automatisation : Raccourcis →
  Automatisation → Transaction → carte bancaire → « Ajouter une dépense » avec Montant et Commerçant →
  **Exécuter immédiatement**. Un bouton « Tester » ajoute une dépense de test à supprimer.
- Accueil : « dernière capture Apple Pay : il y a 2 h » pour repérer une capture cassée.

### Doublons

Une dépense manuelle de même montant à ±10 minutes d'une capture Apple Pay (ou l'inverse) est
marquée à vérifier « doublon possible », avec une action « supprimer le doublon ».

### Ajout rapide

- Bouton « + » sur l'accueil : pavé numérique → grille de catégories (enveloppes du §6) → validé.
  Note facultative dans le même écran. Trois touches pour une dépense simple.
- **Raccourci de l'icône** (appui long sur l'icône de l'appli → « Ajouter une dépense ») : ne
  demande aucune extension, donc fonctionne avec l'Apple ID gratuit.
- Rappel discret sur l'écran d'ajout pour les paiements non captés : « Uber, Uber Eats, Deliveroo,
  achats en ligne : à saisir à la main ».

### Expiration de l'appli (*mon choix*)

- L'appli lit sa date d'expiration dans son profil de provisionnement embarqué
  (`embedded.mobileprovision`) et l'affiche dans les réglages et sur l'accueil quand il reste moins
  de 2 jours.
- Notification locale la veille : « L'appli expire demain : réinstalle-la depuis Xcode (sans la
  supprimer) et exporte une sauvegarde ».
- Si le profil est introuvable (cas d'un futur compte payant ou d'un build de simulateur), rien ne
  s'affiche.

### Sauvegarde et restauration

- Export JSON complet (versionné : `version`, dépenses, catégories, règles, budgets) via le
  sélecteur de fichiers (iCloud Drive ou Fichiers).
- Import : remplace tout après confirmation ; vérifie la version et le format avant d'écrire.
- Indicateur « dernière sauvegarde : il y a 3 jours » dans les réglages ; rappel dans la
  notification d'expiration.

### Widget — risque à lever en premier

Un widget est une extension séparée qui a besoin d'un **App Group** pour lire les données de
l'appli. À la connaissance actuelle, les App Groups ne sont pas disponibles avec un Apple ID
gratuit (équipe personnelle). **Dernière étape du plan : un test** (cible widget + App
Group ajoutés au vrai projet, avec ses propres identifiants plutôt qu'une appli de test séparée,
pour ne pas consommer les emplacements limités de l'Apple ID gratuit : 3 applis installées, 10
identifiants d'appli par 7 jours ; aucune autre appli de ce type n'est installée sur l'iPhone). Si ça passe, le widget est fait en V1 (SwiftData dans le
conteneur partagé). Sinon, il est reporté au compte payant, et la base reste dans le conteneur par
défaut ; rien d'autre ne change.

### Verrouillage Face ID

Option dans les réglages, désactivée par défaut ; à l'ouverture et au retour au premier plan, si
activée, `LocalAuthentication` avec repli sur le code de l'iPhone. L'App Intent n'est pas bloquée
par le verrou (elle n'affiche rien).

### Écrans

```
┌──────────────────────────────┐
│ Reste cette semaine          │
│          37 €                │
│ sur 50 € · encore 4 jours    │
│ ▓▓▓▓▓▓░░░░░░░░               │
│ Apple Pay : capté il y a 2 h │
│                              │
│ Aujourd'hui                  │
│  Boulangerie Marie   Snacks    4,00 €│
│  Lidl        Courses  23,10 €│
│ Mardi                        │
│  ● À classer          12,00 €│ ← à vérifier
│                        [ + ] │
└──────────────────────────────┘
```

1. Accueil (ci-dessus) avec la liste de la semaine.
2. Ajout rapide.
3. Détail / modification d'une dépense (montant, catégorie, note, suppression).
4. Réglages : budget hebdomadaire (et date d'effet), Face ID, sauvegarde / restauration,
   expiration, aide Raccourcis.

## Ordre de livraison (*mon choix*)

Le but est d'aider dès décembre : chaque étape s'installe et sert seule.
1. Première installation : compteur de la semaine, budgets datés (50 € puis 100 €), ajout rapide,
   liste, modification, **sauvegarde / restauration JSON** (indispensable avant la première
   expiration).
2. App Intent et aide Raccourcis, catégorisation par les règles, doublons.
3. Expiration : affichage et notification ; Face ID.
4. Test du widget (App Group), puis widget s'il passe.

## Laissé au builder

- Détail visuel (couleurs, icônes de catégories), en restant sobre et lisible.
- Organisation interne des fichiers et des vues.
- Format précis du JSON, tant qu'il est versionné et testé (aller-retour export → import).
- Tests : toute la logique de `BudgetCore` (semaine et fuseau, budgets datés, règles du §9 sur des
  libellés réels des relevés, doublons, JSON, lecture du profil) ; l'UI se vérifie à la main sur
  l'iPhone.
