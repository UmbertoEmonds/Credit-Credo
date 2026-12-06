# Name availability and collisions for a French-first weekly-budget app (checked 26 Nov 2026)

**Method and limits (read first):**
- **App Store:** I queried the public iTunes Search API for every name (FR storefront for all of them, US storefront for 12), e.g. `https://itunes.apple.com/search?term=<name>&country=fr&entity=software`. Each hit below links to its apps.apple.com page.
- **Google Play:** I scraped the FR search page `https://play.google.com/store/search?q=<name>&c=apps&hl=fr&gl=FR` to get package IDs, then opened a few detail pages to read their titles. The coverage is shallower than for the App Store.
- **Domains:**
  - I used DNS lookups (NS/SOA records) for .com, .fr and .app.
  - Where DNS showed nothing, I checked the registries directly: AFNIC whois (`whois -h whois.nic.fr`) for .fr; the Google Registry RDAP (`https://pubapi.registry.google/rdap/domain/<name>.app`) for .app; Verisign RDAP for .com.
  - A "not found" or 404 answer means the name is unregistered at that moment. It is a strong hint that the domain is free, not a reservation, and premium or reserved names may still apply.
- **Trademark registers were NOT queried.**
  - INPI data.inpi.fr returned HTTP 403 to automated requests.
  - The EUIPO TMview API returned "Request Rejected".
  - The TMview web UI and the WIPO Global Brand Database render only with JavaScript, so WebFetch got an empty page.
  - **No trademark claim in these notes is verified.** Every name needs a manual search on https://data.inpi.fr, https://www.tmdn.org/tmview and https://branddb.wipo.int in classes 9 and 36 (and 42) before anyone commits to it.

## Which names are clearly free to use for a finance app on both stores and in FR/EU trademark registers?

### Takeaway
None can be called "clearly free", because the FR/EU/WIPO registers could not be queried. Judging by the stores and domains only:
- The cleanest candidates are **Budgetor**, **Picaillon** and **Restant**: no app with that name in either store, and some key domains are unregistered.
- **Plafond** and **Semainier** come next: no finance app uses them, and the .app domain is free.
- Most of the other short French words (Jauge, Tenir, Hebdo, Cap, Pile, Mesure, Juste, Encore, Fil, Filet) have no finance-app clash. But they already have many apps in other categories, and all their .com/.fr/.app domains are taken.

### Cited Findings

**Candidate names**

- **Budgetor (likely free in the stores; risky on domains):**
  - **App Store:** an FR App Store search for "Budgetor" returns only generic budget apps such as CMB, Linxo, Bankin' and Finary. No app is named Budgetor. — [iTunes Search API FR](https://itunes.apple.com/search?term=Budgetor&country=fr&entity=software&limit=8)
  - **US and web:** the US storefront and a web search found no "Budgetor" app either. — [iTunes US](https://itunes.apple.com/search?term=Budgetor&country=us&entity=software); [web search result: Budget app – spending tracker, not Budgetor](https://apps.apple.com/app/id1525179720)
  - **Google Play:** a Play search returns only generic budget apps (io.gobudget, com.leronov.budgetpro and similar). — [Play search](https://play.google.com/store/search?q=Budgetor&c=apps&hl=fr&gl=FR)
  - **Domains:**
    - **budgetor.fr is unregistered** (AFNIC whois: "NOT FOUND").
    - **budgetor.com** was registered in 2008 through GoDaddy and is a parked page that redirects to `/lander`. That is typical of parked or for-sale domains, so buying it may be possible.
    - **budgetor.app is registered** (RDAP 200). — [RDAP budgetor.app](https://pubapi.registry.google/rdap/domain/budgetor.app)
  - **Language:** in English it reads clearly as "budget" + "-or". In French it carries an "or" (gold) echo. It is the least "French-feeling" candidate, and the "-or" ending is a little mechanical, which fits poorly with the calm tone. (Inference.)
- **Picaillon (likely free):**
  - **Stores:** zero FR App Store results and zero US results. — [iTunes FR](https://itunes.apple.com/search?term=Picaillon&country=fr&entity=software)
  - **Google Play:** no related package. — [Play search](https://play.google.com/store/search?q=Picaillon&c=apps&hl=fr&gl=FR)
  - **Domains:** **picaillon.com is unregistered** (Verisign RDAP 404) and **picaillon.app is unregistered** (RDAP 404). picaillon.fr is registered. — [RDAP .com](https://rdap.verisign.com/com/v1/domain/picaillon.com); [RDAP .app](https://pubapi.registry.google/rdap/domain/picaillon.app)
  - **Language:** dated French slang for money, mostly used in the plural ("des picaillons"). It is hard for English speakers to pronounce and opaque to them. It sounds playful rather than calm. (Inference.)
- **Restant (likely free in the stores; descriptive):**
  - **App Store:** no app named "Restant". The FR results are a timer app ("temps restant") and restaurant games. — [iTunes FR](https://itunes.apple.com/search?term=Restant&country=fr&entity=software)
  - **Google Play:** no matching app. — [Play search](https://play.google.com/store/search?q=Restant&c=apps&hl=fr&gl=FR)
  - **Domains:**
    - **restant.fr is unregistered** (AFNIC "NOT FOUND").
    - **restant.app is unregistered** (RDAP 404). — [RDAP restant.app](https://pubapi.registry.google/rdap/domain/restant.app)
    - restant.com is registered.
  - **Language:** "Restant" means "remaining" and describes the core counter exactly. That makes it intuitive in French but weakly distinctive, and possibly descriptive as a trademark for budgeting software (inference). In English it is easy to misread as "restaurant".
- **Pécule (taken):**
  - **App Store:** a Finance-category app named exactly "Pécule" (seller Emilien DEMAY) is on the FR App Store. — [App Store: Pécule](https://apps.apple.com/fr/app/p%C3%A9cule/id6788741131)
  - **Product Hunt:** "pécule" launched as a French budgeting app. It offers 14 budgeting methods, Pro at €2/month and Family at €5/month, French hosting and no bank scraping. — [Product Hunt: pécule](https://www.producthunt.com/products/pecule)
  - **Domains:** pecule.com, pecule.fr and pecule.app all have DNS records (registered).
- **Grisbi (taken in personal finance):**
  - **Grisbi** is a long-established, free (GPL) French personal-accounting program for Linux, macOS and Windows, documented on its official site fr.grisbi.org. — [LinuxFr: Grisbi 2.0](https://linuxfr.org/news/sortie-de-la-version-2-0-de-grisbi-logiciel-de-comptabilite); [Flathub org.grisbi.Grisbi](https://flathub.org/el/apps/org.grisbi.Grisbi)
  - **Grisbee:** a French wealth-management fintech that sounds almost the same (Versailles, founded 2016, about $3.3M raised according to CB Insights). It has a Finance app published by Finansemble SAS. — [CB Insights](https://www.cbinsights.com/company/grisbee); [App Store Grisbee](https://apps.apple.com/lb/app/grisbee/id1350702501); [Google Play com.grisbee.app, "Grisbee Gestion de patrimoine"](https://play.google.com/store/apps/details?id=com.grisbee.app)
  - **Other App Store hit:** "Grisbi: App Sales & Reviews", a developer tool. — [App Store](https://apps.apple.com/fr/app/grisbi-app-sales-reviews/id6821637706)
  - **Domains:** grisbi.com, grisbi.fr and grisbi.app are all registered.
- **Reste (taken by a finance app):**
  - **App Store:** "Reste: Budget & Prix Essence" (Finance, seller Mohammed Khelfa) is on the FR App Store. — [App Store](https://apps.apple.com/fr/app/reste-budget-prix-essence/id6820141588)
  - **Domains:** reste.com, reste.fr and reste.app are all registered.
- **Cagnotte (crowded in finance):**
  - **App Store:** an FR search returns Leetchi, Lydia, Lyf Pay, "Banana Split – Cagnotte", tricount and K'gnot, all in Finance. — [iTunes FR](https://itunes.apple.com/search?term=Cagnotte&country=fr&entity=software); [Banana Split – Cagnotte](https://apps.apple.com/fr/app/banana-split-cagnotte/id497258676)
  - **Language:** "cagnotte" is the generic French word for a group money pot, so it suggests pooling money rather than a weekly allowance. (Inference.)
  - **Domains:** all three TLDs are registered.
- **Plafond (no direct clash):**
  - **App Store:** no app named Plafond. The FR results are Crédit Mutuel Pay, Placo, "Today's Budget" and a paint visualiser. — [iTunes FR](https://itunes.apple.com/search?term=Plafond&country=fr&entity=software)
  - **Domains:** **plafond.app is unregistered** (RDAP 404). plafond.com and plafond.fr are registered. — [RDAP](https://pubapi.registry.google/rdap/domain/plafond.app)
  - **Language and distinctiveness:**
    - In French banking, "plafond" is the standard word for a card spending limit, which makes it descriptive in class 36 and weak to register. (Inference.)
    - "Plafond" also means ceiling, a restrictive image that may work against the non-guilt tone.
    - It is opaque in English.
- **Semainier (no finance clash):**
  - **App Store:** a utility app named exactly "Semainier" (Julien Kermarec) and several weekly-planner apps exist. None is in Finance. — [App Store Semainier](https://apps.apple.com/fr/app/semainier/id1448126488)
  - **Domains:** **semainier.app is unregistered** (RDAP 404). semainier.com and semainier.fr are registered. — [RDAP](https://pubapi.registry.google/rdap/domain/semainier.app)
  - **Language:** "semainier" means a weekly planner, or a seven-drawer chest. It is long and opaque in English.
- **Jauge (no finance clash; heavily used):**
  - **App Store:** two fuel-price apps called "Jauge – Prix carburant(s)", a navigation app named exactly "Jauge" (Dylan Mundschau), "Jauge Objectifs" (Lifestyle) and "JaugeAI". — [App Store Jauge](https://apps.apple.com/fr/app/jauge/id6793683359); [Jauge – Prix Carburant](https://apps.apple.com/fr/app/jauge-prix-carburant/id6819886839)
  - **Google Play:** "Jauge BK – Suivi Paris Sportif", a sports-betting tracker. — [Google Play com.jaugebk.app](https://play.google.com/store/apps/details?id=com.jaugebk.app)
  - **Web:** a web search found no French fintech or startup named Jauge. — [Les Pépites Tech, budget collection](https://lespepitestech.com/startup-collection/gestion-du-budget)
  - **Domains:** jauge.com, jauge.fr and jauge.app are all registered.
  - **Language:** in English it is a near-miss of "gauge" and is hard to pronounce (/ʒoʒ/).
- **Tenir:**
  - **App Store:** no app named Tenir. A related Finance app is "DAILY PAY – Tenir les comptes". — [App Store](https://apps.apple.com/fr/app/daily-pay-tenir-les-comptes/id1209813104)
  - **Domains:** all three TLDs are registered.
  - **Language:** "tenir" (to hold, to stick to) suggests effort and discipline, a small tension with the non-guilt tone. (Inference.)
- **Hebdo:**
  - **App Store:** dominated by the press: Charlie Hebdo, Syndicalisme Hebdo, AUTOhebdo and others. — [App Store Charlie Hebdo](https://apps.apple.com/fr/app/charlie-hebdo/id957966299)
  - **Domains:** all three TLDs are registered.
  - **Language:** French readers strongly associate the word with weekly newspapers, especially Charlie Hebdo. (Inference.)
- **Sou:**
  - **Stores:** search results are swamped by SoundCloud, Suno and Soul. No budgeting app is named "Sou". — [iTunes FR](https://itunes.apple.com/search?term=Sou&country=fr&entity=software)
  - **Domains:** sou.fr is registered (2011, AFNIC). sou.com and sou.app are registered.
  - **Language:** in English it reads as "sue" (a lawsuit). On a three-letter name the trademark field is probably crowded. (Inference, unverified.)
- **Filet:**
  - **App Store:** "FILET – Collect Places", "Filet – Carnet de tennis" and crochet-pattern apps. — [App Store FILET](https://apps.apple.com/fr/app/filet-collect-places/id6745801882)
  - **Domains:** all three TLDs are registered.
  - **Language:** in English it means a cut of meat or fish.
- **Cap:**
  - **App Store:** CapCut, "CAP – Jeu de soirée" and "Cap: Screen Recorder". — [App Store CAP](https://apps.apple.com/fr/app/cap-jeu-de-soir%C3%A9e/id1526004658)
  - **Domains:** all three TLDs are registered.
  - **Language:** "spending cap" works well in English. But "CAP" is a very common acronym and company name, so a trademark search is essential. (Inference.)
- **Pile:**
  - **App Store:** many stacking games, an app named exactly "PILE" (1Button SARL, a game) and "PILE: Private Cloud Organizer". — [App Store PILE](https://apps.apple.com/fr/app/pile/id549074027)
  - **Domains:** all three TLDs are registered.
  - **Language:**
    - In French, "pile" means a battery, or "exactly" as in "tomber pile".
    - In English, "piles" also means haemorrhoids.
- **Mesure:**
  - **App Store:** Apple's own built-in app is called "Mesure" in French (Measure in English). — [App Store Mesure (Apple)](https://apps.apple.com/fr/app/mesure/id1383426740)
  - **Risk:** store search would bury the app and users would confuse it with Apple's.
  - **Domains:** all three TLDs are registered.
- **Juste:**
  - **App Store:** "Juste" (Shopping, Harun Ketenci), "Calorie Juste" and "Tape Juste". — [App Store Juste](https://apps.apple.com/fr/app/juste/id6473825879)
  - **Google Play:** Just Eat and Just Dance dominate the search. — [Play search](https://play.google.com/store/search?q=Juste&c=apps&hl=fr&gl=FR)
  - **Domains:** all three TLDs are registered.
- **Encore:**
  - **App Store:** "Encore – Minuteur Pomodoro", "encore." (Entertainment), "Encore" (Music, Encore Live Inc.) and score-sheet games. — [App Store Encore](https://apps.apple.com/fr/app/encore/id6754384868)
  - **Domains:** all three TLDs are registered.
  - **Possible conflict (general knowledge, not verified here):** Encore Capital Group, a US debt buyer that operates as Cabot in the UK and EU. A finance-sector trademark conflict is plausible.
- **Fil:**
  - **App Store:** results are swamped by "file" and "fichiers" apps, plus Fil Bleu (Tours public transport). — [App Store Fil Bleu](https://apps.apple.com/fr/app/fil-bleu/id1055138264)
  - **Domains:** all three TLDs are registered.

**My own proposed names**

- **Marge:**
  - **Stores:** searches are swamped by "Merge" games. No finance app is named Marge. — [iTunes FR](https://itunes.apple.com/search?term=Marge&country=fr&entity=software)
  - **Domains:** all three TLDs are registered.
  - **Language:**
    - French: "avoir de la marge" (to have room to spare) fits the calm tone.
    - English: it evokes Marge Simpson and margarine.
- **Dispo:**
  - **App Store:** "Dispo: Retro Disposable Camera", a well-known US photo app. — [App Store](https://apps.apple.com/fr/app/dispo-retro-disposable-camera/id1491684197)
  - **Google Play:** "Dispo – Emploi & Recrutement" (fr.dispo.app). — [Google Play](https://play.google.com/store/apps/details?id=fr.dispo.app)
  - **Domains:** all three TLDs are registered.
- **Reliquat (taken by a finance app):**
  - **App Store:** "Mon-Reliquat : budget" (Finance, seller Sébastien Redivo). — [App Store](https://apps.apple.com/fr/app/mon-reliquat-budget/id6759906972)
  - **Domains:** reliquat.app is unregistered (RDAP 404). reliquat.com and reliquat.fr are registered.
- **Souffle:**
  - **App Store:** "Souffle · Calme & Focus" (Health). — [App Store](https://apps.apple.com/fr/app/souffle-calme-focus/id6760625081)
  - **Google Play:** "Souffle – Bien-être & Entraide". — [Google Play com.souffle.app](https://play.google.com/store/apps/details?id=com.souffle.app)
  - **Domains:** souffle.fr is registered (AFNIC, 2011).
  - **Language:** in English it reads as "soufflé".
- **Lest:**
  - **App Store:** "Lest · Suivi de poids & IMC" (Health). — [App Store](https://apps.apple.com/fr/app/lest-suivi-de-poids-imc/id6795688975)
  - **Domains:** all three TLDs are registered.
  - **Language:**
    - French: "lest" means ballast.
    - English: "lest" is an archaic conjunction.
- **Soldo (taken by a fintech):**
  - **App Store:** "Soldo" (Business) and "Soldo Family" (Finance), both by Soldo Software Ltd, a European expense-card fintech. — [App Store Soldo](https://apps.apple.com/fr/app/soldo/id1489150365); [Soldo Family](https://apps.apple.com/fr/app/soldo-family/id1571315977)
  - **Google Play:** com.soldo.business.next and com.soldo.consumer.next. — [Play search](https://play.google.com/store/search?q=Soldo&c=apps&hl=fr&gl=FR)
- **Septo:**
  - **Stores:** no app named Septo. Results show Zepto and ZEPETO. — [iTunes FR](https://itunes.apple.com/search?term=Septo&country=fr&entity=software)
  - **Domains:** all three TLDs are registered.
  - **Language:** it sounds like "septic" and "Zepto", so it is risky. (Inference.)
- **Restia:**
  - **Stores:** "Restia – Restaurant POS" (io.restia.android) and RESTIA Cargo/Terminal (RESTIA servis s.r.o.). — [Google Play](https://play.google.com/store/apps/details?id=io.restia.android); [App Store RESTIA Cargo](https://apps.apple.com/fr/app/restia-cargo/id1591244770)
  - **Domains:** all three TLDs are registered.
- **Kalme:**
  - **Google Play:** lv.kalme.app is "KALME — NĪ Darījumu karte", a Latvian real-estate transaction map. — [Google Play](https://play.google.com/store/apps/details?id=lv.kalme.app)
  - **App Store:** many near-names such as Kalmea, Ôkalm and Kalma. — [iTunes FR](https://itunes.apple.com/search?term=Kalme&country=fr&entity=software)
  - **Domains:** all three TLDs are registered.
- **Weeko:**
  - **App Store:** an app named exactly "Weeko" (US title "Weeko – Family Planner", Productivity), plus Weeko Focus and WeekOS. — [App Store Weeko](https://apps.apple.com/fr/app/weeko/id6759094082)
  - **Domains:** all three TLDs are registered.

**Context: similar products (not name clashes)**
- **JourX:** a Paris beta app that turns the monthly budget, minus fixed costs, into a daily envelope recalculated every night. — [Les Pépites Tech: JourX](https://lespepitestech.com/startup-de-la-french-tech/jourx)
- **Jouro:** turns the monthly budget into a daily budget. — [Les Pépites Tech: Jouro](https://lespepitestech.com/startup-de-la-french-tech/jouro)
- **Why it matters:** both are direct concept competitors for a "remaining to spend" counter. Their names are not close to any candidate on this list.

### Inferences
- **Provisional ranking** (stores and domains only, trademarks unverified):
  1. **Picaillon:** .com and .app free, no apps.
  2. **Budgetor:** no apps, .fr free, .com parked and possibly buyable.
  3. **Restant:** no apps, .fr and .app free, but weakly distinctive.
  4. **Plafond** and **Semainier:** no finance apps, .app free, but weak fit or hard to pronounce in English.
- **Ordinary French words make weak marks.** Reste, Restant, Plafond, Cagnotte, Pile, Juste and Mesure are everyday words, some of them describing budgeting itself. They would be hard to register in class 36 or class 9 for budgeting software, and hard to enforce against copycats. A stylised compound such as "Reste·Semaine" or "Mon Restant", or a coined word, would make a stronger mark.
- **Encore and Cap work best in both languages.** "Encore" means the same thing in French and English and is positive ("il en reste encore"). "Cap" works as "spending cap" and as French "garder le cap" (stay on course). Both need a careful trademark check because they are generic and widely used.

## Which are taken by existing finance apps or fintechs?

### Takeaway
- **Taken (an exact or near-exact name is already used by a finance app or fintech):** Pécule, Reste, Grisbi (Grisbi software plus the Grisbee fintech), Cagnotte (crowded generic finance term), Soldo, and Reliquat ("Mon-Reliquat : budget").
- **Risky (a name clash outside finance, a strong existing association, or heavy store noise):** Jauge, Mesure (Apple's app), Hebdo (Charlie Hebdo), Weeko, Dispo, Restia, Kalme, Souffle, Lest, Encore, Pile, Juste, Filet, Fil, Sou, Cap, Tenir, Marge and Septo.
- **Likely free (on the stores):** Budgetor, Picaillon and Restant; Plafond and Semainier are borderline.
- Trademark status is unverified for every name.

### Cited Findings
- **Pécule:** a Finance app on the FR App Store and a French budget app launched on Product Hunt. — [App Store](https://apps.apple.com/fr/app/p%C3%A9cule/id6788741131); [Product Hunt](https://www.producthunt.com/products/pecule)
- **Reste:** "Reste: Budget & Prix Essence" (Finance). — [App Store](https://apps.apple.com/fr/app/reste-budget-prix-essence/id6820141588)
- **Grisbi / Grisbee:** Grisbi is open-source personal-accounting software; Grisbee is a French wealth-management fintech. — [LinuxFr](https://linuxfr.org/news/sortie-de-la-version-2-0-de-grisbi-logiciel-de-comptabilite); [CB Insights Grisbee](https://www.cbinsights.com/company/grisbee)
- **Soldo:** Soldo Software Ltd runs expense-card apps (Soldo, Soldo Family). — [App Store](https://apps.apple.com/fr/app/soldo-family/id1571315977)
- **Reliquat:** "Mon-Reliquat : budget" (Finance). — [App Store](https://apps.apple.com/fr/app/mon-reliquat-budget/id6759906972)
- **Cagnotte:** Leetchi, Lydia, Banana Split – Cagnotte, tricount and K'gnot all appear for "cagnotte" in Finance. — [iTunes FR](https://itunes.apple.com/search?term=Cagnotte&country=fr&entity=software)

**Verdict per name (trademarks unverified)**

| Name | Verdict | Main reason |
|---|---|---|
| Budgetor | free (stores) | no apps; .fr free; .com parked, .app taken |
| Jauge | risky | several "Jauge" apps (fuel prices, navigation, betting tracker); all domains taken |
| Reste | taken | "Reste: Budget" Finance app |
| Restant | free (stores) | no apps; .fr and .app free; descriptive |
| Pécule | taken | French Finance app "Pécule" |
| Tenir | risky | "Tenir les comptes" Finance app; effortful tone |
| Hebdo | risky | press association (Charlie Hebdo and others) |
| Sou | risky | store search noise; "sue" in English; domains taken |
| Plafond | free (stores) | no apps; .app free; descriptive; restrictive image |
| Filet | risky | several "Filet" apps; meat cut in English |
| Grisbi | taken | Grisbi software and the Grisbee fintech |
| Picaillon | free (stores) | no apps; .com and .app free |
| Cagnotte | taken | crowded generic finance term |
| Semainier | free (stores) | non-finance app named "Semainier"; .app free |
| Cap | risky | many "Cap" apps and brands |
| Pile | risky | a "PILE" game app; "piles" in English |
| Mesure | risky | Apple's built-in Mesure app |
| Juste | risky | an app named "Juste"; store search noise |
| Encore | risky | multiple "Encore" apps; possible Encore Capital conflict |
| Fil | risky | store search noise; Fil Bleu |
| Marge | risky | store search noise; Simpsons association in English |
| Dispo | risky | Dispo camera app; Dispo job app |
| Reliquat | taken | "Mon-Reliquat : budget" |
| Souffle | risky | wellness apps named Souffle |
| Lest | risky | an app named "Lest"; odd meaning |
| Soldo | taken | Soldo fintech |
| Septo | risky | sounds like Zepto and "septic" |
| Restia | risky | Restia restaurant POS |
| Kalme | risky | KALME app (Latvia); near-names |
| Weeko | risky | an app named "Weeko" |

### Inferences
- Competing budget apps cluster in this space in France: daily or weekly "envelope" apps (JourX, Jouro, BUDGT, Pécule). Store-name collisions are therefore likely to keep growing. Securing .fr/.app domains and filing an INPI mark early is advisable. (Inference.)

### Gaps
- **Trademark registers were not queried for any name**, because INPI, TMview and WIPO all blocked or required JavaScript. Next step: search manually on https://data.inpi.fr, https://www.tmdn.org/tmview and https://branddb.wipo.int in classes 9, 36 and 42, prioritising Picaillon, Budgetor, Restant, Plafond, Semainier, Encore and Cap.
- **Encore Capital / Cabot** is cited from general knowledge, not from a source retrieved here.
- **Google Play** was checked only through package IDs on the first page of search results. A same-name app with an unrelated package ID could have been missed.
- **Domain checks** show registration status only, not price. Premium or reserved names and the resale price of the parked budgetor.com are unknown.
- **Social handles and company names** (Instagram, TikTok, X, Pappers/Infogreffe) were not checked.
