# Share2 Money: Flutter build plan

Approved 17 Dec 2026 · building step by step.

**Progress:** step 0 done (17 Dec): theme, fonts, five tabs, + sheet, strings, empty database v1. Step 1 done (17 Dec): money core in `lib/money/`, 116 tests passing; HTML numbers checked by running its functions in Node. Step 2 done (17 Dec): Stall setup, Tonight (start, pack up, several stalls, past midnight), night detail, bought stock, Report, Stall calendar and month conclusion, sample stall; database version 2 with a migration test; 131 tests passing. Not yet: showing your QR picture to customers (needs a photo picker, planned with step 5). Step 3 done (17 Dec): split bill with typed items and the sample receipt, shared dishes, printed or rate charges, payer never loses, saved bills with frozen working, WhatsApp messages, mark paid, history and search, friends owe you / you owe on Money; database version 3 with a migration test that keeps stall data; 156 tests passing. Receipt scanning waits for real receipt photos. Step 4 done (17 Dec): add spending by hand, CSV and PDF statement upload (password-locked PDFs too) with a review list and duplicate check, sample statements, Money tab, all transactions, The numbers (facts only), Money calendar, daily limit settings; database version 5 with migration tests; REVIEW.md fixes; 233 tests passing. Statement photos wait for step 5's on-phone text reading. Step 5 done (17 Dec) except TNG screenshot reading: stall QR rows pulled from uploaded statements, a QR payments screen to check business or personal, add a QR payment by hand, the duplicate check across all of them, decision B used as the default; database version 6 with migration tests; 248 tests passing. Step 6 done (17 Dec) except what needs your accounts: backup and restore of every record, CSV export of transactions and stall nights, optional PIN and fingerprint lock, crash handler with a Crashlytics placeholder, 200% text checks for the new screens, privacy policy and Data safety drafts in docs/; database version 7 with migration tests; 274 tests passing; debug APK builds. Me screen finished (17 Dec): show my QR to customers, theme, your data with delete all records; database version 8; 285 tests passing. Day-by-day progress is in PROGRESS.md.

The old HTML app is now in `reference/`: `index.html` is the main app and `split.html` is the bill splitter it opens. This plan copies their features, flows and money logic into the Flutter app described in `Claude.md`. It fixes the money bugs I found in the HTML instead of copying them, and changes what the rules in `Claude.md` require.

## 1. Where things stand

- Flutter 3.41.9 (Dart 3.11.5) is installed, so `flutter analyze` and `flutter test` run here.
- `flutter doctor` flags the Android toolchain: the SDK command-line tools are missing, so it can't confirm the licences. This may stop builds for a phone. Steps 0 and 1 don't need a phone.
- The folder isn't a git repo yet.

## 2. The app, screen by screen

Tabs are fixed as in `Claude.md`: **Stall · Money · + · Calendar · Me**. The HTML's "stall / my money / both" chooser goes.

Every money result shows a one-line working right under it, for example `Untung RM84.50 = cash RM120.00 + QR RM60.00 − costs RM95.50`. The full breakdown opens on tap.

- **Stall.** Main: tonight only. Start (place and starting cash remembered) → Selling (your QR) → Pack up (cash now, QR total, paid from the box; one question on each page) → Profit or Loss. On tap: number sold, stall fee and cash taken; another stall tonight; payments to check; last nights; a night's full working; Report (best spots, 4-week trend, stock in use); show my QR to customers.
- **Money.** Main: what you spent this month, and Add spending (the amount, then one tap on what it was for). On tap: all transactions (search, change category, leave out, delete, fix one typed by hand); where it went and "The numbers"; statement upload; split bills and friends owe you.
- **+.** One sheet: Add spending, Split a bill, QR payment, Bought stock, and one link for reading a statement or TNG screenshots. Start and Pack up are the gold button on Stall.
- **Calendar.** Main: a Stall / Money switch over one month, with the month's one number on top and the day tapped at the bottom. Stall: green untung, red rugi, grey rest day. Money: green big money in, orange normal, red over the daily limit. On tap: a day's detail; the full month breakdown; what the colours mean.
- **Me.** Main: name and stall details (name, product, places and stall fees, QR picture). On tap: daily limit, salary threshold, theme, backup and restore, PIN or fingerprint lock, privacy policy, delete data, Pro (later).
- **Split bill** (from + or from Money). One page at a time: the receipt (scan, photo, type items, or one shared drink), tap who had what, who pays what with the working. On tap: names; service charge and SST; send on WhatsApp; mark paid; history.

All text lives in one strings file, in the same BM-English mix as the HTML (untung, rugi, Selamat berniaga!), so a full BM version can come later.

## 3. Code layout

    lib/
      money/     pure Dart, no Flutter: read and format sen, share out sen, split bill,
                 stall night, stock spread, month report, spending and calendar colours,
                 categories, business/personal guess. Each returns the number and its working.
      import/    statement PDF and CSV parsers, receipt parser, TNG screenshot parser
      data/      Drift database, tables, queries, migrations
      features/  stall/ money/ calendar/ split/ me/ add/
      app/       theme (purple #2e1452, gold #d4af37, cream), router, strings
    test/        mirrors lib/
    reference/   the old HTML, read-only

Packages: flutter_riverpod, go_router, drift (with drift_dev and build_runner), google_mlkit_text_recognition, image_picker, file_picker, pdfrx (reads PDF text on the phone; free and open source), share_plus, url_launcher, local_auth, flutter_secure_storage, firebase_core and firebase_crashlytics, intl. The fonts (DM Serif Display, Plus Jakarta Sans, Inter) are bundled so they work offline.

## 4. Data

Drift tables. Money is always integer sen. Percentages are basis points (6% = 600), so no doubles anywhere.

- `transactions`: date, description, amount_sen, in or out, category, bank or e-wallet, how it came in (hand, CSV, PDF, photo, sample), left out of totals
- `places`: name, stall fee
- `stall_nights`: date, resting
- `stalls`: night, place, run by, float at start and end, number sold, stall fee, cash for supplies, cash taken
- `qr_payments`: date, time, description, amount_sen, in or out, source, guess and reason, your decision, link to a statement row, link to a stock buy
- `stock_buys`: date, name, cost_sen, nights it lasts
- `bills`, `bill_people` (one marked as you), `bill_items`, `bill_taps`, `bill_shares` (each person's amount and working, frozen when the bill is saved, and paid or not)
- `settings`: name, daily limit, salary threshold, theme, lock, stall name and product, QR picture

Every schema change gets a version bump, a migration and a migration test.

## 5. Money logic

### Copied as is

- Cash sales = float at end − float at start + cash for supplies + cash taken
- Business QR in for a night = the bigger of the QR total typed at pack up and the single payments, never both added
- Night profit = cash sales + business QR in − (stall fee + cash for supplies + business QR out + stock share)
- Bought stock: cost ÷ nights, charged to the next selling nights from the day it was bought
- Two or more stalls in one night: QR money and shared costs are split by number sold if every stall entered it, otherwise by cash sales
- Month conclusion: profit, profit per night, and per item sold (price, cost, profit)
- Best spot = total profit at a place ÷ nights there. Trend = sales in the last 28 days vs the 28 before
- Split bill: one dot per unit. A shared dish is divided by the people sharing it, and left-over sen go to the first to tap. Printed service charge and SST are shared by how much each person ate; food nobody has tapped keeps its own part until someone does
- Daily limit (auto) = 70% × (average income − average fixed bills) ÷ 30. Red = spent more than that, not counting rent and bills. Orange = spent up to it. Green = salary day
- Business or personal guesses for QR payments, category keyword rules, duplicate check on import

### Bugs I'll fix, not copy

I ran the HTML's own functions in Node to confirm 2, 7 and 8. The rest come from reading the code.

1. **Packing up after midnight.** Tonight only looks at today's date. A stall started at 7pm and packed up at 12:30am drops off the Tonight card, so it can't be packed up there, and the night has no result until you fix it in the calendar. Fix: a night belongs to the date it started and stays on Tonight until packed up. QR payments between midnight and 4am count toward the night before.
2. **Costs on rest days vanish.** A business payment on a day with no selling is left out of the month. RM30.00 of ice paid by QR on a rest day leaves the month's costs at RM0.00. Fix: count it on that day and in the month.
3. **QR counted twice.** A payment added from a TNG screenshot and again from the e-wallet statement is counted twice, because the duplicate check only knows statement rows. Fix: match on date, amount, in or out, and time across both, and ask you.
4. **"Friends owe you" is wrong when a friend paid.** It adds up every unpaid share, so your share owed to a friend shows as money owed to you. Fix: mark which person is you, and show "You owe" when someone else paid.
5. **Ticking "Not selling this day" deletes that day's stall records.** Fix: keep them, just hide them.
6. **The spending chip compares part of this month with all of last month,** so on 3 December it shows a huge drop. Fix: compare the same number of days.
7. **Left-over sen can go below zero.** Stock spreading and multi-stall QR give "the rest" to the last night or stall: 2 sen over 4 nights gives 1, 1, 1, −1. Only tiny amounts hit it, but one shared allocator for all sharing (bills, stock, stalls) never goes below zero and always adds up exactly.
8. **Keyword rules match inside words:** Disney Plus → Transport, "current account" → Rent & home, DigitalOcean → Bills, "service tax" → stall supplies. Fix: whole-word rules in one table, with tests.

### Porting traps, each with a test

- Amounts you type are read straight into sen, never through a double.
- One rounding helper. JS rounds −2.5 to −2 and Dart to −3, which would change "per night" on a rugi month.
- Dart's sort isn't stable, so ties when sharing out left-over sen are broken by position on purpose.

### Decisions for you

- **A. Split bill rounding (decided 17 Dec).** The payer never loses money to rounding, and comes out at most RM0.01 ahead. The HTML could leave the payer RM0.04 short. Service charge and SST are worked out once for the whole bill, so shares always add up to the bill total. The payer pays their exact share rounded down; everyone else shares the rest, each within 1 sen of their exact share.
- **B. Stall money inside Money.** A TNG payment that is a stall sale also shows as your personal income when you upload the e-wallet statement. I suggest that once a payment is marked business, Money leaves it out of your totals and labels it "Stall".

## 6. What the rules change

- **No AI in v1.** The HTML asks Claude to read receipts, statements and TNG screenshots, to write the money check-up and the month summary, and gives 5 free AI uses a month. The rules allow no AI keys in the app, and paid AI only in Pro. So:
  - Receipts and TNG screenshots: ML Kit text recognition on the phone plus our own parsers. You check the result before it's saved.
  - Statements: PDF text read on the phone (password-locked ones too), CSV, and photos through the same text recognition.
  - Insights: "The numbers" cards and the month conclusion, worked out on the phone.
  - Pro (a server with capped AI, plus Play billing) is a later step.
- **No earnings promises.** The trend card's advice ("Demand is growing. Bring more stock to your best spot.", "Try a new flavour or a promo.") goes. It shows facts only: `Sales up 18% on the 4 weeks before: (RM2,400.00 − RM2,034.00) ÷ RM2,034.00`. Any Pro AI prompt will forbid promises too.
- **Backup is free.** The HTML kept export behind Pro. Backup and restore is a release must-have, so it's free: a full backup file, plus CSV of transactions and stall nights.
- **2 decimals in the calendar.** The HTML prints whole ringgit in calendar cells (84). Seven columns can't fit RM84.50 at large text, so a cell shows its colour plus a small mark (+ or − for untung or rugi, ! for over the limit) that also works for colour-blind users. Tapping the day shows the amount.
- **Offline, low-end phones, large text.** Everything runs on the phone. Photos are shrunk before reading. ML Kit carries only its Latin-script model, which covers BM and English. Screens are checked at 200% text size.

## 7. Build order

Each step ends with `flutter analyze` and `flutter test` passing, and I check in with you before the next.

0. **Set up.** Create the Android project in this folder (`Claude.md` and `reference/` stay), lints, folders, theme and bundled fonts, the five tabs as empty screens, an empty database (version 1), the strings file.
1. **Money core and tests.** All of section 5 in pure Dart. The expected numbers come from running the HTML's own functions on the same inputs, so the port provably matches. Each fix gets its own test.
2. **Stall.** Setup, Tonight (start, pack up, several stalls), a night's detail, bought stock, Report, Stall calendar and month conclusion, sample stall.
3. **Split bill.** Typed items and the sample receipt first, then receipt scanning. Shares with working, WhatsApp, mark paid, history, friends owe you or you owe.
4. **Money.** Add by hand, CSV and PDF import with a review list, categories, Money calendar, The numbers, all transactions.
5. **QR payments.** TNG screenshots, pull from e-wallet statements, business or personal review, the duplicate check across both.
6. **Release must-haves.** Backup and restore, PIN or fingerprint lock, Crashlytics, a large-text and low-end phone pass, privacy policy and Data safety notes, migration tests.
7. **Later.** Pro.

## 8. What I need from you

Now:

- Your OK on this plan, and answers to A and B.
- The app id, for example `com.yourname.share2money`. It can't change once the app is on the Play Store.
- OK to set up git here, so each step can be rolled back? I'll only commit when you say.
- Has anyone used the HTML version for real money they want to keep? If so, I'll add an export button to the HTML and an import to the app.

Before step 2, to run it on a phone: in Android Studio, SDK Manager → SDK Tools → tick "Android SDK Command-line Tools", then run `flutter doctor --android-licenses`.

Before steps 3 and 5: 3 to 5 photos of real receipts and 3 to 5 TNG transaction-history screenshots, with names and phone numbers blurred, to tune the parsers.

Before step 6: a Firebase project for Crashlytics.
