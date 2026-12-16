# Code, Architecture & User Review (Steps 0–4)

> **Verification note:** `flutter analyze` ran and passed with 0 issues. `flutter test` could not execute in this environment because `build/native_assets/windows/sqlite3.dll` is currently locked by another process (`PathExistsException`, errno 183). All code findings below come from inspecting the source and test files directly.

---

## 1. Architecture & Code Structure

Overall the architecture is clean, modular, and faithful to `CLAUDE.md` and `PLAN.md`:
- **Pure Dart core (`lib/money/`)**: Completely free of Flutter imports and free of `double` for money (`int` sen and basis points everywhere). `allocate()` is properly shared across bills, stock spread, and multi-stall splits, and `roundDiv()` matches JS `Math.round`.
- **Data layer (`lib/data/`)**: Drift schema is at v4 with migrations `1→4`, `2→4`, `3→4` and foreign keys enabled (`PRAGMA foreign_keys = ON`). `SavedBillView` freezes shares and workings at save time.
- **UI & Strings (`lib/app/`, `lib/features/`)**: Bottom tabs (`Stall · Money · + · Calendar · Me`), purple (`#2E1452`) and gold (`#D4AF37`) theme, bundled offline fonts, BM-English strings centralized in `lib/app/strings.dart`, no AI keys, and no earnings promises.

**Structural gaps / risks noticed:**
- **`lib/features/stall/sample_stall.dart` & `lib/data/stall_repo.dart`**: `StallNights` has no `sample` column, so `loadSampleStall()` pollutes real user state with a rest-day row that `clearSample()` cannot identify or remove.
- **`lib/features/money/money_screen.dart:33` (and `numbers_screen.dart`, `bill_screen.dart`, `stall_calendar.dart`, `money_calendar.dart`, `night_screen.dart`, `report_screen.dart`)**: Watching `.value` without handling `.hasError` shows an infinite spinner if a stream errors, unlike `StallScreen` which uses `.when(...)`.
- **`lib/features/money/all_tx_screen.dart:53`**: Silently truncates rendering at `.take(300)` while the header prints the full `list.length` count, with no indicator that older rows are hidden.

---

## 2. Bugs (Money, Logic & Data)

### 2.1 PDF statement parser corrupts amounts >= RM1,000 without commas
- **Where:** `lib/import/statement_parser.dart:40` and `lib/import/statement_parser.dart:169`
- **What's wrong:** `_amountText` uses `\d{1,3}(?:,\d{3})*\.\d{2}` with no digit lookbehind/boundary (`(?<!\d)`). On numbers with 4+ digits and no thousands commas (common in e-wallet/plain PDF statements), the regex skips the leading digits and matches only the last 3 digits before the decimal point.
- **Concrete example:**
  - Input line: `"05/12/26 SALARY 12345.67"` → matches `"345.67"`, saving **`RM345.67` (`34567` sen)** instead of `RM12,345.67` (`1234567` sen), and leaves `"SALARY 12"` as the description.
  - Input line: `"05/12/26 TRANSFER 1000.00"` → matches `"000.00"` (`sen == 0`), so `first.sen == 0` **silently drops the entire transaction**.

### 2.2 PDF statement parser leaves lowercase `"rm"` in description
- **Where:** `lib/import/statement_parser.dart:169`
- **What's wrong:** `_amountText` (line 41) has `caseSensitive: false`, but the `RegExp` used on line 169 to locate where the description ends omits `caseSensitive: false`. When an amount has lowercase `rm`, `at` points to the digits instead of `rm`.
- **Concrete example:**
  - Input line: `"2026-12-01 Kopi rm 5.50"` → `nums.first` is `"rm 5.50"`, but `at` stops before `"5.50"`, producing description **`"Kopi rm"`** instead of `"Kopi"`.

### 2.3 `splitBill` crashes with division by zero when `food == 0` and charges > 0
- **Where:** `lib/money/split_bill.dart:239` (and `lib/money/split_bill.dart:197`)
- **What's wrong:** Lines 195 and 197 explicitly guard `food == 0`, so the function intends to support RM0.00 food items. However, when `charge = ch.service + ch.sst > 0`, line 239 executes `roundDiv(myFood * charge, food)` without checking `food == 0`. Also, line 197 sets `exactNum(p) = BigInt.zero` when `food == 0`, ignoring `charge`.
- **Concrete example:**
  - Input: `people: ['me', 'ali']`, `items: [BillItem(name: 'Air kosong', priceSen: 0, taps: ['me'])]`, `charges: BillCharges.amounts(service: 500, sst: 0)` → throws **`ArgumentError: Division by zero`** inside `BillEditorScreen.build()`, crashing the screen.

### 2.4 "Weekend vs weekday" insight divides whole-month spend by partial-month day count
- **Where:** `lib/money/insights.dart:112-127`
- **What's wrong:** `weekendDays` and `weekdayDays` are counted only for `d = 1..days`, while the spending loop on lines 121–127 sums every transaction in `list` (the whole month) without checking `x.date.day <= days`.
- **Concrete example:**
  - Input: `y: 2026, m: 12, days: 7` (Mon 7 Dec; 2 weekend days Dec 5–6), with `RM100.00` spent on Dec 6 (Sun) and `RM200.00` imported/dated Dec 12 (Sat) → `weekend` sums to `30000` (RM300.00) and divides by `2` instead of `3`, reporting **`RM150.00 a day`** instead of `RM100.00` (or `RM50.00` if Dec 12 shouldn't be counted yet).

### 2.5 "Regular payments" insight ignores `leftOut`, misses bracket/digit prefixes, and can duplicate entries
- **Where:** `lib/money/insights.dart:178-187`
- **What's wrong:**
  1. Line 183 checks `!x.isIn && x.description.toUpperCase().startsWith(p)` without checking `x.counts`, so transactions the user marked `leftOut: true` in another month still trigger a regular-payment match.
  2. `merchantKey()` strips `(…)` and `3+` digits before building prefix `p`, so if the raw description begins with brackets or digits, `x.description.toUpperCase().startsWith(p)` never matches anything.
  3. Two descriptions in the current month with the same 10-character prefix (e.g. `"NETFLIX.COM"` and `"NETFLIX.COM KL"`) produce two keys with the same `_prefix`, adding the same merchant twice to `regular`.
- **Concrete examples:**
  - Input: Nov `"(POS) NETFLIX"` RM55.00, Dec `"(POS) NETFLIX"` RM55.00 → `p = "NETFLIX"`, `startsWith("NETFLIX")` is false → **"Regular payments" omits Netflix**.
  - Input: Nov `"NETFLIX.COM"` (`leftOut: true`), Dec `"NETFLIX.COM"` (`leftOut: false`) → still reports **`NETFLIX.COM`** as regular.
  - Input: Nov `"NETFLIX.COM"` RM55.00, Dec `"NETFLIX.COM"` RM55.00 + `"NETFLIX.COM KL"` RM55.00 → outputs **`"These came out in two or more months: NETFLIX.COM, NETFLIX.COM."`**

### 2.6 Clearing the sample stall leaves a fake "Rest day" in `StallNights`
- **Where:** `lib/features/stall/sample_stall.dart:63-66` and `lib/data/stall_repo.dart:280-304`
- **What's wrong:** `loadSampleStall()` writes one row to `StallNights` (`resting: true`) for a rained-out sample night. `StallNights` has no `sample` column, and `StallRepo.clearSample()` never deletes or reverts that row.
- **Concrete example:**
  - Input: On `2026-12-17`, tap `"or try a sample stall"`, then tap `"Clear the sample stall"`, then open `Calendar` → `Stall` → **a day ~17 days ago (e.g. `1 Dec 2026`) remains marked as a grey `–` Rest day** in the user's real calendar.

### 2.7 Statement upload jumps to `rows.last.date`, which is the oldest month for newest-first CSVs
- **Where:** `lib/features/money/upload_screen.dart:157-159`
- **What's wrong:** After importing rows, `_add()` sets `moneyMonthProvider` to `rows.last.date`, assuming chronological (oldest-first) order. Many Malaysian bank CSV exports (e.g. Maybank/CIMB) are newest-first.
- **Concrete example:**
  - Input: Upload a newest-first CSV with rows from `2026-12-15` down to `2026-11-28` → after tapping `Add`, `MoneyScreen` switches to **November 2026** instead of December 2026.

### 2.8 Required `MoneyField` accepts `RM0.00`, violating positive-sen assumptions
- **Where:** `lib/features/common/fields.dart:50-53`, `lib/features/money/tx_widgets.dart:255-260`, `lib/features/stall/stock_sheet.dart:83-88`
- **What's wrong:** `MoneyField(required: true)` only rejects empty or unparseable strings, not `0` (`parseSen("0") == 0`). `Transactions.sen` is documented in `lib/data/tables.dart:166` as `"Always positive"`.
- **Concrete example:**
  - Input: In `+ → Add spending`, enter Amount `0` and What for `"Test"`, tap `Save` → saves a **`−RM0.00`** transaction (or a `RM0.00` stock buy in `Bought stock`).

### 2.9 `NewTx.key` does not trim description before hashing, unlike `SavedTx.key`
- **Where:** `lib/data/money_repo.dart:62` vs `lib/data/money_repo.dart:99`
- **What's wrong:** `MoneyRepo.add()` stores `r.description.trim()`, so `SavedTx.key` uses the trimmed string, while `NewTx.key` computes `statementKey(..., description)` without `.trim()`.
- **Concrete example:**
  - Input: `NewTx(date: day(2026, 12, 1), description: '  Kopi', sen: 300, dir: Direction.moneyOut)` saved, then checked with `NewTx.key` → `'2026-12-1|300|moneyOut|  kopi'` != `'2026-12-1|300|moneyOut|kopi'`, so duplicate check misses.

---

## 3. `CLAUDE.md` Rule Checks & Stale Tests

### 3.1 `test/widget_test.dart` fails against current Step 4 code
- **Where:** `test/widget_test.dart:28` and `test/widget_test.dart:50`
- **What's wrong:** `CLAUDE.md` requires `flutter analyze` and `flutter test` to pass, but `test/widget_test.dart` still asserts Step 0 placeholder behaviour that Step 4 replaced.
- **Concrete examples:**
  - Line 28: `expect(find.text(S.moneyTitle), findsOneWidget)` → `MoneyScreen` AppBar title is `S.tabMoney` (`"Money"`), not `S.moneyTitle` (`"This month"`), so the test fails.
  - Line 50: taps `S.addSpending` and expects `S.comingSoon` → Step 4 wired `S.addSpending` to `showAddTxSheet(context)`, so `S.comingSoon` is never shown and the test fails.

*(All other `CLAUDE.md` rules pass: integer sen only, no AI keys, no earnings promises, calm UI, bundled fonts, Drift migrations tested up to v4.)*

---

## 4. UI at Large Text (200%) & Acting as a User

### 4.1 `SegmentedButton` with multi-word labels cramps/clips at 200% text on narrow phones
- **Where:**
  - `lib/features/split/bill_editor_screen.dart:688-701` (`_ChargesCard`: `"Printed amounts"` / `"Rates"` inside 72dp total horizontal padding)
  - `lib/features/split/split_home_screen.dart:145-153` (`"All"` / `"Still owed"` / `"All paid"` in 3 equal segments)
  - `lib/features/money/all_tx_screen.dart:88-99` (`"All"` / `"Money out"` / `"Money in"` in 3 equal segments)
- **What's wrong:** `SegmentedButton` forces all segments onto a single equal-width `Row` without wrapping to a column or scrollable chips. At 200% text scale on a 360dp-wide low-end Android screen, each segment in a 3-way split gets ~106dp (and `"Printed amounts"` gets ~144dp inside `_ChargesCard`), causing awkward multi-line squishing or clipped text.

### 4.2 `ListTile.trailing` with RM amounts squeezes titles at 200% text
- **Where:**
  - `lib/features/money/tx_widgets.dart:54-69` (`TxTile`)
  - `lib/features/stall/stall_screen.dart:183-194` (`Last nights` tiles)
  - `lib/features/money/upload_screen.dart:268-286` (`CheckboxListTile` `secondary` amount)
  - `lib/features/calendar/money_calendar.dart:307-313` (`showMoneyDay` `ListTile` trailing amount)
- **What's wrong:** Unlike `LabelValue` (which uses `Wrap` so the RM value drops below the label at 200% text), `ListTile.trailing` reserves its full natural width on the right. At 200% text scale, an amount like `"Untung RM1,234.50"` or `"−RM1,234.50"` consumes most of a 360dp row and crushes the description/date column into 1–2 words per line.
- **Concrete example:**
  - Input: `textScale = 2.0` on a 360dp screen with `TxTile` `"Restoran Ali Maju (mamak)"` / `"−RM1,234.50"` → `leading` icon + `trailing` text leave ~100dp for `title` (`maxLines: 2`), truncating the merchant name after a few characters.

### 4.3 User-flow notes (acting as a seller)
- **Stall `Payments to check` (`lib/features/stall/stall_screen.dart:170-175`)**: Sample stall adds 1 payment to check (`"1 payment to check"`), and the tile looks actionable right above `Last nights`, but has no `onTap` yet (pending Step 5). Adding a brief subtitle or snackbar explaining it's coming in the QR step—or wiring it in Step 5—avoids looking broken to someone trying the sample stall.
- **`+ → Done for tonight` with 2+ stalls open (`lib/features/add/add_sheet.dart:60-65`)**: Always opens `open.first` instead of letting the seller pick which open stall they are packing up.
- **Shared dish dims on first tap (`lib/features/split/bill_editor_screen.dart:421`, `lib/features/split/bill_draft.dart:38`)**: `DraftItem.full` is `taps.isNotEmpty` for shared dishes, so the card dims as soon as 1 friend taps it, even when 3 more friends still need to tap to join.

---

## 5. Missing Tests

1. **`lib/money/split_bill.dart`**: No test for `food == 0` with non-zero charges (currently crashes at line 239).
2. **`lib/money/insights.dart`**: No test for `theNumbers` when `days < daysInMonth` with transactions on later days; no test for `Regular payments` with `leftOut: true`, bracket/digit prefixes (`"(POS) NETFLIX"`), or duplicate shared-prefix descriptions.
3. **`lib/import/statement_parser.dart`**: No test for amounts >= 1,000 without thousands commas (`1000.00`, `1500.00`, `12345.67`) or lowercase `rm 5.50`.
4. **`lib/import/read_statement.dart`**: Zero unit tests for `readStatement()` (`StatementProblemKind.wrongType`, `.scanned`, `.nothingFound`, UTF-8 BOM stripping).
5. **`lib/features/calendar/stall_calendar.dart:18` & `lib/features/calendar/money_calendar.dart:15,23` & `lib/features/money/all_tx_screen.dart:16`**: Zero unit tests for `stallDayMark()`, `moneyDayMark()`, `dayVerdict()`, and `filterTxs()`.
6. **200% text-scale widget coverage**: Existing 200% tests skip `SplitHomeScreen`, `_ChargesCard` expanded, `_ItemForm`, `_AddTxSheet`, `UploadScreen` review list, `SetupScreen`, `StartSheet`, `PackUpSheet`, and `NightScreen`.
