# Recurring friction points in negative reviews of budgeting / expense-tracking apps (2024–2026)

Method note (read first). I made 16 research calls. I read samples of reviews on Trustpilot for Bankin' (FR), Linxo (FR), Emma (UK) and Cleo (UK), and on justuseapp for Spendee (EN, App Store mirror). In total I read 115 reviews. About 93 of them are negative or mixed (1–3★, or negative in tone where no rating was shown). The Trustpilot star filter did not fully apply, so some 4–5★ reviews appear in the samples. I excluded them from the theme counts unless noted. The fetch of the App Store FR review page returned 404 and the Bankin' support page returned 403, so **I could not read App Store FR or Google Play FR reviews directly.** I did not sample YNAB, Goodbudget, Wallet, Money Manager, Monefy, Toshl, Money Lover, Snoop, Copilot, PocketGuard, Buddy or Fintonic reviews one by one. Their themes are covered only by secondary sources (below) or are listed as gaps.

**Source bias to keep in mind:** Trustpilot over-represents billing and account disputes, because people go there to complain about money taken. App Store and Play reviews usually over-represent bugs, crashes and sync problems. The ranking below therefore probably understates crashes, categorization and duplicates compared with what app-store reviews would show.

## Q1. Top friction themes, ranked by frequency

### Takeaway
In the 93 negative or mixed reviews I read, the three dominant themes are: (1) subscription and billing traps (charges after a trial, hard cancellation, a paywall that adds nothing), (2) bank-aggregation sync breaking or needing constant reconnection, and (3) absent or bot-only support. Bugs after updates and data loss come next. These are concentrated in apps whose core promise is a bank connection. A local-first app with no bank connection and honest pricing removes the top two theme families by construction. It still has to earn trust on capture reliability and data safety.

### Pooled tally (my own counting from the samples; one review can raise several themes)

| Rank | Theme | Count (of ~93 negative/mixed reviews) | Where it concentrates |
|---|---|---|---|
| 1 | Paywall / subscription billing / cancellation traps | ~43 | Emma 14/24 read, Cleo 16/24, Bankin' 5/24, Spendee ~5/21, Linxo 3/22 |
| 2 | Bad or unreachable support (slow, bots, no reply) | ~29 | Linxo 9, Cleo 6, Bankin' 5, Emma 5, Spendee 4 |
| 3 | Bank sync breaking / reconnection / unsupported banks | ~27 | Linxo 17/22 (dominant), Bankin' 3, Spendee 3, Emma 2, Cleo 2 |
| 4 | Bugs, errors, regressions after updates (incl. "update made it harder") | ~11 | Spendee ~9, Bankin' 1 (UI update), Linxo 1 (outage) |
| 5 | Misleading offers / ads / promotional cashback | ~9 | Bankin' 6 (cashback/offers "frauduleuses", "rien que une pub"), Cleo 3 (upsells) |
| 6 | Account deletion / cancellation / GDPR erasure difficulty | ~6 explicit (more are folded into #1) | Bankin' 4 (no online cancellation, missing "annuler" button, GDPR erasure obstructed) |
| 7 | Data loss / missing transactions | 4 | Spendee 3, Emma 1 |
| 8 | Wrong categorization / income not recognized | 4–5 | Spendee 3, Linxo 1, Cleo 1 (deposits not detected as income) |
| 9 | Privacy / security fears | 3 | Bankin' 2, Cleo 1 |
| 10 | Missing features (transfers between accounts, recurring dates shifting) | ~4 | Spendee |
| — | Duplicates, ads in the classic banner sense, multi-currency, widgets, notification spam | 0 in my samples | Not observed. This does **not** prove they are rare (see gaps). |

### Cited findings, by theme, with quotes

**1. Paywall and billing traps**
- Emma: 14 of 24 reviews read were about unexpected charges or hard cancellation. Examples: "Cancelled the free trial within 7 days- still got charged"; "Charged £83.99 after the free trial with no warning"; "Locks you into subscription and makes it very difficult to cancel"; "I was unable to find the subscription in in my apple subscription section" (Oct–Nov 2026) — [Trustpilot Emma](https://uk.trustpilot.com/review/emma-app.com?stars=1&stars=2&stars=3)
- Bankin': « L'abonnement n'apporte rien de plus que les fonctionnalités gratuites » (Nov 2026); « Souscris à offre gratuite durant 1 mois. Dans ce délais, aucune possibilité de résilier en ligne » (Sept 2026); « Résultat : 99,99 € prélevés une deuxième fois ! » (Sept 2026) — [Trustpilot Bankin'](https://fr.trustpilot.com/review/bankin.com?stars=1&stars=2&stars=3)
- Linxo: « Meme en premium, ça coince » (2023, older); « je ne renouvellerai pas mon abonnement » (2023, older) — [Trustpilot Linxo](https://fr.trustpilot.com/review/linxo.com?stars=1&stars=2&stars=3)
- Cleo: 16 of 24 reviews concern the subscription or cash advance. Examples: "Immediately direct you to the most expensive monthly subscription"; "Cleo charged me their monthly fee twice in 8 days" (Sept–Nov 2026) — [Trustpilot Cleo](https://uk.trustpilot.com/review/meetcleo.com?stars=1&stars=2&stars=3)
- Spendee: "It's telling me to wait until my plus subscription is over just to upgrade to premium" — [justuseapp Spendee](https://justuseapp.com/en/app/635861140/spendee-budget-money-tracker/reviews)
- YNAB price hikes: the Nov 2021 increase went from $83.99 to $98.99/yr with about one month's notice, and users objected mostly to how it was communicated (older, 2021) — [r/ynab mirror](https://lr.us.psf.lt/r/ynab/comments/qlwr7p/the_worst_thing_is_not_the_price_increase); there is also a Feb 2025 pricing-history thread — [r/ynab mirror](https://redlib.cypherpunktools.com/r/ynab/comments/1ik8su5/ynab_pricing_history_2016_2025). I found no verified 2025 increase announcement.
- Lock-in via data: one commentary argues that cancelling a subscription can mean "losing years of transaction data, debt payoff progress, budget history" (opinion piece) — [DEV Community](https://dev.to/shahmeer/why-people-are-quietly-quitting-ynab-and-what-they-are-switching-to-1k9g)
- **Countermeasure:** a clear free tier where weekly budget, capture and export are never paywalled. If there is a premium tier, make it a one-time purchase or a plainly labelled subscription. Send an in-app reminder 48h before any trial converts. Offer one-tap "manage subscription", which deep-links to the App Store or Play subscription page. Never charge through your own billing in v1, so that platform refunds apply. Free export guarantees no data lock-in.

**2. Support**
- Linxo: « Linxo bugs techniques et très mauvais SAV » (2020, older); 9 of 22 reviews mention support or fixes that drag on — [Trustpilot Linxo](https://fr.trustpilot.com/review/linxo.com?stars=1&stars=2&stars=3)
- Bankin': « je ne reçois pas les emails permettant de valider un nouveau support » (Jul 2026); « la procédure indique un bouton "annuler le plan" qui n'existe pas » (Aug 2026, an AI help-centre answer pointing to a missing button) — [Trustpilot Bankin'](https://fr.trustpilot.com/review/bankin.com?stars=1&stars=2&stars=3)
- Cleo: "The support was all bots." (Sept 2026) — [Trustpilot Cleo](https://uk.trustpilot.com/review/meetcleo.com?stars=1&stars=2&stars=3)
- Spendee: "3 weeks with very little response and help is completely unacceptable." — [justuseapp Spendee](https://justuseapp.com/en/app/635861140/spendee-budget-money-tracker/reviews)
- Counter-signal: positive Emma reviews cite support specifically ("really great customer service", "The refund was quick") — [Trustpilot Emma](https://uk.trustpilot.com/review/emma-app.com?stars=1&stars=2&stars=3)
- **Countermeasure:** because the app is local-first, most problems can be diagnosed on the device. Add an in-app "Report a problem" that attaches an anonymized capture log on opt-in, and answer it as a human. Keep help articles in sync with the real UI (Bankin's AI help pointed to a non-existent button).

**3. Bank sync and reconnection (absent from v1, but it explains why users look for alternatives)**
- Linxo: 17 of 22 reviews are about sync. Examples: « tu passes ton temps à réactiver tes comptes » (May 2025); « Trop de bugs de synchronisation reccurents » (Oct 2025); « pleins de banques incompatibles » (Dec 2025); « la synchronisation avec ma banque FORTUNEO fonctionne très mal » (Dec 2024); « votre etablissement financier n'est pas disponible » (Mar 2026) — [Trustpilot Linxo](https://fr.trustpilot.com/review/linxo.com?stars=1&stars=2&stars=3)
- Bankin': « les comptes bancaires se déconnectent systématiquement à chaque ouverture de l'application » (Oct 2026) — [Trustpilot Bankin'](https://fr.trustpilot.com/review/bankin.com?stars=1&stars=2&stars=3)
- Bankin' keeps a public page of ongoing sync incidents, some of which it attributes to the bank itself (e.g. BRED). It also has an article titled "Authentification forte impossible" (SCA), which I could not fetch (403) — [Bankin' support incidents](https://support.bankin.com/hc/fr/articles/360000669132-Synchronisation-des-comptes-incidents-en-cours); [Authentification forte impossible](https://support.bankin.com/hc/fr/articles/360005371838-Authentification-forte-impossible)
- On the Finary community, a thread titled « Ras-le-bol général : synchronisation HS depuis des années » shows the same pain at an aggregator that is not a budgeting app — [Finary community](https://community.finary.com/t/ras-le-bol-general-synchronisation-hs-depuis-des-annees-service-non-rendu-remboursement/32756)
- Cleo: "the system doesn't recognize the daily deposits as income" — [Trustpilot Cleo](https://uk.trustpilot.com/review/meetcleo.com?stars=1&stars=2&stars=3)
- I could not verify the 180-day SCA re-auth rule from a primary source in this session, so it is listed as a gap.
- **Countermeasure:** make "no bank connection, nothing to reconnect" an explicit selling point in French marketing (« Rien à resynchroniser »). Capture failures still need visible handling (see Q4).

**4. Bugs and regressions after updates**
- Bankin': « La dernière mise à jour de Bankin' a rendu Bankin' plus difficile à utiliser ! » (3★, Nov 2026) — [Trustpilot Bankin'](https://fr.trustpilot.com/review/bankin.com?stars=1&stars=2&stars=3)
- Spendee: recurring payments "keep shifting dates"; "Not a fan of the update and may not keep using it"; about 9 of 21 reviews mention bugs, errors or login failures — [justuseapp Spendee](https://justuseapp.com/en/app/635861140/spendee-budget-money-tracker/reviews)
- YNAB: a Feb 2025 user said updates "have made using it a bit more complicated… The credit card slider is just pure hell" (single anecdote, seen in a search snippet) — [r/ynab mirror](https://redlib.cypherpunktools.com/r/ynab/comments/1ik8su5/ynab_pricing_history_2016_2025)
- **Countermeasure:** stage rollouts. Run KMP shared-logic tests on date and recurrence math, which is timezone- and DST-sensitive (Spendee's "shifting dates" is a classic timezone bug). Do not reorganize core screens without an opt-in period.

**5. Misleading offers, ads, cashback**
- Bankin': « J'ai mis Bankin' car dans la réclame les cashbacks étaient automatiques à obtenir » (Nov 2026); « des offrent frauduleuses qui parfois n'existent pas » (Jun 2026); « rien que une pub » (Jun 2026); « Je n est jamais eu 160 euro , comme il dise offert » (May 2026) — [Trustpilot Bankin'](https://fr.trustpilot.com/review/bankin.com?stars=1&stars=2&stars=3)
- **Countermeasure:** no ads, no affiliate offers, no cashback in the product. Monetize directly.

**6. Deletion, cancellation, GDPR**
- Bankin': « le support ne facilite pas l'exercice du droit à l'effacement (RGPD) » (Oct 2026) — [Trustpilot Bankin'](https://fr.trustpilot.com/review/bankin.com?stars=1&stars=2&stars=3)
- **Countermeasure:** with local-first, "Delete everything" is one in-app button that wipes the local DB and any optional backup. If there is no account, there is nothing to delete on a server.

**7. Data loss**
- Spendee: "I lost nearly 40% of my previous reported transactions"; "I can't find any of the transactions I added from the last 8 months"; "some transactions were lost" — [justuseapp Spendee](https://justuseapp.com/en/app/635861140/spendee-budget-money-tracker/reviews)
- Emma: one reviewer says an upgrade wiped their budgeting setup — [Trustpilot Emma](https://uk.trustpilot.com/review/emma-app.com?stars=1&stars=2&stars=3)
- Money Lover had a 2023 flaw that exposed shared-wallet transactions and email addresses. That is a privacy incident, not data loss (older) — [BleepingComputer](https://www.bleepingcomputer.com/news/security/money-lover-for-android-and-ios-leaked-email-addresses-transactions/?web_view=true)
- **Countermeasure:** this is the biggest risk local-first carries. Users will blame the app when they change phones. Countermeasures:
  - automatic encrypted backup to iCloud Drive or Google Drive, user-owned;
  - a visible "last backup: X" indicator;
  - an onboarding prompt to turn on backup;
  - CSV/JSON export that is always free;
  - schema migrations tested on real old DBs;
  - never delete data during a migration without a pre-migration snapshot.

**8. Categorization**
- Linxo (1 mention) and Spendee (3), plus Cleo's income-detection issue — sources above.
- **Countermeasure:** for a weekly-budget app, the category matters less than the weekly total. Make the category optional, learn from merchant name to category per user, and let users fix it in one tap from the notification or confirmation.

**9. Privacy and trust**
- MX survey (Q4 2024, n=1,025 US adults): 55% are "worried about which financial providers have access to their financial data" — [MX research](https://mx.com/research/financial-apps-fall-short/)
- Bankin' (2 mentions) and Cleo ("my checking account was hacked") — sources above.
- **Countermeasure:** say plainly in onboarding: « Vos données restent sur votre téléphone. Aucun identifiant bancaire demandé. » No analytics SDK by default, or opt-in only.

### Inferences
- In this sample, apps whose whole value depends on aggregation (Linxo, Bankin') draw negative reviews mostly about sync. Apps with aggressive subscriptions (Emma, Cleo) draw them mostly about billing. A simple manual or auto-capture weekly app avoids both. Its likely failure themes shift to capture reliability, data loss on phone change, and "too tedious" abandonment.
- None of the samples mention "guilt-inducing UX" in the budgeting sense. Cleo's "tone" complaints concern debt and collections behaviour. Guilt shows up instead in opinion pieces about people avoiding apps (see Q2).

### Gaps
- No direct sample from App Store FR or Google Play FR (404/403). These would probably surface more crash, categorization, duplicate and widget complaints.
- No per-app sampling for YNAB, Goodbudget, Wallet (BudgetBakers), Money Manager, Monefy, Toshl, Money Lover, Snoop, Copilot, PocketGuard, Buddy or Fintonic. Candidate themes not verified: duplicates, multi-currency, widgets, notification spam, onboarding friction, missing weekly budget, and Monefy/Money Manager ads.
- No primary source on the PSD2 180-day SCA re-auth rule in this session.

## Q2. Why do users abandon budgeting apps?

### Takeaway
I found no rigorous survey that asks directly "why did you stop using your budgeting app". The best data shows low ongoing engagement and a shift back to spreadsheets or manual tracking for understandability and control. The commonly cited reasons (effort, avoidance, nagging, data lock-in) are mostly anecdotal or come from vendors.

### Cited findings
- A 2020 survey cited by the WSJ found that about 90% of 24–54-year-olds had linked a bank account to an app, but only about 20% had been active in the past three months (older, secondhand) — reported via [Inquirer](https://www.inquirer.com/business/mint-budgeting-app-shutting-down-tips-20231112.html)
- MX (Q4 2024, n=1,025 US adults, online):
  - 24% use a spreadsheet or another manual process, up 4 points year on year, because it is easier to understand (65%) and gives better control (57%);
  - 22% avoid checking their finances if possible (33% of Gen Z);
  - 14% don't track at all;
  - consumers with 3+ finance apps fell 7 points to 40% in under six months.
  — [MX "Financial apps fall short"](https://mx.com/research/financial-apps-fall-short/)
- PYMNTS (May 2025, n=2,040 US): 19% are non-budgeters, and engagement with banking-app reminders is low. The study is industry-sponsored — [PYMNTS](https://www.pymnts.com/report/study/consumers-say-they-want-budgeting-tools-but-arent-using-them/); [PYMNTS 2025](https://www.pymnts.com/personal-finance/2025/financial-anxiety-spurs-demand-for-consumer-budgeting-apps/)
- Anecdotal reasons:
  - the workflow starts to feel like effort (founder post) — [Product Hunt](https://www.producthunt.com/p/vitmora/why-do-most-people-stop-using-expense-tracking-apps-after-a-few-weeks);
  - people "don't dedicate the time to spend looking at their money" (adviser) — [Inquirer](https://www.inquirer.com/business/mint-budgeting-app-shutting-down-tips-20231112.html);
  - people avoid a "digital nag" over every latte — [Substack](https://robertpuelz.substack.com/p/no-budget-app-fix-now);
  - fear of losing data when cancelling — [DEV](https://dev.to/shahmeer/why-people-are-quietly-quitting-ynab-and-what-they-are-switching-to-1k9g).

### Inferences
- "Easier to understand" and "better control" (MX) point straight at a simple weekly-number model: one figure, "what's left this week", rather than full categorized budgets.
- Avoidance (22%) suggests the app should not punish overspending. A neutral, forward-looking message works better, e.g. « Semaine prochaine : 120 € dispo ».
- Countermeasure for effort: automatic capture plus a ≤3-second manual entry (amount first, keypad open on launch, widget and quick-tile entry). A single weekly review moment beats daily nagging.

### Gaps
- No peer-reviewed retention curve (e.g. D30 for finance apps) was found in this session. No French-specific abandonment survey.

## Q3. What users praise in apps they stay with

### Takeaway
Praise clusters around simplicity and clarity, immediate reflection of spending, human support, no ads, privacy, and free core features. A one-time or lifetime purchase is valued.

### Cited findings
- Bankin', positive reviews: « Facile d'utilisation. Claire. Permet de suivre sans prise de tête les variations du ou des comptes »; « prise en immédiate des mouvements de compte » — [Trustpilot Bankin'](https://fr.trustpilot.com/review/bankin.com?stars=1&stars=2&stars=3)
- Linxo: « Linxo me suit depuis 2015 » (loyalty); praise for the new Linxo Lab app — [Trustpilot Linxo](https://fr.trustpilot.com/review/linxo.com?stars=1&stars=2&stars=3)
- Emma: "A very easy app to use"; "really great customer service" — [Trustpilot Emma](https://uk.trustpilot.com/review/emma-app.com?stars=1&stars=2&stars=3)
- Spendee: justuseapp's summary of positives lists ease of use, a lifetime purchase option and multiple accounts, and 3 reviews praise manual entry — [justuseapp Spendee](https://justuseapp.com/en/app/635861140/spendee-budget-money-tracker/reviews)
- Cashew: privacy-focused, offline, no ads, GPL-3.0 open source, free core (budgets, recurring, Google Drive backup), rated 4.9 from 351 ratings on the US App Store. One user calls it "the open-source, private, minimalist version of the Wallet app" — [AlternativeTo](https://alternativeto.net/software/cashew--expense-budget-tracker/); [App Store](https://apps.apple.com/us/app/1582436070)
- YNAB loyalists stay because no comparable zero-based method exists (secondhand) — [Fortune](https://fortune.com/article/ynab-pros-and-cons)

### Inferences
- Cashew is the closest analogue to the target product (local, no ads, free core, Drive backup), and its high rating suggests this positioning works. Its noted gap of no shared or couple budget is a possible differentiator.

### Gaps
- Small sample of positive reviews. Reddit praise threads were not fetched directly.

## Q4. Failure modes of bank-free automatic capture (Apple Pay Shortcuts / Android notification reading)

### Takeaway
The iOS Wallet "Transaction" automation trigger is documented as unreliable. It times out while waiting for the Wallet notification, fails at some merchants or card networks, sometimes fires on declined payments, regressed around iOS 18, misses online payments, and fails silently. I found no review-level data on Android notification-listener expense apps. The general Android failure mode is OEM battery killers stopping background listeners over time.

### Cited findings: iOS Wallet transaction trigger
- Apple Developer Forums thread (Oct 2024–Feb 2026, 15 replies, 5.6k views, no Apple staff reply; feedback reports FB14035016, FB16379100) — [Apple Dev Forums 765516](https://developer.apple.com/forums/thread/765516):
  - "Hit timeout waiting for transaction with identifier"; "The Shortcut Automation Trigger Transaction frequently times out".
  - Wallet notifications sometimes arrive late ("arrived three hours late"), and the trigger "times out instead of handling delayed inputs".
  - "Same card works fine at some vendors and at others the transaction fails to trigger" (Apr 2025).
  - "the Trigger is activated even when the Transaction is declined" (Oct 2024).
  - Card network: "2 are VISA and trigger correctly. The 3rd card is Mastercard and gets the error everytime" (Feb 2026, anecdotal).
  - Nubank (Brazil): the trigger is not activated at all (May 2025).
  - Regression: "it was working properly even with iOS 18… stopped working last weeks" (Jan 2025); "It worked for me prior to IOS18".
  - Workaround reported by one user: disable "Summarize Notifications" for Wallet, or remove the cards and force-restart (mixed results).
- Related threads: "Transactions automations don't seem to work" — [Apple Dev 773745](https://developer.apple.com/forums/thread/773745); "Transaction Shortcuts + AppIntent is flaky occasionally" — [Apple Dev 797233](https://developer.apple.com/forums/thread/797233); "'Always Allow' not persisting for Wallet 'After Payment' trigger with App Intents" — [Apple Dev 850369](https://developer.apple.com/forums/thread/850369); "Could not convert Transaction to Text", and testing needs real purchases — [Apple Discussions](https://discussions.apple.com/thread/255590342); how to test in the simulator — [Apple Dev 746889](https://developer.apple.com/forums/thread/746889)
- From a vendor guide (Finny, which has an interest in the topic):
  - the terminal may never push the record to Wallet;
  - "Ask Before Running" can block runs, and settings can reset after iOS updates;
  - Low Power Mode delays or skips runs;
  - Focus hides confirmations;
  - iOS gives no alert when an automation fails;
  - the automation record can be corrupted after a phone migration;
  - "treat Wallet automations as best-effort".
  — [getfinny.app](https://getfinny.app/blog/ios-shortcuts-automations-flaky-fix)
- From Travel-Spend's help page: mobile data is often disabled for Wallet, which breaks the automation; it works from Apple Watch; online payments are not supported (physical taps only) — [Travel-Spend help](https://help.travel-spend.com/shortcuts--automation/ignQHsp85RQDsig2QwVcdX/fix-problems-with-the-apple-pay-automation/4nyjF9naMFGzU8JbVuWDsc)
- An r/shortcuts tutorial on auto-adding Apple Pay transactions shows user demand (Oct 2023, older) — [r/shortcuts mirror](https://redlib.hbubli.cc/r/shortcuts/comments/17dqih9/tutorial_how_to_automatically_add_apple_pay)

### Cited findings: Android notification reading
- OEM battery policies can stop background apps "after a while or never" — [Tasks.org troubleshooting](https://www.tasks.org/docs/troubleshooting_notifications). On Samsung, the power policy kills foreground services even with battery saving disabled — [Google Issue Tracker](https://issuetracker.google.com/issues/179644471). Doze-related delays get worse after about a month — [Home Assistant community](https://community.home-assistant.io/t/delayed-notifications-over-time-doze-issue-works-initially-then-breaks-after-1-month/1000662). Users can be sent to the battery-optimization exemption — [Android Developers](https://developer.android.com/training/monitoring-device-state/doze-standby)
- No expense-app-specific review data was found for notification capture.

### Inferences: countermeasures for capture
- **Silent-failure detection.** Keep a capture log. If a Wallet or notification capture has not arrived within X days while the user is active, show a gentle prompt: « Aucun paiement capté depuis 3 jours — tout va bien ? ». Also offer "Did you pay anything today?" as a manual backstop.
- **Idempotent ingestion and dedupe.** Shortcut retries, double notifications (bank app plus Google Wallet) and manual re-entry will all create duplicates. Dedupe on amount, merchant and a time window, and let the user merge in one tap.
- **Declined transactions.** iOS can fire on declined payments, and Android banks send "paiement refusé" notifications. Parse decline keywords in FR and EN, and make undo or delete instant.
- **Guided setup with verification.** Walk the user through Shortcut install: Run Immediately, no "Ask Before Running", Wallet mobile data on, Summarize Notifications off for Wallet. Then run a "test payment" check, and re-check after each iOS update.
- **Android.** Request the notification-listener permission and the battery-optimization exemption. Include per-OEM guidance (Samsung, Xiaomi, Huawei, as in the dontkillmyapp pattern). Rebind the listener (`requestRebind`) and run a health check on app open.
- **Coverage honesty.** Tell users that online, non-Apple-Pay, cash and some card or bank combinations won't auto-capture. Make manual entry fast (amount keypad first, widget, Control Center/Quick Settings tile).
- **Parser drift.** Bank notification formats change. Use versioned parser rules updated without a full app release, and a "this wasn't parsed right" one-tap correction that improves local rules.

### Gaps
- No quantified failure rate exists for the Wallet transaction trigger, only forum anecdotes.
- No Reddit or app-store reviews found for Android notification-based expense trackers (e.g. apps reading Lydia or Revolut notifications). A dedicated search is recommended.
