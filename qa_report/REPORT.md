# Share2 Money: button test report (17 Dec 2026)

Tested on the Android emulator (Medium Phone, API 37) over adb, debug build from Android Studio.
Screenshots are in this folder (`qa_report/`), named by number.

## Good news first

- **No crashes.** Every tab and button opened something.
- **All money maths I checked was correct:**
  - Pack up: cash sales RM230.00 = float end RM300 − float start RM100 + supplies RM20 + cash taken RM10.
  - Untung RM60.00 = RM230.00 − costs RM170.00 (fee RM150 + supplies RM20).
  - Adding a RM25.50 business QR payment raised untung by exactly RM25.50.
  - Stock RM100 over 3 nights charged RM33.34 tonight (33.34 + 33.33 + 33.33 = 100.00).
  - Split bill sample: food RM75.00 + service RM7.50 + SST RM4.95 = RM87.45. Ali RM50.14 + Me RM37.31 = RM87.45. Working shown.
  - Money tab: net −RM12.30 = in RM0.00 − out RM12.30.
- Empty forms are blocked with "Enter an amount". Backup saved a .json file. Large text (150%) still fits.

## Problems found (most important first)

| # | Where | Problem | Screenshot |
|---|---|---|---|
| 1 | Stall > Pack up | The red "Enter an amount" error stays under "Cash in the box now" even after you type a number. Looks like the number is wrong. | 05_packup_working.png |
| 2 | Bought stock / Report vs night working | Bought stock and Report say "RM33.33 a night = RM100.00 ÷ 3 nights", but tonight's working charges RM33.34 with the same words. The 1 sen is never explained, so the two screens disagree. | 10_report_stock.png, 39_cal_day.png |
| 3 | Stall > Start selling | With no saved places there is only a "Somewhere else" chip and no way to type the place. The Report then says "No place set" and "Best spots" is useless. You have to find Me > Stall details yourself. | 15_somewhere_else.png, 08_report.png |
| 4 | Split bill | Pressing the phone's Back button on a half-done bill leaves it at once with no "Discard this bill?" warning. All tapped items are lost. | 25_sample_receipt.png, 24_split.png |
| 5 | Split bill > shares | In a person's working, the service charge + SST amount (RM7.14) wraps onto its own line on the left instead of lining up on the right. Each person's list also has no final "= RM50.14" total line. | 30_split_working2.png |
| 6 | Saved bill | Text reads "RM50.14 still owed to Me" and "Me paid". Should be "owed to you" / "You paid". | 31_bill_saved.png |
| 7 | Pack up | "Number sold" says "Lets you see price and profit per item", but price or profit per item is not shown anywhere after pack up (only "40 sold a night" in Report). | 04_packup_filled.png, 07_working.png |
| 8 | Report | Header says "Trend: last 4 weeks", text under it says "After about 8 weeks of selling". Contradicts itself. | 08_report.png |
| 9 | Money > a transaction | A spending you typed by hand cannot be edited (amount, name or date). Only the category can change, or delete it. | 23_txn_tap.png |
| 10 | Delete buttons | "Delete this payment" (QR) and "Delete transaction" delete at once, with no confirm and no Undo. | 23_txn_tap.png |
| 11 | Back button on tabs | Pressing Back on the Money, Calendar or Me tab closes the whole app. It should go to the Stall tab first. | 41_me.png |
| 12 | Calendar > Money view | Legend says "$ salary day". Should use RM (no $ sign), and night market sellers do not have a "salary". | 40_cal_money.png |
| 13 | Pack up > More details | Help text under "Cash you took for yourself": "It was a sale, so it counts as sales." is confusing. | 03_more_details.png |
| 14 | Add spending > Category | When "Money out" is chosen, the list still offers "Income" and "Top-up". | 19_category.png |
| 15 | Me > App lock | Only a PIN. CLAUDE.md asks for optional PIN **or fingerprint**. | 47_pin.png |
| 16 | Money > The numbers | "Biggest category" and "Eating out" say the same thing when food is the top category. | 21_numbers.png |
| 17 | Split > Send to Ali | On a phone without WhatsApp it opens Chrome on a WhatsApp web page. Should fall back to the normal Android share sheet. | 32_send_to_ali.png |
| 18 | Night working screen | The stall card is titled just "Stall", not the stall or place name. With two stalls in one night you cannot tell them apart. | 07_working.png |
| 19 | Calm UI | The ＋ menu has 7 choices, and Stall shows "QR payments" right next to "Show my QR", which is easy to mix up. Consider shorter ＋ menu (Start selling, Add spending, Split a bill, More…) and renaming "QR payments" to "QR received / paid". | 35_plus.png, 00_start.png |

## Not tested

- First-time setup and the sample stall (the app was already set up; testing it needs Me > Your data > Delete all).
- Uploading a real bank statement, scanning a real receipt with the camera, TNG screenshot reading (no test files on the emulator).
- Setting a PIN, restoring a backup.

## Test data I left in the emulator

Tonight's pack up (cash RM300, 40 sold), stock "tepung" RM100/3 nights, a RM25.50 QR payment, a RM12.30 "nasi" spending, the sample split bill, a place "PM Melawati" (RM20 fee), and a backup file in Downloads. Remove with Me > Your data > Delete all records if you want a clean start.
