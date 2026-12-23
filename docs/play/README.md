# Play closed test: the steps, in order

_Google's rules checked 22 December 2026. They change often, so read the linked page before each big step._

The rule: a new personal account needs **at least 12 testers, opted in for 14 days in a row**, before it can ask for production ([Google's page](https://support.google.com/googleplay/android-developer/answer/14151465)). Ask about 20 people, so 12 stay.

| File | Use it for |
|---|---|
| [store-listing.md](store-listing.md) | Name, short and full description, in 3 languages |
| [testers.md](testers.md) | Sign-up form, messages, feedback questions |
| [../data-safety.md](../data-safety.md) | Data safety form and the other App content forms |
| [../privacy-policy.md](../privacy-policy.md) | The privacy policy page |
| [when-firebase-is-on.md](when-firebase-is-on.md) | What to change later, when the app gets internet |

## A. Before you pay or upload

1. Done on 23 December: the profit bugs from the pretend-seller test (ingredient money, stall fee paid from the box).
2. Make a new Gmail for the app, for example for support. **Your developer email is public on Google Play.**
3. Know this: for a personal account, Google Play also shows **your legal name and country** in public. If you earn money on Play, it shows your **full address** ([Google's page](https://support.google.com/googleplay/android-developer/answer/13628312)).
4. Share the sign-up form now (see [testers.md](testers.md)). Do not send the test link yet.

## B. Put the privacy policy online

Google needs a policy even when the app collects nothing. It must be a public web page, not a PDF.

1. Fill in the 2 [TO FILL] parts in `docs/privacy-policy.md`: developer name and support email. Search the file for `[TO FILL`: none may be left.
2. On GitHub: repo Settings → Pages → Deploy from a branch → `main`, folder `/docs` → Save.
3. Wait a few minutes, then open `https://looiyuxiang.github.io/share2/privacy-policy.html` on a phone that is not signed in to GitHub.
4. Put that address in `privacyPolicyUrl` (`lib/features/me/your_data_screen.dart`). Google wants the policy inside the app too. Do this **before** you build.

This puts every file in `docs/` on the web. The repo is already public, so nothing new is shown.

## C. Create the account and the app

1. Pay the one-time US$25 and verify your identity.
2. Create app: "Share2 Money", default language English, app, free.
3. Follow `docs/release.md` to make the upload key and the `.aab` file.
4. The app id must be `my.share2.money`. **It can never change after the first upload.** Check `applicationId` in `android/app/build.gradle.kts` before you build.
5. Google needs target API level 36 for new apps. Flutter 3.50.3 already uses 36, so nothing to change.

## D. Fill in the forms

1. Store listing: copy from `store-listing.md`. The icon, banner and 6 screenshots in each language are in [pictures/](pictures/). If a screen changed since, make them again first (the command is in `store-listing.md`).
2. App content: copy from `data-safety.md`.
3. Look in App content for a question about **exact alarms**. We have not seen this page ourselves, so it may not be there. If it asks, the app uses `SCHEDULE_EXACT_ALARM` only, for a closing-time reminder the seller turns on. It does not use `USE_EXACT_ALARM`. Do not say it is an alarm clock or calendar app.

## E. Start the test

1. Test and release → Testing → Closed testing → Manage track.
2. Countries: Malaysia.
3. Testers → Create email list → paste the Gmails.
4. Feedback: your support email.
5. Create a release, upload the `.aab`, and send it for review.
6. After it uploads, open the app bundle's details and look at **Permissions**. `INTERNET` must not be there. If it is, the "No data collected" answer is wrong: stop and fix it.
7. After Google publishes the test, copy the join link. It can take a few hours to work.
8. Join and install it yourself first. Then send the link to everyone.

## F. The 14 days

1. Write down the date when tester number 12 joins. Day 14 is counted from there, not from your first tester.
2. Send the messages in `testers.md` on days 1, 3, 7 and 14.
3. Fix bugs and upload new versions during the test. This does not restart the 14 days.
4. Keep the feedback log. Google asks about it.

## G. Ask for production

Dashboard → Apply for production. At least 12 testers must **still** be opted in at that moment, so tell them not to leave yet. Google says review usually takes 7 days or less. It can ask you to test longer if testers did not really use the app.

## Common traps

- A tester who leaves and joins again starts from day 0.
- The Gmail on your list must be the same Gmail as in the tester's Play Store app.
- Joining is not enough. They must also install it and use it.
- An internal test does not count for the 14 days. It must be a **closed** test.
