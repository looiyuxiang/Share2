# Share2 Money

Flutter app for Malaysian pasar malam (night market) sellers: Stall, Money, Calendar, split bill.
reference/ holds the old HTML version. Copy its features, flows and money logic, not its code.

## Stack
- Flutter (Dart), Android first
- Riverpod for state, go_router for screens, Drift (SQLite) for on-phone data
- google_mlkit_text_recognition for free on-device receipt scans

## Rules
- Calm UI: one main thing per screen, bottom tabs (Stall, Money, +, Calendar, Me), one + button, extra details hidden until tapped. Purple and gold.
- Text comes in full English, full Bahasa Melayu and full Simplified Chinese, never mixed; the seller picks in Me. Every new line goes in strings_en.dart, strings_ms.dart and strings_zh.dart (lib/app/). Money is RM with 2 decimals.
- Always show the working when money is split or profit is calculated.
- Store money as integer sen, never as double.
- No paid APIs or AI keys in the app. Paid AI is Pro only, capped, and goes through a server.
- Never write text that promises sellers more earnings.

## Workflow
- Plan first and show me before big changes.
- Run `flutter analyze` and `flutter test` before saying something is done.
- Write tests for all money calculations.

## Public release must-haves
- Drift migrations for every schema change; never lose user data
- Export/backup of all records
- Firebase Crashlytics
- Works offline, on low-end Android, with large text
- Optional PIN or fingerprint lock
- Privacy policy and Data safety info kept up to date