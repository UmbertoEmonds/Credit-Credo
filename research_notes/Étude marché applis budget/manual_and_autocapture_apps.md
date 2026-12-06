# Manual-entry, envelope, "safe to spend" and bank-free auto-capture budgeting apps (state as of Nov 2026)

Method note: about 16 searches and fetches. App Store FR listings were fetched directly for Cashew, Pennies, Pilote Budget and Weekly Budget. Most auto-capture claims come from vendor pages and are flagged as such. Many apps in the brief (Buddy, Monefy, Toshl, 1Money, Money Lover, Fudget, Dime, Copilot, MoneyWiz, Timelines, Walnut/Axio, Fino, Budget Pro, Spending Tracker) could not be verified within the tool budget. See the Gaps sections.

## Q1: Which apps already capture spending automatically without a bank connection (Apple Pay Shortcuts "Transaction" automation, iOS 27 notification trigger, Android notification/SMS parsing)? How well does it work?

### Takeaway
Bank-free auto-capture is now common.
- **iOS:** most apps use the Shortcuts "Transaction" automation, which fires on in-store Apple Pay taps. Apps include Cashew, Wallet by BudgetBakers, MoneyCoach, WalletPal, Budget Flow, Finny, MoneyLog, Moneko, PayShare and TravelSpend.
- **Android:** Cashew, Bluecoins, Wallet (Google Wallet notifications only) and several small new apps read bank notifications or SMS.
- **iOS 27 (2026):** adds a Shortcuts "Notification" trigger, which opens bank-app notification parsing on iOS too.

Reliability is the weak point on both platforms. On iOS, triggers are missed or time out. On Android, listeners silently unbind after app updates and banks change message formats.

### Cited Findings
**iOS mechanism and limits**
- Wallet by BudgetBakers: the integration runs through the Shortcuts app on iOS 17+. It covers only in-store iPhone payments; online purchases and Apple Watch or Mac payments don't trigger it. BudgetBakers calls this an Apple limitation. The page is more than a year old. — [BudgetBakers support (search snippet; page returned 403 on fetch)](https://support.budgetbakers.com/hc/en-us/articles/29100343309586-Apple-Pay-Integration)
- MoneyCoach "Apple Pay Import" works as follows:
  - Setup: a Transaction trigger set to "Run Immediately" calls the action "Import transaction from Wallet app". It passes card, merchant, amount and name, and needs no bank login.
  - Not captured: online or in-app Apple Pay, cash and card swipes.
  - Account matching: the MoneyCoach account name must match the Wallet card name.
  - Other platforms: the trigger doesn't run on macOS, and Watch taps "may not trigger reliably".
  - Data quality: categories are often wrong because the Name field holds a generic merchant label, and amount parsing depends on the device's Region setting.
  - [MoneyCoach Apple Pay Import](https://moneycoach.ai/apple-pay-import); [MoneyCoach no-bank page](https://moneycoach.ai/budgeting-app-without-bank-linking)
- Cashew FAQ "Automation" section lists:
  - iOS Shortcuts: "Add transactions automatically when using Apple Pay".
  - Notification (and SMS) scanning (Android, iOS): "Add a transaction from another app's notification / SMS message".
  - Broadcast Receiver (Android, adds in the background).
  - App Links (Android, iOS, Web).
  - Gemini or Apple Intelligence AI entry.
  - [Cashew FAQ](https://cashewapp.web.app/faq.html)
- Cashew app-link endpoint `/addTransaction` on the cashewapp.web.app domain adds a transaction without a UI prompt. The `cashew://` custom scheme was removed in v5.3.4. — [Cashew GitHub](https://www.Github.com/Droyder7/Cashew); [release 5.3.4](https://newreleases.io/project/github/jameskokoska/Cashew/release/5.3.4%2B396)
- WalletPal (iOS only, no bank linking) maps transaction name, amount and card into its "Add new transaction" action. It also has budgets, bills and subscription tracking, and overspending alerts. — [WalletPal](https://walletpalapp.github.io/); [WalletPal Apple Pay guide](https://walletpalapp.github.io/apple-pay-expense-tracker-shortcuts.html)
- Budget Flow has a Shortcuts action for Apple Pay transactions. An open feature-board bug: foreign-currency amounts are parsed in the app's default currency. — [Budget Flow featurebase](https://budgetflow.featurebase.app/p/respect-transaction-currency-in-shortcuts-action)
- Budget Flow tutorial thread on r/shortcuts (2023, older): commenters said the trigger only worked for in-store taps, not online Apple Pay. — [r/shortcuts 2023 (redlib mirror)](https://redlib.hbubli.cc/r/shortcuts/comments/17dqih9/tutorial_how_to_automatically_add_apple_pay)
- Finny offers "Tap to Track" Apple Pay auto-logging. It is free to download with a low-cost Pro tier; no price given. — [Finny blog](https://getfinny.app/blog/apple-shortcuts-expense-tracking-automations-2026)
- MoneyLog claims to work with Shortcut Automation and to sync from emails, SMS and tap-to-pay. — [App Store](https://apps.apple.com/app/id6753298831)
- Moneko supports the Wallet transaction Shortcut, plus iOS 27 notification-based capture from chosen apps. — [Moneko](https://moneko.io/apple-wallet-budgeting-app)
- PayShare's listing admits that "in rare cases Apple's automation may fail" and the user must add the transaction manually. — [App Store](https://apps.apple.com/app/id6757592649)
- TravelSpend's help page says the automation fails if mobile data is disabled for the Wallet app. In their tests it did work on Apple Watch, which contradicts MoneyCoach and BudgetBakers. — [TravelSpend help](https://help.travel-spend.com/shortcuts--automation/ignQHsp85RQDsig2QwVcdX/fix-problems-with-the-apple-pay-automation/4nyjF9naMFGzU8JbVuWDsc)
- YNAB publishes Apple Shortcuts content. It is bank-sync-first, and its Shortcuts post isn't confirmed as Transaction-trigger capture. — [YNAB blog](https://www.ynab.com/blog/apple-shortcuts-your-plan-delivered)

**Reliability of the iOS Transaction trigger**
- Apple Developer Forums report several problems:
  - The trigger often times out.
  - The same card works at some merchants and not others.
  - Behaviour depends on the card issuer.
  - App Intents runs triggered by Transaction are "flaky occasionally".
  - [thread 765516](https://developer.apple.com/forums/thread/765516); [thread 773745](https://developer.apple.com/forums/thread/773745); [thread 797233](https://developer.apple.com/forums/thread/797233)
- An Apple Community post says that selecting a specific category filter (e.g. "food & drinks") stops the automation from firing at all. — [search summary of Apple Community threads](https://discussions.apple.com/thread/255590342)
- A vendor blog argues the automation can only fire if the terminal sends the record to Apple Pay's backend and the tap appears in the Wallet transaction list. — [Finny blog: why automations are flaky](https://getfinny.app/blog/ios-shortcuts-automations-flaky-fix)
- Before iOS 27, a shared Shortcut couldn't carry its automation with it, so every user had to build the automation by hand. An open-source project also notes the trigger is sometimes late or skips payments. — [GitHub kylecohead/budget-app](https://github.com/kylecohead/budget-app); [GitHub schhadi PR](https://github.com/schhadi/budget-comp/pull/3)

**iOS 27 Notification trigger (new in 2026)**
- iOS 27 Shortcuts adds a trigger that runs when a chosen app delivers a notification. It can filter on title, subtitle or body, and the content becomes Shortcut Input. — [MacStories iOS 27 review](https://www.macstories.net/stories/ios-and-ipados-27-review/13/); [MacRumors guide](https://www.macrumors.com/guide/ios-27-shortcuts/); [Apple "New in iOS 27"](https://support.apple.com/en-ae/149045)
- WalletPal publishes a guide that maps Apple Wallet notification title and body into its "Add new transaction" action. — [WalletPal notification trigger guide](https://walletpalapp.github.io/apple-shortcuts-notification-trigger.html)
- Reliability: in Beta 1, title and message filtering was broken. On iOS 27.0.1 a developer reports the trigger doesn't fire for every notification and skips runs silently. — [Apple Dev Forums 852334](https://developer.apple.com/forums/thread/852334); [MacStories Deflector](https://www.macstories.net/ios/deflector-turns-ios-27-notification-triggers-into-a-shortcut-launcher/)

**Android notification and SMS capture**
- Bluecoins reads bank push notifications and bank SMS through Android's notification listener. You set a default account and category per source app. The app shows a "possible transaction detected" notification that the user confirms or edits. — [Bluecoins guide](https://bluecoinsapp.com/banking-notification-support-v8); [Bluecoins bank notifications (old page)](https://www.bluecoinsapp.com/bank-notifications/)
- Wallet by BudgetBakers "Google Pay Sync" needs notification access. It records only notifications sent by the Google Wallet app, not general bank apps. — [BudgetBakers Google Pay Integration](https://support.budgetbakers.com/hc/en-us/articles/27454807191058-Google-Pay-Integration)
- Cashew: notification and SMS scanning plus a broadcast receiver (see FAQ above). — [Cashew FAQ](https://cashewapp.web.app/faq.html)
- New, small Android apps (2025–26):
  - Bucktrack: reads card payment notifications. Auto-tracking is free; premium adds analytics, budgets and export. — [Play](https://play.google.com/store/apps/details?id=com.bucktrack.app); [Product Hunt](https://www.producthunt.com/products/bucktrack-automatic-expense-tracking)
  - Exp Tracker: reads SMS and email only from trusted senders, with file backup. — [Play](https://play.google.com/store/apps/details?id=com.ak.exptracker)
  - Money Adjust: converts notifications into transactions for review, on device. — [Product Hunt](https://www.producthunt.com/products/money-adjust)
  - Trakio: SMS and notifications. — [Product Hunt](https://www.producthunt.com/p/trakio-2/trakio-3)
  - FinanceKeeper (India, SMS). — [Product Hunt](https://www.producthunt.com/products/finance-keeper)
- Developer warning from Masareef: an app update silently unbinds the Android NotificationListener, so "every user who updates silently stops capturing". — [Indie Hackers Masareef](https://www.indiehackers.com/product/masareef)
- Money Manager (Realbyte): no source found for a notification or SMS auto-detect feature. — [expensorr comparison (bank sync "not stated")](https://expensorr.com/compare/best-offline-expense-tracker-apps)

### Inferences
- Bank-free auto-capture exists but is fragmented:
  - Only Cashew documents both an iOS Apple Pay Shortcut and Android notification/SMS parsing in one cross-platform app.
  - Bluecoins is Android-centric.
  - Wallet's Android capture covers Google Wallet only.
- The iOS Transaction trigger misses online Apple Pay, Watch/Mac (sources disagree on Watch) and some terminals or issuers. Users still need a fast manual-entry path and a "missed?" reconciliation flow.
- The iOS 27 Notification trigger makes bank-app notification parsing possible on iOS too (e.g. French bank apps' push alerts). It would be a strong cross-platform symmetry with Android notification listeners. It is very new and has reported reliability bugs.
- Setup friction is high: building the automation by hand, matching account names, setting "Run Immediately". Guided onboarding is a differentiator.

### Gaps
- No direct Reddit sentiment (r/ynab, r/iOSapps, r/vosfinances) was retrieved for Cashew's Android notification scanning accuracy, or for French banks' notification formats (BNP, Crédit Agricole, Boursorama, Revolut, Lydia).
- Unverified, no sources fetched: Apple Pay or Shortcuts capture in Spendee, Dime, Copilot, MoneyWiz, Pigment, TallyCash, Timelines and Money Lover; notification capture in Walnut, Axio, Fino, Money Lover and 1Money.
- Not confirmed whether iOS 27 lets a shared Shortcut include its automation (one source implies the pre-iOS 27 limitation ended).

## Q2: Which apps center on a weekly budget / daily allowance / "left to spend" number?

### Takeaway
"Safe to spend" apps are mostly small iOS-only indies: Pennies, Pilote Budget (FR), Weekly Budget, Today's Budget, Tracky, Plan & Multiply and Fudget 2. Cashew supports weekly budget periods but is a general tracker. PocketGuard's "In My Pocket" is bank-sync based. None of the weekly-first apps found combine this with documented automatic capture.

### Cited Findings
- Pennies – Budget et Dépenses (iOS):
  - Budgets on a pay-cycle basis (weekly, twice a month or monthly) and a daily "what's left today" figure with carry-over.
  - One-tap add widgets; iCloud sync across iPhone, iPad and Watch; French is the first of 12 languages.
  - Rated 4.3★ from 186 ratings (FR store).
  - Price: free download with subscriptions of about €1.99–2.99 a month or €19.99–49.99 a year, plus a tip jar.
  - Last update v6.6.2, 11 Nov. No Shortcuts or Apple Pay mention.
  - [App Store FR](https://apps.apple.com/FR/app/id916741290)
- Pilote Budget (Finances & Pédagogie, French):
  - Calculates monthly and weekly "reste à vivre"; weekly view added in v1.3.1 (Nov 2023).
  - Free and anonymous, with no bank connection, so every entry is manual (voice entry possible).
  - iPhone only; rated 4.0★ from 81 ratings; v1.8.0.
  - [App Store FR](https://apps.apple.com/fr/app/pilote-budget/id1335367675); [search result summary](https://apps.apple.com/us/app/-/id1335367675)
- Weekly Budget (iOS): daily, weekly and monthly budgets with carry-over, on-device storage, CSV import. English only, too few ratings to show, last update v1.1 on 31/03/2014, so effectively abandoned. — [App Store FR](https://apps.apple.com/fr/app/weekly-budget/id808180520)
- Other FR-store apps found in search, not fetched:
  - Today's Budget: no bank connection, device and iCloud storage. — [App Store](https://apps.apple.com/FR/app/id1593868439)
  - Tracky: "pas besoin d'être relié à votre compte bancaire". — [App Store](https://apps.apple.com/FR/app/id1663043762)
  - Plan & Multiply: 100% offline, real-time "reste à vivre". — [App Store](https://apps.apple.com/fr/app/plan-multiply-budget/id6470202494)
  - Fudget 2. — [App Store](https://apps.apple.com/FR/app/id1664719450)
  - WeekFlip, a weekly-oriented app. — [App Store](https://apps.apple.com/uy/app/weekflip/id6748249203)
  - Moneyes (FR, bank-connected with a demo bank). — [App Store](https://apps.apple.com/fr/app/moneyes-ton-budget/id6737598584)
- Cashew: flexible budgets (weekly, monthly, yearly or custom periods). — [App Store FR](https://apps.apple.com/fr/app/id6463662930)
- MoneyCoach's Apple Watch app shows remaining budget right after paying. — [MoneyCoach](https://moneycoach.ai/apple-pay-import)
- French comparison articles on "reste à vivre" apps exist. — [Empruntis](https://www.empruntis.com/rachat-credits/simulation-rachat-credits/reste-a-vivre/applications-gestion-budget/); [MoneyVox](https://www.moneyvox.fr/votre-argent/gestion-de-budget.php)

### Inferences
- The weekly or daily "reste à dépenser" niche in French is served mainly by small, low-rating-count iOS apps (81–186 ratings) or abandoned ones. There is no category leader and little on Android.
- Pennies is the closest UX reference (pay-cycle, daily remaining, widget) but has no auto-capture. Pilote Budget is the closest FR reference but is manual-only and iPhone-only.

### Gaps
- Not verified: Android availability and ratings for Pennies, Today's Budget, Tracky and Fudget. Also not verified: whether YNAB's or Goodbudget's weekly targets are surfaced as a single "left this week" number, and PocketGuard's current "Leftover / In My Pocket" behaviour.
- No data fetched for Buddy (Sweden; shared budgets), Monefy, Toshl, 1Money, Money Lover, "Budget Pro" or "Spending Tracker". Their ratings, prices and weekly features remain unverified.

## Q3: What is the pricing trend (subscriptions vs one-time)?

### Takeaway
Large bank-sync and envelope apps cost roughly $75–109 a year: YNAB $109, Goodbudget $80, PocketGuard $74.99. Manual or indie apps cost far less (about €13–35 a year), and some keep a lifetime option: Cashew €22.99 lifetime, PocketGuard $149.99 lifetime. Freemium with a subscription is the norm. Abandoned or tiny apps are free.

### Cited Findings
- YNAB: about $109 a year or $14.99 a month, with a 34-day trial. The price rose from $84 in late 2024 and has held at $109. — [FinanceFeeds 2026](https://financefeeds.com/the-best-budgeting-apps-of-2026/); [CNBC Select](https://www.cnbc.com/select/best-budgeting-apps/)
- PocketGuard Plus: $74.99 a year or $12.99 a month, with a $149.99 lifetime option. One source says the free tier is gone; another still lists one, so sources conflict. — [PocketGuard vs YNAB](https://pocketguard.com/blog/pocketguard-vs-ynab/); [pocketclear 2026](https://pocketclear.app/blog/best-budget-apps-2026.html)
- Goodbudget Premium: $80 a year or $10 a month. The free tier has limited envelopes; sources conflict on 10 vs 20. — [Spendcast 2026](https://www.spendcastapp.com/blog/best-budgeting-apps-2026); [getfinny YNAB alternatives](https://getfinny.app/blog/best-ynab-alternatives-2026)
- Spendee Premium: about $22.99–35.99 a year; sources conflict. — [pocketclear expense trackers 2026](https://pocketclear.app/blog/best-expense-tracker-app-2026.html); [getfinny money managers 2026](https://getfinny.app/blog/best-money-manager-apps-2026)
- Cashew Pro (iOS FR): €1.99 a month, €12.99 a year or €22.99 lifetime. The developer states no data is collected. Rated 4.9★ from 96 ratings in the FR store; 46 languages including French. — [App Store FR](https://apps.apple.com/fr/app/id6463662930); [Cashew FAQ](https://cashewapp.web.app/faq.html)
- Pennies: €19.99–49.99 a year. — [App Store FR](https://apps.apple.com/FR/app/id916741290)
- Bucktrack keeps auto-tracking free and puts budgets and analytics behind premium. — [Play](https://play.google.com/store/apps/details?id=com.bucktrack.app)
- Wallet by BudgetBakers: bank sync (15,000+ institutions) is a Premium feature. — [Slant](https://www.slant.co/versus/2901/2905/~wallet-by-budgetbakers_vs_bluecoins-finance-made-easy)

### Inferences
- A manual or bank-free product can't justify YNAB-level pricing. The indie price point is about €13–25 a year, or a lifetime price around €20–30, which users of privacy-first apps seem to value (Cashew).
- Auto-capture is sometimes given away free as the acquisition hook (Bucktrack).

### Gaps
- Euro pricing not verified for YNAB, Goodbudget, Spendee, Wallet, Money Lover, Bluecoins (historically a one-time premium on Android), Money Manager Realbyte (historically a one-time paid or ad-free upgrade), Monefy, 1Money and Toshl.
- Google Play ratings and counts not retrieved for any app.

## Q4: Is there a gap for a simple weekly "reste à dépenser" with automatic capture (no bank connection), on iOS and Android, in French?

### Takeaway
Yes, apparently. No app found combines all of these:
- a weekly or daily "left to spend" as the main screen;
- documented bank-free auto-capture (Apple Pay Shortcut or iOS 27 notification trigger, and Android notification listener);
- both platforms;
- a native French experience.

Cashew comes closest on the technical side (both platforms, French, auto-capture, weekly budgets), but it is a general feature-dense tracker, not a "one number" app. The French "reste à vivre" apps are manual and iOS-only.

### Cited Findings
- Cashew: iOS and Android plus web; Apple Pay Shortcuts; notification and SMS scanning; weekly budget periods; French localization; 4.9★ from 96 ratings in the FR store. — [Cashew FAQ](https://cashewapp.web.app/faq.html); [App Store FR](https://apps.apple.com/fr/app/id6463662930)
- Pilote Budget: French weekly "reste à vivre", but no bank link, manual entry and iPhone only. — [App Store FR](https://apps.apple.com/fr/app/pilote-budget/id1335367675)
- Pennies: daily and weekly remaining figure, French, iOS ecosystem, no automation mentioned. — [App Store FR](https://apps.apple.com/FR/app/id916741290)
- MoneyCoach: Apple Pay import, Apple-only; site in EN, DE and IT. — [MoneyCoach](https://moneycoach.ai/apple-pay-import)
- WalletPal: auto-capture plus the iOS 27 notification trigger, but iOS only. — [WalletPal](https://walletpalapp.github.io/)
- Bluecoins: Android notification and SMS capture. — [Bluecoins](https://bluecoinsapp.com/banking-notification-support-v8)

### Inferences
- The differentiating bundle would be:
  1. A single weekly "reste à dépenser" number with a widget.
  2. Guided setup of the iOS Transaction automation and the iOS 27 Notification trigger, mirrored by an Android NotificationListener tuned to French bank and wallet apps (Lydia, Revolut, Boursorama, Google Wallet).
  3. A fast manual fallback and a reconciliation prompt for missed captures.
  4. French-first copy.
  5. A low price or lifetime option.
- Risks:
  - Apple trigger reliability and setup friction.
  - Android listener unbinding and bank format drift.
  - Cashew could add a "safe to spend" home screen at any time.

### Gaps
- Not checked: Google Play FR for French-language Android "reste à vivre" apps, and whether any French neobank app (e.g. Lydia/Sumeria, Revolut) already shows a weekly safe-to-spend figure natively.
- Coverage is incomplete. Copilot, Dime, MoneyWiz, Buddy, Money Lover and others could have added similar features in 2026 without it being verified here.
