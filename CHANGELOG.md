# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
the project uses [Semantic Versioning](https://semver.org/). From here on,
[Release Please](https://github.com/googleapis/release-please) writes the
`## [X.Y.Z]` sections automatically from Conventional Commits — don't edit this
file by hand.

## [2.0.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.40.0...v2.0.0) (2026-12-03)


### ⚠ BREAKING CHANGES

* paid plans, ads and the AI assistants are gone. The old SQL migrations for them stay because they are already applied. The deployed ask, ask-company, help and verify-purchase Edge Functions should be deleted from the Supabase project.

### Features

* add company members management screen with invite code generation and leave functionality ([a43023b](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a43023b938cb5741d29b5ab8a4d79d647553bf18))
* add ModeSwitchButton to handle application context switching between personal and company modes ([e67c6df](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e67c6dfc8f12e6a5a1b22c17812cf7bca6b2aa37))
* **calculators:** domain for the grocery and fuel calculators ([0fbbcd1](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/0fbbcd1e30df577f00f5c854434eea7de1d460d7))
* **calculators:** Grocery and Fuel screens with export to expenses ([ab3005e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ab3005e0b7b6190073b5fc52554fde6c1da6ad17))
* company categories (screen + controller) and entry category picker ([13d88c1](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/13d88c15bc12cce499b7e752873fb627dee120a0))
* **company:** calendar, AI assistant, archive company and reports with chart ([a8ac5e8](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a8ac5e8650f5afbb9b5e2edf1240c8ee565a71b1))
* **company:** category limits + projected cash flow ([68849f9](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/68849f91b2eaebc5524f01a23cc8e750f06286b6))
* **company:** company identity in the drawer (logo + registration details) ([4501d15](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/4501d15db2dffbbcfc15f301484e1d51dce431aa))
* **company:** drawer identical to the personal one (same chrome, company sections) ([9e2a7c5](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/9e2a7c5806e9d68dbf9f05b66895225d5fa3e15a))
* **company:** payment method + pro-labore on the entry ([1bee609](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/1bee6096551cec12ee4dd988f066fea5392bb589))
* **company:** recurring bills, DRE and fix for the Material bug in Members ([d622a19](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/d622a1914ce353f76eb438147b9dd6d9dbe736ac))
* **company:** role hierarchy, cost centers and approval flow ([367ab7e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/367ab7e14e4cabd3e59bbf041218551f78d4d8a1))
* **company:** run-rate (YTD) annual projection and ceiling warning ([e00e025](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e00e025c9cb7b1abb9c4b011b3111f180dd7b540))
* **company:** side menu + settings screen and Phase 1 review ([6fe209e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/6fe209e2e223cecbe39c607b4376bd2021a09114))
* **company:** tax engine (tax_rates) + CNAE — PR3 ([248569e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/248569e137db9138030efb66da082a6a14d138a6))
* edit company entries ([ea295e2](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ea295e297c3779eeefb2a60330e63a2bb2ec36db))
* gate company mode behind premium (create/join) ([900aa30](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/900aa302f002048d859c1ed4d811aa3bc337b985))
* implement company management system with multi-tenancy, invite codes, and localization support ([c10b22b](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c10b22bd91e4dc1eb383019732ad7ba5628326ef))
* implement CompanyShell with multi-tab navigation and transaction management ([d7d314f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/d7d314f7c1b0225ef20abdb2ab810c44de3c516b))
* initialize project structure with core features, localization, and dashboard UI components ([a1477ed](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a1477edbd7b18b7b00e5a90f283cec5de3d09136))
* invite company members by e-mail via Edge Function ([daf17fe](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/daf17fedc1cfba2baba0354b92525492e485cb20))
* make SaldoCerto free and open source ([e71eb39](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e71eb392a2dab81482dce3d5a605e6adb7dd3b70))
* offline mirror for company data (companies, categories, transactions) ([2947ff0](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/2947ff08254f6dda943e38a6effcf185561c0660))
* show company member emails in roster via identity RPC ([52ee234](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/52ee2342c986da9a298e5da66cf9aae563549b0f))


### Bug Fixes

* allow company owner to read own company so insert+RETURNING passes RLS ([a424318](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a4243183297e5c5103651598c01ed6685319eae8))
* **balance:** fix safe-to-spend, installment, rollover and pasted-amount calculations ([218b392](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/218b3920698b589f7c31d8b6b114fa194e0578ce))
* **card:** show the statement actually due between the turn of the month and the closing date ([e01946e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e01946e640b0ab71e72f757b786be76b6498f34d))
* **company:** align the revenue window with the annual projection divisor ([ef973b2](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ef973b29eac9776d20957a1e6ef2f30b3bf29c70))
* **company:** bill aging, confirmation on delete and month navigation ([65699bb](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/65699bb33e333d7ea8e3857f60ed0409243ccf61))
* **company:** separate overdue payables from overdue receivables ([784c63e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/784c63e51c2ce3cf7d9cbe8785bd828478a7b9f4))
* **data:** dispose the backup paste sheet's TextEditingController ([6758575](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/67585757cb49e08fc7fb0992c88177d982adac4d))
* **insights:** take rollover into account in the category limit alert ([09c8423](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/09c8423940cc89d87497d3a4be21ad82109f384c))
* make company roster resilient when identity RPC is absent ([f1560b0](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f1560b0cb1d2c2107c59a0900ddfb48a971ac55f))
* **notifications:** register the scheduled-notification receivers ([58922f3](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/58922f36f394c0cb983088f6fea1627097792c28))
* **offline:** queue no longer stalls or loses edits; sign-out clears the device ([40d701f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/40d701f1e1b3fc793c820eeee5302019c19ba1fd))
* **profile:** blank avatar when the name has a leading space ([f575881](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f575881ec4af111e0e65ec458aac1bc159c1af56))
* **recurring:** permanent recurring bill now has a start month ([174679f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/174679fc316237346ff6a0057ac2dc79bb79e1c1))
* **security:** plan, approval and members only change on the server ([291f2bd](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/291f2bd3d64a8c9096a66acd24af7da34b4392b7))
* **ui:** avoid overflow in label-and-value rows with large fonts ([ca559a8](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ca559a8211b7bb13a7090b25f6a01bddddf547cb))


### Reverts

* **db:** drop company_members_detailed function (undo 0032) ([84b0898](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/84b0898a7c0e2bc43f117638f6de50d5e666ee6c))

## [1.40.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.39.1...v1.40.0) (2026-07-17)


### Features

* assistant creates entries from natural language (with confirmation) ([618f399](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/618f39989ddc3187e6b4da4a035a20ff5a22c3ac))

## [1.39.1](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.39.0...v1.39.1) (2026-07-17)


### Bug Fixes

* require sign-in on the help edge function + RLS initplan for assistant_conversations ([282cb41](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/282cb4129302f545b9822c9137b76b8135a0a0ae))

## [1.39.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.38.0...v1.39.0) (2026-07-11)


### Features

* collapsible side menu (drawer) — search, groups, badges and dark toggle ([8bb0a46](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/8bb0a464f001fd1d9dbc3e50a6cfa11431bc16d6))
* collapsible side menu (drawer) with search, groups and dark toggle ([0bea84f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/0bea84f2152abf7fa8c15c344507df9be900e481))

## [1.38.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.37.0...v1.38.0) (2026-07-11)


### Features

* help AI suggests and opens the screen it mentions ([53e5712](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/53e5712e9ebe64a6b432238cd7fc993eeee9a788))
* per-category spending trend screen (6-month chart) ([67101d4](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/67101d47e3e3004660fe55fae70ed2fbdf3eda3d))
* balance widget on the Android home screen ([663a2f4](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/663a2f4022ae6ca1b8a5c6c44fe151162db3ef9a))

## [1.37.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.36.0...v1.37.0) (2026-07-11)


### Features

* unusual spending alert (3x the average) as an on-screen insight ([1f69400](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/1f6940010f7da1b2e5b9785562272bafcd301e9d))
* assistant — conversation context + robust advisor ([185de48](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/185de48c0bad001ca40588d67ab961c7888c23cf))
* robust advisor assistant (recommendations, how much to spend, suspicious data) ([7bab08e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/7bab08ece31947d176223b3715aa3c42904ec3d1))
* assistant answers in the user's language + renders Markdown ([be46a3b](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/be46a3b3c74a82277436a28d3bccf45d6c10a5fb))
* assistant answers about savings, account balances and goals ([2607915](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/2607915cd28a39f7b0d7c702ae94d43b4ebf81d2))
* app Q&A AI on the Help screen ([b93555c](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/b93555c1816e5e8eec9aba58e441a26da69ecccd))
* app help AI on the Help screen ([926dec8](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/926dec8af7427ae19b7b1716eeb43abb4e947124))


### Bug Fixes

* duplicate infoFixedBills i18n key (recurring bills) ([19e249a](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/19e249afc62f8da599a15943bb884798c0ff7c86))
* duplicate infoFixedBills i18n key (pt/en/es) ([cc4deb7](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/cc4deb729d604660ea98f1553de984b6fb2f7e50))

## [1.36.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.35.0...v1.36.0) (2026-07-11)


### Features

* assistant understands PERIODS (last month, year, last N months, month by name) ([f27c202](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f27c20218318df52709e702c41bbf3593bec7f7e))
* smarter assistant — expert persona + broad questions ([f7fa966](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f7fa966d8ae66838e4965dd3d53fdc76ef7ad305))
* robust assistant — any question becomes well-grounded advice ([32193c8](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/32193c8728452f0c57475a745ff87da5b2329ffb))
* robust assistant — any question becomes grounded advice ([25c8a47](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/25c8a474bf0b951ebb078ab1ace272e9812a287b))
* help (i) buttons on the home sections ([6e8e796](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/6e8e7962bf9bb2bb31d837d90657183aba408347))
* month projection card on the dashboard ([6f28dcc](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/6f28dccdc72d9101400d17c1a36246dcbc0db075))
* export transactions to CSV (Excel/Sheets) ([933a227](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/933a2273ad847cf58ef1b6a3428ce74f762e29ab))
* card statement reminder (closing and due) ([8ec180a](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/8ec180a66604d43772977e5be62abe5374fef16c))
* spring_bottom_sheet on sheets without a keyboard ([a6488b3](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a6488b32de19a82eae092d01b539daf60c474bf8))

## [1.35.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.34.1...v1.35.0) (2026-07-11)


### Features

* card — set the opening day when adding a card (open/close/due cycle) ([ead12b1](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ead12b1347527da2016a86d2654d14504c2a8d71))
* card — set the opening day when registering it (tied to the closing day) ([72d0dfc](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/72d0dfce2623f8cd037bc51ca032fac7e6460539))

## [1.34.1](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.34.0...v1.34.1) (2026-07-11)


### Bug Fixes

* suggestions overflow + setState-during-build in MainShell ([dd53aa2](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/dd53aa29e3ba76a9a653498d527b484668194dc4))
* assistant suggestions overflow + setState-during-build in MainShell ([ddf4f20](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ddf4f20a7c893a14bdfbe9a8c777ca2c437777c9))

## [1.34.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.33.0...v1.34.0) (2026-07-11)


### Features

* card shows open/closed statement + days until closing/due ([e4de131](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e4de1311ff32e33d941a018e9da6ace256130015))
* card shows open/closed statement + days until closing/due ([a7bda55](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a7bda551a49c8f142ab62abf0fd247ab280d87ca))

## [1.33.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.32.0...v1.33.0) (2026-07-11)


### Features

* assistant — 15+ suggestions in the lightbulb (0 tokens via keyword) ([fea7694](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/fea7694f946432b4fc9136ea00b091414b00d1fb))
* robustness (Phase 1) + MSLR AI assistant (Phase 2) + new home/UX ([7e9d46b](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/7e9d46bbe4785ff0c6c5f689fa8efbade365bf41))

## [1.32.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.31.0...v1.32.0) (2026-07-10)


### Features

* prepare transactions for automatic ingestion (source/external_id/synced_at) ([43a6759](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/43a6759024b9f9a487cf8679e6e88365336e18f4))


### Bug Fixes

* scope notification and privacy prefs per account ([fc34acd](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/fc34acd3f863524a71af9fce96da50d5798afdf7))

## [1.31.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.30.1...v1.31.0) (2026-07-10)


### Features

* **budget:** button to auto-suggest category limits ([f673aa2](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f673aa2e5e885c4dc3d967f5bd325138c673a889))
* **ui:** help (i) icons explaining concepts for non-technical users ([3050fde](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/3050fde5251cac0f4d51ae16ccf892164870b4be))
* **ui:** help (i) icons explaining concepts for non-experts ([2201007](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/220100782303c84a8c14d27dffe78ffba43fc0cc))
* **ui:** more help (i) icons and ignore devtools_options.yaml ([4452136](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/4452136685449e2fd7daea3ffc50989cccb0d11d))


### Bug Fixes

* **db:** ensure competence_date is never null (trigger) ([97ebff9](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/97ebff9a0587f8cf544d09f0dbec05668322a5e6))

## [1.30.1](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.30.0...v1.30.1) (2026-07-10)


### Bug Fixes

* **reports:** monthly totals by competence month, matching the dashboard ([ee92773](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ee92773ad05c7cde95451189737b3cce405c31ff))

## [1.30.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.29.0...v1.30.0) (2026-07-10)


### Features

* **transactions:** card statement competence for credit card purchases ([ee68abe](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ee68abe8bdae899277da206a13d7c3d784bee778))


### Bug Fixes

* **finance:** fix the rules for buckets, savings, week, interest and income ([cfa9a44](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/cfa9a44e68d937b7f89975a6c29c6239ce4d2650))
* **insights:** 50/30/20 base uses recurring income and rounds percentages ([985ffea](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/985ffea598bc7c014038de50913ed67e84d01a8e))

## [1.29.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.28.1...v1.29.0) (2026-07-10)


### Features

* **analytics:** tutorial funnel telemetry (Firebase Analytics) ([c50ad4b](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c50ad4b8e653cd12c018ec316d6df7ad3eb81acf))
* **budget:** 50/30/20 uses the month's total income as its base ([ce0ae84](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ce0ae843afdb869494e1996e093a16b0fdbabc72))
* **calendar:** option to collapse the calendar (small screens) ([0db5a40](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/0db5a408796e756ba7c7d04bca2c9e112f053e37))
* **goals:** goal deposits count as savings in 50/30/20 ([754b4d0](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/754b4d03ddb58d97b1ccb1d46afcf2fe907defd5))
* **insights:** 50/30/20 buckets and savings rate in the assistant ([e290588](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e290588db5c12dc2f96396e83bfd4df0adfa1abe))
* **onboarding:** "Getting started" checklist on the dashboard ([c723baa](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c723baa9c3c185fd596b6dae6e5a38f4741924c4))
* **transactions:** installments with interest ([f001860](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f001860e45e793ef89b5036d595f30e115552417))


### Bug Fixes

* **finance:** assistant and trend chart with the real cash flow ([994f8a9](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/994f8a9051c19ac4fea08ba68fc3b12b0307c11b))
* **money:** parseAmount no longer treats a decimal point as thousands ([61dda1a](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/61dda1a1005b8f338895d3f673ca3a6990764a20))

## [1.28.1](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.28.0...v1.28.1) (2026-07-08)


### Bug Fixes

* **auth:** isolate data per account when switching users on the same device ([0f41b50](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/0f41b50ff2bfc9820f6ff7522eaf73ed3cb39bed))

## [1.28.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.27.0...v1.28.0) (2026-07-07)


### Features

* **goals:** goals with a target date + suggested monthly deposit ([4450330](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/44503306d632992a70f6023985d95a1128293f9b))
* **transactions:** quick entry (favorites + quick actions) ([c32236e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c32236e0858d94caa9ba944fe5a0fec9a6dd27fc))

## [1.27.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.26.0...v1.27.0) (2026-07-07)


### Features

* **cards:** card statement by cycle + pie chart improvements ([0bbb94f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/0bbb94f52e87a4f01ee084e4a4385e71e9066d83))
* **cards:** card statement by cycle + pie chart improvements ([928c66c](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/928c66c0eac569a9eda10a743ca9cca0d729d627))
* **data:** local JSON backup and restore ([8cbccdb](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/8cbccdb79a192dcfe16c2bba3bb8e9836e45a4f6))
* **goals:** emergency fund (N months of expenses saved) ([30e8229](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/30e822907502ff39d9f97104bf015ad3405f5c1c))
* **reports:** spending by tag report ([8bef698](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/8bef698c9da882a324ec53a1869cf6001d2e7d97))
* **reports:** annual recap (your year in numbers) ([3e49ef2](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/3e49ef2b9169940ad1a36c6d7c3d8f1bc9c1590e))

## [1.26.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.25.0...v1.26.0) (2026-07-07)


### Features

* **transactions:** compact filter, hide tags, text and last installment ([8e0c031](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/8e0c03144f2c8cae3d7e859450beba6e4b03cba5))


### Bug Fixes

* **transactions:** display as an exclusive pair, full text by default ([514150f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/514150f8bdfa6748fbf7f3e53f92d9b654e9cd81))

## [1.25.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.24.2...v1.25.0) (2026-07-06)


### Features

* **budget:** foundation of the 50/30/20 method (model, migration, logic) ([bd82a64](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/bd82a6484cd2d578bf3967efa68a71c447fdd3b2))
* **budget:** onboarding, invite and toggle for the 50/30/20 method ([a1f9370](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a1f937010708ef5f8c2adc8d170e15dbf8e5a7d4))
* **budget:** 50/30/20 section on the dashboard + bucket picker in the category ([76d42b8](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/76d42b822acd7bc32c87d99bb2ae5d4f164e99cc))


### Bug Fixes

* **budget:** offer the 50/30/20 invite to existing users too ([bc7b62c](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/bc7b62c7c79f4969b37b78c0a466c32ad21b6109))
* **onboarding:** give the 50/30/20 Savings category its own color ([c58fc86](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c58fc8689bcfe1675cb63f48b796a6f0753316a0))

## [1.24.2](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.24.1...v1.24.2) (2026-07-05)


### Bug Fixes

* fix budget consistency, a report leak and UX blockers ([1fdd152](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/1fdd152866413373fa73ce1dead7bfe87897845b))

## [1.24.1](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.24.0...v1.24.1) (2026-07-05)


### Bug Fixes

* **auth:** reload data when switching accounts (chart with stale data after sign-out/sign-in) ([80dc867](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/80dc8676c6d771c74dd05b92bade5a08a2c14a2a))
* **insights:** assistant tip and 'success' insights follow the accent color ([674a977](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/674a97775cd9d510045ee5c927ce9ac1e814d12e))

## [1.24.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.23.0...v1.24.0) (2026-07-05)


### Features

* **dev:** debug-only plan override (FORCE_PLAN) to test premium without Play Billing ([63638e3](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/63638e3cc8da06a15a8bbd8522f5e75a759343c0))

## [1.23.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.22.2...v1.23.0) (2026-07-05)


### Features

* add LoadingView, ErrorView, and EmptyView widgets for consistent state handling ([4bec517](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/4bec517aaa3e0c8eb8cd6c8ecddff87f0f47c9e3))
* **auth:** e-mail confirmation opens the app already signed in (emailRedirectTo) ([4649472](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/4649472228b8fb5594802efda566e831df0e6e6e))
* **auth:** password visibility toggle, confirm password on signup and biometrics offer on first access ([2e3909a](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/2e3909a34e5d12a9a2a373335c6b1c54e0d7faa5))
* **docs:** e-mail confirmation page + favicon on every page ([f73c19a](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f73c19a3963947dfe65724da0b2d83514782a9a5))
* **profile:** edit the name in the drawer and require a name in onboarding ([dc90db0](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/dc90db078d946ea28bbd88249d687f6f5a608968))


### Bug Fixes

* **auth:** fix 'session expired' on first sign-in (had to tap try again) ([9a555a3](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/9a555a358e3cbcd9c09a1b6ba437e33c2301f62e))
* **profile:** don't open the keyboard by itself when editing the month's salary ([76ecbcc](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/76ecbccb6cd5fadf7581b4bf08657f2a21dfb3e0))

## [1.22.2](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.22.1...v1.22.2) (2026-07-05)


### Bug Fixes

* **plans:** Pro's own message and hide the no-ads card for Pro subscribers ([6d02213](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/6d022139d03d3ed5e0205e4edab4024bba868e4c))

## [1.22.1](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.22.0...v1.22.1) (2026-07-04)


### Bug Fixes

* **docs:** fix the deletion card contrast in dark mode ([bad2f97](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/bad2f97a8b657dc371e7e394911d5a02c9f15671))
* **docs:** fix the contrast of the deletion card in dark mode ([4335700](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/43357005d9d294342dc1fecf5cdd1bd208a9ed7c))

## [1.22.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.21.0...v1.22.0) (2026-07-04)


### Features

* FAQ on the plans page, realistic Pro roadmap and remove the restore button ([2e9ca2e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/2e9ca2e9272ace00739589de62ab5c1ea20c5d72))
* content-aware loading skeletons with crossfade ([78d6ba9](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/78d6ba99c88aeab85b54fb7e4223e1d637552e21))


### Bug Fixes

* fix the home skeleton (duplicate month bar, gap and width) ([768d41c](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/768d41c1f5d503cee90ab0ea441cc7fd0698574b))

## [1.21.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.20.0...v1.21.0) (2026-07-04)


### Features

* implement localization support and appearance settings screen ([ae20ea0](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/ae20ea0da16ada96e32b2e112fd278ba4ebcc296))
* Pro feature - app accent color ([9a06a26](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/9a06a26e06c0fdb5a4c2e5c9a0208188bb365ec7))
* server-side purchase verification (optional, anti-fraud) ([db0e7b1](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/db0e7b175dd000992b68dd2f9ea2d40a2cd883a1))

## [1.20.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.19.1...v1.20.0) (2026-07-04)


### Features

* add navigation drawer with secondary app pages and user profile section ([f5ee76c](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f5ee76c99088bf18df461a9992b6510a799400fd))
* ads (AdMob) + premium version to remove ads ([91fea5e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/91fea5ea49e7ef63a210a989ceeb318ad2a07c13))
* crash reporting via Firebase Crashlytics + Pro tier (R$9,99) ([f8faa75](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f8faa75dcb44547269b1b85d8ca0b7ea4c00ab37))
* implement internationalization support and add dashboard, settings, and subscription UI components ([7a4d1ff](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/7a4d1ffc9cc686d065bdabfc8f8980ac1e303244))
* implement subscription plans and localize the application with new Settings and Plans screens. ([b6a4965](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/b6a49651895c838279d312ff2a000d0400a5d93c))
* implement user plan persistence in profile domain, repository, and database migration ([4589eae](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/4589eae47a00a184df69a8e209422364bb97368f))
* plans page as a sales page + shortcut in the side menu ([77dcc1f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/77dcc1f1886b497e22516bda78163aeb0f22659c))
* server-side plan (profiles.plan) + launch.json runs on the phone ([cd71cdd](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/cd71cddfc38f2296f825e44b1f4c80b56e1cb1f4))
* sales upsells (post-onboarding intro, dashboard card, golden Pro) ([3851422](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/385142257697362de11eb13e2a5c78a077e9aaa4))


### Bug Fixes

* **db:** harden delete_user() to guarantee data deletion (0012) ([c2e90ec](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c2e90ece8780400937cf0f46e58c8cfcab90b194))
* **notif:** due-date reminders for days 29-31 on the right day ([d421c04](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/d421c045b77bea32525198a13d35a63692eb7ec0))

## [1.19.1](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.19.0...v1.19.1) (2026-07-04)


### Bug Fixes

* **android:** declare the INTERNET permission in the release manifest ([4e03bf7](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/4e03bf762a97c75d4027a7a51321d054a34b3a7c))

## [1.19.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.18.0...v1.19.0) (2026-07-04)


### Features

* per-screen tutorials persisted in Supabase ([a916d2d](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a916d2d569b4f486ae149e1bf0cad1444856ea97))


### Bug Fixes

* bugs from the 2nd audit (app lock, alerts, export, spinner) ([39c9350](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/39c93504f79c3f900a02b3fbf4606867ca5404f0))
* bug fixes, chart carousel on the home, cleanup and tests ([6b9d5ff](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/6b9d5ffe0f816ef891a7b88c2ad329836086bf40))

## [1.18.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.17.0...v1.18.0) (2026-07-03)


### Features

* offline-first with a local mirror and sync queue ([2a5a1f9](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/2a5a1f908ded1cd689898f9ab85bf44ca86d4f8a))
* offline-first with a local mirror and a sync queue ([607b7d0](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/607b7d01e6e2398c36d4807f5ea3adc7d14abbc0))

## [1.17.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.16.0...v1.17.0) (2026-07-03)


### Features

* add tags/labels to transactions with filtering ([bbbfc8b](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/bbbfc8b368d3e175590a90784cbec0c6ef54a07b))
* add tags/labels to transactions with filtering ([982a532](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/982a53250ed014074875d6882357ada79d0c7a12))

## [1.16.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.15.0...v1.16.0) (2026-07-03)


### Features

* add global error boundary and quick-add home shortcut ([9d9c398](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/9d9c3987cc27d591573eaf692231a0549353241f))
* add opt-in per-category budget rollover ([fdc4232](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/fdc4232b75c13135cac647313c274451e565282e))
* show real all-time balance per account ([308fc24](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/308fc2411fe62caa8e47ebf76237835702cf270c))

## [1.15.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.14.0...v1.15.0) (2026-07-03)


### Features

* add interactive first-run tutorial with showcaseview ([a1308c7](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a1308c7095a3eb2f8040d3bc770e228ddd859a7e))
* add notifications step to onboarding ([c43a8d5](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c43a8d5847948195aeb33b4f0c7135e6f56a712e))
* add privacy policy documentation page ([94d3dfd](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/94d3dfde3d8647f2f33f15d7b3b621e8b3e10b09))
* add web platform support and include showcaseview dependency ([4e2690d](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/4e2690d615405524dc576e96b89a6b48c38948b0))
* implement tutorial_provider to track and manage initial app tour state via SharedPreferences ([19c1cd0](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/19c1cd0caf65cbcc5348c521b0a3b6dcb2da0eaa))
* multi-screen guided tutorial with navigation and skip controls ([59e3d8e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/59e3d8e015179b1b9bba748a692f19963a14bbe5))


### Bug Fixes

* prevent language and currency dropdowns from overflowing settings card ([92b70bc](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/92b70bce4da70cec3ecb1f965b1ac3ce49ca882d))

## [1.14.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.13.0...v1.14.0) (2026-07-02)


### Features

* add insights_controller to calculate and provide financial analysis insights ([1ffe319](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/1ffe31924aa7043bde9551e1431bad61d5268a44))
* **i18n:** localize auth, home/nav, dashboard and transactions ([8e2cff6](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/8e2cff6bb2dfa1e2fc71e7df0b274249d761039f))
* **i18n:** localize context-free strings (notifications, exports, seeds) ([f31805b](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f31805b722d29e3fc4158a2ec8cdfba12880dc74))
* **i18n:** localize error messages across all locales ([94ea5d3](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/94ea5d3f28b75006e13a0eeaf8c6471e8d4a807d))
* **i18n:** localize onboarding, budget, recurring, accounts, goals, profile ([2c8f486](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/2c8f48657a410b50d9db4d5787ab03064d1d006f))
* **i18n:** localize reports, calendar, insights, search, about ([fd330b7](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/fd330b702ddaba8a786c5bf80628ef2730fcfe41))
* implement core feature screens, localization support, and dashboard widgets ([a2ae827](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a2ae827c63f90654b0c55e5f959b5fce13d25682))
* set up i18n (pt/en/es) and localize the Settings screen ([10a19e1](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/10a19e1ef646b75f45fe9504e496301bea381b80))

## [1.13.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.12.0...v1.13.0) (2026-07-02)


### Features

* account deletion and in-app password change ([fab87fc](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/fab87fc18299760edea9e223e86a64d364a875a0))
* add privacy policy link (Play Store requirement) ([c97ac6e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c97ac6ee05243513312d804d89098c9730559abe))
* editable installment plans, linked transfers, custom wallet icons ([a44e11e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a44e11e053478133c8b1fc914705a4c901a1550f))
* implement local notification service and add domain logic tests for accounts and transactions ([0a0c28f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/0a0c28ff36c9a901ef1de1d2b4df383e3ebce4a2))
* implement local notification system for bill reminders and budget alerts ([fcebf8d](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/fcebf8d8756a4306c2cdedee7503429f5a863c10))

## [1.12.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.11.0...v1.12.0) (2026-07-02)


### Features

* add AuthScaffold widget with animated entrance and branded layout ([f56572e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/f56572e182a3f8d41e403989d618d283664ce872))
* add AuthScaffold widget with animated entrance and branded layout for auth pages ([a374651](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a37465134c2f5fbff4f68fad55a7dfdb9ad13d64))
* add platform-specific icons and launch assets for Android, iOS, and Web ([9f4dd09](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/9f4dd09e9f1f51d78fc917c2b33aa89fb663098f))
* add project assets and update README with documentation and visual improvements ([e3e66bb](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e3e66bbfdffc8597eb1ea5a9866ea02ec26f550a))
* implement core feature screens, controllers, and MonthRange utility with unit tests ([8496e78](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/8496e78a0f90ade85ccc7811fa80725048cae68c))
* implement interactive spending category pie chart and register asset directory ([1a097e2](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/1a097e2302005963618939b302bf0f68d51bec08))

## [1.11.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.10.0...v1.11.0) (2026-07-02)


### Features

* implement app drawer with user avatar and placeholder profile screen ([d4433a9](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/d4433a96e8048e0885bf8184d5fe80b32e38f024))
* implement app main shell for tab navigation and add user settings screen ([9469951](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/94699517a6cd5b7ba7b164f53b7bccb833bd72bc))
* implement bottom sheets for creating and editing accounts and budget categories ([beac855](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/beac85503d4d6b30e5ff9c9b4fbd56786d85ddbe))
* implement core UI components, main navigation shell, and onboarding setup flow ([8e80994](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/8e80994dba505efa7c68bba55f3c039d573178f5))
* implement dashboard and feature screens with budget, credit card, and utility widgets ([3f99fc2](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/3f99fc230179a62c3cded00cdcbe0fc82d8953fb))
* implement dashboard screen with smart assistant insights, privacy toggling, and period-based spending summaries ([c12dcf0](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c12dcf0558a0436f00ef39b8eeb6092a352c40c4))
* implement goals overview screen with progress tracking and estimation logic ([99089d3](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/99089d330108a9067200abbb1e2e76422e5178c7))
* implement insights screen, transfer sheet, and calendar screen UI components ([d58f31e](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/d58f31eb9632b79017b52853255f01202fbd8855))
* implement notification system with user preferences and settings screen UI ([900e013](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/900e013a644bcb1e03dd0e8ab038e21f25445d80))
* implement transaction data repository and primary UI features for insights, accounts, search, and navigation. ([be422c2](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/be422c26d1fbd976539a228375e16a7c1e8413e6))
* implement UI for savings goals management screen with progress visualization and projections ([e753aef](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e753aef2ea311c54e655748126b7075b997e66b3))
* implement UI layer including reusable state views and initial feature screens for budget, transactions, and app info. ([3fe8742](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/3fe874278ec9e0a83f8dc3c058243de546274e01))
* implement UI screens and reusable components for accounts, dashboard, profile, and goals features ([1969213](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/1969213f5a667df41f1e12a01c127cf8e9fd67ce))

## [1.10.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.9.0...v1.10.0) (2026-07-02)


### Features

* add core utilities, error handling, and authentication repository structure ([df88458](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/df884580b494365051b114e556c3d8e6ae35a0b4))
* **transactions:** add search and type filters to transactions screen ([547fdbb](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/547fdbbff48b58957bed5e104cecf916b3a51a71))

## [1.9.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.8.1...v1.9.0) (2026-07-02)


### Features

* **transactions:** add search and type filters to transactions screen ([547fdbb](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/547fdbbff48b58957bed5e104cecf916b3a51a71))

## [1.8.1](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.8.0...v1.8.1) (2026-07-01)


### Bug Fixes

* highlight the delete button with a destructive color ([e2ca1fb](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e2ca1fba310d907ec51a3bd5830a64eca14c8bde))

## [1.8.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.7.0...v1.8.0) (2026-07-01)


### Features

* polish the drawer (tinted icon chips, sections, distinct Sign out) ([c585a64](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c585a64a3200bd9c043e811e94e359d8f424d96b))
* redesign login and add motion across the app ([b6a3c7d](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/b6a3c7ddc4b56bbc48382832c78bb64caa5c3b86))


### Bug Fixes

* bugs found in full review ([7a11361](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/7a113611d5eece89195445e2760bf5c8b6d2e0cf))

## [1.7.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.6.0...v1.7.0) (2026-07-01)


### Features

* card closing-cycle invoice, edit transaction, password recovery ([5696f2d](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/5696f2d78a7bae5d7ffb641c962266fca559fd70))

## [1.6.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.5.0...v1.6.0) (2026-07-01)


### Features

* show credit cards on the home; polish transaction/wallet UI ([561fcbf](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/561fcbf7e0ee7320e1d6d4590d2906a96f1989c2))


### Bug Fixes

* correctness issues found in review ([9d3a4a3](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/9d3a4a3b33386ac2500f93937a807c22b46b400a))

## [1.5.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.4.0...v1.5.0) (2026-07-01)


### Features

* accounts/wallets and credit cards ([a29699b](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/a29699bad57a9455631d77c9b72d8da04a23458b))

## [1.4.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.3.0...v1.4.0) (2026-07-01)


### Features

* bill due-date reminders (local notifications) ([6ebed34](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/6ebed3428dd4b5f5e38f08d067b47814098c00f2))
* reports screen with 6-month trend and CSV export ([7ef1f01](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/7ef1f01f89e194ac2716793c8ca0947102e1639d))

## [1.3.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.2.0...v1.3.0) (2026-07-01)


### Features

* recurring bills can be permanent or period-bound; safer UI ([5d8a1e4](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/5d8a1e47016274dbf30595514456957dfc6b432c))

## [1.2.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.1.0...v1.2.0) (2026-07-01)


### Features

* budget counts fixed bills per category; weekly/daily spending ([c63b98d](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/c63b98d48f8e0314253bed8576b0265752ce2138))
* editable salary, subtract fixed bills from balance, show all budget categories ([172f11f](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/172f11fd95a6fb92c23e2d1ee5d529b277afec58))
* hamburger menu with Profile, Settings (theme), About ([701e347](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/701e3478b6536e7363294aaf09dd93f441111dc6))
* installment purchases spread across months ([d049c26](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/d049c260c853e4362e0259749467a7909160f92f))
* native Google sign-in on mobile (no leftover browser tab) ([389fc22](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/389fc22e00662347b8292e4d6d9db41afc91e81f))
* savings goals ([9317f29](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/9317f29277743f4d99a6ce8177db186fea84e714))

## [1.1.0](https://github.com/Franklyn-R-Silva/SaldoCerto/compare/v1.0.0...v1.1.0) (2026-07-01)


### Features

* add structured logging with the logger package ([e4ad206](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/e4ad206750224b1440c6c68ba9dc0ae0844be3c2))
* automatic versioning with release-please and in-app version ([1538608](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/1538608bb06770936afecc0f266aedb1ec9df093))
* load runtime config from .env via flutter_dotenv ([360771a](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/360771ae0b009cd404cb3155a25e5eb6f4f90681))


### Bug Fixes

* prevent keyboard overflow in bottom-sheet forms ([952eb13](https://github.com/Franklyn-R-Silva/SaldoCerto/commit/952eb13a76ef367b2a4824ba8be59ba9845da02e))

## [1.0.0] - 2026-07-01

### Features

- First version of SaldoCerto (Flutter + Supabase).
- E-mail/password and Google sign-in (Supabase OAuth).
- Onboarding: set the monthly salary and the starting categories.
- Budget by custom categories with a monthly limit.
- Entries (expenses and income) by month, with deletion.
- Monthly recurring bills.
- Dashboard with the balance, a spending-by-category chart and budget progress.
