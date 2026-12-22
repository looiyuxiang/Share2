# Share2 Money: Privacy Policy

_Last updated: 17 December 2026. DRAFT: fill in the parts marked [TO FILL] before publishing._

Share2 Money helps pasar malam sellers track their stall, their own money and split bills. This policy says what the app does with your information.

## The short version

- Your records stay on your phone. The app has no account, no sign-in and no server that holds your records.
- We do not sell or share your information, and the app shows no ads.
- If the app crashes, a crash report is sent so we can fix the problem. It holds no records of your money. (See "Crash reports".)

## What the app keeps on your phone

- Your stall: its name, what you sell, your places, their stall fees, weekdays (jadual) and closing times, why you rested a night, each night's float, sales, costs and number sold, stock you bought.
- QR payments you add or that come from statements you upload, and whether each one is for business or personal.
- Your own money: transactions you type in or upload from bank and e-wallet statements (date, description, amount, category, bank name).
- Split bills: bill items, the names you type for friends, each person's share and whether they paid.
- Settings, such as your daily spending limit and the app's theme.
- If you add it: a picture of your own DuitNow / TNG payment QR, to show customers.
- If you turn on the app lock: a scrambled form (hash) of your PIN, never the PIN itself.

All of this is kept in the app's own storage on your phone. We cannot see it.

## Files you choose

- **Statements.** When you upload a PDF or CSV statement, the app reads it on your phone. It is not sent anywhere. If the PDF has a password, the password is used once to open it and is not saved.
- **Photos and screenshots.** When you scan a receipt, or pick TNG screenshots or a photo of a statement, the app reads the text on your phone (Google ML Kit's on-device text recognition, which works offline). The photo and its text are not sent anywhere and the photo is not kept; only what you choose to add is saved.
- **Your QR picture.** When you pick a picture of your payment QR, the app keeps a copy (made smaller if it is big) in its own storage. It is not sent anywhere.
- **Backups and CSV exports.** When you make a backup or export a CSV, the app saves the file where you choose (for example Google Drive or your phone's Downloads). That place's own privacy terms then apply. A backup file holds all your records and is not encrypted, so keep it somewhere private.

## Reminders

If you turn on the closing-time reminder, the app asks Android to show a notification before each closing time on your jadual days. It is set on your phone only; nothing is sent anywhere.

## Android's own backup

Android may copy app data to your Google account's backup, if you turned that on in your phone's settings, so it comes back on a new phone. Google runs that backup, not us. [TO FILL: keep or turn off, see PROGRESS.md decision C.]

## Fingerprint unlock

If you turn on fingerprint unlock, Android checks your fingerprint or face. The app only learns "yes" or "no"; it never gets your fingerprint.

## Crash reports

[TO FILL when Firebase Crashlytics is added.] When the app crashes, Firebase Crashlytics (a Google service) receives a crash report: the error, the part of the app's code that failed, your phone model, Android version, app version, and a random ID for this app install. It never includes your records, amounts, descriptions or names. Google keeps crash reports for 90 days. Google's privacy policy: https://policies.google.com/privacy

## Usage counts

[TO FILL when Firebase Analytics is added: remove this line. Until then the app does not ask and counts nothing.] The first time you open the app, it asks if we may count how the app is used. If you say "Yes", Firebase Analytics (a Google service) receives the names of things that happened, such as "night started" or "bill saved", with the time, a random ID for this app install, your phone model, Android and app version, and your rough area (worked out from a shortened internet address). It never receives your RM amounts, profit or loss, names, places, photos or statements. We use the counts only to see which parts of the app are hard to use.

If you say "No", nothing is counted and the app works the same. You can change your answer anytime in Me. Turning it off stops new counts and gives the app a new random ID.

## Friends' names

Names you type into a split bill stay on your phone. When you send a WhatsApp message from the app, you choose to send it, and WhatsApp's terms apply to that message.

## Deleting your information

- Clear one record: delete it in the app.
- Clear sample data: "Clear sample" in the app.
- Clear everything: Me → Your data → Delete all records, or uninstall the app, or clear its storage in your phone's Settings. Backup files you saved elsewhere stay until you delete them.

Because we hold none of your records, we cannot delete or return them for you.

## Children

The app is for adults who run a stall or manage their own money. It is not directed at children under 13.

## Changes

If this policy changes, the new version will be in the app's store listing with a new date.

## Contact

[TO FILL: developer name and support email]
