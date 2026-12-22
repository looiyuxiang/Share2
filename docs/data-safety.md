# Google Play Data safety: answers for Share2 Money

_Last updated: 17 December 2026. Keep this in step with the app and with docs/privacy-policy.md. Update it whenever the app starts sending anything off the phone._

Play counts data as "collected" only when it leaves the phone (to us or a third party). Records that stay on the phone, and files the user saves themselves, are not "collected".

## Version 1 as built now (no Crashlytics yet)

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **No** |
| Is all of the user data collected by your app encrypted in transit? | Not applicable (nothing collected) |
| Do you provide a way for users to request that their data is deleted? | Not applicable: nothing is collected. Users can delete one record, or all of them (Me → Your data → Delete all records), or uninstall. |

## Once Firebase Crashlytics is switched on

| Data type | Collected | Shared | Optional? | Why |
|---|---|---|---|---|
| App info and performance → Crash logs | Yes | No | No (required) | App functionality, analytics (fixing crashes) |
| App info and performance → Diagnostics | Yes | No | No (required) | App functionality |
| Device or other IDs (Crashlytics install ID) | Yes | No | No (required) | App functionality |

- Encrypted in transit: **Yes** (HTTPS).
- Processed ephemerally: No.
- Deletion: users can't ask us to delete crash reports by ID; Crashlytics deletes them after 90 days. Say so in the policy.
- Financial info, messages, contacts, photos and files, location, personal info: **not collected**. They are read or kept on the phone only.

If crash reports are later made optional (a switch in Me), change "Optional?" to Yes.

## Permissions to explain in the listing

- `USE_BIOMETRIC`: only used when the seller turns on fingerprint unlock.
- `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED`: only for the closing-time reminder, which is off until the seller turns it on in Stall details. Made on the phone; nothing is sent anywhere. The app uses inexact alarms, so it does not ask for "Alarms and reminders" (`SCHEDULE_EXACT_ALARM`).
- No internet permission. Release builds remove `INTERNET` and `ACCESS_NETWORK_STATE` (ML Kit's datatransport library adds them, to send Google usage reports), so nothing can leave the phone. Debug builds keep them for hot reload.
- When Crashlytics is turned on, internet comes back (step 5 in `lib/app/crash_report.dart`), and ML Kit's usage reports go to Google too. Then also declare for ML Kit: "App info and performance → Diagnostics" and "Device or other IDs", collected, not shared, for analytics. Check Google's current ML Kit data disclosure page first.
- Camera: receipts are taken with the phone's own camera app (image_picker), so no camera permission is asked for.
- Files: picked through Android's own file picker, so no storage permission is asked for.

## Other Play forms

- Ads: **No ads**.
- Target audience: 18 and over.
- Financial features declaration: the app is a personal record keeper. It does not move money, give loans or give financial advice.
- Privacy policy URL: host docs/privacy-policy.md (filled in) on a public page. [TO FILL]
