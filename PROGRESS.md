# Progress

Kept up to date while building. Newest first. Plan: `PLAN.md`. Review: `REVIEW.md`.

## Where things stand (17 Dec, morning)

| Step | State |
|---|---|
| 0 Set up | Done |
| 1 Money core | Done |
| 2 Stall | Done |
| 3 Split bill | Done. Receipt scanning built; to tune with real receipt photos. Sharing one item: two people tap it, or Everyone, or one drink on its own with no receipt (23 Dec) |
| 4 Money | Done, plus every REVIEW.md fix |
| 5 QR payments | Done. TNG screenshot reading built; to tune with real screenshots |
| 6 Release must-haves | Done, except Crashlytics (needs your Firebase project) and the filled-in privacy policy |
| Me screen finish | Done: show my QR, theme, your data and delete all |
| 7 Pro | Not started (later) |

**Checks:** `flutter analyze` no issues. `flutter test` 321 passing, 0 failing. `flutter build apk --debug` builds (last built at step 6).

## What you need to do or decide

1. **Try it on a phone.** The debug APK now builds: `build\app\outputs\flutter-apk\app-debug.apk`. Install it on an Android phone (copy it over, or `flutter install` with the phone plugged in, USB debugging on). Things only a real phone can check: fingerprint unlock, saving a backup to Drive, picking a statement file, scanning a real receipt, speed on a low-end phone.
2. **Android SDK command-line tools** are still missing (`flutter doctor` warns). The build works without them, but install them from Android Studio (SDK Manager, SDK Tools, "Android SDK Command-line Tools") and run `flutter doctor --android-licenses` before a release.
3. **Firebase project for Crashlytics.** Make one, then follow the 5 steps at the top of `lib/app/crash_report.dart` (step 5 gives the app internet again). Until then crashes are only printed. Also decide: crash reports always on (needed for the Data safety answers in `docs/data-safety.md`), or a switch in Me?
4. **Privacy policy.** Fill the [TO FILL] parts of `docs/privacy-policy.md` (your name or business name, support email, decision C) and put it on a public web page for the Play listing.
5. **Decision B** (`PLAN.md` section 5): built with the suggested default. A statement row that is also a stall QR payment counted as business leaves Money's totals and shows "Stall". Mark it Personal on the QR payments screen and it counts in Money again. Say if you want it the other way.
6. **Decision C (new): Android's own backup.** Android may copy the app's data to the user's Google account backup (on by default). Good: a new phone gets the records back. Less good: it happens without the seller choosing it. I left it on. Say if you want it off (`android:allowBackup="false"`); the in-app backup works either way.
7. **App id** is still `com.share2.share2_money`. It can't change after the Play Store.
8. **Real photos** to tune receipt scanning and TNG screenshot reading (both built, tested only on typed examples): 3 to 5 receipts and 3 to 5 TNG history screenshots, names and phone numbers blurred. A few real e-wallet statements (TNG, GrabPay, bank) would also show whether the stall QR words catch your customers' payments.
9. **Upload key (before Play):** release builds are signed with the debug key until you make an upload key. It is wired in already: make a keystore (Android Studio → Build → Generate Signed App Bundle → Create new, or `keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`), keep it somewhere safe outside this folder, then create `android/key.properties` with `storePassword=…`, `keyPassword=…`, `keyAlias=upload`, `storeFile=C:\\path\\to\\upload-keystore.jks`. Both files are git-ignored; never share them. Losing the key means asking Google for a reset.
10. **Logo:** the app icon is a placeholder. Send a logo if you have one.
11. **Daily limit:** it uses all money in, as the HTML did. Say if it should use only Income.

12. **Firebase Analytics (usage counts for your dashboard).** The question, the switch in Me and the counting are built but asleep: with no Firebase project, nobody is asked and nothing is sent. When the project exists, follow the steps in `lib/app/usage.dart`. The Android app id for Firebase is `my.share2.money` (decided 23 Dec).

## Done

### Web version with online saving (2 Jan)

- The app also builds as a webpage. Me → Save online: make an account, and every change is saved online by itself. Works without internet and saves later.
- If two devices changed, you pick which to keep; the other stays under Older saves for 30 days.
- The Android app is as before: no account, no internet permission.
- Database version 14 (the account of a browser). Drift updated to 2.36.0: the older one froze in a browser when uploading a statement.
- Not online yet: needs your free Cloudflare account. Steps and limits in docs/web.md.

### TNG fee counter (27 Dec)

- **From 1 January 2027 TNG takes 0.5%** of the money a TNG merchant QR collects. RM4,000.00 or less in a month: all of it is paid back by the 20th of the next month. Above that, the fee is on the whole month ([Malay Mail](https://www.malaymail.com/news/tech-gadgets/2026/12/14/will-you-pay-more-to-scan-a-tng-ewallet-qr-code-from-jan-1-2027-no-the-merchant-does/247160)). RM4,100.00 × 0.5% = RM20.50.
- **Pack up → QR money** asks how much of it was TNG merchant QR: None, All of it, or Part of it. None and All are remembered for the next night. It can be left open, so pack up is still four questions.
- **Stall → Nights, report and stock → TNG fee counter** shows the month's TNG money out of RM4,000.00, the fee, the refund and what you pay, with the working. Nights not marked are listed, to open and mark. From RM3,200.00 a line shows on Stall too.
- **The fee is not taken off the profit.** It is only known at the end of the month, and we don't know yet if TNG's own totals are before or after the fee. Check a real January screenshot, then decide.
- A night counts in the month it started, so a payment after midnight on the last night of a month can land in the wrong month.
- **Database version 13:** `stall_nights` gets `tng_part` and `tng_sen`. Old nights start as not marked.
- To check: a real phone, and the new words with a BM and a Chinese speaker.

### SST on the food only (27 Dec)

- **Typed rates in Split bill charged SST on food + service charge.** Customs' food and beverage guide (question 8) says service charge is not subject to service tax. RM100.00 food with 10% service and 6% SST is now RM100.00 + RM10.00 + RM6.00 = **RM116.00**, not RM116.60. The sample receipt and the help text in all three languages are fixed too.
- Amounts copied from a receipt are kept as printed, also when a shop works out SST another way. Saved bills keep the amounts they were saved with. No database change.
- To check: alcohol is taxed at 8%, and one rate covers the whole bill. With alcohol, copy the printed SST.

### Says why before "Alarms & reminders" (24 Dec)

- Turning the closing reminder on now explains why Android's page opens, with Not now and Open settings. Not now keeps the reminder, but Android may ring it late.
- The Play steps say to look for an exact alarm question. The Play pictures are made again from the new screens.

### Eight fixes from the emulator test (23 Dec)

- **Closing reminder** rings on time when the seller allows "Alarms and reminders", and skips a night already packed up. It is set 6 weeks ahead each time the app opens. Trap: after 6 weeks without opening the app, it stops.
- **Pack up:** with two stalls it asks for the QR total of all stalls; cash sales below zero can't be saved, and the working shows why; Back from the first question asks before leaving.
- **Start:** a missed night says "Add this night", and a new place needs only its name and fee.
- **Receipt photo** with nothing readable shows a box that says so. The empty gap on Stall and Calendar is gone.
- Checked on the emulator, on Android's own alarm list too. Not on a real phone yet. No database change.

### Stall costs from Add spending, and Play pictures (23 Dec)

- **Add spending → For my stall:** the cost comes off your first selling night from that day, and is not counted in Money too. For goods paid with your own money, not from the cash box. Saved as bought stock for 1 night, so there is no database change.
- Pack up already says how much bought stock is counted, so it is not typed twice. **Trap:** a cost paid from the box belongs in pack up question 3, not here.
- Bought stock can be taken out from the night's page. Before, used-up stock could not be removed.
- Calendar: a rest day is now ×. It looked almost the same as the − of a loss.
- **Play pictures** in `docs/play/pictures/`, made from the real screens by `tool/play_pictures.dart`. The store text now says 4 pack up questions.

### Easier Money, Calendar and Split bill (23 Dec)

- **Money** shows one number, what you spent this month. The gold button is Add spending: type the amount on big number keys, then one tap on what it was for saves it, with Undo. A note, another day and "It is money in" are optional.
- **Calendar** has bigger days, at least 48dp on a small phone. A tap shows the day at the bottom, and tapping that opens it. The full breakdown and what the colours mean are one tap away.
- **Split bill** goes one page at a time: the receipt, tap who had what, who pays what. Two people tapping one item share it. "Everyone" shares an item in one tap. Every share shows its working and a total.
- **+ menu** has 4 choices and one link for reading files. Start and Pack up are not there: they are the gold button on Stall.
- **From the phone test (`REPORT.md`):** 4 a half-done bill is kept and offered again, 5 amounts line up and have a total, 6 "You paid" instead of "Me paid", 9 fix the amount, day and note of a spending typed by hand, 10 deleting a QR payment asks first, 11 phone Back goes to Stall before leaving the app, 12 the green day is "big money in", 14 no Income or Top-up when typing a spending, 16 no number twice on Where it went, 17 with no WhatsApp the text is copied.
- The bars on Where it went all looked full, because the empty part was gold too. Fixed.
- No database change.
- To check: a real phone, a phone without WhatsApp, and the new words with a BM and a Chinese speaker.

### Ready for new sellers (23 Dec)

- **Language on the first screen:** English, Bahasa Melayu or 中文, above "Set up my stall". After setup it is in Me, as before.
- **Backup reminder:** one line on Stall after 5 packed up nights with no backup, until one is made. Not while selling, and never for the sample stall. Restoring a backup counts as having one. The number is `backupReminderNights` in `stall_book.dart`.
- **Nothing cut in two at large text:** "Betulkan" at 130%, and RM amounts and month names at 150% to 200%, were split over two lines in the middle of a word. `test/features/broken_words_test.dart` checks the main screens with the real fonts.
- **GitHub checks every change:** `.github/workflows/app.yml` runs analyze and all tests, and builds a release APK to try (the pull request → Checks → App → Artifacts, kept 14 days). Trap: each of these APKs is signed with a new throwaway key, so a phone refuses to update from one to the next. Make a backup and uninstall first. Play builds don't have this problem.

### Cost of goods and stall fee at pack up (23 Dec)

- **A 4th question at pack up: what did tonight's goods cost?** Chicken, rice, or the goods sold, paid from outside the cash box. Before this, a food seller's profit left out the biggest cost. It says when bought stock is already counted for the night, and what was typed last time. Nothing to add is one tap.
- **The stall fee is taken off once.** A tick on question 3 says the fee was paid from the box; cash sales then add it back. Before, a fee paid from the box was missing from the count and was a cost too. The tick is remembered for each place.
- **The stall fee box says it is for one night,** with a hint to divide a monthly or yearly fee.
- Both show in the working, the month breakdown, the CSV export and Fix this stall. Old nights keep the profit they showed.
- Database version 12 (stalls: cost of goods, fee from the box), with a migration test.
- Tested with 3 pretend sellers, not real ones. The new BM and Chinese words still need a reader.

### Usage counts, asleep until Firebase (23 Dec)

- On first open the app will ask "May we count how this app is used?" with Yes and No, in English, BM or Chinese: the seller picks the language on that page. Nothing is counted before Yes. Me gets a switch to change it.
- It can count 14 things, such as night started, bill saved and scan finished. An event is only a name: the code has no way to attach an RM amount, name or place.
- Packing up a sample stall is not counted, and fixing a night after pack up is not counted again. A quick split counts as a bill.
- Database version 11 (the answer, on this phone only, never in a backup), with migration tests.

### Easier stall night (22 Dec)

- **One hand, few taps.** The one gold button is always at the bottom. Start is 1 tap: the place, its fee and the starting cash are remembered, with Change beside each. While selling, the page shows your QR.
- **Pack up is 3 questions (4 since 23 Dec), one on each page,** with big number keys: cash in the box, QR total, paid from the box. A normal night is 5 taps plus the numbers. The result is saved before it shows; Fix goes back to the questions.
- **QR total.** The seller can type one QR total for the night. It already has the single payments inside it, so they are never added together: the bigger one counts, and the working says which (`NightQr` in `lib/money/stall.dart`). It is saved as a QR payment with the source `total`, so there is no database change.
- **Less used things moved** to "Nights, report and stock" on the Stall tab: last nights, report, QR payments, my QR, bought stock, another stall. Number sold, fee and cash taken for yourself are under "Add number sold or other details" on the result, or by opening the night later.
- Known limit: statements have no time. A QR payment made after midnight that is inside the typed total, and is also on a statement under the next day, lands on the next day.
- To check: try it on a real phone, and have a BM and a Chinese speaker read the new words.

### English, Bahasa Melayu and Chinese (23 Dec)

- **Me → Language:** English (the default), Bahasa Melayu or 中文 (Simplified). Each is full, with no mixing: Profit / Loss, Untung / Rugi, 赚 / 亏. It changes at once, keeps what is half typed, and is remembered on this phone (not in the backup, like the theme).
- It covers every screen, the money working, dates, date pickers, WhatsApp messages and the CSV export. Old records change too: reasons and split-bill working are saved in English and translated when shown (`lib/app/saved_text.dart`). What you typed and bank text stay as they are.
- **Adding words:** put them in `strings_en.dart`, `strings_ms.dart` and `strings_zh.dart`. A missing one doesn't compile, and `test/app/strings_test.dart` fails when a language has another one mixed in.
- Database version 9 (language), with a migration test.
- To check: a BM and a Chinese speaker should read the words once on a real phone.

### Top 3 bugs from the 22 Dec test (23 Dec)

- **Builds on Flutter 3.50.3 again.** Android Gradle Plugin 9.3.1 and Kotlin 2.4.20 (Flutter's own defaults). The PDF reader (`pdfrx`) is now 2.13.1, because the old one doesn't compile on this Flutter. Use Flutter 3.50 or newer from now on.
- **Red errors go away** as soon as the value is right, on every form. Nothing turns red before the first Save.
- **Price, cost and profit per item** show on the night's working when Number sold is filled in. With two or more stalls, each stall shows its own, and the night's average shows only when every stall entered a number.
- Still to do: Flutter 3.50 marks `package:flutter/material.dart` as deprecated in favour of `package:material_ui`. It still works; `flutter analyze` lists it as info only.

### Accessibility check and release signing (17 Dec)

- A new test runs Android's own accessibility rules (tap targets at least 48dp, every button named for screen readers, readable text contrast) on Stall, QR payments, Money, Calendar, Me, Backup, App lock and Split bill, in light and dark. One gap found and fixed: holding a friend's name on a split bill (rename or remove) was a nameless control for screen readers. It also now says "Hold a name to rename or remove it."
- Release signing is wired to an upload key read from `android/key.properties` (git-ignored). Without it, release builds use the debug key as before.

### TNG screenshots and statement photos (17 Dec)

- **+ → Add TNG screenshots** (also on the QR payments screen): pick one or more screenshots of the eWallet transaction history. Each is read on the phone. The app finds each signed amount (+RM8.00 in, −RM12.50 out), its description (with the merchant line under "Payment"), and its date and time: "17 Dec 2026, 7:45 PM", "17/12/2026 19:45:22", "Today" / "Hari ini", "Yesterday" / "Semalam", or a day heading above a list of times. A date without a year is the latest one not after today. Failed and cancelled payments and the balance line are left out, and it says how many.
- Overlapping screenshots don't double count, but three RM8.00 cups at 7:45 are still three: a payment counts as often as the screenshot showing it most.
- A review list shows each payment with a business or personal guess. One that matches a QR payment you already have (by hand or from a statement) is unticked and tagged. Ticked ones are added as QR payments to check; you decide business or personal on the QR payments screen as before.
- **Money → Upload statement → Use a photo of a statement** (camera or gallery): a paper statement or a screenshot goes through the same reader and review list as a PDF. Rows are saved as "photo" and can be removed with the bank's other statements. A scanned PDF now points here.
- **No internet in release builds.** ML Kit brings a Google library that sends usage reports, and asks for internet for it. The app needs no internet at all, so release builds remove it: nothing can leave the phone. When Crashlytics is turned on, internet comes back (step 5 in `lib/app/crash_report.dart`) and the Data safety answers must then include ML Kit's reports (written down in `docs/data-safety.md`).
- Fixed on the way: the "Reading the photo…" note closed the wrong screen when opened from a tab.
- **Release build works:** `flutter build apk --release --split-per-abi` gives 32 MB (older 32-bit phones) and 40 MB (64-bit) APKs. The biggest parts (64-bit, before compression): Flutter engine 11 MB, ML Kit's text reader 11 MB, the app 8 MB, the PDF reader 6 MB, the database 2 MB. Play downloads are compressed and per phone type, so sellers download less. Making it smaller means dropping a feature (PDF or photo reading), so I left it. The shrinker needed a rule for ML Kit's other scripts (`android/app/proguard-rules.pro`). It is still signed with the debug key: a real upload key is needed before Play (see below).
- **Placeholder app icon:** a gold coin with "S2" on purple, with an adaptive icon for Android 8+. Redraw with `flutter test tool/make_icons.dart`, or swap in a real logo.
- **Not tuned yet:** written against typed text in common layouts. A few real TNG screenshots will show what it misses.

### Receipt scanning (17 Dec)

- Split bill → Scan the receipt (camera) or Pick a receipt photo (gallery), also in the ⋮ menu. The text is read on the phone with ML Kit (free, offline, BM and English); nothing is sent anywhere. Big photos are made smaller first so low-end phones cope.
- The reader puts names and prices that sit on one printed row back together, then reads items (quantity before the name, "2 x 2.50" or "x2" after it, quantity and unit price columns, long names with the price on the next row), service charge, SST, rounding and the total. It stops at the total, so Cash and Change are never items. Item codes, dates and times are not read as prices; OCR slips like 6.5O are fixed.
- The bill opens with a "Read from your photo" card: check each line. It warns when the items don't add up to the printed subtotal, says the printed rounding is left out, and lists rows it didn't take as items (like a discount). The usual "Receipt total … matches the bill" check runs too.
- **Not tuned yet:** written against typed receipts of common layouts. A few real receipt photos (names blurred) will show what it misses.

### Me screen finish (17 Dec)

- **Show my QR** (Stall → Show my QR, or Me → My QR): add a picture of your DuitNow / TNG QR from the gallery or a screenshot. It is shown big on white (so it scans in dark mode too) with your stall name and "Scan to pay". A big phone photo is shrunk to 800 pixels; a small one is kept as it is. Change or remove it any time. It is in the backup.
- **Theme** (Me → Theme): same as phone, light or dark. Kept per phone, not in the backup.
- **Your data** (Me → Your data): plain facts on where records are kept, the privacy policy link (hidden until it is online: set `privacyPolicyUrl` in `lib/features/me/your_data_screen.dart`), and Delete all records, hidden until tapped and asked twice. The app lock stays.
- Privacy policy and Data safety drafts updated for the QR picture and Delete all.
- Database version 8 (QR picture, theme), with a migration test from every older version. Older backups still restore.

### Step 6: release must-haves (17 Dec)

- **Backup and restore** (Me → Backup and export), free: one file with every record (stall, QR payments, money, split bills), saved where you pick, e.g. Google Drive. Restoring shows what the file holds and asks first, then replaces everything in one go: a damaged file, a file from a newer app or a file that isn't a backup changes nothing. Backups from older versions fill new fields with defaults. "Last backup" date shown.
- **CSV export** for Excel: transactions, and stall nights with the same numbers as each night's working. Amounts are plain 2-decimal numbers; text a spreadsheet would run as a formula is made safe.
- **App lock** (Me → App lock), optional: a 4 to 6 number PIN on big number keys, asked when the app opens and when you come back after 2 minutes away. Fingerprint can unlock too; the PIN always works. The PIN is stored only as a slow salted hash (PBKDF2, checked against the published test values). After 5 wrong PINs you wait 30 seconds, doubling up to 15 minutes, even if the app is restarted. The lock is never in a backup, so restoring on a new phone never brings an old PIN.
- **Crashes:** Flutter and background errors all go to one crash handler. It prints for now; Crashlytics is a marked placeholder (see 3 above).
- **Large text:** the PIN pad, lock settings, backup screen, QR payments and the add-QR sheet are checked at 200% text on a 360dp phone.
- **Privacy policy and Data safety drafts:** `docs/privacy-policy.md` and `docs/data-safety.md`.
- **Android:** fingerprint needs `FlutterFragmentActivity`, the `USE_BIOMETRIC` permission and AppCompat themes (without them it crashes on Android 8 and older). The Gradle wrapper was at 9.7.1, which can't build with this Android plugin (8.11.1); it is now 9.5.0, which works with the Java 25 on this PC. The first build downloaded Android SDK Platforms 35 and 36 and CMake.
- Database version 7 (this phone's settings: lock and last backup), with a migration test from every older version.


### Step 5: QR payments (17 Dec)

- Uploading a statement now also feeds the stall, once a stall is set up. Rows that look like customer QR payments (DuitNow QR received, "payment received", small transfers in) or supplier payments out become stall QR payments on that date's night, guessed business. The review list tags them "stall QR".
- The duplicate check runs across everything: a statement row that matches a payment you already have (added by hand or from another statement) is linked to it, tagged "same as a QR payment you have", and counted once. Pairing is one to one, closest time first, so three RM8.00 cups stay three. The sample stall's made-up payments never pair with a real statement.
- Removing a bank's statement removes the QR payments it made and unlinks the ones you added yourself (they stay).
- Stall → QR payments (or "Payments to check"): the working on what business and personal mean, "To check" cards with Business / Personal buttons, the checked list hidden until tapped. Tap a payment to change it, or delete one you added by hand.
- + → Add QR payment: customer paid me or I paid, amount, what for, date and time, business or personal. It warns before adding one that looks the same as a saved payment.
- Decision B default (see above): stall payments are labelled "Stall" in Money and left out of its totals.
- Database version 6 (QR payments link to their statement row, and know when they have no time), with migration tests from every older version.


### Step 4: Money (17 Dec)

- Add spending by hand (+ → Add spending): amount, what for, money in or out, date, category guessed from the words until you pick one. RM0.00 is refused.
- Upload statement (Money → Upload statement, or +): pick the bank or e-wallet, choose a PDF or CSV. Password-locked PDFs ask for the password once and don't save it. A review list shows every row with a tick; rows already added are unticked. "Your statements" lists each bank with a Remove button.
- PDF and CSV reading is ported from the HTML and checked against it in Node, with fixes: amounts of RM1,000 and more without commas (HTML read "12345.67" as "345.67"), a sign before RM in e-wallet statements, lowercase "rm", dates inside a line.
- Sample statements: three months of made-up Maybank and TNG eWallet rows, cleared with one tap.
- Money tab: this month's net flow with its working, money in and out, spending compared with the same days of last month, where it went (with the % working), recent rows, The numbers, upload, friends owe you, split a bill.
- All transactions: search, money in/out filter, change category, leave out of totals, delete. Lazy list, so no row is hidden.
- The numbers: savings rate, biggest category, weekend vs weekday, eating out, fixed commitments, over-limit days, regular payments. Facts with working only. The HTML's advice ("Aim for at least 20%", "Cooking 2 more meals could save…") is gone.
- Money calendar (Calendar → Money): green salary day ($), orange normal (•), red over the limit (!). Tap a day for its rows and the working. Legend with counts and the daily-limit working.
- Me → Calendar colours: your own daily limit (empty = auto) and the salary-day threshold.
- Database version 4 (transactions, limit settings) and 5 (sample flag on rest nights), each with a migration test that keeps old data.

### REVIEW.md fixes (17 Dec)

Every item in REVIEW.md is fixed, with a test:

- 2.1 / 2.2 statement amounts ≥ RM1,000 without commas; lowercase "rm".
- 2.3 split bill crashed when all food was RM0.00 with a service charge: the charge is now shared equally by the people who tapped. A bill only counts as complete when the shares add up to it.
- 2.4 weekend vs weekday only counts the days so far.
- 2.5 regular payments: skips rows left out, matches names that start with brackets, lists each merchant once.
- 2.6 clearing the sample stall now removes its rest day too (and never touches a rest day you marked).
- 2.7 after an upload, Money shows the newest month, whatever order the file used.
- 2.8 RM0.00 spending or stock is refused.
- 2.9 the duplicate check trims spaces the same way as what's saved.
- 3.1 stale `widget_test.dart` updated.
- 4.1 segmented buttons replaced with chips that wrap at large text.
- 4.2 rows with amounts: the amount drops under the title at large text instead of squeezing it.
- 4.3 "Payments to check" says what it is when tapped; with two stalls open, + asks which one to pack up; a shared dish no longer dims after the first tap.
- Structure: screens show a message instead of an endless spinner if records can't be read.
- New tests: split bill free food, insights, parser, `readStatement`, day marks, filters, and 200% text on a 360dp phone across Stall, Split bill and Money.

### Category fixes you asked for (17 Dec)

- Phone reloads paid out (Hotlink, Digi, Maxis top up and so on) are Bills, not Top-up. A TNG or GrabPay reload is still Top-up.
- "AEON CREDIT" is Bills, not Groceries. AEON the shop is still Groceries.
- Money in that matches no rule is "Others", not Income, so it never makes a green salary day. (The daily limit and savings rate still use all money in, as the HTML did. Say if you want them to use only Income.)

## Skipped, and why

- Crashlytics (step 6): needs your Firebase project. Placeholder in `lib/app/crash_report.dart`.
- Low-end phone check (step 6): lists are lazy and nothing heavy runs on start, but speed can only be measured on a real low-end phone.
- Running on a phone: Android command-line tools missing (see above).

## Notes

- Tests must run one at a time: two `flutter test` runs at once crash copying `build\native_assets\windows\sqlite3.dll`. Crash logs `flutter_*.log` are now in `.gitignore`.
- Git: set up 17 Dec, commits on the default branch, nothing pushed.
