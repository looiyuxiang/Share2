# When Firebase is switched on

The first test build has no internet permission, so it sends nothing. The listing, the policy and the Data safety form say so. The day a build with Firebase is uploaded, those texts become wrong.

Google's form covers **every version on Play at the same time**, so change these before you upload that build:

1. **Data safety form:** change "No data collected" to the tables in `docs/data-safety.md` (Crashlytics, usage counts, ML Kit).
2. **Privacy policy:** replace the "Internet and crash reports" section with the text below, and change the date.
3. **In the app:** update `dataFacts` in all 3 language files.
4. **Store listing:** "Works without internet" is still true. "We cannot see them" is still true for records.

## Privacy policy text to use then

> ## Crash reports
>
> When the app crashes, Firebase Crashlytics (a Google service) receives a crash report: the error, the part of the app's code that failed, your phone model, Android version, app version, and a random ID for this app install. We do not add your records, amounts, descriptions or names to it. Google keeps crash reports for 90 days. Google's privacy policy: https://policies.google.com/privacy
>
> ## Reading photos
>
> The app reads photos on your phone with Google ML Kit. Your photo and its text are not sent. ML Kit sends Google technical details about how it runs: phone model, Android version, app name and version, a random ID for this app install, speed, picture format and size, and error codes.
>
> ## Usage counts
>
> The first time you open the app, it asks if we may count how the app is used. If you say "Yes", Firebase Analytics (a Google service) receives the names of things that happened, such as "night started" or "bill saved", with the time, a random ID for this app install, your phone model, Android and app version, and your rough area (worked out from a shortened internet address). It never receives your RM amounts, profit or loss, names, places, photos or statements. We use the counts only to see which parts of the app are hard to use.
>
> If you say "No", nothing is counted and the app works the same. You can change your answer anytime in Me. Turning it off stops new counts and gives the app a new random ID.

Sources: [ML Kit](https://developers.google.com/ml-kit/android-data-disclosure), [Firebase](https://firebase.google.com/docs/android/play-data-disclosure). Read both again on the day, because they change with new versions.
