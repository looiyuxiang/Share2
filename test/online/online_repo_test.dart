import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/backup.dart';
import 'package:share2_money/data/database.dart';
import 'package:share2_money/data/stall_repo.dart';
import 'package:share2_money/features/stall/sample_stall.dart';
import 'package:share2_money/online/online_api.dart';
import 'package:share2_money/online/online_repo.dart';

import 'fake_server.dart';

final _now = DateTime(2026, 12, 16, 19);

Matcher problem(OnlineProblem p) =>
    throwsA(isA<OnlineException>().having((e) => e.problem, 'problem', p));

void main() {
  late FakeServer server;
  late AppDatabase phone, laptop;
  late OnlineRepo a, b;
  late Directory dir;

  // Two devices, two databases: on purpose.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    server = FakeServer();
    // In the background, as in a browser: the app talks to its database
    // through messages, and mistakes that only show there are caught here.
    dir = Directory.systemTemp.createTempSync('share2');
    phone = AppDatabase(
      NativeDatabase.createInBackground(File('${dir.path}/phone.sqlite')),
    );
    laptop = AppDatabase(
      NativeDatabase.createInBackground(File('${dir.path}/laptop.sqlite')),
    );
    a = server.repo(phone);
    b = server.repo(laptop);
  });
  tearDown(() async {
    await phone.close();
    await laptop.close();
    dir.deleteSync(recursive: true);
  });

  Future<void> addPlace(AppDatabase db, String name) =>
      db.into(db.places).insert(PlacesCompanion.insert(name: name));
  Future<List<String>> places(AppDatabase db) async => [
    for (final p in await db.select(db.places).get()) p.name,
  ];
  Future<String> hash(AppDatabase db) async =>
      recordsHash(db, await makeBackup(db, _now));

  Future<void> bothSignedIn() async {
    await a.signUp('Kak Yah', 'password1');
    await addPlace(phone, 'Taman Melati');
    await a.sync();
    await b.signIn('kakyah', 'password1');
    await b.sync();
  }

  test('a cleared browser gets every record back after signing in', () async {
    await loadSampleStall(StallRepo(phone), _now);
    await a.signUp('012-345 6789', 'password1');
    expect(await a.sync(), isA<InStep>());

    await b.signIn('0123456789', 'password1');
    expect(await b.sync(), isA<InStep>());
    expect(await hash(laptop), await hash(phone));
    expect(await hash(laptop), isNot(''));
    expect(server.puts, 1);
  });

  test('no change means nothing is sent', () async {
    await bothSignedIn();
    final puts = server.puts;
    await a.sync();
    await b.sync();
    expect(server.puts, puts);
  });

  test('two devices take turns without asking', () async {
    await bothSignedIn();
    await addPlace(laptop, 'Kepong');
    await b.sync();
    await a.sync();
    expect(await places(phone), ['Taman Melati', 'Kepong']);
    await addPlace(phone, 'Setapak');
    await a.sync();
    await b.sync();
    expect(await places(laptop), ['Taman Melati', 'Kepong', 'Setapak']);
  });

  group('both changed', () {
    setUp(() async {
      await bothSignedIn();
      await addPlace(phone, 'From phone');
      await a.sync();
      await addPlace(laptop, 'From laptop');
      await addPlace(laptop, 'From laptop 2');
    });

    test('nothing is overwritten until the seller picks', () async {
      expect(await b.sync(), isA<NeedsChoice>());
      expect(await b.sync(), isA<NeedsChoice>());
      expect(await places(laptop), [
        'Taman Melati',
        'From laptop',
        'From laptop 2',
      ]);
      await a.sync();
      expect(await places(phone), ['Taman Melati', 'From phone']);
      await expectLater(b.signOut(), problem(OnlineProblem.changed));
      expect(await places(laptop), hasLength(3));
    });

    test('keep this browser: the online one stays in older saves', () async {
      await b.keepHere();
      expect(await b.sync(), isA<InStep>());
      await a.sync();
      expect(await places(phone), contains('From laptop 2'));
      final kept = server.saves.entries.singleWhere((s) => s.value.kept);
      await b.goBackTo((await b.readOlder(kept.key)).backup);
      expect(await places(laptop), ['Taman Melati', 'From phone']);
    });

    test('keep the online one: this browser stays in older saves', () async {
      await b.keepOnline();
      expect(await places(laptop), ['Taman Melati', 'From phone']);
      expect(await b.sync(), isA<InStep>());
      expect(await a.sync(), isA<InStep>());
      expect(await places(phone), ['Taman Melati', 'From phone']);
      final mine = server.saves.keys.elementAt(server.saves.length - 2);
      expect(server.saves[mine]!.kept, isTrue);
      await b.goBackTo((await b.readOlder(mine)).backup);
      expect(await places(laptop), contains('From laptop 2'));
      await a.sync();
      expect(await places(phone), contains('From laptop 2'));
    });
  });

  test('another device saves in the middle of a save', () async {
    await bothSignedIn();
    await addPlace(laptop, 'From laptop');
    await addPlace(phone, 'From phone');
    server.beforePut = () async => a.sync();
    expect(await b.sync(), isA<NeedsChoice>());
    expect(await places(laptop), ['Taman Melati', 'From laptop']);
  });

  test('a lost answer is not taken for another device', () async {
    await bothSignedIn();
    await addPlace(phone, 'One');
    server.loseAnswer = true;
    await expectLater(a.sync(), problem(OnlineProblem.offline));
    await addPlace(phone, 'Two');
    expect(await a.sync(), isA<InStep>());
    await b.sync();
    expect(await places(laptop), ['Taman Melati', 'One', 'Two']);
  });

  test('offline keeps the records, and saves them later', () async {
    await bothSignedIn();
    server.offline = true;
    await addPlace(phone, 'No signal');
    await expectLater(a.sync(), problem(OnlineProblem.offline));
    await expectLater(a.signOut(), problem(OnlineProblem.offline));
    await expectLater(a.deleteRecords(), problem(OnlineProblem.offline));
    expect(await places(phone), ['Taman Melati', 'No signal']);
    server.offline = false;
    await a.sync();
    await b.sync();
    expect(await places(laptop), ['Taman Melati', 'No signal']);
  });

  test(
    'deleting everything deletes it online and on the other device',
    () async {
      await bothSignedIn();
      await a.deleteRecords();
      expect(server.saves, isEmpty);
      expect(await hash(phone), '');
      expect(await a.sync(), isA<InStep>());
      await b.sync();
      expect(await hash(laptop), '');
      // And it still works after.
      await addPlace(laptop, 'New start');
      await b.sync();
      await a.sync();
      expect(await places(phone), ['New start']);
    },
  );

  test('records typed before signing in are not thrown away', () async {
    await a.signUp('kakyah', 'password1');
    await addPlace(phone, 'Online');
    await a.sync();
    await addPlace(laptop, 'Typed first');
    await b.signIn('kakyah', 'password1');
    final c = await b.sync();
    expect(c, isA<NeedsChoice>());
    expect(await places(laptop), ['Typed first']);
  });

  test('signing out saves, then leaves nothing in the browser', () async {
    await bothSignedIn();
    await addPlace(laptop, 'Last one');
    await b.signOut();
    expect(await hash(laptop), '');
    expect(await b.account(), isNull);
    await a.sync();
    expect(await places(phone), ['Taman Melati', 'Last one']);
    expect(server.tokens, hasLength(1));
  });

  test('a new password signs the other device out; it keeps its records '
      'and carries on after signing in again', () async {
    final code = await a.signUp('kakyah', 'password1');
    await addPlace(phone, 'One');
    await a.sync();
    final next = await b.recover('kakyah', code.toLowerCase(), 'password2');
    expect(next, isNot(code));
    expect(validCode(next), isTrue);
    await addPlace(phone, 'Two');
    await expectLater(a.sync(), problem(OnlineProblem.signedOut));
    expect((await a.account())!.token, '');
    expect(await places(phone), ['One', 'Two']);
    // Someone else's account never gets these records.
    server.proofs['farid'] = 'proof farid password1';
    await expectLater(a.signIn('farid', 'password1'), throwsStateError);
    await a.signIn('Kak Yah', 'password2');
    expect(await a.sync(), isA<InStep>());
    expect(await places(phone), ['One', 'Two']);
  });

  test('deleting the account keeps the records here', () async {
    await bothSignedIn();
    await a.deleteAccount();
    expect(server.proofs, isEmpty);
    expect(await a.account(), isNull);
    expect(await places(phone), ['Taman Melati']);
  });

  test('the account is never in a backup or a save', () async {
    await bothSignedIn();
    final text = await makeBackup(phone, _now);
    expect(text, isNot(contains('token')));
    expect(text, isNot(contains('online_accounts')));
    await deleteAllRecords(phone);
    expect(await a.account(), isNotNull);
  });

  test(
    'the fingerprint: same records same, default columns left out',
    () async {
      await addPlace(phone, 'One');
      final text = await makeBackup(phone, _now);
      expect(
        recordsHash(phone, text),
        recordsHash(phone, await makeBackup(phone, DateTime(2030))),
      );
      // As saved by an app version before the jadual columns.
      final older = text
          .replaceFirst(',"days":0', '')
          .replaceFirst(',"closes_at":null', '');
      expect(older, isNot(text));
      expect(recordsHash(phone, older), recordsHash(phone, text));
      await (phone.update(
        phone.places,
      )).write(const PlacesCompanion(feeSen: Value(1)));
      expect(await hash(phone), isNot(recordsHash(phone, text)));
    },
  );
}
