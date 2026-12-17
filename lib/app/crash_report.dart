import 'package:flutter/foundation.dart';

/// Where crashes go.
///
/// PLACEHOLDER: Firebase Crashlytics needs a Firebase project, which only
/// the owner can make. Until then crashes are only printed (debug builds).
/// To switch it on (see PROGRESS.md):
///  1. Make a Firebase project and add the Android app
///     (com.share2.share2_money, or the final app id).
///  2. `dart pub global activate flutterfire_cli`, then `flutterfire configure`
///     in this folder. It writes lib/firebase_options.dart and
///     android/app/google-services.json.
///  3. `flutter pub add firebase_core firebase_crashlytics`.
///  4. In main(): `await Firebase.initializeApp(options:
///     DefaultFirebaseOptions.currentPlatform);` and use
///     [CrashlyticsReporter] below instead of [PrintReporter].
///  5. Give the app internet again: delete the two `tools:node="remove"`
///     lines in android/app/src/main/AndroidManifest.xml. ML Kit (receipt
///     and screenshot reading) then also sends Google its usage reports:
///     add both to docs/data-safety.md and docs/privacy-policy.md.
///
/// Crash reports carry the error and the code that failed, never records:
/// do not add amounts, descriptions or names to them.
abstract interface class CrashReporter {
  void record(Object error, StackTrace? stack, {required bool fatal});
}

class PrintReporter implements CrashReporter {
  const PrintReporter();
  @override
  void record(Object error, StackTrace? stack, {required bool fatal}) {
    debugPrint('${fatal ? 'Crash' : 'Error'}: $error\n$stack');
  }
}

// class CrashlyticsReporter implements CrashReporter {
//   @override
//   void record(Object error, StackTrace? stack, {required bool fatal}) =>
//       FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);
// }

/// Sends Flutter errors and uncaught async errors to [reporter].
void catchCrashes(CrashReporter reporter) {
  final flutterDefault = FlutterError.onError;
  FlutterError.onError = (details) {
    flutterDefault?.call(details);
    reporter.record(details.exception, details.stack, fatal: false);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.record(error, stack, fatal: true);
    return true;
  };
}
