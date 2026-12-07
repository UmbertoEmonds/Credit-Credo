<p align="center">
  <img src="docs/superpowers/specs/icone/icone-finale.png" width="112" alt="Crédit & Credo icon">
</p>

<h1 align="center">Crédit &amp; Credo</h1>

<p align="center">
  A personal iPhone app for managing money under God's eye.<br>
  Monthly budget split into 4 periods · quick expense entry · daily Gospel · passages on temperance.
</p>

<p align="center">
  <img src="docs/captures/carrousel.gif" width="300" alt="Screens of Crédit & Credo, one after another">
</p>

<p align="center">
  <img src="docs/captures/accueil.png" width="190" alt="Home: what is left until the end of the period">
  <img src="docs/captures/ajout-rapide.png" width="190" alt="Quick entry: amount, category, keypad">
  <img src="docs/captures/bible.png" width="190" alt="Bible: Gospel of the day and La tempérance">
  <img src="docs/captures/reglages.png" width="190" alt="Settings: monthly budget and backup">
</p>

## Features

- **Monthly budget in 4 periods.** Each month is split into 4 periods (31 days: 8, 8, 8, 7). The home screen shows what is left until the end of the current period, coloured green, orange or red.
- **Month detail.** Tap the card to see the 4 periods of the month and this period's spending by category.
- **Quick entry.** Amount keypad, one tap on a category, refunds, optional note. Also reachable from the Home Screen quick action.
- **Gospel of the day.** Read from the [AELF](https://www.aelf.org) API, kept offline once loaded.
- **La tempérance.** 111 Bible passages on money and temperance, one per day.
- **Backup.** Export and import a JSON backup.
- **Liquid Glass** on iOS 27.2 and later. Earlier versions keep the classic look.

## Stack

- SwiftUI, SwiftData, Swift 6 (mode de langage 5), iOS 17 minimum
- `CredoCore`: a local Swift package with the pure logic (periods, budgets, backup, Gospel parsing), tested with Swift Testing
- Project generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from `project.yml`
- No third-party dependency. The only network call is a read-only request to `api.aelf.org`.

## Build

```sh
xcodegen
echo 'DEVELOPMENT_TEAM = YOURTEAMID' > Config/Signature.local.xcconfig   # git-ignored
open CredoCredit.xcodeproj
```

Tests for the logic:

```sh
cd CredoCore && swift test
```

## Privacy

All data stays on the phone (SwiftData). No account, no server, no bank connection.
