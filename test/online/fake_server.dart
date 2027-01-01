import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:share2_money/data/database.dart';
import 'package:share2_money/online/online_api.dart';
import 'package:share2_money/online/online_repo.dart';

/// server/src/index.js for one seller, in memory. The real one has its own
/// tests in server/test.
class FakeServer {
  final proofs = <String, String>{};
  final codes = <String, String>{};
  final tokens = <String, String>{};
  final saves = <int, ({String data, String hash, bool kept})>{};
  int revision = 0;
  int puts = 0;
  bool offline = false;

  /// The save arrives, but its answer is lost on the way back.
  bool loseAnswer = false;

  /// Runs once, just before the next save is looked at.
  Future<void> Function()? beforePut;
  var _next = 0;

  http.Client get client => MockClient(_answer);

  OnlineRepo repo(AppDatabase db) => OnlineRepo(
    db,
    OnlineApi(client, Uri.parse('https://share2.test/')),
    stretcher: (password, name) async => 'proof $name $password',
  );

  http.Response _json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);
  http.Response _no(int status, String code) => _json({'error': code}, status);

  http.Response _session(String name) {
    final t = 'token${_next++}';
    tokens[t] = name;
    return _json({'token': t});
  }

  Future<http.Response> _answer(http.Request q) async {
    if (offline) throw http.ClientException('offline');
    final path = q.url.path.substring('/api/'.length);
    if (q.method == 'POST' && path != 'logout') {
      final b = (jsonDecode(q.body) as Map).cast<String, String>();
      final name = b['name']!;
      switch (path) {
        case 'signup':
          if (proofs.containsKey(name)) return _no(409, 'nameTaken');
          proofs[name] = b['proof']!;
          codes[name] = b['recovery']!;
          return _session(name);
        case 'login':
          if (proofs[name] != b['proof']) return _no(403, 'wrong');
          return _session(name);
        case 'recover':
          if (codes[name] != b['recovery']) return _no(403, 'wrong');
          tokens.clear();
          proofs[name] = b['newProof']!;
          codes[name] = b['newRecovery']!;
          return _session(name);
      }
    }
    final token = q.headers['authorization']?.substring('Bearer '.length);
    if (!tokens.containsKey(token)) return _no(401, 'signIn');
    final head = {
      'revision': revision,
      'hash': saves[revision]?.hash ?? '',
      'savedAt': saves[revision] == null ? null : 1000 * revision,
    };
    switch ('${q.method} $path') {
      case 'GET head':
        return _json(head);
      case 'GET save':
        return _json({...head, 'data': saves[revision]?.data ?? ''});
      case 'GET saves':
        return _json({
          'saves': [
            for (final r in saves.keys.toList().reversed)
              if (r < revision) {'revision': r, 'savedAt': 1000 * r},
          ],
        });
      case 'PUT save':
        final before = beforePut;
        beforePut = null;
        await before?.call();
        if (q.headers['x-base-revision'] != '$revision') {
          return _no(409, 'changed');
        }
        final old = saves[revision];
        if (old != null && q.headers['x-keep-previous'] == '1') {
          saves[revision] = (data: old.data, hash: old.hash, kept: true);
        }
        puts++;
        saves[++revision] = (
          data: q.body,
          hash: q.headers['x-hash']!,
          kept: false,
        );
        if (loseAnswer) {
          loseAnswer = false;
          throw http.ClientException('connection lost');
        }
        return _json({'revision': revision, 'savedAt': 1000 * revision});
      case 'DELETE saves':
        saves.clear();
        return _json({'revision': ++revision});
      case 'DELETE account':
        proofs.clear();
        tokens.clear();
        saves.clear();
        return _json({});
      case 'POST logout':
        tokens.remove(token);
        return _json({});
    }
    return _json({
      'data': saves[int.parse(path.substring('saves/'.length))]!.data,
    });
  }
}
