# Release basics: from this repo to a Play closed test

Plain steps for the first upload. Do them on your PC, in the repo folder.

## 1. What is already set

| Thing | Value | Where |
|---|---|---|
| App id | `my.share2.money` | `android/app/build.gradle.kts` (`applicationId`) |
| Name under the icon | Share2 Money | `android/app/src/main/AndroidManifest.xml` (`android:label`) |
| Version | 1.0.0 (build 1) | `pubspec.yaml` (`version: 1.0.0+1`) |
| Icon | gold S2 coin on purple, adaptive and themed (Android 13+) | `android/app/src/main/res/mipmap-*` |
| Play Store icon (512 × 512) | | `docs/store/icon-512.png` |

**The app id can never change once the app is on Play.** Change it now if you want another one (for example your own domain backwards, like `com.yourname.share2`). Phones with the old debug build (`com.share2.share2_money`) see the new build as a different app: make a backup in the old one (Me → Backup and export), then restore it in the new one. Backups work across both.

## 2. Make your upload key (once)

The upload key signs every build you send to Play. Google then re-signs the app for phones (Play App Signing), so if this key is ever lost, Google can reset it, but that takes days. Keep it safe.

In a terminal (Android Studio's own Java works: `"C:\Program Files\Android\Android Studio\jbr\bin\keytool"` on Windows):

```
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

It asks for a password and your name. Then:

1. Move `upload-keystore.jks` into the `android` folder of this repo. Git ignores `*.jks`, so it is never committed.
2. Make `android/key.properties` (also ignored by git) with:

   ```
   storePassword=the password you typed
   keyPassword=the password you typed
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```

3. Copy both files and the password somewhere safe that is not this PC (a password manager, or a USB stick kept at home). Never put them in Google Drive shared folders, chat or email.

Without `key.properties`, release builds fall back to the debug key, which Play refuses. That is only for trying a release build on your own phone.

## 3. Build the upload file

```
flutter analyze
flutter test
flutter build appbundle --release
```

The file is `build/app/outputs/bundle/release/app-release.aab`. Each new upload needs a higher build number: change `version: 1.0.0+1` to `1.0.0+2`, then `1.0.1+3` and so on.

## 4. Play Console, first time

1. Pay the one-time US$25 and verify your identity (personal account).
2. Create app: name "Share2 Money", app, free.
3. Turn on Play App Signing when asked (the default) and upload the `.aab` to **Testing → Closed testing**.
4. Fill in **App content**: privacy policy URL (`docs/privacy-policy.md` once it is online), Data safety (answers in `docs/data-safety.md`), ads: none, target audience 18+, financial features: record keeper only.
5. Store listing: short and full description (no earnings promises), the 512 icon, at least 2 phone screenshots, and a 1024 × 500 feature graphic.
6. Testers: an email list or Google Group. A new personal account needs **12 testers opted in for 14 days in a row** before it can apply for production. Recruit about 20 so 12 stay.

## 5. Still to do before production

- Crashlytics: needs your Firebase project (`lib/app/crash_report.dart`).
- Privacy policy: fill the [TO FILL] parts and put it on a public page.
- Try the release build on a low-end phone, at large text, with the reminder on and a real receipt scan.
