import 'dart:io';
import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:daybook/core/database/app_database.dart';
import 'package:daybook/core/services/app_features.dart';
import 'package:daybook/core/services/settings_service.dart';
import 'package:daybook/demo/sample_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime day(DateTime t) => DateTime(t.year, t.month, t.day);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  for (final now in [
    DateTime.now(),
    DateTime(2028, 2, 29, 9),
    DateTime(2027, 1, 1, 0, 5),
  ]) {
    test('sample content around $now fills every main page', () async {
      final db = AppDatabase.forTesting(
        NativeDatabase.memory(),
        onCreated: (db) => seedSampleContent(db, now: now),
      );
      addTearDown(db.close);

      final diaries = await db.select(db.diaries).get();
      final dates = diaries.map((d) => d.createdAt).toList();
      expect(diaries.length, greaterThanOrEqualTo(12));
      expect(dates.map(day), contains(day(now)));
      final lastYear = DateTime(
        now.year - 1,
        now.month,
        now.month == 2 && now.day == 29 ? 28 : now.day,
      );
      expect(dates.map(day), contains(lastYear));
      expect(
        dates.map((d) => (d.year, d.month)).toSet().length,
        greaterThanOrEqualTo(2),
      );
      expect(dates.where((d) => d.isAfter(now)), isEmpty);
      expect(diaries.every((d) => d.contentText.isNotEmpty), isTrue);

      expect((await db.select(db.tags).get()).length, greaterThanOrEqualTo(3));
      final notebooks = await db.select(db.notebooks).get();
      expect(notebooks.length, greaterThanOrEqualTo(2));
      final entries = await db.select(db.diaryNotebooks).get();
      expect(
        entries.map((e) => e.notebookId).toSet().length,
        greaterThanOrEqualTo(2),
      );
      expect(
        (await db.select(db.anniversaries).get()).length,
        greaterThanOrEqualTo(2),
      );
      final todos = await db.select(db.todos).get();
      expect(todos.length, greaterThanOrEqualTo(6));
      final today = formatAnniversaryDate(now);
      expect(
        todos.where((t) => t.dueDate == today).length,
        greaterThanOrEqualTo(2),
      );
    });
  }

  test('reopening a database does not add the samples again', () async {
    final folder = await Directory.systemTemp.createTemp('daybook_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/daybook.sqlite');

    Future<int> openAndCount() async {
      final db = AppDatabase.forTesting(
        NativeDatabase(file),
        onCreated: (db) => seedSampleContent(db, now: DateTime(2026, 11, 29)),
      );
      final count = (await db.select(db.diaries).get()).length;
      await db.close();
      return count;
    }

    final first = await openAndCount();
    expect(first, greaterThan(0));
    expect(await openAndCount(), first);
  });

  test('to-dos and anniversaries are on, the AI assistant is off', () {
    expect(AppFeatures.defaults.todos, isTrue);
    expect(AppFeatures.defaults.anniversaries, isTrue);
    expect(AppFeatures.defaults.ai, isFalse);
  });

  test('a first visit is in English with the plum theme', () async {
    SharedPreferences.setMockInitialValues({});
    binding.platformDispatcher.localesTestValue = const [Locale('zh', 'CN')];
    addTearDown(binding.platformDispatcher.clearLocalesTestValue);

    final settings = await SettingsService.create();

    expect(settings.appLocaleCode, 'en');
    expect(settings.themeSeedColorNotifier.value.toARGB32(), 0xFF8E4585);
  });
}
