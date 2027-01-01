import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Why something online did not work.
enum OnlineProblem {
  /// No internet, or the server is down. Nothing is lost: try again later.
  offline,

  /// Wrong name, password or recovery code.
  wrong,

  nameTaken,

  /// Too many tries. Wait a while.
  tooMany,

  /// The session has ended: sign in again.
  signedOut,

  /// Another device saved first.
  changed,

  /// More records than one account can hold.
  tooBig,

  /// The online copy was made by a newer app than the one open now.
  tooNew,

  /// The online copy can't be read.
  damaged,
}

class OnlineException implements Exception {
  const OnlineException(this.problem);
  final OnlineProblem problem;
  @override
  String toString() => 'OnlineException($problem)';
}

/// What the account holds now. Revision 0 = nothing saved yet.
typedef OnlineHead = ({int revision, String hash, DateTime? savedAt});

/// Sent for "no records", whose fingerprint is ''.
const noRecordsHash =
    '0000000000000000000000000000000000000000000000000000000000000000';

/// Talks to server/src/index.js. Records go and come as the app's own backup
/// file, gzipped.
class OnlineApi {
  OnlineApi(this._client, this._base);
  final http.Client _client;
  final Uri _base;

  Future<Map<String, Object?>> _call(
    String method,
    String path, {
    String? token,
    String? body,
    Map<String, String> headers = const {},
  }) async {
    final http.Response r;
    try {
      final q = http.Request(method, _base.resolve('api/$path'));
      q.headers.addAll({
        if (token != null) 'authorization': 'Bearer $token',
        ...headers,
      });
      if (body != null) q.body = body;
      r = await _client
          .send(q)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 60));
    } catch (_) {
      throw const OnlineException(OnlineProblem.offline);
    }
    if (r.statusCode == 200) {
      try {
        return (jsonDecode(r.body) as Map).cast<String, Object?>();
      } catch (_) {
        // A café's Wi-Fi sign-in page, not our server.
        throw const OnlineException(OnlineProblem.offline);
      }
    }
    throw OnlineException(switch ((r.statusCode, r.body)) {
      (401, _) => OnlineProblem.signedOut,
      (403, final b) when b.contains('"wrong"') => OnlineProblem.wrong,
      (409, final b) when b.contains('"nameTaken"') => OnlineProblem.nameTaken,
      (409, _) => OnlineProblem.changed,
      (413, _) => OnlineProblem.tooBig,
      (429, final b) when b.contains('"tooMany"') => OnlineProblem.tooMany,
      _ => OnlineProblem.offline,
    });
  }

  Future<String> _session(String path, Map<String, String> body) async =>
      (await _call('POST', path, body: jsonEncode(body)))['token']! as String;

  Future<String> signUp(String name, String proof, String recovery) =>
      _session('signup', {'name': name, 'proof': proof, 'recovery': recovery});

  Future<String> signIn(String name, String proof) =>
      _session('login', {'name': name, 'proof': proof});

  Future<String> recover(
    String name,
    String recovery,
    String newProof,
    String newRecovery,
  ) => _session('recover', {
    'name': name,
    'recovery': recovery,
    'newProof': newProof,
    'newRecovery': newRecovery,
  });

  static DateTime? _time(Object? ms) =>
      ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;

  static OnlineHead _head(Map<String, Object?> j) => (
    revision: j['revision']! as int,
    hash: j['hash'] == noRecordsHash ? '' : j['hash']! as String,
    savedAt: _time(j['savedAt']),
  );

  Future<OnlineHead> head(String token) async =>
      _head(await _call('GET', 'head', token: token));

  /// The online copy; null text when there is none.
  Future<({OnlineHead head, String? backup})> load(String token) async {
    final j = await _call('GET', 'save', token: token);
    final data = j['data']! as String;
    return (head: _head(j), backup: data.isEmpty ? null : unpack(data));
  }

  /// Saves [backup] over revision [base]. Throws [OnlineProblem.changed] when
  /// the account is no longer at [base]. With [keepPrevious] the copy it
  /// replaces is kept for a month.
  Future<({int revision, DateTime savedAt})> save(
    String token,
    String backup, {
    required int base,
    required String hash,
    bool keepPrevious = false,
  }) async {
    final j = await _call(
      'PUT',
      'save',
      token: token,
      body: pack(backup),
      headers: {
        'x-base-revision': '$base',
        'x-hash': hash.isEmpty ? noRecordsHash : hash,
        if (keepPrevious) 'x-keep-previous': '1',
      },
    );
    return (revision: j['revision']! as int, savedAt: _time(j['savedAt'])!);
  }

  Future<List<({int revision, DateTime savedAt})>> older(String token) async {
    final j = await _call('GET', 'saves', token: token);
    return [
      for (final s in (j['saves']! as List).cast<Map<String, Object?>>())
        (revision: s['revision']! as int, savedAt: _time(s['savedAt'])!),
    ];
  }

  Future<String> loadOlder(String token, int revision) async => unpack(
    (await _call('GET', 'saves/$revision', token: token))['data']! as String,
  );

  /// Deletes every online copy; the account stays. The new revision.
  Future<int> deleteSaves(String token) async =>
      (await _call('DELETE', 'saves', token: token))['revision']! as int;

  Future<void> signOut(String token) => _call('POST', 'logout', token: token);

  Future<void> deleteAccount(String token) =>
      _call('DELETE', 'account', token: token);
}

String pack(String text) =>
    base64.encode(const GZipEncoder().encodeBytes(utf8.encode(text)));

String unpack(String data) {
  try {
    return utf8.decode(const GZipDecoder().decodeBytes(base64.decode(data)));
  } catch (e) {
    debugPrint('Online copy unreadable: $e');
    throw const OnlineException(OnlineProblem.damaged);
  }
}
