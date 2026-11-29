import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:daybook/core/database/app_database.dart';

void main() {
  test('database opens and stores a diary', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await db.createDiary(
      title: 'A',
      contentDocJson: '{"document":{"type":"page","children":[]}}',
      contentText: '',
      metadataJson: '{}',
    );

    final rows = await db.select(db.diaries).get();
    expect(rows.single.title, 'A');
  });
}
