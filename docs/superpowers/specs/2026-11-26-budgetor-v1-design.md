# Potch v1 — conception

*Nom retenu : **Potch** (affiché sur les stores « Potch – Budget de la semaine »). « Budgetor » reste
le nom du dossier de travail. Étude de marché : `reports/Étude marché applis budget.md`.*

Date : 2026-11-26
Statut : en réserve — reprise quand le compte Apple Developer sera payé (voir 2026-12-06-budget-perso-v1-design.md)

## Intention

Une appli de budget volontairement simple, publiée sur l'App Store et le Google Play Store, qui
répond à une seule question à tout moment : **combien il me reste à dépenser cette semaine**.

Elle naît d'un cas réel (voir `contexte-appli-budget.md` fourni par l'auteur) : des dépenses variables difficiles à suivre. Le trou ne vient pas des
grosses dépenses mais d'une multitude de petites dépenses du quotidien qu'on ne voit pas passer
(snacks, livraisons, VTC, bars). Un tableur suit bien les charges
fixes, mais il n'aide pas à tenir les dépenses variables au jour le jour.

**« Ça marche » =** l'utilisateur sait à tout moment ce qu'il lui reste cette semaine, voit où part
l'argent par catégorie, et tient son budget.

La clé du produit : **les dépenses arrivent toutes seules**, au moment du paiement. Une appli de
budget où il faut tout taper finit abandonnée, et ce sont justement les petites dépenses qu'on
oublie de saisir.

## Objectifs

1. Compteur « reste cette semaine » visible en un coup d'œil (écran principal et widget).
2. Capture automatique des paiements carte, sans saisie :
   - iPhone : automatisation Raccourcis déclenchée par Apple Pay ;
   - Android : lecture des notifications de paiement.
3. Saisie manuelle en deux gestes, en secours.
4. Catégorisation automatique par commerçant, corrigeable, et qui apprend des corrections.
5. Vue par catégorie : réel vs objectif, avec alerte à l'approche de la limite.
6. Mise en évidence des petites dépenses répétées (« Boulangerie Marie : 7 passages cette semaine »).
7. Bilan hebdomadaire : dépassement ou reste, et ce qu'on en fait.

## Non-objectifs (v1)

- Connexion bancaire (DSP2 / agrégateur). Prévue plus tard, éventuellement en option payante ; le
  modèle de données l'anticipe (voir « Source d'une dépense »).
- Charges fixes, prélèvements, loyer, revenus, échéancier des crédits, projection sur plusieurs mois.
- Import de relevés PDF ou CSV.
- Comptes utilisateur, serveur, synchronisation entre appareils.
- Montres (Apple Watch, Wear OS), même si Pack montre le chemin.
- Multi-devises au-delà du simple marquage (voir « Devises »).
- Budget partagé à plusieurs.

## Anti-objectifs

Ce qui ferait échouer l'appli même si elle fonctionne techniquement :

- **Un compteur faux.** Doublons, paiements manqués sans qu'on le sache, remboursements comptés
  comme dépenses : si l'utilisateur ne fait plus confiance au chiffre, l'appli ne sert plus à rien.
  Toute capture incertaine doit être visible et corrigeable, jamais silencieuse.
- **Une appli de comptabilité.** Pas de dizaines d'écrans ni de réglages. Le compteur d'abord, le
  reste en un tap.
- **De la culpabilisation.** Le ton est factuel et bienveillant (« 23 € pour finir la semaine »),
  pas moralisateur.
- **Des données qui partent.** Rien ne quitte le téléphone en v1 ; c'est aussi un argument de vente
  et un point d'appui face aux revues des stores.
- **Une mise en place décourageante.** L'automatisation iPhone demande quelques étapes dans
  Raccourcis : si l'onboarding les rate, la promesse centrale tombe.

## Contraintes

- **Pile technique imposée : Kotlin Multiplatform**, reprise de `~/AndroidStudioProjects/pack` :
  mêmes versions (`gradle/libs.versions.toml`), Compose Multiplatform pour toute l'UI, SQLDelight en
  local, `expect/actual` pour le spécifique plateforme, hôte iOS SwiftUI minimal généré par XcodeGen
  (`iosApp/project.yml`), tests communs exécutés sur JVM et macOS.
- Publication sur les deux stores : conformité aux règles Apple et Google sur la confidentialité
  (déclarations de données, justification de l'accès aux notifications sur Android).
- iPhone : l'automatisation « Transaction » de Raccourcis existe à partir d'iOS 17 et ne voit que
  les paiements Apple Pay. iOS ne permet pas à une appli de créer elle-même cette automatisation :
  l'utilisateur doit la créer, guidé par l'appli. Limites connues (étude de marché) : pas de
  déclenchement pour les paiements en ligne ni, selon les sources, depuis la Watch ; retards
  possibles (notification Wallet jusqu'à plusieurs heures en retard) ; déclenchement même sur
  paiement refusé ; échecs silencieux (mode économie d'énergie, « Demander avant d'exécuter »,
  migration de téléphone).
- Android : aucune API officielle de paiement ; seule la lecture des notifications
  (`NotificationListenerService`) permet la capture automatique. Les formats de notification
  varient selon l'appli et peuvent changer sans prévenir.
- Développé par une seule personne, en parallèle d'autres applis : la simplicité de maintenance
  prime.

## Approches envisagées

| Approche | Avantages | Inconvénients | Retenue ? |
|---|---|---|---|
| **A. KMP + Compose Multiplatform pour toute l'UI**, comme Pack. Seuls les capteurs (action Raccourcis iOS, écoute des notifications Android) et les widgets sont natifs. | Un seul jeu d'écrans ; chemin déjà maîtrisé ; tests communs. | Rendu un peu moins « natif iPhone ». | **Oui** — choisie par l'auteur. |
| B. KMP pour la logique, UI native par plateforme (SwiftUI / Jetpack Compose). | Finition iPhone supérieure. | Tous les écrans faits deux fois : trop cher pour un projet mené en parallèle. | Non |
| C. Flutter / React Native. | — | Abandonne KMP et l'acquis de Pack sans bénéfice. | Écartée d'emblée |

Concernant la capture, trois pistes ont été comparées : déclencheur Apple Pay / notifications
(retenu), saisie manuelle seule (retenue en secours), connexion bancaire (reportée : serveur
obligatoire, coût par utilisateur, données qui quittent le téléphone, pas temps réel, reconnexion
tous les 180 jours, revue des stores plus lourde).

## Ce qui a été décidé

- iPhone et Android, publication sur les deux stores, pour le grand public.
- Kotlin Multiplatform, approche A.
- Pas de connexion bancaire en v1.
- Budget hebdomadaire au centre ; budget mensuel en complément (voir ci-dessous).
- Modèle économique : **achat unique à vie** (pas d'abonnement), via les stores uniquement.
- Nom : Potch. Dépôt de marque INPI (classes 9, 36, 42) à faire par l'auteur avant la sortie.

## Positionnement (issu de l'étude de marché)

Aucune appli trouvée ne combine compteur hebdomadaire en écran principal, capture automatique sans
banque, iOS + Android et français. Concurrent le plus proche : Cashew (suivi général, capture
Raccourcis + notifications, 22,99 € à vie). Les agrégateurs (Bankin', Linxo) raisonnent au mois.
Les avis négatifs du marché portent d'abord sur la facturation (~46 %), le support (~31 %) et la
synchronisation bancaire (~29 %) : Potch y répond par un prix unique honnête, un support humain,
et l'absence de connexion bancaire.

## Modèle économique

- Cœur **gratuit pour toujours** : compteur, capture automatique, saisie manuelle, catégories par
  défaut, bilan, alertes.
- **Achat unique « Potch+ »** (prix indicatif 15–25 €, à fixer) pour des extras de confort. Contenu
  exact laissé à décider avant la sortie ; candidats : widgets avancés, catégories et règles
  personnalisées illimitées, statistiques sur plusieurs mois, thèmes / icônes.
- **Jamais payant** : l'historique, l'export, la sauvegarde et la restauration (la sécurité des
  données n'est pas une option).
- Achats intégrés natifs (StoreKit 2 / Google Play Billing) derrière une interface commune
  `expect/actual` ; restauration des achats sur un nouvel appareil.
- Pas de publicité, pas d'essai qui se convertit en paiement.

## Conception

### Modèle

**Réglages de budget**
- Budget hebdomadaire (ex. 100 €) — le chiffre central.
- Budget mensuel des dépenses variables (ex. 400 €), facultatif.
- Jour de début de semaine : lundi par défaut, modifiable.
- *Mon choix :* les deux budgets sont indépendants et chaque dépense diminue les deux. Le mensuel
  sert de garde-fou (« ce mois-ci : 312 / 400 € ») ; il ne pilote pas l'hebdo. Le mois est le mois
  calendaire ; les reports hebdomadaires ne le touchent pas.
- Devise du budget : choisie à l'onboarding (€ par défaut), une seule pour toute l'appli.
- Première semaine partielle (*mon choix*) : si l'utilisateur démarre en cours de semaine, le budget
  de cette semaine est proratisé au nombre de jours restants.

**Catégorie** : nom, icône, couleur, objectif mensuel facultatif. Jeu par défaut, inspiré du cas
réel et générique : Courses, Snacks & café, Restos & bars, Livraison, Transport ponctuel / VTC,
Shopping & loisirs, Santé, Espèces, Autre. L'utilisateur peut en ajouter, renommer, supprimer
(les dépenses passent alors en « Autre »).

**Dépense**
- `id`, `montant` (centimes, entier), `devise`, `commerçant` (libellé brut), `commerçantNormalisé`,
  `catégorie`, `horodatage`, `source`, `état`, `idExterne` facultatif, `note` facultative.
- Les remboursements sont des dépenses de montant négatif (saisie manuelle avec un interrupteur
  « remboursement »).

**Source d'une dépense** (énumération, extensible) : `APPLE_PAY_RACCOURCI`, `NOTIFICATION`,
`MANUELLE`, et plus tard `BANQUE`. Chaque source peut fournir un `idExterne` pour la déduplication.
C'est le point d'extension prévu pour la connexion bancaire.

**État** : `CONFIRMÉE` ou `À_VÉRIFIER`. Les captures dont l'analyse est incertaine (montant ou
commerçant douteux, doublon possible) arrivent en `À_VÉRIFIER` : elles comptent dans le budget
(mieux vaut sous-estimer le reste que le surestimer) mais sont signalées par un badge.

**Règle de catégorisation** : motif (texte contenu, insensible à la casse et aux accents) →
catégorie. Jeu de règles par défaut livré avec l'appli (enseignes françaises courantes : AUCHAN,
CARREFOUR, LIDL → Courses ; DELIVEROO, UBER EATS → Livraison ; UBER TRIP, HEETCH, LIME → Transport ;
etc.). Quand l'utilisateur recatégorise une dépense, l'appli propose « Toujours classer
<commerçant> en <catégorie> ? » et crée une règle personnelle, prioritaire sur les règles par défaut.

### Calculs (code commun, entièrement testé)

- Reste de la semaine = budget hebdo + report éventuel − somme des dépenses de la semaine.
- Reste du mois = budget mensuel − somme des dépenses du mois.
- Par catégorie : dépensé ce mois vs objectif ; seuils d'alerte à 80 % et 100 %.
- Petites dépenses répétées : par commerçant normalisé, nombre de passages et total sur la semaine.
  Mis en avant quand un commerçant dépasse 3 passages par semaine avec un ticket moyen inférieur à
  10 € (*mon choix*, seuils en constantes).
- Les dépenses dans une autre devise que celle du budget sont comptées à leur montant brut et
  marquées `À_VÉRIFIER` avec un message invitant à corriger le montant (pas de conversion en v1).

### Bilan hebdomadaire

Le dimanche soir (veille du début de semaine), une notification propose le bilan. L'écran
montre : total de la semaine, par catégorie, le commerçant le plus fréquent, puis :
- dépassement → *mon choix :* reporté sur la semaine suivante par défaut (« la semaine prochaine
  démarre à 85 € »), avec possibilité de l'effacer. Le report est automatique même si le bilan
  n'est pas ouvert. Il vaut le résultat net de la semaine écoulée (report compris), donc il se cumule
  naturellement si l'on dépasse plusieurs semaines de suite, et une semaine peut démarrer sous zéro :
  le compteur reste honnête. Le report de chaque semaine est stocké (une ligne par semaine clôturée)
  pour que l'historique ne change pas si l'on modifie le budget plus tard ;
- reste → affiché comme « mis de côté » et cumulé dans un compteur « mis de côté depuis le
  début ». L'appli ne déplace pas d'argent : c'est à l'utilisateur de le virer sur son épargne.

### Capture iPhone

- L'hôte iOS expose une **App Intent** « Ajouter une dépense » (Swift) avec les paramètres montant
  (devise incluse), commerçant et nom de carte. Elle s'exécute sans ouvrir l'appli et écrit via le
  code Kotlin partagé.
- L'utilisateur crée l'automatisation Raccourcis : « Transaction → quand j'utilise <carte> →
  Ajouter une dépense (Budgetor) », en réglant l'exécution immédiate. L'onboarding guide pas à pas,
  avec des captures d'écran, et propose un raccourci prêt à l'emploi si c'est faisable.
- La base SQLite vit dans le **conteneur App Group** partagé, pour que l'App Intent, l'appli et le
  widget lisent la même base.
- Un écran « La capture fonctionne-t-elle ? » affiche la date de la dernière dépense capturée
  automatiquement, pour détecter une automatisation cassée ou désactivée.
- L'onboarding se termine par un **paiement test** (n'importe quel petit achat Apple Pay) qui
  confirme que l'automatisation marche ; après chaque mise à jour majeure d'iOS, l'appli invite à
  revérifier.
- *Mon choix, hors v1 :* iOS 27 ajoute un déclencheur Raccourcis « Notification » qui permettrait
  de lire aussi les notifications des applis bancaires sur iPhone (achats en ligne, carte physique)
  en réutilisant les analyseurs Android. Encore jeune et instable selon les retours : prévu pour une
  version suivante, l'architecture (analyseurs dans le code commun) le permet sans refonte.

### Capture Android

- Un `NotificationListenerService` dans l'hôte Android, activé par l'utilisateur après un écran
  d'explication clair (exigé par Google Play).
- L'utilisateur choisit les applis à écouter : Google Wallet est proposé par défaut, plus une
  liste d'applis bancaires françaises courantes détectées sur le téléphone.
- Un analyseur par appli connue (Google Wallet en priorité), dans le code commun et testé sur des
  exemples réels de notifications.
- Appareil de test : un Fairphone 4 de l'auteur. Une version de debug enregistre les notifications
  reçues (applis choisies uniquement, sur l'appareil) pour constituer les jeux d'exemples des tests ;
  cette fonction n'existe pas dans la version publiée.
- *Mon choix :* une notification d'une appli choisie qui contient un montant en devise mais
  qu'aucun analyseur ne reconnaît est ajoutée en `À_VÉRIFIER` (montant extrait, commerçant
  « inconnu », nom de l'appli source), pour qu'un changement de format ne fasse jamais disparaître
  des paiements en silence. Les notifications sans montant sont ignorées.
- Seules les notifications des applis choisies sont lues ; le texte brut n'est jamais stocké, seuls
  les champs extraits.
- Comme sur iPhone, l'écran « La capture fonctionne-t-elle ? » montre la dernière capture
  automatique, et signale une hausse de captures non reconnues.
- Robustesse du service d'écoute (étude de marché : les politiques de batterie des constructeurs
  le tuent, une mise à jour de l'appli peut le détacher) : à chaque ouverture, l'appli vérifie que
  l'accès est actif et demande la reconnexion (`requestRebind`) si besoin ; l'onboarding guide vers
  l'exemption d'optimisation de batterie, avec des instructions par constructeur (Samsung, Xiaomi,
  Fairphone…).
- Les notifications de **paiement refusé** sont reconnues et ne créent pas de dépense.
- Les règles d'analyse sont mises à jour avec les versions de l'appli (pas de téléchargement de
  règles à distance en v1, pour rester sans réseau).

### Déduplication

Une même dépense peut arriver deux fois (Google Wallet et l'appli bancaire, ou une capture puis une
saisie manuelle). Règle : même montant à ±10 minutes d'une dépense existante, d'une autre source
(ou même montant et même commerçant à ±3 heures, pour les notifications en retard) → la seconde est
marquée `À_VÉRIFIER` « doublon possible » avec une action « fusionner ».

### Alerte de capture silencieuse

Si aucune dépense automatique n'est arrivée depuis 3 jours alors que la capture est activée, une
notification douce propose de vérifier (« Rien capté depuis jeudi — tout va bien ? ») avec un lien
vers l'écran d'état. Une seule relance, pas de harcèlement.
Même `idExterne` → ignorée.

### Version minimale d'iOS

iOS 17 (exigé par l'automatisation « Transaction »), contre iOS 16 dans Pack.

### Écrans

```
┌──────────────────────────────┐
│  Cette semaine               │
│        37 €                  │  ← reste, gros, couleur selon l'état
│  sur 100 €  ·  4 jours       │
│  ▓▓▓▓▓▓▓▓▓▓░░░░░░            │
│  Ce mois : 312 / 400 €       │
│                              │
│  ⚠ Boulangerie Marie · 7× · 28 €     │  ← petites dépenses répétées
│                              │
│  Aujourd'hui                 │
│   Boulangerie Marie      Snacks  4 € │
│   Lidl          Courses 23 € │
│  Hier                        │
│   Uber Trip  ●   Transp. 12 €│  ← ● = à vérifier
│                         [ + ]│  ← saisie manuelle
└──────────────────────────────┘
```

1. **Accueil** (ci-dessus).
2. **Saisie manuelle** : pavé numérique, puis catégorie en un tap ; commerçant facultatif.
3. **Détail d'une dépense** : modifier, recatégoriser (avec proposition de règle), supprimer,
   fusionner un doublon.
4. **Catégories** : barres réel / objectif du mois.
5. **Bilan de la semaine**.
6. **Réglages** : budgets, début de semaine, catégories et règles, sources de capture, état de la
   capture, export CSV.
7. **Onboarding** : budget hebdo → budget mensuel (facultatif) → mise en place de la capture
   (iPhone : Raccourcis ; Android : accès aux notifications) → test avec une première dépense.

### Widgets

Widget d'écran d'accueil « reste cette semaine » : WidgetKit (SwiftUI) sur iPhone, Glance sur
Android. Natifs, lisant la même base. Rafraîchis après chaque dépense ajoutée.

### Notifications de l'appli

- Seuils hebdo : 80 % et 100 % du budget atteints.
- Catégorie qui atteint 80 % de son objectif mensuel.
- Bilan du dimanche.
- Tout désactivable dans les réglages.

### Données et confidentialité

- Tout en local (SQLDelight, comme Pack). Aucun réseau en v1 (hors achats intégrés gérés par les
  stores).
- Export CSV de toutes les dépenses, et **export / import complet** (fichier JSON restaurable :
  réglages, catégories, règles, dépenses, reports) pour changer de téléphone ou d'OS.
- Sauvegarde système (iCloud / sauvegarde Android) activée, plus un indicateur « dernier export »
  dans les réglages et un rappel mensuel discret à exporter.
- Copie automatique de la base avant chaque migration de schéma, restaurée si la migration échoue.
- Bouton « Tout effacer » dans les réglages.
- Support : une adresse e-mail humaine ; un bouton « Contacter le support » joint, avec accord
  explicite, un journal technique anonymisé (versions, état de la capture, erreurs d'analyse, sans
  montants ni commerçants).
- Déclarations des stores : aucune donnée collectée.

### Langue

Français en v1, textes externalisés (ressources Compose) pour permettre une traduction ensuite.

## Laissé au builder

- Découpage exact des modules et des paquets, en s'inspirant de Pack.
- Design visuel détaillé (Material 3 comme Pack), icônes, couleurs des catégories, identité Potch.
- Contenu exact du jeu de règles par défaut, à partir de la liste du fichier de contexte, débarrassé
  des libellés personnels (loyer, noms de personnes).
- Mécanisme de rafraîchissement des widgets.
- Stratégie de tests, sur le modèle de Pack : toute la logique de calcul, de catégorisation,
  d'analyse des notifications et de déduplication en `commonTest`, exécutée sur JVM et macOS.
