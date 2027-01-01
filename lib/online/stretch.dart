/// Turns a password into what is sent to the server (the "proof"), so the
/// password itself never leaves the browser.
library;

export 'stretch_dart.dart' if (dart.library.js_interop) 'stretch_web.dart';

/// Slow on purpose: a stolen database can't be tried against many passwords.
const stretchRounds = 600000;

/// Each account name gives the same password a different proof.
String saltFor(String name) => 'share2money:$name';
