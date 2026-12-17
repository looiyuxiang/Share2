# Progress

Kept up to date while building. Newest first. Plan: `PLAN.md`. Review: `REVIEW.md`.

## Where things stand (17 Dec, evening)

| Step | State |
|---|---|
| 0 Set up | Done |
| 1 Money core | Done |
| 2 Stall | Done |
| 3 Split bill | Done, with receipt scanning on the phone (tune it with real receipt photos) |
| 4 Money | Done, plus every REVIEW.md fix |
| 5 QR payments | Done, except reading TNG screenshots (needs real screenshots and a phone) |
| 6 Release must-haves | Done, except Crashlytics (needs your Firebase project) and the filled-in privacy policy |
| Me screen finish | Done: show my QR, theme, your data and delete all |
| v1 plan pieces | Done: weekly jadual and closing reminder, hujan / tak buka, add a missed night, receipt scan, app id, icon, signing setup |
| 7 Pro | Not started (later) |

**Checks:** `flutter analyze` no issues. `flutter test` 322 passing, 0 failing. Not yet built as an APK since the v1 plan pieces (the cloud has no Android SDK): run `flutter build apk --debug` on your PC once.

## What you need to do or decide

1. **Try it on a phone.** The debug APK now builds: `build\app\outputs\flutter-apk\app-debug.apk`. Install it on an Android phone (copy it over, or `flutter install` with the phone plugged in, USB debugging on). Things only a real phone can check: fingerprint unlock, saving a backup to Drive, picking a statement file, speed on a low-end phone.
2. **Android SDK command-line tools** are still missing (`flutter doctor` warns). The build works without them, but install them from Android Studio (SDK Manager, SDK Tools, "Android SDK Command-line Tools") and run `flutter doctor --android-licenses` before a release.
3. **Firebase project for Crashlytics.** Make one, then follow the 4 steps at the top of `lib/app/crash_report.dart`. Until then crashes are only printed. Also decide: crash reports always on (needed for the Data safety answers in `docs/data-safety.md`), or a switch in Me?
4. **Privacy policy.** Fill the [TO FILL] parts of `docs/privacy-policy.md` (your name or business name, support email, decision C) and put it on a public web page for the Play listing.
5. **Decision B** (`PLAN.md` section 5): built with the suggested default. A statement row that is also a stall QR payment counted as business leaves Money's totals and shows "Stall". Mark it Personal on the QR payments screen and it counts in Money again. Say if you want it the other way.
6. **Decision C (new): Android's own backup.** Android may copy the app's data to the user's Google account backup (on by default). Good: a new phone gets the records back. Less good: it happens without the seller choosing it. I left it on. Say if you want it off (`android:allowBackup="false"`); the in-app backup works either way.
7. **App id** is now `my.share2.money` (see `docs/release.md`). It can't change after the Play Store, so say now if you want another. Make your upload key with the steps in `docs/release.md`.
8. **Real photos** for receipt scanning and TNG screenshots, when you have them. A few real e-wallet statements (TNG, GrabPay, bank) would also show whether the stall QR words catch your customers' payments.
9. **Daily limit:** it uses all money in, as the HTML did. Say if it should use only Income.

## Done

### v1 plan pieces (17 Dec, evening)

- **Weekly jadual** (Me → Stall details): each place gets its days (Isn to Ahd) and closing time. Tonight shows "Malam ni: Setia Jaya (tutup 11:00pm)" and the start sheet picks that place. Calendar marks coming jadual nights with •.
- **Closing-time reminder** (same screen, off until turned on): 30 minutes before each closing time on jadual days, "Dah nak tutup?". Asks Android's notification permission first; says so if refused. Inexact alarms, so no "Alarms and reminders" permission. Places closing together share one reminder; a pasar closing after midnight is handled. Kept after a phone restart.
- **Rest reason:** a "Not selling" night can say Hujan or Tak buka. The sample stall's rained-out night says hujan.
- **Add a missed night:** tap a past day in Calendar → Add a stall for this night → float, then straight to pack up.
- **Receipt scan** (＋ → Scan a receipt to split, Split bill → Scan receipt): camera or gallery, read by ML Kit's bundled Latin reader on the phone (free, offline, no permission), photo deleted after. Items with quantities, service charge, SST, total; payment and change lines skipped. The bill says to check each item, shows the subtotal check, and compares the printed total (without rounding). Built against typed-in receipt layouts: send real photos to tune it.
- **Release basics:** app id `my.share2.money`, gold S2 coin icon (adaptive and themed), 512 Play icon in `docs/store/`, release signing from `android/key.properties`, steps in `docs/release.md`.
- Database version 9 (place days and closing time, rest reason, reminder switch), with a migration test from every older version. Older backups still restore.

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

- Receipt scanning (step 3) and reading statement photos: need real photos to build the text reader against.
- Reading TNG screenshots (step 5): needs real screenshots and a phone to build the ML Kit text reader against. Until then, add QR payments by hand or upload the e-wallet statement.
- Crashlytics (step 6): needs your Firebase project. Placeholder in `lib/app/crash_report.dart`.
- Low-end phone check (step 6): lists are lazy and nothing heavy runs on start, but speed can only be measured on a real low-end phone.
- Running on a phone: Android command-line tools missing (see above).

## Notes

- Tests must run one at a time: two `flutter test` runs at once crash copying `build\native_assets\windows\sqlite3.dll`. Crash logs `flutter_*.log` are now in `.gitignore`.
- Git: set up 17 Dec, commits on the default branch, nothing pushed.
