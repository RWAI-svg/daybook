import 'dart:async';

import 'package:daybook/core/database/app_database.dart';
import 'package:daybook/core/services/app_service.dart';
import 'package:daybook/core/services/third_party_licenses.dart';
import 'package:daybook/demo/sample_content.dart';
import 'package:daybook/l10n/app_localizations.dart';
import 'package:daybook/ui/calendar/providers/calendar_diary_providers.dart';
import 'package:daybook/ui/diaries/widgets/diary_editor/diary_block_commands.dart';
import 'package:daybook/ui/settings/pages/app_features_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final en = lookupAppLocalizations(const Locale('en'));

  test('the slash menu offers no files', () {
    expect(
      diaryBlockCommands(en, onMedia: (_) {}).length,
      diaryBlockCommands(en).length,
    );
  });

  for (final now in [
    DateTime(2028, 2, 29, 9),
    DateTime(2027, 1, 1, 0, 5),
    DateTime.now(),
  ]) {
    test('"on this day" has an entry on $now', () async {
      final db = AppDatabase.forTesting(
        NativeDatabase.memory(),
        onCreated: (db) => seedSampleContent(db, now: now),
      );
      addTearDown(db.close);
      final dates = (await db.select(db.diaries).get())
          .map((d) => d.createdAt)
          .toList();

      // What the explore page and the calendar each look for.
      expect(
        dates.where(
          (d) => d.year < now.year && d.month == now.month && d.day == now.day,
        ),
        isNotEmpty,
      );
      final ranges = calendarOnThisDayRanges(
        DateTime(now.year, now.month, now.day),
        now: now,
      );
      expect(
        dates.where(
          (d) => ranges.any((r) => !d.isBefore(r.$1) && d.isBefore(r.$2)),
        ),
        isNotEmpty,
      );
    });
  }

  test('the licence page carries the notice and the licence', () async {
    registerThirdPartyLicenses();
    final own = await LicenseRegistry.licenses
        .where((entry) => entry.packages.contains('Daybook'))
        .toList();

    final text = own
        .expand((entry) => entry.paragraphs)
        .map((paragraph) => paragraph.text)
        .join('\n');
    expect(text, contains('modified version'));
    expect(text, contains('GNU GENERAL PUBLIC LICENSE'));
    expect(text, contains('warranty'));
  });

  testWidgets('mind maps cannot be switched on', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppFeaturesPage(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(en.settingsFeaturesTemplates), findsOneWidget);
    expect(find.text(en.settingsFeaturesMindMaps), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    // The page's database streams only advance with the test clock, so closing
    // cannot be awaited here.
    unawaited(db.close());
    await tester.pump(const Duration(seconds: 1));
  });
}
