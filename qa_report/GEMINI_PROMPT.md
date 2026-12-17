You are working on Share2 Money, a Flutter app (Dart, Riverpod, go_router, Drift) for Malaysian pasar malam sellers. First read CLAUDE.md in the repo root and follow every rule in it: money is integer sen (never double), RM with 2 decimals, BM-English text (untung/rugi), always show the working when money is split or profit is calculated, never promise more earnings, calm UI (one main thing per screen), Drift migration for any schema change, tests for every money calculation. All user-facing text lives in lib/app/strings.dart, so change text there.

Fix these problems found while testing on an Android emulator. Make small, focused changes. Do not change any money formula that is not listed here.

1. Pack up sheet (lib/features/stall/): the "Enter an amount" error under "Cash in the box now" stays after the user types a valid number. Clear the error as soon as the field has a valid amount. Check the Start selling sheet and every other money form for the same bug.

2. Stock spread over nights: Bought stock sheet and Report show "RM33.33 a night = RM100.00 ÷ 3 nights" (strings.dart around line 152) but the night that takes the extra sen shows RM33.34 with the same words. Make the text honest: e.g. "RM33.33 a night = RM100.00 ÷ 3 nights (first night RM33.34, so it adds up to RM100.00)", and in the night working show "RM33.34 (RM100.00 ÷ 3, this night takes the extra 1 sen)". Use the same allocation function everywhere (lib/money/allocate.dart). Add a unit test that the per-night amounts always add up to the total.

3. Start selling sheet: when the seller has no saved places, "Somewhere else" is the only chip and there is no way to name the place, so Report shows "No place set". Add a "＋ Add place" chip that opens a small field for place name and stall fee, saves it to the stall's places (same data as Me > Stall details) and selects it. Keep "Somewhere else" too.

4. Split bill screen (lib/features/split/): pressing the Android Back button (or the app bar back arrow) on an unsaved bill with any tapped items leaves at once and loses the work. Use PopScope to ask "Buang bill ni? / Discard this bill?" with Keep editing / Discard. No dialog if nothing was changed.

5. Split bill shares: in each person's expanded working the line "Service charge + SST: RM43.00 ÷ RM75.00 food × RM12.45" pushes its amount (RM7.14) onto a new line on the left. Keep the amount right-aligned like the item rows (let the label wrap, amount stays in the right column). Add a last bold line "Total = RM50.14" that equals the person's share.

6. Saved bill screen: "RM50.14 still owed to Me" and "Me paid" (strings.dart ~line 405, bill_screen.dart line 73). When the payer is the user ("Me"), say "owed to you" and "You paid".

7. Pack up "Number sold" promises "price and profit per item" but nothing shows it. If number sold > 0, add to the night working: "Average price RMx.xx = sales ÷ number sold" and "Untung per item RMx.xx = untung ÷ number sold" (integer sen, rounded, with the working). Add tests.

8. Report: "Trend · last 4 weeks" contradicts "After about 8 weeks of selling, this shows…" (strings.dart lines 167-169). Make them agree with what the code actually needs.

9. Money > tap a transaction: hand-added transactions can only change category. Let the user also edit amount, description and date for hand-added rows (not for rows imported from statements). No schema change should be needed; if one is, add a Drift migration.

10. "Delete this payment" and "Delete transaction" delete with no confirm. Show a SnackBar with "Undo" after delete (preferred) or a confirm dialog.

11. Pressing Android Back on the Money, Calendar or Me tab closes the app. Make Back go to the Stall tab first; only exit from Stall.

12. Calendar Money view legend "$ salary day · • normal · ! over the limit" (strings.dart line 282): remove the "$" sign and the word "salary" (sellers have no salary). Use something like "▲ duit masuk besar · • biasa · ! lebih had". Also update "Daily spending limit and salary days" and the Calendar colours screen to say "big money-in day" instead of salary.

13. Pack up help text "It was a sale, so it counts as sales." under "Cash you took for yourself" is confusing. Replace with: "Duit jualan yang you ambil dari kotak. Still counts as sales."

14. Add spending > Category: when "Money out" is selected, hide "Income" and "Top-up"; when "Money in" is selected, show only categories that make sense for money in.

15. Me > App lock: add optional fingerprint unlock (local_auth package) on top of the PIN, as CLAUDE.md requires. PIN stays the fallback.

16. Money > The numbers (lib/money/insights.dart ~lines 105 and 151): when Food & drinks is the biggest category, "Biggest category" and "Eating out" repeat the same fact. Skip "Eating out" in that case.

17. Split bill "Send to <name>": when WhatsApp is not installed it opens Chrome on a WhatsApp web page. Fall back to the Android share sheet (share_plus) with the same message.

18. Night working screen: the stall card is titled just "Stall". Title it with the place name (or stall name if no place), so two stalls in one night can be told apart.

19. Calm UI: the ＋ sheet has 7 items. Show the 3 most used (Start selling or Pack up depending on state, Add spending, Split a bill) and put the rest under "More…". Rename the Stall list item "QR payments" to "QR masuk & keluar" so it is not confused with "Show my QR".

When done:
- Run `flutter analyze` and fix every issue.
- Run `flutter test` and make sure all tests pass, including new tests for items 2, 5 and 7.
- Give me a short list of what you changed, file by file, and anything you could not do.
