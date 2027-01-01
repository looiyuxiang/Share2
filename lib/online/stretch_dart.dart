import 'dart:convert';

import '../data/lock_repo.dart';
import 'stretch.dart';

/// The same sum in plain Dart, for tests. Online saving is web only.
Future<String> stretch(
  String password,
  String name, {
  int rounds = stretchRounds,
}) async =>
    base64.encode(pbkdf2(password, utf8.encode(saltFor(name)), rounds: rounds));
