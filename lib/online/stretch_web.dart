import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart';

import 'stretch.dart';

extension type _Pbkdf2._(JSObject _) implements JSObject {
  external factory _Pbkdf2({
    String name,
    JSUint8Array salt,
    int iterations,
    String hash,
  });
}

/// PBKDF2-HMAC-SHA256 by the browser itself: a blink, even on a slow phone.
Future<String> stretch(
  String password,
  String name, {
  int rounds = stretchRounds,
}) async {
  final subtle = window.crypto.subtle;
  final key = await subtle
      .importKey(
        'raw',
        utf8.encode(password).toJS,
        'PBKDF2'.toJS,
        false,
        ['deriveBits'.toJS].toJS,
      )
      .toDart;
  final bits = await subtle
      .deriveBits(
        _Pbkdf2(
          name: 'PBKDF2',
          salt: utf8.encode(saltFor(name)).toJS,
          iterations: rounds,
          hash: 'SHA-256',
        ),
        key,
        256,
      )
      .toDart;
  return base64.encode(Uint8List.view(bits.toDart));
}
