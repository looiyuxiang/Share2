import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

/// The seller's own DuitNow / TNG QR picture, shown to customers.
class QrPictureRepo {
  QrPictureRepo(this.db);
  final AppDatabase db;

  /// The picture file, or null when none is saved.
  Future<Uint8List?> load() async {
    final row = await (db.select(
      db.qrPictures,
    )..where((q) => q.id.equals(1))).getSingleOrNull();
    if (row == null || row.picture.isEmpty) return null;
    try {
      return base64.decode(row.picture);
    } on FormatException {
      return null;
    }
  }

  Stream<Uint8List?> watch() async* {
    yield await load();
    await for (final _ in db.tableUpdates(
      TableUpdateQuery.onTable(db.qrPictures),
    )) {
      yield await load();
    }
  }

  Future<void> save(Uint8List picture) => db
      .into(db.qrPictures)
      .insertOnConflictUpdate(
        QrPicturesCompanion.insert(
          id: const Value(1),
          picture: base64.encode(picture),
        ),
      );

  Future<void> remove() => db.delete(db.qrPictures).go();
}

final qrPictureRepoProvider = Provider<QrPictureRepo>(
  (ref) => QrPictureRepo(ref.watch(databaseProvider)),
);

final qrPictureProvider = StreamProvider<Uint8List?>(
  (ref) => ref.watch(qrPictureRepoProvider).watch(),
);
