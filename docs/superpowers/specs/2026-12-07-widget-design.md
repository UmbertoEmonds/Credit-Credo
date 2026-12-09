# Widget « Reste » : conception (2026-12-07)

Reprend la tâche 11 du plan v1 (`docs/superpowers/plans/2026-12-06-budget-perso-v1.md`), adaptée à Crédit & Credo
(périodes de 4 par mois, CredoCore, verre iOS 27.2). Version visée : **1.1.0**.

## Intention

L'auteur veut voir **ce qu'il lui reste** sans ouvrir l'appli, d'un coup d'œil sur l'écran d'accueil ou l'écran
verrouillé. Sa consigne : appliquer les bonnes pratiques d'Apple et **faire le contraire de ce qui agace** dans les
widgets des applis de budget concurrentes.

Irritants relevés (avis App Store, éditeurs, développeurs) et réponse retenue :

| Irritant | Réponse |
|---|---|
| Chiffre figé : Buddy bloqué sur un montant, Nudget qui ne repasse pas à la semaine suivante, Spending Tracker qui ne change pas de mois, widgets qui ne se mettent à jour qu'à l'ouverture de l'appli | Mise à jour immédiate après chaque écriture ; timeline calculée d'avance pour chaque minuit et chaque début de période |
| Widget et appli en désaccord | Même calcul que l'accueil, même code |
| Montant lisible sur l'écran verrouillé | Montant masqué tant que l'iPhone est verrouillé ; Face ID le révèle |
| Un chiffre sans action | Toucher le widget ouvre directement la feuille « Nouvelle dépense » |

Règles Apple (HIG Widgets) suivies : une seule idée simple liée au rôle principal de l'appli ; information qui change
dans la journée ; ne pas porter le sens par la couleur seule ; texte ≥ 11 pt, polices système ; marges standard ;
toucher = ouvrir l'appli au bon endroit ; aperçu de galerie réaliste ; prise en charge des rendus teinté et clair
(Liquid Glass) et de l'écran toujours allumé.

## Objectifs

1. Widget **petit** (`systemSmall`) sur l'écran d'accueil, et **moyen** (`systemMedium`, ajouté en 1.3.0 à la
   demande de l'auteur) : même contenu à l'horizontale, montant en grand, plus le montant déjà dépensé.
2. Widgets d'écran verrouillé **rectangulaire** (`accessoryRectangular`), **rond** (`accessoryCircular`, ajouté en
   1.2.0 : le rectangulaire n'occupe que la moitié de la zone, l'auteur voulait la remplir) et **en ligne**
   (`accessoryInline`). Le rond affiche un anneau qui se vide et le reste en euros entiers arrondis vers le bas.
3. Chiffres **identiques** à la carte « Reste jusqu'au … » de l'accueil.
4. À jour **sans ouvrir l'appli** : changement de jour, de période et de mois.
5. Mis à jour **tout de suite** après un ajout, une modification, une suppression, un changement de budget ou une
   restauration.
6. Toucher le widget ouvre l'appli sur la feuille « Nouvelle dépense ».

## Non-objectifs

- Évangile ou Tempérance dans ce widget (un second widget pourra venir plus tard).
- Ajouter une dépense **depuis** le widget sans ouvrir l'appli (boutons interactifs).
- Grande taille, Centre de contrôle, Live Activity, Apple Watch.
- Réglage de confidentialité dans le widget (le masquage verrouillé est le seul comportement).

## Anti-objectifs (échec même si « ça marche »)

- **Perte ou disparition de données** lors du déplacement de la base.
- Un widget qui affiche un autre chiffre que l'accueil, ou un chiffre d'hier.
- Un montant lisible sur l'écran verrouillé par quelqu'un d'autre que l'auteur.
- Un changement d'apparence ou de comportement de l'appli elle-même (hors ouverture via le widget).

## Contraintes

- Compte développeur **probablement gratuit** (équipe personnelle). Les sources divergent sur la disponibilité des
  App Groups pour ce type de compte : **seul un essai sur l'iPhone tranche** (étape 0).
- Limites du compte gratuit : 10 identifiants d'appli par 7 jours, 3 applis installées. Le widget ajoute un
  identifiant (`app.credocredit.perso.widget`) et un groupe (`group.app.credocredit.perso`).
- iOS 17 minimum (cible appli actuelle) ; SwiftData ; XcodeGen (`project.yml` source de vérité).
- `DEVELOPMENT_TEAM` jamais committé (voir `Config/Signature.xcconfig`) ; staging explicite ; vérifier
  `grep -c "DEVELOPMENT_TEAM = [A-Z0-9]" CredoCredit.xcodeproj/project.pbxproj` = 0 après xcodegen.
- Montants en centimes `Int`, fuseau Europe/Paris, aucun réseau dans le widget.
- Verre, haptique et ressorts restent dans `App/Vues/Verre.swift` ; le widget n'utilise que le rendu système.
- Dépôt public : aucune donnée réelle dans les aperçus, tests ou docs.

## Approches considérées

- **A. Base SwiftData dans le conteneur du groupe, lue par l'appli et le widget.** *Choisie par l'auteur.* Une seule
  source de vérité ; le widget lit la base et calcule comme l'accueil. Coût : déplacer la base existante au premier
  lancement (passage le plus risqué), et le widget a accès à toute la base.
- **B. Résumé déposé par l'appli dans le groupe** (budgets + dépenses à venir), base inchangée. Aucune migration,
  données minimales côté widget ; coût : deux copies des chiffres. Recommandée par Claude pour le risque, **non
  retenue**.
- **C. Widget sans App Group.** Ne peut afficher aucun chiffre : écartée.

## Conception

### Étape 0 : essai de signature (avant tout le reste)

1. L'auteur **exporte une sauvegarde JSON** depuis Réglages.
2. Ajouter seulement : les entitlements App Group (`group.app.credocredit.perso`) sur l'appli et sur une cible widget
   minimale (un widget statique « Crédit & Credo »), puis installer sur l'iPhone.
   **Dans le même changement, figer l'emplacement actuel de la base** : `ModelConfiguration(groupContainer: .none)`.
   Sans cela, SwiftData (`groupContainer: .automatic` par défaut) ouvrirait dès l'ajout de l'entitlement une base neuve
   dans le groupe, `amorcer()` la remplirait de valeurs par défaut, l'appli paraîtrait vide et la migration ne se
   déclencherait jamais. Aucune version avec entitlement n'a encore été installée (aucun fichier `.entitlements` dans
   le dépôt au 07/12), donc aucune base de groupe n'existe.
3. **Si Xcode refuse** (équipe personnelle sans App Groups) : arrêter, annuler les fichiers, noter dans cette spec
   « widget reporté au compte payant », committer cette note. Fin.
4. Si l'installation passe : continuer. La base n'a pas encore bougé à ce stade.

### Stockage et migration

- `ModelContainer.credoCredit()` ouvre la base dans le conteneur du groupe
  (`ModelConfiguration(groupContainer: .identifier("group.app.credocredit.perso"))`).
- **Migration au lancement**, avant l'amorçage :
  - un marqueur `UserDefaults` de l'appli (`baseDansLeGroupe`) indique que la migration a réussi ; présent → on ouvre
    directement la base du groupe ;
  - condition de migration : marqueur absent, base du groupe **sans aucune catégorie**, et ancienne base (emplacement
    par défaut, ouverte avec `groupContainer: .none`) **non vide** ;
  - copie par le chemin déjà testé de la sauvegarde : lecture de l'ancienne base → `Sauvegarde` (comme `exporter()`)
    → insertion dans la nouvelle (comme `remplacerTout`) ;
  - vérification : mêmes nombres de dépenses, catégories, règles et budgets dans la nouvelle base ;
  - l'ancienne base **n'est jamais supprimée ni modifiée** (filet de sécurité) ;
  - **en cas d'échec ou d'écart** : la nouvelle base est vidée, marqueur non posé, l'appli continue sur l'**ancienne**
    base (aucune perte, widget sans données), nouvel essai au lancement suivant ;
  - succès vérifié → marqueur posé ; l'appli n'ouvre plus jamais l'ancienne base.
- Sans ancienne base (installation neuve) : amorçage normal dans le groupe, marqueur posé.
- **Base du groupe illisible après une migration réussie** (marqueur présent) : *décision de Claude* — pas de repli sur
  l'ancienne base, périmée (ce qui y serait saisi serait perdu en silence) ; on garde le comportement actuel en cas de
  base illisible (`fatalError` à l'ouverture) : l'appli ne s'ouvre pas, mais rien n'est perdu.

### Calcul partagé

- Le widget compile `App/Modeles.swift` et le code de lecture de `Depot` nécessaire à `etatPeriode` (dépenses,
  catégories qui comptent, budgets), **sans réécrire le calcul**. L'appli et le widget appellent la même fonction.
- Le widget ouvre la base **en lecture** ; il n'écrit jamais.

### Mises à jour

- **Après chaque enregistrement réussi** dans `Depot` (ajout, modification, suppression, budgets, restauration,
  amorçage) : `WidgetCenter.shared.reloadAllTimelines()`.
- **Timeline** : une entrée maintenant, puis une à **chaque minuit (Paris)** sur un horizon couvrant au moins la fin de
  la période en cours et le début de la suivante (≈ 8 jours), politique `.atEnd`. Les dates des entrées sont calculées
  par une fonction pure dans CredoCore, **testée** (changement d'heure, fin de mois, fin de période).
- Chaque entrée porte l'état calculé pour sa date (reste, budget, jours restants) : à minuit, « encore N j » diminue ;
  au début d'une période, le reste repart du budget de la nouvelle période (dépenses futures déjà saisies comprises).

### Contenu

```
Petit (écran d'accueil)      Rectangulaire (verrouillé)   En ligne (verrouillé)
┌──────────────┐             ┌─────────────────────┐      37,50 € · 4 j
│ Reste        │             │ Reste · 37,50 €     │
│ 37,50 €      │             │ ▓▓▓▓▓▓░░░           │
│ ▓▓▓▓▓▓░░░    │             │ encore 4 j          │
│ sur 50 €     │             └─────────────────────┘
│ encore 4 j   │
└──────────────┘
```

- Mêmes textes et mêmes règles que l'accueil : `Montant.format`, couleur via `niveauReste` (même seuil que
  l'accueil), « encore N jour(s) ».
- **Dépassement** : montant négatif en rouge **et** mot « dépassé » (le sens ne repose pas sur la couleur, qui
  disparaît en rendu teinté ou clair).
- Rendus teinté et clair : le montant est le contenu accentué (`widgetAccentable`), le reste en primaire/secondaire.
- Fond du petit widget : celui du système (`containerBackground`), retirable en StandBy.

### Confidentialité

- Montant et barre marqués **`privacySensitive`** sur les trois formats (petit widget compris, pour StandBy) :
  masqués tant que l'iPhone est verrouillé (Face ID les révèle, comme le contenu des notifications). « Reste » et
  « encore N j » restent visibles.
- Sur le widget en ligne (au-dessus de l'horloge), toute la ligne est masquée tant que l'iPhone est verrouillé,
  car le système l'affiche comme un seul texte.
- L'écran d'accueil affiche le montant (comportement système : il n'est visible qu'iPhone déverrouillé).

### Toucher

- `widgetURL(credocredit://ajouter)` sur les trois formats. L'appli déclare le schéma `credocredit` et ouvre la
  feuille d'ajout par le même chemin que l'action rapide de l'icône (`ActionRapide.ajoutDemande`).

### Cas limites

- Base illisible, migration en échec ou aucun budget : le widget affiche « Ouvre Crédit & Credo » (pas de chiffre
  inventé, pas de placeholder trompeur).
- Aperçu de galerie et placeholder : données fictives réalistes (37,50 € sur 50 €, 4 jours).
- Dépenses en devise étrangère : exclues du reste, comme à l'accueil ; pas d'avertissement dans le widget.

### Vérification sur l'iPhone (par l'auteur)

1. Sauvegarde exportée **avant** d'installer la version migrée.
2. Après installation : toutes les dépenses, budgets et catégories sont toujours là.
3. Ajouter les trois widgets ; le chiffre égale celui de l'accueil.
4. Ajouter une dépense : le widget change tout de suite.
5. Verrouiller : le montant est masqué ; le regarder (Face ID) : il apparaît.
6. Toucher le widget : la feuille « Nouvelle dépense » s'ouvre.
7. Le lendemain, sans ouvrir l'appli : « encore N j » a diminué.

## Laissé au builder

- Organisation des fichiers de la cible widget et noms internes.
- Style exact de la barre (ProgressView ou Gauge), tailles de police dans le respect du minimum de 11 pt.
- Horizon exact de la timeline (au moins la période suivante).
- Façon de partager le code de lecture entre appli et widget (fichiers compilés dans les deux cibles, ou extraction
  d'un petit type de lecture), tant que le calcul n'est pas dupliqué.
