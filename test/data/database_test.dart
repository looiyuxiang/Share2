import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/data/database.dart';

void main() {
  test('a new database opens at schema version 10', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final row = await db.customSelect('PRAGMA user_version').getSingle();
    expect(row.read<int>('user_version'), 10);
    expect(db.schemaVersion, 10);
  });
}
